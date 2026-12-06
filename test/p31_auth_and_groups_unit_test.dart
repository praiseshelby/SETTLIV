import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settliv/core/auth/auth_callback_classifier.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/data/repositories/join_code_helper.dart';

void main() {
  group('Step 2: Auth Callback URL Classifier', () {
    test('classifies signupConfirmed from query and hash', () {
      final res = classifyAuthCallback(
        Uri.parse('https://settliv.vercel.app/app/?code=abc&type=signup'),
      );
      expect(res.kind, AuthCallbackKind.signupConfirmed);
      expect(authCallbackUserMessage(res), 'Email confirmed. Please sign in.');
      expect(authCallbackUserMessage(res).toLowerCase(), isNot(contains('google')));

      final hashRes = classifyAuthCallback(
        Uri.parse('https://settliv.vercel.app/app/#access_token=tok&type=signup'),
      );
      expect(hashRes.kind, AuthCallbackKind.signupConfirmed);
      expect(hashRes.accessToken, 'tok');
    });

    test('classifies recovery from query and hash', () {
      final res = classifyAuthCallback(
        Uri.parse('https://settliv.vercel.app/app/?code=rec1&type=recovery'),
      );
      expect(res.kind, AuthCallbackKind.recovery);

      final hashRes = classifyAuthCallback(
        Uri.parse('https://settliv.vercel.app/app/#access_token=tok&type=recovery'),
      );
      expect(hashRes.kind, AuthCallbackKind.recovery);
    });

    test('classifies oauthSuccess and never mentions Google unless provider=google', () {
      final res = classifyAuthCallback(
        Uri.parse('https://settliv.vercel.app/app/?code=oauth1'),
      );
      expect(res.kind, AuthCallbackKind.oauthSuccess);
      expect(authCallbackUserMessage(res).toLowerCase(), isNot(contains('google')));

      final googleErr = classifyAuthCallback(
        Uri.parse('https://settliv.vercel.app/app/?error=access_denied&provider=google'),
      );
      expect(googleErr.kind, AuthCallbackKind.accessDenied);
      expect(authCallbackUserMessage(googleErr), contains('Google'));
    });

    test('classifies emailLinkExpired, linkUsedOrInvalid, accessDenied, unknown', () {
      expect(
        classifyAuthCallback(
          Uri.parse('https://settliv.vercel.app/app/?error=access_denied&error_code=otp_expired&error_description=Email+link+is+invalid+or+has+expired'),
        ).kind,
        AuthCallbackKind.emailLinkExpired,
      );
      expect(
        classifyAuthCallback(
          Uri.parse('https://settliv.vercel.app/app/?error=server_error&error_description=token+already+used'),
        ).kind,
        AuthCallbackKind.linkUsedOrInvalid,
      );
      expect(
        classifyAuthCallback(
          Uri.parse('https://settliv.vercel.app/app/?error=access_denied'),
        ).kind,
        AuthCallbackKind.accessDenied,
      );
      expect(
        classifyAuthCallback(
          Uri.parse('https://settliv.vercel.app/app/?error=unexpected_thing'),
        ).kind,
        AuthCallbackKind.unknown,
      );
    });

    test('classifies pkceVerifierMissing when exchangeError mentions code verifier', () {
      final res = classifyAuthCallback(
        Uri.parse('https://settliv.vercel.app/app/?code=abc&type=signup'),
        exchangeError: Exception('Code verifier could not be found in storage'),
      );
      expect(res.kind, AuthCallbackKind.pkceVerifierMissing);
      expect(
        authCallbackUserMessage(res),
        'Your email is confirmed. Please sign in with your email and password.',
      );
    });

    test('cleanAuthCallbackUri strips tokens/errors and preserves join & route', () {
      final cleaned = cleanAuthCallbackUri(
        Uri.parse('https://settliv.vercel.app/app/?code=abc&join=K7M9P2QR&error=foo#/welcome'),
      );
      expect(cleaned.queryParameters.containsKey('code'), isFalse);
      expect(cleaned.queryParameters.containsKey('error'), isFalse);
      expect(cleaned.queryParameters['join'], 'K7M9P2QR');
      expect(cleaned.fragment, '/welcome');
    });

    test('AuthErrorMapper maps expired, rate-limit, and email not confirmed', () {
      expect(AuthErrorMapper.map('otp_expired'), contains('expired'));
      expect(AuthErrorMapper.map('429 rate_limit'), contains('60 seconds'));
      expect(AuthErrorMapper.map('Email not confirmed'), contains('confirm'));
    });
  });

  group('Step 7: Join Code, Link Building, Parsing & Persistence', () {
    test('normalizeJoinCode trims, uppercases, strips spaces and hyphens', () {
      expect(normalizeJoinCode(' k7m9-p2qr '), 'K7M9P2QR');
      expect(normalizeJoinCode('ab c2 34 56'), 'ABC23456');
    });

    test('findDisallowedJoinCodeChars flags I, L, O, 0, 1', () {
      expect(findDisallowedJoinCodeChars('K7M9P2QR'), isNull);
      expect(findDisallowedJoinCodeChars('K7M9I0O1'), contains('I'));
    });

    test('buildInviteLink and extractJoinCodeFromUri round-trip', () {
      final link = buildInviteLink(' k7m9-p2qr ', origin: 'https://settliv.vercel.app');
      expect(link, 'https://settliv.vercel.app/app/?join=K7M9P2QR');
      expect(extractJoinCodeFromUri(Uri.parse(link)), 'K7M9P2QR');
      expect(
        extractJoinCodeFromUri(Uri.parse('https://settliv.vercel.app/app/#/join/K7M9P2QR')),
        'K7M9P2QR',
      );
    });

    test('PendingJoinCodeStore persists and clears code', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = PendingJoinCodeStore(prefs);
      expect(store.read(), isNull);
      await store.save(' k7m9-p2qr ');
      expect(store.read(), 'K7M9P2QR');
      await store.clear();
      expect(store.read(), isNull);
    });
  });
}
