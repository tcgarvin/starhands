"""The motion layer's art: hand-drawn frames for a painting's moving parts.

Writes no pixels of its own. Astra draws the frames; this crops, checks and packs.

  python3 tools/art_src/motion/motion.py crop <painting> <prop> x y w h
      Writes <painting>/<prop>.base.txt: the painting's pixels there as letters,
      a starting point to draw frames over, and adds any new colours to key.txt.
  python3 tools/art_src/motion/motion.py build <painting>
      Checks every <prop>.txt named in props.json and packs them into
      game/art/motion/<painting>.png with the sidecar <painting>.json.

<painting> is the painting's key: brassmoor_noodles (art/rooms) or
foundry_tug/deck_helm (art/ships). Its source folder is tools/art_src/motion/<painting>/.

A frame file starts with "w h frames", then the frames one after another,
h rows each. '.' is transparent (the painting shows through), spaces are
ignored, '#' starts a comment line. key.txt maps letters to Spacehands colour names.

props.json lists the props in order, each with its file's id and the
behaviour (game/ui/motion.gd): at, ms, play, every, when, clock, layer, rest.
Size and frame count come from the frame file.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(HERE, '..', 'mock_ship_views'))
sys.path.insert(0, os.path.join(HERE, '..', 'v4'))
from kit import RGB  # noqa: E402
import pix  # noqa: E402

LETTERS = 'vndsihmupecatrbgGCBoEfFwWRPqQ' + 'jklxyzADHIJKLMNOSTUVXYZ0123456789@$%&*+=?!<>~^'
NAME_OF = {v[:3]: k for k, v in RGB.items()}


def painting_png(key):
    for d in ('rooms', 'ships', 'space'):
        for name in (key, key + '_lit'):   # named rooms: workshop -> workshop_lit
            p = os.path.join(ROOT, 'game/art', d, name + '.png')
            if os.path.exists(p):
                return p
    sys.exit('no painting %s under game/art/rooms or game/art/ships' % key)


def src_dir(key):
    return os.path.join(HERE, key)


def read_key(d):
    key = {}
    p = os.path.join(d, 'key.txt')
    if os.path.exists(p):
        for line in open(p):
            line = line.split('#')[0].split()
            if len(line) == 2:
                key[line[0]] = line[1]
    return key


def write_key(d, key):
    with open(os.path.join(d, 'key.txt'), 'w') as f:
        f.write('# letter  Spacehands colour\n')
        for k, v in key.items():
            f.write('%s %s\n' % (k, v))


def default_key():
    from rooms import INK
    return dict(INK)


def crop(key, prop, x, y, w, h):
    d = src_dir(key)
    os.makedirs(d, exist_ok=True)
    k = read_key(d) or default_key()
    by_name = {v: c for c, v in k.items()}
    img = pix.read(painting_png(key))
    rows = []
    for j in range(y, y + h):
        r = ''
        for i in range(x, x + w):
            px = img[j][i]
            if px[3] == 0:
                r += '.'
                continue
            name = NAME_OF.get(tuple(px[:3]))
            if name is None:
                sys.exit('pixel %d,%d is off palette: %r' % (i, j, px))
            if name not in by_name:
                free = [c for c in LETTERS if c not in k]
                k[free[0]] = name
                by_name[name] = free[0]
            r += by_name[name]
        rows.append(r)
    write_key(d, k)
    out = os.path.join(d, prop + '.base.txt')
    with open(out, 'w') as f:
        f.write('%d %d 1\n' % (w, h))
        f.write('# %s at %d,%d in %s\n' % (prop, x, y, key))
        f.write('\n'.join(rows) + '\n')
    print(out)


def read_frames(path, key):
    lines = [l.rstrip('\n') for l in open(path)]
    lines = [l for l in lines if l.strip() and not l.lstrip().startswith('#')]
    w, h, n = map(int, lines[0].split()[:3])
    rows = [l.replace(' ', '').replace('\t', '') for l in lines[1:]]
    bad = 0
    if len(rows) != h * n:
        print('%s: %d rows, expected %d (%d frames of %d)' % (os.path.basename(path), len(rows), h * n, n, h))
        bad += 1
    for j, r in enumerate(rows):
        if len(r) != w:
            print('%s: frame %d row %d is %d wide, header says %d' % (os.path.basename(path), j // h, j % h + 1, len(r), w))
            bad += 1
        for ch in set(r) - set(key) - {'.'}:
            print('%s: frame %d row %d uses %r, not in key.txt' % (os.path.basename(path), j // h, j % h + 1, ch))
            bad += 1
    frames = []
    for f in range(n):
        fr = []
        for j in range(h):
            r = rows[f * h + j] if f * h + j < len(rows) else ''
            fr.append([RGB[key[c]] if c in key else (0, 0, 0, 0) for c in r.ljust(w, '.')[:w]])
        frames.append(fr)
    return w, h, frames, bad


def build(key):
    d = src_dir(key)
    k = read_key(d)
    for c, v in k.items():
        if v not in RGB:
            print('key.txt: %s %s is not a Spacehands colour' % (c, v))
    spec = json.load(open(os.path.join(d, 'props.json')))
    packed = []
    bad = 0
    for p in spec['props']:
        w, h, frames, b = read_frames(os.path.join(d, p['id'] + '.txt'), k)
        bad += b
        packed.append((p, w, h, frames))
    if bad:
        sys.exit('%d problems; nothing written' % bad)
    W = max(w * len(fr) for _, w, _, fr in packed)
    H = sum(h for _, _, h, _ in packed)
    atlas = pix.blank(W, H)
    props = []
    y = 0
    for p, w, h, frames in packed:
        for i, fr in enumerate(frames):
            pix.paste(atlas, fr, i * w, y)
        q = dict(p)
        q.update(size=[w, h], frames=len(frames), src=[0, y])
        props.append(q)
        y += h
    out = os.path.join(ROOT, 'game/art/motion', key)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    pix.write(out + '.png', atlas)
    with open(out + '.json', 'w') as f:
        json.dump(dict(texture=key + '.png', props=props), f, indent=1)
        f.write('\n')
    print('%s.png  %dx%d, %d props' % (out, W, H, len(props)))


if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['crop'] and len(a) == 7:
        crop(a[1], a[2], *map(int, a[3:]))
    elif a[:1] == ['build'] and len(a) == 2:
        build(a[1])
    else:
        sys.exit(__doc__)
