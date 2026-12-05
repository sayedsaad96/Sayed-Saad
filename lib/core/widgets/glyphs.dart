import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/tokens.dart';

/// Hand-drawn stroked icon set on a 24 unit grid, so the interface never
/// mixes Material icon families. Directional glyphs mirror in RTL to keep
/// pointing toward the reading end.
enum Glyph {
  arrowForward,
  arrowBack,
  arrowUpRight,
  arrowUp,
  chevronForward,
  chevronBack,
  check,
  copy,
  mail,
}

class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {super.key, this.size = 16, this.color});

  final Glyph glyph;
  final double size;
  final Color? color;

  bool get _directional => switch (glyph) {
    Glyph.arrowForward ||
    Glyph.arrowBack ||
    Glyph.arrowUpRight ||
    Glyph.chevronForward ||
    Glyph.chevronBack => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(
        glyph: glyph,
        color: color ?? PortfolioColors.of(context).textPrimary,
        mirror: _directional && rtl,
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({
    required this.glyph,
    required this.color,
    required this.mirror,
  });

  final Glyph glyph;
  final Color color;
  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, 1.8 * unit)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Offset at(double x, double y) =>
        Offset((mirror ? 24 - x : x) * unit, y * unit);
    Rect rect(double left, double top, double right, double bottom) {
      final a = (mirror ? 24 - left : left) * unit;
      final b = (mirror ? 24 - right : right) * unit;
      return Rect.fromLTRB(
        math.min(a, b),
        top * unit,
        math.max(a, b),
        bottom * unit,
      );
    }

    void line(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    switch (glyph) {
      case Glyph.arrowForward:
        line([at(4, 12), at(20, 12)]);
        line([at(13, 5), at(20, 12), at(13, 19)]);
      case Glyph.arrowBack:
        line([at(20, 12), at(4, 12)]);
        line([at(11, 5), at(4, 12), at(11, 19)]);
      case Glyph.arrowUpRight:
        line([at(6, 18), at(18, 6)]);
        line([at(8, 6), at(18, 6), at(18, 16)]);
      case Glyph.arrowUp:
        line([at(12, 20), at(12, 4)]);
        line([at(5, 11), at(12, 4), at(19, 11)]);
      case Glyph.chevronForward:
        line([at(9, 5), at(16, 12), at(9, 19)]);
      case Glyph.chevronBack:
        line([at(15, 5), at(8, 12), at(15, 19)]);
      case Glyph.check:
        line([at(4, 12), at(10, 18), at(20, 6)]);
      case Glyph.copy:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect(9, 9, 21, 21),
            Radius.circular(2 * unit),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect(3, 3, 15, 15),
            Radius.circular(2 * unit),
          ),
          paint,
        );
      case Glyph.mail:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect(3, 5, 21, 19),
            Radius.circular(2 * unit),
          ),
          paint,
        );
        line([at(3, 7), at(12, 13), at(21, 7)]);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.mirror != mirror;
}
