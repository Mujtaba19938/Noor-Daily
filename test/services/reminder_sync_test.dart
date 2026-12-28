import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/services/reminder_gateway.dart';
import 'package:noor_daily/services/reminder_sync.dart';

import '../support/fake_reminders.dart';

void main() {
  WaitingReminder reminder(int id, {int hour = 8, String body = 'b'}) =>
      (id: id, at: DateTime(2027, 1, id, hour), title: 't', body: body);

  test('schedules what is missing and cancels what is no longer wanted', () async {
    final phone = FakeReminders();
    await syncReminders(phone, [reminder(1), reminder(2)]);
    await syncReminders(phone, [reminder(2), reminder(3)]);
    expect(phone.reminders.keys, unorderedEquals([2, 3]));
  });

  test('changes nothing when nothing changed', () async {
    final phone = FakeReminders();
    await syncReminders(phone, [reminder(1)]);
    phone.changes = 0;
    await syncReminders(phone, [reminder(1)]);
    expect(phone.changes, 0);
  });

  test('replaces a reminder whose time or text changed', () async {
    final phone = FakeReminders();
    await syncReminders(phone, [reminder(1), reminder(2)]);
    await syncReminders(phone, [reminder(1, hour: 9), reminder(2, body: 'new')]);
    expect(phone.reminders[1]!.at.hour, 9);
    expect(phone.reminders[2]!.body, 'new');
  });
}
