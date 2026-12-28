import 'dart:async';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/domain/speech.dart';
import 'package:noor_daily/features/labels.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/services/narrator.dart';
import 'package:noor_daily/state.dart';

enum ListenPart { ayah, tarjumah, tafsir }

/// Why listening stopped before the end.
@immutable
sealed class ListenProblem {
  const new();
}

class NoVoice extends ListenProblem {
  const new(this.language);

  final Language language;

  @override
  bool operator ==(Object other) => other is NoVoice && other.language == language;

  @override
  int get hashCode => language.hashCode;
}

class NoSound extends ListenProblem {
  const new();
}

@immutable
class Listening {
  const new({required this.position, required this.part, required this.playing, this.problem});

  /// The ayah's place in the whole Quran, from 0.
  final int position;
  final ListenPart part;

  /// False while paused.
  final bool playing;
  final ListenProblem? problem;
}

/// The tarjumah chosen on the page of an ayah; at first the one in settings.
final shownTarjumahProvider = NotifierProvider.autoDispose.family<ShownTarjumah, Tarjumah, int>(
  (_) => ShownTarjumah(),
);

class ShownTarjumah extends Notifier<Tarjumah> {
  @override
  Tarjumah build() => ref.watch(settingsProvider.select((s) => s.tarjumah));

  // A notifier's state is changed through methods.
  // ignore: use_setters_to_change_properties
  void choose(Tarjumah tarjumah) => state = tarjumah;
}

/// What is being read aloud, or null. It ends when no page shows it any more.
final listeningProvider = NotifierProvider.autoDispose<ListeningController, Listening?>(
  ListeningController.new,
);

/// Plays an ayah: the recitation, then its tarjumah, then its tafsir.
class ListeningController extends Notifier<Listening?> {
  late Narrator _narrator;

  /// Raised whenever playing is interrupted, so that the old run gives up.
  int _run = 0;

  // The next sound within the current part.
  int _step = 0;
  Duration _from = Duration.zero;

  @override
  Listening? build() {
    _narrator = ref.watch(narratorProvider);
    final commands = _narrator.commands.listen(_obey);
    ref.onDispose(() {
      _run++;
      unawaited(commands.cancel());
      unawaited(_silence());
    });
    return null;
  }

  Future<void> _silence() async {
    await _narrator.stop();
    await _narrator.show(null);
  }

  /// Plays the ayah at [position], or pauses or continues it.
  void toggle(int position) {
    final now = state;
    if (now == null || now.position != position) {
      unawaited(_start(position, ListenPart.ayah));
    } else if (now.playing) {
      unawaited(_pause());
    } else {
      unawaited(_play(position, now.part));
    }
  }

  /// Leaves out the rest of the current part.
  void skip() {
    final now = state;
    if (now == null) return;
    if (now.part == ListenPart.values.last) {
      stop();
    } else {
      unawaited(_start(now.position, ListenPart.values[now.part.index + 1]));
    }
  }

  void stop() {
    if (state == null) return;
    _run++;
    state = null;
    unawaited(_silence());
  }

  void _obey(NarratorCommand command) {
    final now = state;
    switch (command) {
      case NarratorCommand.play when now != null && !now.playing:
        unawaited(_play(now.position, now.part));
      case NarratorCommand.pause when now != null && now.playing:
        unawaited(_pause());
      case NarratorCommand.stop:
        stop();
      case NarratorCommand.play || NarratorCommand.pause:
        break;
    }
  }

  Future<void> _start(int position, ListenPart part) async {
    _step = 0;
    _from = Duration.zero;
    final run = ++_run;
    state = Listening(position: position, part: part, playing: true);
    await _narrator.stop();
    if (run == _run) await _play(position, part);
  }

  Future<void> _pause({ListenProblem? problem}) async {
    final now = state!;
    final run = ++_run;
    state = Listening(position: now.position, part: now.part, playing: false, problem: problem);
    final reached = await _narrator.stop();
    if (run != _run) return;
    _from = now.part == ListenPart.ayah ? reached : Duration.zero;
    await _show();
  }

  Future<void> _play(int position, ListenPart first) async {
    final run = ++_run;
    try {
      for (final part in ListenPart.values.skip(first.index)) {
        state = Listening(position: position, part: part, playing: true);
        final sounds = await _sounds(position, part);
        if (run != _run) return;
        await _show();
        while (_step < sounds.length) {
          if (run != _run) return;
          final voiced = await sounds[_step]();
          if (run != _run) return;
          if (!voiced) return await _pause(problem: NoVoice(_languageOf(part)));
          _step++;
          _from = Duration.zero;
        }
        _step = 0;
      }
      if (run == _run) stop();
    } on Object {
      // A reader can't fix a broken sound, but should know that it stopped.
      if (run == _run) await _pause(problem: const NoSound());
    }
  }

  Language _languageOf(ListenPart part) {
    final settings = ref.read(settingsProvider);
    return part == ListenPart.tafsir ? settings.tafsirLanguage : settings.tarjumahLanguage;
  }

  /// What [part] of an ayah consists of. Each sound is false without a voice.
  Future<List<Future<bool> Function()>> _sounds(int position, ListenPart part) async {
    final content = ref.read(contentProvider);
    final place = (await ref.read(surahsProvider.future)).at(position);
    final language = _languageOf(part);
    Future<bool> Function() speech(String text) =>
        () => _narrator.speak(text, language);
    switch (part) {
      case ListenPart.ayah:
        final surah = place.surah.id;
        Future<bool> Function() recitation(int surah, int ayah) => () async {
          await _narrator.recite(surah, ayah, from: _from);
          return true;
        };
        return [
          // The page shows the bismillah there too.
          if (place.number == 1 && surah != 1 && surah != 9) recitation(1, 1),
          recitation(surah, place.number),
        ];
      case ListenPart.tarjumah:
        final tarjumah = ref.read(shownTarjumahProvider(position));
        final ayah = await content.ayah(place);
        return spokenParts(ayah.tarjumahs[(language, tarjumah)]!, language).map(speech).toList();
      case ListenPart.tafsir:
        final tafsir = await content.tafsir(place, language);
        return [
          for (final block in tafsir?.blocks ?? const <Block>[])
            if (block.kind != BlockKind.arabic) ...spokenParts(block.text, language).map(speech),
        ];
    }
  }

  Future<void> _show() async {
    final now = state;
    if (now == null) return;
    final run = _run;
    final place = (await ref.read(surahsProvider.future)).at(now.position);
    if (run != _run) return;
    final strings = lookupStrings(Locale(ref.read(settingsProvider).language.name));
    await _narrator.show((
      title: strings.place(place),
      subtitle: switch (now.part) {
        ListenPart.ayah => strings.recitation,
        ListenPart.tarjumah => strings.tarjumah,
        ListenPart.tafsir => strings.tafsir,
      },
      playing: now.playing,
    ));
  }
}
