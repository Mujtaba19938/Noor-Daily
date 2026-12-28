"""Finds each passage of the written Sirat al-Jinan in its recording.

The recordings read the text word for word, one or two long files a surah.
`build_voice.py` writes down the letters it hears with their times. Matching
these with the text gives the start and end of every passage.
"""
import bisect
import collections
import difflib
import re
import unicodedata

import numpy as np

# Only consonants are compared, and those that sound alike count as the same.
SOUNDS = {}
for letters, sound in {
    'ب': 'b', 'پفf': 'p', 'تٹطة': 't', 'ثسصش': 's', 'ج': 'j', 'چ': 'c', 'خقکكqx': 'k',
    'دڈ': 'd', 'ذزضظژ': 'z', 'رڑ': 'r', 'غگ': 'g', 'ل': 'l', 'م': 'm', 'نںڻ': 'n',
}.items():
    SOUNDS.update(dict.fromkeys(letters, sound))
SOUNDS.update({c: c for c in 'bptsjckdzrglmn'})
FRAME = 0.02  # seconds
EDGE = 180  # letters at each end of a passage that decide where it is cut


def sounds(text):
    return ''.join(SOUNDS.get(c, '') for c in unicodedata.normalize('NFKC', text))


def spoken(blocks):
    """What is read of a passage, without Quran phrases and book references."""
    text = ' '.join(b[1] for b in blocks)
    text = re.sub('⸨[^⸩]*⸩', ' ', text)
    return sounds(re.sub(r'\((?:[^()]|\([^()]*\))*\)',
                         lambda m: ' ' if re.search('[0-9۰-۹]', m[0]) else m[0], text))


def rising(pairs):
    """The longest run of pairs that rises on both sides."""
    tails, ends, back = [], [], [None] * len(pairs)
    for i, (_, b) in enumerate(pairs):
        at = bisect.bisect_left(ends, b)
        back[i] = tails[at - 1] if at else None
        tails[at:at + 1], ends[at:at + 1] = [i], [b]
    run, i = [], tails[-1] if tails else None
    while i is not None:
        run.append(pairs[i])
        i = back[i]
    return run[::-1]


def match(text, heard):
    """The position in [heard] of each letter of [text] that was found, or -1."""
    def unique(letters, size):
        grams = [letters[i:i + size] for i in range(len(letters) - size + 1)]
        count = collections.Counter(grams)
        return {g: i for i, g in enumerate(grams) if count[g] == 1}

    a, b = unique(text, 12), unique(heard, 12)
    # An anchor counts only if its neighbours are found in the same place.
    anchors = [(i, b[g]) for g, i in a.items() if g in b]
    fixed = [(-1, -1), *rising(sorted(anchors)), (len(text), len(heard))]
    found = np.full(len(text), -1)
    for (a0, b0), (a1, b1) in zip(fixed, fixed[1:]):
        if a0 >= 0:
            found[a0:a0 + 12] = np.where(found[a0:a0 + 12] < 0, np.arange(b0, b0 + 12), found[a0:a0 + 12])
        if 1 < a1 - a0 < 6000 and 1 < b1 - b0 < 12000:
            pieces = difflib.SequenceMatcher(None, text[a0 + 1:a1], heard[b0 + 1:b1], autojunk=False)
            for i, j, size in pieces.get_matching_blocks():
                if size > 2:
                    found[a0 + 1 + i:a0 + 1 + i + size] = np.arange(b0 + 1 + j, b0 + 1 + j + size)
    return found


def opening(text, heard):
    """Where [text] begins in [heard], and how well it fits, from 0 to 1.

    The tarjumah just before a passage often has the same words, so of equally
    good places the last one counts.
    """
    said = np.frombuffer(heard.encode(), np.uint8)
    m = len(said)
    score, start, column = np.zeros(m + 1), np.arange(m + 1), np.arange(m + 1)
    for letter in text.encode():
        diagonal = score[:-1] + np.where(said == letter, 1.0, -0.6)
        new, begin = score - 0.6, start.copy()
        better = diagonal >= new[1:]
        new[1:][better], begin[1:][better] = diagonal[better], start[:-1][better]
        # Letters of the recording in between cost a little.
        reach = new + 0.35 * column
        best = np.maximum.accumulate(reach)
        source = np.maximum.accumulate(np.where(reach == best, column, 0))
        score, start = best - 0.35 * column, begin[source]
    top = m - int(np.argmax(score[::-1]))
    return int(start[top]), float(score[top]) / len(text)


def quiet(loudness, near, before, after):
    """The quiet moment closest to a time, within the given room."""
    a, b = max(0, int((near - before) / FRAME)), int((near + after) / FRAME)
    part = loudness[a:b]
    if len(part) < 12:
        return max(0.0, near)
    smooth = np.convolve(part, np.ones(9) / 9, 'valid')
    still = np.flatnonzero(smooth <= smooth.min() * 1.5 + 1e-4)
    return float((a + 4 + still[np.argmin(abs(a + 4 + still - near / FRAME))]) * FRAME)


def align(passages, letters, frames, loudness):
    """For each passage (start, end, fit at the start, fit at the end, share of
    letters found), or None if it isn't in the recording."""
    kept = [(SOUNDS[c], f) for c, f in zip(letters, frames) if c in SOUNDS]
    heard, times = ''.join(c for c, _ in kept), [f * FRAME for _, f in kept]
    texts = [spoken(p) for p in passages]
    found = match(''.join(texts), heard)
    result, at = [], 0
    for text in texts:
        mine = found[at:at + len(text)]
        at += len(text)
        hits = np.flatnonzero(mine >= 0)
        if len(hits) < max(6, len(text) * .3):
            result.append(None)
            continue
        edge = min(EDGE, len(text))
        # From a safe match somewhat inside, search outwards for each end.
        i = hits[min(np.searchsorted(hits, edge * .7), len(hits) - 1)]
        low, high = max(0, mine[i] - 2 * i - 300), min(len(heard), mine[i] + 2 * edge + 100)
        first, fit = opening(text[:edge], heard[low:high])
        first += low
        rest = len(text) - 1 - hits
        i = hits[np.flatnonzero(rest >= edge * .7)[-1]] if (rest >= edge * .7).any() else hits[0]
        low, high = max(0, mine[i] - 2 * edge - 100), min(len(heard), mine[i] + 2 * (len(text) - i) + 300)
        last, fit_end = opening(text[-edge:][::-1], heard[low:high][::-1])
        last = max(first, high - 1 - last)
        # Closing notes, such as which booklet to read, are often left out. The
        # passage then ends with the last words that were surely read.
        sure = [z for z in hits if z >= 5 and mine[z - 5] >= 0 and mine[z] - mine[z - 5] == 5]
        left = len(text) - 1 - sure[-1] if sure else 0
        if sure and (left >= 25 or fit_end < .65):
            last = max(first, min(len(heard) - 1, mine[sure[-1]] + (left if left < 15 else 0)))
        result.append([times[min(first, len(times) - 1)], times[last], round(fit, 2),
                       round(fit_end, 2), round(len(hits) / max(1, len(text)), 2)])
    for n, item in enumerate(result):
        if item is None:
            continue
        item[0] = quiet(loudness, item[0] - .15, .8, .1)
        following = next((r[0] for r in result[n + 1:] if r), len(loudness) * FRAME)
        item[1] = min(quiet(loudness, item[1] + .25, .1, 1.2), max(following, item[0]))
    return result
