"""Spacehands 96: swatch sheet and the 40-vs-96 demo (art direction v3).

Run from the repo root:  python3 tools/art_src/v3/palette96.py [out.png]
Writes docs/art/v3/palette96.png:
  - the 24 ramps, darkest first; a gold tick marks colours new in Spacehands 96
  - one workshop corner drawn twice from material ramps: the best each
    material could do in Spacehands 40, and its own ramp in Spacehands 96
    (3x, plus both at 1x as on a phone)
  - one crew member in old ramps and in the richer new ones
  - the four generated step tables on one material (darker/lighter/warmer/cooler)
The palette itself lives in game/core/palette.gd (RAMPS); this only draws it.
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
import pix  # noqa: E402
import chars  # noqa: E402
from canvas import Canvas, RGB, ROOT  # noqa: E402
import ramps as R  # noqa: E402

OLD40 = ("VOID NIGHT DUSK SLATE STEEL HAZE MIST PALE BONE UMBER RUST COPPER BRASS GOLD CREAM ESPRESSO "
         "CHESTNUT SIENNA PEACH APRICOT ABYSS ORBIT PETROL PINE WINE VIOLET BLUE RED GREEN ORANGE CYAN "
         "YELLOW SOOT GUNMETAL OXIDE ENAMEL SEAFOAM CELADON PLUM MAUVE").split()

# 3x5 capitals for labels
FONT = dict(zip("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-",
    ("aaa a.a aaa a.a a.a|aa. a.a aa. a.a aa.|aaa a.. a.. a.. aaa|aa. a.a a.a a.a aa.|aaa a.. aa. a.. aaa|"
     "aaa a.. aa. a.. a..|aaa a.. a.a a.a aaa|a.a a.a aaa a.a a.a|aaa .a. .a. .a. aaa|..a ..a ..a a.a aaa|"
     "a.a a.a aa. a.a a.a|a.. a.. a.. a.. aaa|a.a aaa aaa a.a a.a|aa. a.a a.a a.a a.a|aaa a.a a.a a.a aaa|"
     "aaa a.a aaa a.. a..|aaa a.a a.a aaa ..a|aa. a.a aa. a.a a.a|aaa a.. aaa ..a aaa|aaa .a. .a. .a. .a.|"
     "a.a a.a a.a a.a aaa|a.a a.a a.a a.a .a.|a.a a.a aaa aaa a.a|a.a a.a .a. a.a a.a|a.a a.a .a. .a. .a.|"
     "aaa ..a .a. a.. aaa|aaa a.a a.a a.a aaa|.a. aa. .a. .a. aaa|aaa ..a aaa a.. aaa|aaa ..a .aa ..a aaa|"
     "a.a a.a aaa ..a ..a|aaa a.. aaa ..a aaa|aaa a.. aaa a.a aaa|aaa ..a .a. .a. .a.|aaa a.a aaa a.a aaa|"
     "aaa a.a aaa ..a aaa|... ... aaa ... ...").split('|')))


def text(c, x, y, s, col):
    for ch in s.upper():
        if ch in FONT:
            c.stamp(x, y, {'a': col}, FONT[ch].replace(' ', '\n'))
        x += 4


# ---------------------------------------------------------------- the ramps
def ramp_block():
    names = list(R.RAMPS)
    cw, rh = 84, 12
    c = Canvas(cw * 2 + 4, rh * 12 + 4, 'GUNMETAL')
    for k, rn in enumerate(names):
        x0, y0 = 4 + (k // 12) * cw, 4 + (k % 12) * rh
        text(c, x0, y0 + 3, rn, 'MIST')
        for i, n in enumerate(R.RAMPS[rn]['cols']):
            x = x0 + 28 + i * 13
            c.r(x - 1, y0 - 1, 14, 12, 'SOOT')
            c.r(x, y0, 12, 10, n)
            if n not in OLD40:      # gold tick under it: new in Spacehands 96
                c.hl(x + 4, y0 + 10, 4, 'GOLD')
    return c


# ---------------------------------------------------------------- the demo corner
W, H = 128, 96
FLOOR = 74

# The same corner, drawn twice from material ramps [outline, shadow, base,
# light]. OLD is the best each material could do in Spacehands 40 (the ramps
# the v3 paintings actually use); NEW gives each material its own ramp.
OLD = {'glass': ['DUSK', 'STEEL', 'HAZE', 'MIST'], 'frame': ['SOOT', 'GUNMETAL', 'STEEL', 'HAZE'],
       'pipe': ['SOOT', 'GUNMETAL', 'STEEL', 'HAZE'], 'valve': ['WINE', 'WINE', 'RED', 'PEACH'],
       'floor': ['VOID', 'SOOT', 'GUNMETAL', 'STEEL'], 'tray': ['SOOT', 'OXIDE', 'ENAMEL', 'SEAFOAM'],
       'leaf': ['PETROL', 'PINE', 'GREEN', 'CELADON'], 'wood': ['UMBER', 'ESPRESSO', 'CHESTNUT', 'SIENNA'],
       'sack': ['UMBER', 'CHESTNUT', 'SIENNA', 'PEACH'], 'brass': ['RUST', 'COPPER', 'BRASS', 'GOLD'],
       'mug': ['GUNMETAL', 'HAZE', 'MIST', 'PALE']}
NEW = {'glass': ['DEEPSEA', 'GLASS', 'FROST', 'ICE'], 'frame': ['SOOT', 'GUNMETAL', 'IRON', 'PEWTER'],
       'pipe': ['SOOT', 'GUNMETAL', 'IRON', 'PEWTER'], 'valve': ['WINE', 'CRIMSON', 'RED', 'ROSE'],
       'floor': ['CHAR', 'ASH', 'STONE', 'CHALK'], 'tray': ['BOG', 'MOSS', 'OLIVE', 'LICHEN'],
       'leaf': ['PINE', 'LEAF', 'GREEN', 'MINT'], 'wood': ['ESPRESSO', 'COCOA', 'BRONZE', 'TAWNY'],
       'sack': ['DUNE', 'SAND', 'PARCHMENT', 'BONE'], 'brass': ['RUST', 'COPPER', 'BRASS', 'GOLD'],
       'mug': ['ASH', 'STONE', 'CHALK', 'PALE']}


def _old_tables():
    from canvas import UP, DOWN, WARM
    ident = {n: n for n in R.HEX}
    return {'warmer': {**ident, **WARM}, 'lighter': {**ident, **UP}, 'darker': {**ident, **DOWN},
            'cooler': {**ident, **DOWN}}


def corner(M, T, look_ramps=None):
    """A workshop corner: navy wall, a frosted window spilling cool light, a
    hydroponic tray, a wooden bench with sacks, an iron pipe with a red valve,
    a deck floor, a hanging lamp (core, two solid wall-wash bands, elliptical
    floor pool) and a crew member with a contact shadow."""
    c = Canvas(W, H, 'DUSK')
    rnd = random.Random(5)
    # ceiling and wall
    c.r(0, 0, W, 6, 'NIGHT')
    c.hl(0, 6, W, 'SLATE')
    c.hl(0, 7, W, 'NIGHT')
    for x in range(10, W, 30):
        c.vl(x, 8, FLOOR - 8, 'NIGHT')
        c.vl(x + 1, 8, FLOOR - 8, 'SLATE')
    for x in range(14, W, 10):
        c.p(x, 11, 'STEEL')
        c.p(x, 12, 'NIGHT')
    # window: glass with a frosted lit corner, cool light spilling under it
    g, f = M['glass'], M['frame']
    wx, wy, ww, wh = 14, 16, 30, 26
    c.rrect(wx - 2, wy - 2, ww + 4, wh + 4, 4, f[1])
    c.rrect(wx - 1, wy - 1, ww + 2, wh + 2, 3, f[3])
    c.rrect(wx, wy, ww, wh, 3, g[0])
    c.rrect(wx + 1, wy + 1, ww - 2, wh - 2, 3, g[1])
    for j in range(wh):
        for i in range(ww):
            if (i + wh - j) < 16 and c.get(wx + i, wy + j) == g[1]:
                c.p(wx + i, wy + j, g[2])
            if (i + wh - j) < 6 and c.get(wx + i, wy + j) == g[2]:
                c.p(wx + i, wy + j, g[3])
    c.vl(wx + ww // 2, wy, wh, f[1])
    c.hl(wx, wy + wh // 2, ww, f[1])
    for j in range(wy + wh + 2, FLOOR):
        for i in range(wx - 4, wx + ww + 4):
            if abs(i - (wx + ww / 2)) < (ww / 2 + 4) - (j - wy - wh) * 0.4:
                c.p(i, j, T['cooler'][c.get(i, j)])
    # iron pipe with a red valve wheel
    pp, v = M['pipe'], M['valve']
    px = 104
    for i, col in enumerate([pp[0], pp[3], pp[2], pp[1], pp[0]]):
        c.vl(px + i, 0, FLOOR, col)
    c.r(px - 1, 30, 7, 3, pp[1])
    c.hl(px - 1, 30, 7, pp[3])
    c.ring(px + 2.5, 40, 3, 5, v[1])
    c.ring(px + 2.5, 40, 3, 4, v[2])
    c.p(px + 1, 36, v[3])
    c.p(px + 2, 40, v[0])
    # floor: deck plates in perspective
    fl = M['floor']
    c.r(0, FLOOR, W, H - FLOOR, fl[1])
    c.hl(0, FLOOR, W, fl[0])
    for y in range(FLOOR + 1, H):
        ff = (y - FLOOR) / (H - FLOOR)
        for x in range(W):
            if int((x - 64) / (0.6 + ff) + 64) % 22 == 0:
                c.p(x, y, fl[0])
        if (y - FLOOR) in (6, 14):
            c.hl(0, y, W, fl[0])
    c.hl(0, FLOOR + 1, W, fl[2])
    for _ in range(40):
        c.p(rnd.randrange(W), rnd.randrange(FLOOR + 2, H), fl[2])
    # hydroponic tray
    t, lf = M['tray'], M['leaf']
    c.r(4, 48, 26, 5, t[1])
    c.hl(4, 48, 26, t[2])
    c.hl(4, 49, 26, t[3])
    c.hl(4, 52, 26, t[0])
    for k, x in enumerate(range(6, 29, 4)):
        h = 6 + (k * 5) % 5
        c.vl(x, 48 - h, h, lf[0])
        c.p(x - 1, 48 - h + 2, lf[1])
        c.p(x + 1, 48 - h + 1, lf[1])
        c.p(x - 1, 48 - h + 1, lf[2])
        c.p(x + 1, 48 - h, lf[3] if k % 2 else lf[2])
    c.hl(4, 53, 26, 'VOID')
    # workbench and sacks
    wd, sk, br, mg = M['wood'], M['sack'], M['brass'], M['mug']
    bx, by, bw = 48, 54, 50
    c.r(bx, by, bw, 3, wd[2])
    c.hl(bx, by, bw, wd[3])
    c.hl(bx, by + 3, bw, wd[1])
    c.hl(bx, by + 4, bw, wd[0])
    for lx in (bx + 2, bx + bw - 5):
        c.r(lx, by + 5, 3, FLOOR - by - 5, wd[1])
        c.vl(lx, by + 5, FLOOR - by - 5, wd[2])
        c.vl(lx + 2, by + 5, FLOOR - by - 5, wd[0])
    c.hl(bx, by + 5, bw, 'NIGHT')
    for sx, sw in ((bx + 8, 14), (bx + 22, 12)):
        c.rrect(sx, FLOOR - 9, sw, 10, 3, sk[1])
        c.rrect(sx + 1, FLOOR - 9, sw - 3, 6, 2, sk[2])
        c.hl(sx + 2, FLOOR - 9, 3, sk[3])
        c.vl(sx + sw - 1, FLOOR - 6, 6, sk[0])
        c.hl(sx + 1, FLOOR - 5, sw - 2, sk[0])
    c.r(bx + 34, by - 5, 8, 5, br[1])
    c.hl(bx + 34, by - 5, 8, br[3])
    c.r(bx + 35, by - 4, 2, 4, br[2])
    c.vl(bx + 41, by - 4, 4, br[0])
    c.r(bx + 8, by - 4, 4, 4, mg[2])
    c.vl(bx + 8, by - 4, 4, mg[3])
    c.vl(bx + 11, by - 4, 4, mg[1])
    c.p(bx + 12, by - 3, mg[1])
    # hanging lamp: core, two solid wall-wash bands, two-band floor pool
    lx, ly = 76, 24
    shade = (lambda x, y: (ly <= y <= ly + 4 and abs(x - lx - .5) <= 2 + (y - ly) * .9) or x == lx and y < ly)

    def band(fn, tables):
        for y in range(H):
            for x in range(W):
                if fn(x, y) and not shade(x, y):
                    n = c.get(x, y)
                    for tb in tables:
                        n = T[tb][n]
                    c.p(x, y, n)
    wall = lambda k: (lambda x, y: ly + 4 < y < FLOOR and ((x - lx - .5) / (22 * k)) ** 2 + ((y - ly - 4) / (36 * k)) ** 2 < 1)
    pool = lambda k: (lambda x, y: y >= FLOOR and ((x - lx) / (34 * k)) ** 2 + ((y - FLOOR - 9) / (9 * k)) ** 2 < 1)
    band(wall(1), ['warmer'])
    band(wall(.55), ['lighter'])
    band(pool(1), ['lighter', 'warmer'])
    band(pool(.55), ['lighter'])
    c.vl(lx, 8, ly - 8, 'SOOT')
    c.poly([(lx - 5, ly + 4), (lx - 2, ly), (lx + 3, ly), (lx + 6, ly + 4)], 'GUNMETAL')
    c.hl(lx - 2, ly, 5, pp[3])
    c.hl(lx - 4, ly + 4, 10, 'CREAM')
    c.p(lx, ly + 5, 'BONE')
    c.p(lx + 1, ly + 5, 'BONE')
    # crew member and contact shadow
    look = {'skin': 0, 'hair': 4, 'style': 'tail', 'outfit': 'overalls', 'colour': 2, 'trousers': 1,
            'beard': 'none', 'hat': 'none'}
    fx, fy = 34, FLOOR + 12
    for i in range(-6, 6):
        for j in (-1, 0):
            if abs(i + .5) < (6 if j == 0 else 4):
                c.p(fx + i, fy + j, T['darker'][c.get(fx + i, fy + j)])
    paint_crew(c, look, fx, fy, look_ramps)
    return c


# A richer crew member: each slot gets its own material ramp instead of
# sharing world colours (fair SHELL skin, blond YELLOW hair, teal CYAN overalls,
# SAND shirt, COCOA boots and belt, ICE goggles lens).
NEW_RAMPS = {
    'skin': ['CLAY', 'BLUSH', 'SHELL', 'IVORY'],
    'hair': ['OCHRE', 'MUSTARD', 'LEMON', 'YELLOW'],
    'torso': ['PETROL', 'TEAL', 'AQUA', 'CYAN'],
    'legs': ['CHAR', 'ASH', 'STONE', 'CHALK'],
    'boots': ['SABLE', 'ESPRESSO', 'COCOA', 'BRONZE'],
    'belt': ['ESPRESSO', 'COCOA', 'BRONZE', 'GOLD'],
    'lens': ['DEEPSEA', 'GLASS', 'FROST', 'ICE'],
    'metal': ['SOOT', 'IRON', 'PEWTER', 'PALE'],
    'trim': ['DUNE', 'SAND', 'PARCHMENT', 'BONE'],
}


def paint_crew(c, look, fx, fy, override=None, flip=False):
    g = chars.compose(look, 'idle')
    r = dict(chars.ramps_for(look))
    if override:
        r.update(override)
        r['sleeve'] = r['outfit'] = override.get('torso', r['torso'])
        for slot, to in chars.STYLES[look['outfit']]['alias'].items():
            r[slot] = r[to]
    for j, row in enumerate(g):
        for i, cell in enumerate(row):
            if cell:
                c.p(fx - 16 + (31 - i if flip else i), fy - 39 + j, r[cell[0]][cell[1]])


# ---------------------------------------------------------------- step tables
def steps_block():
    """One material, ENAMEL, through the generated tables."""
    rows = [('LIT', None), ('DARKER', R.DARKER), ('LIGHTER', R.LIGHTER), ('WARMER', R.WARMER),
            ('COOLER', R.COOLER)]
    mats = ['ENAMEL', 'STEEL', 'BRASS', 'PEACH']
    c = Canvas(4 + 30 + len(mats) * 44, 4 + len(rows) * 12, 'GUNMETAL')
    for j, (name, t) in enumerate(rows):
        text(c, 4, 6 + j * 12, name, 'MIST')
        for m, mat in enumerate(mats):
            for i, n in enumerate(R.RAMPS[mat]['cols']):
                c.r(36 + m * 44 + i * 10, 4 + j * 12, 9, 10, t[n] if t else n)
    return c


def sheet(path):
    bg = (24, 24, 32, 255)
    k = 3
    after = corner(NEW, {'warmer': R.WARMER, 'lighter': R.LIGHTER, 'darker': R.DARKER, 'cooler': R.COOLER},
                   NEW_RAMPS)
    before = corner(OLD, _old_tables())
    look_old = {'skin': 0, 'hair': 4, 'style': 'tail', 'outfit': 'overalls', 'colour': 2, 'trousers': 1,
                'beard': 'none', 'hat': 'none'}
    crew = Canvas(84, 46, 'DUSK')
    crew.r(0, 40, 84, 6, 'NIGHT')
    paint_crew(crew, look_old, 22, 41)
    paint_crew(crew, look_old, 62, 41, NEW_RAMPS)
    lab = Canvas(W * 2 + 8, 9, 'VOID')
    text(lab, 2, 2, 'SPACEHANDS 40', 'HAZE')
    text(lab, W + 10, 2, 'SPACEHANDS 96', 'GOLD')
    demo = pix.hstack([before.img(), after.img()], 8, RGB['VOID'])
    small = pix.hstack([before.img(), after.img()], 4, RGB['VOID'])     # 1x, as on a phone
    top = pix.hstack([ramp_block().img(), pix.vstack([crew.img(), steps_block().img()], 6, RGB['VOID'])],
                     8, RGB['VOID'])
    out = pix.scale(pix.vstack([top, lab.img(), demo], 6, RGB['VOID']), k)
    strip = pix.blank(len(out[0]), len(small) + 24, RGB['VOID'])
    pix.paste(strip, small, 18, 6)
    pix.write(path, pix.vstack([out, strip], 0, RGB['VOID']))
    return before, after


if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'docs/art/v3/palette96.png')
    sheet(out)
    print('wrote', out)
