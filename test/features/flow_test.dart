import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/domain/day.dart';
import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/l10n/strings.dart';
import 'package:noor_daily/services/reminder_gateway.dart';

import '../support/app.dart';
import '../support/fake_updates.dart';

void main() {
  Future<void> readAll(TestPhone phone) async {
    for (var i = 0; i < 4; i++) {
      await phone.tapText('Mark as read');
    }
  }

  testWidgets('from first start to a finished day and the next one', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(settings: const Settings());
    await phone.tapText('Get started');
    await phone.tapText('Next');
    expect(phone.reminders.asked, 0);
    await phone.tapText('Allow notifications and start');
    expect(phone.reminders.asked, 1);
    expect(phone.reminders.settingsOffered, isFalse);
    expect(find.text("Today's goal"), findsOneWidget);
    expect(phone.reminders.reminders, hasLength(60));

    await phone.tapText('Start reading');
    await readAll(phone);
    expect(find.text('Today is complete'), findsOneWidget);
    expect(find.text('Streak: 1 day'), findsOneWidget);
    await phone.tapText('Back to home');
    expect(find.text('4 of 4'), findsOneWidget);

    phone.now = DateTime(2027, 1, 6, 7);
    await phone.resume();
    expect(find.text('0 of 4'), findsOneWidget);
    expect(find.text('Surah 1 · Ayah 4'), findsOneWidget);
  });

  testWidgets('finishing the day silences today, including the evening', (tester) async {
    final phone = TestPhone(tester);
    await phone.start();
    bool today(WaitingReminder r) => r.at.day == 5 && r.at.month == 1;
    expect(phone.reminders.reminders.values.where(today), hasLength(2));
    expect(phone.reminders.reminders.values.first.body, startsWith('English hadith 0.'));

    await phone.tapText('Start reading');
    await readAll(phone);
    expect(phone.reminders.reminders.values.where(today), isEmpty);
    expect(phone.reminders.reminders.values.first.body, startsWith('English hadith 1.'));
  });

  testWidgets('a partly read day survives a restart', (tester) async {
    final phone = TestPhone(tester);
    await phone.start();
    await phone.tapText('Start reading');
    await phone.tapText('Mark as read');
    await phone.open();
    expect(find.text('1 of 4'), findsOneWidget);
    await phone.tapText('Continue reading');
    expect(find.text('Surah 1 · Ayah 2'), findsOneWidget);
  });

  testWidgets('a tap on a reminder opens the first unread item', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(progress: Progress.startingAt(ayah: 0).markRead(0, const Day(20)));
    await phone.tapTab('Settings');
    phone.reminders.tapController.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Mark as read'), findsOneWidget);
    expect(find.text('Surah 1 · Ayah 2'), findsOneWidget);
  });

  testWidgets('a reminder that starts the app opens the reading', (tester) async {
    final phone = TestPhone(tester);
    phone.reminders.launchedByTap = true;
    await phone.start();
    expect(find.text('Mark as read'), findsOneWidget);
  });

  testWidgets('switches between the tarjumahs and opens the full tafsir', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(size: const Size(393, 1600));
    await phone.tapText('Start reading');
    expect(find.textContaining('Irfan 1:1', findRichText: true), findsOneWidget);
    await phone.tapText('Kanzul Iman');
    expect(find.textContaining('Iman 1:1', findRichText: true), findsOneWidget);
    expect(find.text('Ibn Kathir (abridged) on ayahs 1–2'), findsOneWidget);
    expect(find.textContaining('tafsir end', findRichText: true), findsNothing);
    await phone.tapText('Read full tafsir');
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.textContaining('tafsir end', findRichText: true), findsOneWidget);
  });

  testWidgets('a set that enters the next surah shows its name', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(progress: Progress.startingAt(ayah: 6).markRead(0, const Day(20)));
    await phone.tapText('Continue reading');
    expect(find.text('Surah 2'), findsOneWidget);
    expect(find.text('Meaning 2'), findsOneWidget);
  });

  testWidgets('says so at the end of the Quran', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(progress: Progress.startingAt(ayah: Progress.ayahTotal - 3));
    await phone.tapText('Start reading');
    await readAll(phone);
    expect(find.text('You have reached the end of the Quran'), findsOneWidget);
  });

  testWidgets('a saved ayah is listed and can be opened', (tester) async {
    final phone = TestPhone(tester);
    await phone.start();
    await phone.tapText('Start reading');
    await phone.tapTooltip('Save');
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
    await phone.tapTooltip('Back');
    await phone.tapTab('Progress');
    await phone.scrollTo(find.text('Surah 1 · Ayah 1'));
    await phone.tapText('Surah 1 · Ayah 1');
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
    await phone.tapText('Listen');
    expect(phone.narrator.heard, ['1:1']);
  });

  testWidgets('changes the place in the Quran', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(size: const Size(393, 1600));
    await phone.tapTab('Settings');
    await phone.tapText('Place in the Quran');
    await tester.enterText(find.byType(TextField), 'surah2');
    await tester.pumpAndSettle();
    expect(find.text('Surah 1'), findsNothing);
    await phone.tapText('Surah 2');
    await phone.tapText('5');
    expect(find.textContaining('You will continue from Surah 2 · Ayah 5'), findsOneWidget);
    expect(phone.store.readProgress().ayahs.first, 7 + 4);
  });

  testWidgets('switching to Urdu turns the app and the reminders', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(size: const Size(393, 2100));
    await phone.tapTab('Settings');
    await phone.tap(find.text('اردو').last);
    // The heading of the page and the title in the bottom bar.
    expect(find.text('ترتیبات'), findsNWidgets(2));
    expect(Directionality.of(tester.element(find.text('ترتیبات').first)), TextDirection.rtl);
    expect(phone.reminders.reminders.values.first.title, isNot(contains('hadith')));
  });

  testWidgets("the bottom bar stays clear of the phone's own buttons", (tester) async {
    final phone = TestPhone(tester);
    await phone.start(navigationBar: 48);
    await phone.tapTab('Settings');
    final bar = tester.getRect(find.widgetWithText(InkWell, 'Home').last);
    expect(bar.bottom, lessThanOrEqualTo(852 - 48 - 12));

    // The end of the page can be read above it.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Sources and credits')).bottom, lessThan(bar.top - 20));
  });

  testWidgets('the tarjumah and the tafsir can each have their own language', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(size: const Size(393, 1900));
    await phone.tapTab('Settings');
    // The rows in order: tarjumah, tafsir, app.
    await phone.tap(find.text('اردو').first);
    expect(phone.store.readSettings().tarjumahLanguage, Language.ur);
    expect(phone.store.readSettings().tafsirLanguage, Language.en);
    expect(phone.reminders.reminders.values.first.body, startsWith('اردو حدیث'));
    expect(find.text('Settings'), findsWidgets);

    await phone.tapTab('Home');
    expect(find.text('عرفان 1:1'), findsOneWidget);
    await phone.tapText('Start reading');
    final tarjumah = find.textContaining('عرفان 1:1', findRichText: true);
    expect(Directionality.of(tester.element(tarjumah)), TextDirection.rtl);
    expect(find.text('Ibn Kathir (abridged) on ayahs 1–2'), findsOneWidget);

    await phone.tapTooltip('Back');
    await phone.tapTab('Settings');
    await phone.tap(find.text('اردو').at(1));
    await phone.tapTab('Home');
    await phone.tapText('Start reading');
    expect(find.text('Sirat al-Jinan on ayahs 1–2'), findsOneWidget);
  });

  testWidgets('the first language chosen applies to everything', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(settings: const Settings());
    await phone.tapText('Get started');
    await phone.tapText('اردو');
    final settings = phone.store.readSettings();
    expect((settings.tarjumahLanguage, settings.tafsirLanguage), (Language.ur, Language.ur));
  });

  testWidgets('the play button reads an ayah, with the chosen tarjumah', (tester) async {
    final phone = TestPhone(tester);
    await phone.start();
    await phone.tapText('Start reading');
    await phone.tapText('Kanzul Iman');
    await phone.tapTooltip('Listen');
    expect(find.text('Recitation'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
    phone.narrator.finish();
    await tester.pumpAndSettle();
    expect(phone.narrator.heard, ['1:1', 'en: Iman 1:1']);
    await phone.tapText('Skip');
    expect(phone.narrator.heard.last, startsWith('en: tafsir start'));
    await phone.tapTooltip('Pause');
    expect(find.byTooltip('Continue listening'), findsOneWidget);
    expect(phone.narrator.isSounding, isFalse);
  });

  testWidgets('going to the next ayah or leaving stops the sound', (tester) async {
    final phone = TestPhone(tester);
    await phone.start();
    await phone.tapText('Start reading');
    await phone.tapTooltip('Listen');
    await phone.tapText('Mark as read');
    expect(phone.narrator.isSounding, isFalse);
    expect(find.byTooltip('Listen'), findsOneWidget);
    await phone.tapTooltip('Listen');
    expect(phone.narrator.heard, ['1:1', '1:2']);
    await phone.tapTooltip('Back');
    expect(phone.narrator.isSounding, isFalse);
    expect(phone.narrator.nowPlaying, isNull);
  });

  testWidgets('a missing voice is explained and leads to its settings', (tester) async {
    final phone = TestPhone(tester);
    phone.narrator.voices.clear();
    await phone.start();
    await phone.tapText('Start reading');
    await phone.tapTooltip('Listen');
    phone.narrator.finish();
    await tester.pumpAndSettle();
    expect(find.textContaining('no English voice'), findsOneWidget);
    await phone.tapText('Voice settings');
    expect(phone.narrator.openedSettings, 1);
  });

  testWidgets('the Urdu voice is downloaded from the home page', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(settings: const Settings(onboarded: true, tafsirLanguage: Language.ur));
    await phone.tapText('Download the voice');
    expect(phone.recordings.files, hasLength(30));
    expect(find.textContaining('Downloaded · '), findsWidgets);
    await phone.tapTooltip('Back');
    expect(find.text('Download the voice'), findsNothing);
    // Finishing the day's ayahs brings the next ones.
    phone.now = phone.now.add(const Duration(days: 1));
    await phone.tapText('Start reading');
    for (var i = 0; i < 4; i++) {
      await phone.tapText('Mark as read');
    }
    phone.now = phone.now.add(const Duration(days: 1));
    await phone.resume();
    expect(phone.recordings.files.length, greaterThan(30));
  });

  testWidgets('the Urdu voice can wait, and is not offered for English', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(settings: const Settings(onboarded: true, language: Language.ur));
    final strings = lookupStrings(const Locale('ur'));
    await phone.tapText(strings.voiceLater);
    expect(find.text(strings.voiceDownload), findsNothing);
    expect(phone.recordings.fetched, isEmpty);
    expect(phone.store.readSettings().keepVoice, isFalse);

    final english = TestPhone(tester);
    await english.start();
    expect(find.text('Download the voice'), findsNothing);
  });

  testWidgets('a whole surah can be downloaded and deleted', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(settings: const Settings(onboarded: true, tarjumahLanguage: Language.ur));
    await phone.tapTab('Settings');
    await phone.scrollTo(find.text('Urdu voice'));
    await phone.tapText('Urdu voice');
    await phone.tapTooltip('Download: Surah 1');
    expect(phone.recordings.files, hasLength(7));
    await phone.tapTooltip('Delete: Surah 1');
    await phone.tapText('Cancel');
    expect(phone.recordings.files, hasLength(7));
    await phone.tapTooltip('Delete: Surah 1');
    await phone.tapText('Delete');
    expect(phone.recordings.files, isEmpty);
  });

  testWidgets('offers a newer version when the app is opened', (tester) async {
    final phone = TestPhone(tester);
    phone.updates.newest = FakeUpdates.sample;
    await phone.start();
    expect(find.text('Version 1.3.0 is available'), findsOneWidget);
    await phone.tapText('Later');
    expect(find.text('Version 1.3.0 is available'), findsNothing);

    await phone.resume();
    expect(phone.updates.checks, 1);
    phone.now = phone.now.add(const Duration(hours: 7));
    await phone.resume();
    expect(phone.updates.checks, 2);
    // Put off once, it doesn't come back until there is another version.
    expect(find.text('Version 1.3.0 is available'), findsNothing);
  });

  testWidgets('settings check for a new version on request', (tester) async {
    final phone = TestPhone(tester);
    phone.updates.offline = true;
    await phone.start(size: const Size(393, 2000));
    await phone.tapTab('Settings');
    // The check at the start failed quietly.
    expect(find.text('Version 1.2.0'), findsOneWidget);
    await phone.tapText('Check for updates');
    expect(find.textContaining('Could not check'), findsOneWidget);
    phone.updates.offline = false;
    await phone.tapText('Check for updates');
    expect(find.text('Version 1.2.0 is the latest'), findsOneWidget);
    phone.updates.newest = FakeUpdates.sample;
    await phone.tapText('Check for updates');
    await phone.tapText('Version 1.3.0 is available');
    expect(phone.updates.downloads, ['1.3.0']);
    phone.updates.progress(0.5);
    await tester.pump();
    expect(find.textContaining('50%'), findsOneWidget);
    phone.updates.finish();
    await tester.pumpAndSettle();
    await phone.tapText('Version 1.3.0 is ready');
    expect(phone.updates.installed, ['1.3.0', '1.3.0']);
  });

  testWidgets('an update is downloaded and installed inside the app', (tester) async {
    final phone = TestPhone(tester);
    phone.updates.newest = FakeUpdates.sample;
    await phone.start();
    await phone.tapText('Download update');
    phone.updates.progress(0.256);
    await tester.pump();
    expect(find.textContaining('25%'), findsOneWidget);

    // Coming back to the app must not start another check.
    phone.now = phone.now.add(const Duration(hours: 7));
    await phone.resume();
    expect(phone.updates.checks, 1);

    phone.updates.breakOff();
    await tester.pumpAndSettle();
    expect(find.textContaining('The download stopped'), findsOneWidget);
    await phone.tapText('Continue download');
    await phone.tapText('Stop');
    // Stopped on purpose, so there is nothing to explain.
    expect(find.textContaining('The download stopped'), findsNothing);
    await phone.tapText('Download update');
    expect(phone.updates.downloads, hasLength(3));

    phone.updates.finish();
    await tester.pumpAndSettle();
    expect(phone.updates.installed, ['1.3.0']);
    // For whoever closed Android's question.
    await phone.tapText('Install');
    expect(phone.updates.installed, hasLength(2));
  });

  testWidgets('does not check before the first start is finished', (tester) async {
    final phone = TestPhone(tester);
    await phone.start(settings: const Settings());
    expect(phone.updates.checks, 0);
  });

  testWidgets('turning reminders off removes them', (tester) async {
    final phone = TestPhone(tester);
    await phone.start();
    await phone.tapTab('Settings');
    await phone.tapText('Daily reminder');
    expect(phone.reminders.reminders, isEmpty);
    expect(find.text('Evening reminder'), findsNothing);
  });

  testWidgets('blocked notifications are shown and can be allowed', (tester) async {
    final phone = TestPhone(tester);
    phone.reminders.state = ReminderAccess.blocked;
    await phone.start();
    await phone.tapTab('Settings');
    await phone.tapText('Notifications are turned off');
    expect(phone.reminders.settingsOffered, isTrue);
    expect(find.text('Reminders are ready'), findsOneWidget);
  });

  testWidgets('a text that cannot be opened can be tried again', (tester) async {
    final phone = TestPhone(tester);
    phone.content.broken = true;
    await phone.start();
    await phone.tapText('Start reading');
    expect(find.text('This text could not be opened.'), findsOneWidget);
    phone.content.broken = false;
    await phone.tapText('Try again');
    expect(find.textContaining('Irfan 1:1', findRichText: true), findsOneWidget);
  });
}
