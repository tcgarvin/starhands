"""The location review sheet (docs/art/locations.md, "The review").

  python3 tools/art_src/v4/location_sheet.py <port> [other ports ...]

For each slot: this port's venue beside the same slot at every other port
that has real art, at 1x in colour and greyscale; then all venues at a
quarter size; then the port exteriors. Each tile carries its mean grey
value (0-255). Writes docs/art/<port>/compare.png (2x) and prints the
values. Greyscale tiles are for review only: this sheet is not game art.
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix  # noqa: E402
from v3.canvas import Canvas, ROOT  # noqa: E402
from v4.venues import letters  # noqa: E402

ROOMS = Path(ROOT)/'game/art/rooms'
SPACE = Path(ROOT)/'game/art/space'
SLOTS = {
    'social': {'brassmoor': 'brassmoor_noodles', 'sunstead': 'sunstead_table'},
    'ships': {'brassmoor': 'brassmoor_docks', 'sunstead': 'sunstead_terrace'},
    'trade': {'brassmoor': 'brassmoor_freight', 'sunstead': 'sunstead_seed'},
}
BG = (17, 23, 53, 255)


def grey(img):
    return [[(lambda v: (v, v, v, a))(round(.299*r+.587*g+.114*b)) if a else BG
             for r, g, b, a in row] for row in img]


def mean(img):
    vals = [.299*r+.587*g+.114*b for row in img for r, g, b, a in row if a]
    return round(sum(vals)/max(1, len(vals)))


def shrink(img, k=4):
    """Quarter size by averaging (review only)."""
    h, w = len(img)//k, len(img[0])//k
    out = []
    for y in range(h):
        row = []
        for x in range(w):
            px = [img[y*k+j][x*k+i] for j in range(k) for i in range(k)]
            op = [p for p in px if p[3]] or [BG]
            row.append(tuple(sum(p[c] for p in op)//len(op) for c in range(3))+(255,))
        out.append(row)
    return out


def label(text, w, key='m'):
    c = Canvas(w, 10, 'NIGHT')
    letters(c, 1, 2, text.upper()[:w//4], key)
    return c.img()


def tile(img, text):
    w = len(img[0])
    return pix.vstack([label(text, w), img], gap=2, bg=BG)


def row(tiles):
    return pix.hstack(tiles, gap=8, bg=BG)


def find(name, roots=(ROOMS, SPACE)):
    for r in roots:
        p = r/(name+'.png')
        if p.exists():
            return pix.read(p)
    return None


def sheet(port):
    rows, report = [], []
    for slot, ports in SLOTS.items():
        mine = find(ports.get(port, ''))
        if mine is None:
            continue
        colour, mono = [], []
        for p, name in [(port, ports[port])]+[(p, n) for p, n in ports.items() if p != port]:
            img = find(name)
            if img is None:
                continue
            m = mean(img[:240])
            report.append('%-8s %-20s mean grey %3d' % (slot, name, m))
            colour.append(tile(img, '%s %d' % (p, m)))
            mono.append(tile(grey(img), '%s grey' % p))
        rows.append(row(colour+mono))
    small = []
    for ports in SLOTS.values():
        for p, name in ports.items():
            img = find(name)
            if img is not None:
                small.append(tile(shrink(img), p[:13]))
    rows.append(row(small))
    ext = []
    for p in ['brassmoor', 'kettle', port]:
        img = find('port_'+p, (SPACE,))
        if img is not None:
            ext.append(tile(img, p))
            ext.append(tile(grey(img), 'grey %d' % mean(img)))
    if ext:
        rows.append(row(ext))
    out = pix.vstack(rows, gap=12, bg=BG)
    target = Path(ROOT)/'docs/art'/port/'compare.png'
    target.parent.mkdir(parents=True, exist_ok=True)
    pix.write(target, pix.scale(out, 2))
    print('\n'.join(report))
    print('wrote', target)


if __name__ == '__main__':
    sheet(sys.argv[1] if len(sys.argv) > 1 else 'sunstead')
