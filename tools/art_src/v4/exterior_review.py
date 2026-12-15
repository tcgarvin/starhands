"""The port exteriors side by side (docs/art/locations.md, "The review").

  python3 tools/art_src/v4/exterior_review.py <port>

This port's exterior first, then every other port_<id>.png in game/art/space, at 1x in colour
and greyscale, then the same row at a quarter size. Prints each one's mean value. Writes
docs/art/<port>/exteriors.png. A review sheet, not game art (greyscale and quarter size are
off-palette on purpose).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix  # noqa: E402
from v3.canvas import ROOT  # noqa: E402
from v4.location_review import grey, quarter, tile, lum, BG  # noqa: E402

SPACE = Path(ROOT)/'game/art/space'


def on_bg(img):
    return [[p if p[3] else BG for p in row] for row in img]


def mean(img):
    vals = [lum(p) for row in img for p in row if p[3]]
    return sum(vals)/max(1, len(vals))


def main(port):
    ids = [port] + sorted(p.stem[5:] for p in SPACE.glob('port_*.png')
                          if not p.stem.endswith('_front') and p.stem[5:] != port)
    full, small = [], []
    for p in ids:
        img = pix.read(SPACE/('port_%s.png' % p))
        print('%-12s %dx%d mean value %5.1f' % (p, len(img[0]), len(img), mean(img)))
        img = on_bg(img)
        full += [tile(p, img), tile('grey', grey(img))]
        small += [quarter(img), quarter(grey(img))]
    sheet = pix.vstack([pix.hstack(full), pix.hstack(small)], gap=12)
    target = Path(ROOT)/'docs/art'/port/'exteriors.png'
    target.parent.mkdir(parents=True, exist_ok=True)
    pix.write(target, sheet)
    print(target)


if __name__ == '__main__':
    main(sys.argv[1])
