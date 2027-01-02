import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../onboarding_step.dart';
import '../widgets/onboarding_action_button.dart';
import '../widgets/onboarding_banner.dart';
import '../widgets/onboarding_chip.dart';
import '../widgets/onboarding_palette.dart';
import '../widgets/onboarding_skip_button.dart';
import '../widgets/onboarding_template.dart';

/// Step 1: ask for location while the app is in use.
///
/// [hasRequested] is true once the user has tapped the request button, so a
/// denial shows the denied notice only after the system answered.
class LocationStep extends StatelessWidget {
  final LocationPermission location;
  final bool hasRequested;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;
  final VoidCallback onSkip;

  const LocationStep({
    super.key,
    required this.location,
    required this.hasRequested,
    required this.onRequest,
    required this.onOpenSettings,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalettes.location;
    final isPermanentlyDenied = location == LocationPermission.deniedForever;
    final isDenied = location == LocationPermission.denied && hasRequested;
    final needsAttention = isPermanentlyDenied || isDenied;

    final Widget? notice = isPermanentlyDenied
        ? OnboardingBanner(
            icon: Icons.warning_amber_rounded,
            text:
                'Location permission is permanently denied.\nPlease enable it from Settings.',
            palette: palette,
            isError: true,
          )
        : isDenied
        ? OnboardingBanner(
            icon: Icons.warning_amber_rounded,
            text: 'Location permission was denied.',
            palette: palette,
            isError: true,
          )
        : null;

    final String buttonText = isPermanentlyDenied
        ? 'Open settings'
        : (isDenied ? 'Try again' : 'Allow location');

    return OnboardingTemplate(
      palette: palette,
      step: OnboardingStep.locationWhileInUse,
      svgAsset: 'assets/onboarding/location.svg',
      overlays: [
        Positioned(
          left: 205,
          top: 182,
          child: const OnboardingChip(
            label: '2.4 km',
            background: Color(0xFFDDA463),
            foreground: Color(0xFF14172E),
          ),
        ),
        Positioned(
          left: 112,
          top: 292,
          child: OnboardingChip(
            label: 'You are here',
            background: const Color(0xFFF6F1E7),
            foreground: const Color(0xFF14172E),
            leading: const Icon(
              Icons.location_on_rounded,
              size: 16,
              color: Color(0xFF2E3B86),
            ),
          ),
        ),
      ],
      headline: needsAttention
          ? 'Location access\nrequired'
          : 'Allow location\naccess',
      description:
          'We use your location to measure the distance to each stop and notice the moment you arrive.',
      notice: notice,
      skipAction: OnboardingSkipButton(palette: palette, onPressed: onSkip),
      primaryAction: OnboardingActionButton(
        label: buttonText,
        palette: palette,
        onPressed: isPermanentlyDenied ? onOpenSettings : onRequest,
      ),
    );
  }
}
