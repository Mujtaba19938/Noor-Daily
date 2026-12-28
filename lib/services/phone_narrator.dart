import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/services/narrator.dart';

/// Sound on Android: the recordings inside the app, and the phone's own voice.
class PhoneNarrator implements Narrator {
  new _();

  static const _phone = MethodChannel('com.noordaily.app/phone');
  static const _googleVoice = 'com.google.android.tts';

  /// Where downloads go: a place the phone leaves out of its backups.
  static Future<String> recordingsFolder() async =>
      (await _phone.invokeMethod<String>('recordingsFolder'))!;

  /// Lets listening continue behind the lock screen where that is possible.
  static Future<PhoneNarrator> open({required String channelName}) async {
    final narrator = PhoneNarrator._();
    try {
      await AudioService.init(
        builder: () => narrator._lockScreen,
        config: AudioServiceConfig(
          androidNotificationChannelId: 'com.noordaily.app.listening',
          androidNotificationChannelName: channelName,
          androidNotificationIcon: 'drawable/ic_notification',
          androidStopForegroundOnPause: false,
        ),
      );
    } on Object {
      // It still plays while the app is open.
    }
    return narrator;
  }

  // The session below handles calls for both kinds of sound.
  final _player = AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false);
  final _voice = FlutterTts();
  final _commands = StreamController<NarratorCommand>.broadcast();
  late final _lockScreen = _LockScreen(_commands.add);

  /// Raised by every new sound and stop, so that one still loading gives up.
  int _sound = 0;

  Future<AudioSession>? _session;
  bool _playing = false;
  bool _pausedByCall = false;

  /// Completed when the voice finishes, true unless it failed.
  Completer<bool>? _speech;
  bool _voiceReady = false;
  Language? _voiceLanguage;

  @override
  Stream<NarratorCommand> get commands => _commands.stream;

  Future<AudioSession> _openSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
    session.becomingNoisyEventStream.listen((_) => _commands.add(NarratorCommand.pause));
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        _pausedByCall = _playing;
        _commands.add(NarratorCommand.pause);
      } else if (_pausedByCall) {
        _pausedByCall = false;
        if (event.type != AudioInterruptionType.unknown) _commands.add(NarratorCommand.play);
      }
    });
    return session;
  }

  Future<void> _takeSound() async => await (await (_session ??= _openSession())).setActive(true);

  @override
  Future<void> recite(int surah, int ayah, {Duration from = Duration.zero}) {
    String three(int number) => '$number'.padLeft(3, '0');
    // Played from within the app's package, without a copy.
    return _playFrom(
      Uri.parse('file:///android_asset/recitation/${three(surah)}${three(ayah)}.ogg'),
      from,
    );
  }

  @override
  Future<void> play(String path, {Duration from = Duration.zero}) =>
      _playFrom(Uri.file(path), from);

  Future<void> _playFrom(Uri recording, Duration from) async {
    final sound = ++_sound;
    await _takeSound();
    if (sound != _sound) return;
    await _player.setAudioSource(AudioSource.uri(recording), initialPosition: from);
    if (sound != _sound) return;
    // Completes at the end, or when paused.
    await _player.play();
    // At its end the player still counts as playing, and would start the next
    // recording by itself.
    if (sound == _sound) await _player.pause();
  }

  @override
  Future<bool> speak(String text, Language language) async {
    final sound = ++_sound;
    if (!await _useVoice(language)) return false;
    await _takeSound();
    if (sound != _sound) return true;
    final speech = _speech = Completer<bool>();
    final started = await _voice.speak(text);
    if (started != 1 && !speech.isCompleted) speech.complete(false);
    final done = await speech.future;
    // It may have to be found anew once the reader has installed it.
    if (!done) _voiceLanguage = null;
    return done;
  }

  Future<bool> _useVoice(Language language) async {
    if (_voiceLanguage == language) return true;
    if (!_voiceReady) {
      _voice
        ..setCompletionHandler(() => _finishSpeech(done: true))
        ..setErrorHandler((_) => _finishSpeech(done: false));
      _voiceReady = true;
    }
    final locale = switch (language) {
      Language.en => 'en-US',
      Language.ur => 'ur-PK',
    };
    if (await _voice.setLanguage(locale) != 1) {
      // Some phones come with a voice of their own that lacks Urdu.
      final engines = await _voice.getEngines as List<Object?>;
      if (!engines.contains(_googleVoice)) return false;
      await _voice.setEngine(_googleVoice);
      if (await _voice.setLanguage(locale) != 1) return false;
    }
    _voiceLanguage = language;
    return true;
  }

  void _finishSpeech({required bool done}) {
    final speech = _speech;
    _speech = null;
    speech?.complete(done);
  }

  @override
  Future<Duration> stop() async {
    _sound++;
    final reached = _player.position;
    _finishSpeech(done: true);
    await Future.wait([_player.pause(), if (_voiceReady) _voice.stop()]);
    return reached;
  }

  @override
  Future<void> show(NowPlaying? now) async {
    _playing = now?.playing ?? false;
    if (now == null) {
      _pausedByCall = false;
      _lockScreen.playbackState.add(PlaybackState());
      await (await _session)?.setActive(false);
      return;
    }
    _lockScreen.mediaItem.add(MediaItem(id: now.title, title: now.title, artist: now.subtitle));
    _lockScreen.playbackState.add(
      PlaybackState(
        controls: [if (now.playing) MediaControl.pause else MediaControl.play, MediaControl.stop],
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.ready,
        playing: now.playing,
      ),
    );
  }

  @override
  Future<void> openVoiceSettings() => _phone.invokeMethod('openVoiceSettings');
}

/// The buttons on the lock screen and on headphones.
class _LockScreen extends BaseAudioHandler {
  new(this._send);

  final void Function(NarratorCommand) _send;

  @override
  Future<void> play() async => _send(NarratorCommand.play);

  @override
  Future<void> pause() async => _send(NarratorCommand.pause);

  @override
  Future<void> stop() async => _send(NarratorCommand.stop);

  /// The app was swiped away.
  @override
  Future<void> onTaskRemoved() => stop();
}
