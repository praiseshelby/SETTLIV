import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';

void main() {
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
}
