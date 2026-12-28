import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';

Day day(int d, [int month = 1]) => Day.of(DateTime(2027, month, d, 13));

/// Reads all four items of the current set on [on].
Progress finish(Progress p, Day on) {
  var next = p.openOn(on);
  for (var item = 0; item < Progress.itemsPerDay; item++) {
    next = next.markRead(item, on);
  }
  return next;
}

void main() {
  group('daily set', () {
    test('starts with three ayahs and one hadith from the chosen place', () {
      final p = Progress.startingAt(ayah: 7);
      expect(p.ayahs, [7, 8, 9]);
      expect(p.hadith, 0);
      expect(p.readCount, 0);
    });

    test('a missed day skips nothing', () {
      final p = Progress.startingAt(ayah: 0).openOn(day(1)).openOn(day(9));
      expect(p.ayahs, [0, 1, 2]);
      expect(p.hadith, 0);
    });

    test('a partly read set keeps its ticks on the next day', () {
      final p = Progress.startingAt(ayah: 0).markRead(1, day(1)).openOn(day(2));
      expect(p.ayahs, [0, 1, 2]);
      expect(p.isRead(1), isTrue);
      expect(p.isRead(0), isFalse);
    });

    test('a finished set stays for the rest of the day', () {
      final p = finish(Progress.startingAt(ayah: 0), day(1)).openOn(day(1));
      expect(p.isComplete, isTrue);
      expect(p.ayahs, [0, 1, 2]);
    });

    test('the next set opens on the next date', () {
      final p = finish(Progress.startingAt(ayah: 0), day(1)).openOn(day(2));
      expect(p.isComplete, isFalse);
      expect(p.readCount, 0);
      expect(p.ayahs, [3, 4, 5]);
      expect(p.hadith, 1);
    });

    test('moving to an earlier date does not open the next set', () {
      final p = finish(Progress.startingAt(ayah: 0), day(5)).openOn(day(4));
      expect(p.ayahs, [0, 1, 2]);
      expect(p.isComplete, isTrue);
    });

    test('marking the same item twice counts once', () {
      final p = Progress.startingAt(ayah: 0).markRead(0, day(1)).markRead(0, day(1));
      expect(p.readCount, 1);
    });
  });

  group('wrapping around', () {
    test('the ayahs continue from Al-Fatihah after An-Nas', () {
      final p = Progress.startingAt(ayah: Progress.ayahTotal - 2);
      expect(p.ayahs, [6234, 6235, 0]);
      expect(p.finishesQuran, isTrue);
      expect(finish(p, day(1)).openOn(day(2)).ayahs, [1, 2, 3]);
    });

    test('an ordinary set does not finish the Quran', () {
      expect(Progress.startingAt(ayah: 0).finishesQuran, isFalse);
    });

    test('the hadith list restarts after the last one', () {
      var p = Progress.startingAt(ayah: 0);
      final start = DateTime(2027);
      for (var i = 0; i < Progress.hadithTotal; i++) {
        p = finish(p, Day.of(DateTime(start.year, 1, 1 + i)));
      }
      expect(p.hadith, Progress.hadithTotal - 1);
      expect(p.openOn(Day.of(DateTime(2028, 2))).hadith, 0);
    });
  });

  group('streak', () {
    test('is zero before the first finished day', () {
      expect(Progress.startingAt(ayah: 0).streakOn(day(1)), 0);
    });

    test('counts consecutive finished days up to today', () {
      var p = Progress.startingAt(ayah: 0);
      for (final d in [1, 2, 3]) {
        p = finish(p, day(d));
      }
      expect(p.streakOn(day(3)), 3);
    });

    test('is still alive the next day before reading', () {
      expect(finish(Progress.startingAt(ayah: 0), day(1)).streakOn(day(2)), 1);
    });

    test('ends after a whole day is missed', () {
      expect(finish(Progress.startingAt(ayah: 0), day(1)).streakOn(day(3)), 0);
    });

    test('crosses a month end', () {
      final p = finish(finish(Progress.startingAt(ayah: 0), day(31)), day(1, 2));
      expect(p.streakOn(day(1, 2)), 2);
    });

    test('a partly read day does not count', () {
      final p = Progress.startingAt(ayah: 0).markRead(0, day(1));
      expect(p.streakOn(day(1)), 0);
      expect(p.completedOn(day(1)), isFalse);
    });
  });

  group('ayahs read', () {
    test('counts each ayah once, even after moving back', () {
      var p = finish(Progress.startingAt(ayah: 0), day(1));
      expect(p.ayahsRead, 3);
      p = finish(p.moveTo(1), day(2));
      expect(p.ayahsRead, 4);
    });

    test('counts single ayahs as they are read', () {
      expect(Progress.startingAt(ayah: 10).markRead(1, day(1)).ayahsRead, 1);
    });

    test('the hadith is not an ayah', () {
      final p = Progress.startingAt(ayah: 0).markRead(Progress.hadithItem, day(1));
      expect(p.ayahsRead, 0);
    });
  });

  group('moving in the Quran', () {
    test('keeps the hadith, its tick and the streak', () {
      final p = finish(
        Progress.startingAt(ayah: 0),
        day(1),
      ).openOn(day(2)).markRead(0, day(2)).markRead(Progress.hadithItem, day(2)).moveTo(100);
      expect(p.ayahs, [100, 101, 102]);
      expect(p.isRead(0), isFalse);
      expect(p.isRead(Progress.hadithItem), isTrue);
      expect(p.hadith, 1);
      expect(p.streakOn(day(2)), 1);
    });

    test('after finishing today, applies from the next day', () {
      final p = finish(Progress.startingAt(ayah: 0), day(1)).moveTo(100);
      expect(p.isComplete, isTrue);
      expect(p.ayahs, [0, 1, 2]);
      expect(p.openOn(day(2)).ayahs, [100, 101, 102]);
    });
  });

  test('saved items toggle', () {
    final p = Progress.startingAt(ayah: 0).toggleSaved('q5');
    expect(p.saved, ['q5']);
    expect(p.toggleSaved('q5').saved, isEmpty);
  });

  test('survives being written and read back', () {
    final p = finish(
      Progress.startingAt(ayah: 6233),
      day(1),
    ).moveTo(50).openOn(day(2)).markRead(2, day(2)).toggleSaved('h3');
    expect(Progress.fromJson(p.toJson()).toJson(), p.toJson());
    expect(Progress.fromJson(p.toJson()).ayahsRead, p.ayahsRead);
  });

  test('a day is a calendar date, not 24 hours', () {
    expect(
      Day.of(DateTime(2027, 3, 1, 0, 1)).number - Day.of(DateTime(2027, 2, 28, 23, 59)).number,
      1,
    );
  });
}
