import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/data/store.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/features/voice/voice_library.dart';
import 'package:noor_daily/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_content.dart';
import '../support/fake_recordings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeRecordings recordings;
  late ProviderContainer container;

  VoiceState state() => container.read(voiceLibraryProvider);
  VoiceLibrary library() => container.read(voiceLibraryProvider.notifier);

  Future<void> setUpWith({Settings settings = const Settings(language: Language.ur)}) async {
    SharedPreferences.setMockInitialValues({});
    final store = Store(await SharedPreferences.getInstance());
    await store.writeSettings(settings);
    recordings = FakeRecordings();
    container = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(store),
        contentProvider.overrideWithValue(FakeContent()),
        recordingsProvider.overrideWithValue(recordings),
      ],
    );
    addTearDown(container.dispose);
  }

  test('downloads the tarjumah and tafsir of a surah', () async {
    await setUpWith();
    await library().download(1);
    expect(recordings.files, hasLength(14));
    expect(state().files, recordings.files);
    expect(state().queue, isEmpty);
  });

  test('tells how far the download is, and can be cancelled', () async {
    await setUpWith();
    recordings.waiting = Completer();
    final download = library().download(1);
    await pumpEventQueue();
    expect(state().queue, [1]);
    expect(state().done, 0);
    expect(state().total, greaterThan(7000));
    // Not all at once, for the sake of the website.
    expect(recordings.fetched, hasLength(3));
    library().cancel(1);
    expect(state().queue, isEmpty);
    recordings.waiting!.complete();
    await download;
    expect(recordings.fetched, hasLength(3));
  });

  test('surahs wait for each other', () async {
    await setUpWith();
    recordings.waiting = Completer();
    unawaited(library().download(1));
    unawaited(library().download(114));
    await pumpEventQueue();
    expect(state().queue, [1, 114]);
    recordings.waiting!.complete();
    await pumpEventQueue(times: 200);
    expect(state().queue, isEmpty);
    expect(recordings.files, hasLength(14 + 6));
  });

  test('says when a download fails, and goes on where it stopped', () async {
    await setUpWith();
    recordings.offline = true;
    await library().download(1);
    expect(state().failed, isTrue);
    expect(state().queue, isEmpty);
    recordings.offline = false;
    await library().download(1);
    expect(state().failed, isFalse);
    expect(recordings.files, hasLength(14));
  });

  test('keeps the next ayahs ready only for those who want it', () async {
    await setUpWith();
    await library().keepAhead();
    expect(recordings.files, isEmpty);
    await library().keepNext(keep: true);
    expect(recordings.files.where((f) => f.startsWith('irfan')), hasLength(30));
    await container.read(progressProvider.notifier).moveTo(100);
    await library().keepAhead();
    expect(recordings.files, contains('irfan-002123.mp3'));
    await library().keepNext(keep: false);
    recordings.fetched.clear();
    await container.read(progressProvider.notifier).moveTo(200);
    await library().keepAhead();
    expect(recordings.fetched, isEmpty);
  });

  test('without internet, the automatic download stays quiet', () async {
    await setUpWith(settings: const Settings(language: Language.ur, keepVoice: true));
    recordings.offline = true;
    await library().keepAhead();
    expect(state().failed, isFalse);
  });

  test('goes on at the beginning after the end of the Quran', () async {
    await setUpWith(settings: const Settings(language: Language.ur, keepVoice: true));
    await container.read(progressProvider.notifier).moveTo(6233);
    await library().keepAhead();
    expect(recordings.files, containsAll(['irfan-114006.mp3', 'irfan-001001.mp3']));
  });

  test('fetches a recording once, though asked for twice', () async {
    await setUpWith();
    final clip = (await library().surahClips(1)).first;
    recordings.waiting = Completer();
    final both = Future.wait([library().ensure(clip), library().ensure(clip)]);
    await pumpEventQueue();
    recordings.waiting!.complete();
    expect(await both, ['/voice/${clip.file}', '/voice/${clip.file}']);
    expect(recordings.fetched, hasLength(1));
    await library().ensure(clip);
    expect(recordings.fetched, hasLength(1));
  });

  test('deletes a surah, with both tarjumahs', () async {
    await setUpWith();
    await library().download(1);
    await container
        .read(settingsProvider.notifier)
        .change((s) => s.copyWith(tarjumah: Tarjumah.iman));
    await library().download(1);
    await library().download(114);
    await library().remove(1);
    expect(recordings.files, hasLength(6));
    expect(state().files, recordings.files);
  });
}
