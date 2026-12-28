import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/features/reading/rich_texts.dart';
import 'package:noor_daily/theme/app_theme.dart';

void main() {
  setUpAll(() async {
    await (FontLoader(
      AppFonts.quran,
    )..addFont(rootBundle.load('assets/fonts/AmiriQuran.ttf'))).load();
  });

  /// How far the ink of [text] reaches above the line it stands on, in letter sizes.
  Future<double> height(String text) async {
    const size = 100.0;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontFamily: AppFonts.quran, fontSize: size, color: Colors.black),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), const Offset(100, 100));
    final width = painter.width.ceil() + 200;
    final image = await recorder.endRecording().toImage(width, painter.height.ceil() + 200);
    final pixels = (await image.toByteData())!;
    final line = 100 + painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    for (var i = 3; i < pixels.lengthInBytes; i += 4) {
      if (pixels.getUint8(i) > 100) return (line - (i ~/ 4 ~/ width)) / size;
    }
    return 0;
  }

  testWidgets('pause marks stand close to their word', (tester) async {
    await tester.runAsync(() async {
      for (final mark in ['ۖ', 'ۗ', 'ۘ', 'ۙ', 'ۚ', 'ۛ', 'ۜ']) {
        // The line above begins at 1.6.
        expect(await height('مَا $mark مَا'), lessThan(1.5), reason: mark);
        expect(await height('مَا $mark مَا'), greaterThan(1.1), reason: mark);
      }
      // Higher where a tall vowel mark is in the way.
      expect(await height('عَدُوٌّ ۖ وَلَكُمْ'), greaterThan(await height('مَا ۖ وَلَكُمْ')));
    });
  });

  testWidgets('no line of the Quran begins with a pause mark', (tester) async {
    final pause = RegExp('[\u06D6-\u06DC]');
    var lines = 0;
    for (final surah in [2, 5, 18, 36]) {
      final ayahs = jsonDecode(File('assets/content/quran/$surah.json').readAsStringSync()) as List;
      for (final ayah in ayahs.cast<Map<String, Object?>>().take(110)) {
        final text = ayah['ar']! as String;
        if (!pause.hasMatch(text)) continue;
        await tester.pumpWidget(
          Theme(
            data: appTheme(Language.en, Brightness.dark),
            child: Center(child: SizedBox(width: 353, child: QuranText(text, scale: 1))),
          ),
        );
        final shown = tester.renderObject<RenderParagraph>(find.byType(RichText));
        final plain = shown.text.toPlainText();
        for (final mark in pause.allMatches(plain)) {
          // From the end of the word before it.
          final boxes = shown.getBoxesForSelection(
            TextSelection(baseOffset: mark.start - 3, extentOffset: mark.end),
          );
          lines++;
          expect({for (final box in boxes) box.top.round()}, hasLength(1), reason: '$surah: $text');
        }
      }
    }
    expect(lines, greaterThan(200));
  });
}
