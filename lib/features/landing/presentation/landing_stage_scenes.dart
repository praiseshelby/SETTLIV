import 'dart:math' as math;
import 'package:flutter/material.dart';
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

/// Draws abstract, grid-snapped vector scenes for the 6 hero showcase states.
/// Uses 1px and 1.5px hairlines, max 3 hues per scene, and zero invented names or amounts.
class LandingScenePainter extends CustomPainter {
  final int sceneIndex;
  final double progress;
  final bool isPhone;

  const LandingScenePainter({
    required this.sceneIndex,
    required this.progress,
    this.isPhone = false,
  });

  double _snap(double v) => (v * 2).roundToDouble() / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    switch (sceneIndex) {
      case 0:
        _paintGroups(canvas, size, t);
        break;
      case 1:
        _paintSettleUp(canvas, size, t);
        break;
      case 2:
        _paintUpi(canvas, size, t);
        break;
      case 3:
        _paintQuickAdd(canvas, size, t);
        break;
      case 4:
        _paintPasteSms(canvas, size, t);
        break;
      default:
        _paintInsights(canvas, size, t);
        break;
    }
  }

  void _paintGroups(Canvas canvas, Size size, double t) {
    final center = Offset(_snap(size.width * 0.5), _snap(size.height * 0.44));
    final rOuter = math.min(size.width, size.height) * 0.30;
    final rInner = rOuter * 0.56;

    final ringPaint = Paint()
      ..color = LandingColors.hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, rOuter, ringPaint);
    canvas.drawCircle(center, rInner, ringPaint);

    final angles = [-math.pi / 2, math.pi / 6, 5 * math.pi / 6];
    final nodeColors = [
      LandingColors.emerald,
      LandingColors.azure,
      LandingColors.coral,
    ];

    for (var i = 0; i < 3; i++) {
      final startR = rOuter * 1.35;
      final endR = rOuter;
      final curR = startR + (endR - startR) * t;
      final a = angles[i];
      final pos = Offset(
        _snap(center.dx + math.cos(a) * curR),
        _snap(center.dy + math.sin(a) * curR),
      );

      final linkPaint = Paint()
        ..color = LandingColors.ink.withOpacity(0.16 * t)
        ..strokeWidth = 1.5;
      canvas.drawLine(center, pos, linkPaint);

      canvas.drawCircle(
        pos,
        isPhone ? 7 : 9,
        Paint()..color = nodeColors[i].withOpacity(0.18),
      );
      canvas.drawCircle(
        pos,
        isPhone ? 4 : 5,
        Paint()..color = nodeColors[i],
      );
    }

    canvas.drawCircle(
      center,
      isPhone ? 8 : 10,
      Paint()..color = LandingColors.ink,
    );

    if (!isPhone) {
      _drawChipsRow(
        canvas,
        Offset(size.width * 0.5, size.height * 0.85),
        const ['Code', 'Link', 'Username'],
      );
    }
  }

  void _paintSettleUp(Canvas canvas, Size size, double t) {
    final nodes = [
      Offset(_snap(size.width * 0.22), _snap(size.height * 0.30)),
      Offset(_snap(size.width * 0.78), _snap(size.height * 0.30)),
      Offset(_snap(size.width * 0.25), _snap(size.height * 0.68)),
      Offset(_snap(size.width * 0.75), _snap(size.height * 0.68)),
    ];

    final fadeOld = (1.0 - (t * 1.4).clamp(0.0, 1.0));
    if (fadeOld > 0.02) {
      final oldArc = Paint()
        ..color = LandingColors.coral.withOpacity(0.45 * fadeOld)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawLine(nodes[0], nodes[1], oldArc);
      canvas.drawLine(nodes[1], nodes[3], oldArc);
      canvas.drawLine(nodes[2], nodes[0], oldArc);
      canvas.drawLine(nodes[2], nodes[3], oldArc);
    }

    final singleProgress = ((t - 0.25) / 0.55).clamp(0.0, 1.0);
    if (singleProgress > 0) {
      final settlePaint = Paint()
        ..color = LandingColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;
      final p0 = nodes[2];
      final p1 = Offset.lerp(nodes[2], nodes[1], singleProgress)!;
      canvas.drawLine(p0, p1, settlePaint);
    }

    for (var i = 0; i < nodes.length; i++) {
      final c = i.isEven ? LandingColors.coral : LandingColors.emerald;
      canvas.drawCircle(nodes[i], isPhone ? 5 : 6.5, Paint()..color = c);
    }

    if (t > 0.7) {
      final checkAlpha = ((t - 0.7) / 0.3).clamp(0.0, 1.0);
      _drawCheckBadge(
        canvas,
        Offset(_snap(size.width * 0.5), _snap(size.height * 0.5)),
        checkAlpha,
      );
    }
  }

  void _paintUpi(Canvas canvas, Size size, double t) {
    final center = Offset(_snap(size.width * 0.5), _snap(size.height * 0.44));
    final qrSize = isPhone ? 52.0 : 68.0;
    final left = _snap(center.dx - qrSize / 2);
    final top = _snap(center.dy - qrSize / 2);

    final boxPaint = Paint()
      ..color = LandingColors.ink.withOpacity(0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, qrSize, qrSize),
        const Radius.circular(10),
      ),
      boxPaint,
    );

    final cell = qrSize / 4;
    final gridPaint = Paint()..color = LandingColors.ink.withOpacity(0.75);
    const pattern = [
      [1, 1, 0, 1],
      [1, 0, 1, 0],
      [0, 1, 1, 1],
      [1, 0, 1, 1],
    ];
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (pattern[r][c] == 1) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                left + c * cell + 3,
                top + r * cell + 3,
                cell - 6,
                cell - 6,
              ),
              const Radius.circular(2),
            ),
            gridPaint,
          );
        }
      }
    }

    _drawTag(
      canvas,
      Offset(center.dx, top + qrSize + 18),
      'UPI',
      LandingColors.azure,
    );

    if (t > 0.62) {
      final checkAlpha = ((t - 0.62) / 0.38).clamp(0.0, 1.0);
      _drawCheckBadge(
        canvas,
        Offset(left + qrSize - 4, top + 4),
        checkAlpha,
      );
    }
  }

  void _paintQuickAdd(Canvas canvas, Size size, double t) {
    const labels = ['Amount', 'Category', 'People'];
    final padX = isPhone ? 12.0 : 20.0;
    final rowW = size.width - padX * 2;
    final rowH = isPhone ? 24.0 : 30.0;
    final startY = isPhone ? 18.0 : 28.0;
    final gap = isPhone ? 10.0 : 14.0;

    for (var i = 0; i < 3; i++) {
      final y = _snap(startY + i * (rowH + gap));
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(padX, y, rowW, rowH),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = LandingColors.background,
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = LandingColors.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

      _drawLeftLabel(canvas, Offset(padX + 10, y + rowH / 2), labels[i]);

      final fillProgress = ((t - i * 0.18) / 0.45).clamp(0.0, 1.0);
      if (fillProgress > 0) {
        final barW = (rowW * 0.34) * fillProgress;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              padX + rowW - barW - 10,
              y + rowH * 0.35,
              barW,
              rowH * 0.30,
            ),
            const Radius.circular(4),
          ),
          Paint()
            ..color = i == 0
                ? LandingColors.azure.withOpacity(0.75)
                : LandingColors.emerald.withOpacity(0.65),
        );
      }
    }
  }

  void _paintPasteSms(Canvas canvas, Size size, double t) {
    final padX = isPhone ? 12.0 : 20.0;
    final w = size.width - padX * 2;

    // Grey SMS lines at top resolving into 3 labelled fields below
    for (var i = 0; i < 2; i++) {
      final lineW = w * (i == 0 ? 0.86 : 0.62);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(padX, 18.0 + i * 11, lineW, 5),
          const Radius.circular(2.5),
        ),
        Paint()..color = LandingColors.ink3.withOpacity(0.35),
      );
    }

    const fields = ['Amount', 'Merchant', 'Date'];
    final fieldTop = isPhone ? 48.0 : 62.0;
    final rowH = isPhone ? 20.0 : 25.0;
    final gap = isPhone ? 7.0 : 10.0;

    for (var i = 0; i < 3; i++) {
      final fProgress = ((t - i * 0.16) / 0.45).clamp(0.0, 1.0);
      final y = _snap(fieldTop + i * (rowH + gap));
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(padX, y, w, rowH),
        const Radius.circular(7),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = LandingColors.azureTint.withOpacity(0.45 * fProgress),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = LandingColors.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      _drawLeftLabel(canvas, Offset(padX + 8, y + rowH / 2), fields[i]);

      if (fProgress > 0) {
        final barW = w * 0.28 * fProgress;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(padX + w - barW - 8, y + rowH * 0.34, barW, rowH * 0.32),
            const Radius.circular(3),
          ),
          Paint()..color = LandingColors.azure.withOpacity(0.75),
        );
      }
    }
  }

  void _paintInsights(Canvas canvas, Size size, double t) {
    final padX = isPhone ? 14.0 : 22.0;
    final baseY = _snap(size.height * 0.78);
    final maxH = size.height * 0.48;
    const heights = [0.38, 0.62, 0.48, 0.86, 0.72];
    final availW = size.width - padX * 2;
    final barW = (availW / heights.length) * 0.56;
    final step = availW / heights.length;

    final points = <Offset>[];
    for (var i = 0; i < heights.length; i++) {
      final barGrow = ((t - i * 0.08) / 0.6).clamp(0.0, 1.0);
      final h = maxH * heights[i] * barGrow;
      final x = _snap(padX + i * step + (step - barW) / 2);
      final y = _snap(baseY - h);
      final isPeak = i == 3;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barW, h),
          const Radius.circular(4),
        ),
        Paint()
          ..color = isPeak
              ? LandingColors.azure
              : LandingColors.azureTint,
      );
      points.add(Offset(x + barW / 2, y - 8));
    }

    if (t > 0.25) {
      final path = Path();
      for (var i = 0; i < points.length; i++) {
        if (i == 0) {
          path.moveTo(points[i].dx, points[i].dy);
        } else {
          path.lineTo(points[i].dx, points[i].dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = LandingColors.emerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  void _drawCheckBadge(Canvas canvas, Offset center, double alpha) {
    final r = isPhone ? 10.0 : 13.0;
    canvas.drawCircle(
      center,
      r,
      Paint()..color = LandingColors.emerald.withOpacity(alpha),
    );
    final check = Path()
      ..moveTo(center.dx - r * 0.38, center.dy)
      ..lineTo(center.dx - r * 0.08, center.dy + r * 0.30)
      ..lineTo(center.dx + r * 0.40, center.dy - r * 0.26);
    canvas.drawPath(
      check,
      Paint()
        ..color = LandingColors.surface.withOpacity(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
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

  void _drawChipsRow(Canvas canvas, Offset center, List<String> labels) {
    const gap = 8.0;
    final painters = labels
        .map(
          (l) => TextPainter(
            text: TextSpan(
              text: l,
              style: const TextStyle(
                color: LandingColors.ink2,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout(),
        )
        .toList();
    final totalW =
        painters.fold<double>(0, (s, p) => s + p.width + 16) + gap * (labels.length - 1);
    var x = center.dx - totalW / 2;
    for (final p in painters) {
      final w = p.width + 16;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, center.dy - 11, w, 22),
        const Radius.circular(6),
      );
      canvas.drawRRect(rect, Paint()..color = LandingColors.background);
      canvas.drawRRect(
        rect,
        Paint()
          ..color = LandingColors.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      p.paint(canvas, Offset(x + 8, center.dy - p.height / 2));
      x += w + gap;
    }
  }

  @override
  bool shouldRepaint(covariant LandingScenePainter oldDelegate) {
    return oldDelegate.sceneIndex != sceneIndex ||
        oldDelegate.progress != progress ||
        oldDelegate.isPhone != isPhone;
  }
}
