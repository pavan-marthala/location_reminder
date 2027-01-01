import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Easing curves copied from the designs' CSS.
/// `cubic-bezier(.2,.8,.2,1)`: entrance reveals.
const designEnter = Cubic(0.2, 0.8, 0.2, 1);

/// `cubic-bezier(.3,1.5,.5,1)`: switch knob, with a small overshoot.
const designSpring = Cubic(0.3, 1.5, 0.5, 1);

/// `cubic-bezier(.2,.9,.25,1)`: bottom sheets sliding up.
const designSheet = Cubic(0.2, 0.9, 0.25, 1);

/// Fades and slides a child up into place, like the designs' `up` keyframes
/// (opacity 0 to 1, translateY 20px to 0). Starts after [delay] and keeps the
/// start state until then, like CSS `animation-fill-mode: backwards`.
class RevealIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  const RevealIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.offsetY = 20,
  });

  @override
  State<RevealIn> createState() => _RevealInState();
}

class _RevealInState extends State<RevealIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _timer = Timer(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _controller, curve: designEnter);
    return AnimatedBuilder(
      animation: curved,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, (1 - curved.value) * widget.offsetY),
          child: child,
        ),
      ),
    );
  }
}

/// Scales its child down while pressed, like the designs' `:active` rules
/// (cards 0.975, buttons 0.95).
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.975,
  });

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: widget.onTap == null ? null : (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Rocks its child back and forth, like the designs' `wiggle` keyframes on
/// the bell icon: a 2.2s loop that starts after [initialDelay].
class WiggleIcon extends StatefulWidget {
  final Widget child;
  final Duration period;
  final Duration initialDelay;
  final Alignment origin;

  const WiggleIcon({
    super.key,
    required this.child,
    this.period = const Duration(milliseconds: 2200),
    this.initialDelay = const Duration(seconds: 1),
    this.origin = const Alignment(0, -0.76),
  });

  @override
  State<WiggleIcon> createState() => _WiggleIconState();
}

class _WiggleIconState extends State<WiggleIcon>
    with SingleTickerProviderStateMixin {
  // (time 0..1 of the period, angle in degrees). Same keyframes as the CSS.
  static const _keys = <(double, double)>[
    (0.0, 0),
    (0.1, -16),
    (0.2, 14),
    (0.3, -12),
    (0.4, 9),
    (0.5, -5),
    (0.6, 0),
    (1.0, 0),
  ];

  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.period);
    _timer = Timer(widget.initialDelay, () {
      if (mounted) _controller.repeat();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  static double _angleAt(double t) {
    for (var i = 0; i < _keys.length - 1; i++) {
      final (t0, a0) = _keys[i];
      final (t1, a1) = _keys[i + 1];
      if (t <= t1) {
        final local = Curves.easeInOut.transform((t - t0) / (t1 - t0));
        return a0 + (a1 - a0) * local;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.rotate(
        angle: _angleAt(_controller.value) * math.pi / 180,
        alignment: widget.origin,
        child: child,
      ),
    );
  }
}

/// Draws a fading ring around its child, like the designs' `nearp` keyframes
/// (box-shadow spread 0 to 12px, colour alpha 0.6 to 0, 2.2s ease-out loop).
class PulseGlow extends StatefulWidget {
  final Widget child;
  final Color color;

  /// Corner radius of the child, in logical pixels.
  final double radius;
  final Duration period;
  final double maxSpread;

  const PulseGlow({
    super.key,
    required this.child,
    required this.color,
    required this.radius,
    this.period = const Duration(milliseconds: 2200),
    this.maxSpread = 12,
  });

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.period)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeOut.transform(_controller.value);
        final spread = widget.maxSpread * t;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -spread,
              top: -spread,
              right: -spread,
              bottom: -spread,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.6 * (1 - t)),
                    borderRadius: BorderRadius.circular(widget.radius + spread),
                  ),
                ),
              ),
            ),
            child!,
          ],
        );
      },
    );
  }
}
