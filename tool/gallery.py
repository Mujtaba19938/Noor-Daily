"""Turns the pictures of tool/screenshots.js into the library in docs:

    python3 tool/gallery.py shots docs/screenshots
"""
import pathlib
import sys

from PIL import Image

source, target = map(pathlib.Path, sys.argv[1:])
names = sorted({p.stem for p in source.glob('*/*.png')})
page = ['# Screenshots of Noor Daily', '', 'Taken in a browser at the size of a phone.', '']
for name in names:
    cells = []
    for mode in ('dark', 'light'):
        picture = source / mode / f'{name}.png'
        if not picture.exists():
            continue
        (target / mode).mkdir(parents=True, exist_ok=True)
        Image.open(picture).convert('RGB').save(target / mode / f'{name}.jpg', quality=90, optimize=True)
        cells.append(f'<img src="{mode}/{name}.jpg" width="260" alt="{name[3:]}, {mode}">')
    page += [f'## {name[3:].replace("-", " ").capitalize()}', '', ' '.join(cells), '']
(target / 'README.md').write_text('\n'.join(page))
