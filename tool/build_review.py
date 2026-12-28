"""Writes the readable list of the 365 hadith, for a scholar to review.

    python3 tool/build_review.py
"""
import html
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
NAMES = {'bukhari': 'Sahih al-Bukhari', 'muslim': 'Sahih Muslim'}
STYLE = '''
body{font:16px/1.55 system-ui,sans-serif;max-width:820px;margin:0 auto;padding:24px 16px;color:#16262e;background:#fff}
h1{font-size:26px;margin:0 0 8px}article{border-top:1px solid #cfdbe0;padding:18px 0;break-inside:avoid}
h2{font-size:17px;margin:0 0 8px;color:#14657a}p{margin:0 0 10px}
.ar{font:23px/1.9 "Amiri","Noto Naskh Arabic","Scheherazade New",serif}
.ur{font:17px/2.3 "Noto Nastaliq Urdu","Jameel Noori Nastaleeq",serif}
'''


def main():
    hadiths = json.loads((ROOT / 'assets/content/hadith.json').read_text())
    counts = {c: sum(h['collection'] == c for h in hadiths) for c in NAMES}
    parts = [f'''<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Noor Daily: 365 hadith for review</title><style>{STYLE}</style>
<h1>Noor Daily: 365 hadith for review</h1>
<p>{counts['bukhari']} from Sahih al-Bukhari and {counts['muslim']} from Sahih Muslim, in the order the app shows them.
Please check that each is suitable to read without further explanation, and that the three texts belong together.
To remove one, note its number in this list.</p>''']
    for i, h in enumerate(hadiths, 1):
        ar, en, ur = (html.escape(h[k]) for k in ('ar', 'en', 'ur'))
        parts.append(f'''<article><h2>{i}. {NAMES[h['collection']]} {h['number']}</h2>
<p class="ar" lang="ar" dir="rtl">{ar}</p><p>{en}</p><p class="ur" lang="ur" dir="rtl">{ur}</p></article>''')
    out = ROOT / 'docs' / 'hadith-review.html'
    out.write_text('\n'.join(parts) + '\n</html>\n')
    print(out, counts)


if __name__ == '__main__':
    main()
