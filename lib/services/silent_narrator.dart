import 'dart:async';

import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/services/narrator.dart';

/// For the web preview, which has no sound.
class SilentNarrator implements Narrator {
  Completer<void>? _sound;

  @override
  Stream<NarratorCommand> get commands => const Stream.empty();

  @override
  Future<void> recite(int surah, int ayah, {Duration from = Duration.zero}) =>
      (_sound = Completer()).future;

  @override
  Future<void> play(String path, {Duration from = Duration.zero}) => (_sound = Completer()).future;

  @override
  Future<bool> speak(String text, Language language) async {
    await (_sound = Completer()).future;
    return true;
  }

  @override
  Future<Duration> stop() async {
    _sound?.complete();
    _sound = null;
    return Duration.zero;
  }

  @override
  Future<void> show(NowPlaying? playing) async {}

  @override
  Future<void> openVoiceSettings() async {}
}
