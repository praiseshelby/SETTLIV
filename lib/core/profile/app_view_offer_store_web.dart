import 'dart:convert';
import 'package:web/web.dart' as web;

class AppViewOfferRecord {
  final String choice;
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

  static const String storageKey = 'settliv.appViewOffer';

  static AppViewOfferRecord? read() {
    try {
      return AppViewOfferRecord.fromJsonString(
        web.window.localStorage.getItem(storageKey),
      );
    } catch (_) {
      return null;
    }
  }

  static void save(String choice, {DateTime? now}) {
    final ts = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final rec = AppViewOfferRecord(choice: choice, atMs: ts);
    try {
      web.window.localStorage.setItem(storageKey, jsonEncode(rec.toJson()));
    } catch (_) {}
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
    try {
      web.window.localStorage.removeItem(storageKey);
    } catch (_) {}
  }
}
