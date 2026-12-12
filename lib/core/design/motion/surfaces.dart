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
    this.accentColor,
    this.onTap,
    this.enableLift = true,
    this.spotlight = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? hoverBackgroundColor;
  final Color? accentColor;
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

    final accent = widget.accentColor ?? colors.nileLight;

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
        border: Border.all(
          color: _hovered ? colors.lineStrong : colors.line,
        ),
        boxShadow: PortfolioShadows.card(colors, hovered: _hovered && !reduced),
      ),
      child: CustomPaint(
        painter: (!reduced && widget.spotlight)
            ? _SpotlightWashPainter(
                pointer: _pointer,
                radius: radius,
                color: accent,
              )
            : null,
        foregroundPainter: (!reduced && widget.spotlight)
            ? _SpotlightBorderPainter(
                pointer: _pointer,
                radius: radius,
                color: accent,
                secondaryColor: colors.sand,
                topSheen: colors.textPrimary,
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

/// Soft radial cursor illumination wash painted on the surface background.
class _SpotlightWashPainter extends CustomPainter {
  _SpotlightWashPainter({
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
    final rrect = radius.toRRect(Offset.zero & size);
    canvas
      ..save()
      ..clipRRect(rrect)
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              color.withValues(alpha: 0.085),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: 240)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SpotlightWashPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Rounded border segment that glows with a dual-tone Nile/champagne halo
/// under the cursor, plus a subtle 1px top-edge glass specular sheen.
class _SpotlightBorderPainter extends CustomPainter {
  _SpotlightBorderPainter({
    required this.pointer,
    required this.radius,
    required this.color,
    required this.secondaryColor,
    required this.topSheen,
  }) : super(repaint: pointer);

  final ValueListenable<Offset?> pointer;
  final BorderRadius radius;
  final Color color;
  final Color secondaryColor;
  final Color topSheen;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rrect = radius.toRRect(Offset.zero & size);

    // Crisp 1px top-edge glass sheen across the top horizontal edge.
    final topInset = math.min(radius.topLeft.x, size.width * 0.25);
    final topEnd = size.width - math.min(radius.topRight.x, size.width * 0.25);
    if (topEnd > topInset) {
      final sheenPaint = Paint()
        ..strokeWidth = 1.0
        ..shader = LinearGradient(
          colors: <Color>[
            topSheen.withValues(alpha: 0),
            topSheen.withValues(alpha: 0.16),
            topSheen.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.5, 1],
        ).createShader(Rect.fromLTWH(topInset, 0, topEnd - topInset, 2));
      canvas.drawLine(
        Offset(topInset, 0.5),
        Offset(topEnd, 0.5),
        sheenPaint,
      );
    }

    final center = pointer.value;
    if (center == null) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = RadialGradient(
        colors: <Color>[
          color.withValues(alpha: 0.90),
          secondaryColor.withValues(alpha: 0.36),
          color.withValues(alpha: 0),
        ],
        stops: const <double>[0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 220));
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_SpotlightBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.secondaryColor != secondaryColor ||
      oldDelegate.topSheen != topSheen ||
      oldDelegate.radius != radius;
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

/// Architectural container plate: crisp `1px` perimeter hairline, subtle top
/// light gradient, and optional cursor spotlight edge without noisy drop
/// shadows or heavy rounded SaaS boxes.
class AtelierPlate extends StatefulWidget {
  const AtelierPlate({
    super.key,
    required this.child,
    this.borderRadius = Radii.card,
    this.padding = EdgeInsets.zero,
    this.backgroundColor,
    this.borderColor,
    this.accentColor,
    this.spotlight = false,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? accentColor;
  final bool spotlight;

  @override
  State<AtelierPlate> createState() => _AtelierPlateState();
}

class _AtelierPlateState extends State<AtelierPlate> {
  final ValueNotifier<Offset?> _pointer = ValueNotifier<Offset?>(null);

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final reduced = motionReduced(context);
    final activeSpotlight = widget.spotlight && !reduced;
    final accent = widget.accentColor ?? colors.nileLight;

    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? colors.nightRaised,
        borderRadius: widget.borderRadius,
        border: Border.all(color: widget.borderColor ?? colors.line),
      ),
      child: CustomPaint(
        painter: activeSpotlight
            ? _SpotlightWashPainter(
                pointer: _pointer,
                radius: widget.borderRadius,
                color: accent,
              )
            : null,
        foregroundPainter: activeSpotlight
            ? _SpotlightBorderPainter(
                pointer: _pointer,
                radius: widget.borderRadius,
                color: accent,
                secondaryColor: colors.sand,
                topSheen: colors.textPrimary,
              )
            : null,
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    if (!activeSpotlight) return box;
    return MouseRegion(
      onHover: (event) => _pointer.value = event.localPosition,
      onExit: (_) => _pointer.value = null,
      child: box,
    );
  }
}

/// Interactive 3D perspective frame that tilts smoothly toward the cursor,
/// floats while visible, and pauses its loop offscreen or under reduced motion.
class InteractiveDeviceFrame extends StatefulWidget {
  const InteractiveDeviceFrame({
    super.key,
    required this.child,
    this.maxTilt = 0.06,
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
    with TickerProviderStateMixin {
  late final AnimationController _float;
  late final AnimationController _tilt;
  Offset _tiltFrom = Offset.zero;
  Offset _tiltTo = Offset.zero;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(vsync: this, duration: widget.floatPeriod);
    _tilt = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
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

  Offset get _currentTilt {
    final t = MotionTokens.decelerate.transform(_tilt.value);
    return Offset.lerp(_tiltFrom, _tiltTo, t) ?? _tiltTo;
  }

  void _animateTilt(Offset next, Duration duration) {
    if (next == _tiltTo) return;
    _tiltFrom = _currentTilt;
    _tiltTo = next;
    _tilt
      ..duration = duration
      ..forward(from: 0);
  }

  void _handleHover(PointerHoverEvent event) {
    final size = context.size;
    if (size == null || size.width <= 0 || size.height <= 0) return;
    final dx = ((event.localPosition.dx / size.width) - 0.5) * 2;
    final dy = ((event.localPosition.dy / size.height) - 0.5) * 2;
    _animateTilt(
      Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0)),
      const Duration(milliseconds: 110),
    );
  }

  @override
  void dispose() {
    _float.dispose();
    _tilt.dispose();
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
        onHover: _handleHover,
        onExit: (_) =>
            _animateTilt(Offset.zero, const Duration(milliseconds: 340)),
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_float, _tilt]),
          builder: (context, child) {
            final floatDy =
                math.sin(_float.value * math.pi) * -widget.floatAmplitude;
            final offset = _currentTilt;
            final matrix = Matrix4.identity()
              ..setEntry(3, 2, 0.0009)
              ..rotateX(-offset.dy * widget.maxTilt)
              ..rotateY(offset.dx * widget.maxTilt);

            return Transform.translate(
              offset: Offset(0, floatDy),
              child: Transform(
                transform: matrix,
                alignment: Alignment.center,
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
