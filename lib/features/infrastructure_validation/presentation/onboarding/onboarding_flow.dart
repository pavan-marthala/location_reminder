import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/app_routing_notifier.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/settings_service.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_toast.dart';

import '../bloc/validation_bloc.dart';
import '../bloc/validation_event.dart';
import '../bloc/validation_state.dart';
import 'onboarding_snapshot.dart';
import 'onboarding_step.dart';
import 'steps/background_activity_step.dart';
import 'steps/background_location_step.dart';
import 'steps/finish_step.dart';
import 'steps/full_screen_step.dart';
import 'steps/location_step.dart';
import 'steps/notification_step.dart';
import 'steps/welcome_step.dart';
import 'widgets/onboarding_progress.dart';

/// The onboarding flow: page view, routing, and the actions behind each step.
///
/// Routing lives here and nowhere else. Every decision reads a fresh
/// [OnboardingSnapshot] and uses the rules in `onboarding_step.dart`.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow>
    with WidgetsBindingObserver {
  final PageController _pageController = PageController();

  OnboardingStep _step = OnboardingStep.welcome;
  OnboardingSnapshot? _snapshot;
  bool _ready = false;

  /// Set when the user taps the location button. The denied notice only
  /// appears after the system answers, so it is not shown on the first tap.
  bool _locationRequestPending = false;
  bool _hasRequestedLocation = false;
  bool _requestingExemption = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrap();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResumed();
  }

  // ── Routing ────────────────────────────────────────────────────

  /// Opens at the start step computed from live permission status.
  Future<void> _bootstrap() async {
    final snapshot = await _refresh();
    if (!mounted) return;
    final start = startStep(snapshot);
    setState(() {
      _ready = true;
      _step = start;
    });
    if (start != OnboardingStep.welcome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pageController.jumpToPage(start.index);
      });
    }
  }

  /// Returning from system settings: re-read status and move past any step
  /// that is now satisfied. Never moves backwards.
  Future<void> _onResumed() async {
    final snapshot = await _refresh();
    if (!mounted) return;
    _advanceIfMet(snapshot);
    context.read<ValidationBloc>().add(const ValidationEvent.initialize());
  }

  /// Reads a fresh snapshot and stores it for the build.
  Future<OnboardingSnapshot> _refresh() async {
    final snapshot = await readOnboardingSnapshot(isAndroid: _isAndroid);
    if (mounted) setState(() => _snapshot = snapshot);
    return snapshot;
  }

  void _advanceIfMet(OnboardingSnapshot snapshot) {
    if (shouldAdvanceFrom(_step, snapshot)) {
      _goTo(firstUnmetFrom(_step, snapshot));
    }
  }

  void _goTo(OnboardingStep step) {
    if (!_ready || step == _step) return;
    setState(() => _step = step);
    _pageController.animateToPage(
      step.index,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOutCubic,
    );
  }

  /// Runs after every bloc change that affects permissions or shows an error.
  void _onBlocChange(ValidationState state) async {
    final snapshot = await _refresh();
    if (!mounted) return;
    if (_locationRequestPending) {
      _locationRequestPending = false;
      setState(() => _hasRequestedLocation = true);
    }
    if (state.errorMessage != null) {
      showErrorToast(message: state.errorMessage!);
    }
    _advanceIfMet(snapshot);
  }

  // ── Actions ────────────────────────────────────────────────────

  void _requestLocation() {
    // No setState: the denied notice must wait for the bloc listener.
    _locationRequestPending = true;
    context.read<ValidationBloc>().add(
          const ValidationEvent.requestLocationPermission(),
        );
  }

  void _requestNotifications() {
    context.read<ValidationBloc>().add(
          const ValidationEvent.requestNotificationPermission(),
        );
  }

  /// Opens the location permission page. Falls back to the bloc's settings
  /// action when the device refuses the deep link.
  Future<void> _openLocationSettings() async {
    final opened = await getIt<BackgroundProtectionService>()
        .openAppPermissionSettings(
          permission: 'android.permission.ACCESS_FINE_LOCATION',
        )
        .catchError((Object _) => false);
    if (!opened && mounted) {
      context.read<ValidationBloc>().add(
            const ValidationEvent.openAppSettings(),
          );
    }
  }

  Future<void> _openFullScreenSettings() async {
    await getIt<BackgroundProtectionService>().openFullScreenIntentSettings();
  }

  /// Only launches the system request. The outcome is read back from the OS,
  /// so no settings page is opened here.
  Future<void> _requestBatteryExemption() async {
    if (_requestingExemption) return;
    setState(() => _requestingExemption = true);
    try {
      await getIt<BackgroundProtectionService>()
          .requestBatteryOptimizationExemption();
      await _refresh();
    } finally {
      if (mounted) setState(() => _requestingExemption = false);
    }
  }

  Future<void> _finish() async {
    final snapshot = await _refresh();
    if (!mounted) return;

    if (!snapshot.canFinish) {
      if (snapshot.location != LocationPermission.always) {
        showErrorToast(
          message: 'Set location access to “Allow all the time” first.',
        );
        _goTo(snapshot.location == LocationPermission.whileInUse
            ? OnboardingStep.locationAlways
            : OnboardingStep.locationWhileInUse);
      } else {
        showErrorToast(
          message: 'Allow background activity so reminders keep working.',
        );
        _goTo(OnboardingStep.backgroundActivity);
      }
      return;
    }

    // Everything the app needs is in place: mark onboarding done and let the
    // router move to home.
    await getIt<SettingsService>().setOnboardingCompleted(true);
    await getIt<AppRoutingNotifier>().notifyPermissionChanged();
  }

  // ── Build ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final snapshot = _snapshot;
    final ready = _ready && snapshot != null;

    return Scaffold(
      backgroundColor: colors.background,
      body: !ready
          ? const SizedBox.shrink()
          : BlocListener<ValidationBloc, ValidationState>(
              listenWhen: (previous, current) =>
                  previous.isLocationPermissionGranted !=
                      current.isLocationPermissionGranted ||
                  previous.isNotificationPermissionGranted !=
                      current.isNotificationPermissionGranted ||
                  previous.errorMessage != current.errorMessage,
              listener: (context, state) => _onBlocChange(state),
              child: Stack(
                children: [
                  PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      WelcomeStep(
                        onContinue: () =>
                            _goTo(OnboardingStep.locationWhileInUse),
                      ),
                      LocationStep(
                        location: snapshot.location,
                        hasRequested: _hasRequestedLocation,
                        onRequest: _requestLocation,
                        onOpenSettings: _openLocationSettings,
                      ),
                      BackgroundLocationStep(
                        location: snapshot.location,
                        onOpenSettings: _openLocationSettings,
                      ),
                      NotificationStep(
                        onAllow: _requestNotifications,
                        onSkip: () =>
                            _goTo(OnboardingStep.backgroundActivity),
                      ),
                      FullScreenStep(
                        onAllow: _openFullScreenSettings,
                        onSkip: () =>
                            _goTo(OnboardingStep.backgroundActivity),
                      ),
                      BackgroundActivityStep(
                        isBusy: _requestingExemption,
                        onAllow: _requestBatteryExemption,
                      ),
                      FinishStep(
                        location: snapshot.location,
                        batteryExempt: snapshot.batteryExempt,
                        isBusy: _requestingExemption,
                        onOpenLocationSettings: _openLocationSettings,
                        onAllowBackground: _requestBatteryExemption,
                        onStart: _finish,
                      ),
                    ],
                  ),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 12,
                    left: 20,
                    right: 20,
                    child: OnboardingProgress(
                      current: _step.index,
                      total: OnboardingStep.values.length,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
