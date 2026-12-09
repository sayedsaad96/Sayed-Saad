import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion/motion_scope.dart';
import 'package:sayed_saad_portfolio/core/design/motion/viewport.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// One reveal timeline: [fade] completes early, [travel] carries the element
/// into place, and [delay] is expressed inside the timeline itself so no
/// `Timer` is ever left pending.
class RevealTimeline {
  RevealTimeline({required Duration duration, required Duration delay})
    : assert(!delay.isNegative, 'A reveal delay cannot be negative') {
    final total = duration + delay;
    final start = total == Duration.zero
        ? 0.0
        : delay.inMicroseconds / total.inMicroseconds;
    fade = Interval(start, start + (1 - start) * 0.7, curve: Curves.easeOut);
    travel = Interval(start, 1, curve: MotionTokens.decelerate);
    this.total = total;
  }

  late final Duration total;
  late final Interval fade;
  late final Interval travel;
}

/// Shared reveal maths used by [HeroReveal] and [ScrollReveal].
Widget buildReveal({
  required double t,
  required RevealTimeline timeline,
  required double offsetY,
  required double? fromScale,
  required bool blur,
  required bool masked,
  required Widget child,
}) {
  final travel = timeline.travel.transform(t);
  Widget result = child;
  if (blur) {
    final sigma = (1 - travel) * 10;
    if (sigma > 0.2) {
      result = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: result,
      );
    }
  }
  result = Transform.translate(
    offset: Offset(0, (1 - travel) * offsetY),
    child: result,
  );
  final scale = fromScale;
  if (scale != null && scale != 1) {
    result = Transform.scale(
      scale: _lerp(scale, 1, travel),
      alignment: Alignment.topCenter,
      child: result,
    );
  }
  result = Opacity(opacity: timeline.fade.transform(t), child: result);
  if (masked) result = ClipRect(child: result);
  return result;
}

/// Editorial masked line reveal: slides text up out of a tight clip mask with
/// crisp deceleration and sheds its wrappers once settled.
class MaskedLineReveal extends StatefulWidget {
  const MaskedLineReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = MotionTokens.cinematic,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<MaskedLineReveal> createState() => _MaskedLineRevealState();
}

class _MaskedLineRevealState extends State<MaskedLineReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late RevealTimeline _timeline;
  bool _started = false;
  bool _settled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _settled = true);
      }
    });
    _timeline = RevealTimeline(duration: widget.duration, delay: widget.delay);
    _controller.duration = _timeline.total;
  }

  @override
  void didUpdateWidget(covariant MaskedLineReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration ||
        oldWidget.delay != widget.delay) {
      _timeline = RevealTimeline(
        duration: widget.duration,
        delay: widget.delay,
      );
      _controller.duration = _timeline.total;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motionReduced(context)) {
      _controller.stop();
      _controller.value = 1;
      _settled = true;
      return;
    }
    if (!_started) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_settled) return widget.child;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _timeline.travel.transform(_controller.value);
          return FractionalTranslation(
            translation: Offset(0, 1.05 * (1 - t)),
            child: Opacity(
              opacity: _timeline.fade.transform(_controller.value),
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Choreographed page-load reveal: the element travels up out of its slot,
/// fades in and, optionally, sharpens from a blur.
///
/// Returns [child] untouched when reduced motion is requested, and sheds its
/// wrappers once the reveal has finished.
class HeroReveal extends StatefulWidget {
  const HeroReveal({
    super.key,
    required this.child,
    this.offsetY = 36,
    this.delay = Duration.zero,
    this.duration = MotionTokens.cinematic,
    this.blur = false,
    this.masked = false,
    this.fromScale,
  });

  final Widget child;
  final double offsetY;
  final Duration delay;
  final Duration duration;
  final bool blur;
  final bool masked;
  final double? fromScale;

  @override
  State<HeroReveal> createState() => _HeroRevealState();
}

class _HeroRevealState extends State<HeroReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late RevealTimeline _timeline;
  bool _started = false;
  bool _settled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addStatusListener(_handleStatus);
    _timeline = RevealTimeline(duration: widget.duration, delay: widget.delay);
    _controller.duration = _timeline.total;
  }

  @override
  void didUpdateWidget(covariant HeroReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration ||
        oldWidget.delay != widget.delay) {
      _timeline = RevealTimeline(
        duration: widget.duration,
        delay: widget.delay,
      );
      _controller.duration = _timeline.total;
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() => _settled = true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motionReduced(context)) {
      _controller.stop();
      _controller.value = 1;
      _settled = true;
      return;
    }
    if (!_started) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_settled) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => buildReveal(
        t: _controller.value,
        timeline: _timeline,
        offsetY: widget.offsetY,
        fromScale: widget.fromScale,
        blur: widget.blur,
        masked: widget.masked,
        child: child!,
      ),
      child: widget.child,
    );
  }
}

/// Scroll-triggered entrance reveal with an optional stagger index.
///
/// Fires once when the element nears the viewport, then sheds its wrappers.
/// Returns [child] directly when reduced motion is active.
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 28,
    this.delay,
    this.duration = MotionTokens.enter,
    this.fromScale = 0.97,
    this.blur = false,
  });

  final Widget child;
  final int index;
  final double offsetY;
  final Duration? delay;
  final Duration duration;
  final double? fromScale;
  final bool blur;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late RevealTimeline _timeline;
  bool _revealed = false;
  bool _settled = false;

  Duration get _delay =>
      widget.delay ??
      MotionTokens.staggerGrid *
          widget.index.clamp(0, MotionTokens.maxStaggerIndex);

  void _configure() {
    _timeline = RevealTimeline(duration: widget.duration, delay: _delay);
    _controller.duration = _timeline.total;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addStatusListener(_handleStatus);
    _configure();
  }

  @override
  void didUpdateWidget(covariant ScrollReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration ||
        oldWidget.index != widget.index ||
        oldWidget.delay != widget.delay) {
      _configure();
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() => _settled = true);
    }
  }

  void _reveal() {
    if (_revealed || !mounted) return;
    _revealed = true;
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motionReduced(context)) {
      _controller.stop();
      _controller.value = 1;
      _settled = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_settled) return widget.child;
    return ViewportObserver(
      onChange: (visible) {
        if (visible) _reveal();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => buildReveal(
          t: _controller.value,
          timeline: _timeline,
          offsetY: widget.offsetY,
          fromScale: widget.fromScale,
          blur: widget.blur,
          masked: false,
          child: child!,
        ),
        child: widget.child,
      ),
    );
  }
}
