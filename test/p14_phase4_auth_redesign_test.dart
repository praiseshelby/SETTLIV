import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/data/repositories/in_memory_app_repository.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/features/auth/presentation/widgets/auth_orbit_hero.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Prompt 14 Phase 4: Auth redesign', () {
    testWidgets('Web expanded renders living AuthOrbitHero and form without overflow', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final fakeAuth = FakeAuthRepository();

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(fakeAuth),
            effectiveExperienceProvider.overrideWithValue(EffectiveExperience.web),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const WelcomeAuthScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AuthOrbitHero), findsOneWidget);
      expect(find.textContaining('settled'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('320px App layout with textScale 1.3 and keyboard open has no overflow', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final fakeAuth = FakeAuthRepository();

      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(fakeAuth),
            effectiveExperienceProvider.overrideWithValue(EffectiveExperience.app),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.3),
                viewInsets: EdgeInsets.only(bottom: 240),
              ),
              child: WelcomeAuthScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AuthOrbitHero), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Sign in'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Typing in form fields does not rebuild AuthOrbitHero state', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final fakeAuth = FakeAuthRepository();

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(fakeAuth),
            effectiveExperienceProvider.overrideWithValue(EffectiveExperience.web),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const WelcomeAuthScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final heroStateBefore = tester.state(find.byType(AuthOrbitHero));

      await tester.enterText(
        find.widgetWithText(TextField, 'Username'),
        'aarav_m',
      );
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'secret123',
      );
      await tester.pump();

      final heroStateAfter = tester.state(find.byType(AuthOrbitHero));
      expect(identical(heroStateBefore, heroStateAfter), isTrue);
      // AuthOrbitHero is const in Expanded web panel, so its widget instance is preserved across form rebuilds.
      expect(
        find.byWidgetPredicate((w) => w is AuthOrbitHero && !w.compact),
        findsOneWidget,
      );
    });
  });
}
