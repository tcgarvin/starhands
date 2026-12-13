"""Spacehands 96 ramps for the Python art tools, read from game/core/palette.gd
(the one source). Same step tables as Pal.darker/lighter/warmer/cooler.
"""
import os
import re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
_SRC = open(os.path.join(ROOT, 'game/core/palette.gd')).read()
HEX = dict(re.findall(r'const (\w+) := Color\("(\w+)"\)', _SRC))
RAMPS = {}
for m in re.finditer(r'"(\w+)": \[\[([^\]]*)\], "(\w+)", "(\w+)", "(\w+)", "(\w+)"\]', _SRC):
    RAMPS[m.group(1)] = dict(cols=re.findall(r'"(\w+)"', m.group(2)), below=m.group(3),
                             above=m.group(4), warm=m.group(5), cool=m.group(6))


def lightness(name):
    """OKLab L of a palette colour (0..1)."""
    def lin(v):
        v /= 255
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    h = HEX[name]
    r, g, b = (lin(int(h[i:i + 2], 16)) for i in (0, 2, 4))
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    return 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s


RAMP_OF, DARKER, LIGHTER, WARMER, COOLER = {}, {}, {}, {}, {}
for _r, _e in RAMPS.items():
    _c = _e['cols']
    for _i, _n in enumerate(_c):
        RAMP_OF[_n] = _r
        DARKER[_n] = _c[_i - 1] if _i else _e['below']
        LIGHTER[_n] = _c[_i + 1] if _i < len(_c) - 1 else _e['above']


def match(src, dst):
    """Map a ramp onto its partner: order kept (darker stays darker), each
    colour to a partner colour of near lightness, merging two steps into one
    only when that is clearly closer (it costs 0.08 of lightness)."""
    best, best_cost = None, 1e9
    for a in range(4):
        for b in range(a, 4):
            for c in range(b, 4):
                for d in range(c, 4):
                    js = (a, b, c, d)
                    cost = sum(abs(lightness(src[i]) - lightness(dst[j])) for i, j in enumerate(js))
                    cost += 0.08 * (4 - len(set(js)))
                    if cost < best_cost:
                        best, best_cost = js, cost
    return {src[i]: dst[j] for i, j in enumerate(best)}


for _r, _e in RAMPS.items():
    WARMER.update(match(_e['cols'], RAMPS[_e['warm']]['cols']))
    COOLER.update(match(_e['cols'], RAMPS[_e['cool']]['cols']))

assert len(RAMPS) == 24 and len(RAMP_OF) == 96 == len(HEX), (len(RAMPS), len(RAMP_OF), len(HEX))
