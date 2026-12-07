/// Per-tab demo session state (stub for non-web platforms & widget tests).
class DemoSession {
  DemoSession._();

  static bool _enteredDemo = false;
  static bool _tourChoiceMade = false;
  static bool _tourReminderPending = false;
  static bool _reminderToastShown = false;

  static bool isReloadNavigation() => false;

  static bool get isEnteredDemo => _enteredDemo;

  static void markEnteredDemo() {
    _enteredDemo = true;
  }

  static void clearEnteredDemo() {
    _enteredDemo = false;
  }

  static bool get hasMadeTourChoice => _tourChoiceMade;

  static void markTourChoiceMade() {
    _tourChoiceMade = true;
  }

  static bool get isTourReminderPending => _tourReminderPending;

  static void setTourReminderPending(bool value) {
    _tourReminderPending = value;
  }

  static bool get hasShownReminderToast => _reminderToastShown;

  static void markReminderToastShown() {
    _reminderToastShown = true;
  }

  static void resetForTest() {
    _enteredDemo = false;
    _tourChoiceMade = false;
    _tourReminderPending = false;
    _reminderToastShown = false;
  }
}
