"""Hand-drawn ship grids: check and preview. Writes no pixels of its own.

python3 tools/art_src/ships/grid.py <hull_dir> [view ...]

A grid file has a header line "w h" and then h rows of w characters. Spaces
are ignored, and '.' is transparent. key.txt maps each letter to a
Spacehands 96 colour name, one "letter NAME" per line. A view may add its own
letters in <view>.key (port_<id>.key also serves port_<id>_front), using only
letters key.txt leaves free: @ , : ; < > / | { } [ ] ( ) _ -
Writes <hull_dir>/preview/<view>.png (4x, with a numbered ruler) and
<view>_1x.png, and prints every problem it finds.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'mock_ship_views'))
from kit import Img, RGB  # noqa: E402


def read_key(d, view=None):
    """key.txt, plus the view's own extra letters, if it has them: port_<id>.key
    (shared by port_<id> and port_<id>_front). An extra key may only add letters
    key.txt doesn't use, so ports drawn at the same time never collide."""
    key = _read_key_file(os.path.join(d, 'key.txt'))
    if view:
        extra = os.path.join(d, view[:-6] if view.endswith('_front') else view) + '.key'
        if os.path.exists(extra):
            for ch, name in _read_key_file(extra).items():
                if ch in key:
                    print('%s: %r is already in key.txt (%s)' % (os.path.basename(extra), ch, key[ch]))
                    continue
                key[ch] = name
    return key


def _read_key_file(path):
    key = {}
    for n, line in enumerate(open(path), 1):
        line = line.split('#')[0].split()
        if not line:
            continue
        if len(line) != 2 or len(line[0]) != 1:
            print('%s:%d: expected "letter NAME"' % (os.path.basename(path), n))
            continue
        if line[1] not in RGB:
            print('%s:%d: %s is not in Spacehands 96' % (os.path.basename(path), n, line[1]))
        key[line[0]] = line[1]
    return key


def read_grid(path, key):
    lines = [l.rstrip('\n') for l in open(path)]
    lines = [l for l in lines if l.strip() and not l.lstrip().startswith('#')]
    w, h = map(int, lines[0].split()[:2])
    rows, bad = [], 0
    for n, l in enumerate(lines[1:], 2):
        r = l.replace(' ', '').replace('\t', '')
        if len(r) != w:
            print('%s: row %d (line %d) is %d wide, header says %d' % (os.path.basename(path), len(rows) + 1, n, len(r), w))
            bad += 1
        for ch in set(r) - set(key) - {'.'}:
            print('%s: row %d uses %r, which is not in key.txt' % (os.path.basename(path), len(rows) + 1, ch))
            bad += 1
        rows.append(r.ljust(w, '.')[:w])
    if len(rows) != h:
        print('%s: %d rows, header says %d' % (os.path.basename(path), len(rows), h))
    return w, h, rows, bad


def preview(d, view, key):
    w, h, rows, bad = read_grid(os.path.join(d, view + '.txt'), key)
    one = Img(w, h, None)
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in key and key[ch] in RGB:
                one.p(x, y, key[ch])
    out = os.path.join(d, 'preview')
    os.makedirs(out, exist_ok=True)
    one.save(os.path.join(out, view + '_1x.png'))
    # 4x on a dark ground with a ruler every 8 px, numbered every 16
    pad = 10
    big = Img(w + pad * 2, h + pad * 2, 'NIGHT')
    for x in range(0, w + 1, 8):
        big.vl(pad + x, 0, pad - 2, 'HAZE' if x % 16 == 0 else 'SLATE')
        big.vl(pad + x, pad + h + 2, pad - 2, 'HAZE' if x % 16 == 0 else 'SLATE')
    for y in range(0, h + 1, 8):
        big.hl(0, pad + y, pad - 2, 'HAZE' if y % 16 == 0 else 'SLATE')
        big.hl(pad + w + 2, pad + y, pad - 2, 'HAZE' if y % 16 == 0 else 'SLATE')
    big.paste(one, pad, pad)
    # silhouette in solid black beside it, on light ground
    sil = Img(w + pad * 2, h + pad * 2, 'BONE')
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch != '.':
                sil.p(pad + x, pad + y, 'VOID')
    both = Img(big.w * 2 + 4, big.h, 'VOID')
    both.paste(big, 0, 0); both.paste(sil, big.w + 4, 0)
    both.save(os.path.join(out, view + '.png'), 4)
    return w, h, bad


if __name__ == '__main__':
    d = sys.argv[1]
    views = sys.argv[2:] or [f[:-4] for f in sorted(os.listdir(d)) if f.endswith('.txt') and f not in ('key.txt', 'landmarks.txt')]
    for v in views:
        w, h, bad = preview(d, v, read_key(d, v))
        print('%s: %dx%d, %s' % (v, w, h, 'ok' if not bad else '%d problems' % bad))
