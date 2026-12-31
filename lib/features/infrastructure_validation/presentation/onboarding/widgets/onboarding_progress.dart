import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';

/// Top progress bar: one segment per step, completed, current or upcoming.
class OnboardingProgress extends StatelessWidget {
  final int current;
  final int total;

  const OnboardingProgress({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: List.generate(total, (index) {
        final isCompleted = index < current;
        final isActive = index == current;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 5,
            decoration: BoxDecoration(
              color: isCompleted
                  ? colors.primary
                  : isActive
                      ? colors.primary.withValues(alpha: 0.5)
                      : colors.white.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }
}
