import 'package:noor_daily/services/reminder_gateway.dart';

/// For the web preview, which has no reminders.
class NoReminders implements ReminderGateway {
  @override
  Future<List<WaitingReminder>> waiting() async => const [];

  @override
  Future<void> schedule(WaitingReminder reminder) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<ReminderAccess> access() async => ReminderAccess.ready;

  @override
  Future<void> requestNotifications({bool orOpenSettings = false}) async {}

  @override
  Future<void> requestExactAlarms() async {}

  @override
  Stream<void> get taps => const Stream.empty();

  @override
  Future<bool> openedFromReminder() async => false;
}
