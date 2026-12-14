"""Comparison sheet for the sky landmarks (docs/art/locations.md review).

python3 tools/art_src/space/sky/sheet.py <nav frames...> --chart <chart frame> <out.png>
Rows: the six at 2x in colour, greyscale, solid silhouettes; distance sizes
and chart marks; NAV along a voyage (frames given); the chart.
"""
import os
import sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'v3'))
import pix  # noqa: E402

BG = (10, 12, 30, 255)
P = os.path.join(HERE, 'preview')
MAIN = ['lamp', 'steam_near', 'veil_near', 'tallow_3', 'wheel', 'needle']
MORE = ['steam_far', 'veil_far', 'tallow_2', 'tallow_1'] + ['chart_' + n for n in ['lamp', 'steam', 'veil', 'tallow', 'wheel', 'needle']]


def one(n):
    return pix.read(os.path.join(P, n + '_1x.png'))


def grey(img):
    return [[(int(.299 * r + .587 * g + .114 * b),) * 3 + (a,) for r, g, b, a in row] for row in img]


def sil(img):
    return [[(10, 12, 30, 255) if a else (220, 214, 196, 255) for r, g, b, a in row] for row in img]


args = sys.argv[1:]
out = args.pop()
ci = args.index('--chart')
chart = args[ci + 1]
navs = args[:ci]
main = [one(n) for n in MAIN]
rows = [
    pix.scale(pix.hstack(main, 6, BG), 2),
    pix.scale(pix.hstack([grey(m) for m in main], 6, (24, 24, 24, 255)), 2),
    pix.scale(pix.hstack([sil(m) for m in main], 6, (220, 214, 196, 255)), 2),
    pix.scale(pix.hstack([one(n) for n in MORE], 6, BG), 2),
    pix.scale(pix.hstack([pix.crop(pix.read(f), 0, 0, 184, 112) for f in navs], 4), 2),
]
c = pix.read(chart)
img = pix.vstack(rows, 8)
pix.write(out, pix.hstack([img, pix.scale(c, 2) if len(c) * 2 <= len(img) else c], 8))
