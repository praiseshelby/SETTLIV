import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_components.dart';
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
        final isNarrow = width < 900;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColourBlockSection(
              backgroundColor: LandingTheme.coolWhite,
              padding: EdgeInsets.fromLTRB(24, isNarrow ? 104 : 124, 24, 80),
              child: isNarrow
                  ? const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _AboutOpeningCopy(),
                        SizedBox(height: 36),
                        DeviceFrame(
                          assetPath: 'assets/landing/dashboard_web.png',
                          height: 340,
                        ),
                      ],
                    )
                  : const Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: EdgeInsets.only(right: 48),
                            child: _AboutOpeningCopy(),
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: DeviceFrame(
                            assetPath: 'assets/landing/dashboard_web.png',
                            height: 360,
                          ),
                        ),
                      ],
                    ),
            ),

            ColourBlockSection(
              backgroundColor: LandingTheme.surface,
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isNarrow ? 64 : 88,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HOW IT WORKS',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: LandingTheme.azure,
                      letterSpacing: 0.96,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Three quiet steps',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBrand,
                      fontFamilyFallback: AppTypography.brandFallback,
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      color: LandingTheme.inkNavy,
                      letterSpacing: -1.4,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 24,
                    runSpacing: 20,
                    children: const [
                      _StepCard(
                        icon: Icons.flash_on_rounded,
                        title: 'Add',
                        body: 'Type Quick add or paste a bank SMS.',
                      ),
                      _StepCard(
                        icon: Icons.group_rounded,
                        title: 'Share',
                        body: 'Split equal, exact, percent, or shares.',
                      ),
                      _StepCard(
                        icon: Icons.check_circle_outline_rounded,
                        title: 'Settle',
                        body: 'Simplify debts and pay over UPI.',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            ColourBlockSection(
              backgroundColor: LandingTheme.mintTint,
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isNarrow ? 64 : 88,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PRINCIPLES',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: LandingTheme.azure,
                      letterSpacing: 0.96,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Calm software by design',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBrand,
                      fontFamilyFallback: AppTypography.brandFallback,
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      color: LandingTheme.inkNavy,
                      letterSpacing: -1.4,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 24,
                    runSpacing: 20,
                    children: const [
                      _PrincipleCard(
                        icon: Icons.card_giftcard_rounded,
                        title: 'Free core',
                        body: 'Splitting, UPI settlement, and insights stay free.',
                      ),
                      _PrincipleCard(
                        icon: Icons.block_rounded,
                        title: 'No ads or upsells',
                        body: 'No banners, locked calculators, or subscription traps.',
                      ),
                      _PrincipleCard(
                        icon: Icons.lock_outline_rounded,
                        title: 'Private by default',
                        body: 'Per-user row-level security and on-device smart parsing.',
                      ),
                      _PrincipleCard(
                        icon: Icons.currency_rupee_rounded,
                        title: 'India-first',
                        body: 'Exact integer paise, Indian digit grouping, and UPI.',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            ColourBlockSection(
              backgroundColor: LandingTheme.surface,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 52),
              child: const Row(
                children: [
                  Text(
                    'HOW IT IS BUILT',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: LandingTheme.azure,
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
                        color: LandingTheme.inkNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            ColourBlockSection(
              backgroundColor: LandingTheme.coolWhite,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
              child: Wrap(
                spacing: 16,
                runSpacing: 14,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => context.push('/signup'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LandingTheme.azure,
                        foregroundColor: LandingTheme.surface,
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
                        foregroundColor: LandingTheme.inkNavy,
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
    final h1Size = (width * 0.048).clamp(44.0, 72.0);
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
                foregroundColor: LandingTheme.inkNavy,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Home / About',
              style: TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 13,
                color: LandingTheme.ink3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ShaderMask(
          shaderCallback: (bounds) =>
              LandingTheme.azureCyanGradient.createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: Text(
            'Cleaner expense sharing, built for India.',
            style: TextStyle(
              fontFamily: AppTypography.fontBrand,
              fontFamilyFallback: AppTypography.brandFallback,
              fontSize: h1Size,
              fontWeight: FontWeight.w800,
              color: LandingTheme.inkNavy,
              letterSpacing: h1Size * -0.03,
              height: 1.03,
            ),
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: const Text(
            'Settliv is an India-first expense splitter with UPI settlement, a free core, and no ads — built to stay simpler than existing splitters.',
            style: TextStyle(
              fontFamily: AppTypography.fontBody,
              fontSize: 20,
              fontWeight: FontWeight.w400,
              color: LandingTheme.ink2,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _StepCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: LandingTheme.coolWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LandingTheme.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: LandingTheme.azure),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontFamily: AppTypography.fontBrand,
                fontFamilyFallback: AppTypography.brandFallback,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: LandingTheme.inkNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: const TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 16,
                color: LandingTheme.ink2,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrincipleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _PrincipleCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 540,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: LandingTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LandingTheme.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: LandingTheme.emerald),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontFamily: AppTypography.fontBrand,
                fontFamilyFallback: AppTypography.brandFallback,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: LandingTheme.inkNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: const TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 16,
                color: LandingTheme.ink2,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
