import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_sheet.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';

/// Opens the "Snooze alarm" sheet over the alarm screen. It returns the chosen
/// snooze length, or null if the user cancels or taps outside the sheet.
Future<Duration?> showAlarmSnoozeSheet(BuildContext context) {
  final colors = context.appColors;
  return showAppSheet<Duration>(
    context,
    scrimColor: colors.black.withValues(alpha: 0.55),
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
    builder: (_) => const _SnoozeOptions(),
  );
}

class _SnoozeOptions extends StatelessWidget {
  const _SnoozeOptions();

  static final _timeFormat = DateFormat('h:mm a');

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final now = DateTime.now();

    final options = <Duration>[
      if (kDebugMode) const Duration(seconds: 10),
      const Duration(minutes: 2),
      const Duration(minutes: 5),
      const Duration(minutes: 10),
    ];

    // Debug builds only: a 10-second snooze for testing the ring loop.
    String label(Duration d) => d.inSeconds < 60
        ? 'Snooze for ${d.inSeconds} seconds (Debug)'
        : 'Snooze for ${d.inMinutes} minutes';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Text(
          'Snooze alarm',
          textAlign: TextAlign.center,
          style: typography.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.48,
            color: colors.textPrimary,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
          child: Text(
            'It will ring again, even if you are still away.',
            textAlign: TextAlign.center,
            style: typography.bodySmall.copyWith(
              fontSize: 13.5,
              color: colors.textSecondary,
            ),
          ),
        ),
        for (var i = 0; i < options.length; i++)
          RevealIn(
            delay: Duration(milliseconds: 300 + 80 * i),
            duration: const Duration(milliseconds: 450),
            child: _SnoozeRow(
              label: label(options[i]),
              time: _timeFormat.format(now.add(options[i])),
              showTopBorder: i > 0,
              onTap: () => Navigator.of(context).pop(options[i]),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: PressScale(
            scale: 0.95,
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primary100,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Text(
                'Cancel',
                style: typography.bodyLarge.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SnoozeRow extends StatelessWidget {
  final String label;
  final String time;
  final bool showTopBorder;
  final VoidCallback onTap;

  const _SnoozeRow({
    required this.label,
    required this.time,
    required this.showTopBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    return PressScale(
      scale: 0.95,
      onTap: onTap,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: Border(
            top: showTopBorder
                ? BorderSide(color: colors.textPrimary.withValues(alpha: 0.09))
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primary100,
                shape: BoxShape.circle,
              ),
              child: AppSvgIcon(
                body: AppIconPaths.snooze,
                color: colors.primary,
                size: 22,
                stroke: 2.2,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: typography.bodyLarge.copyWith(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ),
            Text(
              time,
              style: typography.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
