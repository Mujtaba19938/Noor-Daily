import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';

enum ReminderKind { daily, nudge }

class Reminder {
  const new({required this.kind, required this.at, required this.hadith});

  final ReminderKind kind;

  /// The moment on the phone's clock.
  final DateTime at;
  final int hadith;

  /// The Android notification id: one for each date and kind.
  int get id => Day.of(at).number * ReminderKind.values.length + kind.index;
}

/// How many days ahead reminders wait on the phone. Opening the app refills
/// them. Android allows an app 500 waiting alarms.
const reminderDays = 30;

/// The reminders that should be waiting on the phone at [now].
///
/// Each day has its own reminder: Android's daily repeat can't skip today, so
/// it would still remind someone who has already finished. An unread set stays
/// until it is read, so they all announce the same hadith.
List<Reminder> planReminders(Progress progress, Settings settings, DateTime now) {
  if (!settings.reminderOn) return const [];
  final current = progress.openOn(Day.of(now));
  final firstDay = current.isComplete ? 1 : 0;
  final hadith = (current.hadith + firstDay) % Progress.hadithTotal;

  return [
    for (var day = firstDay; day < firstDay + reminderDays; day++)
      for (final (kind, time) in [
        (ReminderKind.daily, settings.reminder),
        if (settings.nudgeOn) (ReminderKind.nudge, settings.nudge),
      ])
        if (time.on(DateTime(now.year, now.month, now.day + day)) case final at
            when at.isAfter(now))
          Reminder(kind: kind, at: at, hadith: hadith),
  ];
}
