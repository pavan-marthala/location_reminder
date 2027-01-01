import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/routes/app_routes.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/location_service.dart';
import 'package:reminders/core/services/notification_service.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_toast.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_scaffold.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';
import 'package:reminders/features/infrastructure_validation/presentation/onboarding/onboarding_snapshot.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_entity.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_enums.dart';
import '../bloc/reminder_bloc.dart';
import '../bloc/reminder_event.dart';
import '../bloc/reminder_state.dart';
import '../widgets/empty_reminders_illustration.dart';
import '../widgets/permission_warning_banner.dart';
import '../widgets/permissions_sheet.dart';
import '../widgets/reminder_card.dart';
import '../widgets/sort_sheet.dart';

class ReminderListPage extends StatelessWidget {
  const ReminderListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<ReminderBloc>()..add(const ReminderEvent.loadReminders()),
      child: const _ReminderListView(),
    );
  }
}

class _ReminderListView extends StatefulWidget {
  const _ReminderListView();

  @override
  State<_ReminderListView> createState() => _ReminderListViewState();
}

class _ReminderListViewState extends State<_ReminderListView>
    with WidgetsBindingObserver {
  late final TextEditingController _searchController;

  /// Device position used for the live distance shown on each card.
  Position? _currentPosition;
  StreamSubscription<Position>? _positionSubscription;

  /// Permission state read from the OS. Null until the first read.
  final ValueNotifier<OnboardingSnapshot?> _permissions = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addObserver(this);
    _startPositionUpdates();
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionSubscription?.cancel();
    _searchController.dispose();
    _permissions.dispose();
    super.dispose();
  }

  /// Permissions are often granted in system settings, so re-read them when
  /// the user comes back to the app.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermissions();
  }

  /// Keeps [_currentPosition] up to date while this page is visible.
  void _startPositionUpdates() {
    final locationService = getIt<LocationService>();
    locationService
        .getCurrentLocation()
        .then((position) {
          if (mounted) setState(() => _currentPosition = position);
        })
        .catchError((_) {});

    _positionSubscription = locationService.getLocationStream().listen((
      position,
    ) {
      if (mounted) setState(() => _currentPosition = position);
    }, onError: (_) {});
  }

  Future<void> _refreshPermissions() async {
    final snapshot = await readOnboardingSnapshot(
      isAndroid: defaultTargetPlatform == TargetPlatform.android,
    );
    if (mounted) _permissions.value = snapshot;
  }

  /// Opens the system page for one permission, then re-reads the state.
  Future<void> _allowPermission(HomePermission permission) async {
    final background = getIt<BackgroundProtectionService>();
    switch (permission) {
      case HomePermission.fullScreen:
        await background.openFullScreenIntentSettings();
      case HomePermission.battery:
        await background.requestBatteryOptimizationExemption();
      case HomePermission.location:
        final locationService = getIt<LocationService>();
        if (await locationService.checkPermission() ==
            LocationPermission.denied) {
          await locationService.requestPermission();
        }
        if (await locationService.checkPermission() !=
            LocationPermission.always) {
          await background
              .openAppPermissionSettings(
                permission: 'android.permission.ACCESS_FINE_LOCATION',
              )
              .catchError((Object _) => false);
        }
      case HomePermission.notifications:
        final granted = await getIt<NotificationService>().requestPermissions();
        if (!granted) await background.openApplicationDetails();
    }
    await _refreshPermissions();
  }

  Future<void> _openCreate() async {
    final result = await context.push<bool>(AppRoutes.createReminder);
    if (result == true && mounted) {
      context.read<ReminderBloc>().add(const ReminderEvent.loadReminders());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppScaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ReminderBloc, ReminderState>(
          builder: (context, state) {
            final loaded = state is ReminderLoaded ? state : null;
            final reminders = loaded?.reminders ?? const <ReminderEntity>[];
            final activeCount = reminders
                .where((r) => r.isEnabled && r.status != 'completed')
                .length;
            final isEmpty = state is ReminderEmpty;

            return Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: RevealIn(
                        delay: const Duration(milliseconds: 50),
                        child: _Header(
                          subtitle: isEmpty
                              ? 'No reminders yet'
                              : '${reminders.length} ${reminders.length == 1 ? 'reminder' : 'reminders'} · $activeCount active',
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: RevealIn(
                        delay: const Duration(milliseconds: 120),
                        child: _SearchRow(
                          controller: _searchController,
                          onChanged: (query) =>
                              context.read<ReminderBloc>().add(
                                ReminderEvent.changeSearchQuery(query: query),
                              ),
                          onSort: () {
                            final bloc = context.read<ReminderBloc>();
                            final current =
                                loaded?.sortBy ?? SortOption.distanceNearest;
                            showSortSheet(
                              context,
                              current: current,
                              onApply: (option) => bloc.add(
                                ReminderEvent.changeSortOption(option: option),
                              ),
                            );
                          },
                          onSettings: () => context.push(AppRoutes.settings),
                        ),
                      ),
                    ),
                    if (!isEmpty && loaded != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                        child: RevealIn(
                          delay: const Duration(milliseconds: 190),
                          child: _SortLabel(text: sortSummary(loaded.sortBy)),
                        ),
                      ),
                    ValueListenableBuilder<OnboardingSnapshot?>(
                      valueListenable: _permissions,
                      builder: (context, snapshot, _) {
                        final missing = snapshot == null
                            ? 0
                            : missingPermissionCount(snapshot);
                        if (missing == 0 || isEmpty) {
                          return const SizedBox(height: 16);
                        }
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                          child: RevealIn(
                            delay: const Duration(milliseconds: 260),
                            child: PermissionWarningBanner(
                              missingCount: missing,
                              onFix: () => showPermissionsSheet(
                                context,
                                snapshot: _permissions,
                                onAllow: _allowPermission,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    Expanded(child: _buildBody(context, state, isEmpty)),
                  ],
                ),
                // Fades the list into the screen background above the button.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 150,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            colors.background.withValues(alpha: 0),
                            colors.background,
                          ],
                          stops: const [0, 0.72],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 24,
                  bottom: 30,
                  child: RevealIn(
                    delay: const Duration(milliseconds: 470),
                    child: _NewReminderButton(onTap: _openCreate),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ReminderState state, bool isEmpty) {
    final typography = context.appTypography;
    final colors = context.appColors;

    if (isEmpty) {
      return _EmptyState(onAdd: _openCreate);
    }

    if (state is ReminderLoaded) {
      final reminders = state.filteredReminders;
      if (reminders.isEmpty) {
        return Center(
          child: Text(
            'No reminders found.',
            style: typography.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textSecondary,
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          context.read<ReminderBloc>().add(const ReminderEvent.loadReminders());
        },
        color: colors.primary,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
          itemCount: reminders.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final reminder = reminders[index];
            return RevealIn(
              key: ValueKey(reminder.id),
              delay: Duration(milliseconds: 300 + 90 * index.clamp(0, 10)),
              duration: const Duration(milliseconds: 550),
              child: ReminderCard(
                reminder: reminder,
                currentPosition: _currentPosition,
                onToggle: (enabled) {
                  context.read<ReminderBloc>().add(
                    ReminderEvent.toggleReminder(
                      id: reminder.id!,
                      isEnabled: enabled,
                    ),
                  );
                },
                onDelete: () {
                  context.read<ReminderBloc>().add(
                    ReminderEvent.deleteReminder(id: reminder.id!),
                  );
                  showSuccessToast(message: '${reminder.title} deleted');
                },
                onTap: () async {
                  final result = await context.push<bool>(
                    AppRoutes.editReminder,
                    extra: reminder,
                  );
                  if (result == true && context.mounted) {
                    context.read<ReminderBloc>().add(
                      const ReminderEvent.loadReminders(),
                    );
                  }
                },
              ),
            );
          },
        ),
      );
    }

    if (state is ReminderError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 48, color: colors.error),
              const SizedBox(height: 16),
              Text(
                state.message,
                style: typography.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Center(child: CircularProgressIndicator(color: colors.primary));
  }
}

class _Header extends StatelessWidget {
  final String subtitle;

  const _Header({required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reminders',
          style: typography.displaySmall.copyWith(
            height: 36 / 34,
            letterSpacing: -0.85,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: typography.bodyMedium.copyWith(
            fontWeight: FontWeight.w500,
            color: colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _SearchRow extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSort;
  final VoidCallback onSettings;

  const _SearchRow({
    required this.controller,
    required this.onChanged,
    required this.onSort,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Row(
      children: [
        Expanded(
          child: TextFormField(
            cursorColor: colors.primary,
            controller: controller,
            onChanged: onChanged,
            onTapOutside: (event) {
              FocusScope.of(context).unfocus();
            },
            style: typography.bodyLarge.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),

            decoration: InputDecoration(
              hintText: 'Search reminders',
              fillColor: colors.card,
              contentPadding: EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 16,
              ),
              hintStyle: TextStyle(color: colors.text4),
              prefixIcon: Padding(
                padding: const EdgeInsets.all(12.0),
                child: AppSvgIcon(
                  body:
                      '<circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/>',
                  color: colors.textTertiary,
                  size: 12,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: .none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: .none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: .none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _CircleIconButton(
          label: 'Sort reminders',
          body: '<path d="M4 7h16M7 12h10M10 17h4"/>',
          onTap: onSort,
        ),
        const SizedBox(width: 10),
        _CircleIconButton(
          label: 'Settings',
          body: _Glyph.gear,
          onTap: onSettings,
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final String label;
  final String body;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.label,
    required this.body,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      label: label,
      child: PressScale(
        scale: 0.95,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.card,
            shape: BoxShape.circle,
            border: Border.all(color: colors.border),
          ),
          child: AppSvgIcon(body: body, color: colors.textPrimary, size: 21),
        ),
      ),
    );
  }
}

class _SortLabel extends StatelessWidget {
  final String text;

  const _SortLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Row(
      children: [
        AppSvgIcon(
          body: '<path d="M12 19V5M6 11l6-6 6 6"/>',
          color: colors.primary,
          size: 14,
          stroke: 2.6,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: typography.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.13,
          ),
        ),
      ],
    );
  }
}

class _NewReminderButton extends StatelessWidget {
  final VoidCallback onTap;

  const _NewReminderButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return PressScale(
      scale: 0.95,
      onTap: onTap,
      child: Container(
        height: 60,
        padding: const EdgeInsets.fromLTRB(18, 0, 24, 0),
        decoration: BoxDecoration(
          color: colors.secondary,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: colors.textPrimary.withValues(alpha: 0.22),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.textPrimary,
                shape: BoxShape.circle,
              ),
              child: AppSvgIcon(
                body: '<path d="M12 5v14M5 12h14"/>',
                color: colors.secondary,
                size: 18,
                stroke: 2.8,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'New reminder',
              style: typography.titleMedium.copyWith(
                fontSize: 16,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when there are no reminders at all. The illustration is drawn in
/// code and animates; the chips open the create screen.
class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 140),
      child: Column(
        children: [
          const SizedBox(height: 24),
          const RevealIn(
            delay: Duration(milliseconds: 190),
            child: EmptyRemindersIllustration(),
          ),
          const SizedBox(height: 8),
          RevealIn(
            delay: const Duration(milliseconds: 260),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  Text(
                    'No reminders yet',
                    textAlign: TextAlign.center,
                    style: typography.headlineMedium.copyWith(
                      letterSpacing: -0.56,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Add a stop and we’ll wake you before you get there.',
                    textAlign: TextAlign.center,
                    style: typography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 22 / 15,
                      fontSize: 15,
                      color: colors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final label in const ['Home', 'Office', 'Airport'])
                        _QuickChip(label: label, onTap: onAdd),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return PressScale(
      scale: 0.95,
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSvgIcon(
              body:
                  '<path d="M12 21s-7-6.2-7-11a7 7 0 0114 0c0 4.8-7 11-7 11z"/><circle cx="12" cy="10" r="2.4"/>',
              color: colors.primary,
              size: 16,
              stroke: 2.2,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: typography.labelLarge.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class _Glyph {
  static const gear =
      '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 00.33 1.82l.06.06a2 2 0 11-2.83 2.83l-.06-.06a1.65 1.65 0 00-1.82-.33 1.65 1.65 0 00-1 1.51V21a2 2 0 11-4 0v-.09A1.65 1.65 0 009 19.4a1.65 1.65 0 00-1.82.33l-.06.06a2 2 0 11-2.83-2.83l.06-.06a1.65 1.65 0 00.33-1.82 1.65 1.65 0 00-1.51-1H3a2 2 0 110-4h.09A1.65 1.65 0 004.6 9a1.65 1.65 0 00-.33-1.82l-.06-.06a2 2 0 112.83-2.83l.06.06a1.65 1.65 0 001.82.33H9a1.65 1.65 0 001-1.51V3a2 2 0 114 0v.09a1.65 1.65 0 001 1.51 1.65 1.65 0 001.82-.33l.06-.06a2 2 0 112.83 2.83l-.06.06a1.65 1.65 0 00-.33 1.82V9a1.65 1.65 0 001.51 1H21a2 2 0 110 4h-.09a1.65 1.65 0 00-1.51 1z"/>';
}
