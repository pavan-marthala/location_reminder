import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/app_routing_notifier.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_radial_background.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';

/// The splash screen, laid out and animated from the splash design.
///
/// It waits at least 1.5s for branding, then starts the routing notifier,
/// which checks permissions and redirects.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final stopwatch = Stopwatch()..start();

    // Enforce a minimum display time of 1.5 seconds for branding and smooth transition
    final elapsed = stopwatch.elapsedMilliseconds;
    const minDuration = 1500;
    if (elapsed < minDuration) {
      await Future.delayed(Duration(milliseconds: minDuration - elapsed));
    }

    // Trigger routing notifier initialization which checks permissions and redirects automatically
    await getIt<AppRoutingNotifier>().initialize();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final white = colors.white;

    return Scaffold(
      body: AppRadialBackground(
        center: const Alignment(0, -0.16),
        child: Stack(
          children: [
            // Four rings expand from the logo, staggered by 0.9s.
            for (final delay in [300, 1200, 2100, 3000])
              Positioned(
                left: 95,
                top: 252,
                child: RippleRing(
                  size: 200,
                  color: colors.secondary.withValues(alpha: 0.85),
                  borderWidth: 1.5,
                  period: const Duration(milliseconds: 3600),
                  delay: Duration(milliseconds: delay),
                ),
              ),
            // Dashed orbit, turning slowly.
            Positioned(
              left: 73,
              top: 230,
              width: 244,
              height: 244,
              child: Spin(
                period: const Duration(seconds: 46),
                child: CustomPaint(
                  size: const Size(244, 244),
                  painter: _DashedRingPainter(color: white.withValues(alpha: 0.22)),
                ),
              ),
            ),
            // A honey dot that circles the orbit every 9s.
            Positioned(
              left: 73,
              top: 230,
              width: 244,
              height: 244,
              child: Spin(
                period: const Duration(seconds: 9),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 116,
                      top: -6,
                      width: 12,
                      height: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.secondary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colors.secondary.withValues(alpha: 0.9),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // The logo: the circle pops in, breathes, and the pin drops into it.
            Positioned(
              left: 147,
              top: 304,
              width: 96,
              height: 96,
              child: PopIn(
                delay: const Duration(milliseconds: 100),
                duration: const Duration(milliseconds: 900),
                child: PulseShadow(
                  color: colors.secondary,
                  radius: 48,
                  minSpread: 12,
                  maxSpread: 24,
                  minAlpha: 0.2,
                  maxAlpha: 0.05,
                  period: const Duration(milliseconds: 2800),
                  delay: const Duration(milliseconds: 1200),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.secondary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: DropIn(
                      delay: const Duration(milliseconds: 550),
                      child: AppSvgIcon(
                        body: AppIconPaths.mapPin,
                        color: colors.black,
                        size: 44,
                        stroke: 2.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 470,
              child: RevealIn(
                delay: const Duration(milliseconds: 800),
                duration: const Duration(milliseconds: 800),
                child: Text(
                  'Location\nReminder',
                  textAlign: TextAlign.center,
                  style: typography.displaySmall.copyWith(
                    fontSize: 40,
                    height: 42 / 40,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.2,
                    color: white,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 568,
              child: RevealIn(
                delay: const Duration(milliseconds: 1100),
                duration: const Duration(milliseconds: 800),
                child: Text(
                  'Sleep on the way. We’ll wake you at your stop.',
                  textAlign: TextAlign.center,
                  style: typography.bodyMedium.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    fontWeight: FontWeight.w600,
                    color: white.withValues(alpha: 0.74),
                  ),
                ),
              ),
            ),
            // Indeterminate progress bar at the bottom.
            Positioned(
              left: 135,
              bottom: 72,
              width: 120,
              height: 4,
              child: RevealIn(
                delay: const Duration(milliseconds: 1300),
                duration: const Duration(milliseconds: 600),
                offsetY: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: ColoredBox(
                    color: white.withValues(alpha: 0.18),
                    child: Stack(
                      children: [
                        // The bar is 45% of the track, and it slides from
                        // -100% to 260% of its own width.
                        Positioned(
                          left: 0,
                          top: 0,
                          width: 54,
                          height: 4,
                          child: LoopIn(
                            period: const Duration(milliseconds: 1400),
                            builder: (context, t) {
                              final e = Curves.easeInOut.transform(t);
                              return Transform.translate(
                                offset: Offset(54 * (-1 + 3.6 * e), 0),
                                child: ColoredBox(color: colors.secondary),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A thin circle drawn as short arcs, for the design's dashed orbit
/// (`stroke-dasharray: 3 9`, radius 121, 1.5px stroke).
class _DashedRingPainter extends CustomPainter {
  static const _radius = 121.0;
  static const _dash = 3.0;
  static const _gap = 9.0;

  final Color color;

  const _DashedRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: _radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color;
    final circumference = 2 * math.pi * _radius;
    final count = (circumference / (_dash + _gap)).floor();
    // Angles are in radians, measured from 3 o'clock like SVG circles.
    for (var i = 0; i < count; i++) {
      final start = i * (_dash + _gap) / _radius;
      canvas.drawArc(rect, start, _dash / _radius, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color;
}
