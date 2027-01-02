import 'package:material_ui/material_ui.dart';

/// Paints a dashed outline around a rounded rectangle, or around a circle
/// when [isCircle] is true. Flutter has no dashed border, so the path is
/// measured and drawn in short segments.
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final bool isCircle;
  final double dashLength;
  final double gapLength;

  const DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.radius = 20,
    this.isCircle = false,
    this.dashLength = 4,
    this.gapLength = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final inset = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height,
    ).deflate(strokeWidth / 2);
    final path = Path();
    if (isCircle) {
      path.addOval(inset);
    } else {
      path.addRRect(RRect.fromRectAndRadius(inset, Radius.circular(radius)));
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.radius != radius ||
      old.isCircle != isCircle ||
      old.dashLength != dashLength ||
      old.gapLength != gapLength;
}
