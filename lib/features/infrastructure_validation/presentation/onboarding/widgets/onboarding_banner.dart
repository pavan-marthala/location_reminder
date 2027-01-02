import 'package:material_ui/material_ui.dart';

import 'onboarding_palette.dart';

/// A notice inside an onboarding step. [isError] switches to the error
/// colour, used for denied or permanently denied permissions.
class OnboardingBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  final OnboardingPalette palette;
  final bool isError;

  const OnboardingBanner({
    super.key,
    required this.icon,
    required this.text,
    required this.palette,
    this.isError = false,
  });

  static const _errorColor = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    final tone = isError ? _errorColor : palette.text;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: tone, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: tone,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
