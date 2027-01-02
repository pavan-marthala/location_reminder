import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';

import '../onboarding_step.dart';
import '../widgets/onboarding_action_button.dart';
import '../widgets/onboarding_banner.dart';
import '../widgets/onboarding_chip.dart';
import '../widgets/onboarding_palette.dart';
import '../widgets/onboarding_skip_button.dart';
import '../widgets/onboarding_template.dart';

/// Step 2: "Allow all the time" location. Opens the location permission
/// screen; the flow moves on by itself once it is granted.
class BackgroundLocationStep extends StatelessWidget {
  final LocationPermission location;
  final VoidCallback onOpenSettings;
  final VoidCallback onSkip;

  const BackgroundLocationStep({
    super.key,
    required this.location,
    required this.onOpenSettings,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalettes.allTheTime;
    final isPermanentlyDenied = location == LocationPermission.deniedForever;

    final Widget? notice = isPermanentlyDenied
        ? OnboardingBanner(
            icon: Icons.warning_amber_rounded,
            text:
                'Location permission is permanently denied.\nPlease enable it from Settings.',
            palette: palette,
            isError: true,
          )
        : (location == LocationPermission.whileInUse
              ? OnboardingBanner(
                  icon: Icons.info_outline_rounded,
                  text:
                      'Android is set to “While using the app”. Choose “Allow all the time” so reminders still trigger when your phone is locked or the app is closed.',
                  palette: palette,
                )
              : null);

    return OnboardingTemplate(
      palette: palette,
      step: OnboardingStep.locationAlways,
      svgAsset: 'assets/onboarding/alltime.svg',
      overlays: [
        Positioned(
          left: 26,
          top: 392,
          child: OnboardingChip(
            label: 'Screen locked',
            background: const Color(0xFFF3EBDD),
            foreground: const Color(0xFF14172E),
            leading: const Icon(
              Icons.lock_rounded,
              size: 16,
              color: Color(0xFF14172E),
            ),
          ),
        ),
        Positioned(
          right: 26,
          top: 344,
          child: OnboardingChip(
            label: 'Still tracking',
            background: const Color(0xFFBCD8C8),
            foreground: const Color(0xFF14172E),
            leading: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Color(0xFF14172E),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
      headline: 'Allow all\nthe time',
      description:
          'Android asks again here. Choose “Allow all the time” so alarms ring even when your phone is locked.',
      notice: notice,
      skipAction: OnboardingSkipButton(palette: palette, onPressed: onSkip),
      primaryAction: OnboardingActionButton(
        label: 'Open settings',
        palette: palette,
        onPressed: onOpenSettings,
      ),
    );
  }
}
