import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/device_profile.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/core/widgets/demo_reminder_toast.dart';
import 'package:settliv/core/widgets/guest_demo_strip.dart';
import 'package:settliv/data/repositories/in_memory_app_repository.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/features/groups/presentation/groups_screen.dart';
import 'package:settliv/features/onboarding/presentation/demo_notice_screen.dart';

class _MutableAuthNotifier extends AuthStateNotifier {
  final AuthStatus initial;
  _MutableAuthNotifier(this.initial);

  @override
  AuthStatus build() => initial;

  void setStatus(AuthStatus next) {
    state = next;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('B4: GuestDemoStrip visibility and overlap', () {
    testWidgets('Guest shows exactly one strip; signed-in shows none; transition hides it',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          authStateProvider.overrideWith(
            () => _MutableAuthNotifier(const AuthGuest()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const Scaffold(
              body: Column(
                children: [
                  GuestDemoStrip(variant: GuestDemoStripVariant.mobile),
                  Expanded(child: SizedBox()),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DEMO'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);

      (container.read(authStateProvider.notifier) as _MutableAuthNotifier)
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
  });

  group('B5: Mobile Groups header layout & rect-overlap at 320-412', () {
    for (final width in [320.0, 360.0, 390.0, 412.0]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('Groups header has 0 overlap and 0 overflow at w=$width scale=$scale',
            (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
                authStateProvider.overrideWith(
                  () => _MutableAuthNotifier(const AuthGuest()),
                ),
                deviceProfileProvider.overrideWithValue(
                  const DeviceProfile(deviceClass: DeviceClass.touch),
                ),
                effectiveExperienceProvider
                    .overrideWithValue(EffectiveExperience.app),
                appStateProvider.overrideWith(
                  () => AppStateNotifier(),
                ),
              ],
              child: MaterialApp(
                theme: AppTheme.dark(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: child!,
                ),
                home: const Scaffold(
                  body: Column(
                    children: [
                      GuestDemoStrip(variant: GuestDemoStripVariant.mobile),
                      Expanded(child: GroupsScreen()),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final stripRect = tester.getRect(find.byType(GuestDemoStrip));
          final titleRect = tester.getRect(find.text('Groups'));
          final newGroupRect = tester.getRect(find.text('New group'));
          final mailRect =
              tester.getRect(find.byIcon(Icons.mail_outline_rounded));
          final qrRect = tester.getRect(find.byIcon(Icons.qr_code_rounded));
          final searchRect =
              tester.getRect(find.byIcon(Icons.search_rounded));

          // Guest strip sits strictly above Groups title
          expect(stripRect.bottom <= titleRect.top + 0.5, isTrue);

          // Row 2 actions sit strictly below title & do not intersect each other
          expect(titleRect.bottom < mailRect.top, isTrue);
          expect(mailRect.overlaps(qrRect), isFalse);
          expect(qrRect.overlaps(searchRect), isFalse);
          expect(searchRect.overlaps(newGroupRect), isFalse);
          expect(mailRect.right < newGroupRect.left, isTrue);
        });
      }
    }
  });

  group('B2 & B3: Auth desktop fit, DemoNoticeScreen & DemoReminderToast', () {
    testWidgets('AuthScreen renders without overflow at 1280x720', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            authStateProvider.overrideWith(
              () => _MutableAuthNotifier(const AuthSignedOut()),
            ),
            deviceProfileProvider.overrideWithValue(
              const DeviceProfile(deviceClass: DeviceClass.desktop),
            ),
            effectiveExperienceProvider
                .overrideWithValue(EffectiveExperience.web),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const AuthScreen(initialMode: AuthFormMode.signIn),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Sign in to Settliv'), findsOneWidget);
      expect(find.text('Explore without an account'), findsOneWidget);
    });

    testWidgets('DemoNoticeScreen copy and DemoReminderToast auto-dismiss',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            authStateProvider.overrideWith(
              () => _MutableAuthNotifier(const AuthSignedOut()),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const DemoNoticeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DEMO LEDGER'), findsOneWidget);
      expect(find.text('This is a demo ledger.'), findsOneWidget);
      expect(find.text('Enter the demo'), findsOneWidget);
      expect(find.text('Create account instead'), findsOneWidget);
      expect(find.text('Back to home'), findsOneWidget);

      bool dismissed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Stack(
              children: [
                DemoReminderToast(onDismissed: () => dismissed = true),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Demo data. Sample figures only.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4, milliseconds: 300));
      expect(dismissed, isTrue);
    });
  });
}
