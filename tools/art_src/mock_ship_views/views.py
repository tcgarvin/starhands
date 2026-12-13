"""Picture generators for the three distances: OUTSIDE, SHIP (cutaway), DECK."""
import os, random
from kit import Img, load, stars, speck, PEOPLE, ROOT, RGB
import chars as V4  # tools/art_src/v4/chars.py

ROOMS = os.path.join(ROOT, 'game/art/rooms')

# ---------------------------------------------------------------- hull styles
STYLES = {
    # shell ramp outline->light, trim, window
    'brass':  dict(shell=['UMBER', 'RUST', 'COPPER', 'BRASS', 'GOLD'], trim='ORANGE', glass=['DEEPSEA', 'GLASS', 'ICE']),
    'enamel': dict(shell=['PINE', 'OXIDE', 'ENAMEL', 'SEAFOAM', 'CELADON'], trim='CREAM', glass=['DEEPSEA', 'GLASS', 'ICE']),
    'iron':   dict(shell=['SOOT', 'GUNMETAL', 'IRON', 'PEWTER', 'ASH'], trim='RED', glass=['WINE', 'CRIMSON', 'ROSE']),
}


def exterior(im, x, y, L, H, style='brass', flame=True, facing=1, cabin=True, pods=0):
    """A side-on hull, nose to the right. x,y = top-left of the body box."""
    st = STYLES[style]
    o, d, b, B, g = st['shell']
    def P(i, j, c):
        im.p(x + (i if facing > 0 else L - 1 - i), y + j, c)
    # body: rows shaded top light -> bottom dark, nose tapers over last H px
    for j in range(H):
        t = j / max(1, H - 1)
        col = g if j == 1 else (B if t < 0.4 else (b if t < 0.75 else d))
        nose_cut = abs(j - H * 0.55) * 1.1
        for i in range(L):
            if i > L - H and (i - (L - H)) > (H - nose_cut):
                continue
            P(i, j, col)
    # outline
    for i in range(L):
        P(i, 0, o)
    for i in range(L - H // 2):
        P(i, H - 1, o)
    for j in range(H):
        P(0, j, o)
    # panel seams and portholes
    for i in range(6, L - H, 7):
        for j in range(2, H - 2):
            if (j + i) % 3 == 0:
                P(i, j, d)
    for i in range(8, L - H, 7):
        P(i, H // 2 - 1, st['glass'][2]); P(i, H // 2, st['glass'][1])
    # trim stripe
    for i in range(1, L - H // 2):
        P(i, H - 3, st['trim'])
    # cabin bump with window
    if cabin:
        cx = L - H - 8
        for i in range(cx, cx + 9):
            P(i, -2, o); P(i, -1, B)
        P(cx - 1, -1, o); P(cx + 9, -1, o)
        for i in range(cx + 2, cx + 8):
            P(i, 1, st['glass'][1]); P(i, 2, st['glass'][0])
        P(cx + 7, 1, st['glass'][2])
    for k in range(pods):
        px = 6 + k * 12
        for i in range(px, px + 8):
            P(i, H, o); P(i, H + 1, d)
    # engine block + flame, at the back
    for j in range(2, H - 2):
        P(-1, j, 'GUNMETAL'); P(-2, j, 'IRON')
    if flame:
        fl = ['CREAM', 'FLARE', 'ORANGE', 'EMBER']
        for j in range(3, H - 3):
            for k, c in enumerate(fl):
                if k < 2 + (j % 2):
                    P(-3 - k, j, c)
        P(-7, H // 2, 'EMBER')


def small_ship(im, x, y, facing, style='iron', flame=True):
    """A distant ship: 14x5 silhouette, low contrast (atmosphere rule)."""
    rows = ['....####......', '.##########...', '#############.', '.##########...', '....##........']
    c = {'iron': 'STEEL', 'brass': 'HAZE', 'enamel': 'STEEL'}[style]
    for j, r in enumerate(rows):
        for i, ch in enumerate(r):
            if ch == '#':
                im.p(x + (i if facing > 0 else 13 - i), y + j, 'SLATE' if j == 3 else c)
    if flame:
        im.p(x + (-1 if facing > 0 else 14), y + 2, 'ORANGE')


def chevron(im, x, y, facing, c):
    rows = ['#..', '.#.', '..#', '.#.', '#..']
    im.stamp(rows, x, y, c, flip=facing < 0)


# ---------------------------------------------------------------- OUTSIDE
def outside(w, h, busy=False, docked=False, phase=0):
    im = Img(w, h, 'VOID')
    stars(im, 0, 0, w, h, seed=11, dens=0.010, streak=0)
    stars(im, 0, 0, w, h, seed=5, dens=0.006, streak=4)
    cy = h // 2 + 6
    # origin: Brassmoor ring receding at the left edge
    import math
    for a in range(0, 360):
        r = 54
        px, py = -30 + r * math.cos(math.radians(a)) * 0.6, cy - 6 + r * math.sin(math.radians(a))
        for t in range(5):
            im.p(int(px) + t, int(py), ['DUSK', 'SLATE', 'STEEL', 'HAZE', 'SLATE'][t])
    for k in range(6):
        im.p(4 + (k % 2), cy - 34 + k * 11, 'ORANGE')
    im.text('Brassmoor', 4, 18, 'SLATE')
    # destination: Kettle Reach, small and ahead
    kx, ky = w - 22, cy - 22
    im.r(kx, ky + 3, 9, 3, 'SLATE'); im.r(kx + 3, ky, 3, 9, 'SLATE')
    im.p(kx + 4, ky + 4, 'CYAN'); im.p(kx + 1, ky + 4, 'HAZE'); im.p(kx + 7, ky + 4, 'HAZE')
    im.text('Kettle Reach', kx - 54, ky - 12, 'STEEL')
    # the lane: a dotted guide
    for i in range(0, w, 6):
        im.p(i, cy + 14, 'NIGHT')
    # other ships (at most three, chosen by the server)
    if busy:
        small_ship(im, 118, cy - 30, -1, 'iron')     # oncoming
        small_ship(im, 30, cy + 22, 1, 'enamel')     # same way, behind
        small_ship(im, 140, cy + 30, 1, 'brass')     # fleet-mate
        im.p(147, cy + 27, 'GOLD'); im.hl(146, cy + 26, 3, 'GOLD')
        # everyone else: edge chevrons with counts
        chevron(im, 2, cy - 40, -1, 'HAZE'); im.micro('12', 7, cy - 40, 'HAZE')
        chevron(im, w - 5, cy - 40, 1, 'HAZE'); im.micro('20', w - 14, cy - 40, 'HAZE')
    else:
        small_ship(im, 132, cy - 26, -1, 'iron')
    # our ship, centred, a touch left so the bow has room
    exterior(im, 62, cy - 6, 44, 11, 'brass', flame=not docked)
    im.p(84, cy - 14, 'GOLD'); im.hl(83, cy - 15, 3, 'GOLD')   # you're aboard
    return im


# ---------------------------------------------------------------- SHIP cutaway
ROOMDEF = {
    'helm':   dict(wall='DUSK', machine='helm', lamp=True),
    'elec':   dict(wall='DUSK', machine='elec', lamp=True),
    'engine': dict(wall='NIGHT', machine='engine', lamp=False),
    'cargo':  dict(wall='NIGHT', machine='cargo', lamp=False),
    'galley': dict(wall='PLUM', machine='galley', lamp=True),
    'bunks':  dict(wall='PLUM', machine='bunks', lamp=True),
    'mining': dict(wall='NIGHT', machine='mining', lamp=False),
    'weapons': dict(wall='NIGHT', machine='weapons', lamp=False),
}


def machine(im, kind, x, y, lit):
    """A tiny station glyph standing on the floor at y."""
    if kind == 'elec':
        im.r(x, y - 9, 6, 9, 'ENAMEL' if lit else 'OXIDE'); im.vl(x, y - 9, 9, 'PINE')
        im.p(x + 2, y - 7, 'GOLD' if lit else 'WINE'); im.p(x + 4, y - 7, 'GREEN' if lit else 'WINE')
        im.hl(x + 2, y - 4, 3, 'SEAFOAM' if lit else 'PINE')
    elif kind == 'helm':
        im.r(x, y - 5, 7, 5, 'IRON'); im.hl(x, y - 5, 7, 'PEWTER')
        im.r(x + 1, y - 9, 5, 3, 'TEAL'); im.p(x + 2, y - 8, 'CYAN')
    elif kind == 'engine':
        im.r(x, y - 10, 9, 10, 'GUNMETAL'); im.r(x + 2, y - 8, 5, 5, 'EMBER')
        im.r(x + 3, y - 7, 3, 3, 'ORANGE'); im.p(x + 4, y - 6, 'CREAM')
        im.hl(x, y - 10, 9, 'IRON')
    elif kind == 'cargo':
        for k, c in enumerate(['SIENNA', 'TAWNY', 'MOSS', 'SIENNA']):
            im.r(x + k * 7, y - 6, 6, 6, c); im.hl(x + k * 7, y - 6, 6, 'APRICOT' if c == 'SIENNA' else 'SAND')
        im.r(x + 3, y - 12, 6, 6, 'TAWNY'); im.hl(x + 3, y - 12, 6, 'SAND')
    elif kind == 'galley':
        im.r(x, y - 4, 10, 4, 'COCOA'); im.hl(x, y - 4, 10, 'BRONZE')
        im.p(x + 2, y - 5, 'BONE'); im.p(x + 6, y - 5, 'CREAM')
    elif kind == 'bunks':
        for k in range(2):
            im.r(x, y - 4 - k * 6, 12, 2, 'MAUVE'); im.hl(x, y - 4 - k * 6, 12, 'ORCHID')
    elif kind == 'mining':
        im.r(x, y - 7, 8, 7, 'IRON'); im.r(x + 8, y - 5, 5, 2, 'MUSTARD')
    elif kind == 'weapons':
        im.r(x, y - 6, 7, 6, 'IRON'); im.r(x + 7, y - 4, 6, 2, 'GUNMETAL')


def cutaway(im, ox, oy, mods, cw, ch, style='brass', people=(), lit=True, flame=True, nose=True):
    """Assemble a cutaway from a module grid. mods: (col, row, w, kind).
    Rows are decks. The shell is a profile around the grid (rounded stern,
    a dorsal spine, a keel), shaded in bands from the key light above-left."""
    import math
    st = STYLES[style]
    o, d, b, B, g = st['shell']
    cols = max(c + w for c, r, w, k in mods)
    rows = max(r for c, r, w, k in mods) + 1
    W, H = cols * cw, rows * ch
    x0, y0 = ox, oy
    sh = 3
    top0, bot0 = y0 - sh, y0 + H + sh
    L = W + 2 * sh
    noseL = int((H + 2 * sh) * 0.7) if nose else 0
    def prof(i):
        # rounded stern over the first 6 px, a slight dorsal rise mid-ship
        t = i / max(1, L - 1)
        rise = int(3 * math.sin(math.pi * min(1, max(0, (t - 0.15) / 0.7))))
        stern = max(0, 6 - i)
        return top0 - rise + stern // 2, bot0 + rise // 2 - stern // 2
    for i in range(L + noseL):
        if i < L:
            tp, bt = prof(i)
        else:
            k = (i - L) / max(1, noseL)
            tp0, bt0 = prof(L - 1)
            mid = (tp0 + bt0) * 0.55
            tp = int(tp0 + (mid - tp0) * k ** 1.3); bt = int(bt0 - (bt0 - mid) * k ** 0.9)
        for j in range(tp, bt):
            dy = (j - tp) / max(1, bt - tp)
            c = g if j == tp + 1 else (B if dy < 0.3 else (b if dy < 0.7 else d))
            if j == tp or j == bt - 1:
                c = o
            im.p(ox - sh + i, j, c)
    # nose window
    if nose:
        for j in range(3, 7):
            for i in range(2, 9 - j):
                im.p(x0 + W + sh + i, y0 + j - 1, st['glass'][1] if j < 5 else st['glass'][0])
        im.p(x0 + W + sh + 2, y0 + 2, st['glass'][2])
    # spine: antenna and a lamp
    im.vl(x0 + W // 3, top0 - 9, 6, 'PEWTER'); im.p(x0 + W // 3, top0 - 10, 'RED')
    im.hl(x0 + W // 2 - 6, top0 - 4, 12, o); im.hl(x0 + W // 2 - 5, top0 - 5, 10, B)
    # engines
    for j in range(2, H - 2, 7):
        im.r(x0 - sh - 4, y0 + j, 4, 5, 'GUNMETAL'); im.hl(x0 - sh - 4, y0 + j, 4, 'PEWTER')
        im.hl(x0 - sh - 4, y0 + j + 4, 4, 'SOOT')
        if flame:
            for k, c in enumerate(['CREAM', 'FLARE', 'ORANGE', 'EMBER', 'EMBER']):
                hh = 3 if k < 3 else 1
                im.vl(x0 - sh - 5 - k, y0 + j + 1 + (1 if k >= 3 else 0), hh, c)
    # the cut: interior
    im.r(x0, y0, W, H, 'VOID')
    for c, r, w, kind in mods:
        rx, ry, rw = x0 + c * cw, y0 + r * ch, w * cw
        rd = ROOMDEF[kind]
        wall = rd['wall'] if lit else 'NIGHT'
        lower = {'DUSK': 'SLATE', 'PLUM': 'MAUVE', 'NIGHT': 'DUSK'}[wall]
        im.r(rx + 1, ry + 2, rw - 2, ch - 4, wall)              # back wall
        im.r(rx + 1, ry + ch - 7, rw - 2, 3, lower)              # wainscot, lighter
        im.hl(rx + 1, ry + 2, rw - 2, 'NIGHT')                   # ceiling shadow (AO)
        im.hl(rx + 1, ry + ch - 4, rw - 2, {'SLATE': 'DUSK', 'MAUVE': 'PLUM', 'DUSK': 'NIGHT'}[lower])
        im.hl(rx + 1, ry + ch - 3, rw - 2, 'HAZE')               # floor lit edge
        im.hl(rx + 1, ry + ch - 2, rw - 2, 'STEEL')
        im.hl(rx + 1, ry + ch - 1, rw - 2, 'SLATE')
        im.vl(rx, ry, ch, 'GUNMETAL'); im.vl(rx + rw - 1, ry, ch, 'SOOT')   # ribs
        im.p(rx + 1, ry + 2, 'GUNMETAL'); im.p(rx + rw - 2, ry + 2, 'SOOT')  # rib knees
        if rd['lamp'] and lit:
            mx = rx + rw // 2
            im.p(mx, ry + 2, 'CREAM'); im.p(mx - 1, ry + 2, 'GOLD'); im.p(mx + 1, ry + 2, 'GOLD')
            warm = {'DUSK': 'MAUVE', 'PLUM': 'MAUVE'}[wall]
            inner = {'DUSK': 'SIENNA', 'PLUM': 'ORCHID'}[wall]
            im.r(mx - 6, ry + 3, 13, ch - 10, warm)      # two solid wall bands
            im.r(mx - 3, ry + 3, 7, ch - 11, inner)
            im.r(mx - 6, ry + ch - 7, 13, 3, 'SIENNA' if wall == 'DUSK' else 'ORCHID')
            for i in range(-7, 8):
                im.p(mx + i, ry + ch - 3, 'CREAM' if abs(i) < 4 else 'MIST')
        machine(im, rd['machine'], rx + 3, ry + ch - 3, lit)
    for c, r, dx, who in people:
        fx, fy = x0 + c * cw + dx, y0 + r * ch + ch - 3
        if who == 'robot':
            speck(im, fx, fy, None, robot=True)
        elif who == 'you':
            speck(im, fx, fy, PEOPLE[0], me=True)
        else:
            speck(im, fx, fy, PEOPLE[who], frame=who % 2)
    return x0 - sh, y0 - sh, x0 + W + sh + noseL, y0 + H + sh


TUG = [(0, 0, 2, 'engine'), (2, 0, 2, 'elec'), (4, 0, 2, 'helm'),
       (0, 1, 4, 'cargo'), (4, 1, 2, 'bunks')]
TUG_PEOPLE = [(2, 0, 16, 'you'), (0, 0, 14, 'robot'), (4, 0, 12, 1), (0, 1, 30, 'robot'), (4, 1, 22, 3)]


def ship_view(w, h, mode='cruise'):
    compact = mode == 'compact'
    if compact:
        mode = 'cruise'
    im = Img(w, h, 'VOID')
    stars(im, 0, 0, w, h, seed=7, dens=0.012, streak=3 if mode == 'cruise' else 0)
    cw, ch = (18, 20) if not compact else (18, 15)
    ox = {'cruise': 16, 'mining': 14, 'combat': 10}[mode]
    oy = h // 2 - ch + (3 if compact else 6)
    if mode == 'mining':
        # an asteroid off the bow, a beam from the mining arm
        ax, ay = w - 34, oy + 2 * ch + 30
        for j in range(-14, 15):
            for i in range(-12, 13):
                if (i * i) / 144 + (j * j) / 196 < 1 + 0.12 * ((i * 7 + j * 3) % 5 - 2) / 2:
                    c = 'STONE' if i + j < -6 else ('CHAR' if i + j < 8 else 'SOOT')
                    im.p(ax + i, ay + j, c)
        for (i, j) in [(-4, -5), (3, 2), (-2, 6), (5, -7)]:
            im.p(ax + i, ay + j, 'CHALK')
        im.p(ax - 9, ay + 1, 'LIME'); im.p(ax - 8, ay + 2, 'ACID')
    if mode == 'combat':
        # the other ship at the far edge, bleeding off: big enough to read its class
        exterior(im, w - 34, oy - 22, 44, 13, 'iron', flame=True, facing=-1)
        im.text('Corsair', w - 38, oy - 34, 'RED')
    mods = TUG if mode == 'cruise' else TUG[:4] + [(4, 1, 2, 'mining' if mode == 'mining' else 'weapons')]
    ppl = TUG_PEOPLE if mode == 'cruise' else TUG_PEOPLE[:4] + [(4, 1, 20, 2)]
    box = cutaway(im, ox, oy, mods, cw, ch, 'brass', ppl)
    if mode == 'mining':
        sx, sy = ox + 4 * 19 + 30, box[3] + 1     # the arm under the mining bay
        im.r(sx - 1, sy - 1, 4, 3, 'IRON'); im.p(sx, sy + 1, 'MUSTARD')
        n = (ax - 10) - sx
        for k in range(n):
            px, py = sx + 1 + k, sy + 2 + k * (ay - 4 - sy - 2) // n
            im.p(px, py, 'ACID' if k % 3 else 'LIME'); im.p(px, py + 1, 'MOSS')
        for k in range(4):   # ore chunks drifting back
            im.p(ax - 14 - k * 6, ay - 8 - k * 4 + (k % 2) * 3, 'STONE')
    if mode == 'combat':
        for k in range(4):   # bolts exchanged on a diagonal
            bx, by = w - 36 - k * 9, oy - 18 + k * 5
            im.p(bx, by, 'ROSE'); im.p(bx + 1, by, 'RED'); im.p(bx + 2, by, 'WINE')
        for k in range(3):
            bx, by = box[2] - 14 + k * 9, oy - 2 - k * 5
            im.p(bx, by, 'ICE'); im.p(bx - 1, by, 'CYAN'); im.p(bx - 2, by, 'TEAL')
        im.p(box[2] - 20, oy + 2, 'FLARE'); im.p(box[2] - 19, oy + 1, 'CREAM'); im.p(box[2] - 21, oy + 3, 'EMBER')
    return im


FREIGHTER = [(0, 0, 3, 'engine'), (3, 0, 2, 'elec'), (5, 0, 3, 'galley'), (8, 0, 2, 'bunks'), (10, 0, 2, 'helm'),
             (0, 1, 3, 'engine'), (3, 1, 9, 'cargo'),
             (0, 2, 4, 'cargo'), (4, 2, 4, 'cargo'), (8, 2, 2, 'weapons'), (10, 2, 2, 'bunks')]


def big_ship_view(w, h):
    """A freighter too long for 1x specks: a whole-ship schematic band on
    top (rooms as cells, crew as 1-px pips), your deck at speck scale below."""
    im = Img(w, h, 'VOID')
    stars(im, 0, 0, w, h, seed=9, dens=0.012, streak=3)
    # schematic: 12 cols x 3 decks at 12x8
    cw, ch = 12, 11
    ox, oy = 10, 24
    st = STYLES['enamel']
    cutaway(im, ox, oy, FREIGHTER, cw, ch, 'enamel', people=(), lit=True)
    rnd = random.Random(4)
    for c, r, wdt, k in FREIGHTER:   # crew as pips: robots slate, hands cream, you gold
        for n in range(wdt):
            px, py = ox + (c + n) * cw + 4 + rnd.randrange(4), oy + r * ch + ch - 4
            col = 'SLATE' if rnd.random() < 0.6 else 'CREAM'
            im.p(px, py, col); im.p(px, py - 1, col)
    im.p(ox + 3 * cw + 6, oy + ch - 4, 'GOLD'); im.p(ox + 3 * cw + 6, oy + ch - 5, 'GOLD')
    # the bracket: which slice is shown below
    bx0, bx1 = ox + 2 * cw, ox + 7 * cw
    im.hl(bx0, oy + 3 * ch + 5, bx1 - bx0, 'GOLD')
    im.vl(bx0, oy + 3 * ch + 3, 3, 'GOLD'); im.vl(bx1 - 1, oy + 3 * ch + 3, 3, 'GOLD')
    # your deck below at speck scale
    y2 = oy + 3 * ch + 14
    slice_mods = [(0, 0, 1, 'engine'), (1, 0, 2, 'elec'), (3, 0, 3, 'galley')]
    cutaway(im, 14, y2, slice_mods, 24, 20, 'enamel',
            people=[(1, 0, 18, 'you'), (0, 0, 12, 'robot'), (3, 0, 20, 1), (3, 0, 40, 4), (3, 0, 58, 2)],
            flame=False, nose=False)
    im.text('Deck 1 of 3', 124, y2 + 27, 'STEEL')
    return im


# ---------------------------------------------------------------- DECK
def deck_view(w, h, lit=True):
    """Bottom-anchored crop of the real stack: hull_top, upper_deck, workshop with crew."""
    work = V4.workshop() if lit else pix_read('workshop_dark')
    up = load(os.path.join(ROOMS, 'upper_deck.png'))
    top = load(os.path.join(ROOMS, 'hull_top.png'))
    stack = Img(216, 176, 'VOID')
    stack.paste(top, 0, 0); stack.paste(up, 0, 16); stack.paste(work, 0, 72)
    if h >= 176:
        out = Img(w, h, 'VOID'); out.paste(stack.crop((216 - w) // 2, 0, w, 176), 0, h - 176)
        return out
    return stack.crop((216 - w) // 2, 176 - h, w, h)


def deck_focus(w, h, y_focus=95):
    """Puzzle-window crop: frame the workshop so hats, hands and feet survive."""
    work = Img(216, 104, None); work.a = V4.workshop()
    y0 = max(0, min(104 - h, y_focus - h))
    return work.crop((216 - w) // 2, y0, w, h)


def pix_read(name):
    return load(os.path.join(ROOMS, name + '.png')).a
