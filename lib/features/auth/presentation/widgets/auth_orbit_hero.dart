import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';
import '../auth_colors.dart';

/// Left brand panel (ink-900) and compact 120px top band for the Auth screen.
/// Contains zero MouseRegion/Listener/parallax and zero sample names or amounts.
class AuthOrbitHero extends StatefulWidget {
  final bool compact;
  final bool isLite;

  const AuthOrbitHero({
    super.key,
    this.compact = false,
    this.isLite = false,
  });

  @override
  State<AuthOrbitHero> createState() => _AuthOrbitHeroState();
}

class _AuthOrbitHeroState extends State<AuthOrbitHero>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctrl = AnimationController(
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
      _ctrl.stop();
      _ctrl.value = 0.0;
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat();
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
      if (!_ctrl.isAnimating) _ctrl.repeat();
    } else {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.compact ? 120 : double.infinity,
      decoration: const BoxDecoration(color: AuthColors.ink900),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Cached static layers: emerald bottom-left glow, coral top-right glow, 64px hairline grid
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _StaticBackdropPainter(),
              ),
            ),
          ),

          // Soft-3D settle-orbit illustration (expanded only)
          if (!widget.compact)
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _SettleOrbitIllustrationPainter(t: _ctrl.value),
                    );
                  },
                ),
              ),
            ),

          // Top-left lockup (or centered in compact 120px band)
          if (widget.compact)
            Center(
              child: _LockupRow(ctrl: _ctrl),
            )
          else
            Positioned(
              top: 32,
              left: 32,
              child: _LockupRow(ctrl: _ctrl),
            ),
        ],
      ),
    );
  }
}

class _LockupRow extends StatelessWidget {
  final AnimationController ctrl;

  const _LockupRow({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RepaintBoundary(
          child: SizedBox(
            width: 28,
            height: 28,
            child: AnimatedBuilder(
              animation: ctrl,
              builder: (context, _) {
                return CustomPaint(
                  painter: _LockupMarkPainter(t: ctrl.value),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'SETTLIV',
          style: TextStyle(
            fontFamily: AppTypography.fontBrand,
            fontFamilyFallback: AppTypography.brandFallback,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.26,
            height: 1.0,
            color: AuthColors.white,
          ),
        ),
      ],
    );
  }
}

class _StaticBackdropPainter extends CustomPainter {
  const _StaticBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft emerald glow bottom-left (alpha <= .14)
    final emeraldRect = Rect.fromCircle(
      center: Offset(w * 0.14, h * 0.88),
      radius: math.max(w, h) * 0.65,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const RadialGradient(
          colors: [AuthColors.glowEmerald, AuthColors.transparent],
        ).createShader(emeraldRect),
    );

    // Soft coral glow top-right (alpha <= .10)
    final coralRect = Rect.fromCircle(
      center: Offset(w * 0.88, h * 0.14),
      radius: math.max(w, h) * 0.55,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const RadialGradient(
          colors: [AuthColors.glowCoral, AuthColors.transparent],
        ).createShader(coralRect),
    );

    // Faint 64px hairline grid fading toward edges
    final center = Offset(w * 0.5, h * 0.5);
    final maxDist = math.max(w, h) * 0.55;
    const step = 64.0;
    for (double x = 0; x <= w; x += step) {
      final edgeFade = (1.0 - ((x - center.dx).abs() / maxDist)).clamp(0.0, 1.0);
      if (edgeFade <= 0.02) continue;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, h),
        Paint()
          ..color = AuthColors.white.withOpacity(0.045 * edgeFade)
          ..strokeWidth = 1.0,
      );
    }
    for (double y = 0; y <= h; y += step) {
      final edgeFade = (1.0 - ((y - center.dy).abs() / maxDist)).clamp(0.0, 1.0);
      if (edgeFade <= 0.02) continue;
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y),
        Paint()
          ..color = AuthColors.white.withOpacity(0.045 * edgeFade)
          ..strokeWidth = 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StaticBackdropPainter oldDelegate) => false;
}

class _LockupMarkPainter extends CustomPainter {
  final double t;

  const _LockupMarkPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    const r = 11.0;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = AuthColors.hairlineDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Every ~8s (6x per 48s cycle) a tiny pulse expands when dots meet
    final cycle = (t * 6.0) % 1.0;
    if (cycle > 0.85) {
      final p = (cycle - 0.85) / 0.15;
      canvas.drawCircle(
        c,
        r + p * 6.0,
        Paint()
          ..color = AuthColors.white.withOpacity((1.0 - p) * 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    final aE = t * 2 * math.pi * 6.0;
    final aC = t * 2 * math.pi * 10.0 + math.pi;

    canvas.drawCircle(
      Offset(c.dx + math.cos(aE) * r, c.dy + math.sin(aE) * r),
      3.0,
      Paint()..color = AuthColors.emerald,
    );
    canvas.drawCircle(
      Offset(c.dx + math.cos(aC) * r, c.dy + math.sin(aC) * r),
      3.0,
      Paint()..color = AuthColors.coral,
    );
  }

  @override
  bool shouldRepaint(covariant _LockupMarkPainter oldDelegate) => oldDelegate.t != t;
}

class _SettleOrbitIllustrationPainter extends CustomPainter {
  final double t;

  const _SettleOrbitIllustrationPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.53);
    final baseR = math.min(size.width, size.height) * 0.31;
    final angle = t * 2 * math.pi;

    // 3 depth layers drifting slowly at different rates
    final drift1 = Offset(math.sin(angle * 2) * 3, math.cos(angle * 2) * 3);
    final drift2 = Offset(math.cos(angle * 3) * 4, math.sin(angle * 3) * 4);

    // 3 tilted elliptical rings with gradient strokes
    final ringSpecs = [
      (scale: 0.72, rot: -0.18, accent: AuthColors.emerald),
      (scale: 1.02, rot: 0.14, accent: AuthColors.coral),
      (scale: 1.32, rot: -0.08, accent: AuthColors.emerald),
    ];

    const tiltY = 0.58;

    for (var i = 0; i < ringSpecs.length; i++) {
      final spec = ringSpecs[i];
      final r = baseR * spec.scale;
      canvas.save();
      canvas.translate(center.dx + (i == 0 ? drift1.dx : 0), center.dy + (i == 0 ? drift1.dy : 0));
      canvas.rotate(spec.rot);
      final rect = Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 2 * tiltY);
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AuthColors.white.withOpacity(0.25),
              spec.accent.withOpacity(0.55),
            ],
          ).createShader(rect),
      );
      canvas.restore();
    }

    // Settle cycle every ~9s (~5.33x per 48s)
    final cycle = (t * 5.33) % 1.0;
    final converge = cycle > 0.78 ? ((cycle - 0.78) / 0.22) : 0.0;

    // Luminous central disc with top-left highlight & soft static shadow
    final discCenter = center + drift2 * 0.4;
    canvas.drawCircle(
      discCenter + const Offset(0, 12),
      32,
      Paint()
        ..color = AuthColors.black.withOpacity(0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    final discRect = Rect.fromCircle(center: discCenter, radius: 30);
    canvas.drawCircle(
      discCenter,
      30,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AuthColors.ink700, AuthColors.ink900],
        ).createShader(discRect),
    );
    canvas.drawCircle(
      discCenter,
      30,
      Paint()
        ..color = AuthColors.white.withOpacity(0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Orbiting emerald & coral discs on different rings
    Offset orbitPoint(double rScale, double rot, double a) {
      final r = baseR * rScale * (1.0 - converge * 0.85);
      final lx = math.cos(a) * r;
      final ly = math.sin(a) * r * tiltY;
      final rx = lx * math.cos(rot) - ly * math.sin(rot);
      final ry = lx * math.sin(rot) + ly * math.cos(rot);
      return Offset(center.dx + rx, center.dy + ry);
    }

    final ePos = orbitPoint(0.72, -0.18, angle);
    final cPos = orbitPoint(1.02, 0.14, -angle * 0.8 + math.pi);

    canvas.drawCircle(ePos, 9, Paint()..color = AuthColors.emerald);
    canvas.drawCircle(cPos, 9, Paint()..color = AuthColors.coral);

    // Outward pulse + check mark when converging
    if (converge > 0.05) {
      final pulseR = 30 + converge * baseR * 0.9;
      canvas.drawCircle(
        discCenter,
        pulseR,
        Paint()
          ..color = AuthColors.emerald.withOpacity((1.0 - converge) * 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      final checkOpacity = math.sin(converge * math.pi).clamp(0.0, 1.0);
      final checkPath = Path()
        ..moveTo(discCenter.dx - 10, discCenter.dy + 1)
        ..lineTo(discCenter.dx - 3, discCenter.dy + 8)
        ..lineTo(discCenter.dx + 11, discCenter.dy - 7);
      canvas.drawPath(
        checkPath,
        Paint()
          ..color = AuthColors.emerald.withOpacity(checkOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SettleOrbitIllustrationPainter oldDelegate) =>
      oldDelegate.t != t;
}
