import 'dart:async';

import 'package:noor_daily/services/reminder_gateway.dart';

/// Keeps reminders in memory, and counts the changes.
class FakeReminders implements ReminderGateway {
  final reminders = <int, WaitingReminder>{};
  final tapController = StreamController<void>.broadcast();
  ReminderAccess state = ReminderAccess.ready;
  bool launchedByTap = false;
  int changes = 0;
  int asked = 0;
  bool settingsOffered = false;

  @override
  Future<List<WaitingReminder>> waiting() async => [...reminders.values];

  @override
  Future<void> schedule(WaitingReminder reminder) async {
    changes++;
    reminders[reminder.id] = reminder;
  }

  @override
  Future<void> cancel(int id) async {
    changes++;
    reminders.remove(id);
  }

  @override
  Future<ReminderAccess> access() async => state;

  @override
  Future<void> requestNotifications({bool orOpenSettings = false}) async {
    settingsOffered = orOpenSettings;
    asked++;
    state = ReminderAccess.ready;
  }

  @override
  Future<void> requestExactAlarms() async => state = ReminderAccess.ready;

  @override
  Stream<void> get taps => tapController.stream;

  @override
  Future<bool> openedFromReminder() async => launchedByTap;
}
