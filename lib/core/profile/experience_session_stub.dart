class ExperienceSession {
  ExperienceSession._();

  static String? _mode;
  static String? _phoneLayout;

  static String? readMode() => _mode;

  static void writeMode(String? mode) {
    _mode = mode;
  }

  static void clearMode() {
    _mode = null;
  }

  static String? readPhoneLayout() => _phoneLayout;

  static void writePhoneLayout(String? mode) {
    _phoneLayout = mode;
  }

  static void clearPhoneLayout() {
    _phoneLayout = null;
  }

  static void resetForTest() {
    _mode = null;
    _phoneLayout = null;
  }
}
