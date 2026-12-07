import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Per-tab demo session state backed by `window.sessionStorage`.
class DemoSession {
  DemoSession._();

  static const String _enteredKey = 'settliv_demo_entered';
  static const String _tourChoiceKey = 'settliv_demo_tour_choice_seen';
  static const String _reminderPendingKey = 'settliv_demo_tour_reminder_pending';
  static const String _reminderShownKey = 'settliv_demo_reminder_shown';

  static String? _get(String key) {
    try {
      return web.window.sessionStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  static void _set(String key, String value) {
    try {
      web.window.sessionStorage.setItem(key, value);
    } catch (_) {}
  }

  static void _remove(String key) {
    try {
      web.window.sessionStorage.removeItem(key);
    } catch (_) {}
  }

  static bool isReloadNavigation() {
    try {
      final list = web.window.performance.getEntriesByType('navigation').toDart;
      if (list.isNotEmpty) {
        final type = (list.first as web.PerformanceNavigationTiming).type;
        return type == 'reload';
      }
    } catch (_) {}
    return false;
  }

  static bool get isEnteredDemo => _get(_enteredKey) == '1';

  static void markEnteredDemo() => _set(_enteredKey, '1');

  static void clearEnteredDemo() => _remove(_enteredKey);

  static bool get hasMadeTourChoice => _get(_tourChoiceKey) == '1';

  static void markTourChoiceMade() => _set(_tourChoiceKey, '1');

  static bool get isTourReminderPending => _get(_reminderPendingKey) == '1';

  static void setTourReminderPending(bool value) {
    if (value) {
      _set(_reminderPendingKey, '1');
    } else {
      _remove(_reminderPendingKey);
    }
  }

  static bool get hasShownReminderToast => _get(_reminderShownKey) == '1';

  static void markReminderToastShown() => _set(_reminderShownKey, '1');

  static void resetForTest() {
    _remove(_enteredKey);
    _remove(_tourChoiceKey);
    _remove(_reminderPendingKey);
    _remove(_reminderShownKey);
  }
}
