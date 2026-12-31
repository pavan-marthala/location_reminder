import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/utils/app_button.dart';

import '../widgets/onboarding_banner.dart';
import '../widgets/onboarding_template.dart';

/// Step 4: full-screen notification access (Android). Opens the system
/// special-access page; the flow moves on once it is allowed.
class FullScreenStep extends StatelessWidget {
  final VoidCallback onAllow;
  final VoidCallback onSkip;

  const FullScreenStep({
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
      headline: 'Full-Screen Alarms',
      description:
          'Alarms take over the lock screen so you never miss them. Allow full-screen notifications next — Android keeps this in special app access.',
      notice: const OnboardingBanner(
        icon: Icons.fullscreen_rounded,
        text:
            'Full-screen alarm display is not allowed yet. Without it, alarms only show as small notifications.',
      ),
      primaryAction: AppButton(
        text: 'Allow Full-Screen Notifications',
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
