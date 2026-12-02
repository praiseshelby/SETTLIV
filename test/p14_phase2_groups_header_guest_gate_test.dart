import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/data/repositories/in_memory_app_repository.dart';
import 'package:settliv/features/groups/presentation/groups_screen.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Prompt 14 Phase 2: Groups header & Guest sharing gate', () {
    testWidgets('Groups header fits 320px at textScale 1.3 without overflow', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          effectiveExperienceProvider.overrideWithValue(EffectiveExperience.app),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authStateProvider.notifier).enterGuestMode();

      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.3),
              ),
              child: Scaffold(body: GroupsScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Groups'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Guest tapping Join or Invites sees SharingNeedsAccountSheet', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          effectiveExperienceProvider.overrideWithValue(EffectiveExperience.app),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authStateProvider.notifier).enterGuestMode();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: GroupsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Join with code'));
      await tester.pumpAndSettle();
      expect(find.text('Sharing needs an account'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Sharing needs an account'), findsNothing);

      await tester.tap(find.byTooltip('Group invites'));
      await tester.pumpAndSettle();
      expect(find.text('Sharing needs an account'), findsOneWidget);
    });

    testWidgets('Guest deep link /join redirects to /groups?sharingGate=1', (tester) async {
      final router = createAppRouter(
        initialLocation: '/join?joinCode=ABCD2345',
        readAuthStatus: () => const AuthGuest(),
        isOnboardingPending: () => false,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            effectiveExperienceProvider.overrideWithValue(EffectiveExperience.app),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/groups');
      expect(router.routeInformationProvider.value.uri.queryParameters['sharingGate'], '1');
    });

    testWidgets('Signed-in user tapping Join opens JoinGroupSheet (unaffected)', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final fakeAuth = FakeAuthRepository();
      await fakeAuth.signUpWithEmail(
        fullName: 'Priya',
        email: 'priya@example.com',
        password: 'password123',
        layout: 'app',
      );
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          effectiveExperienceProvider.overrideWithValue(EffectiveExperience.app),
          authRepositoryProvider.overrideWithValue(fakeAuth),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: GroupsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Join with code'));
      await tester.pumpAndSettle();
      expect(find.text('Sharing needs an account'), findsNothing);
      expect(find.text('Join group'), findsAtLeastNWidgets(1));
    });
  });
}
