import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/routes/app_routes.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/vibration_preview.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_toast.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';
import 'package:reminders/features/infrastructure_validation/presentation/bloc/validation_bloc.dart';
import 'package:reminders/features/infrastructure_validation/presentation/bloc/validation_event.dart';
import 'package:reminders/features/infrastructure_validation/presentation/bloc/validation_state.dart';
import 'package:reminders/features/infrastructure_validation/presentation/onboarding/onboarding_snapshot.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_entity.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_enums.dart';
import 'package:reminders/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:reminders/features/settings/presentation/widgets/alarm_tone_sheet.dart';
import 'package:reminders/features/settings/presentation/widgets/settings_widgets.dart';

/// The whole settings screen, in one scrolling page: background monitoring,
/// permissions, alarm sound, vibration, a test alarm and the About link.
/// About is the only screen it opens.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<ValidationBloc>()..add(const ValidationEvent.initialize()),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView>
    with WidgetsBindingObserver {
  OnboardingSnapshot? _snapshot;
  final Stream<List<ReminderEntity>> _reminders =
      getIt<ReminderRepository>().watchAllReminders();

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reload();
  }

  /// Re-reads the OS permission state. Permissions that the bloc does not
  /// track (full-screen alarms, battery exemption) come from here.
  Future<void> _reload() async {
    final snapshot = await readOnboardingSnapshot(isAndroid: _isAndroid);
    if (mounted) setState(() => _snapshot = snapshot);
  }

  /// Runs a permission action, then re-reads the state once the OS prompt or
  /// settings screen has had time to change it.
  Future<void> _act(Future<void> Function() action) async {
    await action();
    await Future<void>.delayed(const Duration(milliseconds: 800));
    await _reload();
  }

  void _send(BuildContext context, ValidationEvent event) {
    context.read<ValidationBloc>().add(event);
  }

  Future<void> _pickTone(BuildContext context, ValidationState state) async {
    final picked = await showAlarmToneSheet(
      context,
      currentPath: state.selectedAlarmTone,
    );
    if (picked == null || !context.mounted) return;
    _send(context, ValidationEvent.changeAlarmTone(path: picked));
    showSuccessToast(message: 'Alarm tone updated to ${alarmToneName(picked)}');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: BlocConsumer<ValidationBloc, ValidationState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            log(state.errorMessage ?? '');
            showErrorToast(message: state.errorMessage!);
          }
        },
        builder: (context, state) {
          if (state.isLoading && !state.isInitialized) {
            return SettingsBackground(
              child: Center(
                child: CircularProgressIndicator(color: colors.primary),
              ),
            );
          }

          final snapshot = _snapshot;
          final fullScreenOk = snapshot?.fullScreenAllowed ?? true;
          final batteryOk = snapshot?.batteryExempt ?? true;

          return SettingsBackground(
            child: Stack(
              children: [
                SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RevealIn(
                          delay: _stagger(0),
                          child: const SettingsPageHeader(title: 'Settings'),
                        ),
                        const SizedBox(height: 18),
                        RevealIn(
                          delay: _stagger(1),
                          child: _MonitoringCard(
                            state: state,
                            reminders: _reminders,
                            onToggle: (enabled) => _send(
                              context,
                              ValidationEvent.toggleMonitoring(enabled: enabled),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        RevealIn(
                          delay: _stagger(2),
                          child: const SettingsSectionLabel('Permissions'),
                        ),
                        RevealIn(
                          delay: _stagger(3),
                          child: SettingsCard(
                            child: Column(
                              children: [
                                _PermissionRow(
                                  title: 'Location',
                                  subtitle: 'While using the app',
                                  icon: AppIconPaths.mapPin,
                                  granted: state.isLocationPermissionGranted,
                                  onRequest: () => _act(() async => _send(
                                    context,
                                    const ValidationEvent.requestLocationPermission(),
                                  )),
                                ),
                                _PermissionRow(
                                  title: 'Location · all the time',
                                  subtitle: 'Works with app closed',
                                  icon: AppIconPaths.mapPin,
                                  granted: state.isBackgroundLocationPermissionGranted,
                                  onRequest: () => _act(() async => _send(
                                    context,
                                    const ValidationEvent.openAppSettings(),
                                  )),
                                ),
                                _PermissionRow(
                                  title: 'Notifications',
                                  subtitle: 'Distance and arrival alerts',
                                  icon: AppIconPaths.bell,
                                  granted: state.isNotificationPermissionGranted,
                                  onRequest: () => _act(() async => _send(
                                    context,
                                    const ValidationEvent.requestNotificationPermission(),
                                  )),
                                ),
                                _PermissionRow(
                                  title: 'Full-screen alarms',
                                  subtitle: 'Takes over the lock screen',
                                  icon: AppIconPaths.fullScreen,
                                  granted: fullScreenOk,
                                  onRequest: () => _act(() async {
                                    await getIt<BackgroundProtectionService>()
                                        .openFullScreenIntentSettings();
                                  }),
                                ),
                                _PermissionRow(
                                  title: 'Background activity',
                                  subtitle: 'Keeps tracking on long trips',
                                  icon: AppIconPaths.activity,
                                  granted: batteryOk,
                                  showDivider: false,
                                  onRequest: () => _act(() async {
                                    await getIt<BackgroundProtectionService>()
                                        .requestBatteryOptimizationExemption();
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        RevealIn(
                          delay: _stagger(4),
                          child: const SettingsSectionLabel('Alarm sound'),
                        ),
                        RevealIn(
                          delay: _stagger(5),
                          child: SettingsCard(
                            child: SettingsRow(
                              leading: SettingsIconCircle(
                                icon: AppIconPaths.musicNote,
                                background: colors.primary100,
                                color: colors.primary,
                              ),
                              title: 'Alarm tone',
                              subtitle: alarmToneName(state.selectedAlarmTone),
                              subtitleColor: colors.primary,
                              subtitleWeight: FontWeight.w600,
                              showDivider: false,
                              trailing: AppSvgIcon(
                                body: AppIconPaths.chevronRight,
                                color: colors.textTertiary,
                                size: 20,
                              ),
                              onTap: () => _pickTone(context, state),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        RevealIn(
                          delay: _stagger(6),
                          child: const SettingsSectionLabel('Vibration'),
                        ),
                        RevealIn(
                          delay: _stagger(7),
                          child: _VibrationCards(
                            selected: state.selectedVibrationPattern,
                            onSelect: (pattern) {
                              unawaited(previewVibrationPattern(pattern));
                              _send(
                                context,
                                ValidationEvent.changeVibrationPattern(
                                  pattern: pattern,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 22),
                        RevealIn(
                          delay: _stagger(8),
                          child: _TestAlarmCard(
                            isPlaying: state.isAlarmPlaying,
                            onTap: () => _send(
                              context,
                              state.isAlarmPlaying
                                  ? const ValidationEvent.stopAlarm()
                                  : const ValidationEvent.startAlarm(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        RevealIn(
                          delay: _stagger(9),
                          child: const SettingsSectionLabel('About'),
                        ),
                        RevealIn(
                          delay: _stagger(10),
                          child: const _AboutCard(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SettingsBottomFade(),
              ],
            ),
          );
        },
      ),
    );
  }

  /// The design staggers blocks by 70ms, starting at 50ms.
  static Duration _stagger(int index) =>
      Duration(milliseconds: 50 + 70 * index);
}

class _MonitoringCard extends StatelessWidget {
  final ValidationState state;
  final Stream<List<ReminderEntity>> reminders;
  final ValueChanged<bool> onToggle;

  const _MonitoringCard({
    required this.state,
    required this.reminders,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final enabled = state.isMonitoringEnabled;

    return SettingsCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              WiggleIcon(
                child: SettingsIconCircle(
                  icon: AppIconPaths.radar,
                  background: colors.primary,
                  color: colors.background,
                  size: 44,
                  iconSize: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Background monitoring',
                      style: typography.bodyLarge.copyWith(
                        fontSize: 17,
                        height: 22 / 17,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Needed to detect your stops. Turn it off and no reminder will ring.',
                      style: typography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Container(
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: StreamBuilder<List<ReminderEntity>>(
                    stream: reminders,
                    builder: (context, snapshot) {
                      final watching = (snapshot.data ?? const <ReminderEntity>[])
                          .where((r) => r.isEnabled && r.completedAt == null)
                          .length;
                      return _StatusLine(
                        enabled: enabled,
                        waitingForGps:
                            state.backgroundReadinessState == 'WaitingForLocation',
                        watching: watching,
                      );
                    },
                  ),
                ),
                AppSwitch(value: enabled, onChanged: onToggle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  final bool enabled;
  final bool waitingForGps;
  final int watching;

  const _StatusLine({
    required this.enabled,
    required this.waitingForGps,
    required this.watching,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    final String text;
    final Color color;
    if (!enabled) {
      text = 'Off';
      color = colors.textTertiary;
    } else if (waitingForGps) {
      text = 'On · waiting for GPS';
      color = colors.success;
    } else {
      final noun = watching == 1 ? 'reminder' : 'reminders';
      text = 'On · watching $watching $noun';
      color = colors.success;
    }

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: typography.bodySmall.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String icon;
  final bool granted;
  final bool showDivider;
  final VoidCallback onRequest;

  const _PermissionRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.granted,
    required this.onRequest,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SettingsRow(
      leading: SettingsIconCircle(
        icon: icon,
        background: granted ? colors.primary100 : colors.secondary100,
        color: granted ? colors.primary : colors.brown,
        size: 38,
        iconSize: 19,
      ),
      title: title,
      subtitle: subtitle,
      showDivider: showDivider,
      trailing: PermissionChip(granted: granted),
      // Granted rows are informational; denied rows open the fix.
      onTap: granted ? null : onRequest,
    );
  }
}

class _VibrationCards extends StatelessWidget {
  final VibrationPattern selected;
  final ValueChanged<VibrationPattern> onSelect;

  const _VibrationCards({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const options = <({VibrationPattern pattern, String title, String sub})>[
      (pattern: VibrationPattern.defaultPattern, title: 'Default', sub: 'Balanced'),
      (pattern: VibrationPattern.strong, title: 'Strong', sub: 'Heavy buzz'),
      (pattern: VibrationPattern.emergency, title: 'Emergency', sub: 'SOS pulses'),
    ];

    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _VibrationCard(
              pattern: options[i].pattern,
              title: options[i].title,
              subtitle: options[i].sub,
              selected: selected == options[i].pattern,
              onTap: () => onSelect(options[i].pattern),
            ),
          ),
        ],
      ],
    );
  }
}

class _VibrationCard extends StatelessWidget {
  final VibrationPattern pattern;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _VibrationCard({
    required this.pattern,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return PressScale(
      scale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: designEnter,
        height: 118,
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
        decoration: BoxDecoration(
          color: colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? colors.primary : colors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VibrationPatternGlyph(
                  pattern: pattern,
                  color: selected ? colors.primary : colors.text4,
                ),
                const Spacer(),
                Text(
                  title,
                  style: typography.bodyLarge.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: typography.bodySmall.copyWith(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w500,
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: AppSvgIcon(
                    body: AppIconPaths.check,
                    color: colors.white,
                    size: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TestAlarmCard extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onTap;

  const _TestAlarmCard({required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 176,
        color: colors.primary,
        child: Stack(
          children: [
            Positioned(
              right: -110,
              top: -140,
              width: 280,
              height: 280,
              child: IgnorePointer(
                child: CustomPaint(painter: _RingsPainter(color: colors.white)),
              ),
            ),
            Positioned(
              left: 20,
              top: 20,
              right: 84,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Test your alarm',
                    style: typography.displaySmall.copyWith(
                      fontSize: 24,
                      height: 28 / 24,
                      fontWeight: FontWeight.w700,
                      color: colors.background,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Plays your tone and vibration exactly as a real alarm would.',
                    style: typography.bodySmall.copyWith(
                      fontSize: 13.5,
                      height: 20 / 13.5,
                      fontWeight: FontWeight.w500,
                      color: colors.background.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: IgnorePointer(
                child: CustomPaint(
                  size: const Size(50, 36),
                  painter: _WavePainter(color: colors.secondary),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: PressScale(
                scale: 0.95,
                onTap: onTap,
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.secondary,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppSvgIcon(
                        body: isPlaying ? AppIconPaths.stop : AppIconPaths.play,
                        color: colors.textPrimary,
                        size: 16,
                        filled: true,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isPlaying ? 'Stop test alarm' : 'Play test alarm',
                        style: typography.bodyLarge.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data?.version ?? '1.0.0';
        return SettingsCard(
          child: SettingsRow(
            leading: SettingsIconCircle(
              icon: AppIconPaths.info,
              background: colors.primary100,
              color: colors.primary,
              size: 42,
            ),
            title: 'About Location Reminder',
            subtitle: 'Open source · Version $version',
            subtitleWeight: FontWeight.w600,
            showDivider: false,
            trailing: AppSvgIcon(
              body: AppIconPaths.chevronRight,
              color: colors.textTertiary,
              size: 20,
            ),
            onTap: () => context.push(AppRoutes.about),
          ),
        );
      },
    );
  }
}

/// Concentric decorative rings behind the test card's title.
class _RingsPainter extends CustomPainter {
  final Color color;

  const _RingsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final centre = size.center(Offset.zero);
    for (final r in [60.0, 100.0, 140.0]) {
      canvas.drawCircle(centre, r, paint);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.color != color;
}

/// Six bars, the wave mark in the test card's corner.
class _WavePainter extends CustomPainter {
  final Color color;

  const _WavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const heights = <double>[12, 26, 34, 20, 30, 14];
    const barWidth = 5.0;
    final gap = (size.width - barWidth * heights.length) / (heights.length - 1);
    for (var i = 0; i < heights.length; i++) {
      final h = heights[i];
      final x = i * (barWidth + gap);
      final y = (size.height - h) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, h),
          const Radius.circular(barWidth / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}
