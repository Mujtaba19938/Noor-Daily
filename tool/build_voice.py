"""Finds where each passage of the tafsir is read in the long recordings.

The recordings stay on the Dawat-e-Islami website. The app only needs to know
which bytes of them belong to an ayah. This runs on GitHub (voice.yml), because
listening to 191 hours takes a day on one machine:

    python3 tool/build_voice.py listen 3 40 heard/   one of 40 equal shares
    python3 tool/build_voice.py sizes heard/         of the tarjumah recordings
    python3 tool/build_voice.py index heard/ assets/content/voice_ur.json
"""
import json
import pathlib
import subprocess
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor

import numpy as np

ROOT = pathlib.Path(__file__).parent.parent
FILES = json.loads((ROOT / 'tool/tafsir_audio.json').read_text())
AYAHS = 'https://data2.dawateislami.net/static/images/main-website/quran-arabic-audios'
READERS = {'irfan': 'U02', 'iman': 'U01'}
PIECE = 1800  # seconds
FRAME = 0.02


def request(url, method='GET', **headers):
    for wait in (2, 10, 40, 90, None):
        try:
            asked = urllib.request.Request(url, method=method, headers={'User-Agent': 'Mozilla/5.0', **headers})
            with urllib.request.urlopen(asked, timeout=120) as answer:
                return answer.read(), int(answer.headers.get('Content-Length', 0))
        except OSError as error:
            if wait is None or getattr(error, 'code', 0) == 404:
                raise
            time.sleep(wait)


def pieces():
    for number, file in enumerate(FILES):
        size = PIECE * file['rate']
        for part, at in enumerate(range(file['start'], file['size'], size)):
            yield number, part, at, min(at + size, file['size']) - 1


def listen(shard, shards, folder):
    import torch
    import torchaudio

    folder = pathlib.Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    torch.set_num_threads(4)
    bundle = torchaudio.pipelines.MMS_FA
    model = torch.ao.quantization.quantize_dynamic(
        bundle.get_model(with_star=False).eval(), {torch.nn.Linear}, dtype=torch.qint8)
    labels = bundle.get_labels(star=None)
    hertz, chunk, around = 16000, 20 * 16000, 16000
    for number, part, first, last in list(pieces())[shard::shards]:
        begun = time.time()
        file = FILES[number]
        data, _ = request(file['url'], Range=f'bytes={first}-{last}')
        assert len(data) == last - first + 1
        sound = subprocess.run(
            ['ffmpeg', '-v', 'fatal', '-f', 'mp3', '-i', '-', '-ac', '1', '-ar', '16000', '-f', 'f32le', '-'],
            input=data, capture_output=True, check=True).stdout
        sound = np.frombuffer(sound, np.float32).copy()
        letters = []
        with torch.inference_mode():
            for i in range(0, len(sound) - 800, chunk):
                low = max(0, i - around)
                scores = model(torch.from_numpy(sound[low:i + chunk + around])[None])[0][0]
                skip = (i - low) // 320
                letters.append(scores[skip:skip + chunk // 320].argmax(-1).numpy())
        best = np.concatenate(letters) if letters else np.zeros(0, int)
        new = np.flatnonzero((best > 0) & (np.r_[0, best[:-1]] != best))
        n = len(sound) // 320
        np.savez_compressed(
            folder / f'{number}-{part}.npz', letters=np.array(''.join(labels[best[i]] for i in new)),
            frames=new.astype(np.int32),
            loudness=np.sqrt((sound[:n * 320].reshape(n, 320) ** 2).mean(1)).astype(np.float16))
        print(number, part, f'{n * FRAME:.0f} s heard in {time.time() - begun:.0f} s', flush=True)


def heard(folder, numbers):
    """The letters, frames and loudness of these files, one after another."""
    letters, frames, loudness, offset = '', [], [], 0
    starts = []
    for number in numbers:
        starts.append(offset)
        file = FILES[number]
        length = round((file['size'] - file['start']) / file['rate'] / FRAME)
        loud = np.zeros(length + 200, np.float32)
        for n, part, first, _ in pieces():
            if n != number:
                continue
            with np.load(pathlib.Path(folder) / f'{number}-{part}.npz') as piece:
                at = round((first - file['start']) / file['rate'] / FRAME)
                letters += str(piece['letters'])
                frames += (piece['frames'] + at + offset).tolist()
                found = piece['loudness'][:len(loud) - at]
                loud[at:at + len(found)] = found
        loudness.append(loud[:length])
        offset += length
    return letters, frames, np.concatenate(loudness), starts


def index_surah(folder, surah):
    from align_tafsir import align

    numbers = [i for i, f in enumerate(FILES) if f['surah'] == surah]
    letters, frames, loudness, starts = heard(folder, numbers)
    tafsir = json.loads((ROOT / f'assets/content/tafsir_ur/{surah}.json').read_text())
    entries = tafsir['entries']
    # The app looks an ayah up by these.
    for ayah, entry in enumerate(tafsir['index'], 1):
        assert entry is None or [n for n, e in enumerate(entries) if e['from'] <= ayah <= e['to']] == [entry]
    found = align([e['blocks'] for e in entries], letters, frames, loudness)
    rows = []
    for entry, item in zip(entries, found):
        if item is None:
            continue
        row = [entry['from'], entry['to']]
        for number, start in zip(numbers, starts):
            file, begin = FILES[number], start * FRAME
            first = file['start'] + int(max(0, item[0] - begin) * file['rate'])
            last = file['start'] + int((item[1] - begin) * file['rate']) - 1
            last = min(last, file['size'] - 1)
            if last - first > file['rate'] / 2:
                row += [number, first, last]
        assert len(row) > 2, (surah, entry['from'])
        rows.append(row)
    print(surah, len(rows), 'of', len(entries), flush=True)
    return rows, [[surah, e['from'], e['to'], item] for e, item in zip(entries, found)]


def index(folder, target):
    # The longest surahs, which come first, take most of the time.
    with ProcessPoolExecutor(4) as pool:
        made = list(pool.map(index_surah, [folder] * 114, range(1, 115)))
    clips = {surah: rows for surah, (rows, _) in enumerate(made, 1)}
    report = [line for _, lines in made for line in lines]
    tarjumah = json.loads((pathlib.Path(folder) / 'sizes.json').read_text())
    pathlib.Path(target).write_text(json.dumps({
        'files': [[f['url'], f['size'], f['rate']] for f in FILES], 'tafsir': clips, 'tarjumah': tarjumah,
    }, separators=(',', ':')))
    (pathlib.Path(folder) / 'report.json').write_text(json.dumps(report))


def sizes(folder):
    surahs = json.loads((ROOT / 'assets/content/surahs.json').read_text())
    places = [f"{s['id']:03}{a:03}" for s in surahs for a in range(1, s['ayahs'] + 1)]

    def size(url):
        try:
            found = request(url, 'HEAD')[1]
            return found if found >= 5000 else 0  # Smaller ones are silent.
        except urllib.error.HTTPError as error:
            if error.code == 404:
                return 0  # Not recorded.
            raise

    tarjumah = {}
    with ThreadPoolExecutor(12) as pool:
        for name, reader in READERS.items():
            tarjumah[name] = list(pool.map(size, [f'{AYAHS}/{p[:3]}/{reader}{p}.mp3' for p in places]))
            print(name, [p for p, n in zip(places, tarjumah[name]) if n == 0], 'missing or silent', flush=True)
    (pathlib.Path(folder) / 'sizes.json').write_text(json.dumps(tarjumah))


if __name__ == '__main__':
    if sys.argv[1] == 'listen':
        listen(int(sys.argv[2]), int(sys.argv[3]), sys.argv[4])
    elif sys.argv[1] == 'sizes':
        sizes(sys.argv[2])
    else:
        index(*sys.argv[2:])
