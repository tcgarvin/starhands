"""Indexed canvas for the v3 room paintings: every pixel is a Spacehands 40
colour name, so nothing off-palette can be drawn. Primitives favour the v3
rules: rounded and chamfered shapes, bands for cylinders, solid light rings.
"""
import math
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
import pix  # noqa: E402
from ramps import DARKER, LIGHTER, WARMER, COOLER, RAMPS, RAMP_OF  # noqa: E402,F401  (Spacehands 96 steps)

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
PAL = {k: v for k, v in re.findall(r'const (\w+) := Color\("(\w+)"\)',
                                     open(os.path.join(ROOT, 'game/core/palette.gd')).read())}
RGB = {k: tuple(bytes.fromhex(v)) + (255,) for k, v in PAL.items()}


class Canvas:
    def __init__(self, w, h, fill='VOID'):
        self.w, self.h = w, h
        self.a = [[fill] * w for _ in range(h)]
        self.clip = None

    # -- basics
    def p(self, x, y, c):
        x, y = int(x), int(y)
        if c is None or not (0 <= x < self.w and 0 <= y < self.h):
            return
        if self.clip and not (self.clip[0] <= x < self.clip[2] and self.clip[1] <= y < self.clip[3]):
            return
        if callable(c):
            c = c(x, y, self.a[y][x])
            if c is None:
                return
        assert c in PAL, c
        self.a[y][x] = c

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.a[y][x]
        return None

    def r(self, x, y, w, h, c):
        for j in range(int(y), int(y + h)):
            for i in range(int(x), int(x + w)):
                self.p(i, j, c)

    def hl(self, x, y, w, c):
        self.r(x, y, w, 1, c)

    def vl(self, x, y, h, c):
        self.r(x, y, 1, h, c)

    def line(self, x, y, u, v, c, w=1):
        n = max(abs(x - u), abs(y - v), 1)
        for i in range(n + 1):
            self.r(x + round((u - x) * i / n), y + round((v - y) * i / n), w, w, c)

    def poly(self, pts, c):
        """Fill a polygon (scanline, pixel centres)."""
        ys = [p[1] for p in pts]
        for y in range(int(min(ys)), int(max(ys)) + 1):
            xs = []
            n = len(pts)
            for i in range(n):
                (x1, y1), (x2, y2) = pts[i], pts[(i + 1) % n]
                if (y1 <= y + .5 < y2) or (y2 <= y + .5 < y1):
                    xs.append(x1 + (y + .5 - y1) * (x2 - x1) / (y2 - y1))
            xs.sort()
            for a, b in zip(xs[::2], xs[1::2]):
                for x in range(int(math.ceil(a - .5)), int(math.floor(b - .5)) + 1):
                    self.p(x, y, c)

    def ell(self, cx, cy, rx, ry, c):
        for y in range(int(cy - ry - 1), int(cy + ry + 2)):
            for x in range(int(cx - rx - 1), int(cx + rx + 2)):
                if ((x + .5 - cx) / (rx + .01)) ** 2 + ((y + .5 - cy) / (ry + .01)) ** 2 <= 1:
                    self.p(x, y, c)

    def ring(self, cx, cy, r0, r1, c, ry=None):
        """Annulus between r0 and r1 (pixel centres); ry scales vertically."""
        k = (ry / r1) if ry else 1
        for y in range(int(cy - r1 * k - 2), int(cy + r1 * k + 2)):
            for x in range(int(cx - r1 - 2), int(cx + r1 + 2)):
                d = math.hypot(x + .5 - cx, (y + .5 - cy) / k)
                if r0 <= d < r1:
                    self.p(x, y, c)

    def rrect(self, x, y, w, h, rad, c):
        """Rounded rectangle with corner radius rad."""
        for j in range(h):
            for i in range(w):
                dx = max(rad - i - .5, 0, i + .5 - (w - rad))
                dy = max(rad - j - .5, 0, j + .5 - (h - rad))
                if dx * dx + dy * dy <= rad * rad + .2:
                    self.p(x + i, y + j, c)

    def chamfer(self, x, y, w, h, k, c):
        """Rectangle with 45-degree corner cuts of k px."""
        for j in range(h):
            cut = max(0, k - j, k - (h - 1 - j))
            self.r(x + cut, y + j, w - 2 * cut, 1, c)

    def dither(self, x, y, w, h, c, phase=0):
        for j in range(int(y), int(y + h)):
            for i in range(int(x), int(x + w)):
                if (i + j + phase) % 2 == 0:
                    self.p(i, j, c)

    def bands(self, x, y, length, cols, horizontal=True):
        """A cylinder: parallel bands of colours across its diameter."""
        for k, c in enumerate(cols):
            if horizontal:
                self.r(x, y + k, length, 1, c)
            else:
                self.r(x + k, y, 1, length, c)

    def stamp(self, x, y, key, rows):
        for j, row in enumerate(rows.strip('\n').split('\n')):
            for i, ch in enumerate(row):
                if ch in key:
                    self.p(x + i, y + j, key[ch])

    def remap(self, x, y, w, h, table):
        """Replace colours inside a box by a name->name table (relighting)."""
        for j in range(int(y), int(y + h)):
            for i in range(int(x), int(x + w)):
                c = self.get(i, j)
                if c in table:
                    self.p(i, j, table[c])

    def remap_fn(self, fn, table):
        for j in range(self.h):
            for i in range(self.w):
                if fn(i, j) and self.a[j][i] in table:
                    self.a[j][i] = table[self.a[j][i]]

    def copy(self):
        c = Canvas(self.w, self.h)
        c.a = [row[:] for row in self.a]
        return c

    def img(self):
        return [[RGB[c] for c in row] for row in self.a]

    def save(self, path):
        pix.write(path, self.img())


# Frozen relight tables the v3 paintings (Spacehands 40) were made with; keep
# them so re-running rooms.py/venues.py gives the same pictures. New art uses
# the generated Spacehands 96 tables above: DARKER, LIGHTER, WARMER, COOLER.
# Light ramps for relighting: one step up / down.
UP = {'VOID': 'NIGHT', 'NIGHT': 'DUSK', 'DUSK': 'SLATE', 'SLATE': 'STEEL', 'STEEL': 'HAZE', 'HAZE': 'MIST',
      'MIST': 'PALE', 'PALE': 'BONE', 'SOOT': 'GUNMETAL', 'GUNMETAL': 'STEEL', 'OXIDE': 'ENAMEL',
      'ENAMEL': 'SEAFOAM', 'SEAFOAM': 'CELADON', 'PLUM': 'MAUVE', 'MAUVE': 'SIENNA', 'UMBER': 'RUST',
      'RUST': 'COPPER', 'COPPER': 'BRASS', 'BRASS': 'GOLD', 'GOLD': 'CREAM', 'ESPRESSO': 'CHESTNUT',
      'CHESTNUT': 'SIENNA', 'SIENNA': 'PEACH', 'PEACH': 'APRICOT', 'PETROL': 'OXIDE', 'PINE': 'ENAMEL',
      'ABYSS': 'ORBIT', 'WINE': 'MAUVE'}
DOWN = {'NIGHT': 'VOID', 'DUSK': 'NIGHT', 'SLATE': 'DUSK', 'STEEL': 'SLATE', 'HAZE': 'STEEL', 'MIST': 'HAZE',
        'PALE': 'MIST', 'BONE': 'PALE', 'GUNMETAL': 'SOOT', 'SOOT': 'VOID', 'ENAMEL': 'OXIDE', 'OXIDE': 'SOOT',
        'SEAFOAM': 'ENAMEL', 'CELADON': 'SEAFOAM', 'MAUVE': 'PLUM', 'PLUM': 'VOID', 'SIENNA': 'CHESTNUT',
        'CHESTNUT': 'ESPRESSO', 'ESPRESSO': 'UMBER', 'UMBER': 'VOID', 'RUST': 'UMBER', 'COPPER': 'RUST',
        'BRASS': 'COPPER', 'GOLD': 'BRASS', 'CREAM': 'GOLD', 'PEACH': 'SIENNA', 'APRICOT': 'PEACH',
        'PETROL': 'NIGHT', 'PINE': 'PETROL', 'ORBIT': 'ABYSS', 'ABYSS': 'VOID', 'WINE': 'PLUM',
        'GREEN': 'PINE', 'RED': 'WINE', 'CYAN': 'PETROL', 'YELLOW': 'GOLD', 'ORANGE': 'BRASS',
        'BLUE': 'ORBIT', 'VIOLET': 'PLUM'}
# A warm lamp: what a surface becomes inside the light pool.
WARM = {'VOID': 'PLUM', 'NIGHT': 'PLUM', 'DUSK': 'MAUVE', 'SLATE': 'MAUVE', 'STEEL': 'SIENNA',
        'HAZE': 'PEACH', 'SOOT': 'UMBER', 'GUNMETAL': 'ESPRESSO', 'PLUM': 'MAUVE', 'MAUVE': 'SIENNA',
        'OXIDE': 'ESPRESSO', 'ENAMEL': 'CHESTNUT', 'UMBER': 'RUST', 'ESPRESSO': 'CHESTNUT',
        'RUST': 'COPPER', 'COPPER': 'BRASS', 'CHESTNUT': 'SIENNA'}
