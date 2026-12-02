import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_colors.dart';
import 'landing_controller.dart';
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
              vertical: isNarrow ? 72 : 112,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: isNarrow ? 0 : minHeight * 0.78),
              child: isNarrow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ExploreCopy(
                          onExplore: () => _startGuest(context, ref),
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

  const _ExploreCopy({required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Explore without an account',
          style: TextStyle(
            fontFamily: AppTypography.fontBrand,
            fontFamilyFallback: AppTypography.brandFallback,
            fontSize: 44,
            fontWeight: FontWeight.w700,
            color: LandingColors.ink,
            letterSpacing: -1.1,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Demo data stays on this device.',
          style: TextStyle(
            fontFamily: AppTypography.fontBody,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: LandingColors.ink2,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Groups and invites need an account.',
          style: TextStyle(
            fontFamily: AppTypography.fontBody,
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: LandingColors.ink3,
            height: 1.45,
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
        height: 460,
        decoration: BoxDecoration(
          gradient: LandingColors.heroGradient,
          borderRadius: BorderRadius.circular(LandingPalette.radiusStage),
          border: Border.all(
            color: LandingColors.stageInnerHairline,
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: LandingColors.stageShadow,
              blurRadius: 48,
              offset: Offset(0, 20),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: ValueListenableBuilder<double>(
          valueListenable: controller.scrollOffset,
          builder: (context, offset, _) {
            // Scroll-linked over ~600px scroll range, no pinning.
            final rawProgress =
                disableAnimations ? 0.85 : ((offset - 180) / 600).clamp(0.0, 1.0);
            final t = Curves.easeOutCubic.transform(rawProgress);

            return Stack(
              alignment: Alignment.center,
              children: [
                _buildPane(
                  depthIndex: 0,
                  t: t,
                  width: 320,
                  height: 210,
                  accent: LandingColors.coral,
                  label: 'Expenses',
                ),
                _buildPane(
                  depthIndex: 1,
                  t: t,
                  width: 320,
                  height: 210,
                  accent: LandingColors.azure,
                  label: 'Balances',
                ),
                _buildPane(
                  depthIndex: 2,
                  t: t,
                  width: 320,
                  height: 210,
                  accent: LandingColors.emerald,
                  label: 'Insights',
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPane({
    required int depthIndex,
    required double t,
    required double width,
    required double height,
    required Color accent,
    required String label,
  }) {
    final shift = (depthIndex - 1) * (24.0 + 42.0 * t);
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
      child: Container(
        width: math.min(width, 320),
        height: height,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: LandingColors.surface.withOpacity(0.90),
          borderRadius: BorderRadius.circular(LandingPalette.radiusCard),
          border: Border.all(
            color: LandingColors.surface,
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: LandingColors.stageShadow,
              blurRadius: 42,
              offset: Offset(0, 14),
            ),
          ],
        ),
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
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: LandingColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < 3; i++) ...[
              Container(
                height: 12,
                width: i == 0 ? 190 : (i == 1 ? 140 : 165),
                decoration: BoxDecoration(
                  color: i == 0
                      ? accent.withOpacity(0.24)
                      : LandingColors.azureTint.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              if (i < 2) const SizedBox(height: 12),
            ],
            const Spacer(),
            Container(
              height: 36,
              decoration: BoxDecoration(
                color: LandingColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LandingColors.hairline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LandingFooter extends ConsumerWidget {
  const LandingFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 760;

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
          // Large SETTLIV wordmark, bottom half clipped by page edge with soft fade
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
                      fontSize: (width * 0.22).clamp(96.0, 260.0),
                      fontWeight: FontWeight.w800,
                      color: LandingColors.ink,
                      letterSpacing: -6.0,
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
