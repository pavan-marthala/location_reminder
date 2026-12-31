import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_button.dart';

import '../widgets/onboarding_banner.dart';
import '../widgets/onboarding_template.dart';

/// Step 6: final step. Starts the app only when location is "Allow all the
/// time" and background activity is allowed; otherwise it says what is
/// missing and offers the matching action.
class FinishStep extends StatelessWidget {
  final LocationPermission location;
  final bool batteryExempt;
  final bool isBusy;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback onAllowBackground;
  final VoidCallback onStart;

  const FinishStep({
    super.key,
    required this.location,
    required this.batteryExempt,
    required this.isBusy,
    required this.onOpenLocationSettings,
    required this.onAllowBackground,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final needsLocation = location != LocationPermission.always;
    final needsBattery = !batteryExempt;
    final blocked = needsLocation || needsBattery;

    return OnboardingTemplate(
      imagePath: 'assets/illustration_completion.png',
      headline: blocked ? 'One Last Step' : 'You’re Ready To Go',
      description: blocked
          ? 'Android can only keep location monitoring alive while the phone is idle if background access and battery rules allow it.'
          : 'Create your first destination reminder and never miss your stop again.',
      perks: const [
        'Play Services geofence monitoring',
        'Works while the phone is locked',
        'Optional OEM battery protection available',
      ],
      notice: blocked
          ? OnboardingBanner(
              icon: needsLocation
                  ? Icons.location_off_rounded
                  : Icons.battery_alert_rounded,
              text: needsLocation
                  ? 'Location access must be set to “Allow all the time”.'
                  : 'Battery optimisation is still restricting background monitoring.',
            )
          : null,
      primaryAction: Column(
        children: [
          if (needsLocation) ...[
            AppButton(
              width: double.infinity,
              text: 'Open Location Settings',
              color: colors.primary,
              onPressed: onOpenLocationSettings,
            ),
            const SizedBox(height: 12),
          ],
          if (needsBattery) ...[
            AppButton(
              width: double.infinity,
              text: 'Allow Background Activity',
              color: colors.primary,
              isLoading: isBusy,
              onPressed: isBusy ? null : onAllowBackground,
            ),
            const SizedBox(height: 12),
          ],
          AppButton(
            width: double.infinity,
            text: 'Start Using App',
            color: blocked ? colors.card : colors.primary,
            textStyle: blocked
                ? TextStyle(
                    color: colors.textTertiary,
                    fontWeight: FontWeight.bold,
                  )
                : null,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}
