// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Noor Daily';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get start => 'Start reading';

  @override
  String get getStarted => 'Get started';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get loadFailed => 'This text could not be opened.';

  @override
  String get welcomeTitle => 'A little Quran and hadith, every day';

  @override
  String get welcomeBody =>
      'Three ayahs with tarjumah and tafsir, and one hadith. A few minutes a day, at your own pace.';

  @override
  String get placeTitle => 'Where would you like to begin?';

  @override
  String get placeBody => 'You read in order from here. If you miss a day, nothing is skipped.';

  @override
  String get languageLabel => 'Language';

  @override
  String get startFrom => 'Start from';

  @override
  String get timeTitle => 'When should we remind you?';

  @override
  String get timeBody => 'Choose a time when you usually have a few quiet minutes.';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get eveningNudge => 'Evening reminder';

  @override
  String get eveningNudgeBody => 'Only if you haven’t finished today';

  @override
  String get allowReminders => 'Allow notifications and start';

  @override
  String get salam => 'Assalamu Alaikum';

  @override
  String get todaysGoal => 'Today\'s goal';

  @override
  String get goalBody => '3 ayahs and 1 hadith';

  @override
  String get readLabel => 'Read';

  @override
  String readOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String get streakLabel => 'Streak';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get startReading => 'Start reading';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get readAgain => 'Read again';

  @override
  String get todaysAyahs => 'Today\'s ayahs';

  @override
  String get todaysHadith => 'Today\'s hadith';

  @override
  String ayahName(String surah, int number) {
    return '$surah · Ayah $number';
  }

  @override
  String ayah(int number) {
    return 'Ayah $number';
  }

  @override
  String get hadith => 'Hadith';

  @override
  String get done => 'Read';

  @override
  String get notDone => 'Not read yet';

  @override
  String get home => 'Home';

  @override
  String get progress => 'Progress';

  @override
  String get settings => 'Settings';

  @override
  String stepOf(int step, int total) {
    return '$step of $total';
  }

  @override
  String get tarjumah => 'Tarjumah';

  @override
  String get tafsir => 'Tafsir';

  @override
  String get translation => 'Translation';

  @override
  String get kanzulIrfan => 'Kanzul Irfan';

  @override
  String get kanzulIman => 'Kanzul Iman';

  @override
  String get jinan => 'Sirat al-Jinan';

  @override
  String get irfanNotes => 'Kanzul Irfan commentary';

  @override
  String get ibnKathir => 'Ibn Kathir (abridged)';

  @override
  String covers(String source, int from, int to) {
    return '$source on ayahs $from–$to';
  }

  @override
  String get noTafsir => 'The source has no tafsir for this ayah.';

  @override
  String get readFullTafsir => 'Read full tafsir';

  @override
  String get showLess => 'Show less';

  @override
  String get markRead => 'Mark as read';

  @override
  String get nextItem => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get save => 'Save';

  @override
  String get unsave => 'Remove from saved';

  @override
  String bukhari(String number) {
    return 'Sahih al-Bukhari $number';
  }

  @override
  String muslim(String number) {
    return 'Sahih Muslim $number';
  }

  @override
  String get completeTitle => 'Today is complete';

  @override
  String get completeBody =>
      'May Allah accept it from you. Your next ayahs will be ready tomorrow.';

  @override
  String get khatmTitle => 'You have reached the end of the Quran';

  @override
  String get khatmBody =>
      'May Allah accept it from you. From tomorrow you continue from Al-Fatihah.';

  @override
  String get backHome => 'Back to home';

  @override
  String get ayahsReadLabel => 'ayahs read';

  @override
  String ofTotal(String total) {
    return 'of $total';
  }

  @override
  String get currentStreak => 'Current streak';

  @override
  String get last30 => 'Last 30 days';

  @override
  String daysFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days finished',
      one: '1 day finished',
    );
    return '$_temp0';
  }

  @override
  String get saved => 'Saved';

  @override
  String get savedEmpty => 'Tap the bookmark while reading to keep an ayah or hadith here.';

  @override
  String get reading => 'Reading';

  @override
  String get reminders => 'Reminders';

  @override
  String get about => 'About';

  @override
  String get preferredTarjumah => 'Tarjumah shown first';

  @override
  String get arabicSize => 'Arabic text size';

  @override
  String get position => 'Place in the Quran';

  @override
  String moveNow(String place) {
    return 'You will continue from $place. Your streak and saved items stay.';
  }

  @override
  String moveTomorrow(String place) {
    return 'Today is already complete. From tomorrow you will continue from $place.';
  }

  @override
  String get chooseSurah => 'Choose a surah';

  @override
  String get searchSurah => 'Search by name or number';

  @override
  String get noSurah => 'No surah matches your search.';

  @override
  String ayahCount(int count) {
    return '$count ayahs';
  }

  @override
  String get chooseAyah => 'Choose an ayah';

  @override
  String get time => 'Time';

  @override
  String get notificationsOff => 'Notifications are turned off';

  @override
  String get notificationsOffBody =>
      'Android is blocking reminders from this app. Tap to allow them.';

  @override
  String get inexact => 'Reminders may arrive late';

  @override
  String get inexactBody => 'Tap to allow exact alarms, so that they arrive on time.';

  @override
  String get remindersReady => 'Reminders are ready';

  @override
  String get remindersReadyBody =>
      'If they still don’t arrive, turn off battery optimisation for Noor Daily in your phone’s settings.';

  @override
  String get sources => 'Sources and credits';

  @override
  String get licences => 'Open-source licences';

  @override
  String get sourcesQuran => 'Quran text';

  @override
  String get sourcesQuranBody => 'Uthmani script, from Quran.com.';

  @override
  String get sourcesTarjumahBody =>
      'Kanzul Iman by Imam Ahmad Raza Khan and Kanzul Irfan by Mufti Muhammad Qasim Attari, from the Dawat-e-Islami website, in Urdu and English.';

  @override
  String get sourcesTafsirBody =>
      'Urdu: Sirat al-Jinan by Mufti Muhammad Qasim Attari, from the Dawat-e-Islami website. English: the Kanzul Irfan commentary from the same website. Where it has no note on an ayah, the abridged Tafsir Ibn Kathir from Quran.com is shown.';

  @override
  String get sourcesHadithBody =>
      '365 hadith selected from Sahih al-Bukhari and Sahih Muslim, from the open hadith-api collection.';

  @override
  String get sourcesNote =>
      'The texts belong to their publishers. For rulings and difficult passages, please ask a scholar.';

  @override
  String get channelName => 'Daily reading';

  @override
  String get reminderTitle => 'Today\'s hadith and three ayahs';

  @override
  String get nudgeTitle => 'Today’s reading is still waiting';

  @override
  String get appLanguage => 'App language';

  @override
  String get tarjumahLanguage => 'Tarjumah language';

  @override
  String get tarjumahLanguageBody => 'Also for the hadith translation';

  @override
  String get tafsirLanguage => 'Tafsir language';

  @override
  String get listen => 'Listen';

  @override
  String get pause => 'Pause';

  @override
  String get continueListening => 'Continue listening';

  @override
  String get skipPart => 'Skip';

  @override
  String get recitation => 'Recitation';

  @override
  String noVoice(String language) {
    return 'This phone has no $language voice yet. Add it, then press play.';
  }

  @override
  String get voiceSettings => 'Voice settings';

  @override
  String get noSound => 'This could not be played. Press play to try again.';

  @override
  String get sourcesRecitation => 'Recitation';

  @override
  String get sourcesRecitationBody =>
      'Mishary Rashid Alafasy, from EveryAyah.com. The tarjumah and tafsir are read by your phone’s own voice, which leaves out Quran phrases and book references.';

  @override
  String get listeningChannel => 'Listening';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkingForUpdates => 'Checking…';

  @override
  String installedVersion(String version) {
    return 'Version $version';
  }

  @override
  String upToDate(String version) {
    return 'Version $version is the latest';
  }

  @override
  String get updateFailed => 'Could not check. Are you connected to the internet?';

  @override
  String updateAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String updateBody(int size) {
    return '$size MB, best on Wi-Fi. Your progress stays.';
  }

  @override
  String updateTap(int size) {
    return 'Tap to download it ($size MB)';
  }

  @override
  String get updateNow => 'Download update';

  @override
  String get updateLater => 'Later';
}
