"""Ships from blueprints. python3 tools/art_src/ships/blueprint.py [blueprint.json] [outdir]

A blueprint (see foundry_tug.json) is the one hidden source for every view of
a hull: top, side and front outlines, fitting cells and rooms, attachment
points, portholes and paint. This drafts, from it:

  sheet     the blueprint itself (top, side, front, cells)
  nav       the closed hull from above, NAV size (~48 px)
  plan      the hull from above at SHIP size, roof on and roof off
  side      the hull side-on (for the Docks painting)
  helm      the helm room painting for DECK, its ceiling, nose window and
            porthole placed from the side outline

Drafting is generated; the "finish" passes are hand-placed detail written as
code (plates, rivets, bells, pusher plate, canopy), so re-running gives the
same pixels. Fore is to the right in every view.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'mock_ship_views'))
sys.path.insert(0, os.path.join(HERE, '..'))
sys.path.insert(0, os.path.join(HERE, '..', 'v4'))
from kit import Img, RGB, stars  # noqa: E402

FOUNDRY = dict(o='UMBER', d='RUST', b='COPPER', B='BRASS', g='GOLD', hi='CREAM')
IRON = dict(o='SOOT', d='GUNMETAL', b='IRON', B='PEWTER', g='ASH', hi='CHALK')


def interp(pts, x):
    if x <= pts[0][0]:
        return pts[0][1]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        if x0 <= x <= x1:
            k = 0 if x1 == x0 else (x - x0) / (x1 - x0)
            # smoothstep inside each span: curves, not facets
            k = k * k * (3 - 2 * k) * 0.5 + k * 0.5
            return y0 + (y1 - y0) * k
    return pts[-1][1]


def load(path):
    return json.load(open(path))


# ---------------------------------------------------------------- top-down
def top_mask(bp, s):
    """Mask of the hull from above at s px per cell. Returns mask, L, H, cy."""
    L = round(bp['length'] * s)
    hb_max = max(h for _, h in bp['top'])
    pad_y = round(0.5 * s) + 2
    H = round(hb_max * s) * 2 + 1 + pad_y * 2
    cy = H // 2
    m = [[0] * L for _ in range(H)]
    for x in range(L):
        hb = interp(bp['top'], (x + .5) / s) * s
        for y in range(H):
            if abs(y - cy) <= hb - .3:
                m[y][x] = 1
    return m, L, H, cy


def shade_top(im, m, ox, oy, cy, P):
    H, L = len(m), len(m[0])
    ins = lambda x, y: 0 <= x < L and 0 <= y < H and m[y][x]
    for x in range(L):
        ys = [y for y in range(H) if m[y][x]]
        if not ys:
            continue
        y0, y1 = ys[0], ys[-1]
        for y in ys:
            r = (y - y0) / max(1, y1 - y0)
            c = P['g'] if r < .05 else (P['B'] if r < .34 else (P['b'] if r < .74 else P['d']))
            if not ins(x - 1, y) and r < .74:
                c = P['B']
            if not ins(x + 1, y):
                c = P['d'] if r > .3 else P['b']
            im.p(ox + x, oy + y, c)
    for y in range(-1, H + 1):
        for x in range(-1, L + 1):
            if not ins(x, y) and any(ins(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                im.p(ox + x, oy + y, P['o'])


def plates(im, m, ox, oy, cy, s, P):
    """Finish: a few big plates, not bricks. Two longitudinal seams, frame
    seams staggered per band, sparse rivets, two hatches and an aft grille.
    Seams are dark with a lit pixel above-left (key from ten o'clock)."""
    H, L = len(m), len(m[0])
    def solid(x, y, k=2):
        return all(0 <= x + a < L and 0 <= y + b < H and m[y + b][x + a] for a in (-k, k) for b in (-k, k))
    bands = [cy - round(s * .55), cy + round(s * .55)]
    pitch = max(8, round(s * .85))
    def band_of(y):
        return sum(y > b for b in bands)
    for y in range(H):
        for x in range(L):
            if not m[y][x] or not solid(x, y):
                continue
            seam = y in bands or (s >= 10 and (x + band_of(y) * pitch // 2) % pitch == 0)
            if seam:
                im.p(ox + x, oy + y, P['d'] if y >= cy else P['b'])
                if y in bands and solid(x, y - 1):
                    im.p(ox + x, oy + y - 1, P['B'] if y < cy else P['b'])
                elif solid(x - 1, y):
                    im.p(ox + x - 1, oy + y, P['B'] if y < cy else P['b'])
            # rivets along the longitudinal seams
            if s >= 10 and y in bands and x % 4 == 2:
                im.p(ox + x, oy + y + 1, P['g'] if y < cy else P['B'])
    if s >= 10:
        # two access hatches and a grille over the engine room
        for hx, hy, hw, hh in ((round(1.9 * s), cy - round(s * 1.05), round(s * .5), round(s * .35)),
                               (round(3.7 * s), cy + round(s * .7), round(s * .45), round(s * .3))):
            im.r(ox + hx, oy + hy, hw, hh, P['d'])
            im.hl(ox + hx, oy + hy, hw, P['o']); im.vl(ox + hx, oy + hy, hh, P['o'])
            im.hl(ox + hx + 1, oy + hy + hh - 1, hw - 1, P['B']); im.vl(ox + hx + hw - 1, oy + hy + 1, hh - 1, P['B'])
            im.p(ox + hx + hw // 2, oy + hy + hh // 2, P['g'])
        gx, gy = round(.55 * s), cy - round(s * .3)
        for k in range(round(s * .6)):
            for j in range(0, round(s * .6), 2):
                im.p(ox + gx + k, oy + gy + j, 'SOOT')
                im.p(ox + gx + k, oy + gy + j + 1, 'GUNMETAL' if k % 3 else 'IRON')


def weather(im, m, ox, cy, s):
    """Finish: a mismatched repair patch and soot trailing from the drives."""
    DARK = {'GOLD': 'BRASS', 'BRASS': 'COPPER', 'COPPER': 'RUST', 'RUST': 'UMBER'}
    inv = {v: k for k, v in RGB.items()}
    H, L = len(m), len(m[0])
    for y in range(H):
        for x in range(0, round(s * 1.1)):
            if m[y][x] and abs(abs(y - cy) - s * .85) < s * .28 and (x + y) % 3 != 0:
                n = inv.get(im.a[y][ox + x])
                if n in DARK and x < s * (.5 + .4 * ((y * 7) % 5) / 5):
                    im.p(ox + x, y, DARK[n])
    px, py, pw, ph = round(4.15 * s), cy - round(s * .95), 9, 6
    im.r(ox + px, py, pw, ph, 'OCHRE'); im.hl(ox + px, py, pw, 'MUSTARD')
    im.hl(ox + px, py + ph - 1, pw, 'UMBER'); im.vl(ox + px + pw - 1, py, ph, 'UMBER')
    for i, j in ((1, 1), (pw - 2, 1), (1, ph - 2), (pw - 2, ph - 2)):
        im.p(ox + px + i, py + j, 'SABLE')


def ell(im, cx, cy, rx, ry, c):
    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            if ((x + .5 - cx) / (rx + .01)) ** 2 + ((y + .5 - cy) / (ry + .01)) ** 2 <= 1:
                im.p(x, y, c)


def top_details(im, bp, m, ox, oy, cy, s, roof=True):
    a = bp['attach']
    L = len(m[0])
    X = lambda u: ox + round(u * s)
    Y = lambda v: oy + cy + round(v * s)
    # engine bells: big paired nozzles behind the stern (Foundry signature)
    for u, v in a['engine_bells']:
        bx, by = X(u), Y(v)
        r = max(2, round(s * .42))
        ln = max(3, round(s * .55))
        for k in range(ln):
            rr = r - k * r // (ln * 2)
            for j in range(-rr, rr + 1):
                t = (j + rr) / max(1, 2 * rr)
                c = 'ASH' if t < .15 else ('PEWTER' if t < .4 else ('IRON' if t < .75 else 'GUNMETAL'))
                im.p(bx - k, by + j, c)
            im.p(bx - k, by - rr - 1, 'SOOT'); im.p(bx - k, by + rr + 1, 'SOOT')
        # hot throat and flame
        for j in range(-r + 1, r):
            im.p(bx - ln, by + j, 'EMBER' if abs(j) > r // 2 else 'FLARE')
        for k, c in enumerate(['CREAM', 'FLARE', 'ORANGE', 'EMBER', 'EMBER']):
            h = max(0, r - 1 - k // 2)
            for j in range(-h, h + 1):
                if k < 2 or abs(j) < h:
                    im.p(bx - ln - 1 - k, by + j, c)
        im.vl(bx + 1, by - r, 2 * r + 1, 'SOOT')   # collar where the bell meets the hull
    # pusher bumper: a transverse industrial bumper on two hydraulic arms,
    # rubber pads on its face, hazard bands behind (the tug's signature)
    u, v = a['pusher_plate']
    half = max(4, round(s * bp['attach'].get('bumper_half', .62)))
    thick = max(2, round(s * .30))
    arm = max(1, round(s * .28))
    px = ox + L + arm - 1
    for sgn in (-1, 1):                                   # hydraulic arms
        ay = Y(0) + sgn * max(1, round(s * .3))
        for k in range(-1, arm):
            im.p(px - 1 - k, ay, 'PEWTER'); im.p(px - 1 - k, ay + 1, 'GUNMETAL')
        if s >= 10:
            im.p(px - arm, ay, 'ASH')
    for j in range(-half, half + 1):
        for k in range(thick):
            if k == 0:
                c = 'SOOT'
            elif k == thick - 1:
                c = 'CHAR' if abs(j) % 4 else 'SOOT'      # rubber pads
            else:
                c = 'MUSTARD' if ((j + k * 2) // 2) % 2 == 0 else 'SOOT'
            if abs(j) == half:
                c = 'SOOT'
            im.p(px + k, Y(0) + j, c)
        im.p(px + thick, Y(0) + j, 'VOID')
    im.hl(px, Y(0) - half, thick, 'LEMON' if s >= 10 else 'MUSTARD')
    if roof:
        # docking collar on the dorsal spine
        u, v = a['docking_collar']
        cx, cyy = X(u), Y(v)
        r = max(2, s * .34)
        ell(im, cx + .5, cyy + 1.5, r + .8, r + .8, 'UMBER')
        ell(im, cx + .5, cyy + .5, r + .5, r + .5, 'GUNMETAL')
        ell(im, cx + .5, cyy + .5, r, r, 'PEWTER')
        ell(im, cx + 1, cyy + 1, r * .62, r * .62, 'IRON')
        ell(im, cx + 1, cyy + 1, r * .3, r * .3, 'SOOT')
        im.p(int(cx - r * .5), int(cyy - r * .5), 'CHALK')
        # canopy over the helm
        hx0 = X(5.05); hx1 = X(5.7)
        for x in range(hx0, hx1):
            t = (x - hx0) / max(1, hx1 - hx0)
            hh = max(1, round((1 - t ** 2) * s * .36))
            for j in range(-hh, hh + 1):
                c = 'ICE' if j < -hh // 2 else ('GLASS' if j < hh // 2 else 'DEEPSEA')
                im.p(x, Y(0) + j, c)
            im.p(x, Y(0) - hh - 1, 'UMBER'); im.p(x, Y(0) + hh + 1, 'UMBER')
        im.vl(hx0 - 1, Y(0) - round(s * .36) - 1, 2 * round(s * .36) + 3, 'UMBER')
        im.p(hx0 + 1, Y(0) - round(s * .2), 'FROST')
        # antenna and bitt
        u, v = a['antenna']
        im.p(X(u), Y(v), 'SOOT'); im.p(X(u) + 1, Y(v), 'PEWTER'); im.p(X(u) + 1, Y(v) - 1, 'ASH')
        if s >= 12:
            im.hl(X(u) + 2, Y(v), round(s * .5), 'PEWTER')
        u, v = a['towing_bitt']
        bw = max(2, round(s * .3))
        im.r(X(u), Y(v) - bw, bw + 1, bw * 2 + 1, 'SOOT')
        im.r(X(u), Y(v) - bw + 1, bw, bw * 2 - 1, 'IRON'); im.hl(X(u), Y(v) - bw + 1, bw, 'ASH')
        if s >= 10:   # a coil of tow cable around the bitt
            ell(im, X(u) + bw + 3.5, Y(v) + .5, 3, 3, 'BRONZE')
            ell(im, X(u) + bw + 3.5, Y(v) + .5, 1.6, 1.6, 'IRON')
            im.p(X(u) + bw + 2, Y(v) - 2, 'TAWNY')
        # orange trim stripe along both flanks, inset from the rim
        for x in range(round(.5 * s), round(5.0 * s)):
            hb = interp(bp['top'], (x + .5) / s) * s
            for sgn, c in ((-1, 'ORANGE'), (1, 'EMBER')):
                y = cy + sgn * round(hb - max(2, s * .18))
                if m[y][x]:
                    im.p(ox + x, oy + y, c)
    # running lights: red port (top), green starboard, white at the bow
    (u1, v1), (u2, v2), (u3, v3) = a['running_lights']
    im.p(X(u1), Y(v1) - 1, 'RED'); im.p(X(u2), Y(v2) + 1, 'GREEN'); im.p(X(u3) - 1, Y(v3) - 2, 'BONE')


def plan_interior(im, bp, m, ox, oy, cy, s, crew):
    """Roof off. Hull wall 2 px, floor plates per room, partitions with
    doors on the centreline, stations, lamp pools, portholes in the wall."""
    H, L = len(m), len(m[0])
    wall = 2
    def depth(x, y):
        for r in range(0, wall + 3):
            for a in range(-r, r + 1):
                for b in range(-r, r + 1):
                    xx, yy = x + a, y + b
                    if not (0 <= xx < L and 0 <= yy < H) or not m[yy][xx]:
                        return r
        return wall + 3
    FLOOR = {'engine': ('CHAR', 'SOOT'), 'workshop': ('DUSK', 'NIGHT'), 'cargo': ('UMBER', 'SABLE'),
             'bunks': ('PLUM', 'NIGHT'), 'galley': ('MOCHA', 'SABLE'), 'helm': ('DUSK', 'NIGHT')}
    def room_at(x, y):
        u, v = (x + .5) / s, (y - cy + .5) / s
        for r in bp['rooms']:
            if r['x'][0] <= u < r['x'][1] and ((v < 0 and -1 in r['rows']) or (v >= 0 and 1 in r['rows'])):
                return r
        return None
    for y in range(H):
        for x in range(L):
            if not m[y][x]:
                continue
            d = depth(x, y)
            if d <= wall:
                continue
            r = room_at(x, y)
            fl, ln = FLOOR[r['type']] if r else ('NIGHT', 'VOID')
            c = ln if ((x % 8 == 0 or (y - cy) % 8 == 0) and (x + y) % 2) else fl
            if d == wall + 1:
                c = 'VOID'      # the wall's shadow on the floor (AO)
            im.p(ox + x, oy + y, c)
    # partitions: 2 px walls with a lit top face; doors where people pass
    for r in bp['rooms']:
        x0 = round(r['x'][0] * s)
        rows = r['rows']
        if x0 > 0:
            for y in range(H):
                v = (y - cy + .5) / s
                if not m[y][x0] or depth(x0, y) <= wall:
                    continue
                if (v < 0 and -1 in rows) or (v >= 0 and 1 in rows):
                    door = abs(y - (cy - s // 2 if rows == [-1] else (cy + s // 2 if rows == [1] else cy))) <= 2
                    if not door:
                        im.p(ox + x0, oy + y, 'PEWTER'); im.p(ox + x0 + 1, oy + y, 'GUNMETAL')
        if len(rows) == 1 and rows[0] == -1:
            for x in range(round(r['x'][0] * s), round(r['x'][1] * s)):
                if m[cy][x] and depth(x, cy) > wall and abs(x - round((r['x'][0] + r['x'][1]) / 2 * s)) > 2:
                    im.p(ox + x, oy + cy, 'PEWTER'); im.p(ox + x, oy + cy + 1, 'GUNMETAL')
        # lamp pool in lived-in rooms, two solid rings
        if r['type'] in ('workshop', 'bunks', 'galley', 'helm'):
            mx = (r['x'][0] + r['x'][1]) / 2 * s
            my = cy + (-s * .45 if rows == [-1] else (s * .45 if rows == [1] else 0))
            rx, ry = (r['x'][1] - r['x'][0]) * s * .36, s * .3 * (2 if len(rows) == 2 else 1)
            for y in range(H):
                for x in range(L):
                    if m[y][x] and depth(x, y) > wall + 1:
                        q = ((x + .5 - mx) / rx) ** 2 + ((y + .5 - my) / ry) ** 2
                        cur = im.a[oy + y][ox + x]
                        if q < .4 and cur != RGB['PEWTER'] and cur != RGB['GUNMETAL']:
                            im.p(ox + x, oy + y, 'MAUVE' if r['type'] != 'galley' else 'SIENNA')
                        elif q < 1 and cur not in (RGB['PEWTER'], RGB['GUNMETAL'], RGB['VOID']):
                            im.p(ox + x, oy + y, 'PLUM' if r['type'] != 'galley' else 'CHESTNUT')
        station(im, r, ox, oy, cy, s)
    # portholes: glass set into the hull wall
    for u, side in bp['portholes']:
        x = round(u * s)
        ys = [y for y in range(H) if m[y][x]]
        y = ys[0] + 1 if side < 0 else ys[-1] - 1
        im.p(ox + x, oy + y, 'ICE'); im.p(ox + x + 1, oy + y, 'GLASS')
        im.p(ox + x - 1, oy + y, 'SOOT'); im.p(ox + x + 2, oy + y, 'SOOT')
    for (u, v, who) in crew:
        person(im, ox + round(u * s), oy + cy + round(v * s), who)


def station(im, r, ox, oy, cy, s):
    """Each room identifiable by its props alone (Codex's fix 4)."""
    x = ox + round(r['x'][0] * s) + 4
    rows = r['rows']
    y = oy + cy - round(s * .95) + 1 if -1 in rows else oy + cy + 3
    t = r['type']
    if t == 'workshop':      # the electrical cabinet against the hull wall, a copper coil, a bench
        im.r(x + 3, y, 7, 4, 'ENAMEL'); im.hl(x + 3, y, 7, 'SEAFOAM'); im.hl(x + 3, y + 3, 7, 'OXIDE')
        im.p(x + 5, y + 1, 'GOLD'); im.p(x + 7, y + 1, 'GREEN'); im.p(x + 8, y + 2, 'RED')
        ell(im, x + 1.5, y + 2.5, 2, 2, 'COPPER'); im.p(x + 1, y + 2, 'BRASS'); im.p(x + 1, y + 3, 'RUST')
        im.r(x - 1, y + 7, 7, 3, 'COCOA'); im.hl(x - 1, y + 7, 7, 'BRONZE')
    elif t == 'engine':      # two ribbed drive housings piped to the bells
        for yy in (oy + cy - 10, oy + cy + 3):
            for k in range(3):
                im.hl(x - 6 + k, yy + 3, 1, 'PEWTER')
                im.hl(x - 6, yy + 3 + k - 1, 7, ['PEWTER', 'IRON', 'GUNMETAL'][k])   # 3 px pipe
            im.r(x + 1, yy, 12, 7, 'GUNMETAL'); im.hl(x + 1, yy, 12, 'ASH'); im.hl(x + 1, yy + 6, 12, 'SOOT')
            for k in range(x + 2, x + 12, 2):
                im.vl(k, yy + 1, 5, 'PEWTER')
            im.r(x + 13, yy + 2, 2, 3, 'EMBER'); im.p(x + 13, yy + 3, 'FLARE')
        im.r(x + 16, oy + cy - 2, 4, 5, 'IRON'); im.p(x + 17, oy + cy - 1, 'CYAN')
    elif t == 'cargo':       # a strapped crate and a loose one
        im.r(x, y + 1, 9, 7, 'TAWNY'); im.hl(x, y + 1, 9, 'SAND'); im.vl(x + 8, y + 1, 7, 'SIENNA')
        im.vl(x + 3, y + 1, 7, 'MUSTARD'); im.hl(x, y + 4, 9, 'MUSTARD')
        im.r(x + 10, y + 4, 4, 4, 'MOSS'); im.hl(x + 10, y + 4, 4, 'LICHEN')
    elif t == 'bunks':       # a bunk: pale pillow, folded blanket
        for i in range(2):
            bx = x + i * 7
            im.r(bx, y, 6, 9, 'MAUVE'); im.r(bx + 1, y, 4, 2, 'BONE'); im.hl(bx, y + 5, 6, 'ROSE')
            im.hl(bx, y + 6, 6, 'BERRY'); im.vl(bx + 5, y, 9, 'PLUM')
    elif t == 'galley':      # counter with a bright-rimmed sink and a pot
        im.r(x, y + 5, 12, 4, 'COCOA'); im.hl(x, y + 5, 12, 'BRONZE')
        im.r(x + 1, y + 6, 4, 2, 'CHALK'); im.p(x + 2, y + 6, 'DEEPSEA'); im.p(x + 3, y + 6, 'GLASS')
        ell(im, x + 8.5, y + 7, 1.6, 1.2, 'PEWTER'); im.p(x + 8, y + 6, 'ASH')
    elif t == 'helm':
        hx = ox + round(5.15 * s)
        im.r(hx, oy + cy - 5, 4, 11, 'IRON'); im.vl(hx, oy + cy - 5, 11, 'PEWTER')
        for j in (-4, -1, 2):
            im.p(hx + 1, oy + cy + j, 'CYAN'); im.p(hx + 2, oy + cy + j, 'TEAL')
        im.r(hx - 6, oy + cy - 2, 3, 4, 'WINE'); im.hl(hx - 6, oy + cy - 2, 3, 'ROSE')   # the captain's chair


PEOPLE = [('CHESTNUT', 'PEACH', 'ORANGE', 'CREAM'), ('UMBER', 'COCOA', 'ENAMEL', 'SEAFOAM'),
          ('GOLD', 'SHELL', 'BLUE', 'SKY'), ('VOID', 'TAWNY', 'MAUVE', 'ORCHID')]
HAND = ['.hhh.', '.hsh.', 'aOOOa', 'aOoOa', 's...s']
ROBOT = ['#####', '#ccc#', '#####', 'x###x', 'x...x']


def person(im, x, y, who):
    x -= 2; y -= 2
    if who == 'robot':
        for j, row in enumerate(ROBOT):
            for i, ch in enumerate(row):
                c = {'#': 'ASH' if j == 0 else 'PEWTER', 'c': 'CYAN', 'x': 'IRON'}.get(ch)
                if c:
                    im.p(x + i, y + j, c)
        return
    hair, skin, out, lit = PEOPLE[0 if who == 'you' else who]
    for j, row in enumerate(HAND):
        for i, ch in enumerate(row):
            c = {'h': hair, 's': skin, 'O': out, 'o': lit, 'a': out}.get(ch)
            if c:
                im.p(x + i, y + j, c)
    if who == 'you':
        im.p(x + 2, y - 2, 'GOLD'); im.hl(x + 1, y - 3, 3, 'GOLD')


def top_view(bp, s, roof=True, crew=(), pad=None):
    m, L, H, cy = top_mask(bp, s)
    pad = pad if pad is not None else max(8, round(s * 1.1))
    im = Img(L + pad + 4 + round(s * .7), H, None)
    shade_top(im, m, pad, 0, cy, FOUNDRY)
    if roof:
        plates(im, m, pad, 0, cy, s, FOUNDRY)
        if s >= 10:
            weather(im, m, pad, cy, s)
    else:
        plan_interior(im, bp, m, pad, 0, cy, s, crew)
    top_details(im, bp, m, pad, 0, cy, s, roof)
    return im


# ---------------------------------------------------------------- side view
def side_view(bp, s):
    L = round(bp['length'] * s)
    zt = max(z for _, z in bp['side']['dorsal']); zb = min(z for _, z in bp['side']['keel'])
    pad = round(s * 1.2)
    H = round((zt - zb) * s) + 8
    base = round(zt * s) + 4
    im = Img(L + pad + 4 + round(s * .7), H, None)
    m = [[0] * L for _ in range(H)]
    for x in range(L):
        u = (x + .5) / s
        top = base - interp(bp['side']['dorsal'], u) * s
        bot = base - interp(bp['side']['keel'], u) * s
        for y in range(H):
            if top <= y + .5 <= bot:
                m[y][x] = 1
    shade_top(im, m, pad, 0, base, FOUNDRY)
    # plating, porthole row on the deck line, trim stripe at the floor
    deck_y = base - round((bp['deck']['floor'] + bp['deck']['ceiling']) / 2 * s)
    for x in range(L):
        ys = [y for y in range(H) if m[y][x]]
        if len(ys) < 5:
            continue
        if x % max(4, round(s * .45)) == 0:
            for y in ys[2:-2]:
                im.p(pad + x, y, 'RUST' if y > base else 'COPPER')
        fy = base - round(bp['deck']['floor'] * s) + 1
        if fy in ys[1:-1] and x < round(5.6 * s):
            im.p(pad + x, fy, 'ORANGE'); im.p(pad + x, fy + 1, 'EMBER')
    for u, side in bp['portholes']:
        if side != 1:
            continue
        px = pad + round(u * s)
        ell(im, px + .5, deck_y + .5, s * .16 + 1, s * .16 + 1, 'UMBER')
        ell(im, px + .5, deck_y + .5, s * .16, s * .16, 'GLASS')
        im.p(px, deck_y - 1, 'ICE')
    # the helm windows follow the nose
    for x in range(round(4.95 * s), round(5.75 * s)):
        u = (x + .5) / s
        top = base - interp(bp['side']['dorsal'], u) * s
        for k in range(2, max(3, round(s * .22))):
            im.p(pad + x, round(top) + k, 'ICE' if k == 2 else 'GLASS')
    a = bp['attach']
    # engine bells side-on: cones behind the stern
    r = max(2, round(s * .36))
    for k in range(round(s * .55)):
        rr = r + k // 3
        for j in range(-rr, rr + 1):
            t = (j + rr) / (2 * rr)
            im.p(pad - 1 - k, base + 1 + j, 'PEWTER' if t < .3 else ('IRON' if t < .7 else 'GUNMETAL'))
    for k, c in enumerate(['FLARE', 'ORANGE', 'EMBER']):
        for j in range(-r + 1 + k, r - k):
            im.p(pad - 1 - round(s * .55) - k, base + 1 + j, c)
    # pusher plate, docking collar and antenna
    arm = max(1, round(s * .28))
    px = pad + L + arm - 1
    ny = base - round(interp(bp['side']['dorsal'], bp['length'] - .1) * s) + 1
    for k in range(-2, arm):
        im.p(px - 1 - k, ny, 'PEWTER'); im.p(px - 1 - k, ny + 1, 'GUNMETAL')
    th = max(2, round(s * .3))
    for y in range(ny - round(.45 * s), ny + round(.55 * s)):
        for k in range(th):
            im.p(px + k, y, 'SOOT' if k == 0 else ('CHAR' if k == th - 1 else ('MUSTARD' if (y // 2) % 2 else 'SOOT')))
    cx = pad + round(a['docking_collar'][0] * s)
    ct = base - round(interp(bp['side']['dorsal'], a['docking_collar'][0]) * s)
    im.r(cx - round(s * .3), ct - 2, round(s * .6), 2, 'PEWTER'); im.hl(cx - round(s * .3), ct - 2, round(s * .6), 'ASH')
    ax = pad + round(a['antenna'][0] * s)
    at = base - round(interp(bp['side']['dorsal'], a['antenna'][0]) * s)
    im.vl(ax, at - round(s * .5), round(s * .5), 'PEWTER'); im.p(ax, at - round(s * .5) - 1, 'RED')
    return im


# ---------------------------------------------------------------- blueprint sheet
def sheet(bp, s=16):
    m, L, H, cy = top_mask(bp, s)
    zt = max(z for _, z in bp['side']['dorsal']); zb = min(z for _, z in bp['side']['keel'])
    SH = round((zt - zb) * s) + 8
    W = L + 2 * s + 100
    Htot = max(22 + H + 18 + SH + 22, 22 + H + 18 + 6 * 9 + 8)
    im = Img(W, Htot, 'ABYSS')
    for x in range(0, W, 8):
        im.vl(x, 0, Htot, 'ORBIT' if x % 16 == 0 else 'ABYSS')
    for y in range(0, Htot, 8):
        im.hl(0, y, W, 'ORBIT' if y % 16 == 0 else 'ABYSS')
    im.text(bp['name'].upper() + '  BLUEPRINT', 6, 6, 'FROST')
    ox, oy = s, 22
    # top outline + cell grid + rooms
    for y in range(H):
        for x in range(L):
            if m[y][x]:
                edge = any(not (0 <= x + a < L and 0 <= y + b < H) or not m[y + b][x + a] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                if edge:
                    im.p(ox + x, oy + y, 'ICE')
                elif x % s == 0 or (y - cy) % s == 0:
                    im.p(ox + x, oy + y, 'COBALT')
    for i, r in enumerate(bp['rooms']):
        x0 = ox + round(r['x'][0] * s)
        y0 = oy + cy + (-s if -1 in r['rows'] else 0) + (s // 2 if len(r['rows']) == 2 else 0)
        im.text(str(i + 1), x0 + 5, y0 + 5, 'SKY')
        im.text('%d %s' % (i + 1, r['type']), ox + L + 44, oy + H + 18 + i * 9, 'SKY')
    for u, v in bp['attach']['engine_bells']:
        im.r(ox + round(u * s) - 6, oy + cy + round(v * s) - 2, 6, 5, 'COBALT')
    im.text('top', ox + L + 8, oy + cy - 3, 'PERIWINKLE')
    # side outline below, same x scale
    oy2 = oy + H + 18
    base = round(zt * s) + 4
    prev = None
    for x in range(L):
        u = (x + .5) / s
        t = round(base - interp(bp['side']['dorsal'], u) * s); b = round(base - interp(bp['side']['keel'], u) * s)
        im.p(ox + x, oy2 + t, 'ICE'); im.p(ox + x, oy2 + b, 'ICE')
        if prev:
            for y in range(min(prev[0], t), max(prev[0], t) + 1):
                im.p(ox + x, oy2 + y, 'ICE')
            for y in range(min(prev[1], b), max(prev[1], b) + 1):
                im.p(ox + x, oy2 + y, 'ICE')
        prev = (t, b)
        fy = round(base - bp['deck']['floor'] * s); cyl = round(base - bp['deck']['ceiling'] * s)
        if t < fy < b and x % 3 == 0:
            im.p(ox + x, oy2 + fy, 'SKY')
        if t < cyl < b and x % 3 == 0:
            im.p(ox + x, oy2 + cyl, 'COBALT')
    im.vl(ox, oy2 + round(base - bp['side']['dorsal'][0][1] * s), round((bp['side']['dorsal'][0][1] - bp['side']['keel'][0][1]) * s) + 1, 'ICE')
    im.text('side', ox + L + 6, oy2 + base - 3, 'PERIWINKLE')
    # front section at the right
    f = bp['front']
    fx, fy = ox + L + 52, oy + cy
    hw, top, bot, cr = f['half_beam'] * s * .7, f['dorsal'] * s * .7, -f['keel'] * s * .7, f['corner'] * s * .7
    for y in range(int(-top), int(bot) + 1):
        for x in range(int(-hw), int(hw) + 1):
            dx = max(0, abs(x) - (hw - cr)); dy = max(0, (-y if y < 0 else y) - ((top if y < 0 else bot) - cr))
            inside = dx * dx + dy * dy <= cr * cr
            dx2 = max(0, abs(x) + 1 - (hw - cr)); dy2 = max(0, (-y if y < 0 else y) + 1 - ((top if y < 0 else bot) - cr))
            if inside and dx2 * dx2 + dy2 * dy2 > cr * cr:
                im.p(fx + x, fy + y, 'ICE')
    im.hl(fx - int(hw) + 2, fy + round(-bp['deck']['floor'] * s * .7), int(hw) * 2 - 3, 'SKY')
    im.text('front', fx - 12, fy + int(bot) + 4, 'PERIWINKLE')
    return im


# ---------------------------------------------------------------- helm painting
def helm_painting(bp):
    """DECK painting of the helm (216x104, feet y 91, like the workshop).
    Ceiling and nose window come from the side outline over the helm's
    cells; the porthole from the blueprint; aft door on the left."""
    import importlib.util
    rs = importlib.util.spec_from_file_location('v4rooms', os.path.join(HERE, '..', 'v4', 'rooms.py'))
    R = importlib.util.module_from_spec(rs); rs.loader.exec_module(R)   # v4 room primitives
    from v3.canvas import Canvas
    import importlib.util
    spec = importlib.util.spec_from_file_location('v4chars', os.path.join(HERE, '..', 'v4', 'chars.py'))
    V4 = importlib.util.module_from_spec(spec); spec.loader.exec_module(V4)
    W, Hh = 216, 104
    room = next(r for r in bp['rooms'] if r['type'] == 'helm')
    u0, u1 = room['x'][0] - .05, bp['length'] - .35
    fl, ce = bp['deck']['floor'], bp['deck']['ceiling']
    ky = 70 / (ce - fl)                       # px per cell vertically
    U = lambda x: u0 + (x + .5) / W * (u1 - u0)
    Zy = lambda z: 80 - (z - fl) * ky
    c = Canvas(W, Hh, 'VOID')
    # space through the nose window first (everything else paints over it)
    import random
    rnd = random.Random(3)
    for _ in range(140):
        x, y = rnd.randrange(110, W), rnd.randrange(0, 80)
        c.p(x, y, rnd.choice(['SLATE', 'STEEL', 'HAZE', 'MIST', 'BONE']))
    c.ell(196, 52, 14, 14, 'ORBIT'); c.ell(193, 49, 12, 12, 'COBALT'); c.ell(190, 46, 6, 7, 'SKY')
    c.ring(196, 52, 17, 18, 'SLATE', ry=4)
    # the inner hull line from the side outline: ceiling where it is below
    # the deck's ceiling, else the flat ceiling
    inner = [max(10, round(Zy(interp(bp['side']['dorsal'], U(x)) - .10))) for x in range(W)]
    win_x0 = next(x for x in range(W) if U(x) > 4.95)
    # back wall panels where there is wall (aft of the window)
    R.panels(c, 10, 80)
    R.bands(c, 0, 61, win_x0, 'isnv')
    R.bands(c, 0, 77, W, 'sdv')
    # ceiling: flat part, then the curve down into the nose
    R.ceiling(c, 10)
    for x in range(W):
        top = inner[x]
        for y in range(0, top):
            c.p(x, y, 'VOID' if y < top - 4 else ('NIGHT' if y < top - 2 else 'DUSK'))
        if top > 10:
            c.p(x, top - 1, 'SLATE'); c.p(x, top, 'STEEL')
    # the canopy: from the curve down to the console line, fore of win_x0
    for x in range(win_x0, W):
        top = inner[x] + 2
        for y in range(top, 60):
            if (x - win_x0) % 26 in (0, 1):            # window mullions follow the ribs
                c.p(x, y, 'GUNMETAL' if (x - win_x0) % 26 == 0 else 'SOOT')
    # restore stars inside the canopy: re-plot space where the panels painted
    rnd = random.Random(3)
    for x in range(win_x0 + 2, W):
        for y in range(inner[x] + 3, 60):
            if (x - win_x0) % 26 > 1:
                c.p(x, y, 'VOID')
    for _ in range(160):
        x, y = rnd.randrange(win_x0 + 2, W), rnd.randrange(0, 60)
        if y > inner[x] + 2 and (x - win_x0) % 26 > 1:
            c.p(x, y, rnd.choice(['SLATE', 'STEEL', 'HAZE', 'MIST', 'BONE']))
    for y in range(0, 60):
        for x in range(win_x0 + 2, W):
            if y > inner[x] + 2 and (x - win_x0) % 26 > 1:
                q = math.hypot(x - 192, y - 44)
                if q < 13:
                    c.p(x, y, 'COBALT' if q > 9 else ('SKY' if (x - 186) + (y - 40) < 0 else 'ORBIT'))
                elif 15 < q < 16.5 and abs(y - 44) < 5:
                    c.p(x, y, 'SLATE')
    # window frame: the sill and a lit edge along the curve
    R.bands(c, win_x0, 58, W - win_x0, 'ishdv')
    for x in range(win_x0, W):
        c.p(x, inner[x] + 2, 'HAZE'); c.p(x, inner[x] + 1, 'SLATE')
    R.bands(c, win_x0 - 3, 10, 50, 'hisdv', True)
    # ribs aft of the window
    for x in (9, 52):
        R.bands(c, x, 9, 71, 'visisdnv', True)
        for y in (16, 55, 73):
            R.bands(c, x - 1, y, 10, 'sidnv')
    # porthole from the blueprint (helm, port side shows on the back wall)
    pu = next(u for u, sd in bp['portholes'] if room['x'][0] <= u < room['x'][1])
    R.port(c, round((pu - u0) / (u1 - u0) * W), 34, 12)
    # aft door to the bunks and galley: a dark doorway with a frame
    c.rrect(18, 26, 30, 55, 6, 'SOOT')
    c.rrect(20, 28, 26, 53, 5, 'VOID')
    R.bands(c, 18, 26, 55, 'hisdv', True)
    R.bands(c, 44, 30, 51, 'sdnv', True)
    c.hl(22, 27, 22, 'HAZE')
    R.ink(c, 26, 18, 'vsssssssssv vGGGGgggrrv vsssssssssv')    # door lamp
    # deck and lip
    R.deck(c, 80, 94, 30, 22)
    R.lip(c, 95)
    # a low desk under the window (quiet), then the hero: the pilot station
    cx0, cx1 = win_x0 + 4, W - 6
    for y in range(62, 79):
        k = (y - 62) / 16
        x0 = cx0 + round(5 * (1 - k))
        for x in range(x0, cx1):
            c.p(x, y, 'IRON' if y < 64 else ('GUNMETAL' if y < 76 else 'SOOT'))
        c.p(x0, y, 'PEWTER')
    R.bands(c, cx0 + 5, 62, cx1 - cx0 - 5, 'cbG')
    for sx in (cx0 + 10, cx1 - 18):
        c.r(sx, 66, 10, 4, 'PETROL'); c.hl(sx + 1, 67, 6, 'TEAL'); c.hl(sx, 70, 10, 'SOOT')
    c.hl(cx0, 79, cx1 - cx0, 'VOID')            # deep shadow under the desk
    # pilot station: 42x28, bolted pedestal, sloped keyboard, raised nav display
    px, base = 140, 79
    R.box(c, px + 15, base - 12, 12, 12, 'vdsih', 2)            # pedestal
    for yy in (base - 9, base - 4):
        c.p(px + 17, yy, 'MIST'); c.p(px + 24, yy, 'MIST')       # bolts
    R.wire(c, px + 21, base, px + 40, base + 3, 2, 'dvn')        # cable into the floor
    c.poly([(px, base - 20), (px + 42, base - 20), (px + 38, base - 13), (px + 4, base - 13)], 'GUNMETAL')
    c.hl(px, base - 20, 42, 'HAZE'); c.hl(px + 1, base - 19, 40, 'STEEL')
    c.hl(px + 4, base - 13, 34, 'VOID'); c.hl(px + 5, base - 12, 32, 'SOOT')
    for i in range(8):                                           # keys on the slope
        c.p(px + 7 + i * 4, base - 17, 'PEWTER'); c.p(px + 8 + i * 4, base - 16, 'IRON')
    # raised nav display 14x10 with the route on it
    R.box(c, px + 14, base - 33, 16, 13, 'vdsih', 2)
    c.r(px + 16, base - 31, 12, 9, 'ABYSS')
    for i in range(10):
        c.p(px + 17 + i, base - 25 + (i * 3) // 10 - i // 4, 'CYAN' if i % 2 else 'AQUA')
    c.p(px + 17, base - 26, 'GOLD'); c.p(px + 26, base - 28, 'LIME')
    c.hl(px + 16, base - 19, 12, 'TEAL')                         # cyan reflection on the slope
    # recessed radar dial and paired throttles
    R.dial(c, px + 6, base - 26, 5, 'v', 'sdn')
    c.p(px + 6, base - 28, 'LIME'); c.p(px + 7, base - 27, 'MOSS')
    for k, tx in enumerate((px + 34, px + 37)):
        c.vl(tx, base - 28, 8, 'PEWTER'); c.vl(tx + 1, base - 28, 8, 'GUNMETAL')
        R.ink(c, tx - 1, base - 30 - k * 2, 'GGb rbr')
    # a mug by the throttles, a chart clipped to the desk
    R.ink(c, px + 40, base - 25, 'ooo. oEEo oEEo .oo.')
    R.ink(c, cx0 + 24, 57, 'mhhhhh hRRhhi mhmmhi .hhhh.')
    # the aft door: recessed track, segmented seal, latch, striped sill
    for y in range(28, 81):
        c.p(19, y, 'SOOT'); c.p(46, y, 'SOOT')
        if y % 6 == 0:
            c.p(20, y, 'IRON'); c.p(45, y, 'IRON')
    R.ink(c, 40, 52, 'vsv vGv vsv')                               # latch
    for x in range(20, 46):
        c.p(x, 79, 'MUSTARD' if (x // 3) % 2 else 'SOOT')
    # a headset hanging from the rib by the door
    R.ink(c, 53, 40, '.dsd. d...d s...s ow.wo ow.wo')
    # lamp over the console and its pool
    c.clip = (0, 80, W, 95)
    R.pool(c, 140, 88, 34, 6)
    R.pool(c, 66, 87, 20, 5)
    c.clip = (0, 10, win_x0 - 4, 80)
    R.pool(c, 66, 32, 20, 24, 1)
    c.clip = None
    R.lamp(c, 150, 6, 22, True)
    R.lamp(c, 66, 6, 14, True)
    # a chart pinned aft, a cable across the floor
    R.wire(c, 50, 79, 100, 82, 3, 'dvn')
    img = c.img()
    # people: the robot captain at the helm, you by the chart table
    pad = 0
    for x, look, facing, frame in [(124, V4.ROBOTS[2], 1, 'idle'), (84, V4.SHEET_LOOKS[0], -1, 'idle')]:
        for y, half in [(90, 5), (91, 7), (92, 5)]:
            for u in range(x - half, x + half):
                c.a[y][u] = R.DARKER[c.a[y][u]] if c.a[y][u] in R.DARKER else c.a[y][u]
        img = c.img()
    out = Img(W, Hh, None); out.a = img
    import pix
    for x, look, facing in [(124, V4.ROBOTS[2], 1), (84, V4.SHEET_LOOKS[0], -1)]:
        sp = V4.render(look, 'idle')
        if facing < 0:
            sp = [row[::-1] for row in sp]
        pix.paste(out.a, sp, x - V4.ANCHOR[0], 91 - V4.ANCHOR[1])
    return out


if __name__ == '__main__':
    bp = load(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'foundry_tug.json'))
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, 'out')
    os.makedirs(out, exist_ok=True)
    crew = [(0.9, -0.45, 'robot'), (2.45, -0.5, 'you'), (2.5, 0.5, 'robot'), (3.4, -0.5, 3),
            (3.5, 0.55, 1), (5.0, 0.15, 'robot')]
    sheet(bp).save(os.path.join(out, 'sheet.png'), 3)
    top_view(bp, 7.5).save(os.path.join(out, 'nav.png'), 4)
    top_view(bp, 16).save(os.path.join(out, 'plan_roof.png'), 3)
    top_view(bp, 16, roof=False, crew=crew).save(os.path.join(out, 'plan_open.png'), 3)
    side_view(bp, 16).save(os.path.join(out, 'side.png'), 3)
    helm_painting(bp).save(os.path.join(out, 'helm.png'), 3)
    print('wrote', out)
