import 'package:noor_daily/domain/settings.dart';

/// The longest text given to the phone's voice at once. Pausing continues from
/// the start of the current part, so they are kept short.
const maxSpokenPart = 320;

const _usualPart = 220;

final _marks = RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');
final _arabicRun = RegExp(
  '[\u0600-\u06FF\uFB50-\uFDFF\uFE70-\uFEFC]+(?:[ \u060C]+'
  '[\u0600-\u06FF\uFB50-\uFDFF\uFE70-\uFEFC]+)*',
);
final _brackets = RegExp(r'\((?:[^()]|\([^()]*\))*\)');
final _digit = RegExp('[0-9۰-۹٠-٩]');
final _footnote = RegExp(r'\[\d+\]');

/// [text] as the phone's voice should say it, in short parts.
///
/// Quran phrases are left out, because only a reciter should recite them. So
/// are footnote numbers and book references.
List<String> spokenParts(String text, Language language) {
  final spoken = switch (language) {
    Language.en => _english(text),
    Language.ur => _urdu(text),
  };
  return _split(_tidy(spoken));
}

String _english(String text) => text
    .replaceAll(_footnote, ' ')
    .replaceAllMapped(_brackets, (match) {
      final inside = match[0]!.substring(1, match[0]!.length - 1);
      if (RegExp(r'^[\d\s:,;–-]+$').hasMatch(inside)) return ' ';
      // "(ﷺ)" is said without its brackets.
      return _arabicRun.stringMatch(inside)?.length == inside.trim().length ? inside : match[0]!;
    })
    .replaceAllMapped(_arabicRun, (match) => _honorific(match[0]!))
    .replaceAll(RegExp('[˹˺⸨⸩{}«»ʿʾꜤ`]'), '');

/// What to say for Arabic within English: a known honorific, or nothing.
String _honorific(String arabic) {
  final plain = arabic
      .replaceAll(_marks, '')
      .replaceAll(RegExp('[ىی]'), 'ي')
      .replaceAll(RegExp('[ھہ]'), 'ه')
      .replaceAll('ٱ', 'ا');
  final said = switch (plain) {
    _ when plain.contains('ﷺ') || plain.contains('صلي الله') => 'peace and blessings be upon him',
    _ when plain.contains('عليهم السلام') => 'peace be upon them',
    _ when plain.contains('عليهما السلام') => 'peace be upon them both',
    _ when plain.contains('عليها السلام') => 'peace be upon her',
    _ when plain.contains('عليه السلام') => 'peace be upon him',
    _ when plain.contains('رضي الله عنهما') => 'may Allah be pleased with them both',
    _ when plain.contains('رضي الله عنها') => 'may Allah be pleased with her',
    _ when RegExp('رضي الله عنه[من]').hasMatch(plain) => 'may Allah be pleased with them',
    _ when plain.contains('رضي الله عنه') => 'may Allah be pleased with him',
    _ when plain.contains('رحمة الله عليه') => 'may Allah have mercy on him',
    _ when plain.contains('رحمهم الله') => 'may Allah have mercy on them',
    _ => null,
  };
  return said == null ? ' ' : ', $said, ';
}

String _urdu(String text) => text
    .replaceAll(RegExp('⸨[^⸩]*⸩'), ' ')
    .replaceAll(_footnote, ' ')
    .replaceAllMapped(_brackets, (match) {
      final inside = match[0]!;
      final reference =
          inside.contains(_digit) &&
          (inside.contains(RegExp('[،:/]|ص')) || !inside.contains(RegExp('[آ-ے]')));
      return reference ? ' ' : ' $inside ';
    })
    .replaceAll('ﷺ', ' صلی اللہ علیہ وسلم ')
    .replaceAll(RegExp("[{}«»’‘“”\"']"), ' ');

String _tidy(String text) => text
    .replaceAll(RegExp(r'\(\s*[\s,،.:;]*\)|"\s*"|“\s*”|‘\s*’'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAllMapped(RegExp(r'\s+([,،.:;؛!?؟۔)])'), (match) => match[1]!)
    .replaceAll('( ', '(')
    // Two marks in a row are left where something between them was taken out.
    .replaceAllMapped(RegExp('[,،:]+([.۔!?؟;:,،])'), (match) => match[1]!)
    .replaceFirst(RegExp(r'^[\s,،.:;؛۔]+'), '')
    .replaceAllMapped(RegExp('([۔.!?؟]) ?[:،,]'), (match) => match[1]!)
    .replaceFirst(RegExp(r'[\s,،]+$'), '');

final _sentenceEnd = RegExp(r'(?<=[.!?؟۔])(?<!i\.e\.|e\.g\.) ');
final _said = RegExp(r'[\p{L}\p{N}]', unicode: true);

List<String> _split(String text) {
  final parts = <String>[];
  var part = '';
  void add(String piece) {
    if (part.isNotEmpty && part.length + piece.length >= _usualPart) {
      parts.add(part);
      part = '';
    }
    part = part.isEmpty ? piece : '$part $piece';
  }

  for (var sentence in text.split(_sentenceEnd)) {
    while (sentence.length > maxSpokenPart) {
      // Rather at a comma than in the middle of a phrase.
      final comma = sentence.lastIndexOf(RegExp('[,،;؛:] '), maxSpokenPart - 1);
      final space = sentence.lastIndexOf(' ', maxSpokenPart - 1);
      final cut = comma > _usualPart ~/ 2 ? comma + 1 : (space > 0 ? space : maxSpokenPart);
      add(sentence.substring(0, cut));
      sentence = sentence.substring(cut).trimLeft();
    }
    add(sentence);
  }
  if (part.isNotEmpty) parts.add(part);
  return parts.where((part) => part.contains(_said)).toList();
}
