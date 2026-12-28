import 'package:meta/meta.dart';

/// A calendar date on the phone, without a time or time zone.
@immutable
class Day implements Comparable<Day> {
  const new(this.number);

  /// The date shown on the clock at [time].
  new of(DateTime time)
    : number = DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/ 86400000;

  /// Days since 1970-01-01.
  final int number;

  Day operator -(int days) => Day(number - days);

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(number * 86400000, isUtc: true);

  @override
  int compareTo(Day other) => number.compareTo(other.number);

  @override
  bool operator ==(Object other) => other is Day && other.number == number;

  @override
  int get hashCode => number;
}
