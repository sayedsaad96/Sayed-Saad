import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion/motion_scope.dart';
import 'package:sayed_saad_portfolio/core/design/motion/viewport.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';

/// Glass card on the night canvas: translucent fill, hairline edge, a border
/// that lights up under the cursor, and a tactile lift and press.
///
/// Pointer movement only drives a repaint notifier, so hovering never
/// rebuilds the card's subtree.
class InteractiveCardSurface extends StatefulWidget {
  const InteractiveCardSurface({
    super.key,
    required this.child,
    this.borderRadius = Radii.card,
    this.padding = EdgeInsets.zero,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.onTap,
    this.enableLift = true,
    this.spotlight = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? hoverBackgroundColor;
  final VoidCallback? onTap;
  final bool enableLift;
  final bool spotlight;

  @override
  State<InteractiveCardSurface> createState() => _InteractiveCardSurfaceState();
}

class _InteractiveCardSurfaceState extends State<InteractiveCardSurface> {
  final ValueNotifier<Offset?> _pointer = ValueNotifier<Offset?>(null);
  bool _hovered = false;
  bool _pressed = false;

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final reduced = motionReduced(context);
    final radius = widget.borderRadius;
    final lift = (!reduced && widget.enableLift && _hovered) ? -4.0 : 0.0;
    final scale = (!reduced && _pressed) ? 0.988 : 1.0;

    Widget content = AnimatedContainer(
      duration: reduced ? Duration.zero : MotionTokens.base,
      curve: MotionTokens.easeOut,
      transform: Matrix4.translationValues(0, lift, 0)
        ..scaleByDouble(scale, scale, 1.0, 1.0),
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        color: _hovered
            ? (widget.hoverBackgroundColor ?? Palette.cardHover)
            : (widget.backgroundColor ?? Palette.cardBase),
        borderRadius: radius,
        border: Border.all(color: _hovered ? colors.lineStrong : colors.line),
        boxShadow: PortfolioShadows.card(colors, hovered: _hovered && !reduced),
      ),
      child: CustomPaint(
        foregroundPainter: (!reduced && widget.spotlight)
            ? _SpotlightBorderPainter(
                pointer: _pointer,
                radius: radius,
                color: colors.nileLight,
              )
            : null,
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    if (widget.onTap != null) {
      content = GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: MouseRegion(
        cursor: widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        onEnter: (_) => _setHovered(true),
        onHover: (event) => _pointer.value = event.localPosition,
        onExit: (_) {
          _setHovered(false);
          _pointer.value = null;
        },
        child: content,
      ),
    );
  }
}

/// Rounded border segment that glows where the cursor is and fades out.
class _SpotlightBorderPainter extends CustomPainter {
  _SpotlightBorderPainter({
    required this.pointer,
    required this.radius,
    required this.color,
  }) : super(repaint: pointer);

  final ValueListenable<Offset?> pointer;
  final BorderRadius radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = pointer.value;
    if (center == null || size.isEmpty) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: 200));
    canvas.drawRRect(radius.toRRect(Offset.zero & size), paint);
  }

  @override
  bool shouldRepaint(_SpotlightBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Frosted panel: backdrop blur, a hairline edge and a faint top-lit gradient.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = Radii.panel,
    this.padding = EdgeInsets.zero,
    this.blur = 18,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: const Color(0x0FFFFFFF),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x14FFFFFF), Color(0x0AFFFFFF)],
            ),
            borderRadius: borderRadius,
            border: Border.all(color: colors.lineStrong),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Interactive 3D perspective frame that tilts toward the cursor, floats while
/// visible, and pauses its loop offscreen or under reduced motion.
class InteractiveDeviceFrame extends StatefulWidget {
  const InteractiveDeviceFrame({
    super.key,
    required this.child,
    this.maxTilt = 0.055,
    this.floatAmplitude = 6,
    this.floatPeriod = const Duration(seconds: 6),
  });

  final Widget child;
  final double maxTilt;
  final double floatAmplitude;
  final Duration floatPeriod;

  @override
  State<InteractiveDeviceFrame> createState() => _InteractiveDeviceFrameState();
}

class _InteractiveDeviceFrameState extends State<InteractiveDeviceFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float;
  Offset _normalizedOffset = Offset.zero;
  bool _hovered = false;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(vsync: this, duration: widget.floatPeriod);
  }

  @override
  void didUpdateWidget(covariant InteractiveDeviceFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.floatPeriod != widget.floatPeriod) {
      _float.duration = widget.floatPeriod;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLoop();
  }

  void _syncLoop() {
    if (!mounted) return;
    if (_visible && AmbientMotionScope.isEnabled(context)) {
      if (!_float.isAnimating) _float.repeat(reverse: true);
    } else {
      _float.stop();
      _float.value = 0;
    }
  }

  void _handleHover(PointerHoverEvent event) {
    final size = context.size;
    if (size == null || size.width <= 0 || size.height <= 0) return;
    final dx = ((event.localPosition.dx / size.width) - 0.5) * 2;
    final dy = ((event.localPosition.dy / size.height) - 0.5) * 2;
    setState(() {
      _normalizedOffset = Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0));
    });
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (motionReduced(context)) return widget.child;

    return ViewportObserver(
      onChange: (visible) {
        _visible = visible;
        _syncLoop();
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onHover: _handleHover,
        onExit: (_) => setState(() {
          _hovered = false;
          _normalizedOffset = Offset.zero;
        }),
        child: AnimatedBuilder(
          animation: _float,
          builder: (context, child) {
            final floatDy =
                math.sin(_float.value * math.pi) * -widget.floatAmplitude;
            final rotY = _hovered ? _normalizedOffset.dx * widget.maxTilt : 0.0;
            final rotX = _hovered
                ? -_normalizedOffset.dy * widget.maxTilt
                : 0.0;
            final matrix = Matrix4.identity()
              ..setEntry(3, 2, 0.0009)
              ..rotateX(rotX)
              ..rotateY(rotY);

            return Transform.translate(
              offset: Offset(0, floatDy),
              child: AnimatedContainer(
                duration: _hovered
                    ? const Duration(milliseconds: 90)
                    : const Duration(milliseconds: 280),
                curve: MotionTokens.easeOut,
                transform: matrix,
                transformAlignment: Alignment.center,
                child: child,
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
