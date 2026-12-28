import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';

const _limit = 300;

const _prophet =
    '(?:رسول اللہ|نبی کریم|نبی اکرم|رسول کریم|نبی|حضور|آپ) *(?:صلی اللہ علیہ وسلم|ﷺ) *نے';
final _prophetSaid = RegExp('$_prophet *(?:ارشاد *)?فرمایا');
final _prophetDid = RegExp(_prophet);

/// The opening of [hadith] for a notification.
///
/// The Urdu texts begin with the chain of narrators, which would fill the
/// notification, so there it starts where the Prophet ﷺ is first quoted.
String reminderText(Hadith hadith, Language language) {
  var text = hadith.textIn(language).trim();
  if (language == Language.ur) {
    final start = (_prophetSaid.firstMatch(text) ?? _prophetDid.firstMatch(text))?.start ?? 0;
    if (start > 0) text = '… ${text.substring(start)}';
  }
  if (text.length <= _limit) return text;
  return '${text.substring(0, text.lastIndexOf(' ', _limit))} …';
}
