import 'package:material_ui/material_ui.dart';

import '../onboarding_step.dart';
import '../widgets/onboarding_action_button.dart';
import '../widgets/onboarding_chip.dart';
import '../widgets/onboarding_palette.dart';
import '../widgets/onboarding_template.dart';

/// Step 0: what the app does.
class WelcomeStep extends StatelessWidget {
  final VoidCallback onContinue;

  const WelcomeStep({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalettes.welcome;
    return OnboardingTemplate(
      palette: palette,
      step: OnboardingStep.welcome,
      svgAsset: 'assets/onboarding/welcome.svg',
      overlays: [
        Positioned(
          left: 26,
          top: 62,
          child: OnboardingChip(
            label: 'Central Station',
            background: const Color(0xFFF6F1E7),
            foreground: const Color(0xFF14172E),
            leading: const Icon(
              Icons.location_on_rounded,
              size: 16,
              color: Color(0xFF2E3B86),
            ),
          ),
        ),
        Positioned(
          right: 26,
          top: 330,
          child: const OnboardingChip(
            label: '1.2 km away',
            background: Color(0xFFDDA463),
            foreground: Color(0xFF14172E),
          ),
        ),
      ],
      headline: 'Never miss your\nstop again',
      description:
          "Pick a destination and we'll sound the alarm the moment you get there. Sleep, read, relax.",
      primaryAction: OnboardingActionButton(
        label: 'Get started',
        palette: palette,
        onPressed: onContinue,
      ),
    );
  }
}
