import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_colors.dart';
import 'landing_hero.dart';
import 'landing_shell.dart';
import 'landing_theme.dart';

class LandingHomePage extends StatelessWidget {
  final bool showPerf;

  const LandingHomePage({
    super.key,
    this.showPerf = false,
  });

  @override
  Widget build(BuildContext context) {
    return LandingShell(
      activePath: '/',
      showPerf: showPerf,
      builder: (context, controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LandingHeroSection(controller: controller),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: LandingPalette.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1, color: LandingColors.hairline),
                      // Phase R3 Explore shell
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 120),
                        child: Text(
                          'Explore without an account',
                          style: TextStyle(
                            fontFamily: AppTypography.fontBrand,
                            fontFamilyFallback: AppTypography.brandFallback,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: LandingColors.ink,
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: LandingColors.hairline),
                      // Phase R3 Footer shell
                      Padding(
                        padding: const EdgeInsets.only(top: 80, bottom: 24),
                        child: Text(
                          '© 2026 Settliv',
                          style: AppTypography.caption.copyWith(
                            color: LandingColors.ink3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class LandingFeaturesPage extends StatelessWidget {
  final bool showPerf;

  const LandingFeaturesPage({
    super.key,
    this.showPerf = false,
  });

  @override
  Widget build(BuildContext context) {
    return LandingShell(
      activePath: '/features',
      showPerf: showPerf,
      builder: (context, controller) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LandingPalette.maxContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 132, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Features',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBrand,
                      fontFamilyFallback: AppTypography.brandFallback,
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color: LandingColors.ink,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Built for shared groups, UPI settlement, and clear personal tracking.',
                    style: AppTypography.body.copyWith(
                      color: LandingColors.ink2,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class LandingAboutPage extends StatelessWidget {
  final bool showPerf;

  const LandingAboutPage({
    super.key,
    this.showPerf = false,
  });

  @override
  Widget build(BuildContext context) {
    return LandingShell(
      activePath: '/about',
      showPerf: showPerf,
      builder: (context, controller) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LandingPalette.maxContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 132, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About Settliv',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBrand,
                      fontFamilyFallback: AppTypography.brandFallback,
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color: LandingColors.ink,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'India-first expense splitting with exact paise math and on-device intelligence.',
                    style: AppTypography.body.copyWith(
                      color: LandingColors.ink2,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
