import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/domain/voice.dart';
import 'package:noor_daily/state.dart';

@immutable
class VoiceState {
  const new({
    this.files = const {},
    this.queue = const [],
    this.done = 0,
    this.total = 0,
    this.failed = false,
  });

  /// The recordings on the phone.
  final Set<String> files;

  /// What is being downloaded, and what comes after it: surahs by number, or
  /// [VoiceLibrary.next].
  final List<int> queue;

  /// Bytes of the first in the queue.
  final int done;
  final int total;

  /// The last download stopped, usually for lack of internet.
  final bool failed;

  bool has(Iterable<Clip> clips) => clips.every((clip) => files.contains(clip.file));

  VoiceState _with({Set<String>? files, List<int>? queue, int? done, int? total, bool? failed}) =>
      VoiceState(
        files: files ?? this.files,
        queue: queue ?? this.queue,
        done: done ?? this.done,
        total: total ?? this.total,
        failed: failed ?? this.failed,
      );
}

final voiceLibraryProvider = NotifierProvider<VoiceLibrary, VoiceState>(VoiceLibrary.new);

/// The Urdu recordings to listen to, for each surah in order.
final surahClipsProvider = FutureProvider<List<List<Clip>>>((ref) async {
  // Only what matters here, so that other settings don't repeat the work.
  ref.watch(settingsProvider.select((s) => (s.tarjumah, s.tarjumahLanguage, s.tafsirLanguage)));
  final settings = ref.read(settingsProvider);
  final voice = await ref.watch(urduVoiceProvider.future);
  return [
    for (final surah in (await ref.watch(surahsProvider.future)).surahs)
      voice.needed(_ayahsOf(surah), settings),
  ];
});

Iterable<AyahRef> _ayahsOf(Surah surah) =>
    Iterable.generate(surah.ayahs, (i) => AyahRef(surah, i + 1));

/// Downloads the Urdu recordings, and knows which are there.
class VoiceLibrary extends Notifier<VoiceState> {
  /// Stands for the next ayahs in the queue.
  static const next = 0;
  static const nextAyahs = 30;
  static const _atOnce = 3;

  final _fetching = <String, Future<void>>{};
  late Future<void> _known;

  @override
  VoiceState build() {
    _known = Future(() async {
      final files = await ref.read(recordingsProvider).stored();
      state = state._with(files: files);
    });
    return const VoiceState();
  }

  Future<List<Clip>> surahClips(int surah) async {
    final index = (await ref.read(surahsProvider.future)).surahs.indexWhere((s) => s.id == surah);
    return (await ref.read(surahClipsProvider.future))[index];
  }

  Future<List<Clip>> nextClips() async {
    final index = await ref.read(surahsProvider.future);
    final voice = await ref.read(urduVoiceProvider.future);
    final first = ref.read(progressProvider).ayahs.first;
    return voice.needed([
      for (var i = 0; i < nextAyahs; i++) index.at((first + i) % Progress.ayahTotal),
    ], ref.read(settingsProvider));
  }

  /// Where [clip] is on the phone, after downloading it if necessary.
  Future<String> ensure(Clip clip) async {
    await _known;
    if (!state.files.contains(clip.file)) {
      // The same recording may be downloaded already for the list.
      await (_fetching[clip.file] ??= _fetch(clip));
    }
    return await ref.read(recordingsProvider).path(clip);
  }

  Future<void> _fetch(Clip clip) async {
    try {
      await ref.read(recordingsProvider).fetch(clip);
      state = state._with(files: {...state.files, clip.file});
    } finally {
      unawaited(_fetching.remove(clip.file));
    }
  }

  /// Turns the automatic download of the next ayahs on or off.
  Future<void> keepNext({required bool keep}) async {
    await ref.read(settingsProvider.notifier).change((s) => s.copyWith(keepVoice: keep));
    if (keep) {
      await download(next);
    } else {
      cancel(next);
    }
  }

  /// Fills up the next ayahs, for those who want it.
  Future<void> keepAhead() async {
    final settings = ref.read(settingsProvider);
    if (settings.keepVoice != true || !settings.listensInUrdu) return;
    await _known;
    if (state.queue.contains(next) || state.has(await nextClips())) return;
    await _download(next, quiet: true);
  }

  /// Downloads a surah, or the [next] ayahs, after what is in the queue.
  Future<void> download(int what) => _download(what, quiet: false);

  Future<void> _download(int what, {required bool quiet}) async {
    if (state.queue.contains(what)) return;
    state = state._with(queue: [...state.queue, what], failed: false);
    // Someone else is working through the queue.
    if (state.queue.length > 1) return;
    await _known;
    while (state.queue.isNotEmpty) {
      final now = state.queue.first;
      try {
        await _downloadAll(now);
      } on Object {
        if (state.queue.firstOrNull == now) {
          state = state._with(queue: [], failed: !quiet || state.queue.length > 1);
        }
        return;
      }
      if (state.queue.firstOrNull == now) state = state._with(queue: state.queue.sublist(1));
    }
  }

  Future<void> _downloadAll(int what) async {
    final clips = [
      for (final clip in what == next ? await nextClips() : await surahClips(what))
        if (!state.files.contains(clip.file)) clip,
    ];
    if (state.queue.firstOrNull != what) return;
    state = state._with(done: 0, total: clips.fold<int>(0, (sum, clip) => sum + clip.bytes));
    final waiting = clips.iterator;
    var stopped = false;
    Future<void> work() async {
      while (!stopped && state.queue.firstOrNull == what && waiting.moveNext()) {
        final clip = waiting.current;
        try {
          await ensure(clip);
        } on Object {
          stopped = true;
          rethrow;
        }
        if (state.queue.firstOrNull == what) state = state._with(done: state.done + clip.bytes);
      }
    }

    await Future.wait([for (var i = 0; i < _atOnce; i++) work()]);
  }

  void cancel(int what) {
    if (!state.queue.contains(what)) return;
    state = state._with(queue: [...state.queue]..remove(what));
  }

  /// Deletes what there is of a surah.
  Future<void> remove(int surah) async {
    cancel(surah);
    final all = (await ref.read(surahsProvider.future)).surahs;
    await _delete(_ayahsOf(all.firstWhere((s) => s.id == surah)));
  }

  Future<void> removeAll() async {
    state = state._with(queue: []);
    await _delete((await ref.read(surahsProvider.future)).surahs.expand(_ayahsOf));
  }

  Future<void> _delete(Iterable<AyahRef> ayahs) async {
    await _known;
    final voice = await ref.read(urduVoiceProvider.future);
    final places = ayahs.toList();
    final clips = {
      for (final tarjumah in Tarjumah.values)
        for (final clip in voice.needed(
          places,
          Settings(language: Language.ur, tarjumah: tarjumah),
        ))
          if (state.files.contains(clip.file)) clip.file: clip,
    };
    await ref.read(recordingsProvider).delete(clips.values);
    state = state._with(files: state.files.difference(clips.keys.toSet()));
  }
}
