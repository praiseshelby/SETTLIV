class ExperienceSession {
  ExperienceSession._();

  static String? _mode;

  static String? readMode() => _mode;

  static void writeMode(String? mode) {
    _mode = mode;
  }

  static void clearMode() {
    _mode = null;
  }

  static void resetForTest() {
    _mode = null;
  }
}
