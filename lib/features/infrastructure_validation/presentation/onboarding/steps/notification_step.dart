import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../onboarding_step.dart';
import '../widgets/onboarding_action_button.dart';
import '../widgets/onboarding_palette.dart';
import '../widgets/onboarding_skip_button.dart';
import '../widgets/onboarding_template.dart';

/// Step 3: notification permission. Skip moves on to the background activity
/// step without granting anything.
class NotificationStep extends StatelessWidget {
  final VoidCallback onAllow;
  final VoidCallback onSkip;

  const NotificationStep({
    super.key,
    required this.onAllow,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalettes.notifications;
    return OnboardingTemplate(
      palette: palette,
      step: OnboardingStep.notifications,
      svgAsset: 'assets/onboarding/notifications.svg',
      overlays: [
        // Sample notification card, tilted as on the design.
        Positioned(
          left: 34,
          top: 378,
          width: 322,
          height: 88,
          child: Transform.rotate(
            angle: -4 * math.pi / 180,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              decoration: BoxDecoration(
                color: const Color(0xFFF3EBDD),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDDA463),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_rounded,
                      size: 22,
                      color: Color(0xFF14172E),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Central Station',
                          style: TextStyle(
                            color: Color(0xFF14172E),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '1.2 km away · 12 min left',
                          style: TextStyle(
                            color: Color(0xFF4A4D70),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Badge on the bell.
        Positioned(
          left: 258,
          top: 66,
          width: 52,
          height: 52,
          child: Container(
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFF14172E),
              shape: BoxShape.circle,
            ),
            child: const Text(
              '1',
              style: TextStyle(
                color: Color(0xFFF6F1E7),
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
      headline: 'Stay on track',
      description:
          'See how far each stop is without opening the app, and get alerted the moment you arrive.',
      skipAction: OnboardingSkipButton(palette: palette, onPressed: onSkip),
      primaryAction: OnboardingActionButton(
        label: 'Allow notifications',
        palette: palette,
        onPressed: onAllow,
      ),
    );
  }
}
