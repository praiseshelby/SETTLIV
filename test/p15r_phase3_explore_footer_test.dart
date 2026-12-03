import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/features/landing/presentation/landing_pages.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  testWidgets('Explore section and Footer render and trigger guest start',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = FakeAuthRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    final router = createAppRouter(
      initialLocation: '/',
      readAuthStatus: () => container.read(authStateProvider),
      hasPendingOAuthCode: () => false,
      isDesktopWebLandingEligible: () => true,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Poke around first. No account needed.'), findsOneWidget);
    expect(
      find.text(
        'Open Settliv with sample data that stays on your device. Groups and invites need an account.',
      ),
      findsOneWidget,
    );
    expect(find.text('Explore without an account'), findsNWidgets(2));
    expect(find.text('Product'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Legal'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('© 2026 Settliv'), findsOneWidget);

    final exploreBtn = find.widgetWithText(
      ElevatedButton,
      'Explore without an account',
    );
    await Scrollable.ensureVisible(
      tester.element(exploreBtn),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(exploreBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(container.read(authStateProvider), isA<AuthGuest>());
  });

  testWidgets('Nav links route cleanly to /features and /about',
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
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    await tester.tap(find.text('Features').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LandingFeaturesPage), findsOneWidget);

    await tester.tap(find.text('About').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LandingAboutPage), findsOneWidget);
  });
}
