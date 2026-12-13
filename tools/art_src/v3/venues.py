"""Brassmoor's three venues (art direction v3), one painting each.

Run from the repo root:  python3 tools/art_src/v3/venues.py [outdir]
Writes game/art/rooms/brassmoor_{noodles,docks,freight}.png and .json.

Every painting is 216x264, bottom-anchored. It must compose when only the
bottom 160 px show (180x320 phones), and its bottom 24 px (y 240-263) is a
calm backing band for the three code-drawn navigation buttons.

- Noodle Bar: intimate, 32x40 crew at the floor (feet in the json).
- Docks, Freight Exchange: architectural scale; code-drawn crowd specks
  (about 3x6 px) walk the "lanes" in the json.

JSON: {"feet": [[x, y], ...]   x in the 180 design frame, y in the painting
       "crowd": [[facing, action], ...]   one per foot, player first
       "lanes": [[x0, x1, y], ...]}  speck walk lines, x in the 216 frame
"""
import json
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
from canvas import Canvas, UP, DOWN, WARM, ROOT  # noqa: E402
import chars  # noqa: E402
from rooms import floor_plane, cylinder_v, cylinder_h, elbow, porthole, space_view  # noqa: E402

W, H = 216, 264
PAD = 18
BAND = 240          # y where the button backing band starts


def bake(c, look, foot_x, foot_y, frame='idle', flip=False, dim=False):
    """Paint a crew member into the picture (for people who stand behind
    painted things, like the cook behind the counter)."""
    g = chars.compose(look, frame)
    r = chars.ramps_for(look)
    for j, row in enumerate(g):
        for i, cell in enumerate(row):
            if cell is None:
                continue
            x = foot_x - 16 + (31 - i if flip else i)
            col = r[cell[0]][cell[1]]
            if dim and cell[0] != 'eye':
                col = DOWN.get(col, col)
            c.p(x, foot_y - 39 + j, col)


def band(c, kind):
    """The calm backing band under the nav buttons."""
    if kind == 'counter':
        c.r(0, BAND, W, H - BAND, 'ESPRESSO')
        c.hl(0, BAND, W, 'CHESTNUT')
        for x in range(0, W, 36):
            c.vl(x, BAND + 2, H - BAND - 2, 'UMBER')
        c.hl(0, H - 6, W, 'RUST')
        c.hl(0, H - 5, W, 'BRASS')
        c.hl(0, H - 4, W, 'RUST')
        c.r(0, H - 3, W, 3, 'UMBER')
    else:
        c.r(0, BAND, W, H - BAND, 'NIGHT')
        c.hl(0, BAND, W, 'SLATE')
        c.hl(0, BAND + 1, W, 'DUSK')
        for x in range(8, W, 24):
            c.p(x, BAND + 4, 'SLATE')
        c.r(0, H - 3, W, 3, 'VOID')


def lantern(c, x, y, col='RED', lit=True):
    """A round paper lantern: core, then one solid halo band on the wall."""
    if lit:
        c.remap_fn(lambda u, v: math.hypot(u + .5 - x, v + .5 - y) < 9, WARM)
    c.vl(x, y - 9, 5, 'UMBER')
    c.ell(x, y, 4, 4.5, 'WINE' if col == 'RED' else 'BRASS')
    c.ell(x - .5, y - .5, 3, 3.5, col)
    c.p(int(x) - 2, int(y) - 2, 'CREAM' if col != 'RED' else 'PEACH')
    c.hl(int(x) - 2, int(y) - 4, 4, 'UMBER')
    c.hl(int(x) - 2, int(y) + 4, 4, 'UMBER')
    c.p(int(x), int(y) + 6, 'GOLD')


# ================================================================ noodle bar
NOODLE_FEET = [[120, 220], [34, 214], [62, 216], [150, 213]]
NOODLE_CROWD = [[-1, 'idle'], [1, 'work'], [-1, 'idle'], [-1, 'idle']]


def noodles():
    c = Canvas(W, H, 'PLUM')
    vp = (108, 120)
    # ceiling: a warm vault of wooden ribs over plum
    c.r(0, 0, W, 24, 'UMBER')
    for x in range(-10, W + 10, 18):
        for y in range(0, 24):
            xx = x + round((108 - x) * (y / 24) * 0.25)
            c.p(xx, y, 'ESPRESSO')
            c.p(xx + 1, y, 'CHESTNUT' if y < 20 else 'ESPRESSO')
    for x in range(W):
        y = 22 + round(((x + .5 - 108) / 108) ** 2 * -8)
        c.r(x, y, 1, 3, 'ESPRESSO')
        c.p(x, y, 'SIENNA')
    # back wall: plum panels, a wainscot of dark wood
    c.r(0, 25, W, 160, 'PLUM')
    for x in range(4, W, 28):
        c.vl(x, 25, 110, 'UMBER')
        c.vl(x + 1, 25, 110, 'MAUVE')
    # the dominant curve: a great round window onto the ring, behind the bar
    wx, wy, wr = 140, 76, 40
    c.ell(wx, wy, wr + 3, wr + 3, 'UMBER')
    c.ell(wx, wy, wr + 2, wr + 2, 'CHESTNUT')
    c.ell(wx, wy, wr, wr, 'VOID')
    rnd = random.Random(4)
    for _ in range(90):
        a, d = rnd.random() * 6.283, rnd.random() * wr
        c.p(wx + math.cos(a) * d, wy + math.sin(a) * d, rnd.choice(['SLATE', 'STEEL', 'DUSK']))
    # the ring outside, huge and pale, with tiny lit windows
    for x in range(wx - wr, wx + wr + 1):
        for j, col in enumerate(['HAZE', 'STEEL', 'STEEL', 'SLATE', 'SLATE', 'SLATE', 'DUSK', 'DUSK']):
            y = round(wy + 14 - (x - wx) * 0.35 + ((x - wx) / wr) ** 2 * 10) + j
            if math.hypot(x + .5 - wx, y + .5 - wy) < wr - .5:
                c.p(x, y, col)
        if x % 4 == 0:
            y = round(wy + 17 - (x - wx) * 0.35 + ((x - wx) / wr) ** 2 * 10)
            if math.hypot(x + .5 - wx, y + .5 - wy) < wr - 1:
                c.p(x, y, 'GOLD')
    # a tug passing outside
    c.stamp(wx - 26, wy - 16, {'a': 'COPPER', 'b': 'BRASS', 'c': 'CREAM', 'd': 'RUST'}, "..bbbb...\ndaaaaaaac\n.dddddd..")
    # window mullions: a cross, lit upper-left
    c.vl(wx, wy - wr, 2 * wr, 'ESPRESSO')
    c.hl(wx - wr, wy, 2 * wr, 'ESPRESSO')
    c.ring(wx, wy, wr - 1, wr, 'SIENNA')
    for y in range(wy - wr - 3, wy + wr + 4):
        for x in range(wx - wr - 3, wx + wr + 4):
            d = math.hypot(x + .5 - wx, y + .5 - wy)
            if wr + 1 <= d < wr + 3 and (x - wx) + (y - wy) < -10:
                c.p(x, y, 'SIENNA')
    # menu board on the left: dark slate, cream lines, a red stamp
    c.chamfer(16, 44, 74, 44, 3, 'UMBER')
    c.chamfer(18, 46, 70, 40, 2, 'SOOT')
    for k in range(5):
        y = 51 + k * 7
        c.hl(23, y, 30 + (k * 7) % 14, 'PALE')
        c.hl(23, y + 1, 18 + (k * 5) % 10, 'HAZE')
        c.r(76, y, 7, 2, 'GOLD')
    c.ell(72, 82, 3, 3, 'RED')
    # shelves with jars and bowls (the kitchen pass)
    for sy in (112, 128):
        c.r(10, sy, 196, 2, 'CHESTNUT')
        c.hl(10, sy, 196, 'SIENNA')
        c.remap(10, sy + 2, 196, 2, DOWN)
    for k in range(16):
        x = 14 + k * 12
        if 100 < x < 182 and False:
            continue
        col = ['CELADON', 'BONE', 'RED', 'GOLD', 'SEAFOAM', 'PALE'][k % 6]
        c.r(x, 105, 5, 7, col)
        c.hl(x, 105, 5, UP.get(col, col) if col in UP else 'BONE')
        c.vl(x + 4, 106, 6, DOWN.get(col, col))
        if k % 5 != 2:
            c.ell(x + 3, 125.5, 4 - (k % 3 == 0), 2.5, 'PALE' if k % 2 else 'BONE')
            c.hl(x, 124, 6, 'MIST')
    # lanterns along the vault
    for k, x in enumerate(range(20, W, 34)):
        lantern(c, x, 34 + (k % 2) * 5, 'RED' if k % 3 else 'GOLD')
    # two low shaded lamps inside the small-phone crop, warming the counter
    for lx2 in (43, 165):
        c.remap_fn(lambda x, y, lx2=lx2: ((x + .5 - lx2) / 26) ** 2 + ((y + .5 - 140) / 22) ** 2 <= 1 and 130 <= y < 160, WARM)
        c.vl(lx2, 25, 94, 'UMBER')
        c.stamp(lx2 - 4, 117, {'a': 'BRASS', 'b': 'GOLD', 'c': 'CREAM', 'd': 'RUST'}, "..dddd..\n.abbbba.\nabbbbbba\n.cccccc.")
    # back counter: the cook stands behind it (baked into the painting)
    cook = dict(skin=2, hair=0, style='crop', outfit='apron', colour=7, trousers=1, beard='moustache', hat='beanie')
    bake(c, cook, 82, 170, 'reach', flip=False)
    # the pot and its steam, the lamp over the pass
    c.r(96, 148, 18, 14, 'GUNMETAL')
    c.hl(96, 148, 18, 'STEEL')
    c.vl(96, 149, 13, 'HAZE')
    c.hl(95, 147, 20, 'MIST')
    for k, (sx, sy) in enumerate([(100, 144), (102, 140), (101, 136), (104, 131), (108, 143), (110, 138), (109, 133)]):
        c.p(sx, sy, 'PALE')
        c.p(sx + 1, sy - 1, 'MIST')
    c.r(160, 150, 26, 12, 'CHESTNUT')     # a stack of bowls and a ladle
    for k in range(3):
        c.ell(166 + k * 7, 152, 3, 1.5, 'BONE')
    # back counter: top plane, front face of dark wood with panels
    ct, cf = 160, 192
    c.r(0, ct, W, 4, 'SIENNA')
    c.hl(0, ct, W, 'PEACH')
    c.hl(0, ct + 3, W, 'CHESTNUT')
    c.r(0, ct + 4, W, cf - ct - 4, 'CHESTNUT')
    for x in range(4, W, 30):
        c.chamfer(x, ct + 8, 24, cf - ct - 12, 2, 'ESPRESSO')
        c.hl(x + 2, ct + 8, 20, 'UMBER')
        c.hl(x + 2, cf - 5, 20, 'SIENNA')
    c.hl(0, cf - 1, W, 'UMBER')
    # warm light over the pass: two solid bands on the wall and counter
    lx = 104
    c.remap_fn(lambda x, y: ((x + .5 - lx) / 44) ** 2 + ((y + .5 - 160) / 30) ** 2 <= 1 and 131 <= y < 160 and c.get(x, y) == 'PLUM', WARM)
    c.stamp(lx - 5, 96, {'a': 'BRASS', 'b': 'GOLD', 'c': 'CREAM', 'd': 'RUST'}, "...dd...\n..abba..\n.abbbba.\ndddddddd\n..cccc..")
    c.vl(lx - 1, 25, 71, 'UMBER')
    # floor: warm tiles receding
    floor_plane(c, cf, 226, vp, ['UMBER', 'ESPRESSO', 'ESPRESSO', 'CHESTNUT', 'CHESTNUT'], 18, 'UMBER')
    c.hl(0, cf, W, 'VOID')
    # tall stools at the counter (between the patrons)
    for sx in (24, 96, 186):
        c.ell(sx, 200, 5, 1.6, 'RED')
        c.hl(sx - 4, 199, 8, 'PEACH')
        c.vl(sx, 202, 14, 'GUNMETAL')
        c.hl(sx - 3, 215, 7, 'GUNMETAL')
        c.remap(sx - 4, 216, 9, 2, DOWN)
    # the near counter we're sitting at: top plane, a bowl and chopsticks
    c.r(0, 227, W, 4, 'SIENNA')
    c.hl(0, 227, W, 'APRICOT')
    c.hl(0, 228, W, 'PEACH')
    c.hl(0, 230, W, 'CHESTNUT')
    c.r(0, 231, W, 9, 'CHESTNUT')
    c.hl(0, 231, W, 'UMBER')
    c.ell(30, 228, 8, 3, 'BONE')
    c.ell(30, 227.5, 6, 1.6, 'GOLD')
    c.hl(25, 227, 10, 'CREAM')
    c.line(40, 222, 50, 228, 'CHESTNUT')
    c.line(41, 222, 51, 228, 'SIENNA')
    c.r(186, 222, 5, 6, 'PETROL')        # a little teapot
    c.hl(186, 222, 5, 'CYAN')
    band(c, 'counter')
    return c


# ===================================================================== docks
DOCKS_FEET = [[150, 236], [44, 234]]
DOCKS_CROWD = [[-1, 'idle'], [1, 'idle']]


def docks():
    c = Canvas(W, H, 'VOID')
    rnd = random.Random(8)
    for _ in range(160):
        c.p(rnd.randrange(W), rnd.randrange(150), rnd.choice(['DUSK', 'SLATE', 'STEEL', 'HAZE']))
    # Brassmoor's ring: an enormous banded arc across the sky, thousands of
    # tiny lit windows, so the station reads as a city
    cx, cy, R = -80, 470, 470
    for x in range(W):
        y0 = cy - math.sqrt(R * R - (x - cx) ** 2)
        for j, col in enumerate(['MIST', 'HAZE', 'HAZE', 'STEEL', 'STEEL', 'STEEL', 'SLATE', 'SLATE', 'SLATE',
                                 'SLATE', 'DUSK', 'DUSK', 'DUSK', 'NIGHT']):
            c.p(x, round(y0) + j, col)
        for j in (4, 7, 10):
            if (x * 7 + j * 3) % 5 == 0:
                c.p(x, round(y0) + j, 'GOLD' if (x + j) % 3 else 'CREAM')
        if x % 16 == 0:
            for j in range(14):
                c.p(x, round(y0) + j, 'NIGHT')
    # spokes reaching down from the ring, fading into distance
    for sx in (60, 150):
        y0 = round(cy - math.sqrt(R * R - (sx - cx) ** 2)) + 14
        for y in range(y0, 150):
            c.r(sx, y, 4, 1, 'SLATE' if y < 110 else 'DUSK')
            c.p(sx, y, 'STEEL' if y < 110 else 'SLATE')
    # a big freighter docked at the next berth, cut by the frame (scale)
    for y in range(70, 128):
        for x in range(0, 70):
            d = ((x - 0) / 70) ** 2 + ((y - 100) / 30) ** 2
            if d <= 1:
                t = (y - 70) / 58
                c.p(x, y, 'MAUVE' if t < .15 else ('WINE' if t < .55 else 'PLUM'))
    for x in range(8, 70, 11):
        for y in range(72, 128):
            if c.get(x, y) in ('WINE', 'PLUM', 'MAUVE'):
                c.p(x, y, 'PLUM' if c.get(x, y) != 'PLUM' else 'UMBER')
    c.chamfer(20, 62, 22, 12, 3, 'PLUM')        # bridge block on top
    c.hl(22, 62, 18, 'MAUVE')
    c.hl(24, 66, 14, 'GOLD')
    for x in range(4, 62, 5):
        c.p(x, 92, 'GOLD' if x % 3 else 'CREAM')
        c.p(x, 104, 'GOLD' if x % 4 else 'DUSK')
    c.hl(0, 98, 64, 'PLUM')
    # a nearer arc of the station inside the crop: hundreds of lit rooms
    for x in range(W):
        t = x / W
        y0 = round(112 + 12 * t + 27 * t * t)
        for j, col in enumerate(['STEEL', 'SLATE', 'SLATE', 'SLATE', 'DUSK', 'DUSK', 'NIGHT']):
            c.p(x, y0 + j, col)
        if (x * 5) % 7 < 3:
            c.p(x, y0 + 2, 'GOLD' if x % 4 else 'HAZE')
        if (x * 3) % 11 < 2:
            c.p(x, y0 + 4, 'CREAM' if x % 5 else 'GOLD')
    # the berth frame: two pylons joined by a great arched gantry
    def pylon(x0, w):
        for y in range(60, BAND):
            c.r(x0, y, w, 1, 'SLATE')
            c.p(x0, y, 'HAZE')
            c.p(x0 + 1, y, 'STEEL')
            c.p(x0 + w - 2, y, 'DUSK')
            c.p(x0 + w - 1, y, 'NIGHT')
        for y in range(72, BAND, 22):
            c.hl(x0, y, w, 'DUSK')
            c.hl(x0, y + 1, w, 'STEEL')
            c.p(x0 + w // 2, y + 6, 'GOLD')
    pylon(6, 16)
    pylon(194, 16)
    acx, acy, arx, ary = 108, 104, 96, 50
    for y in range(40, acy + 1):
        for x in range(W):
            d = math.hypot((x + .5 - acx) / arx, (y + .5 - acy) / ary)
            k = (d - 1) * min(arx, ary)
            if 0 <= k < 9:
                c.p(x, y, 'HAZE' if k < 1.3 and x < 140 else ('STEEL' if k < 3 else ('SLATE' if k < 7 else 'NIGHT')))
    # gantry trolley and cables down to the tug
    tx = 120
    yt = round(acy - ary * math.sqrt(max(0, 1 - ((tx - acx) / arx) ** 2))) + 9
    c.r(tx - 6, yt, 13, 5, 'GUNMETAL')
    c.hl(tx - 6, yt, 13, 'STEEL')
    c.p(tx - 4, yt + 2, 'ORANGE')
    for x in (tx - 4, tx + 4):
        c.vl(x, yt + 5, 150 - yt - 5, 'SOOT')
    # upper catwalk between the pylons, a lane for specks
    c.r(22, 128, 172, 2, 'STEEL')
    c.hl(22, 128, 172, 'HAZE')
    c.hl(22, 130, 172, 'NIGHT')
    for x in range(22, 194, 6):
        c.vl(x, 123, 5, 'SLATE')
    c.hl(22, 122, 172, 'STEEL')
    # the pit: a deep berth well with walls in perspective, guide lights
    c.r(22, 134, 172, 70, 'NIGHT')
    for y in range(134, 204):
        f = (y - 134) / 70
        inset = round(6 * (1 - f))
        c.r(22, y, inset + 2, 1, 'DUSK')
        c.r(194 - inset - 2, y, inset + 2, 1, 'DUSK')
    for x in range(30, 190, 12):
        c.vl(x, 140, 60, 'DUSK')
    for x in range(30, 190, 20):
        c.p(x, 198, 'CYAN')
        c.p(x - 1, 198, 'PETROL')
        c.p(x + 1, 198, 'PETROL')
    # cradle arms holding the tug
    for x in (70, 146):
        c.line(x, 200, x + (8 if x < 100 else -8), 178, 'GUNMETAL', 3)
        c.line(x, 200, x + (8 if x < 100 else -8), 178, 'STEEL')
    tug_big(c, 108, 166)
    # gangway from the quay up to the tug's hatch (the diagonal)
    for t in range(40):
        f = t / 39
        x, y = round(176 - 30 * f), round(212 - 34 * f)
        c.r(x, y, 3, 1, 'STEEL')
        c.p(x, y - 3, 'SLATE')
    # the quay: a walking deck in perspective where specks walk
    floor_plane(c, 204, 239, (108, 150), ['SOOT', 'NIGHT', 'DUSK', 'DUSK', 'SLATE'], 16, 'VOID')
    c.hl(0, 204, W, 'HAZE')
    for x in range(0, W, 8):
        c.r(x, 203, 4, 1, 'GOLD')
    # the observation deck we stand on, behind a rail: 30 px people below
    # it, specks on the quay strip above it
    c.r(0, 211, W, 3, 'STEEL')
    c.hl(0, 211, W, 'HAZE')
    c.hl(0, 214, W, 'NIGHT')
    for x in range(0, W, 9):
        c.vl(x, 206, 5, 'STEEL')
    c.hl(0, 205, W, 'HAZE')
    floor_plane(c, 215, 239, (108, 160), ['DUSK', 'SLATE', 'SLATE', 'STEEL'], 32, 'DUSK')
    # bollards, a cargo mule, a stack of little crates (all at speck scale)
    for k, col in enumerate(['COPPER', 'ENAMEL', 'WINE']):
        c.r(20 + k * 6, 199 - (k % 2) * 3, 5, 4, col)
        c.hl(20 + k * 6, 199 - (k % 2) * 3, 5, UP.get(col, col))
    band(c, 'deck')
    return c


def tug_big(c, cx, cy):
    """The tug at architecture scale: about 124 x 34, nose right."""
    w, h = 124, 30
    x0, y0 = cx - w // 2, cy - h // 2
    for y in range(h):
        for x in range(w):
            dx = (x + .5 - w / 2) / (w / 2)
            dy = (y + .5 - h / 2) / (h / 2)
            k = 4 if dx < 0 else 2
            if abs(dx) ** k + dy ** 2 > 1:
                continue
            t = y / h
            col = 'GOLD' if t < .12 else ('BRASS' if t < .24 else ('ORANGE' if t < .36 else
                  ('COPPER' if t < .62 else ('RUST' if t < .84 else 'UMBER'))))
            c.p(x0 + x, y0 + y, col)
    c.hl(x0 + 10, y0 + 18, w - 26, 'BONE')
    c.hl(x0 + 10, y0 + 19, w - 26, 'PALE')
    for sx in range(x0 + 24, x0 + w - 20, 18):
        c.vl(sx, y0 + 5, h - 10, 'RUST')
    for k in range(5):
        c.ell(x0 + 30 + k * 12, y0 + 12, 1.6, 1.6, 'CREAM' if k % 2 else 'GOLD')
    c.rrect(x0 + 66, y0 - 12, 34, 16, 5, 'RUST')
    c.rrect(x0 + 67, y0 - 11, 32, 14, 4, 'COPPER')
    c.rrect(x0 + 71, y0 - 8, 24, 8, 3, 'UMBER')
    c.r(x0 + 72, y0 - 7, 9, 6, 'GOLD')
    c.r(x0 + 83, y0 - 7, 10, 6, 'CREAM')
    c.hl(x0 + 69, y0 - 11, 28, 'BRASS')
    c.rrect(x0 - 8, y0 + 6, 16, 18, 4, 'GUNMETAL')
    c.vl(x0 - 8, y0 + 9, 11, 'STEEL')
    c.r(x0 - 9, y0 + 10, 2, 9, 'CYAN')
    c.vl(x0 - 10, y0 + 12, 5, 'PETROL')
    c.p(x0 + w - 3, y0 + 10, 'YELLOW')
    c.p(x0 + w - 2, y0 + 10, 'CREAM')
    c.vl(x0 + 50, y0 - 8, 8, 'STEEL')
    c.p(x0 + 50, y0 - 9, 'RED')
    # weight underneath: a darker keel, two engine housings, a hatch, clamps
    for x in range(x0 + 14, x0 + w - 14):
        for y in range(y0 + 22, y0 + h):
            if c.get(x, y) in ('RUST', 'UMBER'):
                c.p(x, y, 'CHESTNUT' if c.get(x, y) == 'RUST' else 'UMBER')
    for ex in (x0 + 28, x0 + 78):
        c.rrect(ex, y0 + h - 6, 18, 9, 3, 'GUNMETAL')
        c.hl(ex + 2, y0 + h - 6, 14, 'STEEL')
        c.r(ex + 4, y0 + h + 1, 10, 1, 'CYAN')
    c.rrect(x0 + 102, y0 + 8, 8, 11, 2, 'UMBER')
    c.vl(x0 + 103, y0 + 9, 9, 'RUST')
    for cx2 in (x0 + 20, x0 + 100):
        c.r(cx2, y0 + 20, 6, 6, 'GUNMETAL')
        c.hl(cx2, y0 + 20, 6, 'STEEL')


# ============================================================ freight exchange
FREIGHT_FEET = [[40, 234], [150, 232]]
FREIGHT_CROWD = [[1, 'idle'], [-1, 'idle']]

DIGITS = {'0': "aaa a.a a.a a.a aaa", '1': ".a. aa. .a. .a. aaa", '2': "aaa ..a aaa a.. aaa", '3': "aaa ..a .aa ..a aaa",
          '4': "a.a a.a aaa ..a ..a", '5': "aaa a.. aaa ..a aaa", '6': "aaa a.. aaa a.a aaa", '7': "aaa ..a .a. .a. .a.",
          '8': "aaa a.a aaa a.a aaa", '9': "aaa a.a aaa ..a aaa"}


def freight():
    c = Canvas(W, H, 'NIGHT')
    vp = (108, 120)
    # roof: big trusses with diagonals, a skylight strip of sky
    c.r(0, 0, W, 34, 'VOID')
    rnd = random.Random(2)
    for _ in range(30):
        c.p(rnd.randrange(W), rnd.randrange(14), rnd.choice(['SLATE', 'STEEL']))
    for y in (14, 30):
        c.r(0, y, W, 3, 'SLATE')
        c.hl(0, y, W, 'STEEL')
        c.hl(0, y + 2, W, 'DUSK')
    for x in range(0, W, 24):
        c.line(x, 17, x + 12, 30, 'DUSK', 2)
        c.line(x + 12, 30, x + 24, 17, 'SLATE', 2)
    # back wall with tall round-headed windows onto the ring (pale, far)
    c.r(0, 34, W, 120, 'DUSK')
    for k, wx in enumerate(range(8, W, 52)):
        r = 18
        for y in range(40, 96):
            for x in range(wx, wx + 2 * r):
                if y < 40 + r and math.hypot(x + .5 - wx - r, y + .5 - 40 - r) > r:
                    continue
                c.p(x, y, 'NIGHT')
        for x in range(wx, wx + 2 * r):
            y = 70 + (x - 100) // 9
            for j, col in enumerate(['STEEL', 'SLATE', 'SLATE', 'DUSK']):
                if c.get(x, y + j) == 'NIGHT':
                    c.p(x, y + j, col)
            if x % 3 == 0 and c.get(x, y + 1) == 'SLATE':
                c.p(x, y + 1, 'GOLD')
        c.vl(wx + r, 40, 56, 'SLATE')
        c.hl(wx, 60, 2 * r, 'SLATE')
        c.clip = (0, 0, W, 40 + r)
        c.ring(wx + r, 40 + r, r, r + 1.2, 'STEEL', None)
        c.clip = None
    # hanging lamps from the trusses
    for x in (30, 108, 186):
        c.vl(x, 33, 8, 'GUNMETAL')
        c.stamp(x - 3, 41, {'a': 'GUNMETAL', 'b': 'STEEL', 'c': 'CREAM'}, ".bb.\nabba\n.cc.")
    # a gantry crane spanning the hall, a container hanging off it
    c.r(0, 96, W, 3, 'GOLD')
    c.hl(0, 96, W, 'CREAM')
    c.hl(0, 98, W, 'RUST')
    for x in range(0, W, 8):
        c.line(x, 99, x + 4, 103, 'BRASS')
    # the price board: the hero object, inside the 160 px crop
    bx, by, bw, bh = 34, 107, 148, 37
    c.chamfer(bx - 3, by - 3, bw + 6, bh + 6, 4, 'RUST')
    c.chamfer(bx - 2, by - 2, bw + 4, bh + 4, 3, 'BRASS')
    c.hl(bx + 2, by - 2, bw - 4, 'GOLD')
    c.chamfer(bx, by, bw, bh, 2, 'NIGHT')
    c.hl(bx + 2, by, bw - 4, 'VOID')
    for k in range(4):
        y = by + 4 + k * 8
        c.hl(bx + 3, y + 6, bw - 6, 'DUSK')
        c.r(bx + 6, y, 30 + (k * 11) % 22, 5, 'VOID')
        c.hl(bx + 6, y + 1, 26 + (k * 11) % 18, 'PALE')
        c.hl(bx + 6, y + 3, 20 + (k * 7) % 12, 'HAZE')
        c.stamp(bx + 64, y + 1, {'a': 'CELADON'}, "..a.\naaaa\n..a.")
        for d in range(4):
            dx = bx + bw - 34 + d * 7
            c.r(dx, y, 5, 5, 'VOID')
            colour = 'GOLD' if (k + d) % 5 else 'CREAM'
            digit = '1835049276'[(k * 4 + d * 3) % 10]
            c.stamp(dx + 1, y, {'a': colour}, DIGITS[digit].replace(' ', '\n'))
        c.p(bx + bw - 40, y + 2, 'GREEN' if k % 3 else 'RED')
        c.p(bx + bw - 40, y + 1, 'PINE' if k % 3 else 'WINE')
    c.hl(bx, by + bh - 1, bw, 'UMBER')
    c.vl(bx + 20, 99, 5, 'SOOT')            # hung from the crane rail
    c.vl(bx + bw - 20, 99, 5, 'SOOT')
    # mezzanine balcony across the back: a speck lane at y 147
    c.r(0, 148, W, 3, 'STEEL')
    c.hl(0, 148, W, 'HAZE')
    c.r(0, 151, W, 3, 'SLATE')
    c.hl(0, 153, W, 'NIGHT')
    for x in range(0, W, 5):
        if not (bx - 3 <= x < bx + bw + 3):
            c.vl(x, 143, 5, 'SLATE')
    c.remap(bx - 3, by + bh + 3, bw + 6, 2, DOWN)
    # the bays: arched openings with stacked containers, colour-coded
    for k, bxx in enumerate(range(6, W, 52)):
        c.r(bxx, 154, 44, 26, 'VOID')
        for y in range(154, 162):
            for x in range(bxx, bxx + 44):
                if math.hypot((x + .5 - bxx - 22) / 22, (y + .5 - 162) / 8) > 1:
                    c.p(x, y, 'DUSK')
        cols = [['COPPER', 'ENAMEL', 'SLATE'], ['WINE', 'GOLD', 'ENAMEL'], ['SLATE', 'COPPER', 'WINE'], ['ENAMEL', 'WINE', 'COPPER']][k % 4]
        for j, col in enumerate(cols):
            for i in range(3 - (j == 2)):
                x, y = bxx + 3 + i * 13 + (j % 2) * 6, 174 - j * 6
                c.r(x, y, 12, 5, col)
                c.hl(x, y, 12, UP.get(col, col))
                c.vl(x + 11, y, 5, DOWN.get(col, col))
    # the trading floor (specks) in perspective
    floor_plane(c, 180, 206, vp, ['SOOT', 'NIGHT', 'DUSK', 'DUSK'], 24, 'VOID')
    c.hl(0, 180, W, 'VOID')
    # conveyor across the floor on a curve, parcels with top planes
    for t in range(200):
        f = t / 199
        x = round(-10 + 236 * f)
        y = round(186 + 10 * f - math.sin(f * math.pi) * 5)
        c.r(x, y, 1, 3, 'GUNMETAL')
        c.p(x, y, 'STEEL')
        c.p(x, y + 3, 'SOOT')
        if t % 20 == 0:
            col = ['COPPER', 'ENAMEL', 'WINE', 'GOLD'][(t // 20) % 4]
            c.r(x - 2, y - 4, 6, 4, col)
            c.hl(x - 2, y - 4, 6, UP.get(col, col))
            c.vl(x + 3, y - 3, 3, DOWN.get(col, col))
    # trading terminals where specks gather: stepped desks, lit screens
    for x, y in ((30, 196), (98, 199), (162, 196)):
        c.r(x, y, 22, 3, 'STEEL')
        c.hl(x, y, 22, 'MIST')
        c.r(x, y + 3, 22, 5, 'SLATE')
        c.r(x + 4, y - 6, 8, 5, 'SOOT')
        c.r(x + 5, y - 5, 6, 3, 'GREEN')
        c.hl(x + 5, y - 5, 6, 'CELADON')
        c.r(x + 14, y - 3, 5, 3, 'BONE')
        c.hl(x + 14, y - 4, 5, 'PALE')
        c.remap(x, y + 8, 24, 2, DOWN)
    # the observation deck we stand on (30 px people), behind its rail
    c.r(0, 207, W, 3, 'STEEL')
    c.hl(0, 207, W, 'HAZE')
    c.hl(0, 210, W, 'NIGHT')
    for x in range(0, W, 9):
        c.vl(x, 202, 5, 'STEEL')
    c.hl(0, 201, W, 'HAZE')
    floor_plane(c, 211, 239, (108, 150), ['DUSK', 'SLATE', 'SLATE', 'STEEL'], 32, 'DUSK')
    band(c, 'deck')
    return c


VENUES = {
    'brassmoor_noodles': (noodles, NOODLE_FEET, NOODLE_CROWD,
                          [[10, 206, 214]]),
    'brassmoor_docks': (docks, DOCKS_FEET, DOCKS_CROWD,
                        [[24, 192, 127], [28, 188, 201], [0, 216, 209]]),
    'brassmoor_freight': (freight, FREIGHT_FEET, FREIGHT_CROWD,
                          [[0, 216, 147], [0, 216, 192], [0, 216, 204]]),
}


def write_all(out):
    os.makedirs(out, exist_ok=True)
    for name, (fn, feet, crowd, lanes) in VENUES.items():
        fn().save(os.path.join(out, name + '.png'))
        json.dump({'feet': feet, 'crowd': crowd, 'lanes': lanes}, open(os.path.join(out, name + '.json'), 'w'))


if __name__ == '__main__':
    write_all(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'game/art/rooms'))
