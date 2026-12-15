/// Single source of truth for resolving a user's display name and initials
/// across greetings, avatars, settings, ledger profiles, and sharing.
class DisplayNameResolver {
  const DisplayNameResolver._();

  static const String syntheticEmailSuffix = '@u.settliv.app';

  /// Resolves the display name in priority order:
  /// 1. [profileDisplayName]
  /// 2. [userMetadata] (`full_name`, then `name`, then `display_name`)
  /// 3. [username] or the local part of a `@u.settliv.app` synthetic email
  /// 4. Prettified [email] local part (split on `.`, `_`, `-`, digits; Title Case)
  /// 5. [fallback] (defaults to `'there'`)
  static String resolve({
    String? profileDisplayName,
    Map<String, dynamic>? userMetadata,
    String? username,
    String? email,
    String fallback = 'there',
  }) {
    final prof = _clean(profileDisplayName);
    if (prof != null) return prof;

    if (userMetadata != null) {
      final fullName = _clean(userMetadata['full_name'] as String?);
      if (fullName != null) return fullName;
      final name = _clean(userMetadata['name'] as String?);
      if (name != null) return name;
      final metaDisplay = _clean(userMetadata['display_name'] as String?);
      if (metaDisplay != null) return metaDisplay;
    }

    final userClean = _clean(username);
    if (userClean != null) return userClean;

    final emailClean = _clean(email);
    if (emailClean != null) {
      final lower = emailClean.toLowerCase();
      if (lower.endsWith(syntheticEmailSuffix)) {
        final local = emailClean
            .substring(0, emailClean.length - syntheticEmailSuffix.length)
            .trim();
        if (local.isNotEmpty) return local;
      }
      final prettified = prettifyEmailLocalPart(emailClean);
      if (prettified != null) return prettified;
    }

    return fallback;
  }

  /// Prettifies an email address's local part by splitting on `.`, `_`, `-`,
  /// and digits, and converting each token to Title Case.
  static String? prettifyEmailLocalPart(String email) {
    final atIdx = email.indexOf('@');
    final local = (atIdx >= 0 ? email.substring(0, atIdx) : email).trim();
    if (local.isEmpty) return null;

    final parts = local
        .split(RegExp(r'[._\-\d]+'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return null;

    return parts.map(_titleCaseWord).join(' ');
  }

  /// Extracts up to two uppercase initials from [name] (1 for single word,
  /// first + last word for multi-word, Unicode-safe via runes).
  static String initials(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      return _firstGraphemeUpper(words.first);
    }
    return '${_firstGraphemeUpper(words.first)}${_firstGraphemeUpper(words.last)}';
  }

  /// Returns the first word of a resolved display name (suitable for greetings).
  static String firstName(String name, {String fallback = 'there'}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return fallback;
    final first = trimmed.split(RegExp(r'\s+')).first;
    return first.isEmpty ? fallback : first;
  }

  static String? _clean(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _titleCaseWord(String word) {
    final runes = word.runes.toList();
    if (runes.isEmpty) return '';
    final first = String.fromCharCode(runes.first).toUpperCase();
    final rest = runes.length > 1
        ? String.fromCharCodes(runes.sublist(1)).toLowerCase()
        : '';
    return '$first$rest';
  }

  static String _firstGraphemeUpper(String word) {
    final runes = word.runes;
    if (runes.isEmpty) return '';
    return String.fromCharCode(runes.first).toUpperCase();
  }
}
