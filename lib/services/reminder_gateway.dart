/// A notification waiting on the phone.
typedef WaitingReminder = ({int id, DateTime at, String title, String body});

enum ReminderAccess {
  /// Notifications are blocked.
  blocked,

  /// They arrive, but Android may delay them.
  inexact,

  ready,
}

/// The phone's notifications. The plugin is used only behind this.
abstract interface class ReminderGateway {
  Future<List<WaitingReminder>> waiting();
  Future<void> schedule(WaitingReminder reminder);
  Future<void> cancel(int id);
  Future<ReminderAccess> access();

  /// Asks for permission. After two refusals Android no longer shows the
  /// question; [orOpenSettings] then opens the phone's settings instead.
  Future<void> requestNotifications({bool orOpenSettings = false});
  Future<void> requestExactAlarms();

  /// A tap on a reminder while the app is running.
  Stream<void> get taps;

  /// Whether a tap on a reminder started the app.
  Future<bool> openedFromReminder();
}
