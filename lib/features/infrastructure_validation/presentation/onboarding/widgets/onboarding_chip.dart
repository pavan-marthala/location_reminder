import 'package:material_ui/material_ui.dart';

import 'dashed_border_painter.dart';

/// A small status label placed over an onboarding illustration. A granted
/// permission gets a filled chip; a missing one gets a dashed outline.
class OnboardingChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final Widget? leading;

  /// Draws a dashed outline instead of a fill, used for permissions not yet
  /// granted.
  final bool outlined;

  const OnboardingChip({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.leading,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: 38,
      padding: EdgeInsets.only(left: leading != null ? 8 : 14, right: 14),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : background,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 13.5,
              fontWeight: outlined ? FontWeight.w700 : FontWeight.w800,
            ),
          ),
        ],
      ),
    );

    if (!outlined) return content;
    // The dashed outline is its own layer behind the content, sized to the
    // chip, so the leading mark and the label keep their padding.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: DashedBorderPainter(
              color: foreground.withValues(alpha: 0.5),
              radius: 19,
            ),
          ),
        ),
        content,
      ],
    );
  }
}
