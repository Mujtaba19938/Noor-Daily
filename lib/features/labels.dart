import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/l10n/strings.dart';

extension Labels on Strings {
  Language get language => localeName == 'ur' ? Language.ur : Language.en;

  String place(AyahRef ref) => ayahName(ref.surah.nameIn(language), ref.number);

  String reference(Hadith hadith) => switch (hadith.collection) {
    HadithCollection.bukhari => bukhari(hadith.number),
    HadithCollection.muslim => muslim(hadith.number),
  };

  String tarjumahName(Tarjumah tarjumah) => switch (tarjumah) {
    Tarjumah.irfan => kanzulIrfan,
    Tarjumah.iman => kanzulIman,
  };

  String sourceOf(Tafsir tafsir) {
    final source = switch (tafsir.source) {
      TafsirSource.jinan => jinan,
      TafsirSource.irfan => irfanNotes,
      TafsirSource.ibnKathir => ibnKathir,
    };
    return tafsir.from == tafsir.to ? source : covers(source, tafsir.from, tafsir.to);
  }
}
