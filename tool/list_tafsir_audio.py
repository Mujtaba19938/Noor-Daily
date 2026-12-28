"""Lists the Sirat al-Jinan recordings on the Dawat-e-Islami website.

    python3 tool/list_tafsir_audio.py > tool/tafsir_audio.json

All have a constant bitrate, so a time in them is also a place in the file.
"""
import collections
import json
import re
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor

LIST = ('https://www.dawateislami.net/medialibraryservice/appcategory/15'
        '?ps=150&lang=ur&catids=497&pn=1')
RATES = {3: [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320],
         2: [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160]}


def read(url, first=None, last=None):
    headers = {'User-Agent': 'Mozilla/5.0'}
    if first is not None:
        headers['Range'] = f'bytes={first}-{last}'
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=60) as r:
        return r.read(), r.headers.get('Content-Range', '')


def bitrates(data):
    """The bitrates of the frames in a piece of an MP3."""
    found, i = collections.Counter(), 0
    while i < len(data) - 4:
        version, layer, rate = data[i + 1] >> 3 & 3, data[i + 1] >> 1 & 3, data[i + 2] >> 4
        hertz = data[i + 2] >> 2 & 3
        if data[i] == 255 and data[i + 1] >= 0xE0 and layer == 1 and version in (2, 3) and 0 < rate < 15 and hertz < 3:
            kilobits = RATES[version][rate]
            samples = [44100, 48000, 32000][hertz] // (1 if version == 3 else 2)
            step = (144 if version == 3 else 72) * kilobits * 1000 // samples + (data[i + 2] >> 1 & 1)
            if i + step + 1 < len(data) and data[i + step] != 255:
                i += 1  # Not a frame after all.
                continue
            found[kilobits] += 1
            i += step
        else:
            i += 1
    return found


def look(item):
    url = item['mediaUrl']
    head, place = read(url, 0, 9)
    size = int(place.split('/')[1])
    start = 0
    if head[:3] == b'ID3':
        start = 10 + (head[6] << 21 | head[7] << 14 | head[8] << 7 | head[9])
    rates = collections.Counter()
    for part in range(8):
        at = start + (size - start - 20000) * part // 8
        rates += bitrates(read(url, at, at + 20000)[0])
    rate = rates.most_common(1)[0][0]
    seconds = (size - start) / (rate * 125)
    h, m, s = map(int, item['duration'].split(':'))
    if len(rates) > 1 or abs(seconds - (h * 3600 + m * 60 + s)) > 5:
        print(item['nameInRoman'], 'has no constant bitrate:', dict(rates), seconds, item['duration'], file=sys.stderr)
    return {'surah': int(re.match(r'\D*(\d+)', item['nameInRoman'])[1]), 'url': url,
            'size': size, 'start': start, 'rate': rate * 125, 'seconds': round(seconds)}


def main():
    items = [x for x in json.loads(read(LIST)[0])['appListMediaResponses']
             if 'sirat-ul-jinan' in x['nameInRoman'].lower()]
    items.sort(key=lambda x: x['nameInRoman'])
    with ThreadPoolExecutor(6) as pool:
        files = list(pool.map(look, items))
    assert {f['surah'] for f in files} == set(range(1, 115))
    print('[\n' + ',\n'.join(json.dumps(f) for f in files) + '\n]')


main()
