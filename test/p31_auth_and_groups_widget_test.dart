import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/fake_auth_repository.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/data/models/group.dart';
import 'package:settliv/data/models/sharing_models.dart';
import 'package:settliv/data/repositories/in_memory_app_repository.dart';
import 'package:settliv/data/repositories/sharing_repository.dart';
import 'package:settliv/features/auth/presentation/auth_screens.dart';
import 'package:settliv/features/auth/presentation/set_new_password_screen.dart';
import 'package:settliv/features/groups/presentation/widgets/join_and_invites_sheets.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Step 3 & 4: Auth Forgot Password, Reset & Signup Confirmation UI', () {
    testWidgets('Forgot password on Email tab shows neutral confirmation & 60s countdown', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final fakeAuth = FakeAuthRepository()..requireEmailConfirmation = true;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(fakeAuth),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const AuthScreen(initialMode: AuthFormMode.signIn),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Email'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'riya@example.com');
      await tester.tap(find.text('Forgot password?'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text("If an account exists for that email, we've sent a reset link and code."),
        findsOneWidget,
      );
      expect(find.textContaining('Resend ('), findsOneWidget);
      expect(find.text('Enter the 6-digit code from the email'), findsOneWidget);
    });

    testWidgets('Username tab shows non-recoverable note and no Forgot password button', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const AuthScreen(initialMode: AuthFormMode.signIn),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Forgot password?'), findsNothing);
      expect(find.textContaining('Username accounts have no email'), findsOneWidget);
    });

    testWidgets('SetNewPasswordScreen validates matching 8+ char password and updates', (tester) async {
      final fakeAuth = FakeAuthRepository()..requireEmailConfirmation = true;
      await fakeAuth.verifyRecoveryOtp(email: 'riya@example.com', token: '123456');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuth),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SetNewPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'newpass123');
      await tester.enterText(fields.at(1), 'mismatch1');
      await tester.tap(find.text('Update password'));
      await tester.pump();
      expect(find.text('Passwords do not match.'), findsOneWidget);

      await tester.enterText(fields.at(1), 'newpass123');
      await tester.tap(find.text('Update password'));
      await tester.pump();
      await tester.pump();
      expect(fakeAuth.currentStatus, isA<AuthSignedIn>());
    });

    testWidgets('Signup Check your email panel supports 6-digit code, Resend, and Use a different email', (tester) async {
      tester.view.physicalSize = const Size(1200, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final prefs = await SharedPreferences.getInstance();
      final fakeAuth = FakeAuthRepository()..requireEmailConfirmation = true;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(fakeAuth),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const AuthScreen(initialMode: AuthFormMode.signUp),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Email'));
      await tester.pump();
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Riya Sharma');
      await tester.enterText(fields.at(1), 'riya@example.com');
      await tester.enterText(fields.at(2), 'password123');
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text('Create account'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Check your email'), findsOneWidget);
      expect(find.text('Resend'), findsOneWidget);
      expect(find.text('Use a different email'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '123456');
      await tester.tap(find.text('Confirm email'));
      await tester.pump();
      await tester.pump();
      expect(fakeAuth.currentStatus, isA<AuthSignedIn>());
    });
  });

  group('Step 7: Join Screen, Invite Inbox & Guest Gating', () {
    testWidgets('JoinGroupSheet validates disallowed chars and previews + joins valid code', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final appRepo = container.read(appRepositoryProvider);
      appRepo.addGroup(
        const Group(
          id: 'g_join_test',
          name: 'Goa Villa',
          type: GroupType.trip,
          memberIds: ['other_owner'],
          ownerId: 'other_owner',
          joinCode: 'K7M9P2QR',
          joinCodeEnabled: true,
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: JoinGroupSheet()),
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'K7M90O1I');
      await tester.pump();
      expect(find.textContaining('Settliv codes never use I, L, O, 0, or 1'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'k7m9-p2qr');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pump();
      await tester.pump();
      expect(find.text('Goa Villa'), findsOneWidget);

      await tester.tap(find.text('Join group'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(appRepo.getGroup('g_join_test')?.memberIds, contains(appRepo.currentUserId));
    });

    testWidgets('InvitesInboxSheet lists pending invite and handles Accept & Decline', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sharing = container.read(sharingRepositoryProvider) as InMemorySharingRepository;
      final appRepo = container.read(appRepositoryProvider);
      final grp = appRepo.getGroups().firstWhere((g) => !g.isPersonal);
      sharing.seedInvite(
        GroupInvite(
          id: 'inv_1',
          groupId: grp.id,
          groupName: grp.name,
          inviterId: 'person_arjun',
          inviterName: 'Arjun',
          inviteeId: appRepo.currentUserId,
          status: GroupInviteStatus.pending,
          createdAt: DateTime.now(),
          expiresAt: DateTime.now().add(const Duration(days: 14)),
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: InvitesInboxSheet()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text(grp.name), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);

      await tester.tap(find.text('Accept'));
      await tester.pump();
      await tester.pump();
      expect(find.text('No pending group invites right now.'), findsOneWidget);
    });

    testWidgets('JoinLinkPage gates guest users with Sharing needs an account', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      await container.read(authStateProvider.notifier).enterGuestMode();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const JoinLinkPage(code: 'K7M9P2QR'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Sharing needs an account'), findsOneWidget);
      expect(find.text('Sign in or create account'), findsOneWidget);
    });
  });
}
