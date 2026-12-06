/// Pure, unit-testable classifier for Supabase auth callback URLs (query + hash).
enum AuthCallbackKind {
  signupConfirmed,
  recovery,
  oauthSuccess,
  emailLinkExpired,
  linkUsedOrInvalid,
  pkceVerifierMissing,
  accessDenied,
  unknown,
}

class AuthCallbackResult {
  final AuthCallbackKind kind;
  final String? code;
  final String? accessToken;
  final String? type;
  final String? errorCode;
  final String? provider;
  final String? reasonCode;

  const AuthCallbackResult({
    required this.kind,
    this.code,
    this.accessToken,
    this.type,
    this.errorCode,
    this.provider,
    this.reasonCode,
  });

  bool get hasCallbackParams =>
      (code != null && code!.isNotEmpty) ||
      (accessToken != null && accessToken!.isNotEmpty) ||
      (errorCode != null && errorCode!.isNotEmpty) ||
      (reasonCode != null && reasonCode!.isNotEmpty);
}

const Set<String> _authCallbackKeys = {
  'code',
  'state',
  'access_token',
  'refresh_token',
  'expires_in',
  'expires_at',
  'token_type',
  'type',
  'error',
  'error_code',
  'error_description',
  'provider',
};

/// Extracts key/value params from both query string and hash fragment
/// (handles `#access_token=...`, `#/route?code=...`, and `#/?error=...`).
Map<String, String> extractAuthCallbackParams(Uri uri) {
  final params = <String, String>{...uri.queryParameters};
  final frag = uri.fragment;
  if (frag.isNotEmpty) {
    final qIdx = frag.indexOf('?');
    final fragQuery = qIdx >= 0 ? frag.substring(qIdx + 1) : frag;
    if (fragQuery.contains('=')) {
      try {
        params.addAll(Uri.splitQueryString(fragQuery));
      } catch (_) {}
    }
  }
  return params;
}

/// Classifies an incoming callback [uri] and optional PKCE [exchangeError].
AuthCallbackResult classifyAuthCallback(
  Uri uri, {
  Object? exchangeError,
}) {
  final params = extractAuthCallbackParams(uri);
  final code = params['code'];
  final accessToken = params['access_token'];
  final type = params['type']?.toLowerCase();
  final error = params['error']?.toLowerCase() ?? '';
  final errorCode = params['error_code']?.toLowerCase() ?? '';
  final errorDesc = params['error_description']?.toLowerCase() ?? '';
  final provider = params['provider']?.toLowerCase();

  if (exchangeError != null) {
    final msg = exchangeError.toString().toLowerCase();
    if (msg.contains('code verifier') ||
        msg.contains('code_verifier') ||
        msg.contains('pkce')) {
      return AuthCallbackResult(
        kind: AuthCallbackKind.pkceVerifierMissing,
        code: code,
        type: type,
        provider: provider,
        reasonCode: 'pkce_verifier_missing',
      );
    }
    if (msg.contains('otp_expired') || msg.contains('expired')) {
      return AuthCallbackResult(
        kind: AuthCallbackKind.emailLinkExpired,
        code: code,
        type: type,
        provider: provider,
        reasonCode: 'otp_expired',
      );
    }
    if (msg.contains('access_denied')) {
      return AuthCallbackResult(
        kind: AuthCallbackKind.accessDenied,
        code: code,
        type: type,
        provider: provider,
        reasonCode: 'access_denied',
      );
    }
    if (msg.contains('invalid') || msg.contains('used')) {
      return AuthCallbackResult(
        kind: AuthCallbackKind.linkUsedOrInvalid,
        code: code,
        type: type,
        provider: provider,
        reasonCode: 'link_used_or_invalid',
      );
    }
    return AuthCallbackResult(
      kind: AuthCallbackKind.unknown,
      code: code,
      type: type,
      provider: provider,
      reasonCode: 'exchange_failed',
    );
  }

  if (error.isNotEmpty || errorCode.isNotEmpty || errorDesc.isNotEmpty) {
    if (errorCode == 'otp_expired' || errorDesc.contains('expired')) {
      return AuthCallbackResult(
        kind: AuthCallbackKind.emailLinkExpired,
        type: type,
        errorCode: errorCode.isNotEmpty ? errorCode : error,
        provider: provider,
        reasonCode: errorCode.isNotEmpty ? errorCode : 'otp_expired',
      );
    }
    if (error == 'access_denied' || errorCode == 'access_denied') {
      return AuthCallbackResult(
        kind: AuthCallbackKind.accessDenied,
        type: type,
        errorCode: errorCode.isNotEmpty ? errorCode : error,
        provider: provider,
        reasonCode: 'access_denied',
      );
    }
    if (errorCode == 'otp_disabled' ||
        errorDesc.contains('invalid') ||
        errorDesc.contains('already') ||
        errorDesc.contains('used')) {
      return AuthCallbackResult(
        kind: AuthCallbackKind.linkUsedOrInvalid,
        type: type,
        errorCode: errorCode.isNotEmpty ? errorCode : error,
        provider: provider,
        reasonCode: errorCode.isNotEmpty ? errorCode : 'link_used_or_invalid',
      );
    }
    return AuthCallbackResult(
      kind: AuthCallbackKind.unknown,
      type: type,
      errorCode: errorCode.isNotEmpty ? errorCode : error,
      provider: provider,
      reasonCode: errorCode.isNotEmpty
          ? errorCode
          : (error.isNotEmpty ? error : 'callback_error'),
    );
  }

  final hasTokenOrCode =
      (code != null && code.isNotEmpty) ||
      (accessToken != null && accessToken.isNotEmpty);
  if (hasTokenOrCode) {
    if (type == 'recovery') {
      return AuthCallbackResult(
        kind: AuthCallbackKind.recovery,
        code: code,
        accessToken: accessToken,
        type: type,
        provider: provider,
      );
    }
    if (type == 'signup' || type == 'email' || type == 'magiclink') {
      return AuthCallbackResult(
        kind: AuthCallbackKind.signupConfirmed,
        code: code,
        accessToken: accessToken,
        type: type,
        provider: provider,
      );
    }
    return AuthCallbackResult(
      kind: AuthCallbackKind.oauthSuccess,
      code: code,
      accessToken: accessToken,
      type: type,
      provider: provider,
    );
  }

  return const AuthCallbackResult(kind: AuthCallbackKind.unknown);
}

/// Removes auth callback tokens/errors from [uri] while preserving route & `?join=`.
Uri cleanAuthCallbackUri(Uri uri) {
  final nextQuery = Map<String, String>.from(uri.queryParameters)
    ..removeWhere((k, _) => _authCallbackKeys.contains(k));

  String? nextFrag = uri.fragment;
  if (nextFrag.isNotEmpty) {
    final qIdx = nextFrag.indexOf('?');
    if (qIdx >= 0) {
      final fragPath = nextFrag.substring(0, qIdx);
      final fragParams = Map<String, String>.from(
        Uri.splitQueryString(nextFrag.substring(qIdx + 1)),
      )..removeWhere((k, _) => _authCallbackKeys.contains(k));
      if (fragParams.isEmpty) {
        nextFrag = fragPath.isEmpty ? '' : fragPath;
      } else {
        nextFrag = '$fragPath?${Uri(queryParameters: fragParams).query}';
      }
    } else if (nextFrag.contains('access_token=') ||
        nextFrag.contains('error=') ||
        nextFrag.contains('code=')) {
      final fragParams = Map<String, String>.from(Uri.splitQueryString(nextFrag))
        ..removeWhere((k, _) => _authCallbackKeys.contains(k));
      nextFrag = fragParams.isEmpty
          ? ''
          : Uri(queryParameters: fragParams).query;
    }
  }

  return uri.replace(
    queryParameters: nextQuery.isEmpty ? null : nextQuery,
    fragment: nextFrag.isEmpty ? null : nextFrag,
  );
}

/// User-facing message for non-session / error callback results.
/// Never mentions Google unless [result.provider] == 'google'.
String authCallbackUserMessage(AuthCallbackResult result) {
  switch (result.kind) {
    case AuthCallbackKind.signupConfirmed:
      return 'Email confirmed. Please sign in.';
    case AuthCallbackKind.pkceVerifierMissing:
      return 'Your email is confirmed. Please sign in with your email and password.';
    case AuthCallbackKind.emailLinkExpired:
      return 'That link has expired.';
    case AuthCallbackKind.linkUsedOrInvalid:
      return 'That link has already been used or is invalid.';
    case AuthCallbackKind.accessDenied:
      return result.provider == 'google'
          ? 'Google sign-in was cancelled.'
          : 'Sign-in was cancelled.';
    case AuthCallbackKind.recovery:
      return 'Enter your new password below.';
    case AuthCallbackKind.oauthSuccess:
    case AuthCallbackKind.unknown:
      return result.provider == 'google'
          ? 'Google sign-in could not be completed. Please try again.'
          : 'Something went wrong. Please try again.';
  }
}
