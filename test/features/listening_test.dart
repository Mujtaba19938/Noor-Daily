import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/data/store.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/features/listening/listening.dart';
import 'package:noor_daily/services/narrator.dart';
import 'package:noor_daily/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_content.dart';
import '../support/fake_narrator.dart';
import '../support/fake_recordings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNarrator narrator;
  late FakeRecordings recordings;
  late ProviderContainer container;
  late ProviderSubscription<Listening?> listener;

  Future<void> settle() => pumpEventQueue();
  Listening? state() => container.read(listeningProvider);
  ListeningController controller() => container.read(listeningProvider.notifier);

  Future<void> setUpWith(Settings settings) async {
    SharedPreferences.setMockInitialValues({});
    final store = Store(await SharedPreferences.getInstance());
    await store.writeSettings(settings);
    narrator = FakeNarrator();
    recordings = FakeRecordings();
    container = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(store),
        contentProvider.overrideWithValue(FakeContent()),
        recordingsProvider.overrideWithValue(recordings),
        narratorProvider.overrideWithValue(narrator),
      ],
    );
    addTearDown(container.dispose);
    listener = container.listen(listeningProvider, (_, _) {});
  }

  /// Lets everything play, and returns what was heard.
  Future<List<String>> hearAll() async {
    await settle();
    for (var i = 0; narrator.isSounding && i < 200; i++) {
      narrator.finish();
      await settle();
    }
    return narrator.heard;
  }

  test('plays the ayah, then the tarjumah, then the tafsir, and ends', () async {
    await setUpWith(const Settings());
    controller().toggle(1);
    await settle();
    expect(state()!.part, ListenPart.ayah);
    expect(narrator.nowPlaying!.playing, isTrue);
    final parts = <ListenPart>[];
    container.listen(listeningProvider, (_, next) {
      if (next != null && !parts.contains(next.part)) parts.add(next.part);
    }, fireImmediately: true);
    final heard = await hearAll();
    expect(parts, ListenPart.values);
    expect(heard.first, '1:2');
    expect(heard.skip(1), everyElement(startsWith('en: ')));
    expect(state(), isNull);
    expect(narrator.nowPlaying, isNull);
  });

  test('uses the languages chosen for the tarjumah and the tafsir', () async {
    await setUpWith(const Settings(tarjumahLanguage: Language.ur, tafsirLanguage: Language.en));
    controller().toggle(1);
    final heard = await hearAll();
    expect(heard[1], '/voice/irfan-001002.mp3');
    expect(heard.last, startsWith('en: '));
  });

  test('recites the bismillah before the first ayah of a surah', () async {
    await setUpWith(const Settings());
    controller().toggle(7);
    expect((await hearAll()).take(2), ['1:1', '2:1']);
  });

  test('pausing keeps the place in the recitation', () async {
    await setUpWith(const Settings());
    controller().toggle(1);
    await settle();
    narrator.position = const Duration(seconds: 4);
    controller().toggle(1);
    await settle();
    expect(state()!.playing, isFalse);
    expect(narrator.isSounding, isFalse);
    controller().toggle(1);
    await settle();
    expect(narrator.heard, ['1:2', '1:2 from 4']);
  });

  test('pausing in the tarjumah continues there', () async {
    await setUpWith(const Settings());
    controller().toggle(1);
    await settle();
    narrator.finish();
    await settle();
    controller().toggle(1);
    await settle();
    controller().toggle(1);
    await settle();
    expect(narrator.heard, hasLength(3));
    expect(narrator.heard[2], narrator.heard[1]);
  });

  test('skipping goes to the next part', () async {
    await setUpWith(const Settings());
    controller().toggle(1);
    await settle();
    controller().skip();
    await settle();
    expect(state()!.part, ListenPart.tarjumah);
    controller().skip();
    await settle();
    expect(state()!.part, ListenPart.tafsir);
    controller().skip();
    await settle();
    expect(state(), isNull);
    expect(narrator.isSounding, isFalse);
  });

  test('another ayah replaces the one that is playing', () async {
    await setUpWith(const Settings());
    controller().toggle(1);
    await settle();
    controller().toggle(2);
    await settle();
    expect(state()!.position, 2);
    expect(narrator.heard, ['1:2', '1:3']);
  });

  test('a call or the lock screen can pause, continue and stop it', () async {
    await setUpWith(const Settings());
    controller().toggle(1);
    await settle();
    narrator.command(NarratorCommand.pause);
    await settle();
    expect(state()!.playing, isFalse);
    narrator.command(NarratorCommand.play);
    await settle();
    expect(state()!.playing, isTrue);
    narrator.command(NarratorCommand.stop);
    await settle();
    expect(state(), isNull);
  });

  test('plays people reading the Urdu tarjumah and tafsir', () async {
    await setUpWith(const Settings(language: Language.ur));
    controller().toggle(1);
    expect(await hearAll(), ['1:2', '/voice/irfan-001002.mp3', '/voice/tafsir-001002-0.mp3']);
  });

  test('gets the recordings ready while the ayah is recited', () async {
    await setUpWith(const Settings(language: Language.ur));
    controller().toggle(1);
    await settle();
    expect(narrator.heard, ['1:2']);
    expect(recordings.files, {'irfan-001002.mp3', 'tafsir-001002-0.mp3'});
  });

  test('plays the tarjumah chosen on the page', () async {
    await setUpWith(const Settings(tarjumahLanguage: Language.ur));
    container.listen(shownTarjumahProvider(1), (_, _) {});
    container.read(shownTarjumahProvider(1).notifier).choose(Tarjumah.iman);
    controller().toggle(1);
    expect((await hearAll())[1], '/voice/iman-001002.mp3');
  });

  test('goes on with the tafsir where a tarjumah was not recorded', () async {
    await setUpWith(const Settings(language: Language.ur, tarjumah: Tarjumah.iman));
    controller().toggle(7);
    expect(await hearAll(), ['1:1', '2:1', '/voice/tafsir-002001-0.mp3']);
  });

  test('waits for a recording that is still on its way', () async {
    await setUpWith(const Settings(tarjumahLanguage: Language.ur));
    recordings.waiting = Completer();
    controller().toggle(1);
    await settle();
    narrator.finish();
    await settle();
    expect(state()!.part, ListenPart.tarjumah);
    expect(state()!.loading, isTrue);
    recordings.waiting!.complete();
    await settle();
    expect(state()!.loading, isFalse);
    expect(narrator.heard.last, '/voice/irfan-001002.mp3');
  });

  test('stays silent if paused while a recording is on its way', () async {
    await setUpWith(const Settings(tarjumahLanguage: Language.ur));
    recordings.waiting = Completer();
    controller().toggle(1);
    await settle();
    narrator.finish();
    await settle();
    controller().toggle(1);
    recordings.waiting!.complete();
    await settle();
    expect(state()!.playing, isFalse);
    expect(state()!.loading, isFalse);
    expect(narrator.heard, ['1:2']);
  });

  test('says when a recording cannot be downloaded, and tries again', () async {
    await setUpWith(const Settings(tarjumahLanguage: Language.ur));
    recordings.offline = true;
    controller().toggle(1);
    await hearAll();
    expect(state()!.problem, const NotDownloaded());
    recordings.offline = false;
    controller().toggle(1);
    await settle();
    expect(state()!.problem, isNull);
    expect(narrator.heard.last, '/voice/irfan-001002.mp3');
  });

  test('pausing keeps the place in a recording of the tafsir', () async {
    await setUpWith(const Settings(tafsirLanguage: Language.ur));
    controller().toggle(1);
    await settle();
    controller()
      ..skip()
      ..skip();
    await settle();
    narrator.position = const Duration(seconds: 90);
    controller().toggle(1);
    await settle();
    controller().toggle(1);
    await settle();
    expect(narrator.heard.last, '/voice/tafsir-001002-0.mp3 from 90');
  });

  test('says when the phone has no voice, and continues once it has', () async {
    await setUpWith(const Settings());
    narrator.voices.remove(Language.en);
    controller().toggle(1);
    await hearAll();
    expect(state()!.problem, const NoVoice(Language.en));
    expect(state()!.playing, isFalse);
    narrator.voices.add(Language.en);
    controller().toggle(1);
    await settle();
    expect(state()!.problem, isNull);
    expect(narrator.heard.last, startsWith('en: '));
  });

  test('says when the sound fails', () async {
    await setUpWith(const Settings());
    narrator.broken = true;
    controller().toggle(1);
    await settle();
    expect(state()!.problem, const NoSound());
  });

  test('falls silent when the ayah is closed', () async {
    await setUpWith(const Settings());
    controller().toggle(1);
    await settle();
    listener.close();
    await settle();
    expect(narrator.isSounding, isFalse);
    expect(narrator.nowPlaying, isNull);
    expect(narrator.heard, ['1:2']);
  });
}
