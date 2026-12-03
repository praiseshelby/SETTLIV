import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/core/widgets/docked_nav_bar.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/features/home/presentation/home_screen.dart';
import 'package:settliv/features/landing/presentation/landing_pages.dart';
import 'package:settliv/features/landing/presentation/landing_shell.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  testWidgets('desktop signed-out "/" renders LandingHomePage', (tester) async {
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

    expect(find.byType(LandingHomePage), findsOneWidget);
    expect(find.byType(LandingShell), findsOneWidget);
    expect(find.byType(DockedNavBar), findsNothing);
    expect(find.text('SETTLIV'), findsNWidgets(2));
    expect(find.text('Features'), findsNWidgets(2));
    expect(find.text('About'), findsNWidgets(2));
    expect(find.text('Sign in'), findsNWidgets(2));
    expect(find.text('Create account'), findsNWidgets(4));
    expect(find.text('Split it.'), findsOneWidget);
    expect(find.text('Settle it.'), findsOneWidget);
    expect(find.text('Stay friends.'), findsOneWidget);
    expect(
      find.text(
        'Settliv is the free expense splitter built for India: rupees, UPI, no ads.',
      ),
      findsOneWidget,
    );
    expect(find.text('Try it without signing up'), findsOneWidget);
    expect(find.text('Explore all features'), findsOneWidget);
    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
  });

  testWidgets('android signed-out "/" redirects to existing WelcomeAuthScreen',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createAppRouter(
      initialLocation: '/',
      readAuthStatus: () => const AuthSignedOut(),
      hasPendingOAuthCode: () => false,
      isDesktopWebLandingEligible: () => false,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LandingHomePage), findsNothing);
    expect(find.byType(WelcomeAuthScreen), findsOneWidget);
    expect(router.state.uri.path, '/welcome');
  });

  testWidgets('signed-in desktop "/" renders app HomeScreen', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createAppRouter(
      initialLocation: '/',
      readAuthStatus: () => const AuthSignedIn(
        AuthUser(
          id: 'u-1',
          displayName: 'Test User',
          email: 'user@example.com',
          provider: AuthProviderKind.passwordEmail,
          lastLoginAtMs: 0,
        ),
      ),
      hasPendingOAuthCode: () => false,
      isOnboardingPending: () => false,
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
    await tester.pumpAndSettle();

    expect(find.byType(LandingHomePage), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(DockedNavBar), findsOneWidget);
  });

  testWidgets('active guest desktop "/" renders LandingHomePage with Continue exploring',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authStateProvider.notifier).enterGuestMode();

    final router = createAppRouter(
      initialLocation: '/',
      readAuthStatus: () => container.read(authStateProvider),
      hasPendingOAuthCode: () => false,
      isOnboardingPending: () => false,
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
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LandingHomePage), findsOneWidget);
    expect(find.text('Continue exploring'), findsOneWidget);
    expect(find.byType(DockedNavBar), findsNothing);
  });

  testWidgets('"/features", "/about", and <900px menu sheet work cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(820, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createAppRouter(
      initialLocation: '/features',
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
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LandingFeaturesPage), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('About'), findsWidgets);
    await tester.tap(find.text('About').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(LandingAboutPage), findsOneWidget);
  });
}
