import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_button.dart';

import '../widgets/onboarding_banner.dart';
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

  const LocationStep({
    super.key,
    required this.location,
    required this.hasRequested,
    required this.onRequest,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isPermanentlyDenied = location == LocationPermission.deniedForever;
    final isDenied = location == LocationPermission.denied && hasRequested;

    final Widget? notice = isPermanentlyDenied
        ? const OnboardingBanner(
            icon: Icons.warning_amber_rounded,
            text:
                'Location permission is permanently denied.\nPlease enable it from Settings.',
            isError: true,
          )
        : isDenied
            ? const OnboardingBanner(
                icon: Icons.warning_amber_rounded,
                text: 'Location permission was denied.',
                isError: true,
              )
            : null;

    final String buttonText = isPermanentlyDenied
        ? 'Open Settings'
        : (isDenied ? 'Try Again' : 'Allow Location');

    return OnboardingTemplate(
      imagePath: 'assets/illustration_location.png',
      headline: isPermanentlyDenied || isDenied
          ? 'Location Access Required'
          : 'Allow Location Permission',
      description:
          'We monitor your location to detect when you are approaching your selected destination.',
      perks: const [
        'Detect arrival near destination',
        'Trigger geofence alarms',
        'Wake you at the right time',
      ],
      notice: notice,
      primaryAction: AppButton(
        text: buttonText,
        color: colors.primary,
        onPressed: isPermanentlyDenied ? onOpenSettings : onRequest,
      ),
    );
  }
}
