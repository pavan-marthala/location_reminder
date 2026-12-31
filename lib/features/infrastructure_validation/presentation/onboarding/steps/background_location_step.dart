import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_button.dart';

import '../widgets/onboarding_banner.dart';
import '../widgets/onboarding_template.dart';

/// Step 2: "Allow all the time" location. Opens the location permission
/// screen; the flow moves on by itself once it is granted.
class BackgroundLocationStep extends StatelessWidget {
  final LocationPermission location;
  final VoidCallback onOpenSettings;

  const BackgroundLocationStep({
    super.key,
    required this.location,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final isPermanentlyDenied = location == LocationPermission.deniedForever;

    final Widget? notice = isPermanentlyDenied
        ? const OnboardingBanner(
            icon: Icons.warning_amber_rounded,
            text:
                'Location permission is permanently denied.\nPlease enable it from Settings.',
            isError: true,
          )
        : (location == LocationPermission.whileInUse
            ? const OnboardingBanner(
                icon: Icons.info_outline_rounded,
                text:
                    'Android is set to “While using the app”. Choose “Allow all the time” so reminders still trigger when your phone is locked or the app is closed.',
              )
            : null);

    return OnboardingTemplate(
      imagePath: 'assets/illustration_location.png',
      headline: 'Allow All The Time',
      description:
          'Background location access lets us detect your destination while the app is closed or your phone is locked.',
      perks: const [
        'Works while the phone is locked',
        'Detects arrival in the background',
        'Reliable geofence alarms',
      ],
      notice: notice,
      primaryAction: AppButton(
        text: 'Open Settings',
        color: context.appColors.primary,
        onPressed: onOpenSettings,
      ),
    );
  }
}
