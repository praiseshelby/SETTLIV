import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/device_profile.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/core/widgets/guest_demo_strip.dart';
import 'package:settliv/features/home/presentation/home_screen.dart';

class _FixedAuthNotifier extends AuthStateNotifier {
  final AuthStatus _initial;
  _FixedAuthNotifier(this._initial);

  @override
  AuthStatus build() => _initial;

  void setStatus(AuthStatus next) => state = next;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('D1: Mobile Home header alignment', () {
    for (final width in [320.0, 360.0, 390.0, 412.0]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets(
            'Avatar center-y within 2px of greeting block at ${width.toInt()}w scale $scale',
            (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
                authStateProvider.overrideWith(
                  () => _FixedAuthNotifier(
                    const AuthSignedIn(
                      AuthUser(
                        id: 'u1',
                        email: 'a@test.com',
                        displayName: 'Alex',
                        username: 'alex',
                        provider: AuthProviderKind.passwordEmail,
                        lastLoginAtMs: 0,
                      ),
                    ),
                  ),
                ),
                deviceProfileProvider.overrideWithValue(
                  const DeviceProfile(deviceClass: DeviceClass.phone),
                ),
                effectiveExperienceProvider.overrideWithValue(EffectiveExperience.app),
              ],
              child: MaterialApp(
                theme: AppTheme.light(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: child!,
                ),
                home: const HomeScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final greetingFinder = find.byKey(const Key('home-greeting-block'));
          final avatarFinder = find.byKey(const Key('home-header-avatar'));
          expect(greetingFinder, findsOneWidget);
          expect(avatarFinder, findsOneWidget);

          final greetingRect = tester.getRect(greetingFinder);
          final avatarRect = tester.getRect(avatarFinder);
          expect(avatarRect.size, const Size(40, 40));
          expect(
            (avatarRect.center.dy - greetingRect.center.dy).abs(),
            lessThanOrEqualTo(2.0),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('D2: Guest-only Back to home button', () {
    testWidgets('Shows for AuthGuest, hidden for AuthSignedIn, removes on sign-in',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          authStateProvider.overrideWith(
            () => _FixedAuthNotifier(const AuthGuest()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(
              body: Center(child: GuestDemoStrip()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DEMO'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);

      // Transition guest -> signed-in
      (container.read(authStateProvider.notifier) as _FixedAuthNotifier)
          .setStatus(
        const AuthSignedIn(
          AuthUser(
            id: 'u1',
            email: 'a@test.com',
            displayName: 'Alex',
            username: 'alex',
            provider: AuthProviderKind.passwordEmail,
            lastLoginAtMs: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DEMO'), findsNothing);
      expect(find.text('Home'), findsNothing);
    });

    testWidgets('Renders nothing for AuthSignedIn via provider override',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            authStateProvider.overrideWith(
              () => _FixedAuthNotifier(
                const AuthSignedIn(
                  AuthUser(
                    id: 'u1',
                    email: 'a@test.com',
                    displayName: 'Alex',
                    username: 'alex',
                    provider: AuthProviderKind.passwordEmail,
            lastLoginAtMs: 0,
                  ),
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(
              body: Center(child: GuestDemoStrip()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DEMO'), findsNothing);
      expect(find.text('Home'), findsNothing);
    });
  });
}
