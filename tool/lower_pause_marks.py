"""Lets the pause marks of the Quran font stand close to their word:

    pip install fonttools uharfbuzz
    python3 tool/lower_pause_marks.py AmiriQuran-original.ttf assets/fonts/AmiriQuran.ttf

The font draws them so high that they reach into the line above. In this text
they stand between two words, where there is room below. No letter is redrawn:
only positioning rules are added, which lower a mark after a space. Where the
last letter before it carries tall vowel marks, it is lowered less. The rules
are worked out from every pause mark in assets/content/quran.
"""
import collections
import json
import pathlib
import sys

import uharfbuzz as hb
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.pens.basePen import BasePen
from fontTools.ttLib import TTFont

MARKS = [f'uni06D{c}' for c in '6789ABC']
SPACES = {'space', 'uni00A0'}
# In thousandths of the letter size. The mark also moves towards the next word,
# away from the vowel marks before it.
ASIDE = 120
STEPS = [340, 280, 220, 160, 100, 0]
CLEAR = 45
COLUMN = 12

source, target = sys.argv[1:]
font = TTFont(source)
order = font.getGlyphOrder()
glyphs = font.getGlyphSet()
shaper = hb.Font(hb.Face(hb.Blob.from_file_path(source)))


class Outline(BasePen):
    """Collects points along the edge of a glyph."""

    def __init__(self):
        super().__init__(glyphs)
        self.points = []

    def _moveTo(self, p):
        self.start = self.at = p

    def _lineTo(self, p):
        a, n = self.at, int(abs(p[0] - self.at[0]) // COLUMN) + 1
        self.points += [(a[0] + (p[0] - a[0]) * i / n, a[1] + (p[1] - a[1]) * i / n) for i in range(n + 1)]
        self.at = p

    def _qCurveToOne(self, b, c):
        a = self.at
        for t in (0.25, 0.5, 0.75, 1):
            self._lineTo(tuple((1 - t) ** 2 * a[i] + 2 * t * (1 - t) * b[i] + t * t * c[i] for i in (0, 1)))

    def _closePath(self):
        self._lineTo(self.start)


outlines = {}


def outline(name):
    if name not in outlines:
        pen = Outline()
        glyphs[name].draw(pen)
        outlines[name] = pen.points
    return outlines[name]


def shape(text):
    buffer = hb.Buffer()
    buffer.add_str(text)
    buffer.guess_segment_properties()
    hb.shape(shaper, buffer)
    placed, x = [], 0
    for info, at in zip(buffer.glyph_infos, buffer.glyph_positions):
        placed.append((order[info.codepoint], x + at.x_offset, at.y_offset))
        x += at.x_advance
    return placed


def room(placed, index):
    """The free height under a mark, once it has moved aside."""
    name, x, y = placed[index]
    low = {}
    for px, py in outline(name):
        column = int((px + x - ASIDE) // COLUMN)
        low[column] = min(low.get(column, 9999), py + y)
    free = 9999
    for i, (other, ox, oy) in enumerate(placed):
        # Another pause mark beside it keeps its own height.
        if i == index or other in MARKS:
            continue
        for px, py in outline(other):
            column = int((px + ox) // COLUMN)
            free = min([free] + [low[c] - py - oy for c in range(column - 4, column + 5) if c in low])
    return free


contexts = set()
for path in pathlib.Path('assets/content/quran').glob('*.json'):
    for ayah in json.loads(path.read_text()):
        words = ayah['ar'].split(' ')
        for i, word in enumerate(words):
            if len(word) == 1 and '\u06d6' <= word <= '\u06dc':
                contexts.add(' '.join(words[max(0, i - 1):i + 2]))

# By the last two glyphs before the space, which decide how much room there is.
rooms = collections.defaultdict(lambda: 9999)
for text in contexts:
    placed = shape(text)
    for i, (name, _, _) in enumerate(placed):
        # Glyphs run from left to right, so the word before comes after.
        if name in MARKS and i + 1 < len(placed) and placed[i + 1][0] in SPACES:
            before = tuple(p[0] for p in placed[i + 2:i + 4])
            rooms[name, before] = min(rooms[name, before], room(placed, i))

groups = collections.defaultdict(list)
for (mark, before), free in rooms.items():
    drop = next((s for s in STEPS if s + CLEAR <= free), 0)
    if drop != STEPS[0] and before:
        groups[drop, before].append(mark)

name = lambda drop: f'Lower{drop}'
rules = [f'lookup {name(s)} {{ pos [{" ".join(MARKS)}] <-{ASIDE} -{s} 0 0>; }} {name(s)};' for s in STEPS]
rules.append('lookup Pause {')
for (drop, before), marks in sorted(groups.items(), key=lambda g: -len(g[0][1])):
    rules.append(f"  pos {' '.join(reversed(before))} [space uni00A0] [{' '.join(sorted(marks))}]' lookup {name(drop)};")
rules.append(f"  pos [space uni00A0] [{' '.join(MARKS)}]' lookup {name(STEPS[0])};")
rules.append('} Pause;\nfeature mark { lookup Pause; } mark;')

# Compiled into an empty table, then added behind the font's own rules.
extra = TTFont(source)
del extra['GPOS']
addOpenTypeFeaturesFromString(extra, '\n'.join(rules), tables=['GPOS'])
new, old = extra['GPOS'].table, font['GPOS'].table
offset = len(old.LookupList.Lookup)


def renumber(value):
    if isinstance(value, list):
        for item in value:
            renumber(item)
    elif hasattr(value, '__dict__'):
        value.ensureDecompiled() if hasattr(value, 'ensureDecompiled') else None
        for key, item in vars(value).items():
            if key == 'LookupListIndex' and isinstance(item, int):
                setattr(value, key, item + offset)
            else:
                renumber(item)


renumber(new.LookupList.Lookup)
added = [i + offset for record in new.FeatureList.FeatureRecord for i in record.Feature.LookupListIndex]
old.LookupList.Lookup += new.LookupList.Lookup
old.LookupList.LookupCount = len(old.LookupList.Lookup)
for record in old.FeatureList.FeatureRecord:
    if record.FeatureTag == 'mark':
        record.Feature.LookupListIndex += added
        record.Feature.LookupCount = len(record.Feature.LookupListIndex)
font.save(target)
print(len(contexts), 'places,', collections.Counter(d for d, _ in groups), 'rules besides the usual', STEPS[0])
