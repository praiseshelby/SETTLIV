import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/profile/device_profile.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/core/utils/display_name_resolver.dart';
import 'package:settliv/data/models/expense.dart';
import 'package:settliv/data/models/group.dart';
import 'package:settliv/data/repositories/in_memory_app_repository.dart';
import 'package:settliv/data/seed/seed_data.dart';
import 'package:settliv/features/home/presentation/home_screen.dart';
import 'package:settliv/features/home/presentation/widgets/dashboard_web_view.dart';
import 'package:settliv/features/home/presentation/widgets/month_dial.dart';

class _TestAuthNotifier extends AuthStateNotifier {
  final AuthStatus initial;
  _TestAuthNotifier(this.initial);

  @override
  AuthStatus build() => initial;

  void setStatus(AuthStatus next) {
    state = next;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DisplayNameResolver', () {
    test('resolves over full table of inputs', () {
      expect(
        DisplayNameResolver.resolve(email: 'alice@example.com'),
        'Alice',
      );
      expect(
        DisplayNameResolver.resolve(email: 'john.doe_99-smith@example.com'),
        'John Doe Smith',
      );
      expect(
        DisplayNameResolver.resolve(
          userMetadata: {'full_name': 'Priya Nair', 'name': 'Priya'},
          email: 'priya@example.com',
        ),
        'Priya Nair',
      );
      expect(
        DisplayNameResolver.resolve(
          userMetadata: {'name': 'Karan Verma'},
          email: 'karan@example.com',
        ),
        'Karan Verma',
      );
      expect(
        DisplayNameResolver.resolve(email: 'praise_s@u.settliv.app'),
        'praise_s',
      );
      expect(
        DisplayNameResolver.resolve(username: 'shelby99', email: 'x@example.com'),
        'shelby99',
      );
      expect(DisplayNameResolver.resolve(), 'there');
      expect(
        DisplayNameResolver.resolve(profileDisplayName: '   ', email: '123@x.com'),
        'there',
      );
      expect(
        DisplayNameResolver.resolve(profileDisplayName: 'Élodie Moreau'),
        'Élodie Moreau',
      );
    });

    test('computes initials for single, multi, very long, empty, and unicode names', () {
      expect(DisplayNameResolver.initials('Praise'), 'P');
      expect(DisplayNameResolver.initials('Alice'), 'A');
      expect(DisplayNameResolver.initials('Priya Nair'), 'PN');
      expect(DisplayNameResolver.initials('John Doe Smith'), 'JS');
      expect(DisplayNameResolver.initials(''), '?');
      expect(DisplayNameResolver.initials('Élodie Moreau'), 'ÉM');
      expect(DisplayNameResolver.initials('आर्यन शर्मा'), 'आश');
      final longName = '${'A' * 60} ${'B' * 60}';
      expect(DisplayNameResolver.initials(longName), 'AB');
    });
  });

  group('Provider & scope isolation', () {
    test('demo -> sign up -> sign in -> sign out -> demo -> two users never leak', () async {
      final prefs = await SharedPreferences.getInstance();
      final fakeAuth = FakeAuthRepository();
      late _TestAuthNotifier authNotifier;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(fakeAuth),
          authStateProvider.overrideWith(() {
            authNotifier = _TestAuthNotifier(const AuthGuest());
            return authNotifier;
          }),
        ],
      );
      addTearDown(container.dispose);

      // 1. Enter demo -> seeded and complete
      expect(container.read(dataScopeProvider), 'demo');
      expect(container.read(currentUserProvider)?.name, 'Arjun');
      expect(container.read(allGroupsProvider).any((g) => g.name == 'Flatmates'), isTrue);
      expect(container.read(allExpensesProvider), isNotEmpty);

      // Mutate demo, then reseed fresh
      container.read(appStateProvider.notifier).addGroup(
            Group(
              id: 'demo_extra',
              name: 'Temp Demo Group',
              type: GroupType.other,
              memberIds: const [SeedData.currentUserId],
              coverThemeIndex: 0,
              createdAt: DateTime(2026, 1, 1),
            ),
          );
      expect(container.read(allGroupsProvider).any((g) => g.id == 'demo_extra'), isTrue);
      await container.read(appStateProvider.notifier).reseedDemoFresh();
      expect(container.read(allGroupsProvider).any((g) => g.id == 'demo_extra'), isFalse);

      // 2. Leave demo -> sign up (User A): ZERO demo values anywhere
      const userA = AuthUser(
        id: 'uid_user_a',
        displayName: 'Priya Nair',
        email: 'priya@example.com',
        provider: AuthProviderKind.passwordEmail,
        lastLoginAtMs: 1,
      );
      authNotifier.setStatus(const AuthSignedIn(userA));
      expect(container.read(dataScopeProvider), 'uid_user_a');
      expect(container.read(currentUserProvider)?.name, 'Priya Nair');
      expect(container.read(allExpensesProvider), isEmpty);
      expect(container.read(allSettlementsProvider), isEmpty);
      expect(container.read(allSavingsGoalsProvider), isEmpty);
      expect(
        container.read(allPeopleProvider).any((p) => p.name == 'Arjun'),
        isFalse,
      );
      expect(
        container.read(allGroupsProvider).any((g) => g.name == 'Flatmates' || g.name == 'Goa Trip'),
        isFalse,
      );

      // User A adds an expense
      final personalA = container.read(allGroupsProvider).first;
      container.read(appStateProvider.notifier).addExpense(
            Expense(
              id: 'exp_a_1',
              groupId: personalA.id,
              description: 'User A Private Coffee',
              amount: 25000,
              paidBy: userA.id,
              date: DateTime(2026, 1, 2),
              category: ExpenseCategory.food,
              splitMode: SplitMode.equal,
              shares: {userA.id: 25000},
              computedShares: {userA.id: 25000},
            ),
          );
      expect(container.read(allExpensesProvider).length, 1);

      // 3. Switch to User B -> User A's data and demo data do not leak
      const userB = AuthUser(
        id: 'uid_user_b',
        displayName: 'Karan Verma',
        email: 'karan@example.com',
        provider: AuthProviderKind.passwordEmail,
        lastLoginAtMs: 2,
      );
      authNotifier.setStatus(const AuthSignedIn(userB));
      expect(container.read(dataScopeProvider), 'uid_user_b');
      expect(container.read(currentUserProvider)?.name, 'Karan Verma');
      expect(container.read(allExpensesProvider), isEmpty);

      // 4. Sign out -> empty, then re-enter demo -> fresh
      authNotifier.setStatus(const AuthSignedOut());
      expect(container.read(dataScopeProvider), 'signed_out');
      expect(container.read(allExpensesProvider), isEmpty);
      expect(container.read(allPeopleProvider).any((p) => p.name == 'Arjun'), isFalse);

      authNotifier.setStatus(const AuthGuest());
      await container.read(appStateProvider.notifier).reseedDemoFresh();
      expect(container.read(dataScopeProvider), 'demo');
      expect(container.read(currentUserProvider)?.name, 'Arjun');
      expect(container.read(allExpensesProvider), isNotEmpty);
    });
  });

  group('Home greeting, avatar, and MonthDial empty state', () {
    testWidgets('new account shows derived name/initials and empty MonthDial', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      const user = AuthUser(
        id: 'uid_new_1',
        displayName: 'Priya Nair',
        email: 'priya.nair@example.com',
        provider: AuthProviderKind.google,
        lastLoginAtMs: 1,
      );

      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            deviceProfileProvider.overrideWithValue(
              const DeviceProfile(deviceClass: DeviceClass.desktop),
            ),
            experienceModeProvider.overrideWith((ref) => ExperienceModeNotifier(prefs)),
            authStateProvider.overrideWith(() => _TestAuthNotifier(const AuthSignedIn(user))),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: DashboardWebView()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Priya'), findsWidgets);
      expect(find.byType(MonthDial), findsOneWidget);
      expect(find.text('No dues this month'), findsOneWidget);
      expect(find.textContaining('Wifi & broadband'), findsNothing);
      expect(find.textContaining('Cook & maid'), findsNothing);
      expect(find.textContaining('Arjun'), findsNothing);
    });

    testWidgets('mobile home shows derived greeting + initials for new account', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      const user = AuthUser(
        id: 'uid_new_2',
        displayName: 'Priya Nair',
        email: 'priya.nair@example.com',
        provider: AuthProviderKind.google,
        lastLoginAtMs: 1,
      );

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            deviceProfileProvider.overrideWithValue(
              const DeviceProfile(deviceClass: DeviceClass.phone),
            ),
            experienceModeProvider.overrideWith((ref) {
              final n = ExperienceModeNotifier(prefs);
              n.setMode(ExperienceMode.app);
              return n;
            }),
            authStateProvider.overrideWith(() => _TestAuthNotifier(const AuthSignedIn(user))),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Priya'), findsWidgets);
      expect(find.text('PN'), findsOneWidget);
      expect(find.text('AR'), findsNothing);
    });

    testWidgets('demo mode shows demo MonthDial items', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            deviceProfileProvider.overrideWithValue(
              const DeviceProfile(deviceClass: DeviceClass.desktop),
            ),
            experienceModeProvider.overrideWith((ref) => ExperienceModeNotifier(prefs)),
            authStateProvider.overrideWith(() => _TestAuthNotifier(const AuthGuest())),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: DashboardWebView()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Wifi & broadband'), findsOneWidget);
    });
  });

  test('static check: seed_data.dart is not imported outside seed/repository files', () {
    final libDir = Directory('lib');
    final badImports = <String>[];
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final norm = entity.path.replaceAll('\\', '/');
      if (norm.contains('/data/seed/') ||
          norm.endsWith('persistent_app_repository.dart')) {
        continue;
      }
      final content = entity.readAsStringSync();
      if (content.contains('seed_data.dart') || content.contains("'person_arjun'")) {
        badImports.add(norm);
      }
    }
    expect(badImports, isEmpty);
  });
}
