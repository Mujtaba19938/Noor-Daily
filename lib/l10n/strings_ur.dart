// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class StringsUr extends Strings {
  StringsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'نور ڈیلی';

  @override
  String get back => 'واپس';

  @override
  String get next => 'آگے';

  @override
  String get start => 'پڑھنا شروع کریں';

  @override
  String get getStarted => 'شروع کریں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get loadFailed => 'یہ متن نہیں کھل سکا۔';

  @override
  String get welcomeTitle => 'روزانہ تھوڑا سا قرآن اور حدیث';

  @override
  String get welcomeBody =>
      'ترجمہ و تفسیر کے ساتھ تین آیات اور ایک حدیث۔ روز کے چند منٹ، اپنی رفتار سے۔';

  @override
  String get placeTitle => 'آپ کہاں سے شروع کرنا چاہیں گے؟';

  @override
  String get placeBody => 'یہاں سے ترتیب وار پڑھیں گے۔ کوئی دن رہ جائے تو کچھ نہیں چھوٹتا۔';

  @override
  String get languageLabel => 'زبان';

  @override
  String get startFrom => 'آغاز';

  @override
  String get timeTitle => 'آپ کو کس وقت یاد دلائیں؟';

  @override
  String get timeBody => 'ایسا وقت چنیں جب آپ کو چند منٹ سکون کے ملتے ہوں۔';

  @override
  String get dailyReminder => 'روزانہ یاد دہانی';

  @override
  String get eveningNudge => 'شام کی یاد دہانی';

  @override
  String get eveningNudgeBody => 'صرف اگر آج کا مطالعہ مکمل نہ ہوا ہو';

  @override
  String get allowReminders => 'اطلاعات کی اجازت دیں اور شروع کریں';

  @override
  String get salam => 'السلام علیکم';

  @override
  String get todaysGoal => 'آج کا ہدف';

  @override
  String get goalBody => '3 آیات اور 1 حدیث';

  @override
  String get readLabel => 'پڑھ لیا';

  @override
  String readOf(int done, int total) {
    return '$total میں سے $done';
  }

  @override
  String get streakLabel => 'تسلسل';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count دن');
    return '$_temp0';
  }

  @override
  String get startReading => 'پڑھنا شروع کریں';

  @override
  String get continueReading => 'مطالعہ جاری رکھیں';

  @override
  String get readAgain => 'دوبارہ پڑھیں';

  @override
  String get todaysAyahs => 'آج کی آیات';

  @override
  String get todaysHadith => 'آج کی حدیث';

  @override
  String ayahName(String surah, int number) {
    return '$surah · آیت $number';
  }

  @override
  String ayah(int number) {
    return 'آیت $number';
  }

  @override
  String get hadith => 'حدیث';

  @override
  String get done => 'پڑھ لیا';

  @override
  String get notDone => 'ابھی نہیں پڑھا';

  @override
  String get home => 'ہوم';

  @override
  String get progress => 'پیش رفت';

  @override
  String get settings => 'ترتیبات';

  @override
  String stepOf(int step, int total) {
    return '$total میں سے $step';
  }

  @override
  String get tarjumah => 'ترجمہ';

  @override
  String get tafsir => 'تفسیر';

  @override
  String get translation => 'ترجمہ';

  @override
  String get kanzulIrfan => 'کنزالعرفان';

  @override
  String get kanzulIman => 'کنزالایمان';

  @override
  String get jinan => 'صراط الجنان';

  @override
  String get irfanNotes => 'کنزالعرفان حواشی';

  @override
  String get ibnKathir => 'ابن کثیر (مختصر)';

  @override
  String covers(String source, int from, int to) {
    return '$source، آیات $from تا $to';
  }

  @override
  String get noTafsir => 'ماخذ میں اس آیت کی تفسیر موجود نہیں۔';

  @override
  String get readFullTafsir => 'مکمل تفسیر پڑھیں';

  @override
  String get showLess => 'کم دکھائیں';

  @override
  String get markRead => 'پڑھ لیا';

  @override
  String get nextItem => 'آگے';

  @override
  String get finish => 'مکمل کریں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get unsave => 'محفوظ شدہ سے ہٹائیں';

  @override
  String bukhari(String number) {
    return 'صحیح بخاری $number';
  }

  @override
  String muslim(String number) {
    return 'صحیح مسلم $number';
  }

  @override
  String get completeTitle => 'آج کا مطالعہ مکمل ہوا';

  @override
  String get completeBody => 'اللہ تعالیٰ قبول فرمائے۔ اگلی آیات کل تیار ہوں گی۔';

  @override
  String get khatmTitle => 'آپ قرآن پاک کے اختتام تک پہنچ گئے';

  @override
  String get khatmBody => 'اللہ تعالیٰ قبول فرمائے۔ کل سے سورۃ الفاتحہ سے آگے جاری رہے گا۔';

  @override
  String get backHome => 'ہوم پر واپس';

  @override
  String get ayahsReadLabel => 'آیات پڑھیں';

  @override
  String ofTotal(String total) {
    return '$total میں سے';
  }

  @override
  String get currentStreak => 'موجودہ تسلسل';

  @override
  String get last30 => 'پچھلے 30 دن';

  @override
  String daysFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count دن مکمل');
    return '$_temp0';
  }

  @override
  String get saved => 'محفوظ شدہ';

  @override
  String get savedEmpty => 'پڑھتے ہوئے بُک مارک دبائیں تو آیت یا حدیث یہاں محفوظ ہو جائے گی۔';

  @override
  String get reading => 'مطالعہ';

  @override
  String get reminders => 'یاد دہانیاں';

  @override
  String get about => 'تعارف';

  @override
  String get preferredTarjumah => 'پہلے دکھایا جانے والا ترجمہ';

  @override
  String get arabicSize => 'عربی متن کا سائز';

  @override
  String get position => 'قرآن میں مقام';

  @override
  String moveNow(String place) {
    return 'آپ $place سے جاری رکھیں گے۔ تسلسل اور محفوظ شدہ چیزیں برقرار رہیں گی۔';
  }

  @override
  String moveTomorrow(String place) {
    return 'آج کا مطالعہ مکمل ہو چکا ہے۔ کل سے آپ $place سے جاری رکھیں گے۔';
  }

  @override
  String get chooseSurah => 'سورت منتخب کریں';

  @override
  String get searchSurah => 'نام یا نمبر سے تلاش کریں';

  @override
  String get noSurah => 'اس تلاش سے کوئی سورت نہیں ملی۔';

  @override
  String ayahCount(int count) {
    return '$count آیات';
  }

  @override
  String get chooseAyah => 'آیت منتخب کریں';

  @override
  String get time => 'وقت';

  @override
  String get notificationsOff => 'اطلاعات بند ہیں';

  @override
  String get notificationsOffBody =>
      'اینڈرائیڈ اس ایپ کی یاد دہانیاں روک رہا ہے۔ اجازت دینے کے لیے دبائیں۔';

  @override
  String get inexact => 'یاد دہانی دیر سے آ سکتی ہے';

  @override
  String get inexactBody => 'وقت پر یاد دہانی کے لیے الارم کی اجازت دینے کو دبائیں۔';

  @override
  String get remindersReady => 'یاد دہانیاں تیار ہیں';

  @override
  String get remindersReadyBody =>
      'پھر بھی نہ آئیں تو فون کی ترتیبات میں نور ڈیلی کے لیے بیٹری آپٹیمائزیشن بند کر دیں۔';

  @override
  String get sources => 'ماخذ اور اعترافات';

  @override
  String get licences => 'اوپن سورس لائسنس';

  @override
  String get sourcesQuran => 'قرآنی متن';

  @override
  String get sourcesQuranBody => 'رسمِ عثمانی، Quran.com سے۔';

  @override
  String get sourcesTarjumahBody =>
      'کنزالایمان از امام احمد رضا خان اور کنزالعرفان از مفتی محمد قاسم عطاری، دعوتِ اسلامی کی ویب سائٹ سے، اردو اور انگریزی میں۔';

  @override
  String get sourcesTafsirBody =>
      'اردو: صراط الجنان از مفتی محمد قاسم عطاری، دعوتِ اسلامی کی ویب سائٹ سے۔ انگریزی: اسی ویب سائٹ سے کنزالعرفان کے حواشی۔ جہاں کسی آیت پر حاشیہ نہ ہو، وہاں Quran.com سے تفسیر ابن کثیر (مختصر) دکھائی جاتی ہے۔';

  @override
  String get sourcesHadithBody =>
      'صحیح بخاری اور صحیح مسلم سے 365 منتخب احادیث، hadith-api کے کھلے مجموعے سے۔';

  @override
  String get sourcesNote =>
      'متون کے حقوق ان کے ناشرین کے پاس ہیں۔ مسائل اور مشکل مقامات کے لیے کسی عالم سے رجوع کریں۔';

  @override
  String get channelName => 'روزانہ مطالعہ';

  @override
  String get reminderTitle => 'آج کی حدیث اور تین آیات';

  @override
  String get nudgeTitle => 'آج کا مطالعہ ابھی باقی ہے';

  @override
  String get appLanguage => 'ایپ کی زبان';

  @override
  String get tarjumahLanguage => 'ترجمہ کی زبان';

  @override
  String get tarjumahLanguageBody => 'حدیث کا ترجمہ بھی اسی زبان میں';

  @override
  String get tafsirLanguage => 'تفسیر کی زبان';

  @override
  String get listen => 'سنیں';

  @override
  String get pause => 'روکیں';

  @override
  String get continueListening => 'سننا جاری رکھیں';

  @override
  String get skipPart => 'آگے بڑھیں';

  @override
  String get recitation => 'تلاوت';

  @override
  String noVoice(String language) {
    return 'اس فون میں ابھی $language آواز نہیں ہے۔ اسے شامل کریں، پھر چلائیں۔';
  }

  @override
  String get voiceSettings => 'آواز کی ترتیبات';

  @override
  String get noSound => 'یہ چلایا نہیں جا سکا۔ دوبارہ کوشش کے لیے چلائیں۔';

  @override
  String get sourcesRecitation => 'تلاوت';

  @override
  String get sourcesRecitationBody => 'مشاری راشد العفاسی، EveryAyah.com سے۔';

  @override
  String get listeningChannel => 'سننا';

  @override
  String get checkForUpdates => 'اپ ڈیٹ چیک کریں';

  @override
  String get checkingForUpdates => 'چیک ہو رہا ہے…';

  @override
  String installedVersion(String version) {
    return 'ورژن $version';
  }

  @override
  String upToDate(String version) {
    return 'ورژن $version تازہ ترین ہے';
  }

  @override
  String get updateFailed => 'چیک نہیں ہو سکا۔ کیا انٹرنیٹ چل رہا ہے؟';

  @override
  String updateAvailable(String version) {
    return 'ورژن $version دستیاب ہے';
  }

  @override
  String updateBody(int size) {
    return '$size MB، وائی فائی بہتر ہے۔ آپ کی پیش رفت محفوظ رہے گی۔';
  }

  @override
  String updateTap(int size) {
    return 'ڈاؤن لوڈ کے لیے دبائیں ($size MB)';
  }

  @override
  String get updateNow => 'اپ ڈیٹ ڈاؤن لوڈ کریں';

  @override
  String get updateLater => 'بعد میں';

  @override
  String get notDownloaded =>
      'یہ ریکارڈنگ ڈاؤن لوڈ نہیں ہو سکی۔ کیا انٹرنیٹ چل رہا ہے؟ پھر دوبارہ چلائیں۔';

  @override
  String get gettingRecording => 'ریکارڈنگ ڈاؤن لوڈ ہو رہی ہے…';

  @override
  String get voice => 'اردو آواز';

  @override
  String get voiceBody =>
      'اردو ترجمہ اور تفسیر فون کی اپنی آواز کے بجائے حقیقی لوگ پڑھتے ہیں۔ ریکارڈنگز دعوتِ اسلامی کی ہیں۔';

  @override
  String get voiceOffer => 'حقیقی آواز میں سنیں';

  @override
  String voiceOfferBody(String size) {
    return 'اردو ترجمہ اور تفسیر حقیقی لوگوں کی آواز میں۔ اپنی اگلی 30 آیات کے لیے ڈاؤن لوڈ کریں ($size)۔ پڑھنے کے ساتھ ساتھ نئی آتی رہیں گی۔';
  }

  @override
  String get voiceDownload => 'آواز ڈاؤن لوڈ کریں';

  @override
  String get voiceLater => 'ابھی نہیں';

  @override
  String get voiceNext => 'میری اگلی 30 آیات';

  @override
  String get voiceNextBody => 'ہمیشہ تیار، انٹرنیٹ کے بغیر بھی';

  @override
  String get voiceSurahs => 'مکمل سورتیں';

  @override
  String get voiceSurahsBody => 'انٹرنیٹ کے بغیر سننے کے لیے۔ وائی فائی بہتر ہے۔';

  @override
  String get voiceUnused =>
      'آپ کا ترجمہ اور تفسیر دونوں انگریزی میں ہیں۔ یہ آواز سننے کے لیے ترتیبات میں کسی ایک کو اردو کریں۔';

  @override
  String get voiceReady => 'ڈاؤن لوڈ ہو چکی';

  @override
  String get voiceWaiting => 'انتظار میں';

  @override
  String voiceProgress(String done, String total) {
    return '$total میں سے $done';
  }

  @override
  String get voiceFailed =>
      'ڈاؤن لوڈ رک گیا۔ کیا انٹرنیٹ چل رہا ہے اور جگہ کافی ہے؟ جو ڈاؤن لوڈ ہو چکا وہ محفوظ ہے۔';

  @override
  String get voiceDelete => 'حذف کریں';

  @override
  String get voiceDeleteAll => 'تمام ڈاؤن لوڈ حذف کریں';

  @override
  String voiceDeleteAsk(String name) {
    return '$name کی ریکارڈنگز حذف کریں؟';
  }

  @override
  String get voiceDeleteAllAsk => 'تمام ڈاؤن لوڈ کی ہوئی ریکارڈنگز حذف کریں؟';

  @override
  String get download => 'ڈاؤن لوڈ کریں';

  @override
  String megabytes(String size) {
    return '$size MB';
  }

  @override
  String get voiceNone => 'ابھی ڈاؤن لوڈ نہیں ہوئی';

  @override
  String get sourcesVoiceBody =>
      'اردو: کنزالعرفان، کنزالایمان اور صراط الجنان کی ریکارڈنگز، دعوتِ اسلامی کی ویب سائٹ سے۔ انگریزی: آپ کے فون کی اپنی آواز، جو قرآنی الفاظ اور کتابوں کے حوالے چھوڑ دیتی ہے۔';

  @override
  String get sourcesVoice => 'ترجمہ اور تفسیر کی آواز';

  @override
  String updateDownloading(String version) {
    return 'ورژن $version ڈاؤن لوڈ ہو رہا ہے';
  }

  @override
  String updatePercent(int percent, int size) {
    return '$size MB میں سے $percent%۔ ایپ کھلی رکھیں۔';
  }

  @override
  String get updateStop => 'روکیں';

  @override
  String updateReady(String version) {
    return 'ورژن $version تیار ہے';
  }

  @override
  String get updateReadyBody =>
      'انسٹال دبائیں، پھر تصدیق کریں۔ پہلی بار اینڈرائیڈ نور ڈیلی کو ایپس انسٹال کرنے کی اجازت مانگے گا۔';

  @override
  String get updateInstall => 'انسٹال کریں';

  @override
  String get updateBroken => 'ڈاؤن لوڈ رک گیا۔ کیا انٹرنیٹ چل رہا ہے؟ یہ وہیں سے جاری رہے گا۔';

  @override
  String get updateContinue => 'ڈاؤن لوڈ جاری رکھیں';

  @override
  String get appearance => 'ظاہری شکل';

  @override
  String get dark => 'ڈارک';

  @override
  String get light => 'لائٹ';

  @override
  String get darkMode => 'ڈارک موڈ';

  @override
  String get lightMode => 'لائٹ موڈ';

  @override
  String get fullScreen => 'فل اسکرین';

  @override
  String get fullScreenBody =>
      'فون کی نیویگیشن بار چھپاتا ہے۔ اسے تھوڑی دیر دیکھنے کے لیے نیچے سے اوپر سوائپ کریں۔';
}
