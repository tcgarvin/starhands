"""Spacehands crew v4. Run python3 tools/art_src/v4/chars.py from the repo root.

ASCII parts in cell coordinates, facing right. The four steps of a material
are contour, shadow, local colour and light. Keep compose() in sync with
game/ui/crew.gd. Import v3 only to render the left member of each pair.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from v3 import chars as v3, pix, ramps  # noqa: E402
from v4 import robot  # noqa: E402

ROOT = ramps.ROOT
PAL = ramps.HEX


def ramp(name):
    return ramps.RAMPS[name]['cols']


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
    'B': ('boots', 0), 'D': ('sleeve', 0), 'Z': ('legs', 0),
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
    ramp('PEACH'),
    ['ESPRESSO', 'CHESTNUT', 'SIENNA', 'PEACH'],
    ['UMBER', 'ESPRESSO', 'CHESTNUT', 'SIENNA'],
    ramp('DEEP'),
    ['CLAY', 'BLUSH', 'APRICOT', 'IVORY'],
    ramp('SHELL'),
    ramp('COCOA'),
    ['COCOA', 'BRONZE', 'TAWNY', 'APRICOT'],
]
HAIRS = [
    ['VOID', 'SOOT', 'GUNMETAL', 'IRON'],       # black
    ['SABLE', 'UMBER', 'ESPRESSO', 'MOCHA'],    # dark brown
    ['UMBER', 'ESPRESSO', 'CHESTNUT', 'SIENNA'],  # brown
    ['UMBER', 'RUST', 'COPPER', 'BRASS'],         # red
    ['RUST', 'BRASS', 'GOLD', 'CREAM'],           # blond
    ['DUSK', 'STEEL', 'HAZE', 'MIST'],            # grey
    ['NIGHT', 'OXIDE', 'ENAMEL', 'SEAFOAM'],      # dyed teal
    ['UMBER', 'PLUM', 'WINE', 'RED'],             # dyed wine
    ramp('SAND'), ramp('PLUM'), ramp('NEON'), ramp('NEBULA'),
    ['ASH', 'CHALK', 'PALE', 'BONE'],            # silver
    ['INDIGO', 'VIOLET', 'AMETHYST', 'LAVENDER'],
]
COLOURS = [  # outfit cloth
    ['NIGHT', 'SLATE', 'STEEL', 'HAZE'],         # navy
    ['UMBER', 'RUST', 'COPPER', 'BRASS'],         # rust
    ['SOOT', 'OXIDE', 'ENAMEL', 'SEAFOAM'],       # enamel green
    ['UMBER', 'BERRY', 'WINE', 'CRIMSON'],        # wine
    ['SOOT', 'GUNMETAL', 'IRON', 'PEWTER'],      # steel
    ['RUST', 'BRASS', 'GOLD', 'CREAM'],           # hi-vis
    ramp('BLUE'),
    ['DUSK', 'HAZE', 'PALE', 'BONE'],            # white
    ramp('MOSS'), ramp('RED'), ramp('CYAN'), ramp('PLUM'),
    ramp('VIOLET'), ramp('SAND'), ramp('ENAMEL'), ramp('ICE'),
]
TROUSERS = [
    ['VOID', 'DUSK', 'SLATE', 'STEEL'],
    ['SABLE', 'ESPRESSO', 'COCOA', 'BRONZE'],
    ramp('IRON'),
    ['SOOT', 'OXIDE', 'ENAMEL', 'SEAFOAM'],
]
FIXED = {
    'eye': ['VOID', 'VOID', 'VOID', 'BONE'],
    'boots': ['VOID', 'ESPRESSO', 'COCOA', 'TAWNY'],
    'belt': ['UMBER', 'ESPRESSO', 'CHESTNUT', 'GOLD'],
    'metal': ['SOOT', 'STEEL', 'MIST', 'BONE'],
    'lens': ['VOID', 'PETROL', 'CYAN', 'BONE'],
    'trim': ['GUNMETAL', 'STONE', 'PARCHMENT', 'BONE'],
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
    return {'x': x0, 'y': y0, 'rows': rows.strip('\n').splitlines(), 'layer': layer, 'group': group}


# Face in a 12x11 box. Leave the lit bridge between the eyes clear of hair
# and accessories. The little hook of shadow on the left is the inner ear.
# Leave a row of base skin between the nose shadow and the two mouth pixels.
HEAD = part(10, 8, """
...jjjjK....
.kKjjKKKKK..
.kKKKKKKKKj.
kKKKKhhKKKh.
kkkKKKKKKKK.
jKkKKweKKKe.
KzKKKweKkKej
kKkKjjKKKKK.
.kkKKKKKkkK.
..kkKKKKKK..
....kkKKk...
""", 40, 'head')
NECK = part(14, 18, """
zkkK
zkKKk
.kKk
""", 38, 'head')
BLINK = part(15, 13, """
KK...K
zz...z
""", 41, 'head')

# Shoulders, taper and waist under the fronts of the garments. The middle
# eight columns (x12..19) carry the placket and folds on every size.
TORSOS = {
    'standard': part(11, 20, """
.uuTTTTuu
uTTTTTTTTu
TTTTTTTTTu
tTTTTTTTTT
tTTTTTTTTT
tTTTTTTTTT
tTTTTTTTTT
lLLLLcLLLl
pPPPPppPPq
""", 30, 'body'),
    'lean': part(12, 20, """
.uTTTTuu
uTTTTTTu
TTTTTTTT
TTTTTTTT
TTTTTTTT
TTTTTTTT
TTTTTTTT
lLLLLcLl
pPPPppPq
""", 30, 'body'),
    'broad': part(9, 20, """
..uuTTTTTTuu
.uTTTTTTTTTTu
uTTTTTTTTTTTTu
tTTTTTTTTTTTTT
.tTTTTTTTTTTT
.ttTTTTTTTTT
..tTTTTTTTTT
..lLLLLcLLLl
..pPPPPppPPq
""", 30, 'body'),
    'round': part(9, 20, """
...uuTTTTuu
..uTTTTTTTTT
.tTTTTTTTTTTT
tTTTTTTTTTTTTu
tTTTTTTTTTTTTu
ttTTTTTTTTTTTT
ttTTTTTTTTTTTT
.lLLLLLcLLLLl
.pPPPPPppPPPq
""", 30, 'body'),
}

# The near sleeve crosses the bib. D marks the back seam or the inside
# of a turned cuff. The far hand is in half-light, behind the right hip.
def arm(x, y, rows, near=True):
    return part(x, y, rows, 60 if near else 10, 'body')


NEAR = {
    'hang': arm(10, 20, """
.bbA
bAAAa
bAAaD
AAaD
aAAA
.aAAA
.AbbA
.aaaD
.Kjj
.kKKj
.zkK
"""),
    'back': arm(7, 20, """
....bbA
...bAAAa
..bAAaa
..AAaD
.AbAa
.bAa
AAaD
kKj
kKKj
.zk
"""),
    'fwd': arm(11, 20, """
.bAA
bAAAA
bAAAA
.aAAbA
..aAAbbA
...aaAAaKjj
.....DaakKKj
........zkK
"""),
    'reach': arm(11, 20, """
.bAA
bAAAA
bAAAb
.AAAbb..ADKjjj
..aAAAbAAAKKK
...aaAAAaDzkK
.....aaaD
"""),
    'press': arm(11, 20, """
.bAA
bAAAA
bAAAbbAAbbbbDkK
.AAAAAbAAAAAbKjjj
..aaAAAAAAaaDkKK
....aaaaaDD...zk
"""),
}
FAR = {
    'hang': arm(19, 21, """
aA
aAA
aaA
.aa
.aAa
.AAa
.aaa
.kKk
.jKK
..kk
""", False),
    'fwd': arm(19, 21, """
aA
aAA
.aaA
.aaAAaKj
..aaAakKKj
....aazkK
""", False),
    'back': arm(15, 21, """
..aA
..aA
.aaA
.aa
aaA
aaa
kKk
kKK
.kk
""", False),
}


def arms_for(build, offset):
    # Leave the fingertip fixed in both work poses regardless of build.
    poses = {}
    for name, near in NEAR.items():
        far = FAR[{'fwd': 'back', 'back': 'fwd'}.get(name, 'hang')]
        if name not in ('reach', 'press'):
            near = dict(near, x=near['x'] - offset)
        poses[name] = [dict(far, x=far['x'] + offset), near]
    # Relax the arm on the passing step, even for a hand-on-hip stance.
    poses['pass'] = poses['hang']
    if build in REST:
        poses['hang'] = [poses['pass'][0], REST[build]]
    return poses


# Different resting gestures. A cocked elbow puts the hand on the hip,
# a rolled shoulder lets it fall slightly forward.
REST = {
    'lean': arm(11, 20, """
.bA
bAAa
bAaD
AAa
aaA
.AAa
.Abba
..aaD
..kKj
..kKKj
..zkK
"""),
    'round': arm(7, 20, """
...bbA
..bAAAa
.bAAaaD
.bAaD
AAaA
aAAbbDKjj
.aaAbAKKKj
...aaDzkK
"""),
    'broad': arm(7, 20, """
..bbbA
.bAAAAa
bAAAAaD
AAaaaD
aaAAA
.AAAAD
.AAbbA
..aaaD
..kKj
..kKKj
..zkK
"""),
}


# Each path gives the left edge from hip to ankle. The passing leg bends
# behind the planted knee, taking two rows out of the vertical projection.
def leg(path, near, width):
    top = ['pPPq', 'pPqq', 'pPPq', 'ppPP', 'pPqq', 'pPPp', 'ppPp'] if near else [
        'ZppP', 'ZpPP', 'ZpPP', 'Zppp', 'ZpPP', 'ZpPp', 'Zppp']
    if len(path) == 5:
        top = top[:3] + top[-2:]
    rows = [(path[0], 28, 'p' * width)]
    for y, (x, row) in enumerate(zip(path, top), 29):
        rows.append((x, y, row[0] + row[1] * (width - 3) + row[2:]))
    # Raised heel, leather vamp, toe cap and a cut in the rubber tread.
    ankle = path[-1]
    boot = ('ogOO', 'OOogO', 'BB.BB') if near else ('ooOO', 'oOOOg', 'BB.BB')
    for i, row in enumerate(boot):
        if width == 3 and i == 0:
            row = row[1:]
        elif width == 5:
            row = row[0] + row
        rows.append((ankle, 29 + len(path) + i, row))
    return rows


def legs_for(left, right, width):
    stand_l = [left + 1] * 3 + [left] * 4
    stand_r = [right - 1] * 2 + [right] * 5
    back = [left + 1, left, left, left - 1, left - 1, left - 2, left - 2]
    front = [right - 1, right, right + 1, right + 1, right + 1, right + 2, right + 2]
    centre = 16 - width // 2
    plant = [centre + 1] * 2 + [centre] * 5
    lift = [centre - 2, centre - 1, centre - 2, centre - 4, centre - 5]
    return {name: [leg(far, False, width), leg(near, True, width)]
            for name, far, near in [('stand', stand_r, stand_l), ('contactA', back, front),
                                    ('passA', lift, plant), ('contactB', front, back),
                                    ('passB', plant, lift)]}


BODIES = {
    name: dict(torso=TORSOS[name], arms=arms_for(name, offset), legs=legs_for(left, right, width))
    for name, offset, left, right, width in [
        ('standard', 0, 10, 17, 4), ('lean', -1, 12, 17, 3),
        ('broad', 2, 9, 18, 4), ('round', 1, 9, 17, 5)]
}

# name, legs, arms, head dy, body dy
FRAMES = [
    ('idle', 'stand', 'hang', 0, 0),
    ('breathe', 'stand', 'hang', 0, 1),
    ('walk0', 'contactA', 'back', 0, 0),
    ('walk1', 'passA', 'pass', -1, -1),
    ('walk2', 'contactB', 'fwd', 0, 0),
    ('walk3', 'passB', 'pass', -1, -1),
    ('reach', 'stand', 'reach', 0, 0),
    ('press', 'stand', 'press', 0, 0),
]


# Cloth codes 4..7 keep the chosen dye even over an undershirt. Group folds
# into short steps at the armhole and waist, leaving the chest plain.
def cut(rows, x=12, y=20, **alias):
    return {'alias': alias, 'parts': [part(x, y, rows, 32, 'body')]}


STYLES = {
    'jacket': cut("""
.76...76
667mNm76
6666m666
65566666
6656c666
.6666665
..666655
..lLccLl
"""),
    'overalls': cut("""
.66...6.
.u6...6u
.6cNNNc6
n5566666
.6566666
.6666666
..666655
..666556
..66pp66
""", torso='trim', sleeve='trim', legs='outfit'),
    'coat': cut("""
...76...77
.6777mNm76
.66666m766
.66556c666
.666566666
.666c66666
.666666666
.666c66666
.666666655
66666665566
56666666666
55665..5666
4565....556
""", x=10),
    'vest': cut("""
.76...67
.67mNm76
6666N666
65566666
.656c666
.6666665
.6666655
.4666664
""", sleeve='skin', torso='outfit'),
    'apron': cut("""
.N....N.
.uN..mNu
.cNNNNc.
.nnNNNN.
.NnNNNN.
.NNNNNN.
lNNNNNNl
NNNNNNnn
NNNNNnnN
NNNNNNNN
NNNNNNNN
nnnNNnnn
"""),
    'jumpsuit': cut("""
.77...77
66677766
.666c666
.5566666
.6566666
.6666665
..666655
.lLLccLl
.66pp666
""", legs='outfit'),
    'parka': cut("""
..Nm.....mN
.nmNN...mNmN
.nnNNNmmNNn.
.666nnNNn66
.6655666666
.66656c6666
.6666666666
.6666666666
.66666c6655
.6666666556
.6666666666
..nNNNNNNn
""", x=10, y=19),
    'sailor': cut("""
mN....Nm
6mNNNNm6
66mmNm66
6556c666
665N6666
666n5666
.6666556
.6NNmmNn
"""),
    'wrap': cut("""
.76...77
.67NN776
666m7766
66677666
.6776666
.6666666
.66LLccL
.lL66666
66L66655
66l66556
6L66..66
"""),
    'smock': cut("""
.bb7...77
.66b77776
.66666666
.666c6666
.66655666
.66665566
.66666666
.666c66655
66666665566
66666666666
66NNNNNNNN6
""", x=10, sleeve='trim'),
}
STYLE_ORDER = list(STYLES)


# Front locks can frame the ear, but leave the brow at y=11 and eyes at
# y=13..14 free. Ties and longer sections fall behind the shoulders.
def locks(x, y, rows, back=False):
    return part(x, y, rows, 5 if back else 45, 'head')


SLICK = locks(9, 6, """
....iiiHH
..iHHHiHHHi
.iHHhHHHHhhH
hHHhHHhhhhh
hHhhhhh
.hhxh
..hh
""")
HAIR = {
    'crop': [locks(10, 6, """
...iiH.HH
.iHHHiHHiH
iHHhHHHHhHH
HHhhHhh.hh
hHh.h
.h
""")],
    'swept': [locks(9, 5, """
........HHiiH
....iiHHHiHH
..iiHHHHiHHhH
.iHHHhHHHHhh
hHHhhHHhh.h
hHhhHh
hHhxh
.hh
""")],
    'long': [locks(7, 8, """
...iHHH
..iHHHHhhHHHhH
.iHHhHHhhHHhhHh
.iHhhHHhhHHhhHH
.HHhhHHhhHHhhHh
.HHhhHHhhHHhhhH
.HHhhHHhhHHhhhH
iHHhhHHhhHHhhhH
iHHhhHHhhHHhhhH
HHhHHHhhhHHhhhH
HHhHHhhhHHhhhhH
HhhHHhhhHHhhhhhH
hhHHhhhHHhhhhhhH
hhHHhhhhh..h.hhh
.hHhh.........h
.hh
""", True), locks(8, 6, """
.....iiHHH
...iiHHhHiHH
..iHHHhhHHiHH
.iHHHh..hHHhhH
.HHHh....hh..h
.HHhh
.Hh.h
.h
.h
""")],
    'tail': [SLICK, locks(3, 8, """
...iiHH
..iHHHHc
.iHHhhhc
iHHhh.hh
HHhh
HHh
hHh
hHH
.hHh
.hhh
..h
""", True)],
    'bun': [SLICK, locks(7, 2, """
..iiH
.iHHiH
iHHhHHh
HHhHHhh
hHHhhh
.hhcc
""", True)],
    'bald': [],
    'curls': [locks(7, 3, """
.....iHH..HH
..iiHiHHHiHHh
.iHHhHHhHHhhHH
.iHhhihhHiHHHhh
iHHHiHHhhHHhhHHh
HHhhHHhHHhhHHhHh
hHiHhhHHhh.Hh.h
.HHHh.h
hHhh.h
.hh
""")],
    'bob': [locks(8, 7, """
...HHHHH
..HHHHHHHHHHh
.iHHHHHHHHHHhh
.HHHHHHHHHHHhH
.HHhhhhhhhhhhH
.HHhhhhhhhhhhH
.HHhhhhhhhhhhH
HHHhhhhhhhhhhH
HHhhhhhhhhhhhHh
Hhhhhhhhhhhhhhh
hhhhhhhhhhhhhhh
""", True), locks(8, 5, """
.....iiiHH
...iiHHHHiHH
..iHHHHhHHiHH
.iHHHiHhHHHHhh
.iHHHHHhhHHHhh
.HHHhhh..hhh
.HHh
.HHh
.Hh
.Hh
.Hh
.hh
""")],
    'crest': [locks(10, 2, """
........ii
......iiHHH
....iiHHHhh
....iHHhHHH
...iHHhHHhhH
..iHhhHHhhh
.hHhhhhh
hhhhh
hhxh
.h
""")],
    'braids': [locks(8, 5, """
.....HHH.HH
...iHiHiHHHH
..iHhHhHHhHHh
.iHhHHhHhHHhH
.HhHHhHhhHhhH
.hHHhHhh..h
.HHhh
.Hhh
"""), locks(7, 10, """
.hHHhHH
.HHhhHh
iHhhHH
hHhHHh
.HhiHh
HHhhHH
hHHhHh
.HhhHh
HHhHHh
hHhhHh
.hh.Hh
.cc.hh
.hh.cc
.hh.hH
..h.hh
""", True)],
    'waves': [locks(6, 5, """
......iiHHH
....iiHHhHiHH
..HiHHHhhHHiHH
.iHHHhhh..HHHhh
.HHhhHH....hh.hH
hHHHiHh.....h..h
hHhHHh
.hhHH
"""), locks(6, 10, """
..iHHHHHHHHHHHH
.iHHhhHHHHHHHHHh
HHHhhHHHHHHHHHHH
HHhhHHHHHHHHHHHh
hHHhhHHHHHHHHHHH
.hHiHHHHHHHHHHHHh
iHHHHhhHHHHHHHHHH
HHHhhHHHHHHHHHHHh
hHHhHHhhHHhhhHHhh
.hhHHhhHHhhhh.hh
..hh.hh
""", True)],
    'puffs': [SLICK, locks(3, 3, """
...iiHH.....iHH
.iHHHiHh..iHHHiH
iHHhhHHHh.HHhhHHh
iHHiHHhhHhHhHHhhH
HHhHHhhHHhHHhhhHh
hHHhhHHhh.hhhhhh
.hhhHHhh
...hhh
""", True)],
}
HAIR_ORDER = list(HAIR)

BEARDS = {
    'none': [],
    'stubble': [part(12, 16, """
.h.h
..h.h.h.
....h..h
""", 42, 'head')],
    'moustache': [part(16, 15, """
.hHhHh
h....h
""", 42, 'head')],
    'beard': [part(11, 14, """
.h
.hH...hHHh
.hHHhhH..H
..hHHHHhHh
...hhHiHH
....hhhh
""", 42, 'head')],
}
BEARD_ORDER = list(BEARDS)

HATS_P = {
    'none': [],
    'cap': [part(9, 4, """
....yyFFF
..yyFFFFfFF
.yFFFFFfFcFf
.FFFFFFfFFFF
fFFFFfyyyyFFFF
.ff00000ffffff0
""", 50, 'head')],
    'goggles': [part(9, 7, """
.....ssss.sss
fFFFsvdRssvRdS
0fffSdRRsSRRrs
....srrrs.rrrs
""", 50, 'head')],
    'beanie': [part(8, 3, """
....yyFF
..yFFyFFFF
.yFFyFFFfFF
.FFFyFFFfFFF
.FFFFFFfFFFf
yFFyyyFFFFFFF
FFFFFfFFFFNcF
.ffffffffffn
""", 50, 'head')],
    'hardhat': [part(8, 3, """
......yyFF
....yyFyFFF
..yyFFyFFfFF
.yFFFFyFFfFFF
.FFFFFFFFfFFF
.yyyyyFFFFFFFyy
fffffffffffffff
""", 50, 'head')],
    'headset': [part(9, 5, """
....sSSS
..sS
.sS
.s
.s
.s
sSSs
SvFSs
SFffs
sFFss
.sssS
.....ss
""", 50, 'head')],
}
HAT_ORDER = list(HATS_P)


def default_look():
    return {'skin': 1, 'hair': 2, 'style': 'swept', 'outfit': 'jacket', 'colour': 1,
            'trousers': 0, 'beard': 'none', 'hat': 'goggles', 'body': 'standard'}


def ramps_for(look):
    if look.get('kind') == 'robot':
        return robot.VARIANTS[look['variant']]['ramps']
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


# Flatten the crown under solid headwear. Keep side locks and ponytails.
COVERED = ['cap', 'beanie', 'hardhat']
TUCKED = {}
for style, pieces in HAIR.items():
    TUCKED[style] = []
    for piece in pieces:
        if style == 'puffs' and piece['layer'] == 5:
            continue
        skip = max(0, 9 - piece['y'])
        if skip < len(piece['rows']):
            TUCKED[style].append(dict(piece, y=piece['y'] + skip, rows=piece['rows'][skip:]))


def layers(look, frame):
    pose = next(f for f in FRAMES if f[0] == frame)
    if look.get('kind') == 'robot':
        return robot.layers(robot.VARIANTS[look['variant']], pose)
    _, legs, arms, hdy, bdy = pose
    body = BODIES[look.get('body', 'standard')]
    hair = TUCKED if look['hat'] in COVERED else HAIR
    ps = [HEAD, NECK, body['torso']] + body['arms'][arms]
    ps += STYLES[look['outfit']]['parts']
    ps += hair[look['style']] + BEARDS[look['beard']] + HATS_P[look['hat']]
    out = []
    for p in ps:
        dy = hdy if p['group'] == 'head' else bdy
        out.append((p['layer'], p['x'], p['y'] + dy, p['rows']))
    for i, rows in enumerate(body['legs'][legs]):
        out.append((20 if i == 0 else 25, None, None, rows))
    return sorted(out, key=lambda t: t[0])


def compose(look, frame='idle', blink=False):
    """Return a W x H grid of (slot, shade) or None."""
    g = [[None] * W for _ in range(H)]

    is_robot = look.get('kind') == 'robot'
    codes = CODES
    if is_robot:
        codes = robot.BLINK if blink else robot.CODES

    def put(x, y, ch):
        if ch == '.' or ch == ' ':
            return
        assert 0 < x < W - 1 and 0 < y < H - 1, (x, y, ch)
        g[y][x] = codes[ch]
    for layer, x0, y0, rows in layers(look, frame):
        if x0 is None:
            for x, y, s in rows:
                for i, ch in enumerate(s):
                    put(x + i, y, ch)
        else:
            for j, row in enumerate(rows):
                for i, ch in enumerate(row):
                    put(x0 + i, y0 + j, ch)
    if is_robot:
        return g
    if blink:
        hdy = [f for f in FRAMES if f[0] == frame][0][3]
        for j, row in enumerate(BLINK['rows']):
            for i, ch in enumerate(row):
                if ch != '.':
                    put(BLINK['x'] + i, BLINK['y'] + j + hdy, ch)
    # Break the rim above highlights, soften the top and left edges. The
    # tread supplies its own contour, even when lifted off the ground.
    out = [row[:] for row in g]
    for y in range(H):
        for x in range(W):
            if g[y][x] is not None:
                continue
            for dx, dy in ((0, 1), (-1, 0), (1, 0), (0, -1)):
                u, v = x + dx, y + dy
                if 0 <= u < W and 0 <= v < H and g[v][u] is not None and g[v][u][0] != 'eye':
                    slot, shade = g[v][u]
                    if slot == 'boots' and (dy == -1 or shade == 0):
                        break
                    if dy == 1 and shade == 3 and not (g[y][x - 1] or g[y][x + 1] or (y and g[y - 1][x])):
                        break
                    lit = (dy == 1 or dx == 1) and shade >= 2
                    out[y][x] = (slot, int(lit))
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
    data = {
        'robot': robot.DATA,
        'w': W, 'h': H, 'anchor': ANCHOR, 'codes': CODES,
        'skins': SKINS, 'hairs': HAIRS, 'colours': COLOURS, 'trousers': TROUSERS,
        'fixed': FIXED, 'hats_ramp': HATS, 'head': HEAD, 'neck': NECK, 'blink': BLINK,
        'bodies': BODIES, 'body_order': list(BODIES), 'frames': FRAMES,
        'styles': STYLES, 'style_order': STYLE_ORDER,
        'hair': HAIR, 'hair_order': HAIR_ORDER, 'tucked': TUCKED, 'covered': COVERED,
        'beards': BEARDS, 'beard_order': BEARD_ORDER,
        'hats': HATS_P, 'hat_order': HAT_ORDER, 'default': default_look(),
    }
    with open(path, 'w') as f:
        json.dump(data, f, separators=(',', ':'))


def look(skin, hair, style, outfit, colour, trousers, body, beard='none', hat='none'):
    return dict(skin=skin, hair=hair, style=style, outfit=outfit, colour=colour,
                trousers=trousers, body=body, beard=beard, hat=hat)


# Five established looks for an exact pairwise comparison with the old generator.
PAIRS = v3.SHEET_LOOKS[:5]
SHEET_LOOKS = [
    default_look(),
    look(3, 0, 'curls', 'overalls', 14, 0, 'round'),
    look(0, 4, 'long', 'coat', 3, 1, 'lean'),
    look(6, 12, 'bald', 'vest', 10, 2, 'broad', 'beard'),
    look(5, 3, 'tail', 'jumpsuit', 6, 0, 'standard', hat='headset'),
    look(2, 10, 'crest', 'sailor', 12, 3, 'lean'),
    look(7, 1, 'braids', 'wrap', 9, 1, 'round'),
    look(1, 5, 'crop', 'parka', 8, 2, 'broad', 'stubble', 'hardhat'),
    look(4, 6, 'bun', 'apron', 2, 0, 'lean'),
    look(0, 11, 'bob', 'smock', 15, 1, 'standard'),
    look(5, 2, 'waves', 'jacket', 5, 0, 'round', 'moustache', 'beanie'),
    look(3, 9, 'puffs', 'overalls', 9, 0, 'standard'),
]


def ink(name):
    return (*bytes.fromhex(PAL[name]), 255)


def strip(images, width, spacing, solid=False):
    bg = ink('PARCHMENT' if solid else 'DUSK')
    out = pix.blank(width, H + 3, bg)
    start = (width - W - spacing * (len(images) - 1)) // 2
    for i, im in enumerate(images):
        if solid:
            im = [[ink('NIGHT') if px[3] else px for px in row] for row in im]
        pix.paste(out, im, start + i * spacing, 1)
    out[H + 1] = [ink('SAND' if solid else 'STEEL')] * width
    out[H + 2] = [ink('DUNE' if solid else 'SLATE')] * width
    return out


ROBOTS = [dict(kind='robot', variant=i) for i in range(len(robot.VARIANTS))]


def workshop():
    # Read the current painting without regenerating it. Match RoomView's
    # centring, contact shadow and SpriteView's whole-cell reflection.
    room = pix.read(os.path.join(ROOT, 'game/art/rooms/workshop_lit.png'))
    pad = (len(room[0]) - 180) // 2
    darker = {ink(k): ink(v) for k, v in ramps.DARKER.items()}
    for x, look, facing, frame in [(66, ROBOTS[0], -1, 'idle'),
                                    (98, ROBOTS[1], 1, 'idle'),
                                    (131, SHEET_LOOKS[0], 1, 'press')]:
        x += pad
        for y, half in [(90, 5), (91, 7), (92, 5)]:
            for u in range(x - half, x + half):
                room[y][u] = darker[room[y][u]]
        sprite = render(look, frame)
        if facing < 0:
            sprite = [row[::-1] for row in sprite]
        pix.paste(room, sprite, x - ANCHOR[0], 91 - ANCHOR[1])
    return room


def sheet():
    lineup = [render(l) for l in SHEET_LOOKS]
    width = 348
    rows = [strip(lineup, width, 28)]

    def poses(look):
        frames = [render(look, f[0]) for f in FRAMES] + [render(look, blink=True)]
        return strip(frames, width, 38)

    rows.extend(poses(l) for l in SHEET_LOOKS[:2])
    robots = [render(r) for r in ROBOTS]
    rows.append(strip(robots, width, 42))
    rows.append(poses(ROBOTS[0]))
    rows.append(strip(lineup[:5] + robots[:4], width, 38, solid=True))
    return pix.vstack(rows, gap=3, bg=ink('NIGHT'))


def comparison():
    pairs = [strip([v3.render(l), render(l)], 64, W) for l in PAIRS]
    return pix.hstack(pairs, gap=3, bg=ink('NIGHT'))


if __name__ == '__main__':
    export_json(os.path.join(ROOT, 'game/art/chars/crew.json'))
    folder = os.path.join(ROOT, 'docs/art/v4')
    os.makedirs(folder, exist_ok=True)
    for name, pixels, scale in [('crew_sheet', sheet(), 4), ('crew_before_after', comparison(), 4),
                                ('robot_workshop', workshop(), 3)]:
        path = os.path.join(folder, name + '.png')
        pix.write(path, pix.scale(pixels, scale))
        print('wrote', path)
