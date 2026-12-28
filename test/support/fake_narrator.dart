import 'dart:async';

import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/services/narrator.dart';

/// Records what would be heard. Each sound lasts until [finish].
class FakeNarrator implements Narrator {
  final heard = <String>[];
  final voices = {Language.en, Language.ur};
  final _commands = StreamController<NarratorCommand>.broadcast(sync: true);
  Completer<void>? _sound;
  NowPlaying? nowPlaying;
  Duration position = Duration.zero;
  int openedSettings = 0;
  bool broken = false;

  bool get isSounding => _sound != null;

  void finish() {
    final sound = _sound!;
    _sound = null;
    sound.complete();
  }

  void command(NarratorCommand command) => _commands.add(command);

  Future<void> _play(String what) {
    heard.add(what);
    return (_sound = Completer<void>()).future;
  }

  @override
  Stream<NarratorCommand> get commands => _commands.stream;

  @override
  Future<void> recite(int surah, int ayah, {Duration from = Duration.zero}) {
    if (broken) throw StateError('no sound');
    return _play('$surah:$ayah${from == Duration.zero ? '' : ' from ${from.inSeconds}'}');
  }

  @override
  Future<void> play(String path, {Duration from = Duration.zero}) =>
      _play('$path${from == Duration.zero ? '' : ' from ${from.inSeconds}'}');

  @override
  Future<bool> speak(String text, Language language) async {
    if (!voices.contains(language)) return false;
    await _play('${language.name}: $text');
    return true;
  }

  @override
  Future<Duration> stop() async {
    if (_sound != null) finish();
    return position;
  }

  @override
  Future<void> show(NowPlaying? playing) async => nowPlaying = playing;

  @override
  Future<void> openVoiceSettings() async => openedSettings++;
}
