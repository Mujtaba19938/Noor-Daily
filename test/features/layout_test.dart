import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/services/reminder_gateway.dart';

import '../support/app.dart';
import '../support/fake_content.dart';
import '../support/fake_updates.dart';

/// Visits every screen. An overflow or a layout error fails the test.
void main() {
  setUpAll(() async {
    for (final (family, file) in [
      ('Urbanist', 'Urbanist'),
      ('Amiri', 'Amiri'),
      ('AmiriQuran', 'AmiriQuran'),
      ('NotoNastaliqUrdu', 'NotoNastaliqUrdu'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });

  for (final language in Language.values) {
    for (final (name, size, scale) in [
      ('a usual phone', const Size(393, 852), 1.0),
      ('a small phone with the largest text', const Size(320, 568), 2.0),
      ('a tablet', const Size(800, 1280), 1.0),
    ]) {
      testWidgets('every screen fits $name in ${language.name}', (tester) async {
        final strings = lookupStrings(Locale(language.name));
        final phone = TestPhone(tester);
        phone.reminders.state = ReminderAccess.inexact;
        phone.updates.newest = FakeUpdates.sample;
        await phone.start(
          // The texts in the other language must fit too.
          settings: Settings(
            language: language,
            tafsirLanguage: Language.values[1 - language.index],
          ),
          progress: Progress.startingAt(ayah: 7).toggleSaved('q7').toggleSaved('h1'),
          size: size,
          textScale: scale,
        );

        Future<void> scrollThrough() async {
          for (var i = 0; i < 12; i++) {
            await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
            await tester.pumpAndSettle();
          }
        }

        await phone.tapText(strings.getStarted);
        await scrollThrough();
        await phone.tapText(strings.next);
        await scrollThrough();
        await phone.tapText(strings.allowReminders);
        await phone.tapTooltip(strings.lightMode);
        phone.now = phone.now.add(const Duration(hours: 1));
        await phone.resume();
        await phone.scrollTo(find.text(strings.updateNow));
        await tester.tap(find.text(strings.updateNow));
        await tester.pump();
        expect(find.text(strings.updateStop), findsOneWidget);
        phone.updates.breakOff();
        await tester.pumpAndSettle();
        await tester.tap(find.text(strings.updateContinue));
        await tester.pump();
        phone.updates.finish();
        await tester.pumpAndSettle();
        expect(find.text(strings.updateInstall), findsOneWidget);
        phone.recordings.offline = true;
        await phone.scrollTo(find.text(strings.voiceDownload));
        await phone.tapText(strings.voiceDownload);
        expect(find.text(strings.voiceFailed), findsOneWidget);
        await scrollThrough();
        phone.recordings.offline = false;
        await phone.tap(
          find.byTooltip('${strings.download}: ${FakeContent.index.surahs[1].nameIn(language)}'),
        );
        phone.recordings.offline = true;
        await scrollThrough();
        await phone.tapTooltip(strings.back);
        await scrollThrough();
        await phone.tapTab(strings.progress);
        await scrollThrough();
        await phone.tapTab(strings.settings);
        await scrollThrough();
        await phone.tapText(strings.sources);
        await scrollThrough();
        await phone.tapTooltip(strings.back);
        // It lies above the end of the page.
        await tester.scrollUntilVisible(
          find.text(strings.position),
          -150,
          scrollable: find.byType(Scrollable).first,
        );
        await phone.tapText(strings.position);
        await phone.tap(find.text(FakeContent.index.surahs.first.nameIn(language)));
        expect(find.text(strings.chooseAyah), findsOneWidget);
        await phone.tap(find.descendant(of: find.byType(GridView), matching: find.text('3')));
        await phone.tapTab(strings.home);
        // The message about the new place goes away by itself.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await phone.scrollTo(find.text(strings.startReading));
        await phone.tapText(strings.startReading);
        phone.narrator.voices.clear();
        await phone.tapTooltip(strings.listen);
        phone.narrator.finish();
        await tester.pumpAndSettle();
        // One is recorded, the other is read by the phone.
        expect(
          find.text(language == Language.ur ? strings.notDownloaded : strings.voiceSettings),
          findsOneWidget,
        );
        for (var i = 0; i < 4; i++) {
          await phone.tapText(strings.markRead);
        }
        expect(find.text(strings.completeTitle), findsOneWidget);
        await scrollThrough();
        expect(phone.store.readProgress().completedOn(Day.of(phone.now)), isTrue);
      });
    }

    for (final dark in [true, false]) {
      testWidgets(
        'buttons are labelled and large enough in ${language.name}, ${dark ? 'dark' : 'light'}',
        (tester) async {
          final handle = tester.ensureSemantics();
          final phone = TestPhone(tester);
          await phone.start(
            settings: Settings(onboarded: true, language: language, dark: dark),
          );
          final strings = lookupStrings(Locale(language.name));
          for (final page in [strings.home, strings.progress, strings.settings]) {
            await phone.tapTab(page);
            await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
            await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
            // Both languages share their colours. The check samples pixels, and
            // can't tell thin Nastaliq strokes from the gradient behind them.
            if (language == Language.en) {
              await expectLater(tester, meetsGuideline(textContrastGuideline));
            }
          }
          await phone.scrollTo(find.text(strings.voice));
          await phone.tapText(strings.voice);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await phone.tapTooltip(strings.back);
          await phone.tapTab(strings.home);
          await phone.tapText(strings.startReading);
          await phone.tapTooltip(strings.listen);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );
    }
  }
}
