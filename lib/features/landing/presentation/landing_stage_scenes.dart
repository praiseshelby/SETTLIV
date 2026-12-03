import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'landing_category_glyphs.dart';
import 'landing_colors.dart';

class LandingSceneSpec {
  final String number;
  final String title;
  final String label;

  const LandingSceneSpec({
    required this.number,
    required this.title,
    required this.label,
  });
}

const List<LandingSceneSpec> kLandingScenes = [
  LandingSceneSpec(number: '01', title: 'Groups', label: 'Code · Link · Username'),
  LandingSceneSpec(number: '02', title: 'Settle up', label: 'Fewest transfers'),
  LandingSceneSpec(number: '03', title: 'UPI settlement', label: 'QR · Instant check'),
  LandingSceneSpec(number: '04', title: 'Quick add', label: 'Amount · Category · People'),
  LandingSceneSpec(number: '05', title: 'Paste bank SMS', label: 'Amount · Merchant · Date'),
  LandingSceneSpec(number: '06', title: 'Insights', label: 'Spend rhythm'),
];

/// Craft-bar CustomPainter for the 6 hero showcase scenes.
/// Every scene renders 4 depth layers, real UI component replicas (cards, avatar rings,
/// custom category glyphs, toggles, chips, keypad, QR matrix, progress arcs),
/// a >=3:1 saturated focal element, and 3 motion tiers (story, ambient, micro-details).
class LandingScenePainter extends CustomPainter {
  final int sceneIndex;
  final double progress;
  final double ambient;
  final bool isPhone;

  const LandingScenePainter({
    required this.sceneIndex,
    required this.progress,
    required this.ambient,
    this.isPhone = false,
  });

  double _snap(double v) => (v * 2).roundToDouble() / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final t = const Cubic(0.22, 1.0, 0.36, 1.0)
        .transform(progress.clamp(0.0, 1.0));
    final drift = math.sin(ambient * 2 * math.pi);

    switch (sceneIndex) {
      case 0:
        _paintGroups(canvas, size, t, drift);
        break;
      case 1:
        _paintSettleUp(canvas, size, t, drift);
        break;
      case 2:
        _paintUpi(canvas, size, t, drift);
        break;
      case 3:
        _paintQuickAdd(canvas, size, t, drift);
        break;
      case 4:
        _paintPasteSms(canvas, size, t, drift);
        break;
      default:
        _paintInsights(canvas, size, t, drift);
        break;
    }
  }

  // Scene 01: Groups — 4 layers: tinted backdrop, group card + avatar rings + category glyphs,
  // saturated azure hub + emerald/coral nodes, foreground code/link/username chips.
  void _paintGroups(Canvas canvas, Size size, double t, double drift) {
    // Layer 1: Backdrop field
    final center = Offset(_snap(size.width * 0.5), _snap(size.height * 0.42));
    final auraR = math.min(size.width, size.height) * 0.44;
    canvas.drawCircle(
      center,
      auraR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            LandingColors.azureTint.withOpacity(0.75),
            LandingColors.azureTint.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: auraR)),
    );

    // Layer 2: Mid UI card replica (group card header + orbit rings + category glyph)
    final cardW = size.width * (isPhone ? 0.84 : 0.78);
    final cardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + drift * 1.5),
        width: cardW,
        height: size.height * 0.56,
      ),
      const Radius.circular(12),
    );
    canvas.drawRRect(cardRect, Paint()..color = LandingColors.surface);
    canvas.drawRRect(
      cardRect,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final rOuter = math.min(size.width, size.height) * 0.22;
    canvas.drawCircle(
      center,
      rOuter,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Layer 3: Hero focal element — saturated azure hub + joining emerald/coral avatar rings
    final angles = [-math.pi / 2, math.pi / 6, 5 * math.pi / 6];
    final colors = [
      LandingColors.emerald,
      LandingColors.azure,
      LandingColors.coral,
    ];
    for (var i = 0; i < 3; i++) {
      final curR = rOuter * (1.35 - 0.35 * t);
      final a = angles[i] + drift * 0.08;
      final pos = Offset(
        _snap(center.dx + math.cos(a) * curR),
        _snap(center.dy + math.sin(a) * curR),
      );
      canvas.drawLine(
        center,
        pos,
        Paint()
          ..color = colors[i].withOpacity(0.32 * t)
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(pos, isPhone ? 9 : 11, Paint()..color = LandingColors.surface);
      canvas.drawCircle(
        pos,
        isPhone ? 9 : 11,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(pos, isPhone ? 4 : 5, Paint()..color = colors[i]);
    }

    canvas.drawCircle(
      center,
      isPhone ? 12 : 15,
      Paint()..color = LandingColors.azure,
    );
    drawLandingCategoryGlyph(
      canvas,
      Rect.fromCenter(
        center: center,
        width: isPhone ? 14 : 16,
        height: isPhone ? 14 : 16,
      ),
      LandingCategory.rent,
      LandingColors.surface,
      strokeWidth: 1.5,
    );

    // Layer 4: Foreground chips ("Code", "Link", "Username")
    if (!isPhone) {
      _drawChipsRow(
        canvas,
        Offset(size.width * 0.5, size.height * 0.86),
        const ['Code', 'Link', 'Username'],
        activeIndex: 0,
      );
    }
  }

  // Scene 02: Settle up — 4 layers: mint backdrop, balance list rows with skeleton bars + glyph,
  // saturated coral->emerald transfer arc reduction, path-trimmed check draw-on.
  void _paintSettleUp(Canvas canvas, Size size, double t, double drift) {
    // Layer 1: Backdrop field
    final center = Offset(_snap(size.width * 0.5), _snap(size.height * 0.48));
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.08, size.height * 0.1, size.width * 0.84, size.height * 0.8),
      Paint()..color = LandingColors.background.withOpacity(0.65),
    );

    // Layer 2: Mid UI replica — 2 mini balance rows with avatar rings + skeleton bars
    final padX = isPhone ? 12.0 : 20.0;
    final rowW = size.width - padX * 2;
    for (var i = 0; i < 2; i++) {
      final y = _snap(16.0 + i * (isPhone ? 26.0 : 30.0));
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(padX, y, rowW, isPhone ? 20 : 24),
        const Radius.circular(8),
      );
      canvas.drawRRect(rect, Paint()..color = LandingColors.surface);
      canvas.drawRRect(
        rect,
        Paint()
          ..color = LandingColors.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      final dotColor = i == 0 ? LandingColors.coral : LandingColors.emerald;
      canvas.drawCircle(
        Offset(padX + 12, y + (isPhone ? 10 : 12)),
        4,
        Paint()..color = dotColor,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(padX + 24, y + (isPhone ? 7 : 9), rowW * (i == 0 ? 0.36 : 0.44), 5),
          const Radius.circular(2.5),
        ),
        Paint()..color = LandingColors.ink3.withOpacity(0.32),
      );
    }

    // Layer 3: Hero focal element — multi-arc collapse into single emerald transfer arc
    final nodes = [
      Offset(_snap(size.width * 0.22), _snap(size.height * 0.56 + drift * 2)),
      Offset(_snap(size.width * 0.78), _snap(size.height * 0.56 - drift * 2)),
      Offset(_snap(size.width * 0.26), _snap(size.height * 0.80)),
      Offset(_snap(size.width * 0.74), _snap(size.height * 0.80)),
    ];

    final fadeOld = (1.0 - (t * 1.45).clamp(0.0, 1.0));
    if (fadeOld > 0.02) {
      final oldArc = Paint()
        ..color = LandingColors.coral.withOpacity(0.60 * fadeOld)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawLine(nodes[0], nodes[1], oldArc);
      canvas.drawLine(nodes[1], nodes[3], oldArc);
      canvas.drawLine(nodes[2], nodes[0], oldArc);
      canvas.drawLine(nodes[2], nodes[3], oldArc);
    }

    final singleP = ((t - 0.22) / 0.52).clamp(0.0, 1.0);
    if (singleP > 0) {
      final arcPath = Path()
        ..moveTo(nodes[2].dx, nodes[2].dy)
        ..quadraticBezierTo(center.dx, size.height * 0.54, nodes[1].dx, nodes[1].dy);
      _drawTrimmedPath(
        canvas,
        arcPath,
        singleP,
        Paint()
          ..color = LandingColors.emerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }

    for (var i = 0; i < nodes.length; i++) {
      final c = i.isEven ? LandingColors.coral : LandingColors.emerald;
      canvas.drawCircle(nodes[i], isPhone ? 5.5 : 7, Paint()..color = c);
    }

    // Layer 4: Foreground stroke-drawn check badge
    if (t > 0.65) {
      final checkP = ((t - 0.65) / 0.35).clamp(0.0, 1.0);
      _drawCheckBadge(
        canvas,
        Offset(center.dx, _snap(size.height * 0.68)),
        checkP,
      );
    }
  }

  // Scene 03: UPI settlement — 4 layers: azure tint field, glass sheet replica with handle bar,
  // saturated QR matrix + UPI badge + shimmer sweep, path-trimmed check resolution.
  void _paintUpi(Canvas canvas, Size size, double t, double drift) {
    final center = Offset(_snap(size.width * 0.5), _snap(size.height * 0.46));

    // Layer 1: Backdrop field
    canvas.drawCircle(
      center,
      math.min(size.width, size.height) * 0.42,
      Paint()..color = LandingColors.azureTint.withOpacity(0.55),
    );

    // Layer 2: Mid UI replica — modal card with top handle & QR frame
    final sheetW = isPhone ? size.width * 0.84 : size.width * 0.58;
    final sheetH = size.height * 0.76;
    final sheetRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: sheetW, height: sheetH),
      const Radius.circular(14),
    );
    canvas.drawRRect(sheetRect, Paint()..color = LandingColors.surface);
    canvas.drawRRect(
      sheetRect,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy - sheetH * 0.42),
          width: 28,
          height: 3,
        ),
        const Radius.circular(1.5),
      ),
      Paint()..color = LandingColors.ink3.withOpacity(0.35),
    );

    // Layer 3: Hero focal element — crisp QR matrix + UPI tag + shimmer sweep
    final qrSize = isPhone ? 52.0 : 72.0;
    final left = _snap(center.dx - qrSize / 2);
    final top = _snap(center.dy - qrSize / 2 - 8);
    final cell = qrSize / 5;
    const matrix = [
      [1, 1, 0, 1, 1],
      [1, 0, 1, 0, 1],
      [0, 1, 1, 1, 0],
      [1, 0, 1, 0, 1],
      [1, 1, 0, 1, 1],
    ];
    final qrPaint = Paint()..color = LandingColors.ink;
    for (var r = 0; r < 5; r++) {
      for (var c = 0; c < 5; c++) {
        if (matrix[r][c] == 1) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(left + c * cell + 1.5, top + r * cell + 1.5, cell - 3, cell - 3),
              const Radius.circular(2),
            ),
            qrPaint,
          );
        }
      }
    }

    // Subtle shimmer sweep across QR
    final sweepX = left + ((t * 1.4) % 1.0) * qrSize;
    canvas.drawRect(
      Rect.fromLTWH(sweepX - 6, top, 12, qrSize),
      Paint()..color = LandingColors.cyan.withOpacity(0.22),
    );

    _drawTag(
      canvas,
      Offset(center.dx, top + qrSize + 18),
      'UPI',
      LandingColors.azure,
    );

    // Layer 4: Foreground check draw-on
    if (t > 0.58) {
      final checkP = ((t - 0.58) / 0.42).clamp(0.0, 1.0);
      _drawCheckBadge(
        canvas,
        Offset(left + qrSize + 4, top + drift * 1.5),
        checkP,
      );
    }
  }

  // Scene 04: Quick add — 4 layers: backdrop, Amount/Category/People fields + mini keypad,
  // saturated shimmer-to-filled bars + category glyph, foreground confirm button.
  void _paintQuickAdd(Canvas canvas, Size size, double t, double drift) {
    final padX = isPhone ? 12.0 : 18.0;
    final w = size.width - padX * 2;
    const labels = ['Amount', 'Category', 'People'];
    final rowH = isPhone ? 22.0 : 26.0;
    final gap = isPhone ? 7.0 : 9.0;
    final startY = isPhone ? 14.0 : 18.0;

    // Layer 1: Backdrop field
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(padX - 4, startY - 4, w + 8, size.height - 20),
        const Radius.circular(12),
      ),
      Paint()..color = LandingColors.background.withOpacity(0.75),
    );

    // Layer 2 & 3: Fields filling from shimmer + category glyph
    for (var i = 0; i < 3; i++) {
      final y = _snap(startY + i * (rowH + gap));
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(padX, y, w, rowH),
        const Radius.circular(8),
      );
      canvas.drawRRect(rect, Paint()..color = LandingColors.surface);
      canvas.drawRRect(
        rect,
        Paint()
          ..color = LandingColors.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

      _drawLeftLabel(canvas, Offset(padX + 10, y + rowH / 2), labels[i]);

      final fillP = ((t - i * 0.16) / 0.48).clamp(0.0, 1.0);
      if (i == 1) {
        drawLandingCategoryGlyph(
          canvas,
          Rect.fromCenter(
            center: Offset(padX + w - 18, y + rowH / 2),
            width: 14,
            height: 14,
          ),
          LandingCategory.food,
          fillP > 0.4 ? LandingColors.emerald : LandingColors.ink3,
          strokeWidth: 1.5,
        );
      } else if (fillP > 0) {
        final barW = w * 0.32 * fillP;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(padX + w - barW - 10, y + rowH * 0.34, barW, rowH * 0.32),
            const Radius.circular(4),
          ),
          Paint()
            ..color = i == 0 ? LandingColors.azure : LandingColors.emerald,
        );
      }
    }

    // Layer 4: Foreground mini keypad grid + active key highlight (browser frame)
    if (!isPhone) {
      final padTop = startY + 3 * (rowH + gap) + 6;
      final cellW = (w - 16) / 3;
      const cellH = 14.0;
      for (var r = 0; r < 2; r++) {
        for (var c = 0; c < 3; c++) {
          final kx = _snap(padX + c * (cellW + 8));
          final ky = _snap(padTop + r * (cellH + 6));
          final isHot = (r == 0 && c == 1) && t > 0.35;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(kx, ky, cellW, cellH),
              const Radius.circular(5),
            ),
            Paint()
              ..color = isHot ? LandingColors.azure : LandingColors.surface,
          );
        }
      }
    }
  }

  // Scene 05: Paste bank SMS — 4 layers: backdrop, SMS bubble with skeleton lines,
  // morphing connector + saturated Amount/Merchant/Date fields, foreground check pill.
  void _paintPasteSms(Canvas canvas, Size size, double t, double drift) {
    final padX = isPhone ? 12.0 : 18.0;
    final w = size.width - padX * 2;

    // Layer 1 & 2: Top SMS bubble with varied-width skeleton text lines
    final smsRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(padX, 14, w, isPhone ? 34 : 40),
      const Radius.circular(10),
    );
    canvas.drawRRect(smsRect, Paint()..color = LandingColors.background);
    canvas.drawRRect(
      smsRect,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    for (var i = 0; i < 2; i++) {
      final lineW = w * (i == 0 ? 0.78 : 0.54);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(padX + 10, 22.0 + i * 11, lineW, 5),
          const Radius.circular(2.5),
        ),
        Paint()..color = LandingColors.ink3.withOpacity(0.40),
      );
    }

    // Layer 3: Morphing into labelled Amount, Merchant, Date fields
    const fields = ['Amount', 'Merchant', 'Date'];
    final fieldTop = isPhone ? 58.0 : 66.0;
    final rowH = isPhone ? 20.0 : 25.0;
    final gap = isPhone ? 7.0 : 9.0;

    for (var i = 0; i < 3; i++) {
      final fP = ((t - i * 0.16) / 0.46).clamp(0.0, 1.0);
      final y = _snap(fieldTop + i * (rowH + gap));
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(padX, y, w, rowH),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = Color.lerp(
            LandingColors.surface,
            LandingColors.azureTint.withOpacity(0.55),
            fP,
          )!,
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = fP > 0.5 ? LandingColors.azure.withOpacity(0.35) : LandingColors.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      _drawLeftLabel(canvas, Offset(padX + 10, y + rowH / 2), fields[i]);

      if (fP > 0) {
        final barW = w * 0.28 * fP;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(padX + w - barW - 10, y + rowH * 0.34, barW, rowH * 0.32),
            const Radius.circular(3),
          ),
          Paint()..color = i == 0 ? LandingColors.azure : LandingColors.emerald,
        );
      }
    }

    // Layer 4: Foreground glyph on Merchant row
    if (!isPhone && t > 0.55) {
      drawLandingCategoryGlyph(
        canvas,
        Rect.fromCenter(
          center: Offset(padX + w - 18, fieldTop + rowH + gap + rowH / 2),
          width: 12,
          height: 12,
        ),
        LandingCategory.groceries,
        LandingColors.azure,
        strokeWidth: 1.5,
      );
    }
  }

  // Scene 06: Insights — 4 layers: grid backdrop, 5 proportional bars, saturated azure peak +
  // emerald trend line + growing progress arc, foreground category glyphs.
  void _paintInsights(Canvas canvas, Size size, double t, double drift) {
    final padX = isPhone ? 14.0 : 20.0;
    final chartW = isPhone ? size.width - padX * 2 : (size.width - padX * 2) * 0.64;
    final baseY = _snap(size.height * 0.78);
    final maxH = size.height * 0.46;

    // Layer 1: Hairline chart grid
    for (var g = 0; g < 3; g++) {
      final gy = _snap(baseY - (maxH / 2) * g);
      canvas.drawLine(
        Offset(padX, gy),
        Offset(padX + chartW, gy),
        Paint()
          ..color = LandingColors.hairline
          ..strokeWidth = 1.0,
      );
    }

    // Layer 2 & 3: Growing bars + peak azure bar + path-trimmed emerald trend line
    const heights = [0.38, 0.62, 0.48, 0.88, 0.72];
    final barW = (chartW / heights.length) * 0.54;
    final step = chartW / heights.length;
    final points = <Offset>[];

    for (var i = 0; i < heights.length; i++) {
      final grow = ((t - i * 0.08) / 0.58).clamp(0.0, 1.0);
      final h = maxH * heights[i] * grow;
      final x = _snap(padX + i * step + (step - barW) / 2);
      final y = _snap(baseY - h);
      final isPeak = i == 3;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barW, h),
          const Radius.circular(4),
        ),
        Paint()..color = isPeak ? LandingColors.azure : LandingColors.azureTint,
      );
      points.add(Offset(x + barW / 2, y - 8));
    }

    if (t > 0.2) {
      final lineP = ((t - 0.2) / 0.7).clamp(0.0, 1.0);
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      _drawTrimmedPath(
        canvas,
        path,
        lineP,
        Paint()
          ..color = LandingColors.emerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.75
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Layer 4: Growing progress arc + category glyph on browser frame
    if (!isPhone) {
      final arcCenter = Offset(_snap(size.width * 0.83), _snap(size.height * 0.50));
      const arcR = 24.0;
      canvas.drawCircle(
        arcCenter,
        arcR,
        Paint()
          ..color = LandingColors.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
      canvas.drawArc(
        Rect.fromCircle(center: arcCenter, radius: arcR),
        -math.pi / 2,
        math.pi * 1.45 * t,
        false,
        Paint()
          ..color = LandingColors.azure
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round,
      );
      drawLandingCategoryGlyph(
        canvas,
        Rect.fromCenter(center: arcCenter, width: 16, height: 16),
        LandingCategory.bills,
        LandingColors.ink,
        strokeWidth: 1.5,
      );
    }
  }

  void _drawTrimmedPath(Canvas canvas, Path path, double progress, Paint paint) {
    final metrics = path.computeMetrics();
    for (final ui.PathMetric metric in metrics) {
      final len = metric.length * progress.clamp(0.0, 1.0);
      canvas.drawPath(metric.extractPath(0, len), paint);
    }
  }

  void _drawCheckBadge(Canvas canvas, Offset center, double progress) {
    final r = isPhone ? 10.0 : 13.0;
    canvas.drawCircle(
      center,
      r,
      Paint()..color = LandingColors.emerald,
    );
    final check = Path()
      ..moveTo(center.dx - r * 0.38, center.dy)
      ..lineTo(center.dx - r * 0.08, center.dy + r * 0.30)
      ..lineTo(center.dx + r * 0.40, center.dy - r * 0.26);
    _drawTrimmedPath(
      canvas,
      check,
      progress,
      Paint()
        ..color = LandingColors.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _drawLeftLabel(Canvas canvas, Offset centerLeft, String text) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: LandingColors.ink2,
          fontSize: isPhone ? 9 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(centerLeft.dx, centerLeft.dy - tp.height / 2));
  }

  void _drawTag(Canvas canvas, Offset center, String text, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: isPhone ? 10 : 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    const padX = 10.0;
    const padY = 4.0;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: tp.width + padX * 2,
        height: tp.height + padY * 2,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = LandingColors.azureTint);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  void _drawChipsRow(
    Canvas canvas,
    Offset center,
    List<String> labels, {
    int activeIndex = 0,
  }) {
    const gap = 8.0;
    final painters = List.generate(labels.length, (i) {
      return TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: i == activeIndex ? LandingColors.surface : LandingColors.ink2,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
    final totalW =
        painters.fold<double>(0, (s, p) => s + p.width + 16) + gap * (labels.length - 1);
    var x = center.dx - totalW / 2;
    for (var i = 0; i < painters.length; i++) {
      final p = painters[i];
      final w = p.width + 16;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, center.dy - 11, w, 22),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = i == activeIndex ? LandingColors.azure : LandingColors.background,
      );
      if (i != activeIndex) {
        canvas.drawRRect(
          rect,
          Paint()
            ..color = LandingColors.hairline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
      }
      p.paint(canvas, Offset(x + 8, center.dy - p.height / 2));
      x += w + gap;
    }
  }

  @override
  bool shouldRepaint(covariant LandingScenePainter oldDelegate) {
    return oldDelegate.sceneIndex != sceneIndex ||
        oldDelegate.progress != progress ||
        oldDelegate.ambient != ambient ||
        oldDelegate.isPhone != isPhone;
  }
}
