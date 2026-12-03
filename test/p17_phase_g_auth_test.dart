import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/features/auth/presentation/widgets/auth_orbit_hero.dart';

void main() {
  testWidgets('AuthOrbitHero has zero MouseRegion/Listener and zero sample chips',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          effectiveExperienceProvider.overrideWithValue(EffectiveExperience.web),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const AuthScreen(initialMode: AuthFormMode.signIn),
        ),
      ),
    );
    await tester.pump();

    final heroFinder = find.byType(AuthOrbitHero);
    expect(heroFinder, findsOneWidget);
    expect(
      find.descendant(of: heroFinder, matching: find.byType(MouseRegion)),
      findsNothing,
    );
    expect(
      find.descendant(of: heroFinder, matching: find.byType(Listener)),
      findsNothing,
    );
    expect(find.textContaining('Meera'), findsNothing);
    expect(find.textContaining('Kabir'), findsNothing);
  });

  testWidgets('Typing in form does not rebuild or dirty AuthOrbitHero',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          effectiveExperienceProvider.overrideWithValue(EffectiveExperience.web),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const AuthScreen(initialMode: AuthFormMode.signIn),
        ),
      ),
    );
    await tester.pump();

    final heroRenderBefore = tester.renderObject(find.byType(AuthOrbitHero));
    await tester.enterText(find.byType(TextField).first, 'arjun_99');
    await tester.enterText(find.byType(TextField).last, 'password123');
    await tester.pump();

    final heroRenderAfter = tester.renderObject(find.byType(AuthOrbitHero));
    expect(identical(heroRenderBefore, heroRenderAfter), isTrue);
  });

  testWidgets('Dark & 320px/1.3x compact auth layouts render with zero overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const AuthScreen(initialMode: AuthFormMode.signUp),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(AuthOrbitHero), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
