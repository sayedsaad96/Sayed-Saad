import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion/motion_scope.dart';
import 'package:sayed_saad_portfolio/core/design/motion/viewport.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';

/// Tactile press microinteraction wrapping interactive triggers.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.pressedScale = 0.975});

  final Widget child;
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = motionReduced(context);
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: (!reduced && _pressed) ? widget.pressedScale : 1.0,
        duration: reduced ? Duration.zero : MotionTokens.instant,
        curve: MotionTokens.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Image zoom inside an explicit clip, for covers and screenshots.
class HoverScaleClip extends StatefulWidget {
  const HoverScaleClip({
    super.key,
    required this.child,
    this.borderRadius = Radii.card,
    this.hoverScale = 1.06,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double hoverScale;

  @override
  State<HoverScaleClip> createState() => _HoverScaleClipState();
}

class _HoverScaleClipState extends State<HoverScaleClip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduced = motionReduced(context);
    final scale = (!reduced && _hovered) ? widget.hoverScale : 1.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: AnimatedScale(
          scale: scale,
          duration: reduced ? Duration.zero : MotionTokens.base,
          curve: MotionTokens.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Pulls a focal call to action a few pixels toward the cursor and springs it
/// back on leave. Transform-only, interruptible, and inert for touch and
/// reduced motion. Reserve it for one or two elements per screen.
class Magnetic extends StatefulWidget {
  const Magnetic({
    super.key,
    required this.child,
    this.strength = 0.3,
    this.maxShift = 10,
  });

  final Widget child;
  final double strength;
  final double maxShift;

  @override
  State<Magnetic> createState() => _MagneticState();
}

class _MagneticState extends State<Magnetic>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: MotionTokens.quick,
  );
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;

  Offset get _current {
    final t = MotionTokens.decelerate.transform(_controller.value);
    return Offset.lerp(_from, _to, t) ?? _to;
  }

  void _animateTo(Offset next, {required Duration duration}) {
    if (next == _to) return;
    _from = _current;
    _to = next;
    _controller
      ..duration = duration
      ..forward(from: 0);
  }

  void _pull(PointerHoverEvent event) {
    if (motionReduced(context)) return;
    final size = context.size;
    if (size == null) return;
    final raw = Offset(
      (event.localPosition.dx - size.width / 2) * widget.strength,
      (event.localPosition.dy - size.height / 2) * widget.strength,
    );
    final next = Offset(
      raw.dx.clamp(-widget.maxShift, widget.maxShift),
      raw.dy.clamp(-widget.maxShift, widget.maxShift),
    );
    _animateTo(next, duration: const Duration(milliseconds: 140));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = motionReduced(context);
    if (reduced) {
      return Transform.translate(offset: Offset.zero, child: widget.child);
    }
    return MouseRegion(
      onHover: _pull,
      onExit: (_) =>
          _animateTo(Offset.zero, duration: const Duration(milliseconds: 320)),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) =>
            Transform.translate(offset: _current, child: child),
        child: widget.child,
      ),
    );
  }
}

/// Endless horizontal ticker that travels toward the reading start. Enough
/// copies are laid out to cover the widest viewport, so the loop is seamless
/// in both LTR and RTL. It stops under reduced motion, off screen, or when
/// ambient motion is disabled.
class Marquee extends StatefulWidget {
  const Marquee({
    super.key,
    required this.children,
    this.velocity = 36,
    this.gap = Spacing.xl,
  });

  /// One copy of the ticker content.
  final List<Widget> children;

  /// Travel speed in logical pixels per second.
  final double velocity;
  final double gap;

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> with SingleTickerProviderStateMixin {
  final GlobalKey _probeKey = GlobalKey();
  late final AnimationController _controller = AnimationController(vsync: this);
  double? _unit;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didUpdateWidget(covariant Marquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.isEmpty ||
        !identical(oldWidget.children.first, widget.children.first) ||
        oldWidget.gap != widget.gap) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLoop();
  }

  void _measure() {
    if (!mounted) return;
    final box = _probeKey.currentContext?.findRenderObject() as RenderBox?;
    final width = box?.size.width;
    if (width == null || width <= 0) return;
    setState(() => _unit = width + widget.gap);
    _syncLoop();
  }

  void _syncLoop() {
    if (!mounted) return;
    final unit = _unit;
    final run =
        _visible &&
        unit != null &&
        unit > 0 &&
        widget.velocity > 0 &&
        AmbientMotionScope.isEnabled(context);
    if (run) {
      final period = Duration(
        microseconds: (unit / widget.velocity * Duration.microsecondsPerSecond)
            .round(),
      );
      final changed = _controller.duration != period;
      if (!_controller.isAnimating || changed) {
        _controller
          ..stop()
          ..duration = period
          ..repeat();
      }
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = _unit;
    return ViewportObserver(
      onChange: (visible) {
        _visible = visible;
        _syncLoop();
      },
      child: RepaintBoundary(
        child: ClipRect(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final rtl = Directionality.of(context) == TextDirection.rtl;
              final dx = (rtl ? 1 : -1) * _controller.value * (unit ?? 0);
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 0.0;
                final copies = unit == null || unit <= 0
                    ? 2
                    : math.max(2, (width / unit).ceil() + 1);
                // Defers to the strip's own height, so the ticker can sit in
                // a column that gives it no height of its own.
                return OverflowBox(
                  alignment: AlignmentDirectional.centerStart,
                  fit: OverflowBoxFit.deferToChild,
                  maxWidth: double.infinity,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < copies; i++) ...[
                        if (i > 0) SizedBox(width: widget.gap),
                        KeyedSubtree(
                          key: i == 0 ? _probeKey : null,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: widget.children,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Pulsing live indicator dot used in the Cairo time status line.
///
/// Static when ambient motion is off (deterministic tests, reduced motion).
class PulsingBeacon extends StatefulWidget {
  const PulsingBeacon({super.key, required this.color, this.size = 7});

  final Color color;
  final double size;

  @override
  State<PulsingBeacon> createState() => _PulsingBeaconState();
}

class _PulsingBeaconState extends State<PulsingBeacon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AmbientMotionScope.isEnabled(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = AmbientMotionScope.isEnabled(context);
    return SizedBox(
      width: widget.size * 2.2,
      height: widget.size * 2.2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (active)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final scale = 1.0 + (_controller.value * 1.3);
                final alpha = (1.0 - _controller.value) * 0.45;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: alpha),
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
