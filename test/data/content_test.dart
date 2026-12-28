import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/data/content.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';

/// Checks the texts that ship in the app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final content = Content(rootBundle);

  test('positions follow the order of the Quran', () async {
    final index = await content.surahs();
    expect(index.surahs, hasLength(114));
    expect(index.surahs.last.start + index.surahs.last.ayahs, Progress.ayahTotal);
    final first = index.at(0);
    expect((first.surah.id, first.number), (1, 1));
    final boundary = index.at(7);
    expect((boundary.surah.id, boundary.number), (2, 1));
    final last = index.at(Progress.ayahTotal - 1);
    expect((last.surah.id, last.number), (114, 6));
    expect(index.at(300).position, 300);
  });

  test('every ayah has its Arabic text and four tarjumahs', () async {
    final index = await content.surahs();
    for (final surah in index.surahs) {
      for (var n = 1; n <= surah.ayahs; n++) {
        final ayah = await content.ayah(AyahRef(surah, n));
        expect(ayah.arabic, isNotEmpty, reason: '${surah.id}:$n');
        expect(ayah.tarjumahs.values, everyElement(isNotEmpty), reason: '${surah.id}:$n');
      }
    }
  });

  test('every ayah has a tafsir in both languages that covers it', () async {
    final index = await content.surahs();
    for (final surah in index.surahs) {
      for (final language in Language.values) {
        for (var n = 1; n <= surah.ayahs; n++) {
          final tafsir = await content.tafsir(AyahRef(surah, n), language);
          final reason = '${surah.id}:$n ${language.name}';
          expect(tafsir, isNotNull, reason: reason);
          expect(tafsir!.blocks, isNotEmpty, reason: reason);
          expect(n, inInclusiveRange(tafsir.from, tafsir.to), reason: reason);
          expect(tafsir.source == TafsirSource.jinan, language == Language.ur, reason: reason);
        }
      }
    }
  });

  test('there are 365 different hadith in three languages', () async {
    final hadiths = await content.hadiths();
    expect(hadiths, hasLength(Progress.hadithTotal));
    expect(hadiths.map((h) => (h.collection, h.number)).toSet(), hasLength(365));
    for (final h in hadiths) {
      expect([h.arabic, h.english, h.urdu], everyElement(isNotEmpty));
    }
  });
}
