import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'landing_category_glyphs.dart';
import 'landing_colors.dart';
import 'landing_craft_primitives.dart';
import 'landing_theme.dart';

/// Full 4-layer craft-bar illustration panel for each of the 9 /features sections.
class LandingFeatureIllustrationPanel extends StatefulWidget {
  final int sectionIndex;
  final bool disableAnimations;
  final bool isLite;

  const LandingFeatureIllustrationPanel({
    super.key,
    required this.sectionIndex,
    required this.disableAnimations,
    required this.isLite,
  });

  @override
  State<LandingFeatureIllustrationPanel> createState() =>
      _LandingFeatureIllustrationPanelState();
}

class _LandingFeatureIllustrationPanelState
    extends State<LandingFeatureIllustrationPanel>
    with TickerProviderStateMixin {
  late final AnimationController _storyCtrl;
  late final AnimationController _ambientCtrl;

  @override
  void initState() {
    super.initState();
    _storyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 14000),
    );
    if (!widget.disableAnimations && !widget.isLite) {
      _storyCtrl.repeat(reverse: true);
      _ambientCtrl.repeat();
    } else {
      _storyCtrl.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant LandingFeatureIllustrationPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disableAnimations || widget.isLite) {
      _storyCtrl.stop();
      _ambientCtrl.stop();
      _storyCtrl.value = 1.0;
    } else if (!_storyCtrl.isAnimating) {
      _storyCtrl.repeat(reverse: true);
      _ambientCtrl.repeat();
    }
  }

  @override
  void dispose() {
    _storyCtrl.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        height: 360,
        decoration: BoxDecoration(
          gradient: LandingColors.heroGradient,
          borderRadius: BorderRadius.circular(LandingPalette.radiusStage),
          border: Border.all(
            color: LandingColors.stageInnerHairline,
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: LandingColors.shadowTight,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
            BoxShadow(
              color: LandingColors.shadowWide,
              blurRadius: 40,
              offset: Offset(0, 18),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Top-left consistent light source
            Positioned(
              top: -70,
              left: -70,
              child: IgnorePointer(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        LandingColors.surface.withOpacity(0.24),
                        LandingColors.surface.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Positioned.fill(child: LandingStageGrainOverlay()),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: LandingGlassPane(
                  width: double.infinity,
                  height: 268,
                  padding: const EdgeInsets.all(20),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_storyCtrl, _ambientCtrl]),
                    builder: (context, _) {
                      return CustomPaint(
                        size: Size.infinite,
                        painter: _FeatureScenePainter(
                          sectionIndex: widget.sectionIndex,
                          progress: widget.disableAnimations ? 1.0 : _storyCtrl.value,
                          ambient: widget.disableAnimations ? 0.0 : _ambientCtrl.value,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureScenePainter extends CustomPainter {
  final int sectionIndex;
  final double progress;
  final double ambient;

  const _FeatureScenePainter({
    required this.sectionIndex,
    required this.progress,
    required this.ambient,
  });

  double _snap(double v) => (v * 2).roundToDouble() / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final t = LandingPalette.ease.transform(progress.clamp(0.0, 1.0));
    final drift = math.sin(ambient * 2 * math.pi);

    switch (sectionIndex) {
      case 0:
        _paintGroups(canvas, size, t, drift);
        break;
      case 1:
        _paintAdding(canvas, size, t, drift);
        break;
      case 2:
        _paintSplits(canvas, size, t, drift);
        break;
      case 3:
        _paintSettle(canvas, size, t, drift);
        break;
      case 4:
        _paintInsights(canvas, size, t, drift);
        break;
      case 5:
        _paintIndia(canvas, size, t, drift);
        break;
      case 6:
        _paintPrivacy(canvas, size, t, drift);
        break;
      case 7:
        _paintResponsiveDevices(canvas, size, t, drift);
        break;
      default:
        _paintFreeCore(canvas, size, t, drift);
        break;
    }
  }

  // 1. Groups: multi-user avatar rings, 8-char code pill, accept/decline toggles
  void _paintGroups(Canvas canvas, Size size, double t, double drift) {
    final cx = _snap(size.width * 0.5);
    final cy = _snap(size.height * 0.44);
    canvas.drawCircle(
      Offset(cx, cy),
      64,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final colors = [LandingColors.emerald, LandingColors.azure, LandingColors.coral];
    for (var i = 0; i < 3; i++) {
      final a = -math.pi / 2 + i * (2 * math.pi / 3) + drift * 0.08;
      final pos = Offset(_snap(cx + math.cos(a) * 64), _snap(cy + math.sin(a) * 64));
      canvas.drawLine(
        Offset(cx, cy),
        pos,
        Paint()
          ..color = colors[i].withOpacity(0.35)
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(pos, 12, Paint()..color = LandingColors.surface);
      canvas.drawCircle(
        pos,
        12,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(pos, 5, Paint()..color = colors[i]);
    }
    canvas.drawCircle(Offset(cx, cy), 18, Paint()..color = LandingColors.azure);
    drawLandingCategoryGlyph(
      canvas,
      Rect.fromCenter(center: Offset(cx, cy), width: 18, height: 18),
      LandingCategory.rent,
      LandingColors.surface,
    );

    // Bottom invite chips
    _drawPill(canvas, Offset(cx - 72, size.height - 20), '8-char code', LandingColors.azureTint, LandingColors.azure);
    _drawPill(canvas, Offset(cx + 64, size.height - 20), 'Accept · Decline', LandingColors.mintTint, LandingColors.emerald);
  }

  // 2. Adding expenses: Quick add + SMS parse rows
  void _paintAdding(Canvas canvas, Size size, double t, double drift) {
    final w = size.width;
    const labels = ['Quick add', 'Paste SMS', 'On-device'];
    const cats = [LandingCategory.food, LandingCategory.groceries, LandingCategory.bills];
    for (var i = 0; i < 3; i++) {
      final y = _snap(16.0 + i * 64.0);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, y, w, 50),
        const Radius.circular(12),
      );
      canvas.drawRRect(rect, Paint()..color = LandingColors.background);
      canvas.drawRRect(
        rect,
        Paint()
          ..color = i == 0 ? LandingColors.azure.withOpacity(0.35) : LandingColors.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      drawLandingCategoryGlyph(
        canvas,
        Rect.fromLTWH(16, y + 17, 16, 16),
        cats[i],
        i == 0 ? LandingColors.azure : LandingColors.ink2,
      );
      _drawLabel(canvas, Offset(44, y + 25), labels[i], LandingColors.ink);
      final barW = (w * 0.28) * ((t + i * 0.15).clamp(0.2, 1.0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w - barW - 16, y + 20, barW, 10),
          const Radius.circular(5),
        ),
        Paint()..color = i == 1 ? LandingColors.emerald : LandingColors.azure,
      );
    }
  }

  // 3. Splits and balances: Equal / Exact / Percent / Shares + diverging balance bar
  void _paintSplits(Canvas canvas, Size size, double t, double drift) {
    final w = size.width;
    const modes = ['Equal', 'Exact', 'Percent', 'Shares'];
    final chipW = (w - 24) / 4;
    for (var i = 0; i < 4; i++) {
      final x = i * (chipW + 8);
      final active = i == 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 12, chipW, 30),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = active ? LandingColors.azure : LandingColors.background,
      );
      _drawLabel(
        canvas,
        Offset(x + 12, 27),
        modes[i],
        active ? LandingColors.surface : LandingColors.ink2,
      );
    }

    // Diverging split bar
    final barY = 76.0;
    final emeraldW = (w * 0.56) * (0.6 + 0.4 * t);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, barY, emeraldW, 14),
        const Radius.circular(7),
      ),
      Paint()..color = LandingColors.emerald,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(emeraldW + 8, barY, w - emeraldW - 8, 14),
        const Radius.circular(7),
      ),
      Paint()..color = LandingColors.coral,
    );

    // 2 skeleton split rows
    for (var i = 0; i < 2; i++) {
      final y = 116.0 + i * 48.0;
      canvas.drawCircle(
        Offset(16, y + 16),
        12,
        Paint()
          ..color = i == 0 ? LandingColors.emerald : LandingColors.coral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(40, y + 12, w * (0.45 - i * 0.1), 8),
          const Radius.circular(4),
        ),
        Paint()..color = LandingColors.ink3.withOpacity(0.32),
      );
    }
  }

  // 4. Settling up: optimal settlement arcs -> fewest transfers -> check + UPI tag
  void _paintSettle(Canvas canvas, Size size, double t, double drift) {
    final left = Offset(_snap(size.width * 0.18), _snap(size.height * 0.46));
    final right = Offset(_snap(size.width * 0.82), _snap(size.height * 0.46));
    final mid = Offset(_snap(size.width * 0.5), _snap(size.height * 0.25));

    final arc = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, right.dx, right.dy);
    _drawTrimmedPath(
      canvas,
      arc,
      t,
      Paint()
        ..color = LandingColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(left, 14, Paint()..color = LandingColors.coral);
    canvas.drawCircle(right, 14, Paint()..color = LandingColors.emerald);
    _drawCheck(canvas, Offset(mid.dx, size.height * 0.52), t);
    _drawPill(canvas, Offset(mid.dx, size.height - 22), 'UPI · Fewest transfers', LandingColors.azureTint, LandingColors.azure);
  }

  // 5. Insights: 5 proportional bars + trend line + Month in review arc
  void _paintInsights(Canvas canvas, Size size, double t, double drift) {
    final chartW = size.width * 0.62;
    final baseY = size.height - 26;
    final maxH = size.height - 54;
    const bars = [0.40, 0.65, 0.50, 0.90, 0.72];
    final step = chartW / bars.length;
    final barW = step * 0.56;
    final pts = <Offset>[];

    for (var i = 0; i < bars.length; i++) {
      final h = maxH * bars[i] * t;
      final x = _snap(i * step);
      final y = _snap(baseY - h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, barW, h), const Radius.circular(5)),
        Paint()..color = i == 3 ? LandingColors.azure : LandingColors.azureTint,
      );
      pts.add(Offset(x + barW / 2, y - 8));
    }
    final line = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (var i = 1; i < pts.length; i++) {
      line.lineTo(pts[i].dx, pts[i].dy);
    }
    _drawTrimmedPath(
      canvas,
      line,
      t,
      Paint()
        ..color = LandingColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    final arcC = Offset(size.width * 0.82, size.height * 0.48);
    canvas.drawCircle(
      arcC,
      30,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawArc(
      Rect.fromCircle(center: arcC, radius: 30),
      -math.pi / 2,
      math.pi * 1.45 * t,
      false,
      Paint()
        ..color = LandingColors.azure
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    drawLandingCategoryGlyph(
      canvas,
      Rect.fromCenter(center: arcC, width: 20, height: 20),
      LandingCategory.shopping,
      LandingColors.ink,
    );
  }

  // 6. Built for India: rupee glyph + exact-paise grid + UPI pill
  void _paintIndia(Canvas canvas, Size size, double t, double drift) {
    final cx = _snap(size.width * 0.5);
    final cy = _snap(size.height * 0.42);
    canvas.drawCircle(
      Offset(cx, cy),
      54,
      Paint()..color = LandingColors.azureTint.withOpacity(0.65),
    );
    final tp = TextPainter(
      text: const TextSpan(
        text: '₹',
        style: TextStyle(
          color: LandingColors.azure,
          fontSize: 48,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));

    _drawPill(canvas, Offset(cx - 76, size.height - 24), 'Exact paise', LandingColors.mintTint, LandingColors.emerald);
    _drawPill(canvas, Offset(cx + 76, size.height - 24), 'Indian grouping', LandingColors.azureTint, LandingColors.azure);
  }

  // 7. Private by design: shield + RLS lock + on-device boundary
  void _paintPrivacy(Canvas canvas, Size size, double t, double drift) {
    final cx = _snap(size.width * 0.5);
    final cy = _snap(size.height * 0.42);
    final shield = Path()
      ..moveTo(cx, cy - 48)
      ..lineTo(cx + 40, cy - 30)
      ..lineTo(cx + 34, cy + 20)
      ..lineTo(cx, cy + 48)
      ..lineTo(cx - 34, cy + 20)
      ..lineTo(cx - 40, cy - 30)
      ..close();
    canvas.drawPath(shield, Paint()..color = LandingColors.mintTint);
    canvas.drawPath(
      shield,
      Paint()
        ..color = LandingColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    _drawCheck(canvas, Offset(cx, cy), t);
    _drawPill(canvas, Offset(cx, size.height - 22), 'Row-level security · On-device', LandingColors.azureTint, LandingColors.azure);
  }

  // 8. One app, every screen: three device frames morphing between layouts
  void _paintResponsiveDevices(Canvas canvas, Size size, double t, double drift) {
    final cy = _snap(size.height * 0.46);
    // Desktop expanded frame (left)
    final deskW = ui.lerpDouble(130, 146, t)!;
    final deskRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width * 0.25, cy), width: deskW, height: 112),
      const Radius.circular(10),
    );
    canvas.drawRRect(deskRect, Paint()..color = LandingColors.background);
    canvas.drawRRect(
      deskRect,
      Paint()
        ..color = LandingColors.azure
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(deskRect.left + 8, deskRect.top + 10, 28, 92),
        const Radius.circular(5),
      ),
      Paint()..color = LandingColors.azureTint,
    );

    // Web compact frame (middle)
    final midRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width * 0.56, cy + drift * 2), width: 74, height: 120),
      const Radius.circular(12),
    );
    canvas.drawRRect(midRect, Paint()..color = LandingColors.surface);
    canvas.drawRRect(
      midRect,
      Paint()
        ..color = LandingColors.ink.withOpacity(0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Mobile App frame (right) with docked bottom bar
    final appRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width * 0.80, cy - drift * 2), width: 64, height: 126),
      const Radius.circular(14),
    );
    canvas.drawRRect(appRect, Paint()..color = LandingColors.surface);
    canvas.drawRRect(
      appRect,
      Paint()
        ..color = LandingColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(appRect.left + 8, appRect.bottom - 18, 48, 10),
        const Radius.circular(5),
      ),
      Paint()..color = LandingColors.emerald.withOpacity(0.28),
    );
  }

  // 9. Free: free core, zero ads
  void _paintFreeCore(Canvas canvas, Size size, double t, double drift) {
    final cx = _snap(size.width * 0.5);
    final cy = _snap(size.height * 0.42);
    canvas.drawCircle(
      Offset(cx, cy),
      46,
      Paint()..color = LandingColors.mintTint,
    );
    _drawCheck(canvas, Offset(cx, cy), t);
    _drawPill(canvas, Offset(cx, size.height - 24), 'Free core · No ads', LandingColors.azureTint, LandingColors.azure);
  }

  void _drawTrimmedPath(Canvas canvas, Path path, double progress, Paint paint) {
    for (final ui.PathMetric metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)), paint);
    }
  }

  void _drawCheck(Canvas canvas, Offset center, double progress) {
    canvas.drawCircle(center, 18, Paint()..color = LandingColors.emerald);
    final p = Path()
      ..moveTo(center.dx - 7, center.dy)
      ..lineTo(center.dx - 1.5, center.dy + 5.5)
      ..lineTo(center.dx + 7.5, center.dy - 5);
    _drawTrimmedPath(
      canvas,
      p,
      progress,
      Paint()
        ..color = LandingColors.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _drawLabel(Canvas canvas, Offset centerLeft, String text, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(centerLeft.dx, centerLeft.dy - tp.height / 2));
  }

  void _drawPill(Canvas canvas, Offset center, String text, Color bg, Color fg) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: tp.width + 22, height: 26),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, Paint()..color = bg);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _FeatureScenePainter oldDelegate) {
    return oldDelegate.sectionIndex != sectionIndex ||
        oldDelegate.progress != progress ||
        oldDelegate.ambient != ambient;
  }
}
