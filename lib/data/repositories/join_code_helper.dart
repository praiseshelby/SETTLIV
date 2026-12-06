import 'package:shared_preferences/shared_preferences.dart';

/// Unambiguous 8-character join code alphabet (no I, L, O, 0, 1).
const String kJoinCodeAlphabet = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';

/// Normalizes a typed or pasted join code (trim, uppercase, strip spaces & hyphens).
String normalizeJoinCode(String raw) {
  return raw.trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '');
}

/// Returns any characters in normalized [raw] that are not in [kJoinCodeAlphabet],
/// or null if all characters are valid.
String? findDisallowedJoinCodeChars(String raw) {
  final norm = normalizeJoinCode(raw);
  final bad = <String>{};
  for (var i = 0; i < norm.length; i++) {
    final ch = norm[i];
    if (!kJoinCodeAlphabet.contains(ch)) {
      bad.add(ch);
    }
  }
  return bad.isEmpty ? null : bad.join(', ');
}

/// Builds the canonical shareable invite link: `${origin}/app/?join=CODE`.
String buildInviteLink(String code, {String? origin}) {
  final base = (origin != null && origin.isNotEmpty)
      ? origin.replaceAll(RegExp(r'/+$'), '')
      : 'https://settliv.vercel.app';
  return '$base/app/?join=${normalizeJoinCode(code)}';
}

/// Extracts a join code from `?join=CODE`, `/join/CODE`, `#/join/CODE`, or `#/?join=CODE`.
String? extractJoinCodeFromUri(Uri uri) {
  final q = uri.queryParameters['join'];
  if (q != null && q.trim().isNotEmpty) {
    return normalizeJoinCode(q);
  }
  final pathSegs = uri.pathSegments;
  if (pathSegs.length >= 2 && pathSegs[pathSegs.length - 2] == 'join') {
    final c = normalizeJoinCode(pathSegs.last);
    if (c.isNotEmpty) return c;
  }
  final frag = uri.fragment;
  if (frag.isNotEmpty) {
    final qIdx = frag.indexOf('?');
    if (qIdx >= 0) {
      try {
        final fragParams = Uri.splitQueryString(frag.substring(qIdx + 1));
        final fq = fragParams['join'];
        if (fq != null && fq.trim().isNotEmpty) {
          return normalizeJoinCode(fq);
        }
      } catch (_) {}
    }
    final fragPath = qIdx >= 0 ? frag.substring(0, qIdx) : frag;
    final cleanFrag = fragPath.replaceAll(RegExp(r'^/+|/+$'), '');
    if (cleanFrag.startsWith('join/')) {
      final code = normalizeJoinCode(cleanFrag.substring(5));
      if (code.isNotEmpty) return code;
    }
  }
  return null;
}

/// Persists a pending join code across signup, email confirmation, OAuth, and reloads.
class PendingJoinCodeStore {
  static const String prefsKey = 'settliv_pending_join_code';

  final SharedPreferences? _prefs;

  const PendingJoinCodeStore(this._prefs);

  Future<void> save(String rawCode) async {
    final norm = normalizeJoinCode(rawCode);
    if (norm.isEmpty) return;
    await _prefs?.setString(prefsKey, norm);
  }

  String? read() {
    final v = _prefs?.getString(prefsKey);
    if (v == null || v.trim().isEmpty) return null;
    return normalizeJoinCode(v);
  }

  Future<void> clear() async {
    await _prefs?.remove(prefsKey);
  }
}
