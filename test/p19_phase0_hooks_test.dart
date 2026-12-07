import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/data/repositories/in_memory_app_repository.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/features/home/presentation/home_screen.dart';
import 'package:settliv/main.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  test('kFlutterLandingEnabled is false and resolveInitialRouteForGo maps modes',
      () {
    expect(kFlutterLandingEnabled, isFalse);
    expect(resolveInitialRouteForGo('signin'), '/signin');
    expect(resolveInitialRouteForGo('signup'), '/signup');
    expect(resolveInitialRouteForGo('explore'), '/demo-notice');
    expect(resolveInitialRouteForGo('unknown'), '/');
    expect(resolveInitialRouteForGo(null), '/');
  });

  testWidgets('?go=signin opens sign-in mode', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: const SettlivApp(initialGoParam: 'signin'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('Sign in to Settliv'), findsOneWidget);
  });

  testWidgets('?go=signup opens sign-up mode', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: const SettlivApp(initialGoParam: 'signup'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('?go=explore opens DemoNoticeScreen then enters guest mode on HomeScreen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SettlivApp(initialGoParam: 'explore'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('This is a demo ledger.'), findsOneWidget);
    await tester.tap(find.text('Enter the demo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(authStateProvider), isA<AuthGuest>());
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('unknown ?go= value is ignored and routes to /welcome',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: const SettlivApp(initialGoParam: 'bogus'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(WelcomeAuthScreen), findsOneWidget);
  });
}
