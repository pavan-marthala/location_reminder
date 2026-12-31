import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';

/// A notice inside an onboarding step. [isError] switches to the error
/// colour, used for denied or permanently denied permissions.
class OnboardingBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isError;

  const OnboardingBanner({
    super.key,
    required this.icon,
    required this.text,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final tone = isError ? colors.error : colors.primary;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: tone, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: typography.bodySmall.copyWith(
                color: isError ? colors.error : colors.textPrimary,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
