import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';

/// A full-bleed elliptical radial gradient, as the designs paint it:
/// `radial-gradient(rx ry at X Y, stop 0%, ... stop 100%)` over an optional
/// solid [base] colour.
///
/// By default it is the alarm and splash gradient
/// (`radial-gradient(120% 60% at 50% 30%, top, mid 55%, bottom)`), and
/// [AppScaffold] is not used for these screens. Other screens pass their own
/// [colors] and [stops]. [center] is the CSS `at X Y` position as an
/// [Alignment], so 30% from the top is `Alignment(0, -0.4)`. The ellipse radii
/// are fractions of the width ([radiusX]) and height ([radiusY]).
///
/// It is drawn with a CustomPainter because [RadialGradient] cannot be
/// elliptical.
class AppRadialBackground extends StatelessWidget {
  final Alignment center;
  final Widget child;
  final double radiusX;
  final double radiusY;
  final List<Color>? colors;
  final List<double>? stops;
  final Color? base;

  const AppRadialBackground({
    super.key,
    required this.center,
    required this.child,
    this.radiusX = 1.2,
    this.radiusY = 0.6,
    this.colors,
    this.stops,
    this.base,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.appColors;
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _RadialPainter(
            center: center,
            radiusX: radiusX,
            radiusY: radiusY,
            colors: colors ?? [palette.alarmTop, palette.alarmMid, palette.alarmBottom],
            stops: stops ?? const [0, 0.55, 1],
            base: base,
          ),
        ),
        child,
      ],
    );
  }
}

class _RadialPainter extends CustomPainter {
  final Alignment center;
  final double radiusX;
  final double radiusY;
  final List<Color> colors;
  final List<double> stops;
  final Color? base;

  const _RadialPainter({
    required this.center,
    required this.radiusX,
    required this.radiusY,
    required this.colors,
    required this.stops,
    required this.base,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (base != null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = base!);
    }
    final cx = (center.x + 1) / 2 * size.width;
    final cy = (center.y + 1) / 2 * size.height;
    final rx = radiusX * size.width;
    final ry = radiusY * size.height;

    // Work in a unit-circle space centred on the gradient, so the shader is a
    // plain circular gradient that the scale turns into an ellipse.
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(rx, ry);
    final shader = RadialGradient(
      colors: colors,
      stops: stops,
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
    // Cover the whole canvas in the scaled space. The gradient's last colour
    // extends beyond the ellipse, as in CSS.
    final area = Rect.fromLTRB(
      -cx / rx,
      -cy / ry,
      (size.width - cx) / rx,
      (size.height - cy) / ry,
    );
    canvas.drawRect(area, Paint()..shader = shader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RadialPainter old) =>
      old.center != center ||
      old.radiusX != radiusX ||
      old.radiusY != radiusY ||
      old.base != base ||
      !_sameColors(old.colors, colors) ||
      !_sameStops(old.stops, stops);

  static bool _sameColors(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _sameStops(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
