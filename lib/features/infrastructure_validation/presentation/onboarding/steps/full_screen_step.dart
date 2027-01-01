import 'package:material_ui/material_ui.dart';

import '../onboarding_step.dart';
import '../widgets/onboarding_action_button.dart';
import '../widgets/onboarding_palette.dart';
import '../widgets/onboarding_skip_button.dart';
import '../widgets/onboarding_template.dart';

/// Step 4: full-screen notification access (Android). Opens the system
/// special-access page; the flow moves on once it is allowed.
class FullScreenStep extends StatelessWidget {
  final VoidCallback onAllow;
  final VoidCallback onSkip;

  const FullScreenStep({
    super.key,
    required this.onAllow,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalettes.fullScreen;
    return OnboardingTemplate(
      palette: palette,
      step: OnboardingStep.fullScreen,
      svgAsset: 'assets/onboarding/fullscreen.svg',
      overlays: [
        // The "slide to stop" control from the design, drawn as a preview.
        Positioned(
          left: 118,
          top: 432,
          width: 154,
          height: 48,
          child: Container(
            padding: const EdgeInsets.only(left: 6, right: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF14172E),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDDA463),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Color(0xFF14172E),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Slide to stop',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFFF3EBDD),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      headline: 'Full-screen\nalarms',
      description:
          'Let alarms take over the lock screen so you can’t sleep through. Without it, you get a small pop-up.',
      skipAction: OnboardingSkipButton(palette: palette, onPressed: onSkip),
      primaryAction: OnboardingActionButton(
        label: 'Allow full-screen alarms',
        palette: palette,
        onPressed: onAllow,
      ),
    );
  }
}
