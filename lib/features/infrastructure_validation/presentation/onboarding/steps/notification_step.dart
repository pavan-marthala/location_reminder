import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_button.dart';

import '../widgets/onboarding_template.dart';

/// Step 3: notification permission. "Skip For Now" moves on to the
/// background activity step without granting anything.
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
    final colors = context.appColors;
    final typography = context.appTypography;

    return OnboardingTemplate(
      imagePath: 'assets/illustration_notification.png',
      headline: 'Stay Updated',
      description:
          'Notifications help us alert you when alarms trigger and provide important updates.',
      perks: const [
        'Alarm notifications',
        'Reminder updates',
        'Monitoring status',
      ],
      primaryAction: AppButton(
        text: 'Allow Notifications',
        color: colors.primary,
        onPressed: onAllow,
      ),
      secondaryAction: TextButton(
        onPressed: onSkip,
        child: Text(
          'Skip For Now',
          style: typography.button.copyWith(
            color: colors.textTertiary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
