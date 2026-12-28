import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/domain/speech.dart';

void main() {
  String en(String text) => spokenParts(text, Language.en).join(' ');
  String ur(String text) => spokenParts(text, Language.ur).join(' ');

  test('leaves out footnote numbers and verse references', () {
    expect(en('Him;[1] He lives. (2:255) He sustains.'), 'Him; He lives. He sustains.');
  });

  test('says the honorifics that English texts write in Arabic', () {
    expect(en('The Prophet (ﷺ) said'), 'The Prophet, peace and blessings be upon him, said');
    expect(
      en('His Messenger صَلَّى اللهُ عَلَيْهِ وَاٰلِهٖ وَسَلَّم knows'),
      'His Messenger, peace and blessings be upon him, knows',
    );
    expect(en('Mūsā عَلَيْهِ السَّلَام.'), 'Mūsā, peace be upon him.');
  });

  test('leaves other Arabic out of the English voice', () {
    expect(en('Allah said (قُلْ هُوَ) Say: He is'), 'Allah said Say: He is');
  });

  test('leaves Quran phrases and book references out of the Urdu voice', () {
    expect(
      ur('{⸨وَ قَالُوْا⸩: اور کفار نے کہا۔} یہ اعتراض ہے۔( خازن، القدر، تحت الآیۃ:۳، ۴ / ۳۹۷)'),
      'اور کفار نے کہا۔ یہ اعتراض ہے۔',
    );
  });

  test('keeps an Urdu explanation in brackets', () {
    expect(ur('کچھ(ہماری راہ میں ) خرچ کرتے ہیں۔'), 'کچھ (ہماری راہ میں) خرچ کرتے ہیں۔');
  });

  test('splits long texts at sentences, and very long sentences at spaces', () {
    final parts = spokenParts('One sentence is here. ' * 60, Language.en);
    expect(parts.length, greaterThan(3));
    expect(parts, everyElement(endsWith('here.')));
    final long = spokenParts('word ' * 300, Language.en);
    expect(long.map((p) => p.length), everyElement(lessThanOrEqualTo(maxSpokenPart)));
    expect(long.join(' '), ('word ' * 300).trim());
  });

  test('has nothing to say for a text of only Arabic', () {
    expect(spokenParts('⸨قُلْ⸩', Language.ur), isEmpty);
    expect(spokenParts('(قُلْ)', Language.en), isEmpty);
  });
}
