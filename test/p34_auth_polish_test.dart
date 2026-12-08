import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/device_profile.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';

class _SignedOutAuthNotifier extends AuthStateNotifier {
  @override
  AuthStatus build() => const AuthSignedOut();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('P34 Auth Screen sign-in, create-account, and mobile keyboard', () {
    testWidgets('Desktop sign-in and create-account states render cleanly', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            authStateProvider.overrideWith(_SignedOutAuthNotifier.new),
            deviceProfileProvider.overrideWithValue(
              const DeviceProfile(deviceClass: DeviceClass.desktop),
            ),
            effectiveExperienceProvider.overrideWithValue(EffectiveExperience.web),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const AuthScreen(initialMode: AuthFormMode.signIn),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('Explore without an account'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Switch to Create account
      await tester.tap(find.text('New to Settliv? Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Create account'), findsWidgets);
      expect(find.text('Full name'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Mobile 360x640 with keyboard open has 0 overflow and reachable submit', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            authStateProvider.overrideWith(_SignedOutAuthNotifier.new),
            deviceProfileProvider.overrideWithValue(
              const DeviceProfile(deviceClass: DeviceClass.phone),
            ),
            effectiveExperienceProvider.overrideWithValue(EffectiveExperience.app),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                viewInsets: const EdgeInsets.only(bottom: 240),
              ),
              child: child!,
            ),
            home: const AuthScreen(initialMode: AuthFormMode.signIn),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final submitBtn = find.widgetWithText(ElevatedButton, 'Sign in');
      expect(submitBtn, findsOneWidget);
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
