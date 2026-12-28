import 'package:noor_daily/data/models.dart';

const _limit = 420;

/// The start of a tafsir, or null if it is short enough to show whole.
List<Block>? previewOf(List<Block> blocks) {
  final total = blocks.fold(0, (sum, block) => sum + block.text.length);
  if (total <= _limit * 1.3) return null;

  final preview = <Block>[];
  var room = _limit;
  for (final block in blocks) {
    if (block.text.length > room) {
      final text = _cut(block.text, room);
      if (text.length > 60) preview.add((kind: block.kind, text: text));
      break;
    }
    preview.add(block);
    room -= block.text.length;
  }
  while (preview.length > 1 && preview.last.kind == BlockKind.heading) {
    preview.removeLast();
  }
  return preview;
}

String _cut(String text, int limit) {
  final space = text.lastIndexOf(' ', limit);
  var cut = text.substring(0, space > 0 ? space : limit);
  // Leave out an Arabic quotation that would be cut in the middle.
  final open = cut.lastIndexOf('\u2E28');
  if (open > cut.lastIndexOf('\u2E29')) cut = cut.substring(0, open).trimRight();
  return '$cut …';
}
