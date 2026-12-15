"""The Foundry family review sheet: every model's views at the same scale, then the game.

python3 tools/art_src/ships/compare_family.py  ->  docs/art/ships/foundry_family.png (3x)
Needs the snapshots build/snapshots/st_<ship>_<view>_<layer>/frame00000039.png
(tools/snapshot.sh ... -- --screen=aboard --board=<ship> --view=<view> --layer=<layer>).
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'mock_ship_views'))
from kit import Img, load, ROOT  # noqa: E402

MODELS = [('dray', 'FOUNDRY DRAY  light freighter'), ('courser', 'FOUNDRY COURSER  fast packet'),
          ('cob', 'FOUNDRY COB  ore tender')]
SHOTS = [('molly', 'ship', 0, 'COURSER SHIP outside'), ('molly', 'ship', 1, 'bridge deck'),
         ('molly', 'ship', 2, 'main deck'), ('molly', 'nav', 0, 'COURSER NAV'),
         ('hearth', 'ship', 0, 'DRAY SHIP tab'), ('ember', 'ship', 0, 'COB SHIP tab'),
         ('ember', 'nav', 0, 'COB NAV')]
G = 10


def v(m, n):
    return load(os.path.join(HERE, m, 'preview', n + '_1x.png'))


rows = []
for m, label in MODELS:
    side, top, front, rear = v(m, 'side'), v(m, 'top'), v(m, 'front'), v(m, 'rear')
    plan, bridge, nav, far = v(m, 'plan'), v(m, 'plan_bridge'), v(m, 'nav'), v(m, 'far')
    rows.append((label, [[side, top, front, rear], [plan, bridge, nav, far]]))
shots = []
for s, view, layer, label in SHOTS:
    p = os.path.join(ROOT, 'build/snapshots/st_%s_%s_%d/frame00000039.png' % (s, view, layer))
    shots.append((label, load(p)))

W = max(G + sum(i.w + G for i in r) for _, rr in rows for r in rr)
W = max(W, G + sum(i.w + G for _, i in shots))
H = 14
for _, rr in rows:
    H += 12 + sum(max(i.h for i in r) + G for r in rr)
H += 12 + max(i.h for _, i in shots) + G
im = Img(W, H, 'NIGHT')
y = 4
im.text('THE FOUNDRY FAMILY  same pixel scale', G, y, 'GOLD')
y += 14
for label, rr in rows:
    im.text(label, G, y, 'CREAM')
    y += 12
    for r in rr:
        x = G
        for i in r:
            im.paste(i, x, y)
            x += i.w + G
        y += max(i.h for i in r) + G
im.text('IN THE GAME', G, y, 'CREAM')
y += 12
x = G
for label, i in shots:
    im.paste(i, x, y)
    x += i.w + G
im.save(os.path.join(ROOT, 'docs/art/ships/foundry_family.png'), 3)
print('docs/art/ships/foundry_family.png', W * 3, H * 3)
