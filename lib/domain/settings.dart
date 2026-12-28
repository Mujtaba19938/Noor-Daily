enum Language { en, ur }

enum Tarjumah { irfan, iman }

/// An hour and minute on the clock, in any time zone.
class TimeOfDayValue {
  const new(this.hour, this.minute);

  final int hour;
  final int minute;

  DateTime on(DateTime date) => DateTime(date.year, date.month, date.day, hour, minute);
}

class Settings {
  const new({
    this.onboarded = false,
    this.language = Language.en,
    this.dark = true,
    this.fullScreen = false,
    this.tarjumah = Tarjumah.irfan,
    this.reminderOn = true,
    this.reminder = const TimeOfDayValue(8, 0),
    this.nudgeOn = true,
    this.nudge = const TimeOfDayValue(21, 0),
    this.arabicScale = 1,
    this.keepVoice,
    Language? tarjumahLanguage,
    Language? tafsirLanguage,
  }) : tarjumahLanguage = tarjumahLanguage ?? language,
       tafsirLanguage = tafsirLanguage ?? language;

  factory fromJson(Map<String, Object?> json) {
    const fallback = Settings();
    TimeOfDayValue time(String key, TimeOfDayValue otherwise) => switch (json[key]) {
      final int minutes => TimeOfDayValue(minutes ~/ 60, minutes % 60),
      _ => otherwise,
    };
    bool flag(String key, {required bool otherwise}) => json[key] as bool? ?? otherwise;
    return Settings(
      onboarded: flag('onboarded', otherwise: fallback.onboarded),
      language: Language.values.asNameMap()[json['language']] ?? fallback.language,
      dark: flag('dark', otherwise: fallback.dark),
      fullScreen: flag('fullScreen', otherwise: fallback.fullScreen),
      // Absent in version 1.0.0, where they followed the language of the app.
      tarjumahLanguage: Language.values.asNameMap()[json['tarjumahLanguage']],
      tafsirLanguage: Language.values.asNameMap()[json['tafsirLanguage']],
      tarjumah: Tarjumah.values.asNameMap()[json['tarjumah']] ?? fallback.tarjumah,
      reminderOn: flag('reminderOn', otherwise: fallback.reminderOn),
      reminder: time('reminder', fallback.reminder),
      nudgeOn: flag('nudgeOn', otherwise: fallback.nudgeOn),
      nudge: time('nudge', fallback.nudge),
      arabicScale: (json['arabicScale'] as num?)?.toDouble() ?? fallback.arabicScale,
      keepVoice: json['keepVoice'] as bool?,
    );
  }

  final bool onboarded;

  /// The language of the app itself.
  final Language language;

  /// The dark mode, or else the light one.
  final bool dark;

  /// Hides the navigation bar of the phone.
  final bool fullScreen;

  /// Of the tarjumahs, and of the translation of a hadith.
  final Language tarjumahLanguage;
  final Language tafsirLanguage;
  final Tarjumah tarjumah;
  final bool reminderOn;
  final TimeOfDayValue reminder;

  /// The evening reminder, sent only while the day's set is unfinished.
  final bool nudgeOn;
  final TimeOfDayValue nudge;
  final double arabicScale;

  /// Whether the Urdu recordings of the next ayahs are downloaded in advance;
  /// null until the reader has decided.
  final bool? keepVoice;

  /// Whether anything is read aloud in Urdu.
  bool get listensInUrdu => tarjumahLanguage == Language.ur || tafsirLanguage == Language.ur;

  Map<String, Object?> toJson() => {
    'onboarded': onboarded,
    'language': language.name,
    'dark': dark,
    'fullScreen': fullScreen,
    'tarjumahLanguage': tarjumahLanguage.name,
    'tafsirLanguage': tafsirLanguage.name,
    'tarjumah': tarjumah.name,
    'reminderOn': reminderOn,
    'reminder': reminder.hour * 60 + reminder.minute,
    'nudgeOn': nudgeOn,
    'nudge': nudge.hour * 60 + nudge.minute,
    'arabicScale': arabicScale,
    'keepVoice': keepVoice,
  };

  Settings copyWith({
    bool? onboarded,
    Language? language,
    bool? dark,
    bool? fullScreen,
    Language? tarjumahLanguage,
    Language? tafsirLanguage,
    Tarjumah? tarjumah,
    bool? reminderOn,
    TimeOfDayValue? reminder,
    bool? nudgeOn,
    TimeOfDayValue? nudge,
    double? arabicScale,
    bool? keepVoice,
  }) => Settings(
    onboarded: onboarded ?? this.onboarded,
    language: language ?? this.language,
    dark: dark ?? this.dark,
    fullScreen: fullScreen ?? this.fullScreen,
    tarjumahLanguage: tarjumahLanguage ?? this.tarjumahLanguage,
    tafsirLanguage: tafsirLanguage ?? this.tafsirLanguage,
    tarjumah: tarjumah ?? this.tarjumah,
    reminderOn: reminderOn ?? this.reminderOn,
    reminder: reminder ?? this.reminder,
    nudgeOn: nudgeOn ?? this.nudgeOn,
    nudge: nudge ?? this.nudge,
    arabicScale: arabicScale ?? this.arabicScale,
    keepVoice: keepVoice ?? this.keepVoice,
  );
}
