import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/domain/settings.dart';

void main() {
  test('survives being written and read back', () {
    const settings = Settings(
      onboarded: true,
      language: Language.ur,
      tarjumah: Tarjumah.iman,
      tarjumahLanguage: Language.en,
      tafsirLanguage: Language.ur,
      reminder: TimeOfDayValue(5, 7),
      nudgeOn: false,
      fullScreen: true,
      arabicScale: 1.3,
    );
    expect(Settings.fromJson(settings.toJson()).toJson(), settings.toJson());
    expect(settings.toJson()['language'], 'ur');
  });

  test('missing or unknown values fall back to the defaults', () {
    final settings = Settings.fromJson(const {'language': 'xx', 'reminder': null});
    expect(settings.toJson(), const Settings().toJson());
  });

  test('the reading languages are those of the app until they are chosen', () {
    final old = Settings.fromJson(const {'language': 'ur'});
    expect(old.tarjumahLanguage, Language.ur);
    expect(old.tafsirLanguage, Language.ur);
    final mixed = old.copyWith(tafsirLanguage: Language.en);
    expect(
      (mixed.language, mixed.tarjumahLanguage, mixed.tafsirLanguage),
      (Language.ur, Language.ur, Language.en),
    );
  });
}
