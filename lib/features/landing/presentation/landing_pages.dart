import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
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
        final minHeroHeight =
            (MediaQuery.sizeOf(context).height - 88).clamp(540.0, 960.0);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LandingPalette.maxContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 108, 24, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Phase A Hero shell
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minHeroHeight),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Shared expenses, settled cleanly.',
                        style: TextStyle(
                          fontFamily: AppTypography.fontBrand,
                          fontFamilyFallback: AppTypography.brandFallback,
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          color: LandingPalette.ink,
                          letterSpacing: -1.2,
                          height: 1.08,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: LandingPalette.hairline),
                  // Phase A Explore shell
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 120),
                    child: Text(
                      'Explore without an account',
                      style: TextStyle(
                        fontFamily: AppTypography.fontBrand,
                        fontFamilyFallback: AppTypography.brandFallback,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: LandingPalette.ink,
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: LandingPalette.hairline),
                  // Phase A Footer shell
                  Padding(
                    padding: const EdgeInsets.only(top: 80, bottom: 24),
                    child: Text(
                      '© 2026 Settliv',
                      style: AppTypography.caption.copyWith(
                        color: LandingPalette.tertiaryInk,
                      ),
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
                      color: LandingPalette.ink,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Built for shared groups, UPI settlement, and clear personal tracking.',
                    style: AppTypography.body.copyWith(
                      color: LandingPalette.secondaryInk,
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
                      color: LandingPalette.ink,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'India-first expense splitting with exact paise math and on-device intelligence.',
                    style: AppTypography.body.copyWith(
                      color: LandingPalette.secondaryInk,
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
