import 'package:noor_daily/domain/day.dart';

/// Where the reader is, and what they have read.
///
/// The current set is three ayahs and one hadith. It stays until every item is
/// read, however many days that takes; the next set opens on the date after it
/// was finished. Values are immutable.
class Progress {
  new startingAt({required int ayah})
    : this._(
        ayah: ayah,
        hadith: 0,
        read: const {},
        finishedOn: null,
        nextAyah: null,
        completedDays: const {},
        readRanges: const [],
        saved: const [],
      );

  const new _({
    required this.ayah,
    required this.hadith,
    required this._read,
    required this._finishedOn,
    required this._nextAyah,
    required this._completedDays,
    required this._readRanges,
    required this.saved,
  });

  factory fromJson(Map<String, Object?> json) {
    List<int> ints(String key) => (json[key]! as List).cast<int>();
    final ranges = ints('ranges');
    return Progress._(
      ayah: json['ayah']! as int,
      hadith: json['hadith']! as int,
      read: ints('read').toSet(),
      finishedOn: switch (json['finishedOn']) {
        final int number => Day(number),
        _ => null,
      },
      nextAyah: json['nextAyah'] as int?,
      completedDays: ints('days').toSet(),
      readRanges: [for (var i = 0; i < ranges.length; i += 2) (ranges[i], ranges[i + 1])],
      saved: (json['saved']! as List).cast<String>(),
    );
  }

  static const itemsPerDay = 4;
  static const hadithItem = 3;
  static const ayahTotal = 6236;
  static const hadithTotal = 365;

  /// Position of the set's first ayah in the whole Quran, from 0.
  final int ayah;

  /// Position in the hadith list, from 0.
  final int hadith;

  /// Keys of saved items, oldest first.
  final List<String> saved;

  final Set<int> _read;
  final Day? _finishedOn;

  /// Where the next set starts, if the reader moved after finishing today.
  final int? _nextAyah;
  final Set<int> _completedDays;

  /// Sorted, separate ranges of ayahs read; the end is not included.
  final List<(int, int)> _readRanges;

  List<int> get ayahs => [for (var i = 0; i < hadithItem; i++) (ayah + i) % ayahTotal];
  int get readCount => _read.length;
  bool get isComplete => readCount == itemsPerDay;
  bool get finishesQuran => ayahs.contains(ayahTotal - 1);
  int get ayahsRead => _readRanges.fold(0, (sum, range) => sum + range.$2 - range.$1);

  bool isRead(int item) => _read.contains(item);
  bool completedOn(Day day) => _completedDays.contains(day.number);

  /// Finished days in a row, ending today, or yesterday if today is still open.
  int streakOn(Day today) {
    var day = completedOn(today) ? today : today - 1;
    var count = 0;
    while (completedOn(day)) {
      count++;
      day = day - 1;
    }
    return count;
  }

  /// Opens the next set if the current one was finished on an earlier date.
  Progress openOn(Day today) {
    final finishedOn = _finishedOn;
    if (finishedOn == null || today.compareTo(finishedOn) <= 0) return this;
    return _copy(
      ayah: _nextAyah ?? (ayah + hadithItem) % ayahTotal,
      hadith: (hadith + 1) % hadithTotal,
      read: const {},
      finishedOn: () => null,
      nextAyah: () => null,
    );
  }

  Progress markRead(int item, Day today) {
    if (isRead(item)) return this;
    final read = {..._read, item};
    final complete = read.length == itemsPerDay;
    return _copy(
      read: read,
      readRanges: item == hadithItem ? null : _withAyah(ayahs[item]),
      finishedOn: complete ? () => today : null,
      completedDays: complete ? {..._completedDays, today.number} : null,
    );
  }

  /// Continues from [ayah]: now, or from the next set if today's is finished.
  Progress moveTo(int ayah) => isComplete
      ? _copy(nextAyah: () => ayah)
      : _copy(ayah: ayah, read: _read.intersection({hadithItem}));

  Progress toggleSaved(String key) =>
      _copy(saved: saved.contains(key) ? [...saved.where((k) => k != key)] : [...saved, key]);

  Map<String, Object?> toJson() => {
    'ayah': ayah,
    'hadith': hadith,
    'read': [..._read]..sort(),
    'finishedOn': _finishedOn?.number,
    'nextAyah': _nextAyah,
    'days': [..._completedDays]..sort(),
    'ranges': [
      for (final (start, end) in _readRanges) ...[start, end],
    ],
    'saved': saved,
  };

  List<(int, int)> _withAyah(int position) {
    final sorted = [..._readRanges, (position, position + 1)]..sort((a, b) => a.$1.compareTo(b.$1));
    final merged = <(int, int)>[];
    for (final range in sorted) {
      if (merged.isNotEmpty && range.$1 <= merged.last.$2) {
        final last = merged.removeLast();
        merged.add((last.$1, last.$2 > range.$2 ? last.$2 : range.$2));
      } else {
        merged.add(range);
      }
    }
    return merged;
  }

  Progress _copy({
    int? ayah,
    int? hadith,
    Set<int>? read,
    Day? Function()? finishedOn,
    int? Function()? nextAyah,
    Set<int>? completedDays,
    List<(int, int)>? readRanges,
    List<String>? saved,
  }) => Progress._(
    ayah: ayah ?? this.ayah,
    hadith: hadith ?? this.hadith,
    read: read ?? _read,
    finishedOn: finishedOn == null ? _finishedOn : finishedOn(),
    nextAyah: nextAyah == null ? _nextAyah : nextAyah(),
    completedDays: completedDays ?? _completedDays,
    readRanges: readRanges ?? _readRanges,
    saved: saved ?? this.saved,
  );
}
