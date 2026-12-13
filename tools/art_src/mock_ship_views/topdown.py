"""Top-down hulls (nose to the right) for NAV and SHIP, from a profile.

A hull family is a half-width profile along the length plus features
(pods, wings, containers, arms). One description renders at any size
class; the SHIP plan is the same hull with the roof lifted.
Light: key from the upper left, as in the side-on rooms.
"""
from kit import Img, RGB

RAMPS = {
    # outline, dark, base, light, rim
    'brass':  ['UMBER', 'RUST', 'COPPER', 'BRASS', 'GOLD'],
    'enamel': ['PINE', 'OXIDE', 'ENAMEL', 'SEAFOAM', 'CELADON'],
    'iron':   ['SOOT', 'GUNMETAL', 'IRON', 'PEWTER', 'ASH'],
    'ochre':  ['SABLE', 'UMBER', 'OCHRE', 'MUSTARD', 'LEMON'],
    'navy':   ['VOID', 'DUSK', 'SLATE', 'STEEL', 'HAZE'],
    'ivory':  ['DUNE', 'SAND', 'PARCHMENT', 'BONE', 'IVORY'],
    'plum':   ['PLUM', 'MAUVE', 'ORCHID', 'LILAC', 'LAVENDER'],
}
TRIM = {'brass': 'ORANGE', 'enamel': 'CREAM', 'iron': 'RED', 'ochre': 'SOOT', 'navy': 'RED',
        'ivory': 'COBALT', 'plum': 'GOLD'}


def lerp_profile(pts, t):
    for (t0, h0), (t1, h1) in zip(pts, pts[1:]):
        if t0 <= t <= t1:
            k = 0 if t1 == t0 else (t - t0) / (t1 - t0)
            return h0 + (h1 - h0) * k
    return 0


# Families. profile: (t from stern 0 to nose 1, half-width as a share of length)
FAMILIES = {
    'tug': dict(  # stubby, broad shoulders, twin engine pods, blunt nose
        ramp='brass', aspect=0.30,
        profile=[(0, .55), (.12, .62), (.55, .62), (.78, .52), (.92, .34), (1, .12)],
        pods=[(0.0, 0.34, .52, .16)],              # (t0, t1, centre offset, half width) both sides
        engines=2, cockpit=.80),
    'hauler': dict(  # long spine, cargo containers clamped along both sides
        ramp='enamel', aspect=0.14,
        profile=[(0, .55), (.06, .55), (.08, .35), (.86, .35), (.93, .55), (.98, .4), (1, .1)],
        containers=(.12, .84, 6), engines=1, cockpit=.94),
    'miner': dict(  # wide body, two forward arms with cutters, ore hopper
        ramp='ochre', aspect=0.34,
        profile=[(0, .45), (.1, .55), (.6, .55), (.72, .4), (.8, .2), (1, .08)],
        arms=(.55, 1.0, .5, .10), engines=2, cockpit=.62),
    'cutter': dict(  # dart with swept wings: patrols and couriers
        ramp='navy', aspect=0.22,
        profile=[(0, .3), (.3, .32), (.7, .22), (1, .02)],
        wings=(.05, .55, 1.7), engines=1, cockpit=.70),
    'liner': dict(  # long rounded oval, rows of windows
        ramp='ivory', aspect=0.20,
        profile=[(0, .55), (.04, .8), (.15, 1), (.8, 1), (.93, .8), (1, .2)],
        windows=True, engines=3, cockpit=.95),
}


def build_mask(fam, L):
    f = FAMILIES[fam]
    W = max(5, round(L * f['aspect']))
    H = W * 2 + 1 + (round(W * 1.5) if f.get('wings') else 0) + (6 if f.get('pods') else 0)
    H += 4
    cy = H // 2
    m = [[0] * L for _ in range(H)]
    def put(x, y, v=1):
        if 0 <= x < L and 0 <= y < H and (v == 1 or m[y][x] != 1):
            m[y][x] = max(m[y][x], v)
    for x in range(L):
        hw = round(lerp_profile(f['profile'], x / (L - 1)) * W)
        for y in range(cy - hw, cy + hw + 1):
            put(x, y)
    for t0, t1, off, phw in f.get('pods', []):
        for x in range(round(t0 * L), round(t1 * L)):
            for s in (-1, 1):
                c = cy + s * round(off * W + 2)
                h = round(phw * W)
                for y in range(c - h, c + h + 1):
                    put(x, y, 2)
    if f.get('containers'):
        t0, t1, n = f['containers']
        span = (t1 - t0) * L
        cw = span / n
        for i in range(n):
            xa, xb = round(t0 * L + i * cw) + 1, round(t0 * L + (i + 1) * cw) - 1
            for x in range(xa, xb):
                for s in (-1, 1):
                    for d in range(round(.36 * W), round(1.0 * W) + 1):
                        put(x, cy + s * d, 3 + i % 3)
    if f.get('arms'):
        t0, t1, off, hw = f['arms']
        for x in range(round(t0 * L), L):
            for s in (-1, 1):
                c = cy + s * round(off * W + 1)
                h = max(1, round(hw * W))
                for y in range(c - h, c + h + 1):
                    put(x, y, 2)
    if f.get('wings'):
        t0, t1, span = f['wings']
        xa, xb = round(t0 * L), round(t1 * L)
        for x in range(xa, xb):
            k = (x - xa) / max(1, xb - xa)
            reach = round(W * span * (1 - k))
            for s in (-1, 1):
                for d in range(0, reach + 1):
                    put(x, cy + s * d, 2)
    return m, W, cy


def render(fam, L, roof=True, style=None, rooms=None, crew=(), flame=True, tag=None):
    """Return an Img of the hull. roof=False draws the deck plan."""
    f = FAMILIES[fam]
    ramp = RAMPS[style or f['ramp']]
    o, d, b, B, g = ramp
    m, W, cy = build_mask(fam, L)
    H = len(m)
    pad = 6
    im = Img(L + pad * 2, H, None)
    X = lambda x: x + pad
    inside = lambda x, y: 0 <= x < L and 0 <= y < H and m[y][x]
    # shading: each column run is a cylinder lit from above-left
    runs = {}
    for x in range(L):
        y = 0
        while y < H:
            if m[y][x]:
                y0 = y
                while y < H and m[y][x]:
                    y += 1
                for yy in range(y0, y):
                    runs[(x, yy)] = (y0, y - 1)
            else:
                y += 1
    for y in range(H):
        for x in range(L):
            v = m[y][x]
            if not v:
                continue
            y0, y1 = runs[(x, y)]
            r = (y - y0) / max(1, y1 - y0)
            lf, rt = inside(x - 1, y), inside(x + 1, y)
            if v >= 3:   # cargo containers: their own paint
                cols = [('SIENNA', 'TAWNY', 'APRICOT'), ('MOSS', 'OLIVE', 'LICHEN'), ('WINE', 'CRIMSON', 'ROSE')][v - 3]
                c = cols[2] if r < 0.2 or not lf else (cols[1] if r < 0.75 else cols[0])
                if not rt:
                    c = cols[0]
            else:
                c = g if r < 0.08 else (B if r < 0.38 else (b if r < 0.72 else d))
                if not lf and r < 0.72:
                    c = B if c == b else c
                if not rt and r > 0.2:
                    c = d
            im.p(X(x), y, c)
    # outline
    for y in range(H):
        for x in range(-1, L + 1):
            if not inside(x, y) and any(inside(x + a, y + c) for a, c in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                im.p(X(x), y, o)
    # seams and details on the roof
    if roof:
        for x in range(6, L - 6, 7):
            for y in range(H):
                if m[y][x] == 1 and inside(x, y - 1) and inside(x, y + 1) and abs(y - cy) > 1:
                    if (y + x) % 2 == 0:
                        im.p(X(x), y, d if y > cy else b)
        # trim stripe along the spine
        for x in range(3, L - 4):
            if m[cy][x] == 1:
                im.p(X(x), cy + max(1, W // 3), TRIM[style or f['ramp']] if TRIM[style or f['ramp']] in RGB else 'RED')
        if f.get('windows'):
            for row in (-W + 4, -W + 7, W - 6):
                for x in range(10, L - 12, 3):
                    y = cy + row
                    if inside(x, y) and inside(x, y - 2) and inside(x, y + 2):
                        im.p(X(x), y, 'ICE' if row < 0 else 'GLASS')
            # promenade dome along the spine
            for x in range(L // 4, L * 3 // 4):
                for j in (-2, -1, 0, 1):
                    im.p(X(x), cy + j, 'GLASS' if j < 0 else 'DEEPSEA')
                im.p(X(x), cy - 3, 'BONE'); im.p(X(x), cy + 2, 'SAND')
        # cockpit glass
        cx = round(f['cockpit'] * (L - 1))
        for i in range(-2, 2):
            for j in range(-1, 2):
                if inside(cx + i, cy + j) and inside(cx + i + 1, cy + j):
                    im.p(X(cx + i), cy + j, 'GLASS' if j >= 0 else 'ICE')
        im.p(X(cx - 2), cy - 1, 'FROST')
        # running lights at the widest points
        tops = [y for y in range(H) if any(m[y])]
        im.p(X(L // 2), tops[0], 'RED'); im.p(X(L // 2), tops[-1], 'GREEN')
    else:
        plan(im, m, W, cy, L, pad, rooms or [], crew)
    # engines and flame at the stern (left)
    n = f['engines']
    ys = [cy] if n == 1 else ([cy - W // 2, cy + W // 2] if n == 2 else [cy - W // 2, cy, cy + W // 2])
    for y in ys:
        im.r(X(-2), y - 1, 2, 3, 'GUNMETAL'); im.p(X(-2), y - 1, 'PEWTER')
        if flame:
            for k, c in enumerate(['CREAM', 'FLARE', 'ORANGE', 'EMBER']):
                im.p(X(-3 - k), y, c)
                if k < 2:
                    im.p(X(-3 - k), y - 1, 'ORANGE' if k else 'FLARE'); im.p(X(-3 - k), y + 1, 'EMBER' if k else 'ORANGE')
    return im


# ------------------------------------------------------------------ the plan
ROOMCOL = {
    'engine': ('SOOT', 'CHAR'), 'elec': ('DUSK', 'NIGHT'), 'cargo': ('SABLE', 'UMBER'),
    'helm': ('DUSK', 'NIGHT'), 'bunks': ('PLUM', 'NIGHT'), 'galley': ('UMBER', 'SABLE'),
    'mining': ('SOOT', 'CHAR'), 'weapons': ('SOOT', 'CHAR'),
}


def depth(m, x, y):
    H, L = len(m), len(m[0])
    for r in range(0, 6):
        for a in range(-r, r + 1):
            for c in range(-r, r + 1):
                xx, yy = x + a, y + c
                if not (0 <= xx < L and 0 <= yy < H) or not m[yy][xx]:
                    return r
    return 6


def plan(im, m, W, cy, L, pad, rooms, crew):
    """Roof off: hull wall, floor plates, partition walls, stations, lamps.
    rooms: (x0, x1, kind, side) with side -1 upper half, 1 lower, 0 full."""
    X = lambda x: x + pad
    H = len(m)
    def room_at(x, y):
        for r in rooms:
            x0, x1, k, side = r
            if x0 <= x < x1 and (side == 0 or (side < 0 and y < cy) or (side > 0 and y >= cy)):
                return r
        return None
    warm = ('bunks', 'galley', 'helm', 'elec')
    for y in range(H):
        for x in range(L):
            if m[y][x] != 1:
                continue
            dd = depth(m, x, y)
            if dd <= 2:
                continue
            r = room_at(x, y)
            fl, ln = ROOMCOL.get(r[2], ('NIGHT', 'VOID')) if r else ('NIGHT', 'VOID')
            c = ln if (x % 6 == 0 or y % 6 == 0) else fl
            if dd == 3:
                c = 'VOID'
            im.p(X(x), y, c)
    for x0, x1, k, side in rooms:
        ya = 0 if side >= 0 and side != 1 else cy
        ys = range(0, cy) if side < 0 else (range(cy, H) if side > 0 else range(H))
        inner = [y for y in ys if m[y][x0 + 2] == 1 and depth(m, x0 + 2, y) > 3]
        if not inner:
            continue
        top, bot = inner[0], inner[-1]
        my, mx = (top + bot) // 2, (x0 + x1) // 2
        # lamp pool: two solid rings
        for y in range(top, bot + 1):
            for x in range(x0 + 2, x1 - 1):
                if m[y][x] == 1 and depth(m, x, y) > 3:
                    q = ((x - mx) / ((x1 - x0) * 0.33)) ** 2 + ((y - my) / ((bot - top) * 0.38 + 1)) ** 2
                    if k in warm:
                        if q < 0.35:
                            im.p(X(x), y, 'MAUVE' if k != 'galley' else 'SIENNA')
                        elif q < 1:
                            im.p(X(x), y, 'PLUM' if k != 'galley' else 'MOCHA')
                    elif q < 0.3:
                        im.p(X(x), y, 'SLATE')
        # walls: 2 px, lit top face then shadow, with a door gap
        for y in ys:
            if m[y][x0] == 1 and depth(m, x0, y) > 2 and abs(y - my) > 2:
                im.p(X(x0), y, 'PEWTER'); im.p(X(x0) + 1, y, 'GUNMETAL'); im.p(X(x0) + 2, y, 'VOID')
        if side < 0:
            for x in range(x0, x1):
                if m[cy - 1][x] == 1 and depth(m, x, cy - 1) > 2 and abs(x - mx) > 3:
                    im.p(X(x), cy - 1, 'PEWTER'); im.p(X(x), cy, 'GUNMETAL'); im.p(X(x), cy + 1, 'VOID')
        station(im, k, X(x0 + 4), top + 1, W)
    for x, y, who in crew:
        person(im, X(x), y, who)


def station(im, k, x, y, W):
    """A machine against the upper (port) wall, seen from above."""
    if k == 'elec':
        im.r(x, y, 5, 3, 'ENAMEL'); im.hl(x, y, 5, 'SEAFOAM'); im.p(x + 1, y + 1, 'GOLD'); im.p(x + 3, y + 1, 'GREEN')
    elif k == 'helm':
        im.r(x + 2, y, 5, 3, 'IRON'); im.hl(x + 2, y, 5, 'PEWTER'); im.p(x + 4, y + 1, 'CYAN')
    elif k == 'engine':
        im.r(x, y, 6, 5, 'GUNMETAL'); im.r(x + 1, y + 1, 4, 3, 'EMBER'); im.p(x + 2, y + 2, 'CREAM'); im.p(x + 3, y + 2, 'ORANGE')
    elif k == 'cargo':
        for i in range(3):
            im.r(x + i * 5, y + 1, 4, 4, ['SIENNA', 'TAWNY', 'MOSS'][i]); im.hl(x + i * 5, y + 1, 4, 'SAND')
    elif k == 'bunks':
        for i in range(2):
            im.r(x + i * 6, y, 5, 3, 'MAUVE'); im.r(x + i * 6, y, 2, 3, 'BONE')
    elif k == 'galley':
        im.r(x, y, 8, 3, 'COCOA'); im.hl(x, y, 8, 'BRONZE'); im.p(x + 2, y + 1, 'BONE')
    elif k == 'mining':
        im.r(x, y, 6, 4, 'IRON'); im.p(x + 2, y + 1, 'MUSTARD'); im.p(x + 3, y + 2, 'LIME')
    elif k == 'weapons':
        im.r(x, y, 5, 4, 'IRON'); im.hl(x + 5, y + 1, 3, 'GUNMETAL')


PEOPLE_TOP = [  # hair, skin, outfit, outfit light
    ('CHESTNUT', 'PEACH', 'ORANGE', 'CREAM'),
    ('UMBER', 'COCOA', 'ENAMEL', 'SEAFOAM'),
    ('GOLD', 'SHELL', 'BLUE', 'SKY'),
    ('VOID', 'TAWNY', 'MAUVE', 'ORCHID'),
]


HAND = ['.hhh.', '.hsh.', 'aOOOa', 'aOoOa', 's...s']
ROBOT = ['#####', '#ccc#', '#####', 'x###x', 'x...x']


def person(im, x, y, who):
    """Overhead crew, about 5x5 (Codex's vocabulary): a hand has a round
    head and shoulders with arms; a robot a square housing with a lens bar
    and clamps. x, y = top-left. You get a GOLD locator."""
    if who == 'robot':
        cmap = {'#': 'PEWTER', 'c': 'CYAN', 'x': 'IRON'}
        for j, row in enumerate(ROBOT):
            for i, ch in enumerate(row):
                if ch in cmap:
                    im.p(x + i, y + j, 'ASH' if (ch == '#' and j == 0) else cmap[ch])
        return
    i = 0 if who == 'you' else int(who)
    hair, skin, out, lit = PEOPLE_TOP[i]
    cmap = {'h': hair, 's': skin, 'O': out, 'o': lit, 'a': out}
    for j, row in enumerate(HAND):
        for k, ch in enumerate(row):
            if ch in cmap:
                im.p(x + k, y + j, cmap[ch])
    if who == 'you':
        im.p(x + 2, y - 2, 'GOLD'); im.hl(x + 1, y - 3, 3, 'GOLD')
