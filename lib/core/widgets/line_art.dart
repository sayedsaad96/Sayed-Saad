import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/tokens.dart';

/// Miniature line drawings for the expertise tiles: one idea per drawing,
/// stroked in Nile light with a single sand accent on a 48 unit grid.
enum LineGlyph {
  /// Window, phone and a two-way arrow: interfaces in both reading directions.
  interfaces,

  /// Stacked sheets: layered architecture.
  layers,

  /// Database cylinder with a check: durable local storage.
  storage,

  /// Cloud with an up arrow: synchronization.
  cloud,

  /// Page with text lines and a waveform: documents and audio.
  documents,

  /// Shield with a check: tests and store-ready builds.
  checks,
}

class LineGlyphIcon extends StatelessWidget {
  const LineGlyphIcon(this.glyph, {super.key, this.size = 56});

  final LineGlyph glyph;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: _LineGlyphPainter(
            glyph: glyph,
            stroke: colors.nileLight,
            accent: colors.sand,
          ),
        ),
      ),
    );
  }
}

class _LineGlyphPainter extends CustomPainter {
  const _LineGlyphPainter({
    required this.glyph,
    required this.stroke,
    required this.accent,
  });

  final LineGlyph glyph;
  final Color stroke;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 48;
    Offset at(double x, double y) => Offset(x * unit, y * unit);
    RRect rounded(
      double left,
      double top,
      double right,
      double bottom,
      double radius,
    ) => RRect.fromRectAndRadius(
      Rect.fromLTWH(
        left * unit,
        top * unit,
        (right - left) * unit,
        (bottom - top) * unit,
      ),
      Radius.circular(radius * unit),
    );

    final outline = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final emphasis = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final solid = Paint()..color = accent;
    // Erasing instead of painting the card colour keeps the drawing correct
    // when the tile highlights underneath it.
    final eraser = Paint()
      ..color = const Color(0x00000000)
      ..blendMode = BlendMode.clear;

    void line(List<(double, double)> points, [Paint? paint]) {
      final path = Path()
        ..moveTo(points.first.$1 * unit, points.first.$2 * unit);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].$1 * unit, points[i].$2 * unit);
      }
      canvas.drawPath(path, paint ?? outline);
    }

    canvas.saveLayer(Offset.zero & size, Paint());
    switch (glyph) {
      case LineGlyph.interfaces:
        canvas.drawRRect(rounded(5, 7, 43, 37, 3), outline);
        line([(5, 14), (43, 14)]);
        canvas.drawCircle(at(10.5, 10.5), 1.2 * unit, solid);
        canvas.drawCircle(
          at(15.8, 10.5),
          1.2 * unit,
          solid..color = stroke.withValues(alpha: 0.6),
        );
        line([(11, 26), (27, 26)]);
        line([(16, 21), (11, 26), (16, 31)]);
        line([(22, 21), (27, 26), (22, 31)]);
        canvas.drawRRect(rounded(29, 25, 43, 47, 3.5), eraser);
        canvas.drawRRect(rounded(29, 25, 43, 47, 3.5), emphasis);
        line([(33.5, 30.5), (38.5, 30.5)], emphasis);
      case LineGlyph.layers:
        canvas.drawRRect(rounded(10, 26, 38, 40, 3), outline);
        canvas.drawRRect(rounded(10, 17, 38, 31, 3), eraser);
        canvas.drawRRect(rounded(10, 17, 38, 31, 3), outline);
        canvas.drawRRect(rounded(10, 8, 38, 22, 3), eraser);
        canvas.drawRRect(rounded(10, 8, 38, 22, 3), emphasis);
      case LineGlyph.storage:
        canvas.drawOval(
          Rect.fromLTWH(10 * unit, 7 * unit, 28 * unit, 10 * unit),
          outline,
        );
        line([(10, 12), (10, 35)]);
        line([(38, 12), (38, 35)]);
        canvas.drawArc(
          Rect.fromLTWH(10 * unit, 30 * unit, 28 * unit, 10 * unit),
          0,
          math.pi,
          false,
          outline,
        );
        canvas.drawArc(
          Rect.fromLTWH(10 * unit, 18.5 * unit, 28 * unit, 10 * unit),
          0,
          math.pi,
          false,
          outline..color = stroke.withValues(alpha: 0.55),
        );
        canvas.drawCircle(at(37, 38), 7.5 * unit, eraser);
        canvas.drawCircle(at(37, 38), 7.5 * unit, emphasis);
        line([(33.5, 38), (36, 40.5), (41, 35)], emphasis);
      case LineGlyph.cloud:
        final cloud = Path()
          ..moveTo(15 * unit, 33 * unit)
          ..cubicTo(
            6 * unit,
            33 * unit,
            6 * unit,
            22 * unit,
            14 * unit,
            22 * unit,
          )
          ..cubicTo(
            14 * unit,
            12 * unit,
            27 * unit,
            10 * unit,
            30 * unit,
            18 * unit,
          )
          ..cubicTo(
            39 * unit,
            15 * unit,
            44 * unit,
            25 * unit,
            38 * unit,
            30 * unit,
          )
          ..cubicTo(
            40 * unit,
            33 * unit,
            36 * unit,
            34 * unit,
            33 * unit,
            33 * unit,
          );
        canvas.drawPath(cloud, outline);
        line([(24, 45), (24, 27)], emphasis);
        line([(19, 32), (24, 27), (29, 32)], emphasis);
      case LineGlyph.documents:
        canvas.drawRRect(rounded(8, 5, 31, 43, 3), outline);
        line([(22, 5), (22, 14), (31, 14)]);
        line([(14, 21), (25, 21)]);
        line([(14, 27), (25, 27)]);
        line([(14, 33), (21, 33)]);
        line([(36, 38), (36, 30)], emphasis);
        line([(40, 41), (40, 25)], emphasis);
        line([(44, 38), (44, 30)], emphasis);
      case LineGlyph.checks:
        final shield = Path()
          ..moveTo(24 * unit, 5 * unit)
          ..lineTo(40 * unit, 11 * unit)
          ..cubicTo(
            40 * unit,
            27 * unit,
            35 * unit,
            38 * unit,
            24 * unit,
            44 * unit,
          )
          ..cubicTo(
            13 * unit,
            38 * unit,
            8 * unit,
            27 * unit,
            8 * unit,
            11 * unit,
          )
          ..close();
        canvas.drawPath(shield, outline);
        line([(16, 24), (22, 30), (33, 18)], emphasis);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LineGlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.stroke != stroke ||
      oldDelegate.accent != accent;
}
