"""Shared mockup kit: palette, 5x7 font, 3x5 digits, primitives, console, specks."""
import os, re, sys, random
ROOT = os.path.expanduser('~/code/spacehands')
sys.path.insert(0, os.path.join(ROOT, 'tools/art_src/v3'))
sys.path.insert(0, os.path.join(ROOT, 'tools/art_src/v4'))
import pix  # noqa

SRC = open(os.path.join(ROOT, 'game/core/palette.gd')).read()
PAL = dict(re.findall(r'const (\w+) := Color\("(\w+)"\)', SRC))
RGB = {k: tuple(bytes.fromhex(v)) + (255,) for k, v in PAL.items()}

FSRC = open(os.path.join(ROOT, 'game/core/pixel_font.gd')).read()
GLYPHS = {}
for ch, body in re.findall(r'^\t"(\\.|.)": \[(.*?)\],?$', FSRC, re.M):
    ch = ch[1] if ch.startswith('\\') else ch
    GLYPHS[ch] = re.findall(r'"([.#]+)"', body)

# 3x5 digits and a few marks for tight console cells
MICRO = {
    '0': ['###', '#.#', '#.#', '#.#', '###'], '1': ['.#.', '##.', '.#.', '.#.', '###'],
    '2': ['##.', '..#', '.#.', '#..', '###'], '3': ['##.', '..#', '.#.', '..#', '##.'],
    '4': ['#.#', '#.#', '###', '..#', '..#'], '5': ['###', '#..', '##.', '..#', '##.'],
    '6': ['.##', '#..', '###', '#.#', '###'], '7': ['###', '..#', '.#.', '.#.', '.#.'],
    '8': ['###', '#.#', '###', '#.#', '###'], '9': ['###', '#.#', '###', '..#', '##.'],
    '%': ['#.#', '..#', '.#.', '#..', '#.#'], 'x': ['...', '#.#', '.#.', '#.#', '...'],
    '.': ['...', '...', '...', '...', '.#.'], '-': ['...', '...', '###', '...', '...'],
    ' ': ['.', '.', '.', '.', '.'],
}


class Img:
    def __init__(self, w, h, fill='VOID'):
        self.w, self.h = w, h
        self.a = [[RGB[fill] if fill else (0, 0, 0, 0)] * w for _ in range(h)]

    def p(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h and c:
            self.a[y][x] = RGB[c] if isinstance(c, str) else c

    def r(self, x, y, w, h, c):
        for j in range(y, y + h):
            for i in range(x, x + w):
                self.p(i, j, c)

    def hl(self, x, y, w, c): self.r(x, y, w, 1, c)
    def vl(self, x, y, h, c): self.r(x, y, 1, h, c)

    def frame(self, x, y, w, h, c):
        self.hl(x, y, w, c); self.hl(x, y + h - 1, w, c); self.vl(x, y, h, c); self.vl(x + w - 1, y, h, c)

    def paste(self, src, x, y):
        if isinstance(src, Img):
            src = src.a
        pix.paste(self.a, src, x, y)

    def stamp(self, rows, x, y, c, flip=False):
        for j, row in enumerate(rows):
            if flip:
                row = row[::-1]
            for i, ch in enumerate(row):
                if ch == '#':
                    self.p(x + i, y + j, c)

    def text(self, s, x, y, c, shadow=None):
        """5x7 proportional font. y is the cap top. Returns end x."""
        cx = x
        for ch in s:
            if ch == ' ':
                cx += 3; continue
            g = GLYPHS.get(ch) or GLYPHS.get(ch.upper())
            if not g:
                cx += 4; continue
            cols = [i for i in range(len(g[0])) if any(r[i] == '#' for r in g)] or [0]
            l, rgt = min(cols), max(cols)
            trimmed = [r[l:rgt + 1] for r in g]
            if shadow:
                self.stamp(trimmed, cx, y + 1, shadow)
            self.stamp(trimmed, cx, y, c)
            cx += (rgt - l + 1) + 1
        return cx

    def tw(self, s):
        n = 0
        for ch in s:
            if ch == ' ':
                n += 3; continue
            g = GLYPHS.get(ch) or GLYPHS.get(ch.upper())
            if not g:
                n += 4; continue
            cols = [i for i in range(len(g[0])) if any(r[i] == '#' for r in g)] or [0]
            n += max(cols) - min(cols) + 2
        return n - 1

    def micro(self, s, x, y, c):
        cx = x
        for ch in s:
            g = MICRO[ch]
            self.stamp(g, cx, y, c)
            cx += len(g[0]) + 1
        return cx

    def mw(self, s):
        return sum(len(MICRO[ch][0]) + 1 for ch in s) - 1

    def crop(self, x, y, w, h):
        o = Img(w, h, None)
        o.a = [row[x:x + w] for row in self.a[y:y + h]]
        return o

    def save(self, path, k=1):
        pix.write(path, pix.scale(self.a, k) if k > 1 else self.a)


def load(path):
    a = pix.read(path)
    o = Img(len(a[0]), len(a), None)
    o.a = [list(r) for r in a]
    return o


# ---------------------------------------------------------------- panels
def panel(im, x, y, w, h, face='NIGHT', edge='SLATE', lit='STEEL'):
    """PixelPanel-ish: 2px clipped corners, lit top, VOID underside."""
    im.r(x + 1, y, w - 2, h, face); im.r(x, y + 1, w, h - 2, face)
    im.hl(x + 2, y, w - 4, lit)
    im.vl(x, y + 2, h - 4, edge); im.vl(x + w - 1, y + 2, h - 4, edge)
    im.p(x + 1, y + 1, lit); im.p(x + w - 2, y + 1, lit)
    im.hl(x + 2, y + h - 1, w - 4, edge)
    im.p(x + 1, y + h - 2, edge); im.p(x + w - 2, y + h - 2, edge)
    im.hl(x + 2, y + h, w - 4, 'VOID')


def button(im, x, y, w, h, label, pressed=False, dark=False):
    face = 'ORANGE' if pressed else ('NIGHT' if dark else 'DUSK')
    edge = 'RUST' if pressed else 'SLATE'
    lit = 'CREAM' if pressed else 'STEEL'
    im.r(x + 1, y, w - 2, h - 2, face); im.r(x, y + 1, w, h - 4, face)
    im.hl(x + 1, y, w - 2, lit)
    im.hl(x + 1, y + h - 2, w - 2, edge); im.hl(x + 1, y + h - 1, w - 2, 'VOID')
    col = 'VOID' if pressed else ('SLATE' if dark else 'HAZE')
    tx = x + (w - im.tw(label)) // 2
    im.text(label, tx, y + (h - 2 - 7) // 2, col)


def band(im, y, labels, pressed, h=16):
    """The view band: same skin as the venue band, but on a ship."""
    im.r(0, y, im.w, h, 'VOID')
    im.hl(0, y, im.w, 'NIGHT')
    n = len(labels)
    gap = 2
    w = (im.w - 4 - gap * (n - 1)) // n
    for i, l in enumerate(labels):
        button(im, 2 + i * (w + gap), y + 2, w, h - 3, l, pressed=(i == pressed))


# ---------------------------------------------------------------- icons 7x7
ICONS = {
    'speed':  ['.......', '#..#...', '.#..#..', '..#..#.', '.#..#..', '#..#...', '.......'],
    'hull':   ['#######', '#.....#', '#.....#', '#.....#', '.#...#.', '..#.#..', '...#...'],
    'elec':   ['...##..', '..##...', '.##....', '#####..', '...##..', '..##...', '.##....'],
    'engine': ['.####..', '#....#.', '#.##.##', '#.##.#.', '#.##.##', '#....#.', '.####..'],
    'helm':   ['...#...', '.#.#.#.', '..###..', '####.##', '..###..', '.#.#.#.', '...#...'],
    'cargo':  ['.#####.', '#.#.#.#', '#######', '#.#.#.#', '#######', '#.#.#.#', '.#####.'],
    'weapons': ['...#...', '..###..', '.#...#.', '###.###', '.#...#.', '..###..', '...#...'],
    'sensors': ['#......', '.#..##.', '..##..#', '..#.#.#', '..#..#.', '.#.##..', '#......'],
    'shields': ['.#####.', '#.....#', '#..#..#', '#.###.#', '#..#..#', '.#...#.', '..###..'],
    'life':   ['.......', '.##.##.', '#######', '#######', '.#####.', '..###..', '...#...'],
    'mining': ['#......', '.#.....', '..#.###', '...###.', '...##..', '...#.#.', '......#'],
}

# crew marks 3x5: a person, a robot
MARK = {
    'hand':  ['.#.', '###', '.#.', '#.#', '...'],
    'robot': ['###', '#.#', '###', '#.#', '...'],
}

STATE = {
    # icon colour, bar on, bar off
    'hand':    ('GOLD', 'GOLD', 'DUSK'),
    'you':     ('CREAM', 'GOLD', 'DUSK'),
    'robot':   ('STEEL', 'TEAL', 'DUSK'),
    'damaged': ('RED', 'RED', 'WINE'),
    'offline': ('SLATE', 'DUSK', 'NIGHT'),
}


def seg(im, x, y, n, level, on, off, w=3, h=2, gap=1):
    lit = round(level * n)
    for i in range(n):
        im.r(x + i * (w + gap), y, w, h, on if i < lit else off)


# ---------------------------------------------------------------- specks
def speck(im, x, y, cols, frame=0, me=False, robot=False):
    """x, y = feet (bottom middle), cols = [top, skin, outfit, shade, legs]."""
    x -= 1; y -= 5
    im.hl(x - 1, y + 6, 5, 'VOID')
    if robot:
        im.r(x, y, 3, 2, 'PEWTER'); im.p(x + 1, y + 1, 'CYAN')
        im.r(x, y + 2, 3, 2, 'IRON'); im.p(x + 1, y + 2, 'PEWTER')
        im.p(x, y + 4, 'GUNMETAL'); im.p(x + 2, y + 4, 'GUNMETAL')
        im.p(x, y + 5, 'GUNMETAL'); im.p(x + 2, y + 5, 'GUNMETAL')
        return
    top, skin, outfit, shade, legs = cols
    im.p(x + 1, y, top); im.p(x + 1, y + 1, skin)
    im.hl(x, y + 2, 3, outfit); im.p(x + 1, y + 3, shade)
    im.p(x, y + 3, skin); im.p(x + 2, y + 3, skin)
    if frame == 0:
        im.vl(x, y + 4, 2, legs); im.vl(x + 2, y + 4, 2, legs)
    else:
        im.vl(x + 1, y + 4, 2, legs)
    if me:
        im.p(x + 1, y - 3, 'GOLD'); im.hl(x, y - 4, 3, 'GOLD')


PEOPLE = [
    ['CHESTNUT', 'PEACH', 'ORANGE', 'RUST', 'SLATE'],   # you
    ['UMBER', 'COCOA', 'ENAMEL', 'OXIDE', 'DUSK'],
    ['GOLD', 'SHELL', 'BLUE', 'ABYSS', 'SLATE'],
    ['VOID', 'TAWNY', 'MAUVE', 'PLUM', 'SOOT'],
    ['MIST', 'APRICOT', 'GREEN', 'PINE', 'DUSK'],
]


def stars(im, x, y, w, h, seed=3, dens=0.012, streak=0):
    rnd = random.Random(seed)
    for _ in range(int(w * h * dens)):
        sx, sy = rnd.randrange(w), rnd.randrange(h)
        c = rnd.choice(['SLATE', 'SLATE', 'STEEL', 'STEEL', 'HAZE', 'MIST', 'BONE'])
        if streak and c in ('HAZE', 'MIST', 'BONE'):
            L = rnd.randint(1, streak)
            for k in range(L):
                im.p(x + sx - k, y + sy, 'STEEL' if k else c)
        else:
            im.p(x + sx, y + sy, c)
