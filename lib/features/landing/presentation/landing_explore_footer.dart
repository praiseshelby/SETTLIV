import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_category_glyphs.dart';
import 'landing_colors.dart';
import 'landing_controller.dart';
import 'landing_craft_primitives.dart';
import 'landing_theme.dart';

class LandingExploreSection extends ConsumerWidget {
  final LandingController controller;

  const LandingExploreSection({
    super.key,
    required this.controller,
  });

  Future<void> _startGuest(BuildContext context, WidgetRef ref) async {
    await ref.read(authStateProvider.notifier).enterGuestMode();
    if (context.mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isNarrow = width < 900;
    final minHeight =
        (MediaQuery.sizeOf(context).height - 64).clamp(620.0, 860.0);

    return Container(
      color: LandingColors.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LandingPalette.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: isNarrow ? 72 : 120,
            ),
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(minHeight: isNarrow ? 0 : minHeight * 0.78),
              child: isNarrow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ExploreCopy(
                          onExplore: () => _startGuest(context, ref),
                          disableAnimations: disableAnimations,
                        ),
                        const SizedBox(height: 40),
                        _ExplorePerspectiveStage(
                          controller: controller,
                          disableAnimations: disableAnimations,
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 40),
                            child: _ExploreCopy(
                              onExplore: () => _startGuest(context, ref),
                              disableAnimations: disableAnimations,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 7,
                          child: _ExplorePerspectiveStage(
                            controller: controller,
                            disableAnimations: disableAnimations,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExploreCopy extends StatelessWidget {
  final VoidCallback onExplore;
  final bool disableAnimations;

  const _ExploreCopy({
    required this.onExplore,
    required this.disableAnimations,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const LandingSectionHeader(
          indexNumeral: '02',
          eyebrow: 'Try locally',
          title: 'Explore without an account',
          accentPhrase: 'without an account',
          subtitle: 'Demo data stays on this device.',
          disableAnimations: true,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: const Text(
            'Groups and invites need an account.',
            style: TextStyle(
              fontFamily: AppTypography.fontBody,
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: LandingColors.ink3,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: onExplore,
                style: ElevatedButton.styleFrom(
                  backgroundColor: LandingColors.azure,
                  foregroundColor: LandingColors.surface,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ).copyWith(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed)) {
                      return LandingColors.azurePressed;
                    }
                    return LandingColors.azure;
                  }),
                ),
                child: const Text(
                  'Explore without an account',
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
                onPressed: () => context.go('/signup'),
                style: TextButton.styleFrom(
                  foregroundColor: LandingColors.ink,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Create account',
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
      ],
    );
  }
}

class _ExplorePerspectiveStage extends StatelessWidget {
  final LandingController controller;
  final bool disableAnimations;

  const _ExplorePerspectiveStage({
    required this.controller,
    required this.disableAnimations,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        height: 480,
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
              blurRadius: 44,
              offset: Offset(0, 20),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              top: -70,
              left: -70,
              child: IgnorePointer(
                child: Container(
                  width: 280,
                  height: 280,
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
            const Positioned.fill(
              child: LandingStageGrainOverlay(),
            ),
            Positioned.fill(
              child: ValueListenableBuilder<double>(
                valueListenable: controller.scrollOffset,
                builder: (context, offset, _) {
                  final rawProgress = disableAnimations
                      ? 0.85
                      : ((offset - 180) / 600).clamp(0.0, 1.0);
                  final t = LandingPalette.ease.transform(rawProgress);

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildPane(
                        depthIndex: 0,
                        t: t,
                        accent: LandingColors.coral,
                        label: 'Expenses',
                      ),
                      _buildPane(
                        depthIndex: 1,
                        t: t,
                        accent: LandingColors.azure,
                        label: 'Balances',
                      ),
                      _buildPane(
                        depthIndex: 2,
                        t: t,
                        accent: LandingColors.emerald,
                        label: 'Insights',
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPane({
    required int depthIndex,
    required double t,
    required Color accent,
    required String label,
  }) {
    final shift = (depthIndex - 1) * (24.0 + 46.0 * t);
    final rotY = (-0.18 + 0.10 * t) * (1 - depthIndex * 0.12);
    final rotX = 0.08 * (1 - 0.5 * t);

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..translate(shift * 0.85, shift * 0.55)
      ..rotateX(rotX)
      ..rotateY(rotY);

    return Transform(
      alignment: Alignment.center,
      transform: matrix,
      child: LandingGlassPane(
        width: 330,
        height: 224,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontBody,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: LandingColors.ink,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 32,
                  height: 6,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _ExplorePanePainter(
                  paneIndex: depthIndex,
                  accent: accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExplorePanePainter extends CustomPainter {
  final int paneIndex;
  final Color accent;

  const _ExplorePanePainter({
    required this.paneIndex,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (paneIndex == 0) {
      // Expenses pane: 3 category rows with custom glyphs & skeleton bars
      const cats = [
        LandingCategory.food,
        LandingCategory.groceries,
        LandingCategory.travel,
      ];
      final rowH = (size.height - 16) / 3;
      for (var i = 0; i < 3; i++) {
        final y = i * (rowH + 8);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(0, y, size.width, rowH),
          const Radius.circular(9),
        );
        canvas.drawRRect(rect, Paint()..color = LandingColors.background);
        canvas.drawRRect(
          rect,
          Paint()
            ..color = LandingColors.hairline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
        drawLandingCategoryGlyph(
          canvas,
          Rect.fromLTWH(10, y + (rowH - 14) / 2, 14, 14),
          cats[i],
          i == 0 ? accent : LandingColors.ink2,
          strokeWidth: 1.5,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(34, y + rowH * 0.36, size.width * (0.44 - i * 0.06), 6),
            const Radius.circular(3),
          ),
          Paint()..color = LandingColors.ink3.withOpacity(0.32),
        );
        canvas.drawCircle(
          Offset(size.width - 14, y + rowH / 2),
          4,
          Paint()..color = i == 0 ? LandingColors.coral : LandingColors.emerald,
        );
      }
      return;
    }

    if (paneIndex == 1) {
      // Balances pane: diverging split bar + 2 avatar rings + toggle pill
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 8, size.width * 0.62, 10),
          const Radius.circular(5),
        ),
        Paint()..color = LandingColors.emerald,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.65, 8, size.width * 0.35, 10),
          const Radius.circular(5),
        ),
        Paint()..color = LandingColors.coral,
      );
      for (var i = 0; i < 2; i++) {
        final y = 38.0 + i * 44.0;
        canvas.drawCircle(
          Offset(14, y + 14),
          11,
          Paint()
            ..color = i == 0 ? LandingColors.emerald : LandingColors.azure
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(34, y + 10, size.width * 0.42, 6),
            const Radius.circular(3),
          ),
          Paint()..color = LandingColors.ink3.withOpacity(0.32),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width - 48, y + 5, 48, 18),
            const Radius.circular(9),
          ),
          Paint()..color = LandingColors.azureTint,
        );
      }
      return;
    }

    // Insights pane: 5 bars + emerald trend line + arc
    const bars = [0.42, 0.70, 0.54, 0.92, 0.66];
    final chartW = size.width * 0.66;
    final step = chartW / bars.length;
    final barW = step * 0.56;
    final baseY = size.height - 8;
    final maxH = size.height - 24;
    for (var i = 0; i < bars.length; i++) {
      final h = maxH * bars[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * step, baseY - h, barW, h),
          const Radius.circular(4),
        ),
        Paint()
          ..color = i == 3 ? LandingColors.emerald : LandingColors.azureTint,
      );
    }
    final arcCenter = Offset(size.width * 0.84, size.height * 0.52);
    canvas.drawCircle(
      arcCenter,
      20,
      Paint()
        ..color = LandingColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawArc(
      Rect.fromCircle(center: arcCenter, radius: 20),
      -math.pi / 2,
      math.pi * 1.4,
      false,
      Paint()
        ..color = LandingColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ExplorePanePainter oldDelegate) {
    return oldDelegate.paneIndex != paneIndex || oldDelegate.accent != accent;
  }
}

class LandingFooter extends ConsumerWidget {
  const LandingFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 760;
    final wordmarkSize = (width * 0.22).clamp(96.0, 260.0);

    return Container(
      color: LandingColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, color: LandingColors.hairline),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: LandingPalette.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 64, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isNarrow)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FooterColumn(
                            title: 'Product',
                            links: [
                              _FooterLink(
                                label: 'Features',
                                onTap: () => context.go('/features'),
                              ),
                              _FooterLink(
                                label: 'About',
                                onTap: () => context.go('/about'),
                              ),
                              _FooterLink(
                                label: 'Explore without an account',
                                onTap: () async {
                                  await ref
                                      .read(authStateProvider.notifier)
                                      .enterGuestMode();
                                  if (context.mounted) context.go('/');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          _FooterColumn(
                            title: 'Account',
                            links: [
                              _FooterLink(
                                label: 'Sign in',
                                onTap: () => context.go('/signin'),
                              ),
                              _FooterLink(
                                label: 'Create account',
                                onTap: () => context.go('/signup'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          _FooterColumn(
                            title: 'Legal',
                            links: [
                              _FooterLink(
                                label: 'Privacy policy',
                                onTap: () => context.go('/privacy'),
                              ),
                            ],
                          ),
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _FooterColumn(
                              title: 'Product',
                              links: [
                                _FooterLink(
                                  label: 'Features',
                                  onTap: () => context.go('/features'),
                                ),
                                _FooterLink(
                                  label: 'About',
                                  onTap: () => context.go('/about'),
                                ),
                                _FooterLink(
                                  label: 'Explore without an account',
                                  onTap: () async {
                                    await ref
                                        .read(authStateProvider.notifier)
                                        .enterGuestMode();
                                    if (context.mounted) context.go('/');
                                  },
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: _FooterColumn(
                              title: 'Account',
                              links: [
                                _FooterLink(
                                  label: 'Sign in',
                                  onTap: () => context.go('/signin'),
                                ),
                                _FooterLink(
                                  label: 'Create account',
                                  onTap: () => context.go('/signup'),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: _FooterColumn(
                              title: 'Legal',
                              links: [
                                _FooterLink(
                                  label: 'Privacy policy',
                                  onTap: () => context.go('/privacy'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 44),
                    const Text(
                      '© 2026 Settliv',
                      style: TextStyle(
                        fontFamily: AppTypography.fontBody,
                        fontSize: 13,
                        color: LandingColors.ink3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Large SETTLIV wordmark, Bricolage 800, tight tracking, bottom half clipped with soft fade
          ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 0.54,
              child: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    LandingColors.ink,
                    LandingColors.ink.withOpacity(0.18),
                  ],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'SETTLIV',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBrand,
                      fontFamilyFallback: AppTypography.brandFallback,
                      fontSize: wordmarkSize,
                      fontWeight: FontWeight.w800,
                      color: LandingColors.ink,
                      letterSpacing: wordmarkSize * -0.04,
                      height: 0.9,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterLink {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({
    required this.label,
    required this.onTap,
  });
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<_FooterLink> links;

  const _FooterColumn({
    required this.title,
    required this.links,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: AppTypography.fontBody,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: LandingColors.ink3,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 12),
        for (final link in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: link.onTap,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  link.label,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontBody,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: LandingColors.ink2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
