import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion/motion_scope.dart';
import 'package:sayed_saad_portfolio/core/design/motion/viewport.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';

/// Scroll-linked parallax for decorative layers only (device fans, cover
/// images): the layer lags behind the page by [factor] of its distance from
/// the viewport centre. Transform-only, measured in a post-frame callback,
/// and completely still under reduced motion.
class Parallax extends StatefulWidget {
  const Parallax({
    super.key,
    required this.child,
    this.factor = 0.08,
    this.maxShift = 48,
  });

  final Widget child;

  /// Lag ratio: 0.08 moves the layer 8% of its distance from the centre.
  final double factor;
  final double maxShift;

  @override
  State<Parallax> createState() => _ParallaxState();
}

class _ParallaxState extends State<Parallax> {
  final ValueNotifier<double> _shift = ValueNotifier<double>(0);
  ScrollPosition? _position;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (!identical(next, _position)) {
      _position?.removeListener(_scheduleMeasure);
      _position = next;
      _position?.addListener(_scheduleMeasure);
    }
    _scheduleMeasure();
  }

  void _scheduleMeasure() {
    if (_scheduled || !mounted) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _measure();
    });
  }

  void _measure() {
    if (motionReduced(context)) {
      _shift.value = 0;
      return;
    }
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    final viewportBox = viewport is RenderBox && viewport.hasSize
        ? viewport
        : null;
    final viewportHeight =
        viewportBox?.size.height ?? MediaQuery.sizeOf(context).height;
    final origin = box.localToGlobal(Offset.zero);
    final top = viewportBox?.globalToLocal(origin).dy ?? origin.dy;
    final centre = top + box.size.height / 2;
    final raw = (viewportHeight / 2 - centre) * widget.factor;
    _shift.value = raw.clamp(-widget.maxShift, widget.maxShift);
  }

  @override
  void dispose() {
    _position?.removeListener(_scheduleMeasure);
    _shift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: _shift,
      builder: (context, shift, child) =>
          Transform.translate(offset: Offset(0, shift), child: child),
      child: widget.child,
    );
  }
}

/// A hairline that draws itself from its start edge once it scrolls into
/// view. Settles at full length and is fully drawn under reduced motion.
class DrawnLine extends StatefulWidget {
  const DrawnLine({
    super.key,
    this.axis = Axis.horizontal,
    this.thickness = 1,
    this.duration = MotionTokens.draw,
    this.color,
    this.gradient,
  });

  final Axis axis;
  final double thickness;
  final Duration duration;
  final Color? color;
  final Gradient? gradient;

  @override
  State<DrawnLine> createState() => _DrawnLineState();
}

class _DrawnLineState extends State<DrawnLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didUpdateWidget(covariant DrawnLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
  }

  void _draw() {
    if (_started || !mounted) return;
    _started = true;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final line = Container(
      height: widget.axis == Axis.horizontal
          ? widget.thickness
          : double.infinity,
      width: widget.axis == Axis.horizontal
          ? double.infinity
          : widget.thickness,
      decoration: BoxDecoration(
        color: widget.gradient == null ? (widget.color ?? colors.lineStrong) : null,
        gradient: widget.gradient,
      ),
    );
    if (motionReduced(context)) return line;

    return ViewportObserver(
      onChange: (visible) {
        if (visible) _draw();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = MotionTokens.decelerate.transform(_controller.value);
          return Transform.scale(
            scaleX: widget.axis == Axis.horizontal ? t : 1,
            scaleY: widget.axis == Axis.horizontal ? 1 : t,
            alignment: widget.axis == Axis.horizontal
                ? AlignmentDirectional.centerStart
                : Alignment.topCenter,
            child: child,
          );
        },
        child: line,
      ),
    );
  }
}
