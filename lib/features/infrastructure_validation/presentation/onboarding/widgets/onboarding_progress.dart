import 'package:material_ui/material_ui.dart';

import 'onboarding_palette.dart';

/// Top progress bar: one segment per step. The current segment is wider.
/// Completed and current segments use the accent colour; upcoming ones are
/// faded text colour.
class OnboardingProgress extends StatelessWidget {
  final int current;
  final int total;
  final OnboardingPalette palette;

  const OnboardingProgress({
    super.key,
    required this.current,
    required this.total,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (index) {
        final isReached = index <= current;
        final isCurrent = index == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: isCurrent ? 34 : 18,
          height: 4,
          margin: EdgeInsets.only(right: index == total - 1 ? 0 : 5),
          decoration: BoxDecoration(
            color: isReached
                ? palette.accent
                : palette.text.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}
