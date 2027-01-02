import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_sheet.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';
import 'package:reminders/features/infrastructure_validation/presentation/onboarding/onboarding_snapshot.dart';

/// The four permissions the app needs to ring on time.
enum HomePermission { fullScreen, battery, location, notifications }

bool isPermissionMissing(HomePermission permission, OnboardingSnapshot s) {
  switch (permission) {
    case HomePermission.fullScreen:
      return !s.fullScreenAllowed;
    case HomePermission.battery:
      return !s.batteryExempt;
    case HomePermission.location:
      return s.location != LocationPermission.always;
    case HomePermission.notifications:
      return !s.notificationsEnabled;
  }
}

/// How many of the four permissions are still off.
int missingPermissionCount(OnboardingSnapshot s) {
  return HomePermission.values.where((p) => isPermissionMissing(p, s)).length;
}

/// Opens the missing-permissions sheet. It reads [snapshot] on every change,
/// so a row turns to "On" once the user grants it in system settings.
Future<void> showPermissionsSheet(
  BuildContext context, {
  required ValueListenable<OnboardingSnapshot?> snapshot,
  required Future<void> Function(HomePermission permission) onAllow,
}) {
  return showAppSheet<void>(
    context,
    height: 520,
    builder: (_) => ValueListenableBuilder<OnboardingSnapshot?>(
      valueListenable: snapshot,
      builder: (context, current, _) {
        if (current == null) return const SizedBox.shrink();
        return _PermissionsContent(snapshot: current, onAllow: onAllow);
      },
    ),
  );
}

class _PermissionsContent extends StatelessWidget {
  final OnboardingSnapshot snapshot;
  final Future<void> Function(HomePermission permission) onAllow;

  const _PermissionsContent({required this.snapshot, required this.onAllow});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final missing = [
      for (final p in HomePermission.values)
        if (isPermissionMissing(p, snapshot)) p,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Text(
          'Finish setup',
          style: typography.headlineSmall.copyWith(
            fontSize: 24,
            height: 28 / 24,
            letterSpacing: -0.48,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Without these, your reminders may be late or silent.',
          style: typography.bodyMedium.copyWith(
            color: colors.textTertiary,
            height: 20 / 14,
          ),
        ),
        const SizedBox(height: 14),
        for (final p in HomePermission.values) ...[
          _PermissionRow(
            permission: p,
            granted: !isPermissionMissing(p, snapshot),
            onAllow: () => onAllow(p),
          ),
          const SizedBox(height: 8),
        ],
        if (missing.isNotEmpty) ...[
          const SizedBox(height: 8),
          PressScale(
            scale: 0.95,
            onTap: () => onAllow(missing.first),
            child: Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.secondary,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(
                'Allow all missing',
                style: typography.titleMedium.copyWith(
                  fontSize: 16,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final HomePermission permission;
  final bool granted;
  final VoidCallback onAllow;

  const _PermissionRow({
    required this.permission,
    required this.granted,
    required this.onAllow,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final info = _infoFor(permission);

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: granted ? Colors.transparent : colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: granted
              ? Colors.transparent
              : colors.secondary.withValues(alpha: 0.8),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: granted ? colors.primary100 : colors.secondary100,
              shape: BoxShape.circle,
            ),
            child: AppSvgIcon(
              body: info.glyph,
              color: colors.textPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.title,
                  style: typography.titleMedium.copyWith(fontSize: 15.5, height: 20 / 15.5),
                ),
                Text(
                  info.subtitle,
                  style: typography.bodySmall.copyWith(fontSize: 12.5, height: 17 / 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (granted)
            Container(
              height: 34,
              padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
              decoration: BoxDecoration(
                color: colors.successLight,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSvgIcon(
                    body: '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
                    color: colors.success,
                    size: 14,
                    stroke: 3.2,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'On',
                    style: typography.labelLarge.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: colors.success,
                    ),
                  ),
                ],
              ),
            )
          else
            PressScale(
              scale: 0.95,
              onTap: onAllow,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'Allow',
                  style: typography.labelLarge.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static ({String title, String subtitle, String glyph}) _infoFor(
    HomePermission permission,
  ) {
    switch (permission) {
      case HomePermission.fullScreen:
        return (
          title: 'Full-screen alarms',
          subtitle: 'Shows as a small pop-up',
          glyph: '<path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5"/>',
        );
      case HomePermission.battery:
        return (
          title: 'Background activity',
          subtitle: 'Can pause on long trips',
          glyph: '<rect x="3" y="8" width="16" height="9" rx="2.5"/><path d="M21.5 11v3"/>',
        );
      case HomePermission.location:
        return (
          title: 'Location, all the time',
          subtitle: 'Detects arrival when closed',
          glyph: '<path d="M12 21s-7-6.2-7-11a7 7 0 0114 0c0 4.8-7 11-7 11z"/><circle cx="12" cy="10" r="2.4"/>',
        );
      case HomePermission.notifications:
        return (
          title: 'Notifications',
          subtitle: 'Distance and arrival alerts',
          glyph: '<path d="M6 17h12l-1.6-2.2V10a4.4 4.4 0 00-8.8 0v4.8L6 17z"/><path d="M10 20a2 2 0 004 0"/>',
        );
    }
  }
}
