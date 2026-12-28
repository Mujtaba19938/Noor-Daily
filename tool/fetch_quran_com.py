"""Caches the Arabic text and the abridged English Ibn Kathir from quran.com.

    python3 tool/fetch_quran_com.py <cache-dir>
"""
import concurrent.futures as cf
import json
import pathlib
import sys
import time

import requests

API = 'https://api.quran.com/api/v4'
# quran.com links Surah 105 to the tafsir of 104. This copy has the right one.
AL_FIL = 'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@main/tafsir/en-tafisr-ibn-kathir/105/1.json'


def get(path, target):
    if target.exists():
        return json.loads(target.read_text())
    for attempt in range(6):
        try:
            r = requests.get(API + path, timeout=60)
            if r.status_code == 200:
                target.write_text(r.text)
                time.sleep(0.2)
                return r.json()
        except requests.RequestException:
            pass
        time.sleep(2 ** attempt)
    raise RuntimeError(path)


def main():
    cache = pathlib.Path(sys.argv[1]) / 'quran_com'
    (cache / 'groups').mkdir(parents=True, exist_ok=True)
    get('/quran/verses/uthmani', cache / 'uthmani.json')
    get('/chapters?language=en', cache / 'chapters_en.json')
    get('/chapters?language=ur', cache / 'chapters_ur.json')
    if not (cache / 'al_fil.json').exists():
        r = requests.get(AL_FIL, timeout=60)
        r.raise_for_status()
        (cache / 'al_fil.json').write_text(r.text)
    keys = []
    for c in range(1, 115):
        chapter = get(f'/tafsirs/169/by_chapter/{c}?per_page=300', cache / f'ibnkathir_{c}.json')
        assert chapter['pagination']['next_page'] is None
        keys += [t['verse_key'] for t in chapter['tafsirs'] if t['text'].strip()]
    print(len(keys), 'passages', flush=True)
    with cf.ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda k: get(f'/tafsirs/169/by_ayah/{k}',
                                    cache / 'groups' / f"{k.replace(':', '_')}.json"), keys))
    print('DONE')


if __name__ == '__main__':
    main()
