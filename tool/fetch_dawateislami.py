"""Downloads the tarjumah and tafsir pages from dawateislami.net into a cache.

Polite and resumable: a few connections, a pause after every request, and
pages already in the cache are never fetched again. Only the text block of each
page is kept.

    python3 tool/fetch_dawateislami.py <cache-dir>
"""
import concurrent.futures as cf
import gzip
import json
import pathlib
import re
import sys
import threading
import time

import requests

BASE = 'https://www.dawateislami.net/quran'
WORKERS = 4
PAUSE = 0.6
# Page suffixes on the site: 1 = Kanzul Irfan ur, 2 = Kanzul Iman ur,
# 3 = Kanzul Irfan en, 4 = Kanzul Iman en.
TRANSLATIONS = (1, 2, 3, 4)
# The paged endpoint has its own numbers. These were checked against the first
# page of each translation: 1 Kanzul Iman ur, 2 Kanzul Irfan ur, 3 Kanzul Iman
# en (4 is Sindhi). Kanzul Irfan in English is only on the tafsir pages.
PAGED = (1, 2, 3)
TAFSEER = {'ur': 'translation-1/tafseer', 'en': 'translation-3/tafseer-2'}

local = threading.local()


def get(url):
    if not hasattr(local, 's'):
        local.s = requests.Session()
    error = None
    for attempt in range(6):
        try:
            r = local.s.get(url, timeout=60)
            if r.status_code == 200:
                time.sleep(PAUSE)
                return r.text
            error = r.status_code
        except requests.RequestException as e:
            error = e
        time.sleep(2 ** attempt)
    raise RuntimeError(f'{url}: {error}')


def strip_scripts(page):
    return re.sub(r'<(script|style)\b.*?</\1>', '', page, flags=re.S)


def save(path, text):
    tmp = path.with_suffix('.tmp')
    tmp.write_bytes(gzip.compress(text.encode()))
    tmp.rename(path)


def fetch_translation(cache, slug, c, t):
    path = cache / f'translation-{t}' / f'{c}.gz'
    if path.exists():
        return
    page = strip_scripts(get(f'{BASE}/{slug}/translation-{t}'))
    start = page.find('class="ayahTranslateBox"')
    if start < 0:
        raise RuntimeError(f'no translation block: {slug} {t}')
    save(path, page[start:])


def fetch_translation_page(cache, slug, c, t, n):
    # A surah page holds ten ayahs; the site loads the rest as you scroll.
    path = cache / f'paged-{t}' / f'{c}.{n}.gz'
    if path.exists():
        return
    body = json.loads(get(f'{BASE}/{t}/{slug}/translation/ajax/{n}').lstrip('\ufeff'))
    if 'ayahTranslateBox' not in (body.get('html') or ''):
        raise RuntimeError(f'no translation block: {slug} {t} page {n}')
    save(path, strip_scripts(body['html']))


def fetch_tafseer(cache, slug, c, a, lang):
    path = cache / f'tafseer-{lang}' / f'{c}_{a}.gz'
    if path.exists():
        return
    page = strip_scripts(get(f'{BASE}/{slug}/ayat-{a}/{TAFSEER[lang]}'))
    start = page.find('class="tafsirPafeTranslationDiv"')
    end = page.find('id="scrollModal"')
    if start < 0 or end < 0:
        raise RuntimeError(f'no tafseer block: {slug} {a} {lang}')
    save(path, page[start:end])


def main():
    cache = pathlib.Path(sys.argv[1])
    for d in [f'translation-{t}' for t in TRANSLATIONS] + [f'paged-{t}' for t in PAGED] + ['tafseer-ur', 'tafseer-en']:
        (cache / d).mkdir(parents=True, exist_ok=True)
    chapters = requests.get('https://api.quran.com/api/v4/chapters', timeout=60).json()['chapters']
    (cache / 'chapters.json').write_text(json.dumps(chapters))
    slugs = list(dict.fromkeys(re.findall(r'/quran/(surah-[a-z-]+)"', get(BASE))))
    assert len(slugs) == 114, len(slugs)
    jobs = [(fetch_translation, (cache, slugs[c['id'] - 1], c['id'], t))
            for c in chapters for t in TRANSLATIONS]
    # Page 1 starts at ayah 0, the bismillah.
    jobs += [(fetch_translation_page, (cache, slugs[c['id'] - 1], c['id'], t, n))
             for c in chapters for t in PAGED for n in range(2, c['verses_count'] // 10 + 2)]
    for lang in ('en', 'ur'):
        jobs += [(fetch_tafseer, (cache, slugs[c['id'] - 1], c['id'], a, lang))
                 # In Al-Fatihah the site numbers the bismillah 0.
                 for c in chapters for a in range(c['id'] != 1, c['verses_count'] + 1)]
    failures = []
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        futures = [pool.submit(f, *args) for f, args in jobs]
        for i, future in enumerate(futures, 1):
            if future.exception():
                failures.append(str(future.exception()))
                print('FAILED', failures[-1], flush=True)
            if i % 500 == 0:
                print(i, 'of', len(futures), flush=True)
    print('DONE failures:', len(failures), flush=True)
    sys.exit(bool(failures))


if __name__ == '__main__':
    main()
