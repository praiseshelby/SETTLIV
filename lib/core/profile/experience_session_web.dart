import 'package:web/web.dart' as web;

class ExperienceSession {
  ExperienceSession._();

  static const String _key = 'settliv.experience.mode';
  static const String _phoneKey = 'settliv.phoneLayout';

  static String? readMode() {
    try {
      return web.window.sessionStorage.getItem(_key);
    } catch (_) {
      return null;
    }
  }

  static void writeMode(String? mode) {
    try {
      if (mode == null) {
        web.window.sessionStorage.removeItem(_key);
      } else {
        web.window.sessionStorage.setItem(_key, mode);
      }
    } catch (_) {}
  }

  static void clearMode() => writeMode(null);

  static String? readPhoneLayout() {
    try {
      return web.window.localStorage.getItem(_phoneKey);
    } catch (_) {
      return null;
    }
  }

  static void writePhoneLayout(String? mode) {
    try {
      if (mode == null) {
        web.window.localStorage.removeItem(_phoneKey);
      } else {
        web.window.localStorage.setItem(_phoneKey, mode);
      }
    } catch (_) {}
  }

  static void clearPhoneLayout() => writePhoneLayout(null);

  static void resetForTest() {
    clearMode();
    clearPhoneLayout();
  }
}
