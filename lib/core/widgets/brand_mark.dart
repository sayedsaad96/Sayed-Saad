import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/tokens.dart';

/// Studio mark: two overlapping rounded squares, one solid and one outlined,
/// for the two scripts the studio works in. The solid square sits toward the
/// reading start and the pair mirrors in RTL.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 26});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _BrandMarkPainter(
        solid: colors.sand,
        outline: colors.nileLight,
        knockout: colors.night,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({
    required this.solid,
    required this.outline,
    required this.knockout,
    required this.rtl,
  });

  final Color solid;
  final Color outline;
  final Color knockout;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    final radius = Radius.circular(6 * unit);

    Rect square(double left) {
      final a = (rtl ? 24 - left : left) * unit;
      final b = (rtl ? 24 - left - 14 : left + 14) * unit;
      return Rect.fromLTRB(math.min(a, b), 0, math.max(a, b), 14 * unit);
    }

    // Solid square, raised toward the top-start corner.
    final back = square(3).shift(Offset(0, 3 * unit));
    canvas.drawRRect(
      RRect.fromRectAndRadius(back, radius),
      Paint()..color = solid,
    );

    // Outlined square, overlapping it toward the bottom-end corner.
    final front = square(7).shift(Offset(0, 7 * unit));
    canvas.drawRRect(
      RRect.fromRectAndRadius(front, radius),
      Paint()..color = knockout,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(front, radius),
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * unit,
    );
  }

  @override
  bool shouldRepaint(_BrandMarkPainter oldDelegate) =>
      oldDelegate.solid != solid ||
      oldDelegate.outline != outline ||
      oldDelegate.knockout != knockout ||
      oldDelegate.rtl != rtl;
}
