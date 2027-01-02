import 'package:material_ui/material_ui.dart';

import '../onboarding_step.dart';
import '../widgets/onboarding_action_button.dart';
import '../widgets/onboarding_chip.dart';
import '../widgets/onboarding_palette.dart';
import '../widgets/onboarding_skip_button.dart';
import '../widgets/onboarding_template.dart';

/// Step 5: battery-optimisation exemption (Android). Only launches the system
/// request; the outcome is read back from the OS, not assumed.
class BackgroundActivityStep extends StatelessWidget {
  final bool isBusy;
  final VoidCallback onAllow;
  final VoidCallback onSkip;

  const BackgroundActivityStep({
    super.key,
    required this.isBusy,
    required this.onAllow,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalettes.background;
    return OnboardingTemplate(
      palette: palette,
      step: OnboardingStep.backgroundActivity,
      svgAsset: 'assets/onboarding/background.svg',
      overlays: [
        Positioned(
          left: 26,
          top: 352,
          child: const OnboardingChip(
            label: 'Unrestricted',
            background: Color(0xFFF6F1E7),
            foreground: Color(0xFF14172E),
            leading: Icon(
              Icons.check_rounded,
              size: 16,
              color: Color(0xFF2F7D5E),
            ),
          ),
        ),
        Positioned(
          right: 26,
          top: 410,
          child: const OnboardingChip(
            label: 'Always on',
            background: Color(0xFF14172E),
            foreground: Color(0xFFF3EBDD),
            leading: Icon(
              Icons.bolt_rounded,
              size: 16,
              color: Color(0xFFDDA463),
            ),
          ),
        ),
      ],
      headline: 'Keep tracking in\nthe background',
      description:
          'Some phones pause apps to save battery. Choose “Unrestricted” so your alarm still rings on long trips.',
      skipAction: OnboardingSkipButton(palette: palette, onPressed: onSkip),
      primaryAction: OnboardingActionButton(
        label: 'Open battery settings',
        palette: palette,
        onPressed: isBusy ? null : onAllow,
        isLoading: isBusy,
      ),
    );
  }
}
