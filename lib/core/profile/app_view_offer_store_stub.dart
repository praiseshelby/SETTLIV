import 'dart:convert';

class AppViewOfferRecord {
  final String choice; // 'app' | 'web'
  final int atMs;

  const AppViewOfferRecord({required this.choice, required this.atMs});

  Map<String, dynamic> toJson() => {'choice': choice, 'at': atMs};

  static AppViewOfferRecord? fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final choice = map['choice'] as String?;
      final at = (map['at'] as num?)?.toInt();
      if (choice == null || at == null) return null;
      return AppViewOfferRecord(choice: choice, atMs: at);
    } catch (_) {
      return null;
    }
  }
}

class AppViewOfferStore {
  AppViewOfferStore._();

  static AppViewOfferRecord? _mem;

  static AppViewOfferRecord? read() => _mem;

  static void save(String choice, {DateTime? now}) {
    final ts = (now ?? DateTime.now()).millisecondsSinceEpoch;
    _mem = AppViewOfferRecord(choice: choice, atMs: ts);
  }

  static bool shouldShowOffer({required bool isPhone, DateTime? now}) {
    if (!isPhone) return false;
    final rec = read();
    if (rec == null) return true;
    final current = now ?? DateTime.now();
    final savedAt = DateTime.fromMillisecondsSinceEpoch(rec.atMs);
    return current.difference(savedAt).inDays >= 30;
  }

  static void resetForTest() {
    _mem = null;
  }
}
