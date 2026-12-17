"""Berth close-up review sheet (docs/art/locations.md review): every port's dock with a hull
moored (nose at back, centreline 88), cropped to the SHIP picture, at 1x, quarter size and grey.
python3 tools/art_src/space/dock/review/sheet.py [hull=dray] [out=docs/art/docks/comparison.png]"""
import os, re, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../../../..'))
sys.path.insert(0, os.path.join(ROOT, 'tools/art_src/v3'))
import pix  # noqa
IDS = 'brassmoor kettle sunstead cinder milkglass bramblewick lastpost bellweather stitch undertow'.split()
hull = sys.argv[1] if len(sys.argv) > 1 else 'dray'
out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, 'docs/art/docks/comparison.png')
top = pix.read(os.path.join(ROOT, 'game/art/ships/%s/top.png' % hull))
hw, hh = len(top[0]), len(top)
W, H = 180, 140
def one(k):
    back = int(re.search(r'# back (\d+)', open(os.path.join(ROOT, 'tools/art_src/space/dock/dock_%s.txt' % k)).read()).group(1))
    cx = back - hw // 2
    img = pix.blank(W, H, (10, 10, 20, 255))
    ox, oy = W // 2 - cx, H // 2 - 88
    pix.paste(img, pix.read(os.path.join(ROOT, 'game/art/space/dock_%s.png' % k)), ox, oy)
    pix.paste(img, top, W // 2 - hw // 2, H // 2 - hh // 2)
    pix.paste(img, pix.read(os.path.join(ROOT, 'game/art/space/dock_%s_front.png' % k)), ox, oy)
    return img
def grey(img):
    return [[(int(.3*r+.59*g+.11*b),)*3 + (a,) for r, g, b, a in row] for row in img]
def quarter(img):
    return [row[::4] for row in img[::4]]
ims = [one(k) for k in IDS]
big = pix.vstack([pix.hstack(ims[:5], 4), pix.hstack(ims[5:], 4)], 4)
small = pix.hstack([pix.vstack([quarter(i), grey(quarter(i)), grey(i)[::2] and [r[::2] for r in grey(i)[::2]]], 2) for i in ims], 4)
pix.write(out, pix.vstack([pix.scale(big, 2), pix.scale(small, 2)], 6))
print(out)
