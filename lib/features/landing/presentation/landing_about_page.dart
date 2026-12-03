import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_category_glyphs.dart';
import 'landing_colors.dart';
import 'landing_controller.dart';
import 'landing_craft_primitives.dart';
import 'landing_explore_footer.dart';
import 'landing_shell.dart';
import 'landing_theme.dart';

class LandingAboutView extends ConsumerWidget {
  final bool showPerf;

  const LandingAboutView({
    super.key,
    this.showPerf = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LandingShell(
      activePath: '/about',
      showPerf: showPerf,
      builder: (context, controller) {
        final width = MediaQuery.sizeOf(context).width;
        final disableAnimations = MediaQuery.disableAnimationsOf(context);
        final isNarrow = width < 900;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Opening statement + Settle-Orbit illustration
            Container(
              color: LandingColors.background,
              padding: EdgeInsets.fromLTRB(24, isNarrow ? 104 : 124, 24, 80),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingPalette.maxContentWidth,
                  ),
                  child: isNarrow
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _AboutOpeningCopy(),
                            const SizedBox(height: 36),
                            ValueListenableBuilder<bool>(
                              valueListenable: controller.isLiteMode,
                              builder: (context, isLite, _) =>
                                  _SettleOrbitPanel(
                                disableAnimations: disableAnimations,
                                isLite: isLite,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              flex: 6,
                              child: Padding(
                                padding: EdgeInsets.only(right: 48),
                                child: _AboutOpeningCopy(),
                              ),
                            ),
                            Expanded(
                              flex: 5,
                              child: ValueListenableBuilder<bool>(
                                valueListenable: controller.isLiteMode,
                                builder: (context, isLite, _) =>
                                    _SettleOrbitPanel(
                                  disableAnimations: disableAnimations,
                                  isLite: isLite,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            const Divider(height: 1, color: LandingColors.hairline),

            // How it works: 3 steps (Add, Share, Settle) with scroll-linked illustrations
            Container(
              color: LandingColors.surface,
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isNarrow ? 64 : 96,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingPalette.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LandingSectionHeader(
                        eyebrow: 'How it works',
                        title: 'Three quiet steps',
                        accentPhrase: 'quiet steps',
                        subtitle:
                            'Add what was paid, share across the group, and settle over UPI.',
                        disableAnimations: true,
                      ),
                      const SizedBox(height: 44),
                      _HowItWorksGrid(
                        controller: controller,
                        disableAnimations: disableAnimations,
                        isNarrow: isNarrow,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Divider(height: 1, color: LandingColors.hairline),

            // Principles: 4 cards with custom glyph illustrations
            Container(
              color: LandingColors.background,
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isNarrow ? 64 : 96,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingPalette.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LandingSectionHeader(
                        eyebrow: 'Principles',
                        title: 'Calm software by design',
                        accentPhrase: 'by design',
                        subtitle:
                            'Built around clear rules instead of clutter or paywalls.',
                        disableAnimations: true,
                      ),
                      const SizedBox(height: 40),
                      _PrinciplesGrid(isNarrow: isNarrow),
                    ],
                  ),
                ),
              ),
            ),

            const Divider(height: 1, color: LandingColors.hairline),

            // How it is built: one factual line
            Container(
              color: LandingColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingPalette.maxContentWidth,
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'HOW IT IS BUILT',
                        style: TextStyle(
                          fontFamily: AppTypography.fontBody,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: LandingColors.azure,
                          letterSpacing: 0.96,
                        ),
                      ),
                      SizedBox(width: 24),
                      Expanded(
                        child: Text(
                          'Built with Flutter and Supabase.',
                          style: TextStyle(
                            fontFamily: AppTypography.fontBody,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: LandingColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Divider(height: 1, color: LandingColors.hairline),

            // Closing band
            Container(
              color: LandingColors.background,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 88),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingPalette.maxContentWidth,
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 14,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () => context.go('/signup'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: LandingColors.azure,
                            foregroundColor: LandingColors.surface,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 26),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Create account',
                            style: TextStyle(
                              fontFamily: AppTypography.fontBody,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 52,
                        child: TextButton(
                          onPressed: () async {
                            await ref
                                .read(authStateProvider.notifier)
                                .enterGuestMode();
                            if (context.mounted) context.go('/app');
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: LandingColors.ink,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Explore without an account',
                            style: TextStyle(
                              fontFamily: AppTypography.fontBody,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const LandingFooter(),
          ],
        );
      },
    );
  }
}

class _AboutOpeningCopy extends StatelessWidget {
  const _AboutOpeningCopy();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final h1Size = (width * 0.048).clamp(44.0, 74.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/');
                }
              },
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back'),
              style: TextButton.styleFrom(
                foregroundColor: LandingColors.ink,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Home / About',
              style: TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 13,
                color: LandingColors.ink3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'ABOUT SETTLIV',
          style: TextStyle(
            fontFamily: AppTypography.fontBody,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: LandingColors.azure,
            letterSpacing: 0.96,
          ),
        ),
        const SizedBox(height: 16),
        ShaderMask(
          shaderCallback: (bounds) =>
              LandingColors.heroGradient.createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: Text(
            'Cleaner expense sharing, built for India.',
            style: TextStyle(
              fontFamily: AppTypography.fontBrand,
              fontFamilyFallback: AppTypography.brandFallback,
              fontSize: h1Size,
              fontWeight: FontWeight.w800,
              color: LandingColors.ink,
              letterSpacing: h1Size * -0.03,
              height: 1.03,
            ),
          ),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: const Text(
            'Settliv is an India-first expense splitter with UPI settlement, a free core, and no ads — built to stay cleaner and calmer than existing splitters.',
            style: TextStyle(
              fontFamily: AppTypography.fontBody,
              fontSize: 20,
              fontWeight: FontWeight.w400,
              color: LandingColors.ink2,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettleOrbitPanel extends StatefulWidget {
  final bool disableAnimations;
  final bool isLite;

  const _SettleOrbitPanel({
    required this.disableAnimations,
    required this.isLite,
  });

  @override
  State<_SettleOrbitPanel> createState() => _SettleOrbitPanelState();
}

class _SettleOrbitPanelState extends State<_SettleOrbitPanel>
    with TickerProviderStateMixin {
  late final AnimationController _orbitCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 14000),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    if (!widget.disableAnimations && !widget.isLite) {
      _orbitCtrl.repeat();
      _pulseCtrl.repeat(reverse: true);
    } else {
      _pulseCtrl.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant _SettleOrbitPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disableAnimations || widget.isLite) {
      _orbitCtrl.stop();
      _pulseCtrl.stop();
      _pulseCtrl.value = 1.0;
    } else if (!_orbitCtrl.isAnimating) {
      _orbitCtrl.repeat();
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _orbitCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        height: 400,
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
              blurRadius: 42,
              offset: Offset(0, 18),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            const Positioned.fill(child: SizedBox.shrink()),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: LandingGlassPane(
                  width: double.infinity,
                  height: 310,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_orbitCtrl, _pulseCtrl]),
                    builder: (context, _) {
                      return CustomPaint(
                        size: Size.infinite,
                        painter: _SettleOrbitPainter(
                          orbit: widget.disableAnimations ? 0.0 : _orbitCtrl.value,
                          pulse: widget.disableAnimations ? 1.0 : _pulseCtrl.value,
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

class _SettleOrbitPainter extends CustomPainter {
  final double orbit;
  final double pulse;

  const _SettleOrbitPainter({
    required this.orbit,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final r1 = math.min(size.width, size.height) * 0.24;
    final r2 = math.min(size.width, size.height) * 0.38;

    // Layer 1: Backdrop aura
    canvas.drawCircle(
      center,
      r2 * 1.15,
      Paint()..color = LandingColors.azureTint.withOpacity(0.45),
    );

    // Layer 2: Concentric orbit rings
    canvas.drawCircle(
      center,
      r1,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.drawCircle(
      center,
      r2,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Layer 3: Emerald & coral nodes meeting and resolving
    final a = orbit * 2 * math.pi;
    final emeraldPos = Offset(
      center.dx + math.cos(a) * r2,
      center.dy + math.sin(a) * r2,
    );
    final coralPos = Offset(
      center.dx + math.cos(a + math.pi) * r2,
      center.dy + math.sin(a + math.pi) * r2,
    );

    final arc = Path()
      ..moveTo(coralPos.dx, coralPos.dy)
      ..quadraticBezierTo(center.dx, center.dy - r1 * 0.6, emeraldPos.dx, emeraldPos.dy);
    for (final ui.PathMetric m in arc.computeMetrics()) {
      canvas.drawPath(
        m.extractPath(0, m.length * pulse.clamp(0.1, 1.0)),
        Paint()
          ..color = LandingColors.emerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawCircle(emeraldPos, 10, Paint()..color = LandingColors.emerald);
    canvas.drawCircle(coralPos, 10, Paint()..color = LandingColors.coral);

    // Layer 4: Center resolved check
    canvas.drawCircle(center, 22, Paint()..color = LandingColors.azure);
    final check = Path()
      ..moveTo(center.dx - 8, center.dy)
      ..lineTo(center.dx - 2, center.dy + 6)
      ..lineTo(center.dx + 8, center.dy - 6);
    canvas.drawPath(
      check,
      Paint()
        ..color = LandingColors.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SettleOrbitPainter oldDelegate) {
    return oldDelegate.orbit != orbit || oldDelegate.pulse != pulse;
  }
}

class _HowItWorksGrid extends StatelessWidget {
  final LandingController controller;
  final bool disableAnimations;
  final bool isNarrow;

  const _HowItWorksGrid({
    required this.controller,
    required this.disableAnimations,
    required this.isNarrow,
  });

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('01', 'Add', 'Type Quick add or paste a bank SMS.'),
      ('02', 'Share', 'Split equal, exact, percent, or shares.'),
      ('03', 'Settle', 'Simplify debts and pay over UPI.'),
    ];

    final cards = List.generate(3, (i) {
      final s = steps[i];
      return LandingGlassPane(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 120,
              width: double.infinity,
              child: ValueListenableBuilder<double>(
                valueListenable: controller.scrollOffset,
                builder: (context, offset, _) {
                  final p = disableAnimations
                      ? 1.0
                      : ((offset - 80 - i * 40) / 420).clamp(0.25, 1.0);
                  return CustomPaint(
                    painter: _StepIllustrationPainter(step: i, progress: p),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text(
              s.$2,
              style: const TextStyle(
                fontFamily: AppTypography.fontBrand,
                fontFamilyFallback: AppTypography.brandFallback,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: LandingColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              s.$3,
              style: const TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 16,
                color: LandingColors.ink2,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    });

    if (isNarrow) {
      return Column(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            cards[i],
            if (i < cards.length - 1) const SizedBox(height: 20),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          Expanded(child: cards[i]),
          if (i < cards.length - 1) const SizedBox(width: 24),
        ],
      ],
    );
  }
}

class _StepIllustrationPainter extends CustomPainter {
  final int step;
  final double progress;

  const _StepIllustrationPainter({
    required this.step,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      Paint()..color = LandingColors.background,
    );
    if (step == 0) {
      drawLandingCategoryGlyph(
        canvas,
        Rect.fromLTWH(18, size.height * 0.35, 22, 22),
        LandingCategory.food,
        LandingColors.azure,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(52, size.height * 0.42, (size.width - 74) * progress, 10),
          const Radius.circular(5),
        ),
        Paint()..color = LandingColors.azure,
      );
    } else if (step == 1) {
      final w = size.width - 36;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(18, size.height * 0.44, w * 0.55 * progress, 10),
          const Radius.circular(5),
        ),
        Paint()..color = LandingColors.emerald,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(18 + w * 0.60, size.height * 0.44, w * 0.40 * progress, 10),
          const Radius.circular(5),
        ),
        Paint()..color = LandingColors.coral,
      );
    } else {
      final c = Offset(size.width * 0.5, size.height * 0.5);
      canvas.drawCircle(c, 22 * progress, Paint()..color = LandingColors.emerald);
      final check = Path()
        ..moveTo(c.dx - 8, c.dy)
        ..lineTo(c.dx - 2, c.dy + 6)
        ..lineTo(c.dx + 8, c.dy - 6);
      canvas.drawPath(
        check,
        Paint()
          ..color = LandingColors.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StepIllustrationPainter oldDelegate) {
    return oldDelegate.step != step || oldDelegate.progress != progress;
  }
}

class _PrinciplesGrid extends StatelessWidget {
  final bool isNarrow;

  const _PrinciplesGrid({required this.isNarrow});

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        'Free core',
        'Splitting, UPI settlement, and insights stay free.',
        LandingCategory.gifts,
        LandingColors.emerald,
      ),
      (
        'No ads or upsells',
        'No banners, locked calculators, or subscription traps.',
        LandingCategory.subscriptions,
        LandingColors.azure,
      ),
      (
        'Private by default',
        'Per-user row-level security and on-device smart parsing.',
        LandingCategory.health,
        LandingColors.emerald,
      ),
      (
        'India-first',
        'Exact integer paise, Indian digit grouping, and UPI.',
        LandingCategory.bills,
        LandingColors.azure,
      ),
    ];

    final cards = items.map((item) {
      return LandingGlassPane(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: LandingColors.azureTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: LandingCategoryGlyph(
                  category: item.$3,
                  color: item.$4,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              item.$1,
              style: const TextStyle(
                fontFamily: AppTypography.fontBrand,
                fontFamilyFallback: AppTypography.brandFallback,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: LandingColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.$2,
              style: const TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 16,
                color: LandingColors.ink2,
                height: 1.55,
              ),
            ),
          ],
        ),
      );
    }).toList();

    if (isNarrow) {
      return Column(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            cards[i],
            if (i < cards.length - 1) const SizedBox(height: 16),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 24),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 24),
            Expanded(child: cards[3]),
          ],
        ),
      ],
    );
  }
}
