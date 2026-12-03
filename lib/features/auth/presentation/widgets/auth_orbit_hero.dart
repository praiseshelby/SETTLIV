import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../landing/presentation/landing_colors.dart';
import '../../../landing/presentation/landing_craft_primitives.dart';
import '../../../landing/presentation/landing_theme.dart';

/// Craft-bar settle-orbit brand panel for the Auth screen.
/// Contains zero MouseRegion/Listener/parallax and zero sample names or amounts.
class AuthOrbitHero extends StatefulWidget {
  final bool compact;
  final bool isDark;
  final bool isLite;

  const AuthOrbitHero({
    super.key,
    this.compact = false,
    this.isDark = false,
    this.isLite = false,
  });

  @override
  State<AuthOrbitHero> createState() => _AuthOrbitHeroState();
}

class _AuthOrbitHeroState extends State<AuthOrbitHero>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _orbitCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 48),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AuthOrbitHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLite != widget.isLite) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (disableAnimations || isTest || widget.isLite) {
      _orbitCtrl.stop();
      _orbitCtrl.value = 0.0;
    } else if (!_orbitCtrl.isAnimating) {
      _orbitCtrl.repeat();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (disableAnimations || isTest || widget.isLite) return;
    if (state == AppLifecycleState.resumed) {
      if (!_orbitCtrl.isAnimating) _orbitCtrl.repeat();
    } else {
      _orbitCtrl.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _orbitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final panelRadius = widget.compact ? 20.0 : LandingPalette.radiusStage;
    final wordmarkColor = LandingColors.darkInk; // white / near-white on gradient & graphite

    final panelDecoration = BoxDecoration(
      gradient: isDark
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                LandingColors.darkBackground,
                LandingColors.darkSurface,
              ],
            )
          : LandingColors.heroGradient,
      borderRadius: BorderRadius.circular(panelRadius),
      border: Border.all(
        color: isDark
            ? LandingColors.darkHairline
            : LandingColors.stageInnerHairline,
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
          blurRadius: 44,
          offset: Offset(0, 20),
        ),
      ],
    );

    final content = Container(
      height: widget.compact ? 78 : double.infinity,
      decoration: panelDecoration,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Layer 1: Top-left light field (white on light, faint <=6% azure on dark)
          Positioned(
            top: widget.compact ? -40 : -90,
            left: widget.compact ? -40 : -90,
            child: IgnorePointer(
              child: Container(
                width: widget.compact ? 180 : 360,
                height: widget.compact ? 180 : 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      isDark
                          ? LandingColors.darkAzureField
                          : LandingColors.surface.withOpacity(0.24),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Layer 1b: Cached static procedural grain (3% opacity)
          const Positioned.fill(child: LandingStageGrainOverlay()),
          // Layer 2 & 3: Perspective settle-orbit system in one RepaintBoundary
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _orbitCtrl,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _PerspectiveSettleOrbitPainter(
                      t: _orbitCtrl.value,
                      isDark: isDark,
                      compact: widget.compact,
                    ),
                  );
                },
              ),
            ),
          ),
          // Layer 4: Centred Bricolage 800 tight-tracked SETTLIV wordmark
          Text(
            'SETTLIV',
            style: TextStyle(
              fontFamily: AppTypography.fontBrand,
              fontFamilyFallback: AppTypography.brandFallback,
              fontSize: widget.compact ? 22 : 72,
              fontWeight: FontWeight.w800,
              color: wordmarkColor,
              letterSpacing: widget.compact ? -0.7 : -2.4,
              height: 1.0,
            ),
          ),
        ],
      ),
    );

    return content;
  }
}

class _PerspectiveSettleOrbitPainter extends CustomPainter {
  final double t;
  final bool isDark;
  final bool compact;

  const _PerspectiveSettleOrbitPainter({
    required this.t,
    required this.isDark,
    required this.compact,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final minDim = math.min(size.width, size.height);
    final baseR = compact ? minDim * 0.36 : minDim * 0.34;
    final ringColor =
        isDark ? LandingColors.darkRingHairline : LandingColors.lightRingHairline;

    // Real perspective transform for tilted rings
    final tiltY = 0.58;
    final angle = t * 2 * math.pi;

    // 3 hairline rings (2 in compact)
    final ringScales = compact ? const [0.72, 1.05] : const [0.68, 0.98, 1.28];
    for (var i = 0; i < ringScales.length; i++) {
      final r = baseR * ringScales[i];
      final rect = Rect.fromCenter(
        center: center,
        width: r * 2,
        height: r * 2 * tiltY,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..color = ringColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

      // Tertiary micro-motion: faint sparkle-free shimmer arc along ring hairline
      final shimmerStart = angle * (i.isEven ? 1 : -1) + i * 1.1;
      canvas.drawArc(
        rect,
        shimmerStart,
        0.55,
        false,
        Paint()
          ..color = LandingColors.surface.withOpacity(isDark ? 0.22 : 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Every ~9s (~5.3x per 48s revolution) a settle pulse
    final cycle = (t * 5.33) % 1.0;
    final isConverging = cycle > 0.82;
    final settlePulse = isConverging ? ((cycle - 0.82) / 0.18) : 0.0;

    final orbitR = baseR * (compact ? 1.05 : 0.98);
    final emeraldAngle = angle;
    final coralAngle = angle + math.pi * (1.0 - settlePulse * 0.85);

    Offset pointOnRing(double a) => Offset(
          center.dx + math.cos(a) * orbitR,
          center.dy + math.sin(a) * orbitR * tiltY,
        );

    final emeraldPos = pointOnRing(emeraldAngle);
    final coralPos = pointOnRing(coralAngle);

    // Soft trails
    final trailPaintE = Paint()
      ..color = LandingColors.emerald.withOpacity(0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.5 : 2.0
      ..strokeCap = StrokeCap.round;
    final trailPaintC = Paint()
      ..color = LandingColors.coral.withOpacity(0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.5 : 2.0
      ..strokeCap = StrokeCap.round;
    final ringRect = Rect.fromCenter(
      center: center,
      width: orbitR * 2,
      height: orbitR * 2 * tiltY,
    );
    canvas.drawArc(ringRect, emeraldAngle - 0.45, 0.45, false, trailPaintE);
    canvas.drawArc(ringRect, coralAngle - 0.45, 0.45, false, trailPaintC);

    // Outward 1px pulse ring on settle moment
    if (settlePulse > 0.02) {
      final pulseR = baseR * (0.4 + settlePulse * 0.8);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: pulseR * 2,
          height: pulseR * 2 * tiltY,
        ),
        Paint()
          ..color = LandingColors.surface.withOpacity((1 - settlePulse) * 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // Emerald & coral nodes
    final nodeR = compact ? 4.5 : 6.5;
    canvas.drawCircle(
      emeraldPos,
      nodeR,
      Paint()..color = LandingColors.emerald,
    );
    if (!compact) {
      canvas.drawCircle(
        coralPos,
        nodeR,
        Paint()..color = LandingColors.coral,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PerspectiveSettleOrbitPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.isDark != isDark ||
        oldDelegate.compact != compact;
  }
}
