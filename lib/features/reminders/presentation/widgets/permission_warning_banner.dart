import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';

/// Amber warning card shown on Home while permissions are off. Tapping it
/// (or "Fix now") opens the missing-permissions sheet.
class PermissionWarningBanner extends StatelessWidget {
  final int missingCount;
  final VoidCallback onFix;

  const PermissionWarningBanner({
    super.key,
    required this.missingCount,
    required this.onFix,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final plural = missingCount == 1 ? 'permission is' : 'permissions are';

    return PressScale(
      scale: 0.975,
      onTap: onFix,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: colors.secondary100,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: colors.secondary.withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: AppSvgIcon(
                    body: '<path d="M12 4l9.5 16.5h-19z"/><path d="M12 10v4.5M12 17.4v.2"/>',
                    color: colors.textPrimary,
                    size: 21,
                    stroke: 2.3,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reminders may not ring on time',
                        style: typography.titleMedium.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$missingCount $plural off. Without them, alarms can be late or silent.',
                        style: typography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13,
                          color: colors.brown,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 52),
              child: PressScale(
                scale: 0.95,
                onTap: onFix,
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.textPrimary,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    'Fix now',
                    style: typography.labelLarge.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: colors.card,
                    ),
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
