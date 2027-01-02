import 'package:material_ui/material_ui.dart';

import 'onboarding_palette.dart';

/// The pill-shaped primary button used on every onboarding screen. It shows a
/// spinner in place of the arrow while [isLoading].
class OnboardingActionButton extends StatelessWidget {
  final String label;
  final OnboardingPalette palette;
  final VoidCallback? onPressed;
  final bool isLoading;

  const OnboardingActionButton({
    super.key,
    required this.label,
    required this.palette,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: Material(
        color: palette.actionBackground,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.only(left: 28, right: 9),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.actionForeground,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: palette.actionIconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: isLoading
                      ? Padding(
                          padding: const EdgeInsets.all(11),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: palette.actionIconForeground,
                          ),
                        )
                      : Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: palette.actionIconForeground,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
