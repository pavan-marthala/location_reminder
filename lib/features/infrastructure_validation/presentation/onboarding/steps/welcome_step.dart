import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_button.dart';

import '../widgets/onboarding_template.dart';

/// Step 0: what the app does.
class WelcomeStep extends StatelessWidget {
  final VoidCallback onContinue;

  const WelcomeStep({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplate(
      imagePath: 'assets/illustration_welcome.png',
      headline: 'Never Miss Your Stop Again',
      description:
          'Set a destination and get alerted automatically when you are near your stop, station, office, or any location.',
      primaryAction: AppButton(
        text: 'Continue',
        color: context.appColors.primary,
        onPressed: onContinue,
      ),
    );
  }
}
