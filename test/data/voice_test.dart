// Until the Voice workflow has finished and voice_ur.json is in the app.
@Skip('voice_ur.json is still being made')
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/data/content.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/domain/voice.dart';

/// Checks the list of recordings that ships in the app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final content = Content(rootBundle);

  test('the Urdu tarjumahs are recorded, but for a few of Kanzul Iman', () async {
    final voice = await content.voice();
    final index = await content.surahs();
    final missing = {for (final tarjumah in Tarjumah.values) tarjumah: 0};
    for (var position = 0; position < Progress.ayahTotal; position++) {
      for (final tarjumah in Tarjumah.values) {
        final clip = voice.tarjumah(index.at(position), tarjumah);
        if (clip == null) {
          missing[tarjumah] = missing[tarjumah]! + 1;
        } else {
          expect(clip.bytes, inInclusiveRange(5000, 8000000), reason: clip.file);
        }
      }
    }
    expect(missing, {Tarjumah.irfan: 0, Tarjumah.iman: 65});
  });

  test('the tafsir passages are the ones on the page, in order', () async {
    final voice = await content.voice();
    var missing = 0;
    for (final surah in (await content.surahs()).surahs) {
      Clip? last;
      for (var n = 1; n <= surah.ayahs; n++) {
        final place = AyahRef(surah, n);
        final tafsir = (await content.tafsir(place, Language.ur))!;
        final clips = voice.tafsir(place);
        if (clips.isEmpty) missing++;
        for (final clip in clips) {
          final reason = '${surah.id}:$n';
          expect(clip.file, contains('${tafsir.from}'.padLeft(3, '0')), reason: reason);
          final range = clip.range!;
          expect(range.last, lessThan(range.total), reason: reason);
          expect(range.last, greaterThan(range.first), reason: reason);
          if (last != null && last.file != clip.file && last.url == clip.url) {
            expect(range.first, greaterThan(last.range!.last), reason: reason);
          }
          last = clip;
        }
      }
    }
    // ignore: avoid_print
    print('$missing ayahs without a recorded tafsir');
    expect(missing, lessThan(60));
  });
}
