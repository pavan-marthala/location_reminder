import 'package:material_ui/material_ui.dart';

import 'onboarding_palette.dart';

/// The small pill at the top right that skips a step or the whole flow.
class OnboardingSkipButton extends StatelessWidget {
  final String label;
  final OnboardingPalette palette;
  final VoidCallback onPressed;

  const OnboardingSkipButton({
    super.key,
    this.label = 'Skip',
    required this.palette,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.skipBackground,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onPressed,
        child: SizedBox(
          height: 36,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: palette.skipForeground,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
