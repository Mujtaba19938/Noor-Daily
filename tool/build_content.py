"""Turns the cached sources into the JSON files bundled with the app.

Text is only ever converted (HTML to paragraphs, whitespace tidied); nothing is
rewritten. The build fails if any ayah or hadith is incomplete.

    python3 tool/build_content.py <cache-dir> [--partial]
"""
import collections
import gzip
import json
import pathlib
import re
import sys
from html.parser import HTMLParser

import requests

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / 'assets' / 'content'
HADITH = 'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions'
# Marks a run of Quranic Arabic inside a paragraph, so the app can use the
# Quran font for it.
AR_OPEN, AR_CLOSE = '\u2e28', '\u2e29'
BLOCK_TAGS = {'p', 'div', 'h1', 'h2', 'h3', 'h4', 'li', 'tr', 'table', 'ul', 'ol'}
VOID_TAGS = {'br', 'img', 'hr', 'input', 'meta', 'link'}


def tidy(text):
    text = re.sub('[\u200b\u200e\u200f\u2060\ufeff\u202a-\u202e]', '', text)
    text = re.sub(r'\s+', ' ', text).strip()
    # Adjacent Arabic spans of one phrase become a single run.
    text = re.sub(f'{AR_CLOSE}( ?){AR_OPEN}', r'\1', text)
    return re.sub(f'{AR_OPEN} *{AR_CLOSE}', '', text)


def is_arabic_block(text):
    letters = [c for c in text if c.isalpha()]
    return bool(letters) and sum('\u0600' <= c <= '\u06ff' or '\ufb50' <= c <= '\ufeff'
                                 for c in letters) / len(letters) > 0.9


class Blocks(HTMLParser):
    """Collects paragraphs and headings, and Arabic runs marked by their font."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.blocks, self.buffer, self.stack = [], [], []
        self.kind = 'p'

    def flush(self):
        text = tidy(''.join(self.buffer))
        if text:
            self.blocks.append([self.kind, text])
        self.buffer, self.kind = [], 'p'

    def handle_starttag(self, tag, attrs):
        if tag == 'br':
            self.flush()
        if tag in VOID_TAGS:
            return
        style = dict(attrs).get('style') or ''
        arabic = 'Al Qalam Quran' in style
        if tag in BLOCK_TAGS:
            self.flush()
            if tag in ('h1', 'h2', 'h3', 'h4'):
                self.kind = 'h'
        if arabic:
            self.buffer.append(AR_OPEN)
        self.stack.append((tag, arabic))

    def handle_endtag(self, tag):
        if tag not in [t for t, _ in self.stack]:
            return
        while self.stack:
            t, arabic = self.stack.pop()
            if arabic:
                self.buffer.append(AR_CLOSE)
            if t == tag:
                break
        if tag in BLOCK_TAGS:
            self.flush()

    def handle_data(self, data):
        self.buffer.append(data)


def blocks_of(html):
    parser = Blocks()
    parser.feed(html)
    parser.close()
    parser.flush()
    return parser.blocks


def join_notes(blocks):
    """Puts a footnote number that stands alone in front of its note."""
    result = []
    for kind, text in blocks:
        if result and re.fullmatch(r'\[\d+\]', result[-1][1]):
            result[-1] = [kind, f'{result[-1][1]} {text}']
        else:
            result.append([kind, text])
    return result


def mark_headings(blocks):
    """Sirat al-Jinan's section titles are short lines that end in a colon."""
    return [['h' if kind == 'p' and len(text) < 80 and text.rstrip().endswith(':')
             and AR_OPEN not in text and not text.startswith('ترجم') else kind, text]
            for kind, text in blocks]


# The site's Quran font draws other things in place of some rare characters.
# Read in context: a small noon, a long alif, and the word of 65:4 and 33:4.
FONT_LETTERS = {
    r'[\ufc33\ufe70]': '\u06e8',
    r'\ufc30 ?': '\u0622\u0670',
    r'\u0627\ufefc': '\u0627\u0644\u0651\u0670\u0653\u0640\u0650\u0654\u06cc\u0652',
    r'\u0627?\ufdf2': '\u0627\u0644\u0644\u0647',
}
# The others are its pause signs, which no other font has; and a stray mark.
FONT_SIGNS = r' ?[\ue000-\uf8ff\ufb50-\ufdf1\ufdf3-\ufdf9\ufe70-\ufefc]|\u205e'


def read_gz(path):
    page = gzip.decompress(path.read_bytes()).decode()
    for sign, letters in FONT_LETTERS.items():
        page = re.sub(sign, letters, page)
    return re.sub(FONT_SIGNS, '', page)


def plain(html):
    return ' '.join(b[1] for b in blocks_of(html))


OPENING_LETTERS = {s: (1,) for s in (2, 3, 19, 20, 26, 28, 29, 30, 31, 32, 36,
                                     40, 41, 43, 44, 45, 46)} | {42: (1, 2)}


def site_number(surah, ayah):
    """The site's number for an ayah. In Al-Fatihah it leaves the bismillah,
    our 1:1, unnumbered (0) and splits our 1:7 into 6 and 7; its tafsir pages
    6 and 7 both hold the whole. check_alignment.py compares all the others."""
    return ayah - 1 if surah == 1 else ayah


# Folders of each tarjumah: the site's first page, then its paged endpoint,
# which numbers the translations differently (see fetch_dawateislami.py).
TARJUMAHS = {
    'irfanUr': ('translation-1', 'paged-2'),
    'imanUr': ('translation-2', 'paged-1'),
    'irfanEn': ('translation-3', None),
    'imanEn': ('translation-4', 'paged-3'),
}


def translation(cache, name, surah):
    first, paged = TARJUMAHS[name]
    # The saved first page starts inside its first <div>.
    page = '<div ' + read_gz(cache / first / f'{surah}.gz')
    if paged:
        page += ''.join(read_gz(p) for p in (cache / paged).glob(f'{surah}.*.gz'))
    result = {}
    for part in re.split(r'(?=<div class="ayahTranslateBox" id="ayah-)', page)[1:]:
        number = int(re.search(r'id="ayah-(\d+)"', part).group(1))
        m = re.search(r'<p class="ayahTranslaBtnp[^>]*>(.*?)</p>', part, re.S)
        if m:
            result[number] = plain(m.group(1))
    if surah == 1:
        result = {a: result[site_number(1, a)] for a in range(1, 7)} | {
            7: f'{result[6]} {result[7]}'}
    return result


def tafseer(cache, lang, surah, ayah):
    """Returns (tarjumah, tafsir blocks) of one cached tafsir page."""
    page = read_gz(cache / f'tafseer-{lang}' / f'{surah}_{ayah}.gz')
    head, _, body = page.partition('class="tasfirAreaDiv"')
    text = re.search(r'<p class="TranslationText[^>]*>(.*?)</p>', head, re.S)
    body = re.split(r'<div class="tafseer-font-size[^>]*>', body, maxsplit=1)
    found = blocks_of(body[1]) if len(body) == 2 else []
    if lang == 'en' and [b[1].strip(' .') for b in found] == ['No commentary available']:
        found = []
    found = join_notes(found) if lang == 'en' else mark_headings(found)
    return plain(text.group(1)) if text else '', found


def ibn_kathir(cache, counts):
    """Maps every (surah, ayah) to its passage: (first, last, blocks)."""
    found = {}
    source = cache / 'quran_com'
    for path in source.glob('groups/*.json'):
        t = json.loads(path.read_text())['tafsir']
        keys = [tuple(map(int, k.split(':'))) for k in t['verses']]
        surah = keys[0][0]
        first, last = min(a for _, a in keys), max(a for _, a in keys)
        blocks = [['a' if k == 'p' and is_arabic_block(x) else k, x] for k, x in blocks_of(t['text'])]
        found[surah, first] = (last, blocks)
    passages = {}
    for (surah, first), (last, blocks) in found.items():
        # The API lists at most ten ayahs. A longer passage runs until the next
        # one starts; by_ayah confirmed this for all 225 ayahs concerned.
        if last - first == 9:
            while (surah, last + 1) not in found and last < counts[surah]:
                last += 1
        for a in range(first, last + 1):
            passages[surah, a] = (first, last, blocks)
    text = json.loads((source / 'al_fil.json').read_text())['text']
    blocks = [['a' if is_arabic_block(x) else 'p', x] for x in map(plain, text.split('\n\n')) if x]
    passages.update({(105, a): (1, 5, blocks) for a in range(1, 6)})
    return passages


def join_letters(text):
    """Drops zero-width non-joiners that are stray or break an Arabic word."""
    return re.sub(r'(?<=[\u064b-\u0652\s])\u200c+|\u200c+(?=\s|$)', '', text)


def finish(text):
    """Closes a sentence the source left without its last quote mark or stop."""
    text = text.strip()
    if text.count('"') % 2 and not text.endswith('"'):
        text += '"' if text[-1] in '.!?' else '."'
    elif text[-1] not in '.!?)"”’':
        text += '.'
    return text


def build_hadith():
    data = {}
    for c in ('bukhari', 'muslim'):
        for lang in ('ara', 'eng', 'urd'):
            r = requests.get(f'{HADITH}/{lang}-{c}.min.json', timeout=120)
            r.raise_for_status()
            data[c, lang] = {h['hadithnumber']: h for h in r.json()['hadiths']}
    result = []
    for item in json.loads((ROOT / 'tool' / 'hadith_selection.json').read_text()):
        c, n = item['collection'], item['number']
        en = plain(data[c, 'eng'][n]['text'])
        en = re.sub(r'\bsay- ing\b', 'saying', en)
        en = re.sub(r':(?=[A-Z"\'`])', ': ', en)
        result.append({
            'collection': c,
            'number': item.get('reference', n),
            'ar': join_letters(plain(data[c, 'ara'][n]['text'])),
            'en': finish(en),
            'ur': join_letters(plain(data[c, 'urd'][item.get('urduNumber', n)]['text'])),
        })
    assert len(result) == 365, len(result)
    assert all(len(h[k]) > 40 for h in result for k in ('ar', 'en', 'ur'))
    return result


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, separators=(',', ':')))


def main():
    cache = pathlib.Path(sys.argv[1])
    partial = '--partial' in sys.argv
    report = collections.Counter()
    gaps, mismatches, empty, filled = [], [], [], []

    en = json.loads((cache / 'quran_com/chapters_en.json').read_text())['chapters']
    ur = json.loads((cache / 'quran_com/chapters_ur.json').read_text())['chapters']
    write(OUT / 'surahs.json', [{
        'id': e['id'], 'arabic': e['name_arabic'], 'name': e['name_simple'],
        'meaning': e['translated_name']['name'], 'meaningUr': u['translated_name']['name'],
        'ayahs': e['verses_count'],
    } for e, u in zip(en, ur)])
    arabic = {tuple(map(int, v['verse_key'].split(':'))): v['text_uthmani'].strip()
              for v in json.loads((cache / 'quran_com/uthmani.json').read_text())['verses']}
    passages = ibn_kathir(cache, {c['id']: c['verses_count'] for c in en})

    for chapter in en:
        s, count = chapter['id'], chapter['verses_count']
        pages = {name: translation(cache, name, s) for name in TARJUMAHS}
        for lang, irfan in (('ur', 'irfanUr'), ('en', 'irfanEn')):
            # Tafsirs that several ayahs share are stored once.
            entries, index = [], []
            for a in range(1, count + 1):
                if partial and not (cache / f'tafseer-{lang}' / f'{s}_{site_number(s, a)}.gz').exists():
                    index.append(None)
                    continue
                shown, blocks = tafseer(cache, lang, s, site_number(s, a))
                # A tafsir page of several ayahs shows their tarjumah together.
                words = pages[irfan].setdefault(a, shown).split()
                if ' '.join(words).strip('،۔.,; ') not in ' '.join(shown.split()):
                    mismatches.append(f'{lang} {s}:{a}')
                entry = {'source': 'jinan' if lang == 'ur' else 'irfan',
                         'from': a, 'to': a, 'blocks': blocks}
                if not blocks and lang == 'en' and (s, a) in passages:
                    first, last, blocks = passages[s, a]
                    entry = {'source': 'ibnKathir', 'from': first, 'to': last, 'blocks': blocks}
                if not blocks:
                    gaps.append(f'{lang} {s}:{a}')
                    index.append(None)
                    continue
                report[lang, entry['source']] += 1
                if entries and entries[-1]['blocks'] == blocks:
                    entries[-1]['to'] = max(entries[-1]['to'], entry['to'])
                else:
                    entries.append(entry)
                index.append(len(entries) - 1)
            write(OUT / f'tafsir_{lang}' / f'{s}.json', {'index': index, 'entries': entries})

        # The site leaves the opening letters (الم and others) blank in Urdu
        # Kanzul Iman; the copy at api.alquran.cloud has them.
        blank = [a for a in range(1, count + 1) if not pages['imanUr'].get(a)]
        if blank and all(a in OPENING_LETTERS.get(s, ()) for a in blank):
            copy = json.loads((cache / 'alquran_cloud' / f'{s}.json').read_text())
            pages['imanUr'].update({a: copy['data']['ayahs'][a - 1]['text'].strip('،') for a in blank})
            filled.append(s)
        ayahs = [{'ar': arabic[s, a], **{k: v.get(a, '') for k, v in pages.items()}}
                 for a in range(1, count + 1)]
        empty += [f'{k} {s}:{a}' for a, ayah in enumerate(ayahs, 1)
                  for k, v in ayah.items() if not v]
        write(OUT / 'quran' / f'{s}.json', ayahs)

    hadith = build_hadith()
    assert len({(h['collection'], h['number']) for h in hadith}) == len(hadith) == 365
    write(OUT / 'hadith.json', hadith)
    print(dict(report))
    print('no tafsir in the source:', len(gaps), gaps[:60])
    print('tarjumah differs between pages:', len(mismatches), mismatches[:20])
    print('opening letters filled in surahs:', filled)
    odd = [p.name for p in OUT.rglob('*.json') if re.search(FONT_SIGNS + '|\ufdf2', p.read_text())]
    assert not odd, odd
    print('empty texts:', len(empty), empty[:40])
    assert partial or not empty
    leftovers = [p.name for p in OUT.rglob('*.json')
                 if re.search(r'</?(p|span|div|br|h2|b|i)\b|&[a-z]+;|&#\d', p.read_text())]
    assert not leftovers, leftovers
    total = sum(len(json.loads((OUT / 'quran' / f'{s}.json').read_text())) for s in range(1, 115))
    assert total == 6236, total
    print('ayahs', total, 'size MB', round(sum(p.stat().st_size for p in OUT.rglob('*.json')) / 1e6, 1))


if __name__ == '__main__':
    main()
