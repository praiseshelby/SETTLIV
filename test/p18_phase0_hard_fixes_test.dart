import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/core/widgets/adaptive_web_shell.dart';
import 'package:settliv/core/widgets/docked_nav_bar.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/features/home/presentation/home_screen.dart';
import 'package:settliv/features/landing/presentation/landing_pages.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  testWidgets('Fresh profile (AuthLoading -> AuthSignedOut) lands on "/" not /welcome',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    AuthStatus status = const AuthLoading();
    final refresh = ChangeNotifier();
    addTearDown(refresh.dispose);

    final router = createAppRouter(
      initialLocation: '/',
      readAuthStatus: () => status,
      refreshListenable: refresh,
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
    expect(find.byType(LandingHomePage), findsOneWidget);

    // Expired/no session resolves to AuthSignedOut -> stays on '/'
    status = const AuthSignedOut();
    refresh.notifyListeners();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(LandingHomePage), findsOneWidget);
    expect(find.byType(WelcomeAuthScreen), findsNothing);
  });

  testWidgets('Stale guest flag on desktop web shows landing + Continue exploring -> /app',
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
    expect(find.byType(AdaptiveWebShell), findsNothing);
    expect(find.byType(DockedNavBar), findsNothing);

    await tester.tap(find.text('Continue exploring'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Android UA signed-out "/" redirects to /welcome', (tester) async {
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
    expect(find.byType(WelcomeAuthScreen), findsOneWidget);
  });

  testWidgets('App sidebar & bottom bar are absent on /, /features, /about; Back + breadcrumbs present',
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
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(AdaptiveWebShell), findsNothing);
    expect(find.byType(DockedNavBar), findsNothing);

    await tester.tap(find.text('Features').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AdaptiveWebShell), findsNothing);
    expect(find.byType(DockedNavBar), findsNothing);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Home / Features'), findsOneWidget);

    await tester.tap(find.text('About').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AdaptiveWebShell), findsNothing);
    expect(find.byType(DockedNavBar), findsNothing);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Home / About'), findsOneWidget);
  });
}
