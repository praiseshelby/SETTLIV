import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/features/landing/presentation/landing_colors.dart';
import 'package:settliv/features/landing/presentation/landing_controller.dart';
import 'package:settliv/features/landing/presentation/landing_shell.dart';
import 'package:settliv/routes/app_router.dart';

double _relativeLuminance(Color c) {
  double lin(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * lin(c.red / 255.0) +
      0.7152 * lin(c.green / 255.0) +
      0.0722 * lin(c.blue / 255.0);
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  testWidgets('Responsive matrix 900, 1100, 1280, 1440, 1920 + 125%/150% zoom',
      (tester) async {
    const widths = [900.0, 1100.0, 1280.0, 1440.0, 1920.0];
    for (final w in widths) {
      final size = Size(w, 900);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      final router = createAppRouter(
        initialLocation: '/',
        readAuthStatus: () => const AuthSignedOut(),
        hasPendingOAuthCode: () => false,
        isDesktopWebLandingEligible: () => true,
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: w == 1280
                  ? const TextScaler.linear(1.25)
                  : (w == 900
                      ? const TextScaler.linear(1.5)
                      : TextScaler.noScaling),
            ),
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.light(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.byType(BackdropFilter).evaluate().length, lessThanOrEqualTo(1));
      expect(tester.takeException(), isNull);
    }
    tester.view.reset();
  });

  testWidgets('Performance governor lite mode & ?perf=1 badge + reduced motion',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late LandingController captured;
    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(1440, 900),
            disableAnimations: true,
          ),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: LandingShell(
              activePath: '/',
              showPerf: true,
              builder: (context, controller) {
                captured = controller;
                return const SizedBox(height: 600);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(LandingPerfBadge), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.textContaining('full'), findsOneWidget);

    // Force lite mode as quality governor does when avg > 20ms
    captured.isLiteMode.value = true;
    await tester.pump();

    expect(find.textContaining('lite'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  test('WCAG AA contrast >= 4.5:1 for LandingColors body text', () {
    expect(
      _contrastRatio(LandingColors.ink, LandingColors.background),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(LandingColors.ink2, LandingColors.background),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(LandingColors.surface, LandingColors.azure),
      greaterThanOrEqualTo(4.5),
    );
  });
}
