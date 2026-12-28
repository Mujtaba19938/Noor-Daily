import 'package:noor_daily/domain/settings.dart';

/// What the lock screen shows while listening.
typedef NowPlaying = ({String title, String subtitle, bool playing});

/// Sent from the lock screen or headphones, or when a call comes in.
enum NarratorCommand { play, pause, stop }

/// Plays a reciter's recording of an ayah, and reads texts aloud.
abstract interface class Narrator {
  /// Completes when the recitation ends or is stopped.
  Future<void> recite(int surah, int ayah, {Duration from});

  /// Plays a downloaded recording. Completes when it ends or is stopped.
  Future<void> play(String path, {Duration from});

  /// Completes when [text] has been said or is stopped. False if the phone has
  /// no working voice for [language].
  Future<bool> speak(String text, Language language);

  /// Falls silent, and tells how far the recording was.
  Future<Duration> stop();

  /// Updates the lock screen, or clears it with null.
  Future<void> show(NowPlaying? playing);

  /// Opens the phone's page where voices are installed.
  Future<void> openVoiceSettings();

  Stream<NarratorCommand> get commands;
}
