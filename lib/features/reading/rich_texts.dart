import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/theme/app_theme.dart';

/// Marks that the content script puts around Arabic inside Urdu text.
const _arabicStart = '\u2E28';
const _arabicEnd = '\u2E29';
final _special = RegExp('$_arabicStart([^$_arabicEnd]*)$_arabicEnd|\\[(\\d+)\\]');

/// Styles the Arabic quotations and the footnote numbers within [text].
TextSpan richSpan(String text, TextStyle style, AppColors colors) {
  final spans = <InlineSpan>[];
  var end = 0;
  for (final match in _special.allMatches(text)) {
    if (match.start > end) spans.add(TextSpan(text: text.substring(end, match.start)));
    final arabic = match.group(1);
    spans.add(
      arabic != null
          ? TextSpan(
              text: arabic,
              style: TextStyle(
                fontFamily: AppFonts.arabic,
                color: colors.accent,
                fontSize: style.fontSize! * 1.18,
              ),
            )
          : TextSpan(
              text: '[${match.group(2)}]',
              style: TextStyle(color: colors.gold, fontSize: style.fontSize! * 0.78),
            ),
    );
    end = match.end;
  }
  if (end < text.length) spans.add(TextSpan(text: text.substring(end)));
  return TextSpan(style: style, children: spans);
}

/// The Quran text, with the ayah number in its ornament.
class QuranText extends StatelessWidget {
  const new(this.text, {required this.scale, this.number, super.key});

  final String text;
  final int? number;
  final double scale;

  @override
  Widget build(BuildContext context) => Text(
    [
      text.replaceAllMapped(_pause, (mark) => '\u00A0${mark[1]}'),
      if (number != null) '\u06DD${_arabicDigits(number!)}',
    ].join(' '),
    textDirection: TextDirection.rtl,
    textAlign: TextAlign.center,
    locale: const Locale('ar'),
    style: TextStyle(
      fontFamily: AppFonts.quran,
      fontFamilyFallback: const [AppFonts.arabic],
      fontSize: 29 * scale,
      height: 2.15,
      color: context.colors.text,
    ),
  );

  /// Kept on the line of the word before it.
  static final _pause = RegExp(' ([\u06D6-\u06DC])');

  static String _arabicDigits(int number) =>
      String.fromCharCodes('$number'.codeUnits.map((digit) => digit - 0x30 + 0x660));
}

/// Arabic that isn't Quran text, such as a hadith.
class ArabicText extends StatelessWidget {
  const new(this.text, {this.scale = 1, this.size = 24, super.key});

  final String text;
  final double scale;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textDirection: TextDirection.rtl,
    locale: const Locale('ar'),
    style: TextStyle(
      fontFamily: AppFonts.arabic,
      fontSize: size * scale,
      height: 1.95,
      color: context.colors.text,
    ),
  );
}

/// One paragraph, heading or Arabic quotation of a tafsir.
class TafsirBlock extends StatelessWidget {
  const new(this.block, {super.key});

  final Block block;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: switch (block.kind) {
      BlockKind.heading => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text.rich(
          richSpan(
            block.text,
            context.text.titleMedium!.copyWith(color: context.colors.gold),
            context.colors,
          ),
        ),
      ),
      BlockKind.arabic => SizedBox(width: double.infinity, child: ArabicText(block.text, size: 21)),
      BlockKind.paragraph => Text.rich(
        richSpan(
          block.text,
          context.text.bodyLarge!.copyWith(color: context.colors.textBody),
          context.colors,
        ),
      ),
    },
  );
}
