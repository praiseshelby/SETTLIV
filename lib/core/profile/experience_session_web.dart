import 'package:web/web.dart' as web;

class ExperienceSession {
  ExperienceSession._();

  static const String _key = 'settliv.experience.mode';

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

  static void resetForTest() => clearMode();
}
