import 'package:noor_daily/data/content.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/domain/voice.dart';

import 'fake_recordings.dart';

/// Short made-up texts for all 6,236 places, so that tests don't read assets.
class FakeContent implements Content {
  bool broken = false;

  static final index = SurahIndex.fromJson([
    for (final (id, ayahs) in [(1, 7), (2, 286), (3, 5937), (114, 6)])
      {
        'id': id,
        'arabic': 'سورة $id',
        'name': 'Surah $id',
        'meaning': 'Meaning $id',
        'meaningUr': 'معنی $id',
        'ayahs': ayahs,
      },
  ]);

  @override
  Future<SurahIndex> surahs() async => index;

  @override
  Future<UrduVoice> voice() async => UrduVoice.fromJson(fakeVoiceJson);

  @override
  Future<List<Hadith>> hadiths() async => [
    for (var i = 0; i < 365; i++)
      Hadith(
        collection: HadithCollection.muslim,
        number: '${1000 + i}',
        arabic: 'حديث $i',
        english: 'English hadith $i. ${'Some more words. ' * 12}',
        urdu: 'اردو حدیث $i۔ ${'کچھ اور الفاظ۔ ' * 12}',
      ),
  ];

  @override
  Future<Ayah> ayah(AyahRef ref) async {
    if (broken) throw StateError('unreadable');
    final place = '${ref.surah.id}:${ref.number}';
    return Ayah(
      arabic: 'آية $place',
      tarjumahs: {
        (Language.en, Tarjumah.irfan): 'Irfan $place[1]',
        (Language.en, Tarjumah.iman): 'Iman $place',
        (Language.ur, Tarjumah.irfan): 'عرفان $place',
        (Language.ur, Tarjumah.iman): 'ایمان $place',
      },
    );
  }

  @override
  Future<Tafsir?> tafsir(AyahRef ref, Language language) async => Tafsir(
    source: language == Language.ur ? TafsirSource.jinan : TafsirSource.ibnKathir,
    from: ref.number,
    to: ref.number + 1,
    blocks: [
      (kind: BlockKind.paragraph, text: 'tafsir start ${'word ' * 200}'),
      (kind: BlockKind.heading, text: 'Heading'),
      (kind: BlockKind.arabic, text: 'نص'),
      (kind: BlockKind.paragraph, text: 'tafsir end'),
    ],
  );
}
