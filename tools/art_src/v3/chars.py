"""Spacehands crew v3: layered, Starbound-scale characters.

A 3/4-view figure facing right (mirrored to face left), body 31 px from
crown to sole, in a 32x40 cell with the feet on y=38 and the anchor at
(16, 39). Every part is an ASCII map of material codes; a code is a material
slot and a shade (0 outline, 1 shadow, 2 base, 3 light). Looks pick a ramp
per slot from the Spacehands 40 palette, so one set of maps gives every skin,
hair colour and outfit. The outline is added last: every empty pixel that
touches the figure takes the darkest step of the material it touches
(selective outline), never black.

Run from the repo root:  python3 tools/art_src/v3/chars.py
Writes game/art/chars/crew.json (read by game/ui/crew.gd) and the
customisation sheet docs/art/v3/crew_sheet.png.
"""
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
import pix  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
PAL = {k: v for k, v in re.findall(r'const (\w+) := Color\("(\w+)"\)',
                                     open(os.path.join(ROOT, 'game/core/palette.gd')).read())}

W, H = 32, 40
ANCHOR = (16, 39)

# code -> (slot, shade)
CODES = {
    'z': ('skin', 0), 'k': ('skin', 1), 'K': ('skin', 2), 'j': ('skin', 3),
    'e': ('eye', 0), 'w': ('eye', 3),
    'x': ('hair', 0), 'h': ('hair', 1), 'H': ('hair', 2), 'i': ('hair', 3),
    't': ('torso', 1), 'T': ('torso', 2), 'u': ('torso', 3), '1': ('torso', 0),
    'a': ('sleeve', 1), 'A': ('sleeve', 2), 'b': ('sleeve', 3),
    'p': ('legs', 1), 'P': ('legs', 2), 'q': ('legs', 3),
    'o': ('boots', 1), 'O': ('boots', 2), 'g': ('boots', 3),
    'l': ('belt', 1), 'L': ('belt', 2), 'c': ('belt', 3),
    'n': ('trim', 1), 'N': ('trim', 2), 'm': ('trim', 3),
    'f': ('hat', 1), 'F': ('hat', 2), 'y': ('hat', 3), '0': ('hat', 0),
    's': ('metal', 1), 'S': ('metal', 2), 'v': ('metal', 3),
    'r': ('lens', 1), 'R': ('lens', 2), 'd': ('lens', 3),
    '4': ('outfit', 0), '5': ('outfit', 1), '6': ('outfit', 2), '7': ('outfit', 3),
}

# Ramps: [outline, shadow, base, light]
SKINS = [
    ['CHESTNUT', 'SIENNA', 'PEACH', 'APRICOT'],
    ['ESPRESSO', 'CHESTNUT', 'SIENNA', 'PEACH'],
    ['UMBER', 'ESPRESSO', 'CHESTNUT', 'SIENNA'],
    ['VOID', 'UMBER', 'ESPRESSO', 'CHESTNUT'],
    ['RUST', 'SIENNA', 'APRICOT', 'BONE'],
]
HAIRS = [
    ['VOID', 'NIGHT', 'DUSK', 'SLATE'],          # black
    ['VOID', 'UMBER', 'ESPRESSO', 'CHESTNUT'],    # dark brown
    ['UMBER', 'ESPRESSO', 'CHESTNUT', 'SIENNA'],  # brown
    ['UMBER', 'RUST', 'COPPER', 'BRASS'],         # red
    ['RUST', 'BRASS', 'GOLD', 'CREAM'],           # blond
    ['DUSK', 'STEEL', 'HAZE', 'MIST'],            # grey
    ['NIGHT', 'OXIDE', 'ENAMEL', 'SEAFOAM'],      # dyed teal
    ['UMBER', 'PLUM', 'WINE', 'RED'],             # dyed wine
]
COLOURS = [  # outfit cloth
    ['NIGHT', 'DUSK', 'SLATE', 'STEEL'],          # navy
    ['UMBER', 'RUST', 'COPPER', 'BRASS'],         # rust
    ['SOOT', 'OXIDE', 'ENAMEL', 'SEAFOAM'],       # enamel green
    ['UMBER', 'PLUM', 'WINE', 'MAUVE'],           # wine
    ['NIGHT', 'SLATE', 'STEEL', 'HAZE'],          # steel
    ['RUST', 'BRASS', 'GOLD', 'CREAM'],           # hi-vis
    ['SOOT', 'PETROL', 'ORBIT', 'BLUE'],          # blue
    ['DUSK', 'HAZE', 'MIST', 'PALE'],             # white
]
TROUSERS = [
    ['VOID', 'NIGHT', 'DUSK', 'SLATE'],
    ['VOID', 'UMBER', 'ESPRESSO', 'CHESTNUT'],
    ['VOID', 'SOOT', 'GUNMETAL', 'STEEL'],
    ['VOID', 'SOOT', 'OXIDE', 'ENAMEL'],
]
FIXED = {
    'eye': ['VOID', 'VOID', 'VOID', 'BONE'],
    'boots': ['VOID', 'UMBER', 'ESPRESSO', 'CHESTNUT'],
    'belt': ['UMBER', 'ESPRESSO', 'CHESTNUT', 'GOLD'],
    'metal': ['SOOT', 'STEEL', 'MIST', 'BONE'],
    'lens': ['VOID', 'PETROL', 'CYAN', 'BONE'],
    'trim': ['DUSK', 'HAZE', 'PALE', 'BONE'],
}
HATS = [  # hat ramps by hat style
    None,
    ['UMBER', 'RUST', 'COPPER', 'BRASS'],     # cap (overridden by outfit colour)
    ['UMBER', 'ESPRESSO', 'CHESTNUT', 'SIENNA'],  # goggles strap (leather)
    ['NIGHT', 'WINE', 'RED', 'PEACH'],        # beanie
    ['RUST', 'BRASS', 'GOLD', 'CREAM'],       # hard hat
    ['SOOT', 'GUNMETAL', 'STEEL', 'MIST'],    # headset
]


def part(x0, y0, rows, layer, group):
    return {'x': x0, 'y': y0, 'rows': [r for r in rows.strip('\n').split('\n')], 'layer': layer, 'group': group}


# ---------------------------------------------------------------- the body
# head group: head, face, hair, beard, hat. Authored at the idle position.
HEAD = part(10, 9, """
...KKKKK....
.KKKKKKKKj..
kKKKKKKKKKj.
kKKKKKKKKKK.
kKKKKKKKKKK.
kKKKKeKKweK.
kKKKKeKKweKj
kkKKKKKKKKKK
.kKKKKKKzzK.
..kKKKKKKK..
...kkKKKk...
""", 40, 'head')
NECK = part(14, 20, """
kKK
kKK
""", 38, 'head')
BLINK = part(15, 14, """
K..KK
z..zz
""", 41, 'head')

TORSO = part(11, 21, """
.tTTTTTTu.
tTTTTTTTTu
tTTTTTTTTu
tTTTTTTTTu
tTTTTTTTTu
tTTTTTTTTu
tTTTTTTTTu
lLLLLcLLLl
pPPPPPPPPq
""", 30, 'body')

# arms: far arm (behind the torso) and near arm (in front), per pose
ARMS = {
    'hang': (part(9, 23, """
.a
aa
aa
aa
aa
aa
kk
zk
""", 10, 'body'), part(14, 21, """
.aAb
aAAAb
aAAAb
aAAAb
aAAAb
.aAAb
.aAAb
.aaab
.kKKj
.kKKK
..kz
""", 60, 'body')),
    'fwd': (part(8, 22, """
..a
.aa
.aa
aa.
aa.
aa.
kk.
zk.
""", 10, 'body'), part(15, 22, """
aAAb
aAAb
.aAAb
.aAAb
..aAAb
..aAAb
...kKj
...kKK
....kz
""", 60, 'body')),
    'back': (part(10, 22, """
a.
aa
aa
.aa
.aa
.aa
..kk
..zk
""", 10, 'body'), part(13, 22, """
aAAb
aAAb
aAAb.
aAb..
aAb..
aAb..
kKj..
kKK..
kz...
""", 60, 'body')),
    'reach': (part(9, 23, """
.a
aa
aa
aa
aa
aa
kk
zk
""", 10, 'body'), part(14, 21, """
.aAb.....
aAAAb....
aAAAb....
aAAAbaAb.
.aAAAAAbkKj
..aAAAAbKKK
...aaa..kz
""", 60, 'body')),
    'press': (part(9, 23, """
.a
aa
aa
aa
aa
aa
kk
zk
""", 10, 'body'), part(15, 21, """
.aAb.......
aAAAb......
aAAAAb.....
.aAAAAAAAbkKj
..aAAAAAAbKKK
...aaa.....kz
""", 60, 'body')),
}


def leg(xs, boot, near):
    """A leg from the hip down: one row per entry of xs (left x of a 4 px
    column), then a 3-row boot at boot (left x), toe to the right."""
    rows = []
    y = 30
    for x in xs:
        rows.append((x, y, 'pPPq' if near else 'ppPp'))
        y += 1
    b = [('oOOg', 0), ('oOOOg', 0), ('ooooo', 0)] if near else [('oOOo', 0), ('oOOOo', 0), ('ooooo', 0)]
    for s, _ in b:
        rows.append((boot, y, s))
        y += 1
    return rows


LEGS = {
    'stand': (leg([11] * 6, 11, False), leg([16] * 6, 16, True)),
    'contactA': (leg([11, 11, 10, 10, 9, 9], 8, False), leg([16, 16, 17, 17, 18, 18], 18, True)),
    'passA': (leg([12, 12, 13, 12], 10, False), leg([15] * 6, 15, True)),
    'contactB': (leg([16, 16, 17, 17, 18, 18], 18, False), leg([11, 11, 10, 10, 9, 9], 8, True)),
    'passB': (leg([15] * 6, 15, False), leg([12, 12, 13, 12], 10, True)),
}

# frames: name -> (legs, arms, head dy, body dy)
FRAMES = [
    ('idle', 'stand', 'hang', 0, 0),
    ('breathe', 'stand', 'hang', 0, 1),
    ('walk0', 'contactA', 'back', 0, 0),
    ('walk1', 'passA', 'hang', -1, -1),
    ('walk2', 'contactB', 'fwd', 0, 0),
    ('walk3', 'passB', 'hang', -1, -1),
    ('reach', 'stand', 'reach', 0, 0),
    ('press', 'stand', 'press', 0, 0),
]

# ---------------------------------------------------------------- clothes
# Outfit styles: slot aliases plus overlays on the torso. 'under' maps a
# slot to the trim ramp (undershirt), 'skin' to bare skin.
STYLES = {
    'jacket': {'alias': {}, 'parts': [part(13, 21, """
uu....
.u...n
.....n
.....n
.....n
.....n
""", 32, 'body')]},
    'overalls': {'alias': {'torso': 'trim', 'sleeve': 'trim', 'legs': 'outfit'}, 'parts': [part(12, 21, """
..5...6.
..5...6.
..v...v.
..56667.
..56667.
..56667.
..56667.
""", 32, 'body')]},
    'coat': {'alias': {}, 'parts': [part(11, 21, """
.uu...nu.
..u..n...
.....n...
.....n...
.....n...
.....n...
.....n...
tTTTTTTTTu
tTTTTTTTTu
tTTT..TTTu
tTT....TTu
""", 32, 'body')]},
    'vest': {'alias': {'sleeve': 'skin', 'torso': 'trim'}, 'parts': [part(11, 21, """
.67...67.
5667..667
56667.667
5666666667
5666666667
566666S667
5566666667
4555555554
""", 32, 'body')]},
    'apron': {'alias': {}, 'parts': [part(13, 22, """
.NNNNm
nNNNNNm
nNNNNNm
nNNNNNm
nNnnnNm
nNNNNNm
nNNNNNm
nNNNNNm
nNNNNNm
nNNNNNNm
nnNNNNNm
""", 61, 'body')]},
    'jumpsuit': {'alias': {'legs': 'outfit'}, 'parts': [part(13, 21, """
uuu..u
.....n
.....n
.....n
.....n
.....n
""", 32, 'body')]},
}
STYLE_ORDER = ['jacket', 'overalls', 'coat', 'vest', 'apron', 'jumpsuit']

# hair: back (behind the body) and front parts, in head coordinates
HAIR = {
    'crop': [part(10, 7, """
...hHHHHi..
.hHHHHHHHHi
hHHHHHHHHHi
hHH.hHH.H..
hH.........
h..........
""", 45, 'head')],
    'swept': [part(9, 6, """
.....hHHHi..
...hHHHHHHHi
..hHHHHHHHHHi
.hHHHHHHHHHHH
.hHHHh..Hh.H.
.hHHh........
.hHh.........
..h..........
""", 45, 'head')],
    'long': [part(8, 7, """
....hHHHHi...
..hHHHHHHHHi.
.hHHHHHHHHHHi
.hHHHH.hHH.Hi
hHHHH.......
hHHHh.......
hHHHh.......
hHHh........
hHHh........
hHHh........
hHh.........
.hh.........
.hh.........
""", 5, 'head'), part(9, 9, """
.hHHHHHHHHH.
.hHHH..H..H.
.hHh........
.hH.........
.hH.........
.hH.........
.h..........
""", 45, 'head')],
    'tail': [part(10, 7, """
...hHHHHi..
.hHHHHHHHHi
hHHHHHHHHHi
hHHHHhHHHi.
hHH........
hH.........
""", 45, 'head'), part(5, 10, """
.hHH.
hHHH.
hHHh.
.hHh.
.hHh.
..hh.
..h..
""", 5, 'head')],
    'bun': [part(10, 7, """
...hHHHHi..
.hHHHHHHHHi
hHHHHHHHHHi
hHHHhHHHHi.
hH.........
h..........
""", 45, 'head'), part(10, 4, """
..hHi.
.hHHHi
.hHHHh
..hh..
""", 44, 'head')],
    'bald': [],
    'curls': [part(8, 5, """
...hHi.hHi....
.hHHHHhHHHHi..
hHHiHHHHiHHHi.
hHHHHHHHHHHHHi
hHHHHhHHhHHHh.
hHHHh..h......
hHHh..........
.hHh..........
.hh...........
""", 45, 'head')],
}
HAIR_ORDER = ['crop', 'swept', 'long', 'tail', 'bun', 'bald', 'curls']

BEARDS = {
    'none': [],
    'stubble': [part(12, 17, """
..h.h.h..
...h.h.h.
""", 42, 'head')],
    'moustache': [part(16, 16, """
..hHHh
.h...h
""", 42, 'head')],
    'beard': [part(11, 15, """
h........
hH.....h.
hHH.hHHHh
.hHHH..Hh
..hHHHHh.
...hhhh..
""", 42, 'head')],
}
BEARD_ORDER = ['none', 'stubble', 'moustache', 'beard']

HATS_P = {
    'none': [],
    'cap': [part(9, 5, """
...0FFFF0...
..0FFFFFFy0.
.0FFFFFFFFy0
.0ffffffffFFyy0
..00000000000
""", 50, 'head')],
    'goggles': [part(10, 8, """
fFFFsSSsSSSs
fFFFsdRsdRRs
ff..srRsrRRs
.....sssssss
""", 50, 'head')],
    'beanie': [part(9, 4, """
....fFy....
..fFFFFFy..
.fFFFFFFFy.
fFFFFFFFFFy
fFFFFFFFFFy
ffffffffffy
""", 50, 'head')],
    'hardhat': [part(9, 4, """
....FFFF....
..fFFFFyFF..
.fFFFFFFyFF.
.fFFFFFFFyF.
ffffffffffffy
""", 50, 'head')],
    'headset': [part(10, 6, """
..sSSSSs...
.s......S..
s........S.
.........S.
.........sv
.........SS
........ss.
""", 50, 'head')],
}
HAT_ORDER = ['none', 'cap', 'goggles', 'beanie', 'hardhat', 'headset']


def default_look():
    return {'skin': 1, 'hair': 2, 'style': 'swept', 'outfit': 'jacket', 'colour': 1,
            'trousers': 0, 'beard': 'none', 'hat': 'goggles'}


def ramps_for(look):
    out = dict(FIXED)
    out['skin'] = SKINS[look['skin'] % len(SKINS)]
    out['hair'] = HAIRS[look['hair'] % len(HAIRS)]
    out['torso'] = COLOURS[look['colour'] % len(COLOURS)]
    out['sleeve'] = out['torso']
    out['outfit'] = out['torso']
    out['legs'] = TROUSERS[look['trousers'] % len(TROUSERS)]
    hat = HAT_ORDER.index(look['hat'])
    out['hat'] = HATS[hat] if hat else out['torso']
    if look['hat'] == 'cap':
        out['hat'] = out['torso'] if look['colour'] not in (0, 4) else HATS[1]
    for slot, to in STYLES[look['outfit']]['alias'].items():
        out[slot] = out[to]
    return out


def layers(look, frame):
    name, legs, arms, hdy, bdy = [f for f in FRAMES if f[0] == frame[0]][0] if isinstance(frame, tuple) else \
        [f for f in FRAMES if f[0] == frame][0]
    ps = [HEAD, NECK, TORSO] + list(ARMS[arms])
    ps += STYLES[look['outfit']]['parts']
    ps += HAIR[look['style']] + BEARDS[look['beard']] + HATS_P[look['hat']]
    out = []
    for p in ps:
        dy = hdy if p['group'] == 'head' else bdy
        if p is NECK:
            dy = max(hdy, bdy)
        out.append((p['layer'], p['x'], p['y'] + dy, p['rows']))
    for i, lg in enumerate(LEGS[legs]):
        rows = [(x, y, s) for x, y, s in lg]
        out.append((20 if i == 0 else 25, None, None, rows))
    return sorted(out, key=lambda t: t[0])


def compose(look, frame='idle', blink=False):
    """Return a W x H grid of (slot, shade) or None."""
    g = [[None] * W for _ in range(H)]

    def put(x, y, ch):
        if ch == '.' or ch == ' ':
            return
        y -= 1  # authored with the sole on y=39; the outline needs that row
        if 0 <= x < W and 0 <= y < H:
            g[y][x] = CODES[ch]
    for layer, x0, y0, rows in layers(look, frame):
        if x0 is None:
            for x, y, s in rows:
                for i, ch in enumerate(s):
                    put(x + i, y, ch)
        else:
            for j, row in enumerate(rows):
                for i, ch in enumerate(row):
                    put(x0 + i, y0 + j, ch)
    if blink:
        hdy = [f for f in FRAMES if f[0] == frame][0][3]
        for j, row in enumerate(BLINK['rows']):
            for i, ch in enumerate(row):
                if ch != '.':
                    put(BLINK['x'] + i, BLINK['y'] + j + hdy, ch)
    # selective outline: empty pixels touching the figure take the darkest
    # step of what they touch (prefer the pixel below, then sides, then above)
    out = [row[:] for row in g]
    for y in range(H):
        for x in range(W):
            if g[y][x] is not None:
                continue
            for dx, dy in ((0, 1), (-1, 0), (1, 0), (0, -1)):
                u, v = x + dx, y + dy
                if 0 <= u < W and 0 <= v < H and g[v][u] is not None and g[v][u][0] != 'eye':
                    out[y][x] = (g[v][u][0], 0)
                    break
    return out


def render(look, frame='idle', blink=False):
    r = ramps_for(look)
    g = compose(look, frame, blink)
    img = []
    for row in g:
        line = []
        for c in row:
            if c is None:
                line.append((0, 0, 0, 0))
            else:
                hexv = PAL[r[c[0]][c[1]]]
                line.append(tuple(bytes.fromhex(hexv)) + (255,))
        img.append(line)
    return img


def export_json(path):
    def ser(p):
        return {'x': p['x'], 'y': p['y'], 'rows': p['rows'], 'layer': p['layer'], 'group': p['group']}
    data = {
        'w': W, 'h': H, 'anchor': list(ANCHOR),
        'codes': {k: list(v) for k, v in CODES.items()},
        'skins': SKINS, 'hairs': HAIRS, 'colours': COLOURS, 'trousers': TROUSERS,
        'fixed': FIXED, 'hats_ramp': HATS,
        'head': ser(HEAD), 'neck': ser(NECK), 'blink': ser(BLINK), 'torso': ser(TORSO),
        'arms': {k: [ser(a), ser(b)] for k, (a, b) in ARMS.items()},
        'legs': {k: [[list(r) for r in a], [list(r) for r in b]] for k, (a, b) in LEGS.items()},
        'frames': [list(f) for f in FRAMES],
        'styles': {k: {'alias': v['alias'], 'parts': [ser(p) for p in v['parts']]} for k, v in STYLES.items()},
        'style_order': STYLE_ORDER,
        'hair': {k: [ser(p) for p in v] for k, v in HAIR.items()}, 'hair_order': HAIR_ORDER,
        'beards': {k: [ser(p) for p in v] for k, v in BEARDS.items()}, 'beard_order': BEARD_ORDER,
        'hats': {k: [ser(p) for p in v] for k, v in HATS_P.items()}, 'hat_order': HAT_ORDER,
        'default': default_look(),
    }
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w') as f:
        json.dump(data, f, separators=(',', ':'))


SHEET_LOOKS = [
    dict(skin=1, hair=2, style='swept', outfit='jacket', colour=1, trousers=0, beard='none', hat='goggles'),
    dict(skin=3, hair=0, style='curls', outfit='overalls', colour=2, trousers=0, beard='none', hat='none'),
    dict(skin=0, hair=4, style='long', outfit='coat', colour=3, trousers=1, beard='none', hat='none'),
    dict(skin=2, hair=5, style='bald', outfit='vest', colour=4, trousers=2, beard='beard', hat='none'),
    dict(skin=4, hair=3, style='tail', outfit='jumpsuit', colour=6, trousers=0, beard='none', hat='headset'),
    dict(skin=1, hair=1, style='crop', outfit='apron', colour=7, trousers=1, beard='moustache', hat='none'),
    dict(skin=2, hair=6, style='bun', outfit='jacket', colour=0, trousers=3, beard='none', hat='none'),
    dict(skin=0, hair=7, style='crop', outfit='overalls', colour=5, trousers=0, beard='stubble', hat='hardhat'),
    dict(skin=3, hair=2, style='swept', outfit='coat', colour=2, trousers=2, beard='none', hat='beanie'),
    dict(skin=1, hair=0, style='crop', outfit='jumpsuit', colour=1, trousers=0, beard='beard', hat='cap'),
]


def sheet(path, k=4):
    bg = tuple(bytes.fromhex(PAL['DUSK'])) + (255,)
    floor = tuple(bytes.fromhex(PAL['SLATE'])) + (255,)
    row1 = [render(l) for l in SHEET_LOOKS]
    frames = [render(SHEET_LOOKS[0], f[0]) for f in FRAMES] + [render(SHEET_LOOKS[0], 'idle', True)]
    frames2 = [render(SHEET_LOOKS[4], f[0]) for f in FRAMES] + [render(SHEET_LOOKS[4], 'idle', True)]
    mirrored = [[list(reversed(r)) for r in render(l)] for l in SHEET_LOOKS[:5]]

    def strip(imgs):
        out = pix.blank(len(imgs) * (W + 2) + 2, H + 3, bg)
        for i, im in enumerate(imgs):
            pix.paste(out, im, 2 + i * (W + 2), 1)
        for x in range(len(out[0])):
            out[H + 1][x] = floor
            out[H + 2][x] = floor
        return out
    s = pix.vstack([strip(row1), strip(frames), strip(frames2), strip(mirrored)], gap=4, bg=bg)
    pix.write(path, pix.scale(s, k))


if __name__ == '__main__':
    export_json(os.path.join(ROOT, 'game/art/chars/crew.json'))
    os.makedirs(os.path.join(ROOT, 'docs/art/v3'), exist_ok=True)
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'docs/art/v3/crew_sheet.png')
    sheet(out)
    print('wrote', out)
