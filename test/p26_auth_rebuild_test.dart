import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/features/auth/presentation/auth_colors.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/features/auth/presentation/widgets/auth_orbit_hero.dart';

void main() {
  Future<void> pumpAuth(
    WidgetTester tester, {
    required Size size,
    required bool isDark,
    double textScale = 1.0,
    AuthFormMode mode = AuthFormMode.signIn,
  }) async {
    SharedPreferences.setMockInitialValues({
      'settliv_theme_mode': isDark ? 'dark' : 'light',
      'settliv_experience_mode': size.width >= 900 ? 'web' : 'app',
    });
    final prefs = await SharedPreferences.getInstance();

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: MaterialApp(
            theme: isDark ? AppTheme.dark() : AppTheme.light(),
            home: AuthScreen(initialMode: mode),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('AuthOrbitHero contains no MouseRegion or Listener',
      (tester) async {
    await pumpAuth(tester, size: const Size(1440, 900), isDark: false);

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
  });

  testWidgets('Typing in form does not rebuild or repaint AuthOrbitHero',
      (tester) async {
    await pumpAuth(tester, size: const Size(1440, 900), isDark: false);

    final heroState = tester.state(find.byType(AuthOrbitHero));
    final paintRender = tester.renderObject(
      find.descendant(
        of: find.byType(AuthOrbitHero),
        matching: find.byType(RepaintBoundary),
      ).first,
    );

    await tester.enterText(find.byType(TextField).first, 'arjun_99');
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, 'password123');
    await tester.pump();

    expect(identical(tester.state(find.byType(AuthOrbitHero)), heroState), isTrue);
    expect(
      identical(
        tester.renderObject(
          find.descendant(
            of: find.byType(AuthOrbitHero),
            matching: find.byType(RepaintBoundary),
          ).first,
        ),
        paintRender,
      ),
      isTrue,
    );
  });

  testWidgets('Back to home link is hidden when kLandingUrl is empty',
      (tester) async {
    expect(kLandingUrl, isEmpty);
    await pumpAuth(tester, size: const Size(1440, 900), isDark: false);
    expect(find.text('Back to home'), findsNothing);
  });

  for (final width in [320.0, 900.0, 1440.0]) {
    for (final isDark in [false, true]) {
      testWidgets(
        'Both themes build without overflow at w=$width dark=$isDark textScale=1.3',
        (tester) async {
          await pumpAuth(
            tester,
            size: Size(width, 900),
            isDark: isDark,
            textScale: 1.3,
            mode: AuthFormMode.signUp,
          );
          expect(find.text('Create your account'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
