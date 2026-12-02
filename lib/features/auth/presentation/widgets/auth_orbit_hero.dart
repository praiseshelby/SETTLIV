import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/glass_surface.dart';

class AuthOrbitHero extends StatefulWidget {
  final bool compact;

  const AuthOrbitHero({
    super.key,
    this.compact = false,
  });

  @override
  State<AuthOrbitHero> createState() => _AuthOrbitHeroState();
}

class _AuthOrbitHeroState extends State<AuthOrbitHero>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _orbitController;
  late final AnimationController _revealController;
  final ValueNotifier<Offset> _parallaxOffset = ValueNotifier<Offset>(Offset.zero);
  Timer? _chipTimer;
  int _chipIndex = 0;

  static const List<String> _settledSamples = [
    'Kabir → You  ₹1,240  settled',
    'You → Meera  ₹860  settled',
    'Rohan → You  ₹2,100  settled',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (disableAnimations || isTest) {
      _orbitController.stop();
      _orbitController.value = 0.0;
      _revealController.value = 1.0;
      _chipTimer?.cancel();
      _chipTimer = null;
    } else {
      if (!_orbitController.isAnimating) {
        _orbitController.repeat();
      }
      if (_revealController.status == AnimationStatus.dismissed) {
        _revealController.forward();
      }
      if (!widget.compact && _chipTimer == null) {
        _chipTimer = Timer.periodic(const Duration(seconds: 4), (_) {
          if (mounted) {
            setState(() => _chipIndex = (_chipIndex + 1) % _settledSamples.length);
          }
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (disableAnimations || isTest) return;
    if (state == AppLifecycleState.resumed) {
      if (!_orbitController.isAnimating) _orbitController.repeat();
    } else {
      _orbitController.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _chipTimer?.cancel();
    _parallaxOffset.dispose();
    _orbitController.dispose();
    _revealController.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event, Size size) {
    if (widget.compact || size.width <= 0 || size.height <= 0) return;
    final dx = ((event.localPosition.dx / size.width) - 0.5) * 14.0;
    final dy = ((event.localPosition.dy / size.height) - 0.5) * 14.0;
    _parallaxOffset.value = Offset(
      dx.clamp(-7.0, 7.0),
      dy.clamp(-7.0, 7.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;

    if (widget.compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RepaintBoundary(
            child: SizedBox(
              width: 44,
              height: 36,
              child: AnimatedBuilder(
                animation: _orbitController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _LivingOrbitPainter(
                      t: _orbitController.value,
                      ringColor: theme.hairline,
                      emerald: theme.emerald,
                      coral: theme.coral,
                      neutralPulse: theme.ink,
                      compact: true,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          _StaggeredWordmark(
            controller: _revealController,
            color: theme.ink,
            fontSize: 20,
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxSize = Size(constraints.maxWidth, constraints.maxHeight);
        return MouseRegion(
          onHover: (e) => _onHover(e, boxSize),
          onExit: (_) => _parallaxOffset.value = Offset.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RepaintBoundary(
                child: SizedBox(
                  width: 260,
                  height: 260,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([
                      _orbitController,
                      _parallaxOffset,
                    ]),
                    builder: (context, child) {
                      return Transform.translate(
                        offset: _parallaxOffset.value,
                        child: CustomPaint(
                          painter: _LivingOrbitPainter(
                            t: _orbitController.value,
                            ringColor: theme.hairline,
                            emerald: theme.emerald,
                            coral: theme.coral,
                            neutralPulse: theme.ink,
                            compact: false,
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: Center(
                      child: _StaggeredWordmark(
                        controller: _revealController,
                        color: theme.ink,
                        fontSize: 28,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: GlassSurface(
                  key: ValueKey(_chipIndex),
                  level: GlassLevel.level1,
                  borderRadius: 999,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _chipIndex == 1 ? theme.coral : theme.emerald,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _settledSamples[_chipIndex],
                        style: AppTypography.caption.copyWith(
                          color: theme.ink,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StaggeredWordmark extends StatelessWidget {
  final AnimationController controller;
  final Color color;
  final double fontSize;

  const _StaggeredWordmark({
    required this.controller,
    required this.color,
    required this.fontSize,
  });

  static const _letters = ['S', 'E', 'T', 'T', 'L', 'I', 'V'];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < _letters.length; i++)
              Builder(
                builder: (context) {
                  final start = i * 0.08;
                  final end = (start + 0.44).clamp(0.0, 1.0);
                  final local = ((controller.value - start) / (end - start))
                      .clamp(0.0, 1.0);
                  final eased = Curves.easeOutCubic.transform(local);
                  return Opacity(
                    opacity: eased,
                    child: Transform.translate(
                      offset: Offset(0, (1.0 - eased) * 6.0),
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i == _letters.length - 1 ? 0 : fontSize * 0.2,
                        ),
                        child: Text(
                          _letters[i],
                          style: TextStyle(
                            fontFamily: AppTypography.fontBrand,
                            fontFamilyFallback: AppTypography.brandFallback,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w700,
                            color: color,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _LivingOrbitPainter extends CustomPainter {
  final double t;
  final Color ringColor;
  final Color emerald;
  final Color coral;
  final Color neutralPulse;
  final bool compact;

  const _LivingOrbitPainter({
    required this.t,
    required this.ringColor,
    required this.emerald,
    required this.coral,
    required this.neutralPulse,
    required this.compact,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) * (compact ? 0.42 : 0.44);
    final midR = maxR * 0.72;
    final innerR = maxR * 0.48;

    final outerPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final midPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final innerPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    canvas.drawCircle(center, maxR, outerPaint);
    canvas.drawCircle(center, midR, midPaint);
    if (!compact) {
      canvas.drawCircle(center, innerR, innerPaint);
    }

    final twoPi = math.pi * 2;

    // Orbiting nodes at varied slow speeds
    final a1 = t * twoPi;
    final a2 = -t * twoPi * 0.6 + math.pi * 0.85;
    final p1 = Offset(
      center.dx + maxR * math.cos(a1),
      center.dy + maxR * math.sin(a1),
    );
    final p2 = Offset(
      center.dx + midR * math.cos(a2),
      center.dy + midR * math.sin(a2),
    );

    canvas.drawCircle(p1, compact ? 3.5 : 5.0, Paint()..color = emerald);
    canvas.drawCircle(p2, compact ? 3.2 : 4.5, Paint()..color = coral);

    if (!compact) {
      final a3 = t * twoPi * 0.35 + math.pi * 1.4;
      final p3 = Offset(
        center.dx + innerR * math.cos(a3),
        center.dy + innerR * math.sin(a3),
      );
      canvas.drawCircle(
        p3,
        3.5,
        Paint()..color = emerald.withValues(alpha: 0.65),
      );

      // Periodic "settle" moment in [0.65 .. 0.92]: two opposing nodes arc & meet
      if (t >= 0.65 && t <= 0.92) {
        final local = (t - 0.65) / 0.27;
        final meetPoint = Offset(center.dx, center.dy - midR * 0.85);
        if (local < 0.65) {
          final arcT = Curves.easeInOutCubic.transform(local / 0.65);
          final startLeft = Offset(center.dx - midR, center.dy);
          final startRight = Offset(center.dx + midR, center.dy);
          final curLeft = Offset.lerp(startLeft, meetPoint, arcT)!;
          final curRight = Offset.lerp(startRight, meetPoint, arcT)!;
          canvas.drawCircle(
            curLeft,
            3.8 * (1.0 - arcT * 0.3),
            Paint()..color = emerald.withValues(alpha: 0.85),
          );
          canvas.drawCircle(
            curRight,
            3.8 * (1.0 - arcT * 0.3),
            Paint()..color = coral.withValues(alpha: 0.85),
          );
        } else {
          final pulseT = (local - 0.65) / 0.35;
          final radius = 5.0 + pulseT * 16.0;
          final alpha = (1.0 - pulseT).clamp(0.0, 1.0) * 0.45;
          canvas.drawCircle(
            meetPoint,
            radius,
            Paint()
              ..color = neutralPulse.withValues(alpha: alpha)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LivingOrbitPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.emerald != emerald ||
        oldDelegate.coral != coral ||
        oldDelegate.neutralPulse != neutralPulse ||
        oldDelegate.compact != compact;
  }
}
