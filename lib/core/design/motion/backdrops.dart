import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion/motion_scope.dart';
import 'package:sayed_saad_portfolio/core/design/motion/viewport.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';

/// Slow drifting light pools behind dark sections: three soft radial glows
/// (Nile, sand, deep teal) travel Lissajous paths over an 18 second loop.
///
/// The loop only runs while the backdrop is on screen, ambient motion is
/// allowed and the user has not asked for reduced motion. The painter listens
/// to the controller directly, so frames repaint without rebuilding widgets.
class AuroraBackdrop extends StatefulWidget {
  const AuroraBackdrop({
    super.key,
    required this.child,
    this.intensity = 1,
    this.period = const Duration(seconds: 18),
  });

  final Widget child;

  /// Multiplier for the glow opacity; lower it for quieter sections.
  final double intensity;
  final Duration period;

  @override
  State<AuroraBackdrop> createState() => _AuroraBackdropState();
}

class _AuroraBackdropState extends State<AuroraBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(vsync: this, duration: widget.period);
  }

  @override
  void didUpdateWidget(covariant AuroraBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) _drift.duration = widget.period;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLoop();
  }

  void _syncLoop() {
    if (!mounted) return;
    if (_visible && AmbientMotionScope.isEnabled(context)) {
      if (!_drift.isAnimating) _drift.repeat();
    } else {
      _drift.stop();
      _drift.value = 0;
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    return RepaintBoundary(
      child: ViewportObserver(
        onChange: (visible) {
          _visible = visible;
          _syncLoop();
        },
        child: CustomPaint(
          painter: _AuroraPainter(
            progress: _drift,
            ground: colors.nightDeep,
            glow: colors.nileLight,
            warmth: colors.sand,
            depth: colors.nile,
            intensity: widget.intensity,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.progress,
    required this.ground,
    required this.glow,
    required this.warmth,
    required this.depth,
    required this.intensity,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color ground;
  final Color glow;
  final Color warmth;
  final Color depth;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = ground);

    // Radially masked architectural coordinate lattice so grid lines fade
    // gently toward the viewport edges rather than looking rigid.
    const gridSpacing = 72.0;
    final latticeCenter = Offset(size.width * 0.65, size.height * 0.38);
    final latticeRadius = size.longestSide * 0.68;

    final gridPaint = Paint()
      ..color = const Color(0x0BE8F4F5)
      ..strokeWidth = 1
      ..shader = RadialGradient(
        colors: const <Color>[
          Color(0x0EE8F4F5),
          Color(0x07E8F4F5),
          Color(0x00E8F4F5),
        ],
        stops: const <double>[0.0, 0.55, 1.0],
      ).createShader(
        Rect.fromCircle(center: latticeCenter, radius: latticeRadius),
      );
    final crossPaint = Paint()
      ..strokeWidth = 1
      ..shader = RadialGradient(
        colors: const <Color>[
          Color(0x225EEAD4),
          Color(0x10E8C58E),
          Color(0x00E8F4F5),
        ],
        stops: const <double>[0.0, 0.55, 1.0],
      ).createShader(
        Rect.fromCircle(center: latticeCenter, radius: latticeRadius),
      );
    for (double x = gridSpacing; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = gridSpacing; y < size.height; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    // Crisp intersection crosshairs on every second lattice node.
    for (double x = gridSpacing * 2; x < size.width; x += gridSpacing * 2) {
      for (double y = gridSpacing * 2; y < size.height; y += gridSpacing * 2) {
        canvas
          ..drawLine(Offset(x - 3.5, y), Offset(x + 3.5, y), crossPaint)
          ..drawLine(Offset(x, y - 3.5), Offset(x, y + 3.5), crossPaint);
      }
    }

    final angle = progress.value * 2 * math.pi;
    void pool(Offset center, double radius, Color color) {
      final bounds = Rect.fromCircle(center: center, radius: radius);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: color.a * intensity),
              color.withValues(alpha: 0),
            ],
          ).createShader(bounds),
      );
    }

    // Luminous Nile mint spotlight behind the visual showcase, upper end.
    pool(
      Offset(
        size.width * (0.74 + 0.06 * math.sin(angle)),
        size.height * (0.22 + 0.05 * math.cos(angle)),
      ),
      size.longestSide * 0.54,
      glow.withValues(alpha: 0.22),
    );
    // Warm champagne gold pool low on the opposite diagonal.
    pool(
      Offset(
        size.width * (0.16 + 0.05 * math.cos(angle)),
        size.height * (0.76 + 0.06 * math.sin(angle)),
      ),
      size.longestSide * 0.48,
      warmth.withValues(alpha: 0.14),
    );
    // Deep teal wash anchoring the bottom edge.
    pool(
      Offset(
        size.width * (0.52 + 0.10 * math.sin(angle / 2 + math.pi / 3)),
        size.height * (0.94 + 0.04 * math.cos(angle)),
      ),
      size.longestSide * 0.52,
      depth.withValues(alpha: 0.36),
    );
    // Subtle upper-start ambient breath for editorial headline balance.
    pool(
      Offset(
        size.width * (0.22 + 0.04 * math.sin(angle + math.pi / 2)),
        size.height * (0.18 + 0.04 * math.cos(angle + math.pi / 2)),
      ),
      size.longestSide * 0.36,
      glow.withValues(alpha: 0.08),
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) =>
      oldDelegate.ground != ground ||
      oldDelegate.glow != glow ||
      oldDelegate.warmth != warmth ||
      oldDelegate.depth != depth ||
      oldDelegate.intensity != intensity;
}

/// Static film grain: a seeded scatter of single-pixel points painted once
/// inside its own repaint boundary, so it costs nothing per frame.
class GrainOverlay extends StatelessWidget {
  const GrainOverlay({super.key, this.opacity = 0.05, this.seed = 7});

  final double opacity;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _GrainPainter(opacity: opacity, seed: seed),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter({required this.opacity, required this.seed});

  final double opacity;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final random = math.Random(seed);
    final count = (size.width * size.height / 110).round();
    final points = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      points[i * 2] = random.nextDouble() * size.width;
      points[i * 2 + 1] = random.nextDouble() * size.height;
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity)
        ..strokeWidth = 1
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_GrainPainter oldDelegate) =>
      oldDelegate.opacity != opacity || oldDelegate.seed != seed;
}

/// Static radial atmospheric sheen for mid-page sections, giving solid bands
/// directional lighting depth without adding continuous animation loops.
class AmbientBandGlow extends StatelessWidget {
  const AmbientBandGlow({
    super.key,
    required this.ground,
    required this.child,
    this.isRaised = false,
  });

  final Color ground;
  final Widget child;
  final bool isRaised;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ground,
        gradient: RadialGradient(
          center: isRaised ? const Alignment(0.78, -0.82) : const Alignment(-0.72, -0.75),
          radius: 1.15,
          colors: <Color>[
            (isRaised ? colors.nileLight : colors.sand).withValues(
              alpha: isRaised ? 0.045 : 0.032,
            ),
            ground.withValues(alpha: 0),
          ],
        ),
      ),
      child: child,
    );
  }
}
