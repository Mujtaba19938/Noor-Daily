import 'package:noor_daily/services/reminder_gateway.dart';

/// Makes the reminders waiting on the phone equal to [wanted].
///
/// Every change goes through here. Running it again changes nothing.
Future<void> syncReminders(ReminderGateway gateway, List<WaitingReminder> wanted) async {
  final waiting = {for (final reminder in await gateway.waiting()) reminder.id: reminder};
  final wantedIds = {for (final reminder in wanted) reminder.id};

  for (final id in waiting.keys) {
    if (!wantedIds.contains(id)) await gateway.cancel(id);
  }
  for (final reminder in wanted) {
    if (waiting[reminder.id] != reminder) await gateway.schedule(reminder);
  }
}
