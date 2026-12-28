import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/domain/voice.dart';

import '../support/fake_content.dart';
import '../support/fake_recordings.dart';

void main() {
  final index = FakeContent.index;
  final voice = UrduVoice.fromJson(fakeVoiceJson);
  AyahRef place(int surah, int ayah) =>
      AyahRef(index.surahs.firstWhere((s) => s.id == surah), ayah);

  test('each tarjumah has its own reader', () {
    final irfan = voice.tarjumah(place(2, 5), Tarjumah.irfan)!;
    expect('${irfan.url}', endsWith('/002/U02002005.mp3'));
    expect(irfan.file, 'irfan-002005.mp3');
    expect(irfan.range, isNull);
    expect(irfan.bytes, 1000 + 7 + 4);
    final iman = voice.tarjumah(place(2, 5), Tarjumah.iman)!;
    expect('${iman.url}', endsWith('/002/U01002005.mp3'));
    expect(iman.file, isNot(irfan.file));
  });

  test('the tafsir is a piece of a long recording', () {
    final clip = voice.tafsir(place(1, 2)).single;
    expect('${clip.url}', 'https://example.org/1.mp3');
    expect(clip.range, (first: 200, last: 299, total: 9000));
    expect(clip.bytes, 100);
  });

  test('a passage can go on in the next recording', () {
    final clips = voice.tafsir(place(2, 3));
    expect(clips.map((c) => '${c.url}'), [
      'https://example.org/2a.mp3',
      'https://example.org/2b.mp3',
    ]);
    expect(clips.map((c) => c.file).toSet(), hasLength(2));
  });

  test('what is not recorded has no clips', () {
    expect(voice.tarjumah(place(2, 1), Tarjumah.iman), isNull);
    expect(voice.tarjumah(place(2, 1), Tarjumah.irfan), isNotNull);
    expect(voice.tafsir(place(114, 1)), isEmpty);
  });

  test('only what is listened to in Urdu needs recordings', () {
    List<String> files(Settings settings) =>
        voice.needed([place(1, 2)], settings).map((c) => c.file).toList();
    expect(files(const Settings()), isEmpty);
    expect(files(const Settings(tarjumahLanguage: Language.ur)), ['irfan-001002.mp3']);
    expect(files(const Settings(tafsirLanguage: Language.ur)), ['tafsir-001002-0.mp3']);
    expect(files(const Settings(language: Language.ur, tarjumah: Tarjumah.iman)), [
      'iman-001002.mp3',
      'tafsir-001002-0.mp3',
    ]);
  });

  test('a tafsir of several ayahs is needed once', () {
    final clips = voice.needed([
      place(2, 4),
      place(2, 5),
    ], const Settings(tafsirLanguage: Language.ur));
    expect(clips, hasLength(1));
  });
}
