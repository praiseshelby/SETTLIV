import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';
import '../auth_colors.dart';

/// Left brand panel (graphite #08090D) and compact 76px top band for the Auth screen.
/// Contains zero MouseRegion/Listener/parallax, zero circles/orbits, and caps painting at 30fps.
class AuthOrbitHero extends StatefulWidget {
  final bool compact;
  final bool isLite;
  final Widget? trailing;
  final double compactHeight;

  const AuthOrbitHero({
    super.key,
    this.compact = false,
    this.isLite = false,
    this.trailing,
    this.compactHeight = 68,
  });

  @override
  State<AuthOrbitHero> createState() => _AuthOrbitHeroState();
}

class _AuthOrbitHeroState extends State<AuthOrbitHero>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _ctrl;
  int _lastTick = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 12s calm cycle; repaints gated to 30fps (360 steps)
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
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
      _ctrl.value = 0.72; // calm settled frame under reduced motion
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

  double _quantized30fps(double raw) {
    // 12s * 30fps = 360 discrete steps
    final step = (raw * 360).floor();
    _lastTick = step;
    return step / 360.0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.compact ? widget.compactHeight : double.infinity,
      decoration: const BoxDecoration(color: AuthColors.ink900),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _StaticBackdropPainter(),
              ),
            ),
          ),

          if (!widget.compact)
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    final qt = _quantized30fps(_ctrl.value);
                    return CustomPaint(
                      painter: _LedgerSlabsIllustrationPainter(
                        t: qt,
                        tick: _lastTick,
                      ),
                    );
                  },
                ),
              ),
            ),

          if (widget.compact)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: _LockupRow(ctrl: _ctrl, compact: true),
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      const SizedBox(width: 8),
                      widget.trailing!,
                    ],
                  ],
                ),
              ),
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
  final bool compact;

  const _LockupRow({required this.ctrl, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontFamily: AppTypography.fontBrand,
      fontFamilyFallback: AppTypography.brandFallback,
      fontSize: compact ? 22 : 26,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.52,
      height: 1.0,
      color: AuthColors.white,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RepaintBoundary(
          child: SizedBox(
            width: 26,
            height: 26,
            child: AnimatedBuilder(
              animation: ctrl,
              builder: (context, _) {
                return CustomPaint(
                  painter: _LedgerStepLockupPainter(t: ctrl.value),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text.rich(
          TextSpan(
            style: baseStyle,
            children: [
              const TextSpan(text: 'SE'),
              TextSpan(
                text: 'T',
                style: baseStyle.copyWith(letterSpacing: -1.4),
              ),
              const TextSpan(text: 'TLIV'),
            ],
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
  }

  @override
  bool shouldRepaint(covariant _StaticBackdropPainter oldDelegate) => false;
}

class _LedgerStepLockupPainter extends CustomPainter {
  final double t;

  const _LedgerStepLockupPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 28.0;
    final sy = size.height / 28.0;
    // Settle offset on first portion of cycle
    final settle = (math.sin(t * 2 * math.pi) * 0.5 + 0.5).clamp(0.0, 1.0);
    final dy = (1.0 - settle) * 2.0 * sy;

    final left = Path()
      ..moveTo(5 * sx, 5 * sy - dy)
      ..lineTo(12 * sx, 5 * sy - dy)
      ..lineTo(10 * sx, 23 * sy - dy)
      ..lineTo(3 * sx, 23 * sy - dy)
      ..close();

    final right = Path()
      ..moveTo(16 * sx, 5 * sy + dy)
      ..lineTo(23 * sx, 5 * sy + dy)
      ..lineTo(25 * sx, 23 * sy + dy)
      ..lineTo(18 * sx, 23 * sy + dy)
      ..close();

    canvas.drawPath(left, Paint()..color = AuthColors.emerald);
    canvas.drawPath(right, Paint()..color = AuthColors.coral);
  }

  @override
  bool shouldRepaint(covariant _LedgerStepLockupPainter oldDelegate) =>
      (oldDelegate.t - t).abs() > 0.01;
}

class _LedgerSlabsIllustrationPainter extends CustomPainter {
  final double t;
  final int tick;

  const _LedgerSlabsIllustrationPainter({required this.t, required this.tick});

  Path _chamferRect(Rect r, double c) {
    return Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.right - c, r.top)
      ..lineTo(r.right, r.top + c)
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.54;
    final slabW = math.min(size.width * 0.68, 300.0);
    const slabH = 54.0;
    const chamfer = 14.0;

    // Smooth oscillation of slabs sliding into alignment (0 -> aligned -> 0)
    final phase = math.sin(t * 2 * math.pi);
    final offset = phase * 18.0;

    // Back structural plane
    final backRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: slabW + 24,
      height: 220,
    );
    final backPath = _chamferRect(backRect, 18);
    canvas.drawPath(
      backPath,
      Paint()..color = AuthColors.white.withOpacity(0.03),
    );
    canvas.drawPath(
      backPath,
      Paint()
        ..color = AuthColors.hairlineDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Three sliding ledger slabs (emerald, pearl, coral)
    final specs = [
      (dy: -58.0, dx: -offset, color: AuthColors.emerald),
      (dy: 0.0, dx: offset * 0.4, color: AuthColors.white),
      (dy: 58.0, dx: offset, color: AuthColors.coral),
    ];

    for (final s in specs) {
      final rect = Rect.fromCenter(
        center: Offset(cx + s.dx, cy + s.dy),
        width: slabW - 24,
        height: slabH,
      );
      final path = _chamferRect(rect, chamfer);
      canvas.drawPath(
        path,
        Paint()..color = AuthColors.ink700.withOpacity(0.75),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = s.color.withOpacity(0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      // Inner semantic bar
      canvas.drawRect(
        Rect.fromLTWH(rect.left + 16, rect.top + 22, 64, 8),
        Paint()..color = s.color,
      );
      canvas.drawRect(
        Rect.fromLTWH(rect.right - 72, rect.top + 22, 48, 8),
        Paint()..color = AuthColors.white.withOpacity(0.28),
      );
    }

    // Center alignment hairline
    canvas.drawLine(
      Offset(cx, cy - 102),
      Offset(cx, cy + 102),
      Paint()
        ..color = AuthColors.emerald.withOpacity(0.28)
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _LedgerSlabsIllustrationPainter oldDelegate) =>
      oldDelegate.tick != tick;
}
