import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/services/reminder_plan.dart';

void main() {
  const settings = Settings(reminder: TimeOfDayValue(8, 30));
  final unread = Progress.startingAt(ayah: 0);
  Progress read(Progress p, DateTime at) {
    var next = p;
    for (var i = 0; i < Progress.itemsPerDay; i++) {
      next = next.markRead(i, Day.of(at));
    }
    return next;
  }

  List<Reminder> dailyOf(List<Reminder> plan) =>
      plan.where((r) => r.kind == ReminderKind.daily).toList();
  List<Reminder> nudgesOf(List<Reminder> plan) =>
      plan.where((r) => r.kind == ReminderKind.nudge).toList();

  test('before the time, both reminders start today and cover 30 days', () {
    final plan = planReminders(unread, settings, DateTime(2027, 1, 5, 7));
    expect(dailyOf(plan).first.at, DateTime(2027, 1, 5, 8, 30));
    expect(nudgesOf(plan).first.at, DateTime(2027, 1, 5, 21));
    expect(dailyOf(plan).last.at, DateTime(2027, 2, 3, 8, 30));
    expect(plan, hasLength(60));
  });

  test('after the time, the reminder starts tomorrow', () {
    final plan = planReminders(unread, settings, DateTime(2027, 1, 5, 8, 30));
    expect(dailyOf(plan).first.at, DateTime(2027, 1, 6, 8, 30));
    expect(nudgesOf(plan).first.at, DateTime(2027, 1, 5, 21));
  });

  test('once today is finished, nothing more is sent today', () {
    final now = DateTime(2027, 1, 31, 7);
    final plan = planReminders(read(unread, now), settings, now);
    expect(dailyOf(plan).first.at, DateTime(2027, 2, 1, 8, 30));
    expect(nudgesOf(plan).first.at, DateTime(2027, 2, 1, 21));
  });

  test('every reminder announces the unread hadith', () {
    final plan = planReminders(unread, settings, DateTime(2027, 1, 5, 7));
    expect(plan.map((r) => r.hadith).toSet(), {0});
  });

  test('once today is finished, they announce the next hadith', () {
    final now = DateTime(2027, 1, 5, 7);
    expect(planReminders(read(unread, now), settings, now).map((r) => r.hadith).toSet(), {1});
  });

  test('a set finished on an earlier day still leaves today open', () {
    final p = read(unread, DateTime(2027, 1, 4, 20));
    final plan = planReminders(p, settings, DateTime(2027, 1, 5, 7));
    expect(plan.first.at, DateTime(2027, 1, 5, 8, 30));
    expect(plan.first.hadith, 1);
  });

  test('ids are unique, and stay the same for the same day and kind', () {
    final plan = planReminders(unread, settings, DateTime(2027, 1, 5, 7));
    final ids = plan.map((r) => r.id).toSet();
    expect(ids, hasLength(60));
    final later = planReminders(unread, settings, DateTime(2027, 1, 6, 7));
    expect(later.map((r) => r.id).toSet().intersection(ids), hasLength(58));
  });

  test('the nudge can be off', () {
    final plan = planReminders(unread, settings.copyWith(nudgeOn: false), DateTime(2027, 1, 5, 7));
    expect(nudgesOf(plan), isEmpty);
    expect(dailyOf(plan), hasLength(30));
  });

  test('reminders can be off', () {
    expect(
      planReminders(unread, settings.copyWith(reminderOn: false), DateTime(2027, 1, 5, 7)),
      isEmpty,
    );
  });
}
