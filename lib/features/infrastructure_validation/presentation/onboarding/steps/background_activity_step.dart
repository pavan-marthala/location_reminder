import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_button.dart';

import '../widgets/onboarding_banner.dart';
import '../widgets/onboarding_template.dart';

/// Step 5: battery-optimisation exemption (Android). Only launches the system
/// request; the outcome is read back from the OS, not assumed.
class BackgroundActivityStep extends StatelessWidget {
  final bool isBusy;
  final VoidCallback onAllow;

  const BackgroundActivityStep({
    super.key,
    required this.isBusy,
    required this.onAllow,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplate(
      imagePath: 'assets/illustration_completion.png',
      headline: 'One Last Step',
      description:
          'Android can only keep location monitoring alive while the phone is idle if background access and battery rules allow it.',
      perks: const [
        'Play Services geofence monitoring',
        'Works while the phone is locked',
        'Optional OEM battery protection available',
      ],
      notice: const OnboardingBanner(
        icon: Icons.battery_alert_rounded,
        text:
            'Battery optimisation is still restricting background monitoring.',
      ),
      primaryAction: AppButton(
        width: double.infinity,
        text: 'Allow Background Activity',
        color: context.appColors.primary,
        isLoading: isBusy,
        onPressed: isBusy ? null : onAllow,
      ),
    );
  }
}
