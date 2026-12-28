"""Checks that the site's ayah numbers mean the same ayahs as our Arabic text.

    python3 tool/check_alignment.py <cache-dir>
"""
import difflib
import json
import pathlib
import re
import sys

import build_content as build


def skeleton(text):
    """Only the letters, without marks and spelling differences."""
    text = re.sub(r'[^\u0621-\u064a\u0671-\u06d3]', '', build.plain(text))
    text = re.sub(r'[اأإآٱءئؤىيیو]', '', text)
    return text.translate(str.maketrans('کہۃةھ', 'كهههه'))


def main():
    cache = pathlib.Path(sys.argv[1])
    arabic = {tuple(map(int, v['verse_key'].split(':'))): v['text_uthmani'] for v in
              json.loads((cache / 'quran_com' / 'uthmani.json').read_text())['verses']}
    checked, different = 0, []
    for surah in range(1, 115):
        pages = '<div ' + build.read_gz(cache / 'translation-2' / f'{surah}.gz')
        pages += ''.join(map(build.read_gz, (cache / 'paged-1').glob(f'{surah}.*.gz')))
        for number, text in re.findall(
                r'data-surah-id="\d+"\s+data-ayat-number="(\d+)"[^>]*data-surah-total-ayaat="\d+"[^>]*>(.*?)</span>',
                pages, re.S):
            if (surah, int(number)) not in arabic:
                continue
            ours, theirs = skeleton(arabic[surah, int(number)]), skeleton(text)
            checked += 1
            if difflib.SequenceMatcher(None, ours, theirs, autojunk=False).ratio() < 0.85:
                different.append(f'{surah}:{number}')
    print('checked', checked, 'different', different)
    # Al-Fatihah is known: the site leaves the bismillah unnumbered, and
    # build_content.py moves its texts. The others were read one by one; they
    # are the same ayahs, spelled with other signs.
    known = {f'1:{a}' for a in range(1, 8)} | {
        '21:23', '26:2', '28:2', '31:2', '56:9', '69:37', '75:6'}
    assert checked == 6236 and set(different) <= known


if __name__ == '__main__':
    main()
