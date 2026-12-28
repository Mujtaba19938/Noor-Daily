import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/services/reminder_text.dart';

void main() {
  Hadith hadith({String english = '', String urdu = ''}) => Hadith(
    collection: HadithCollection.bukhari,
    number: '1',
    arabic: '',
    english: english,
    urdu: urdu,
  );

  test('a short hadith is shown whole', () {
    expect(
      reminderText(hadith(english: 'Religion is sincerity.'), Language.en),
      'Religion is sincerity.',
    );
  });

  test('a long hadith is cut at a word, and says so', () {
    final text = reminderText(hadith(english: 'word ' * 200), Language.en);
    expect(text.length, lessThanOrEqualTo(302));
    expect(text, endsWith('word …'));
  });

  test('Urdu starts at the words of the Prophet, not at the narrators', () {
    const urdu =
        'ہم سے قتیبہ نے بیان کیا، انہوں نے کہا ہم سے جریر نے، '
        'ان سے ابوہریرہ رضی اللہ عنہ نے کہ رسول اللہ صلی اللہ علیہ وسلم نے فرمایا، بھوکے کو کھلاؤ۔';
    expect(
      reminderText(hadith(urdu: urdu), Language.ur),
      '… رسول اللہ صلی اللہ علیہ وسلم نے فرمایا، بھوکے کو کھلاؤ۔',
    );
  });

  test('Urdu without that phrase is shown from the start', () {
    expect(reminderText(hadith(urdu: 'عائشہ نے بتایا'), Language.ur), 'عائشہ نے بتایا');
  });
}
