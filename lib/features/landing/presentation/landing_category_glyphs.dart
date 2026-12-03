import 'dart:math' as math;
import 'package:flutter/material.dart';

enum LandingCategory {
  rent,
  food,
  groceries,
  travel,
  fuel,
  bills,
  shopping,
  entertainment,
  health,
  gifts,
  subscriptions,
  other,
}

/// Draws one of the 12 custom grid-snapped category glyphs using 1.5px hairlines.
void drawLandingCategoryGlyph(
  Canvas canvas,
  Rect rect,
  LandingCategory category,
  Color color, {
  double strokeWidth = 1.5,
}) {
  final p = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final cx = rect.center.dx;
  final cy = rect.center.dy;
  final r = math.min(rect.width, rect.height) * 0.38;

  switch (category) {
    case LandingCategory.rent:
      final roof = Path()
        ..moveTo(cx - r, cy - r * 0.1)
        ..lineTo(cx, cy - r * 0.9)
        ..lineTo(cx + r, cy - r * 0.1);
      canvas.drawPath(roof, p);
      canvas.drawRect(
        Rect.fromLTRB(cx - r * 0.72, cy - r * 0.1, cx + r * 0.72, cy + r * 0.85),
        p,
      );
      break;

    case LandingCategory.food:
      canvas.drawCircle(Offset(cx, cy), r * 0.78, p);
      canvas.drawLine(
        Offset(cx - r * 0.28, cy - r * 0.32),
        Offset(cx - r * 0.28, cy + r * 0.32),
        p,
      );
      canvas.drawLine(
        Offset(cx + r * 0.28, cy - r * 0.32),
        Offset(cx + r * 0.28, cy + r * 0.32),
        p,
      );
      break;

    case LandingCategory.groceries:
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + r * 0.18),
            width: r * 1.5,
            height: r * 1.15,
          ),
          const Radius.circular(2.5),
        ),
        p,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, cy - r * 0.38),
          width: r * 0.75,
          height: r * 0.75,
        ),
        math.pi,
        math.pi,
        false,
        p,
      );
      break;

    case LandingCategory.travel:
      final plane = Path()
        ..moveTo(cx - r * 0.85, cy + r * 0.1)
        ..lineTo(cx + r * 0.85, cy - r * 0.45)
        ..lineTo(cx + r * 0.15, cy + r * 0.75)
        ..lineTo(cx - r * 0.1, cy + r * 0.2)
        ..close();
      canvas.drawPath(plane, p);
      break;

    case LandingCategory.fuel:
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx - r * 0.12, cy + r * 0.05),
            width: r * 0.95,
            height: r * 1.35,
          ),
          const Radius.circular(2),
        ),
        p,
      );
      canvas.drawLine(
        Offset(cx + r * 0.36, cy - r * 0.3),
        Offset(cx + r * 0.72, cy + r * 0.2),
        p,
      );
      break;

    case LandingCategory.bills:
      final bolt = Path()
        ..moveTo(cx + r * 0.15, cy - r * 0.85)
        ..lineTo(cx - r * 0.45, cy + r * 0.05)
        ..lineTo(cx + r * 0.05, cy + r * 0.05)
        ..lineTo(cx - r * 0.15, cy + r * 0.85)
        ..lineTo(cx + r * 0.48, cy - r * 0.05)
        ..lineTo(cx - r * 0.02, cy - r * 0.05)
        ..close();
      canvas.drawPath(bolt, p);
      break;

    case LandingCategory.shopping:
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + r * 0.1),
            width: r * 1.35,
            height: r * 1.2,
          ),
          const Radius.circular(2),
        ),
        p,
      );
      canvas.drawLine(
        Offset(cx - r * 0.35, cy - r * 0.5),
        Offset(cx - r * 0.35, cy - r * 0.85),
        p,
      );
      canvas.drawLine(
        Offset(cx + r * 0.35, cy - r * 0.5),
        Offset(cx + r * 0.35, cy - r * 0.85),
        p,
      );
      break;

    case LandingCategory.entertainment:
      final play = Path()
        ..moveTo(cx - r * 0.45, cy - r * 0.65)
        ..lineTo(cx + r * 0.72, cy)
        ..lineTo(cx - r * 0.45, cy + r * 0.65)
        ..close();
      canvas.drawPath(play, p);
      break;

    case LandingCategory.health:
      canvas.drawLine(
        Offset(cx, cy - r * 0.68),
        Offset(cx, cy + r * 0.68),
        p,
      );
      canvas.drawLine(
        Offset(cx - r * 0.68, cy),
        Offset(cx + r * 0.68, cy),
        p,
      );
      break;

    case LandingCategory.gifts:
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(cx, cy + r * 0.2),
          width: r * 1.35,
          height: r * 1.0,
        ),
        p,
      );
      canvas.drawLine(
        Offset(cx, cy - r * 0.3),
        Offset(cx, cy + r * 0.7),
        p,
      );
      canvas.drawLine(
        Offset(cx - r * 0.68, cy - r * 0.3),
        Offset(cx + r * 0.68, cy - r * 0.3),
        p,
      );
      break;

    case LandingCategory.subscriptions:
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.72),
        -math.pi * 0.8,
        math.pi * 1.4,
        false,
        p,
      );
      canvas.drawCircle(Offset(cx, cy), r * 0.16, p);
      break;

    case LandingCategory.other:
      canvas.drawCircle(Offset(cx - r * 0.45, cy), r * 0.14, p);
      canvas.drawCircle(Offset(cx, cy), r * 0.14, p);
      canvas.drawCircle(Offset(cx + r * 0.45, cy), r * 0.14, p);
      break;
  }
}

class LandingCategoryGlyph extends StatelessWidget {
  final LandingCategory category;
  final Color color;
  final double size;

  const LandingCategoryGlyph({
    super.key,
    required this.category,
    required this.color,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LandingCategoryGlyphPainter(category: category, color: color),
    );
  }
}

class _LandingCategoryGlyphPainter extends CustomPainter {
  final LandingCategory category;
  final Color color;

  const _LandingCategoryGlyphPainter({
    required this.category,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    drawLandingCategoryGlyph(canvas, Offset.zero & size, category, color);
  }

  @override
  bool shouldRepaint(covariant _LandingCategoryGlyphPainter oldDelegate) {
    return oldDelegate.category != category || oldDelegate.color != color;
  }
}
