import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';

/// The empty-state illustration, drawn in code so its loops can run.
///
/// Geometry is the design's 390 x 330 SVG. The loops match its CSS:
/// the pin floats over 3.4s, its shadow pulses over the same 3.4s, a ring
/// ripples over 3.2s, and a dot bobs over 2.6s.
class EmptyRemindersIllustration extends StatefulWidget {
  const EmptyRemindersIllustration({super.key});

  @override
  State<EmptyRemindersIllustration> createState() =>
      _EmptyRemindersIllustrationState();
}

class _EmptyRemindersIllustrationState extends State<EmptyRemindersIllustration>
    with TickerProviderStateMixin {
  late final AnimationController _ring;
  late final AnimationController _float;
  late final AnimationController _dot;

  @override
  void initState() {
    super.initState();
    _ring = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))
      ..repeat();
    _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400))
      ..repeat();
    _dot = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
      ..repeat();
  }

  @override
  void dispose() {
    _ring.dispose();
    _float.dispose();
    _dot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AspectRatio(
      aspectRatio: 390 / 330,
      child: CustomPaint(
        painter: _IllustrationPainter(
          ring: _ring,
          float: _float,
          dot: _dot,
          ink: colors.textPrimary,
          navy: colors.primary,
          amber: colors.secondary,
          amberShadow: colors.secondary200,
          surface: colors.background,
          green: colors.success,
        ),
      ),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  final Animation<double> ring;
  final Animation<double> float;
  final Animation<double> dot;
  final Color ink;
  final Color navy;
  final Color amber;
  final Color amberShadow;
  final Color surface;
  final Color green;

  _IllustrationPainter({
    required this.ring,
    required this.float,
    required this.dot,
    required this.ink,
    required this.navy,
    required this.amber,
    required this.amberShadow,
    required this.surface,
    required this.green,
  }) : super(repaint: Listenable.merge([ring, float, dot]));

  /// 0 to 1 to 0 over one cycle, the shape of a CSS `0%,100%` to `50%` keyframe.
  static double _triangle(double t) => t < 0.5 ? t * 2 : (1 - t) * 2;

  static double _easeInOut(double v) => Curves.easeInOut.transform(v);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 390, size.height / 330);

    final floatEase = _easeInOut(_triangle(float.value));

    // Guide rings: a solid ellipse and a dotted one.
    final guide = Paint()
      ..color = ink.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final outer = Path()
      ..addOval(Rect.fromCenter(center: const Offset(195, 250), width: 300, height: 88));
    canvas.drawPath(outer, guide);
    final inner = Path()
      ..addOval(Rect.fromCenter(center: const Offset(195, 250), width: 208, height: 60));
    _drawDashed(
      canvas,
      inner,
      guide..strokeCap = StrokeCap.round,
      dash: 2,
      gap: 8,
    );

    // Ripple ring under the pin: scale 1 to 3.4, opacity 0.8 to 0, ease-out.
    final rippleEase = Curves.easeOut.transform(ring.value);
    canvas.save();
    canvas.translate(195, 250);
    canvas.scale(1 + 2.4 * rippleEase);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 116, height: 32),
      Paint()
        ..color = amber.withValues(alpha: 0.8 * (1 - rippleEase))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.restore();

    // Shadow under the pin: scale 1 to 0.78 and opacity 1 to 0.6, together.
    canvas.save();
    canvas.translate(195, 250);
    canvas.scale(1 - 0.22 * floatEase);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 116, height: 32),
      Paint()..color = amberShadow.withValues(alpha: 1 - 0.4 * floatEase),
    );
    canvas.restore();

    // The pin, floating up to 10px.
    canvas.save();
    canvas.translate(0, -10 * floatEase);
    canvas.save();
    canvas.translate(10, 10);
    canvas.drawPath(
      _pinPath(),
      Paint()
        ..color = ink.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.restore();
    canvas.drawPath(_pinPath(), Paint()..color = navy);
    canvas.drawCircle(const Offset(195, 128), 29, Paint()..color = surface);
    canvas.drawCircle(const Offset(195, 128), 11, Paint()..color = amber);
    canvas.restore();

    // Dotted route from the bottom left, with its start marker.
    final route = Path()
      ..moveTo(28, 300)
      ..cubicTo(80, 306, 120, 286, 146, 268);
    _drawDashed(
      canvas,
      route,
      Paint()
        ..color = ink.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
      dash: 0.1,
      gap: 9,
    );
    canvas.drawCircle(const Offset(28, 300), 6, Paint()..color = ink.withValues(alpha: 0.55));

    // Bobbing dot, top left.
    final dotOffset = -6 * _easeInOut(_triangle(dot.value));
    canvas.drawCircle(Offset(64, 70 + dotOffset), 11, Paint()..color = amber);

    // Static accents.
    canvas.drawCircle(
      const Offset(328, 92),
      9,
      Paint()
        ..color = navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final plus = Paint()
      ..color = green.withValues(alpha: 0.6)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(322, 200), const Offset(338, 200), plus);
    canvas.drawLine(const Offset(330, 192), const Offset(330, 208), plus);

    canvas.restore();
  }

  /// The pin outline, from the design's path data.
  static Path _pinPath() {
    return Path()
      ..moveTo(195, 250)
      ..cubicTo(158, 206, 128, 172, 128, 128)
      ..arcToPoint(
        const Offset(262, 128),
        radius: const Radius.circular(67),
        largeArc: true,
        clockwise: true,
      )
      ..cubicTo(262, 172, 233, 206, 195, 250)
      ..close();
  }

  /// Strokes [path] as dashes of [dash] length with [gap] between them.
  /// A dash of 0.1 with round caps draws dots, like the design's dotted route.
  static void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IllustrationPainter oldDelegate) => false;
}
