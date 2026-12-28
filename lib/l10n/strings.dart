import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'strings_en.dart';
import 'strings_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings)!;
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[delegate, ...GlobalMaterialLocalizations.delegates];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ur')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Noor Daily'**
  String get appName;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get start;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'This text could not be opened.'**
  String get loadFailed;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A little Quran and hadith, every day'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Three ayahs with tarjumah and tafsir, and one hadith. A few minutes a day, at your own pace.'**
  String get welcomeBody;

  /// No description provided for @placeTitle.
  ///
  /// In en, this message translates to:
  /// **'Where would you like to begin?'**
  String get placeTitle;

  /// No description provided for @placeBody.
  ///
  /// In en, this message translates to:
  /// **'You read in order from here. If you miss a day, nothing is skipped.'**
  String get placeBody;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @startFrom.
  ///
  /// In en, this message translates to:
  /// **'Start from'**
  String get startFrom;

  /// No description provided for @timeTitle.
  ///
  /// In en, this message translates to:
  /// **'When should we remind you?'**
  String get timeTitle;

  /// No description provided for @timeBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a time when you usually have a few quiet minutes.'**
  String get timeBody;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @eveningNudge.
  ///
  /// In en, this message translates to:
  /// **'Evening reminder'**
  String get eveningNudge;

  /// No description provided for @eveningNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Only if you haven’t finished today'**
  String get eveningNudgeBody;

  /// No description provided for @allowReminders.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications and start'**
  String get allowReminders;

  /// No description provided for @salam.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum'**
  String get salam;

  /// No description provided for @todaysGoal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get todaysGoal;

  /// No description provided for @goalBody.
  ///
  /// In en, this message translates to:
  /// **'3 ayahs and 1 hadith'**
  String get goalBody;

  /// No description provided for @readLabel.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readLabel;

  /// No description provided for @readOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String readOf(int done, int total);

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streakLabel;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @startReading.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get startReading;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @readAgain.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get readAgain;

  /// No description provided for @todaysAyahs.
  ///
  /// In en, this message translates to:
  /// **'Today\'s ayahs'**
  String get todaysAyahs;

  /// No description provided for @todaysHadith.
  ///
  /// In en, this message translates to:
  /// **'Today\'s hadith'**
  String get todaysHadith;

  /// No description provided for @ayahName.
  ///
  /// In en, this message translates to:
  /// **'{surah} · Ayah {number}'**
  String ayahName(String surah, int number);

  /// No description provided for @ayah.
  ///
  /// In en, this message translates to:
  /// **'Ayah {number}'**
  String ayah(int number);

  /// No description provided for @hadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get hadith;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get done;

  /// No description provided for @notDone.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get notDone;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @tarjumah.
  ///
  /// In en, this message translates to:
  /// **'Tarjumah'**
  String get tarjumah;

  /// No description provided for @tafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get tafsir;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @kanzulIrfan.
  ///
  /// In en, this message translates to:
  /// **'Kanzul Irfan'**
  String get kanzulIrfan;

  /// No description provided for @kanzulIman.
  ///
  /// In en, this message translates to:
  /// **'Kanzul Iman'**
  String get kanzulIman;

  /// No description provided for @jinan.
  ///
  /// In en, this message translates to:
  /// **'Sirat al-Jinan'**
  String get jinan;

  /// No description provided for @irfanNotes.
  ///
  /// In en, this message translates to:
  /// **'Kanzul Irfan commentary'**
  String get irfanNotes;

  /// No description provided for @ibnKathir.
  ///
  /// In en, this message translates to:
  /// **'Ibn Kathir (abridged)'**
  String get ibnKathir;

  /// No description provided for @covers.
  ///
  /// In en, this message translates to:
  /// **'{source} on ayahs {from}–{to}'**
  String covers(String source, int from, int to);

  /// No description provided for @noTafsir.
  ///
  /// In en, this message translates to:
  /// **'The source has no tafsir for this ayah.'**
  String get noTafsir;

  /// No description provided for @readFullTafsir.
  ///
  /// In en, this message translates to:
  /// **'Read full tafsir'**
  String get readFullTafsir;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @markRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markRead;

  /// No description provided for @nextItem.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextItem;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @unsave.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get unsave;

  /// No description provided for @bukhari.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari {number}'**
  String bukhari(String number);

  /// No description provided for @muslim.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim {number}'**
  String muslim(String number);

  /// No description provided for @completeTitle.
  ///
  /// In en, this message translates to:
  /// **'Today is complete'**
  String get completeTitle;

  /// No description provided for @completeBody.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept it from you. Your next ayahs will be ready tomorrow.'**
  String get completeBody;

  /// No description provided for @khatmTitle.
  ///
  /// In en, this message translates to:
  /// **'You have reached the end of the Quran'**
  String get khatmTitle;

  /// No description provided for @khatmBody.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept it from you. From tomorrow you continue from Al-Fatihah.'**
  String get khatmBody;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @ayahsReadLabel.
  ///
  /// In en, this message translates to:
  /// **'ayahs read'**
  String get ayahsReadLabel;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String ofTotal(String total);

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @last30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30;

  /// No description provided for @daysFinished.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day finished} other{{count} days finished}}'**
  String daysFinished(int count);

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @savedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark while reading to keep an ayah or hadith here.'**
  String get savedEmpty;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @preferredTarjumah.
  ///
  /// In en, this message translates to:
  /// **'Tarjumah shown first'**
  String get preferredTarjumah;

  /// No description provided for @arabicSize.
  ///
  /// In en, this message translates to:
  /// **'Arabic text size'**
  String get arabicSize;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Place in the Quran'**
  String get position;

  /// No description provided for @moveNow.
  ///
  /// In en, this message translates to:
  /// **'You will continue from {place}. Your streak and saved items stay.'**
  String moveNow(String place);

  /// No description provided for @moveTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Today is already complete. From tomorrow you will continue from {place}.'**
  String moveTomorrow(String place);

  /// No description provided for @chooseSurah.
  ///
  /// In en, this message translates to:
  /// **'Choose a surah'**
  String get chooseSurah;

  /// No description provided for @searchSurah.
  ///
  /// In en, this message translates to:
  /// **'Search by name or number'**
  String get searchSurah;

  /// No description provided for @noSurah.
  ///
  /// In en, this message translates to:
  /// **'No surah matches your search.'**
  String get noSurah;

  /// No description provided for @ayahCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ayahs'**
  String ayahCount(int count);

  /// No description provided for @chooseAyah.
  ///
  /// In en, this message translates to:
  /// **'Choose an ayah'**
  String get chooseAyah;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @notificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off'**
  String get notificationsOff;

  /// No description provided for @notificationsOffBody.
  ///
  /// In en, this message translates to:
  /// **'Android is blocking reminders from this app. Tap to allow them.'**
  String get notificationsOffBody;

  /// No description provided for @inexact.
  ///
  /// In en, this message translates to:
  /// **'Reminders may arrive late'**
  String get inexact;

  /// No description provided for @inexactBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to allow exact alarms, so that they arrive on time.'**
  String get inexactBody;

  /// No description provided for @remindersReady.
  ///
  /// In en, this message translates to:
  /// **'Reminders are ready'**
  String get remindersReady;

  /// No description provided for @remindersReadyBody.
  ///
  /// In en, this message translates to:
  /// **'If they still don’t arrive, turn off battery optimisation for Noor Daily in your phone’s settings.'**
  String get remindersReadyBody;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources and credits'**
  String get sources;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licences;

  /// No description provided for @sourcesQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran text'**
  String get sourcesQuran;

  /// No description provided for @sourcesQuranBody.
  ///
  /// In en, this message translates to:
  /// **'Uthmani script, from Quran.com.'**
  String get sourcesQuranBody;

  /// No description provided for @sourcesTarjumahBody.
  ///
  /// In en, this message translates to:
  /// **'Kanzul Iman by Imam Ahmad Raza Khan and Kanzul Irfan by Mufti Muhammad Qasim Attari, from the Dawat-e-Islami website, in Urdu and English.'**
  String get sourcesTarjumahBody;

  /// No description provided for @sourcesTafsirBody.
  ///
  /// In en, this message translates to:
  /// **'Urdu: Sirat al-Jinan by Mufti Muhammad Qasim Attari, from the Dawat-e-Islami website. English: the Kanzul Irfan commentary from the same website. Where it has no note on an ayah, the abridged Tafsir Ibn Kathir from Quran.com is shown.'**
  String get sourcesTafsirBody;

  /// No description provided for @sourcesHadithBody.
  ///
  /// In en, this message translates to:
  /// **'365 hadith selected from Sahih al-Bukhari and Sahih Muslim, from the open hadith-api collection.'**
  String get sourcesHadithBody;

  /// No description provided for @sourcesNote.
  ///
  /// In en, this message translates to:
  /// **'The texts belong to their publishers. For rulings and difficult passages, please ask a scholar.'**
  String get sourcesNote;

  /// No description provided for @channelName.
  ///
  /// In en, this message translates to:
  /// **'Daily reading'**
  String get channelName;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s hadith and three ayahs'**
  String get reminderTitle;

  /// No description provided for @nudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s reading is still waiting'**
  String get nudgeTitle;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @tarjumahLanguage.
  ///
  /// In en, this message translates to:
  /// **'Tarjumah language'**
  String get tarjumahLanguage;

  /// No description provided for @tarjumahLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'Also for the hadith translation'**
  String get tarjumahLanguageBody;

  /// No description provided for @tafsirLanguage.
  ///
  /// In en, this message translates to:
  /// **'Tafsir language'**
  String get tafsirLanguage;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @continueListening.
  ///
  /// In en, this message translates to:
  /// **'Continue listening'**
  String get continueListening;

  /// No description provided for @skipPart.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipPart;

  /// No description provided for @recitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get recitation;

  /// No description provided for @noVoice.
  ///
  /// In en, this message translates to:
  /// **'This phone has no {language} voice yet. Add it, then press play.'**
  String noVoice(String language);

  /// No description provided for @voiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Voice settings'**
  String get voiceSettings;

  /// No description provided for @noSound.
  ///
  /// In en, this message translates to:
  /// **'This could not be played. Press play to try again.'**
  String get noSound;

  /// No description provided for @sourcesRecitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get sourcesRecitation;

  /// No description provided for @sourcesRecitationBody.
  ///
  /// In en, this message translates to:
  /// **'Mishary Rashid Alafasy, from EveryAyah.com.'**
  String get sourcesRecitationBody;

  /// No description provided for @listeningChannel.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get listeningChannel;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @checkingForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checkingForUpdates;

  /// No description provided for @installedVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String installedVersion(String version);

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is the latest'**
  String upToDate(String version);

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check. Are you connected to the internet?'**
  String get updateFailed;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String updateAvailable(String version);

  /// No description provided for @updateBody.
  ///
  /// In en, this message translates to:
  /// **'{size} MB, best on Wi-Fi. Your progress stays.'**
  String updateBody(int size);

  /// No description provided for @updateTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to download it ({size} MB)'**
  String updateTap(int size);

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Download update'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @notDownloaded.
  ///
  /// In en, this message translates to:
  /// **'This recording could not be downloaded. Is there internet? Then press play again.'**
  String get notDownloaded;

  /// No description provided for @gettingRecording.
  ///
  /// In en, this message translates to:
  /// **'Downloading the recording…'**
  String get gettingRecording;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'Urdu voice'**
  String get voice;

  /// No description provided for @voiceBody.
  ///
  /// In en, this message translates to:
  /// **'Real people read the Urdu tarjumah and tafsir, instead of the phone’s own voice. The recordings are from Dawat-e-Islami.'**
  String get voiceBody;

  /// No description provided for @voiceOffer.
  ///
  /// In en, this message translates to:
  /// **'Listen in a real voice'**
  String get voiceOffer;

  /// No description provided for @voiceOfferBody.
  ///
  /// In en, this message translates to:
  /// **'People read the Urdu tarjumah and tafsir. Download it for your next 30 ayahs ({size}). New ones follow as you read.'**
  String voiceOfferBody(String size);

  /// No description provided for @voiceDownload.
  ///
  /// In en, this message translates to:
  /// **'Download the voice'**
  String get voiceDownload;

  /// No description provided for @voiceLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get voiceLater;

  /// No description provided for @voiceNext.
  ///
  /// In en, this message translates to:
  /// **'My next 30 ayahs'**
  String get voiceNext;

  /// No description provided for @voiceNextBody.
  ///
  /// In en, this message translates to:
  /// **'Always ready, even without internet'**
  String get voiceNextBody;

  /// No description provided for @voiceSurahs.
  ///
  /// In en, this message translates to:
  /// **'Whole surahs'**
  String get voiceSurahs;

  /// No description provided for @voiceSurahsBody.
  ///
  /// In en, this message translates to:
  /// **'To listen without internet. Best on Wi-Fi.'**
  String get voiceSurahsBody;

  /// No description provided for @voiceUnused.
  ///
  /// In en, this message translates to:
  /// **'Your tarjumah and tafsir are both set to English. Choose Urdu for one of them in the settings to use this voice.'**
  String get voiceUnused;

  /// No description provided for @voiceReady.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get voiceReady;

  /// No description provided for @voiceWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get voiceWaiting;

  /// No description provided for @voiceProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String voiceProgress(String done, String total);

  /// No description provided for @voiceFailed.
  ///
  /// In en, this message translates to:
  /// **'The download stopped. Is there internet, and enough space? What was downloaded is kept.'**
  String get voiceFailed;

  /// No description provided for @voiceDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get voiceDelete;

  /// No description provided for @voiceDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloads'**
  String get voiceDeleteAll;

  /// No description provided for @voiceDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete the recordings of {name}?'**
  String voiceDeleteAsk(String name);

  /// No description provided for @voiceDeleteAllAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloaded recordings?'**
  String get voiceDeleteAllAsk;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @megabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String megabytes(String size);

  /// No description provided for @voiceNone.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded yet'**
  String get voiceNone;

  /// No description provided for @sourcesVoiceBody.
  ///
  /// In en, this message translates to:
  /// **'Urdu: the recordings of Kanzul Irfan, Kanzul Iman and Sirat al-Jinan on the Dawat-e-Islami website. English: your phone’s own voice, which leaves out Quran phrases and book references.'**
  String get sourcesVoiceBody;

  /// No description provided for @sourcesVoice.
  ///
  /// In en, this message translates to:
  /// **'Tarjumah and tafsir read aloud'**
  String get sourcesVoice;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading version {version}'**
  String updateDownloading(String version);

  /// No description provided for @updatePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {size} MB. Keep the app open.'**
  String updatePercent(int percent, int size);

  /// No description provided for @updateStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get updateStop;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is ready'**
  String updateReady(String version);

  /// No description provided for @updateReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Install, then confirm. The first time, Android asks you to allow Noor Daily to install apps.'**
  String get updateReadyBody;

  /// No description provided for @updateInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get updateInstall;

  /// No description provided for @updateBroken.
  ///
  /// In en, this message translates to:
  /// **'The download stopped. Are you connected to the internet? It goes on where it ended.'**
  String get updateBroken;

  /// No description provided for @updateContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue download'**
  String get updateContinue;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get lightMode;

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreen;

  /// No description provided for @fullScreenBody.
  ///
  /// In en, this message translates to:
  /// **'Hides your phone\'s navigation bar. Swipe up from the bottom to see it for a moment.'**
  String get fullScreenBody;
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return StringsEn();
    case 'ur':
      return StringsUr();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
