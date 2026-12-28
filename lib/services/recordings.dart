import 'package:noor_daily/domain/voice.dart';

/// Keeps downloaded recordings on the phone.
abstract interface class Recordings {
  /// The names of the files that are there.
  Future<Set<String>> stored();

  /// Downloads [clip], or throws and keeps nothing.
  Future<void> fetch(Clip clip);

  Future<String> path(Clip clip);

  Future<void> delete(Iterable<Clip> clips);
}
