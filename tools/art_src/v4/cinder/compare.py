"""The location review sheet (docs/art/locations.md, "The review") for Cinder Cut.

python3 tools/art_src/v4/cinder/compare.py  ->  docs/art/cinder/comparison.png

One row per slot (social, ships, trade): every port's painting of that slot that exists, Cinder
Cut last, at 1x in colour, then the same row in greyscale, then a quarter-size strip in colour
and greyscale. Placeholders (recolours) are not shown. Last, Cinder Cut's three venues side by side
and its port seen from space beside the other ports. Written at 2x. Greyscale is OKLab lightness,
so it is off-palette on purpose: this sheet is a review document, not game art.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]))
from v3 import pix  # noqa: E402
from v3.canvas import Canvas, ROOT  # noqa: E402
from v4.venues import letters  # noqa: E402

ROOMS = Path(ROOT)/'game/art/rooms'
SPACE = Path(ROOT)/'game/art/space'
BG = (14, 12, 16, 255)
PORTS = [('brassmoor', 'BRASSMOOR'), ('kettle', 'KETTLE REACH'), ('sunstead', 'SUNSTEAD'),
         ('cinder', 'CINDER CUT')]
SLOTS = {
    'social': {'brassmoor': 'brassmoor_noodles', 'kettle': 'kettle_cantina',
               'sunstead': 'sunstead_table', 'cinder': 'cinder_lamproom'},
    'ships': {'brassmoor': 'brassmoor_docks', 'kettle': 'kettle_dock',
              'sunstead': 'sunstead_terrace', 'cinder': 'cinder_mouth'},
    'trade': {'brassmoor': 'brassmoor_freight', 'kettle': 'kettle_coop',
              'sunstead': 'sunstead_seed', 'cinder': 'cinder_assay'},
}


def art_for(port, slot):
    """The real painting for a port's slot, from its location json when it names one."""
    import json
    j = Path(ROOT)/'game/data/locations'/(port+'.json')
    name = SLOTS[slot][port]
    if j.exists():
        v = json.loads(j.read_text()).get('venues', {}).get(slot, {})
        name = v.get('art', name)
    p = ROOMS/(name+'.png')
    return p if p.exists() else None


def grey(img):
    from v3.ramps import lightness  # noqa: F401  (same formula, on raw rgb)
    out = []
    for row in img:
        r2 = []
        for (r, g, b, a) in row:
            if a == 0:
                r2.append(BG)
                continue
            def lin(v):
                v /= 255
                return v/12.92 if v <= 0.04045 else ((v+0.055)/1.055)**2.4
            R, G, B = lin(r), lin(g), lin(b)
            l = (0.4122214708*R+0.5363325363*G+0.0514459929*B)**(1/3)
            m = (0.2119034982*R+0.6806995451*G+0.1073969566*B)**(1/3)
            s = (0.0883024619*R+0.2817188376*G+0.6299787005*B)**(1/3)
            L = 0.2104542553*l+0.7936177850*m-0.0040720468*s
            v = max(0, min(255, round(L*255)))
            r2.append((v, v, v, 255))
        out.append(r2)
    return out


def quarter(img):
    """Quarter size (every 4th pixel: what a glance at a thumbnail shows)."""
    return [row[::4] for row in img[::4]]


def mean_value(img):
    g = grey(img)
    vals = [p[0] for row in g for p in row[:]]
    return sum(vals)/len(vals)


def label(text, w, key='m'):
    c = Canvas(w, 11, 'SABLE')
    letters(c, 2, 3, text, key)
    return c.img()


def blank(w, h):
    return [[BG]*w for _ in range(h)]


def hstack(imgs, gap=6):
    h = max(len(i) for i in imgs)
    w = sum(len(i[0]) for i in imgs)+gap*(len(imgs)-1)
    out = blank(w, h)
    x = 0
    for i in imgs:
        pix.paste(out, i, x, 0)
        x += len(i[0])+gap
    return out


def vstack(imgs, gap=6):
    w = max(len(i[0]) for i in imgs)
    out = []
    for n, i in enumerate(imgs):
        for row in i:
            out.append(row+[BG]*(w-len(row)))
        if n < len(imgs)-1:
            out.extend(blank(w, gap))
    return out


def titled(img, text, key='m'):
    return vstack([label(text, len(img[0]), key), img], 2)


def main():
    blocks = [label('CINDER CUT  REVIEW SHEET   SAME SLOT AT EVERY PORT  1X  GREY  QUARTER', 560, 'B')]
    for slot in ('social', 'ships', 'trade'):
        have = [(p, t, art_for(p, slot)) for p, t in PORTS]
        have = [(p, t, f) for p, t, f in have if f]
        imgs = [(p, t, pix.read(f)) for p, t, f in have]
        colour = hstack([titled(i, '%s %d' % (t, round(mean_value(i))), 'R' if p == 'cinder' else 'm')
                         for p, t, i in imgs])
        greys = hstack([titled(grey(i), t, 'm') for p, t, i in imgs])
        small = hstack([hstack([quarter(i), quarter(grey(i))], 2) for _, _, i in imgs], 14)
        blocks.append(label(slot.upper(), 120, 'B'))
        blocks.extend([hstack([colour, greys], 18), small])
    sib = [pix.read(ROOMS/(n+'.png')) for n in ('cinder_lamproom', 'cinder_mouth', 'cinder_assay')
           if (ROOMS/(n+'.png')).exists()]
    if sib:
        blocks.append(label('CINDER CUT SIBLINGS', 160, 'B'))
        blocks.append(hstack(sib))
        blocks.append(hstack([quarter(i) for i in sib], 4))
    ports = [p for p in ('port_brassmoor', 'port_kettle', 'port_sunstead', 'port_cinder')
             if (SPACE/(p+'.png')).exists()]
    if ports:
        blocks.append(label('FROM SPACE', 100, 'B'))
        imgs = [pix.read(SPACE/(p+'.png')) for p in ports]
        imgs = [[[px if px[3] else (8, 9, 22, 255) for px in row] for row in i] for i in imgs]
        blocks.append(hstack(imgs+[grey(i) for i in imgs], 10))
    sheet = vstack(blocks, 8)
    target = Path(ROOT)/'docs/art/cinder/comparison.png'
    target.parent.mkdir(parents=True, exist_ok=True)
    pix.write(target, pix.scale(sheet, 2))
    print(target)


if __name__ == '__main__':
    main()
