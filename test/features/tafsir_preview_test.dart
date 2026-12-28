import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/features/reading/tafsir_preview.dart';

void main() {
  Block paragraph(String text) => (kind: BlockKind.paragraph, text: text);

  test('a short tafsir needs no preview', () {
    expect(previewOf([paragraph('short'), paragraph('note')]), isNull);
  });

  test('a long paragraph is cut at a word', () {
    final preview = previewOf([paragraph('word ' * 300)])!;
    expect(preview.single.text, endsWith('word …'));
    expect(preview.single.text.length, lessThan(430));
  });

  test('later blocks are left out', () {
    final preview = previewOf([paragraph('a' * 300), paragraph('b ' * 200), paragraph('c')])!;
    expect(preview, hasLength(2));
    expect(preview.last.text, endsWith('…'));
  });

  test('an Arabic quotation is never cut in the middle', () {
    final text = '${'word ' * 80}\u2E28${'ا ' * 60}\u2E29 end ${'word ' * 80}';
    final preview = previewOf([paragraph(text)])!.single.text;
    expect('\u2E28'.allMatches(preview).length, '\u2E29'.allMatches(preview).length);
  });

  test('a preview does not end with a lone heading', () {
    final preview = previewOf([
      paragraph('a ' * 208),
      (kind: BlockKind.heading, text: 'Title'),
      paragraph('b ' * 300),
    ])!;
    expect(preview.last.kind, BlockKind.paragraph);
  });

  test('a cut that leaves only a quotation mark is dropped', () {
    final preview = previewOf([
      paragraph('word ' * 40),
      paragraph('’’\u2E28${'ا ' * 200}\u2E29 end'),
    ])!;
    expect(preview, hasLength(1));
  });
}
