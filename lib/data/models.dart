import 'package:noor_daily/domain/settings.dart';

class Surah {
  const new({
    required this.id,
    required this.arabic,
    required this.name,
    required this.meaning,
    required this.meaningUr,
    required this.ayahs,
    required this.start,
  });

  final int id;
  final String arabic;
  final String name;
  final String meaning;
  final String meaningUr;

  /// How many ayahs it has.
  final int ayahs;

  /// Position of its first ayah in the whole Quran, from 0.
  final int start;

  String nameIn(Language language) => language == Language.ur ? arabic : name;
  String meaningIn(Language language) => language == Language.ur ? meaningUr : meaning;
}

/// The 114 surahs, and the way between positions and ayah numbers.
class SurahIndex {
  const new(this.surahs);

  factory fromJson(List<Object?> json) {
    var start = 0;
    final surahs = <Surah>[];
    for (final entry in json.cast<Map<String, Object?>>()) {
      final surah = Surah(
        id: entry['id']! as int,
        arabic: entry['arabic']! as String,
        name: entry['name']! as String,
        meaning: entry['meaning']! as String,
        meaningUr: entry['meaningUr']! as String,
        ayahs: entry['ayahs']! as int,
        start: start,
      );
      surahs.add(surah);
      start += surah.ayahs;
    }
    return SurahIndex(surahs);
  }

  final List<Surah> surahs;

  AyahRef at(int position) {
    final surah = surahs.lastWhere((s) => s.start <= position);
    return AyahRef(surah, position - surah.start + 1);
  }
}

class AyahRef {
  const new(this.surah, this.number);

  final Surah surah;

  /// From 1, as printed.
  final int number;

  int get position => surah.start + number - 1;
}

class Ayah {
  const new({required this.arabic, required this.tarjumahs});

  factory fromJson(Map<String, Object?> json) => Ayah(
    arabic: json['ar']! as String,
    tarjumahs: {
      (Language.ur, Tarjumah.irfan): json['irfanUr']! as String,
      (Language.ur, Tarjumah.iman): json['imanUr']! as String,
      (Language.en, Tarjumah.irfan): json['irfanEn']! as String,
      (Language.en, Tarjumah.iman): json['imanEn']! as String,
    },
  );

  final String arabic;
  final Map<(Language, Tarjumah), String> tarjumahs;
}

enum TafsirSource { jinan, irfan, ibnKathir }

enum BlockKind { heading, paragraph, arabic }

typedef Block = ({BlockKind kind, String text});

class Tafsir {
  const new({required this.source, required this.from, required this.to, required this.blocks});

  factory fromJson(Map<String, Object?> json) => Tafsir(
    source: TafsirSource.values.byName(json['source']! as String),
    from: json['from']! as int,
    to: json['to']! as int,
    blocks: [
      for (final block in (json['blocks']! as List).cast<List<Object?>>())
        (
          kind: switch (block[0]) {
            'h' => BlockKind.heading,
            'a' => BlockKind.arabic,
            _ => BlockKind.paragraph,
          },
          text: block[1]! as String,
        ),
    ],
  );

  final TafsirSource source;

  /// The ayahs of the surah that it explains together.
  final int from;
  final int to;
  final List<Block> blocks;
}

enum HadithCollection { bukhari, muslim }

class Hadith {
  const new({
    required this.collection,
    required this.number,
    required this.arabic,
    required this.english,
    required this.urdu,
  });

  factory fromJson(Map<String, Object?> json) => Hadith(
    collection: HadithCollection.values.byName(json['collection']! as String),
    number: '${json['number']}',
    arabic: json['ar']! as String,
    english: json['en']! as String,
    urdu: json['ur']! as String,
  );

  final HadithCollection collection;
  final String number;
  final String arabic;
  final String english;
  final String urdu;

  String textIn(Language language) => language == Language.ur ? urdu : english;
}
