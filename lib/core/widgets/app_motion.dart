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

/// `cubic-bezier(.3,1.6,.5,1)`: the alarm and splash pins popping in.
const designPop = Cubic(0.3, 1.6, 0.5, 1);

/// `cubic-bezier(.3,1.4,.5,1)`: the splash pin icon dropping in.
const designDrop = Cubic(0.3, 1.4, 0.5, 1);

/// `cubic-bezier(.2,.6,.3,1)`: ripple rings expanding outwards.
const designRipple = Cubic(0.2, 0.6, 0.3, 1);

/// Evaluates CSS-style keyframes. [keys] are (time 0..1, value) pairs, and
/// each segment eases in and out like the default keyframe timing.
double keyframeAt(List<(double, double)> keys, double t) {
  for (var i = 0; i < keys.length - 1; i++) {
    final (t0, v0) = keys[i];
    final (t1, v1) = keys[i + 1];
    if (t <= t1) {
      final local = Curves.easeInOut.transform((t - t0) / (t1 - t0));
      return v0 + (v1 - v0) * local;
    }
  }
  return keys.last.$2;
}

/// Plays once after [delay] and passes the eased progress to [builder].
/// Before the delay the progress is 0, like CSS `animation-fill-mode: backwards`.
/// Springy curves may pass 1, so callers clamp opacity.
class AnimatedIn extends StatefulWidget {
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final Widget Function(BuildContext context, double t) builder;

  const AnimatedIn({
    super.key,
    required this.builder,
    this.delay = Duration.zero,
    required this.duration,
    this.curve = designEnter,
  });

  @override
  State<AnimatedIn> createState() => _AnimatedInState();
}

class _AnimatedInState extends State<AnimatedIn> with SingleTickerProviderStateMixin {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          widget.builder(context, widget.curve.transform(_controller.value)),
    );
  }
}

/// Loops forever after [delay] and passes the raw progress (0..1) to [builder].
/// With [reverse] the progress ping-pongs over one [period] (CSS
/// `alternate`), and [period] is the full there-and-back time.
class LoopIn extends StatefulWidget {
  final Duration delay;
  final Duration period;
  final bool reverse;
  final Widget Function(BuildContext context, double t) builder;

  const LoopIn({
    super.key,
    required this.period,
    required this.builder,
    this.delay = Duration.zero,
    this.reverse = false,
  });

  @override
  State<LoopIn> createState() => _LoopInState();
}

class _LoopInState extends State<LoopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.reverse ? widget.period ~/ 2 : widget.period,
    );
    _timer = Timer(widget.delay, () {
      if (!mounted) return;
      if (widget.reverse) {
        _controller.repeat(reverse: true);
      } else {
        _controller.repeat();
      }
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, _controller.value),
    );
  }
}

/// Pops its child in from 50% scale and transparent (CSS `pop`).
class PopIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 700),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedIn(
      delay: delay,
      duration: duration,
      curve: designPop,
      builder: (context, t) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.5 + 0.5 * t, child: child),
      ),
    );
  }
}

/// Drops its child down from 36px above at 80% scale (CSS `drop`).
class DropIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const DropIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedIn(
      delay: delay,
      duration: duration,
      curve: designDrop,
      builder: (context, t) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -36 * (1 - t)),
          child: Transform.scale(scale: 0.8 + 0.2 * t, child: child),
        ),
      ),
    );
  }
}

/// Beats its child's scale on the CSS `heartbeat` keyframes (1.3s loop).
class HeartbeatScale extends StatelessWidget {
  static const _keys = <(double, double)>[
    (0.0, 1.0),
    (0.14, 1.1),
    (0.28, 1.0),
    (0.42, 1.07),
    (0.70, 1.0),
    (1.0, 1.0),
  ];

  final Widget child;
  final Duration delay;

  const HeartbeatScale({super.key, required this.child, this.delay = Duration.zero});

  @override
  Widget build(BuildContext context) {
    return LoopIn(
      delay: delay,
      period: const Duration(milliseconds: 1300),
      builder: (context, t) => Transform.scale(
        scale: keyframeAt(_keys, t),
        child: child,
      ),
    );
  }
}

/// Draws a coloured halo around its child whose spread and alpha animate
/// between two values, like the CSS `box-shadow` keyframes (`glow`, `breathe`).
/// The halo follows the child's [radius].
class PulseShadow extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;
  final double minSpread;
  final double maxSpread;
  final double minAlpha;
  final double maxAlpha;
  final Duration period;
  final Duration delay;

  const PulseShadow({
    super.key,
    required this.child,
    required this.color,
    required this.radius,
    required this.minSpread,
    required this.maxSpread,
    required this.minAlpha,
    required this.maxAlpha,
    required this.period,
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    return LoopIn(
      delay: delay,
      period: period,
      reverse: true,
      builder: (context, t) {
        final e = Curves.easeInOut.transform(t);
        final spread = minSpread + (maxSpread - minSpread) * e;
        // Inflate the rounded rect by the spread and grow its radius with it,
        // as CSS does. BoxShadow's spread keeps the radius fixed, which makes
        // circles look square.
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
                    color: color.withValues(alpha: minAlpha + (maxAlpha - minAlpha) * e),
                    borderRadius: BorderRadius.circular(radius + spread),
                  ),
                ),
              ),
            ),
            child,
          ],
        );
      },
    );
  }
}

/// A ring that expands and fades from its centre, like the CSS `ripple`
/// keyframes: scale 0.5 to 3.2 and opacity 0.7 to 0. Before [delay] it shows
/// the start state.
class RippleRing extends StatelessWidget {
  final double size;
  final Color color;
  final double borderWidth;
  final Duration period;
  final Duration delay;

  const RippleRing({
    super.key,
    required this.size,
    required this.color,
    required this.borderWidth,
    required this.period,
    this.delay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    return LoopIn(
      delay: delay,
      period: period,
      builder: (context, t) {
        final p = designRipple.transform(t);
        return Opacity(
          opacity: 0.7 * (1 - p),
          child: Transform.scale(
            scale: 0.5 + 2.7 * p,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: borderWidth),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Spins its child at a constant rate (CSS `spin`, linear).
class Spin extends StatelessWidget {
  final Widget child;
  final Duration period;

  const Spin({super.key, required this.child, required this.period});

  @override
  Widget build(BuildContext context) {
    return LoopIn(
      period: period,
      builder: (context, t) => Transform.rotate(angle: t * 2 * math.pi, child: child),
    );
  }
}
