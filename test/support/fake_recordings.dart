import 'dart:async';

import 'package:noor_daily/domain/voice.dart';
import 'package:noor_daily/services/recordings.dart';

/// Every ayah of the fake surahs 1 and 2 has a tafsir, most of their own.
final Map<String, Object?> fakeVoiceJson = {
  'files': [
    ['https://example.org/1.mp3', 9000, 5000],
    ['https://example.org/2a.mp3', 90000, 5000],
    ['https://example.org/2b.mp3', 90000, 5000],
  ],
  'tafsir': {
    '1': [
      for (var a = 1; a <= 7; a++) [a, a, 0, a * 100, a * 100 + 99],
    ],
    '2': [
      for (var a = 1; a <= 286; a++)
        if (a == 3)
          [a, a, 1, 89000, 89999, 2, 0, 499]
        else if (a != 5)
          // The one of ayah 4 is about ayah 5 too.
          [a, a == 4 ? 5 : a, 1, a * 100, a * 100 + 99],
    ],
  },
  'tarjumah': {
    for (final name in ['irfan', 'iman'])
      name: [for (var i = 0; i < 6236; i++) i == 7 && name == 'iman' ? 0 : 1000 + i],
  },
};

/// Downloads at once, unless [waiting] or [offline].
class FakeRecordings implements Recordings {
  final files = <String>{};
  final fetched = <String>[];
  bool offline = false;
  Completer<void>? waiting;

  @override
  Future<Set<String>> stored() async => {...files};

  @override
  Future<void> fetch(Clip clip) async {
    fetched.add(clip.file);
    await waiting?.future;
    if (offline) throw StateError('offline');
    files.add(clip.file);
  }

  @override
  Future<String> path(Clip clip) async => '/voice/${clip.file}';

  @override
  Future<void> delete(Iterable<Clip> clips) async => files.removeAll(clips.map((c) => c.file));
}
