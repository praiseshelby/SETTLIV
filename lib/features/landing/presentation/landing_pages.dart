import 'package:flutter/material.dart';
import 'landing_about_page.dart';
import 'landing_explore_footer.dart';
import 'landing_features_page.dart';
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
            const Divider(height: 1, color: LandingTheme.hairline),
            LandingExploreSection(controller: controller),
            const LandingFooter(),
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
    return LandingFeaturesView(showPerf: showPerf);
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
    return LandingAboutView(showPerf: showPerf);
  }
}
