"""The location review sheet (docs/art/locations.md, "The review").

  python3 tools/art_src/v4/location_review.py <port>

For each slot, the port's painting beside every other port's painting of the same slot, at 1x
in colour and in greyscale, then the same row at a quarter size (box-averaged, so it reads like a
squint). A last row puts the port's own three venues side by side. Prints each painting's mean
value so the ports can be compared in numbers too. Writes docs/art/<port>/review.png.
This is a review sheet, not game art: the quarter size and greyscale are off-palette on purpose.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix  # noqa: E402
from v3.canvas import ROOT  # noqa: E402
from v4.venues import letters  # noqa: E402
from v3.canvas import Canvas  # noqa: E402

LOC = Path(ROOT)/'game/data/locations'
ROOMS = Path(ROOT)/'game/art/rooms'
SLOTS = ['social', 'ships', 'trade']
BG = (24, 24, 32, 255)


def paintings():
    """{port: {slot: (venue name, image)}} for every venue whose real painting exists."""
    out = {}
    for f in sorted(LOC.glob('*.json')):
        d = json.loads(f.read_text())
        for slot, v in d.get('venues', {}).items():
            png = ROOMS/(str(v.get('art', ''))+'.png')
            if v.get('art') and png.exists():
                out.setdefault(f.stem, {})[slot] = (v['name'], pix.read(png))
    return out


def lum(p):
    return round(.299*p[0]+.587*p[1]+.114*p[2])


def grey(img):
    return [[(lum(p),)*3+(255,) for p in row] for row in img]


def quarter(img):
    h, w = len(img)//4, len(img[0])//4
    out = []
    for y in range(h):
        row = []
        for x in range(w):
            px = [img[4*y+j][4*x+i] for j in range(4) for i in range(4)]
            row.append(tuple(sum(p[k] for p in px)//16 for k in range(3))+(255,))
        out.append(row)
    return out


def mean_value(img):
    vals = [lum(p) for row in img[:240] for p in row]
    return sum(vals)/len(vals)


def label(text, w):
    c = Canvas(w, 12, 'NIGHT')
    letters(c, 3, 4, ''.join(ch if ch.isalnum() else ' ' for ch in text.upper())[:w//4-1], 'B')
    return c.img()


def tile(title, img):
    return pix.vstack([label(title, len(img[0])), img], gap=2, bg=BG)


def main(port):
    art = paintings()
    if port not in art:
        sys.exit('no paintings for %s' % port)
    rows = []
    for slot in SLOTS:
        if slot not in art[port]:
            continue
        group = [(port, *art[port][slot])] + [(p, *v[slot]) for p, v in art.items() if p != port and slot in v]
        full, small = [], []
        for p, name, img in group:
            print('%-10s %-8s %-18s mean value %5.1f' % (p, slot, name, mean_value(img)))
            full += [tile('%s %s' % (p, name), img), tile('grey', grey(img))]
            small += [quarter(img), quarter(grey(img))]
        rows += [pix.hstack(full), pix.hstack(small)]
    rows.append(pix.hstack([tile('%s %s' % (port, n), img) for n, img in art[port].values()]))
    sheet = pix.vstack(rows, gap=12)
    target = Path(ROOT)/'docs/art'/port/'review.png'
    target.parent.mkdir(parents=True, exist_ok=True)
    pix.write(target, sheet)
    print(target)


if __name__ == '__main__':
    main(sys.argv[1])
