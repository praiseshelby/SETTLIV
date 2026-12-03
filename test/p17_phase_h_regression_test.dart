import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  testWidgets('Landing "Sign in" and "Create account" open right auth mode',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createAppRouter(
      initialLocation: '/',
      readAuthStatus: () => const AuthSignedOut(),
      hasPendingOAuthCode: () => false,
      isDesktopWebLandingEligible: () => true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Sign in').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('Sign in to Settliv'), findsOneWidget);

    router.go('/');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Create account').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('Auth 320/900/1280/1920 light & dark at textScale 1.3 zero overflow',
      (tester) async {
    const widths = [320.0, 900.0, 1280.0, 1920.0];
    for (final isDark in [false, true]) {
      for (final w in widths) {
        final size = Size(w, 900);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
              effectiveExperienceProvider.overrideWithValue(
                w >= 1100 ? EffectiveExperience.web : EffectiveExperience.app,
              ),
            ],
            child: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: const TextScaler.linear(1.3),
              ),
              child: MaterialApp(
                theme: isDark ? AppTheme.dark() : AppTheme.light(),
                home: const AuthScreen(initialMode: AuthFormMode.signUp),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    }
    tester.view.reset();
  });

  testWidgets('Landing 320/900/1280/1920 at textScale 1.3 zero overflow',
      (tester) async {
    const widths = [320.0, 900.0, 1280.0, 1920.0];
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
              textScaler: const TextScaler.linear(1.3),
            ),
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.light(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    }
    tester.view.reset();
  });
}
