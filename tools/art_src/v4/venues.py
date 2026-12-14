"""Brassmoor, bottom anchored at 216x264. Run python3 tools/art_src/v4/venues.py [outdir].

The small phone starts at y104, navigation at y240. Feet are in the 180-wide
design frame, crowd entries are (facing, action), player first. Speck lanes
are (left, right, sole row) in the full painting, behind the observation rail.
"""
import json
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3.canvas import Canvas, WARMER, ROOT  # noqa: E402
from v3 import pix  # noqa: E402
from v4 import chars  # noqa: E402
from v4.rooms import (W, OUT, INK, bands, ink, path, wire, shadow, box, dial,  # noqa: E402
                      panels, deck, pool, lamp, herbs, kettle, steam, mug, bowl, stool)

# A three-pixel signwriter's alphabet. Each octal digit is one row.
TYPE = dict(zip('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ',
    '25755 65656 34443 65556 74647 74644 34553 55755 72227 11152 55655 44447 57755 '
    '57555 25552 65644 25573 65655 34616 72222 55557 55552 55775 55255 55222 71247 '
    '75557 26227 71747 71317 55711 74717 34757 71122 75757 75716 00000'.split()))


def letters(c, x, y, text, key, scale=1):
    for ch in text:
        for j, n in enumerate(TYPE[ch]):
            for i in range(3):
                if int(n) & (4 >> i):
                    c.r(x+i*scale, y+j*scale, scale, scale, INK[key])
        x += scale*4


def band(c, warm=False):
    """One trim line above the shadow under the navigation buttons."""
    c.r(0, 240, W, 24, 'UMBER' if warm else 'NIGHT')
    c.hl(0, 240, W, 'ESPRESSO' if warm else 'DUSK')


def clock(c, x, y):
    for i in (-6, 6):
        bands(c, x+i-1, y-28, 20, 'vrgbv', True)
    dial(c, x, y+2, 16, 'u', 'vu')
    dial(c, x, y, 15, 'm', 'rgbue')
    c.ell(x+.5, y+.5, 8, 8, 'MIST')
    for i in range(12):
        t = math.pi*i/6
        for r in (7, 8, 9) if i%3 == 0 else (8,):
            c.p(round(x+r*math.cos(t)), round(y+r*math.sin(t)), 'CHESTNUT')
    c.line(x, y, x+5, y-5, 'NIGHT')
    c.line(x, y, x-4, y-2, 'NIGHT', 2)
    c.line(x, y, x+2, y+6, 'CRIMSON')
    c.p(x, y, 'BRASS')
    c.ring(x+.5, y+.5, 12, 13, lambda i, j, k: 'BRASS' if i+j < x+y else 'COPPER')


def sky(c, cx, cy, radius):
    """Raking light over a cloud deck, crossed by the distant inhabited rim."""
    for x in range(W):
        for y in range(160):
            dx, dy = x-cx, y-cy
            d = math.hypot(dx, dy)
            k = 'v' if y < 20+x//7 else 'n'
            if d < radius+6:
                k = 'd'
            if d < radius+2:
                k = 's'
            if d < radius:
                k = 'Qqisddn'[min(6, int((radius-d)**.7))]
                # Broad scalloped cloud banks following the limb.
                a = int(d+3*math.cos(x/9+y/6)+2*math.cos(x/5))
                if d < radius-6 and a%17 < 4:
                    k = 's' if d > radius-21 else 'd'
            c.p(x, y, INK[k])
    for x, y in ((22, 12), (48, 27), (55, 22), (98, 19), (153, 23), (188, 18),
                 (134, 42), (116, 38), (75, 51), (33, 55), (152, 61), (169, 53),
                 (98, 72), (207, 84), (188, 76), (122, 89), (41, 98), (65, 86)):
        if c.get(x, y) in ('NIGHT', 'VOID'):
            ink(c, x, y, '.d. sis .d.' if x%2 else 'h')
    # Stations at different elevations, tiny bridges and window strips.
    for x in range(W):
        y = round(62+.22*(x-100)+.0019*(x-100)**2)
        bands(c, x, y, 1, 'isdsdnnsdvn')
        if x%19 < 3:
            bands(c, x, y-2, 1, 'issddnnsvndnv')
        elif x%5 < 2:
            c.p(x, y+2, 'HAZE')
            c.p(x, y+6, 'STEEL')
        if x%47 == 3:
            box(c, x, y-9, 13, 10, 'ndssi')
            bands(c, x+3, y-6, 7, 'id')
            c.vl(x+4, y-14, 6, 'SLATE')
    for x, y in ((101, 51), (45, 36), (157, 44)):
        ink(c, x, y, '.........i.... .......shim... ...sihiiisssi. qqisisdddnnnsq ...nndssssdn..')


def arch(c, x, y, rx, ry, keys, sections):
    """Concentric vault ribs with radial scarf joints."""
    for i in range(W):
        for j in range(max(0, y-ry-len(keys)-2), y+1):
            dx, dy = i+.5-x, y-j-.5
            r = math.hypot(dx/rx, dy/ry)
            if r < 1:
                continue
            t = math.atan2(dy/ry, dx/rx)
            a = int((r-1)*ry)
            if a >= len(keys):
                continue
            b = (t/math.pi*sections)%1
            k = keys[a]
            if b < .05:
                k = 'n'
            elif b < .09:
                k = 's'
            elif a in (3, len(keys)-3) and .13 < b < .19:
                k = 'h'
            c.p(i, j, INK[k])


def lantern(c, x, y, top):
    bands(c, x-1, top, y-top-9, 'ue', True)
    pool(c, x, y, 15, 18)
    ink(c, x-7, y-11, '''
.....ubbbu.....
....ugGGgbu....
...urrrrrrru...
..wRPPPRRRWWw..
.wRRRPGGGRRWWw.
.wWggGGGGgbbWw.
wRRRGGCCCGGRWWw
wRRGGCCBCCGGRWw
wWWggGCCCGgbbWw
wRRGCCBBBCCGRWw
wRRGCCBBBCCGRWw
wWWggGCCCGgbbWw
wRRGGCCBCCGGRWw
wRRRGGCCCGGRWWw
.wWggGGGGgbbWw.
.wRRRPGGGRRWWw.
..wWRRRRRRWWw..
...uwwwwwwwu...
....uggggbu....
.....ueeeu.....
.......g.......
......bGb......
.......g.......
......wWw......
......WRW......
......WRW......
......W.W......
''')


def chef(c):
    look = dict(skin=1, hair=2, style='crop', outfit='apron', colour=7, trousers=0,
                beard='moustache', hat='beanie')
    ramps = chars.ramps_for(look)
    # The iron picks up the counter's plum bounce light.
    bounce = {'GUNMETAL': 'PLUM', 'STONE': 'MAUVE', 'DUNE': 'CHESTNUT'}
    for j, row in enumerate(chars.compose(look, 'press')):
        for i, cell in enumerate(row):
            if cell is not None:
                slot, shade = cell
                col = ramps[slot][shade]
                if shade == 3 and slot != 'eye':
                    col = WARMER[col]
                c.p(81-16+i, 191-39+j, bounce.get(col, col))


def crock(c, x, y, keys):
    line, dark, mid, hi = keys
    for j, width in enumerate([6, 8, 6, 8, 10, 10, 10, 10, 10, 10, 8]):
        row = line+hi+mid*(width-4)+dark+line
        ink(c, x+(10-width)//2, y+j, row)
    ink(c, x+1, y+1, 'BGGGggbr')
    ink(c, x+3, y+5, 'Bmmh mrrh mrmh hhhi')


def kitchen(c):
    # Wooden cupboards and the sliding brass rail from which utensils hang.
    for x in range(-7, W, 32):
        box(c, x, 119, 32, 61, 'vueca', 3)
        for y in (123, 145):
            for dx in (0, 28):
                bands(c, x+dx, y+10, 4, 'rcce')
            box(c, x+3, y, 26, 19, 'vupec')
            for dx in (8, 15, 22):
                bands(c, x+dx, y+3, 13, 'ue', True)
            # Narrow stave shadows stop just short of the crosspiece.
            for dx in (6, 12, 18, 24):
                bands(c, x+dx, y+2, 15, 've', True)
            for dy in (5, 12):
                c.hl(x+4, y+dy, 23, 'NIGHT')
            for dx in (2, 26):
                bands(c, x+dx, y+8, 4, 'ear')
            bands(c, x+12, y, 6, 'ecc')
            ink(c, x+12, y+1, 'egggge egbrbe')
        for dx in (3, 10, 17, 24):
            bands(c, x+dx, 164, 23, 've', True)
            ink(c, x+dx+2, 166, 'eee .e.')
        for dy in (171, 177):
            bands(c, x, dy, 32, 'ne')
        bands(c, x+14, 163, 17, 'np', True)
        bands(c, x+5, 183, 26, 'pd')
        for dx in (0, 28):
            bands(c, x+dx, 166, 4, 'ear')
            bands(c, x+dx, 178, 4, 'ecr')
    for x in (45, 99, 160):
        pool(c, x, 146, 28, 37)
    for x in (0, 128):
        for y in (139, 158):
            bands(c, x, y, 88, 'taceuv')
            for i in range(x+4, x+86, 25):
                ink(c, i, y+2, 'gggbrv grbrv. gbrv.. grv... rv....')
                c.vl(i-2, y-1, 4, 'ESPRESSO')
    for x, y, keys in ((22, 128, 'uwWR'), (35, 128, 'oEfF'),
                       (51, 147, 'erbg'), (145, 128, 'erbg'), (159, 128, 'oEfF'), (175, 147, 'uwWR')):
        crock(c, x, y, keys)
    for x, y in ((64, 136), (29, 155), (147, 155), (182, 136)):
        for n in range(3 if x%2 else 2):
            ink(c, x, y-4*n, 'BmmmmmmmmB .iFFFFFFi. ..iihhii.. ...dssd...')
    # Stained handwritten card and two chits clipped to a rail.
    for x, y in ((130, 135), (64, 144), (185, 123)):
        ink(c, x, y, '...g.... mBBGBBBm mBBBBBBm mccccaBm mBBBBBBm mcccBBBm mBBBBBBm mccBcBBm mBBBBarh mmmhhaa.')
    bands(c, 78, 139, 51, 'eGgbu')
    for x in (86, 117, 125):
        ink(c, x, 140, '...mh. ..hi.. ..hi.. ..hi.. ..hi.. ..hi.. ..hi.. ..hi.. ..hi.. .mhhi. mhhiis mhisss .issd.')
    # A bundle of spring onions and two takeaway cartons on the pass.
    ink(c, 14, 145, 'f..F..f... .E.f.Fe..f .f.E.f..F. ..EEF..f.. ...fE.f... ...EEf.... ...ggE.... ...rbr.... ...FFF.... ...mFF.... ...hFm.... ...mhF.... ...hmm....')
    for x in (132, 140):
        ink(c, x, 149, '...mhh... .hBBBBmh. hmmmhmmhh .mmWhWmh. .mWRRRWh. .mmWRWmh. .mmhWhmh. .hhhhhhh. .iiiiiii.')
    # Enamel boiler, copper steam riser, tap, pressure gauge and pilot flame.
    bands(c, 180, 142, 43, 'ubGgbrv', True)
    for y in (145, 156):
        bands(c, 179, y, 9, 'igmse')
    box(c, 155, 161, 32, 27, 'voEfF', 6)
    bands(c, 154, 164, 32, 'hmhis')
    dial(c, 171, 174, 7, 'm', 'rgb')
    c.line(171, 175, 169, 172, 'RUST')
    ink(c, 151, 172, '.Gg.... .br.... gGGggbb ggrbbrr gr..... gr.....')
    for x in (158, 180):
        ink(c, x, 169, 'Fff fsf EoE fEf ooo fEf ooo fEf ooo EEE fsf')
    bands(c, 158, 182, 26, 'siidv')
    ink(c, 174, 180, 'vddvddv vggvRRv')
    # The broth pot, a long dipper and a boiling curl of steam.
    pool(c, 97, 175, 20, 14)
    chef(c)
    path(c, [(91, 174), (99, 175), (109, 181)], 'e', 2)
    path(c, [(91, 174), (99, 175), (109, 181)], 'G')
    box(c, 94, 174, 26, 13, 'vdsih', 4)
    for x in (91, 117):
        ink(c, x, 176, 'hhhhh hvvvi ssssd')
    bands(c, 94, 174, 26, 'msi')
    bands(c, 97, 183, 20, 'sdgG')
    bands(c, 98, 175, 5, 'hmi', True)
    bands(c, 102, 177, 6, 'ih', True)
    bands(c, 115, 177, 6, 'sd', True)
    ink(c, 105, 177, 'issiiss. immmmhsi iihihisi .sssss..')
    path(c, [(91, 174), (97, 172), (104, 175)], 'g')
    steam(c, 101, 164)
    steam(c, 109, 160)


def noodles():
    c = Canvas(W, 264, 'NIGHT')
    panels(c, 0, 208, 19, True)
    for x in range(1, W, 19):
        for y in range(0, 116, 16):
            bands(c, x-11, y+4, 12, 'ue', True)
            bands(c, x-5, y+4, 12, 'ue', True)
    for x in range(-16, W, 19):
        bands(c, x, 8, 19, 'nse')
        bands(c, x+3, 2, 16, 'ne', True)
        ink(c, x, 5, 'ecccv eeeev eaaev ecccv uuuuv')
    # A ship's scuttle refitted as the bar window.
    view = Canvas(W, 160)
    sky(view, 179, 111, 57)
    # A morning star between the two passing shuttles.
    ink(view, 126, 49, '..s.. ..i.. shQhs ..i.. ..s..')
    for x in (18, 86, 193):
        bands(c, x, 13, 115, 'vueecceuv', True)
        for y in range(27, 120, 28):
            bands(c, x-1, y, 11, 'rbgru')
    arch(c, 108, 77, 96, 57, 'vuecaeceuecerv', 16)
    for i, k in enumerate('vubgacecuvisdn'):
        c.ell(141, 68, 56-i, 56-i, INK[k])
    c.ell(141, 68, 42, 42, lambda i, j, k: view.get(i, j))
    for a in range(24):
        t = a*math.pi/12
        ink(c, int(140+49*math.cos(t)), int(67+49*math.sin(t)), 'gbu bru uuv')
    bands(c, 139, 26, 84, 'ecuv', True)
    bands(c, 99, 71, 84, 'ceuv')
    ink(c, 137, 69, 'eaggggge ebggggbe ebbrrbbe ecrrrrce eeeeeeee uuuuuuuu')
    # Chalk menu with three small dish illustrations.
    box(c, 21, 46, 68, 54, 'vueca', 4)
    box(c, 24, 49, 62, 48, 'undsi')
    for j, (name, cost) in enumerate([('MISO', '4'), ('KELP', '6'), ('CRAB', '8')]):
        y = 56+13*j
        letters(c, 44, y, name, 'm')
        letters(c, 72, y, cost, 'G')
        bands(c, 26, y+8, 58, 'ns')
        c.vl(40, y-3, 11, 'NIGHT')
        c.vl(67, y-3, 11, 'SLATE')
        for xx in (28, 81):
            c.p(xx, y+5, 'STEEL')
        bands(c, 26, y-4, 58, 'ns')
        bands(c, 26, y+6, 58, 'sn')
        bands(c, 37, y-4, 12, 'sn', True)
        bands(c, 70, y-4, 12, 'sn', True)
        c.hl(41, y+5, 26, 'NIGHT')
        bands(c, 62, y, 5, 'is', True)
        bands(c, 77, y-3, 11, 'ns', True)
        bands(c, 30, y-3, 11, 'ns', True)
        c.hl(26, y+4, 12, 'SLATE')
        c.hl(26, y-2, 12, 'SLATE')
        c.hl(71, y+5, 13, 'SLATE')
        c.hl(71, y-1, 13, 'SLATE')
        c.hl(41, y-1, 26, 'NIGHT')
        for dx in (23, 82):
            bands(c, dx, y, 5, 'ebre')
        ink(c, 30, y-2, [
            '....h.i. ...m.h.. ..h.i... mmmmmmmm .hQqqqh. ..hhhh.. ...ss...',
            '...f...F. .FfE.Ff.. .fEEfE... ..oEE.f.. ...EfE... ...EE.... ...o.....',
            'R.W...W.R WRW...WRW .w.W.W.w. ..RRPRR.. .WWWWWWW. .W.w.w.W. w.w...w.w',
        ][j])
    wire(c, 12, 8, 112, 6, 25, 'vbg')
    wire(c, 87, 6, 211, 13, 18, 'ver')
    for x, y, top in ((31, 35, 21), (77, 28, 28), (187, 48, 23)):
        lantern(c, x, y, top)
    for x in (4, 91, 192):
        herbs(c, x, 77)
        herbs(c, x-6, 89)
    # A short fabric valance. The bowl motif hangs low enough for the phone.
    for i, x in enumerate(range(-4, W, 16)):
        y = 105 + round(5*math.sin(math.pi*x/W))
        keys = 'uwWR' if i%2 else 'ecaB'
        c.rrect(x, y-3, 16, 15, 4, INK[keys[0]])
        for j in range(14):
            c.vl(x+j+1, y-3, 12+int(2 < j < 11), INK[keys[1+(j in range(2, 10))+(j in range(3, 5))]])
        ink(c, x+4, y+7, 'gggggggg rrrrrrrr')
        bands(c, x+7, y-2, 12, keys[0:2], True)
    bands(c, 0, 100, W, 'veagceu')
    for x in range(0, W, 24):
        ink(c, x, 99, 'rggbrv gGbgbr ggbrbr bbrbrr rrrrrr eeueeu vvvvvv')
    kitchen(c)
    for x in (45, 159):
        lamp(c, x, 104, 130)
    box(c, 85, 108, 46, 29, 'vurgG', 6)
    box(c, 88, 111, 40, 23, 'uwwWR', 5)
    for x in (91, 122):
        ink(c, x, 118, '..g.. .gbg. gbrbg .gbg. ..g..')
    for x in (100, 106, 112):
        ink(c, x, 114, '..G .C. .B. ..G .G.')
    ink(c, 96, 117, '''
.....................G.g
....................G.g.
...................G.g..
.CCCCCCCCCCCCCCCCCCCCC..
..gGGGGGGGGGGGGGGGGGg...
...BBBBBBBBBBBBBBBBB....
....BBBBBBBBBBBBBBB.....
.....GCCCCCCCCCCCG......
.......GGGGGGGGG........
........ggggggg.........
.......GCCCCCCCG........
''')
    deck(c, 201, 222, 134, 16, True)
    for x in range(0, W, 16):
        c.hl(x, 218, 16, 'UMBER')
        c.hl(x+2, 221, 11, 'SIENNA')
    for x in range(-7, W, 28):
        box(c, x, 188, 28, 18, 'vueca')
        box(c, x+3, 191, 22, 12, 'uecag')
        ink(c, x+10, 194, '...g... ..gbg.. .gbebg. ..gbg.. ...g...')
        for dx in (8, 19):
            bands(c, x+dx, 193, 9, 'ue', True)
        bands(c, x+4, 194, 20, 'ea')
        bands(c, x+4, 200, 20, 'eu')
        shadow(c, x+14, 206, 14)
    bands(c, 0, 187, W, 'atacaec')
    for x in range(6, W, 24):
        ink(c, x, 187, 'et.. .ea. ..ec ...e')
        ink(c, x, 191, 'ggggg bbrbb rrrrr')
    for x in (45, 105, 159):
        pool(c, x, 213, 26, 6)
        c.ell(x, 189, 18, 2, lambda i, j, k: dict(SIENNA='PEACH', PEACH='CREAM').get(k))
    for x in (34, 119, 185):
        stool(c, x, 217)
    kettle(c, 26, 178)
    mug(c, 52, 184)
    bowl(c, 126, 181)
    steam(c, 128, 172)
    # Our table. Tea ring, marked chopsticks, egg and scallions in the soup.
    bands(c, 0, 223, W, 'eacccacccceaceeuuv')
    for x in range(-6, W, 23):
        path(c, [(x, 223), (x+(x-108)//10, 232)], 'e')
        c.vl(x+(x-108)//10, 233, 7, 'UMBER')
        c.hl(x+5, 225, 9, INK['a'])
        c.hl(x+11, 229, 6, INK['e'])
        c.hl(x+4, 235, 12, INK['c'])
        ink(c, x+2, 230, 'ecaaece egGGgbe urrrbbu veeueev .ueeeu. .uvvvu.')
        c.hl(x+5, 231, 18, 'ESPRESSO')
        c.hl(x+8, 227, 11, 'ESPRESSO')
        c.hl(x+1, 230, 9, 'SIENNA')
        c.hl(x+1, 233, 21, 'SIENNA')
        c.hl(x+9, 236, 8, 'UMBER')
        bands(c, x+12, 232, 7, 'eup', True)
        bands(c, x, 232, 7, 'uer', True)
    c.ring(140, 228, 4, 5, 'ESPRESSO', 2)
    shadow(c, 174, 230, 14)
    kettle(c, 167, 218)
    mug(c, 154, 225)
    shadow(c, 103, 231, 17)
    ink(c, 91, 220, '''
......mmmmmmmmmm......
...mBBGGGGgggggGBBm...
.mBggggGGGGGfffGggBBm.
mBGgffGBBBgggEEgGgGgBm
BggGggBGGGBgGgGgGGGGgB
mBGGGgBGGGBGffGGGggGBm
hmBBGGgBBBGGGGGGGGBBmh
.hmBBBBBBBBBBBBBBBBmh.
.hFmmmmmmmmmmmmmmmmFh.
..iEFFFFFFFFFFFFFFEi..
...iEEffffffffffEEi...
....shhhhhhhhhhhhs....
......issssssssi......
''')
    steam(c, 98, 211)
    for off in (0, 3):
        c.line(116, 224+off, 134, 229+off, 'GOLD')
        c.line(130, 228+off, 134, 229+off, 'RED')
    band(c, True)
    return c


# -------------------------- The two observation decks and distant walkways.
def lane(c, y):
    """Slate behind heads and coats, a steel tread under boots, then the lip."""
    bands(c, 0, y-5, W, 'ssssiid')


def walkway(c, y):
    lane(c, y)
    bands(c, 0, y+2, W, 'sndn')
    for x in range(6, W, 36):
        bands(c, x, y+2, 8, 'isdn')
        ink(c, x+2, y+3, 'issi dnnd')


def quay(c):
    # Two levels, each just deep enough to see the shadow under the walkers.
    lane(c, 202)
    lane(c, 209)


def parcel(c, x, y, keys='urbg', w=13, h=9):
    a, b, d, e = keys
    bands(c, x, y, w, e+d)
    c.r(x, y+2, w, h-2, INK[d])
    bands(c, x, y+1, h-1, e+b, True)
    bands(c, x+w-2, y+1, h-1, b+a, True)
    for i in range(4, w-3, 4):
        bands(c, x+i, y+2, h-3, b+d, True)
    c.hl(x, y+h-1, w, INK[a])
    c.hl(x+2, y+h-2, w-3, INK[b])
    if w >= 10:
        ink(c, x+2, y+2, 'mhhh hssh')
    if w >= 16:
        bands(c, x+w-6, y, h, 'isv', True)


def observation(c, focus, market=False):
    """Brass handrail, full-scale deck and a shared pair of inspection lamps."""
    # A single brass cap on a solid parapet, with widely spaced stanchions.
    bands(c, 0, 211, W, 'vgbnddsddddsnv')
    for x in (14, 81, 146):
        bands(c, x, 215, 56, 'ndddddn')
        for dx in (1, 53):
            ink(c, x+dx, 216, 'sn nd .. .. sn')
    for x in (7, 74, 139, 204):
        bands(c, x, 213, 11, 'nsddn', True)
        ink(c, x-1, 211, 'sggggbs .brrrb. .sdddn.')
        bands(c, x-2, 221, 9, 'sddn')
        ink(c, x, 215, 'diisd dsnsd nsdsn .sds. .dnd.')
    # Large deck plates. Keep the perspective joints away from both foot marks.
    bands(c, 0, 225, W, 'ndissssssssssid')
    for x in (22, 85, 144, 212):
        u = x+(x-108)//5
        path(c, [(x, 226), (u, 238)], 'd')
        path(c, [(x+1, 226), (u+1, 238)], 'i')
        ink(c, u+3, 236, 'dd ii')
    for x in (29, focus):
        pool(c, x, 232, 22, 6)
        c.hl(x-8, 230, 13, 'SIENNA')
        c.hl(x-5, 233, 10, 'SIENNA')
        for dx in (-9, 7):
            bands(c, x+dx, 216, 6, 'sn', True)
        box(c, x-7, 213, 15, 10, 'vrbgi')
        ink(c, x-5, 216, 'rgggggggggr gGCCBBBCCGg rgggggggggr')
    # Ticket reader beside the rail, fluted foot, service pipe and take-up reel.
    x = 91 if market else 117
    shadow(c, x+4, 234, 13)
    wire(c, x+3, 225, x+22, 216, 8, 'snv')
    box(c, x-4, 212, 18, 21, 'voEfF', 4)
    bands(c, x-2, 229, 14, 'ssihdv')
    box(c, x-6, 206, 20, 15, 'vdsih', 3)
    ink(c, x-3, 209, '''
vqqqqqqqqqvddv
qQQffQQqqqqvGv
qQfffqqqqqqvvv
vqqqqqqqqqvddv
vvvvvvvvvvvvvv
.hmiihmi..ihh.
''')
    bands(c, x-4, 217, 16, 'hisnv')
    ink(c, x, 221, 'vvvvvvvv iiimmmhi .mBBBmh. .msiimh. .mBBBmh. msssiih. mBBmmmh. mmmhhh..')
    if market:
        # A sample trolley with a docket tucked into the lid. Its owner has
        # abandoned a mug on the scales while checking the hanging board.
        shadow(c, 143, 235, 17)
        for x in (134, 151):
            dial(c, x, 234, 4, 'h', 'ds')
        bands(c, 128, 229, 31, 'hisvd')
        parcel(c, 130, 218, 'ueca', 23, 12)
        bands(c, 130, 219, 23, 'vu')
        ink(c, 139, 221, 'mBBBmh msiiih mBBBm. mriih. mRmh.. hhh...')
        path(c, [(153, 229), (158, 214), (162, 214)], 's', 2)
        path(c, [(153, 229), (158, 214), (162, 214)], 'h')
        bands(c, 83, 204, 24, 'mhisd')
        mug(c, 97, 200)
        steam(c, 96, 190)
        ink(c, 103, 229, '..hhhmmmmm. .hmmhmmmBi. hhhhiiiih. ...mmhhhh. ..mmsssmi. .hmmhhhi.. .hiiihi... .iiiis....')
        band(c)
        return
    # Left-behind travel case and a hat.
    x = 74
    shadow(c, x+10, 235, 14)
    ink(c, x+6, 217, '.ihhhhi. is....is is....is')
    box(c, x, 220, 21, 15, 'vueca', 3)
    for dx in (4, 15):
        bands(c, x+dx, 220, 14, 'brv', True)
        ink(c, x+dx-1, 225, 'eGGbv ebrbv eggbv')
    bands(c, x+1, 224, 18, 'au')
    ink(c, x+3, 215, '...wWRRWw... ..wWRWWWWw.. ..wWWWWwww.. .wwggggggww. uWWWWWWWWwwu uuuuuuuuuuuu')
    # Coiled mooring line, pinched under the case.
    for dx in (0, 2, 4):
        c.ring(x-4, 233-dx, 6, 8, 'RUST', 3)
        c.ring(x-4, 232-dx, 6, 8, 'BRASS', 3)
    path(c, [(x-10, 228), (x-14, 232), (x-16, 233)], 'b', 2)
    path(c, [(x-10, 228), (x-14, 232), (x-16, 233)], 'g')
    band(c)


def tower(c, x, top, end):
    """Load-bearing pier with two recessed channels and broad collars."""
    bands(c, x, top, end-top, 'nndndddnnddddnddn', True)
    for y in range(top+5, end-7, 42):
        bands(c, x-1, y, 19, 'nddddnn')
        c.hl(x, y+1, 12, 'SLATE')
        for dx in (2, 13):
            ink(c, x+dx, y+2, 'nn sd')


def hoist(c, x, y, stop):
    for dx in (-7, 7):
        bands(c, x+dx-1, y, stop-y, 'svi', True)
        dial(c, x+dx, y, 6, 'h', 'dni')
    box(c, x-16, y+1, 33, 15, 'vrbgG', 4)
    box(c, x-9, y+3, 19, 10, 'vdsih')
    for dx in range(-6, 8, 3):
        bands(c, x+dx, y+5, 6, 'hi', True)
    ink(c, x-14, y+5, 'vddv vRRv vwwv vddv')
    for dx in (-12, 12):
        bands(c, x+dx-2, y+13, 5, 'isnv')
    box(c, x-10, stop-4, 21, 10, 'vdsih')
    dial(c, x, stop+1, 5, 's', 'rg')
    ink(c, x-4, stop+4, '...bgv... ...bgv... ..bgggv.. .bgrrbv.. .gbv..... .gbv..bg. .bgggggb. ..rbbbr..')


def tug(c):
    """Berth seven. The hull follows one curved stringer from stern to stem."""
    # Rear fin, aerial, wind sock, cabin roof and rake of the bridge glass.
    c.poly([(51, 167), (42, 138), (53, 138), (75, 156), (91, 165)], 'RUST')
    c.poly([(54, 158), (44, 139), (52, 139), (72, 156)], 'COPPER')
    path(c, [(44, 139), (52, 139), (68, 153)], 'G')
    path(c, [(48, 147), (59, 147), (64, 151)], 'B', 2)
    bands(c, 96, 128, 31, 'ihdv', True)
    ink(c, 86, 130, '....WWWwwwww. ..RRRRRWWWWW. .WWWWwwwwwww. ..www........')
    dial(c, 97, 130, 3, 'R', 'w')
    box(c, 101, 138, 43, 21, 'vrbgG', 6)
    c.poly([(128, 139), (140, 140), (153, 157), (131, 156)], 'COPPER')
    c.poly([(105, 142), (138, 142), (146, 154), (105, 154)], 'NIGHT')
    for x in (107, 117, 127, 137):
        path(c, [(x, 144), (x+3, 151)], 'g', 6)
        path(c, [(x+1, 144), (x+3, 148)], 'G', 4)
        path(c, [(x+2, 144), (x+4, 144)], 'C', 2)
        path(c, [(x, 144), (x+3, 154)], 'r')
    box(c, 100, 135, 40, 7, 'vrbgG')
    ink(c, 106, 130, '..hhhhhh... .iisssssi.. .ssssddsd.. ..vvddvv...')
    bands(c, 85, 145, 13, 'visdv')
    for x in range(44, 177):
        dx = (x-108)/68
        a = math.sqrt(max(0, 1-abs(dx)**(4 if dx < 0 else 2)))
        h = round(18*a)
        y = 171-h
        for j in range(2*h):
            t = j/(2*h)
            k = 'GGgggbbbbbbbbrrreeuv'[int(t*20)]
            if x%21 == 8:
                k = dict(G='g', g='b', b='r', r='e', e='u', u='v').get(k, k)
            if .51 < t < .61:
                k = 'B' if t < .55 else 'm'
            if t < .05 and x > 136:
                k = 'b'
            if .81 < t < .88:
                k = 'u'
            c.p(x, y+j, INK[k])
        if x%21 in (10, 6):
            c.p(x, y+4, 'CREAM')
            c.p(x, 171+h-6, 'COPPER')
    for x in (90, 102, 114):
        dial(c, x, 165, 6, 'Q', 'rbv')
        ink(c, x-1, 163, 'iQq Qqv qqv')
    box(c, 123, 160, 16, 20, 'vrbgG', 5)
    box(c, 126, 162, 10, 16, 'vdsih', 4)
    ink(c, 129, 165, 'iQQi qQQi .qq. .... .... .bgG')
    # Louvred brow and visor struts. A second return under the wheelhouse.
    for x in range(105, 139, 8):
        ink(c, x, 136, 'Gggggbr gbbbbrb brerrrb')
        ink(c, x, 153, 'rbbbrg. essserb')
    for x in (108, 118, 128, 138):
        path(c, [(x, 143), (x+3, 151)], 'e', 2)
        path(c, [(x, 143), (x+3, 151)], 'b')
        ink(c, x+2, 148, 'GGGGg GGGgg ggggb')
    ink(c, 147, 151, 'bi.. rbs. rbbs rbbr .rbr')
    # Reinforced bow, identity stencil, and mooring eye.
    letters(c, 147, 162, '07', 'e')
    ink(c, 158, 164, '...rgggggrv. ..rggGCCGgrv .rbggGCCGgrv .rbbgggggbrv ..rrrrrrrrv.')
    for x in (86, 109, 140, 157):
        ink(c, x, 172, 'sBBBm ihhhm rbbbr rrrre ..rr. ...e.')
    for x in (83, 96, 109, 122, 142, 154):
        ink(c, x, 157, 'bGGg. bgbb. rbbr. e..e.')
        ink(c, x, 177, 'rbbbbrr .rrrrre ..eeeu.')
    for x in (87, 143):
        box(c, x, 177, 14, 10, 'vdsih')
        dial(c, x+6, 181, 4, 'n', 'si')
    for x in (72, 124):
        box(c, x, 184, 20, 9, 'vdsiq')
        bands(c, x+3, 189, 14, 'qQs')
    # Engine cowling with a ribbed nozzle, clamp bands and a coolant bypass.
    box(c, 37, 156, 44, 27, 'vrbgG', 8)
    box(c, 30, 161, 34, 18, 'vdsih', 5)
    for x in (34, 40, 46, 52):
        bands(c, x, 162, 16, 'isvn', True)
        c.hl(x, 165, 2, 'MIST')
    bands(c, 28, 164, 12, 'qQisv', True)
    box(c, 60, 158, 20, 23, 'voEfF', 4)
    for y in range(162, 178, 4):
        bands(c, 64, y, 12, 'vds')
    path(c, [(48, 159), (53, 154), (74, 154), (78, 159)], 'u', 4)
    path(c, [(48, 159), (53, 154), (74, 154), (78, 159)], 'g', 2)
    bands(c, 59, 153, 5, 'hsv', True)
    ink(c, 73, 173, '...rh.. .rrhmh. .bhih.. .hhi...')
    # Hoses through the engine block and a repair plate on the stabiliser.
    for x in (42, 51):
        bands(c, x, 168, 14, 'shisd')
    ink(c, 50, 141, 'eGGb. bbee. .bbb. ..br.')
    ink(c, 59, 149, '....r.. gggggg. Gbbbbr. rggrrr.')
    bands(c, 69, 160, 18, 'Eo', True)
    bands(c, 37, 169, 19, 'sih')
    for x in (48, 68):
        bands(c, x, 154, 5, 'hisv', True)
        bands(c, x, 177, 6, 'hisv', True)
    for x in (88, 126):
        ink(c, x, 181, '..e.. .hebe .ierr .rerr .ueeu')
    ink(c, 158, 161, '..rb.. .ggbr. rbbbre brerr. re..r. ee..e. ee..e. rr..e. rr..r. rr..r. gg..g.')
    for x in (108, 118, 128, 138):
        ink(c, x, 142, 'eggr ebr. re..')
        ink(c, x+2, 145, 'CCG. .GGG ..G.')
    for x in (102, 117):
        ink(c, x, 179, 'urrrru egggge eebbre ueereu .ueeu. .uuee.')
    ink(c, 52, 149, '..rrbb.. .rbigbb. ..rbggbb ...rrbgb ....rrbb')
    bands(c, 122, 137, 4, 'rhs', True)
    for y in (162, 166, 170, 174):
        ink(c, 69, y, 'fE oE .o')
    for x in (39, 54):
        ink(c, x, 160, 'nihid dsisd nsdsd nsisv')
        ink(c, x, 175, 'siidd nhisd nsisd nssdv')
    # Hydraulic cradles, the off-side clamp just behind the gangway.
    for x, side in ((61, 1), (154, -1)):
        for off, width, key in ((-3, 7, 'v'), (-2, 5, 's'), (-2, 2, 'h')):
            path(c, [(x+off, 190), (x+off+10*side, 181)], key, width)
        dial(c, x+10*side, 181, 6, 'h', 'sib')
        box(c, x-7, 190, 18, 7, 'vdsih')
    for j in (0, -7):
        path(c, [(132, 178+j), (161, 194+j)], 'd', 3 if j == 0 else 2)
        path(c, [(132, 178+j), (161, 194+j)], 'h' if j == 0 else 'i')
    for i in range(6):
        c.vl(133+5*i, 172+round(2.7*i), 7, 'STEEL')


def orbital_view(c):
    """The far side of the inhabited ring rises above a sliver of planet."""
    c.r(0, 0, W, 119, 'VOID')
    c.ell(34, 166, 94, 94, 'SLATE')
    c.ell(33, 169, 94, 94, 'DUSK')
    c.ell(28, 185, 99, 99, 'NIGHT')
    # Clouds turn with the limb. Break them into long banks, leaving the
    # interior of the disc in shadow and the surrounding sky empty.
    for x in range(104):
        y = round(169-math.sqrt(94**2-(x-33)**2))
        a = round(2*math.sin(x/9)+math.sin(x/3))
        bands(c, x, y+4+a, 1, 'nndnn' if x < 42 else 'nndd')
        bands(c, x, y+14-a, 1, 'ddnd')
        if 30 < x < 55 or 66 < x < 77:
            c.p(x, y+1, 'SLATE')
    for x, y in ((27, 56), (48, 44), (54, 62), (85, 35), (98, 47), (111, 65),
                 (83, 83), (131, 107), (103, 104), (154, 41), (176, 53),
                 (142, 64), (166, 98), (185, 103), (193, 69), (71, 70)):
        ink(c, x, y, '.d. sis .d.' if x in (98, 166) else 's')
    # Large spaced sectors recede to the left. Interrupted runs of windows
    # and a few docking spires give the curvature a scale reference.
    for x in range(W):
        y = round(48+.0017*(x-32)**2)
        bands(c, x, y, 1, 'sddnddndnn')
        if x%27 in (3, 4, 6, 11, 12, 18, 19, 20):
            c.p(x, y+5, 'NIGHT')
        if 11 < x%27 < 18:
            bands(c, x, y-2, 1, 'dnd')
        if x%27 in (0, 1):
            bands(c, x, y-1, 1, 'dsdnnnddn')
        elif x%27 in (5, 7, 9, 17, 19):
            c.p(x, y+2, 'SLATE')
    for x, height in ((61, 4), (101, 7), (157, 5), (181, 3)):
        y = round(48+.0017*(x-32)**2)
        c.chamfer(x-4, y-height, 10, height+3, 2, 'DUSK')
        c.hl(x-2, y-height, 5, 'SLATE')
        c.vl(x, y-height-4, 5, 'DUSK')
        ink(c, x-2, y-2, 'snsns dnndd nddnn')
        c.p(x, y-height-4, 'SLATE')
    # The near rim curves back the other way under the approaching launch.
    for x in range(W):
        y = round(99+.0013*(x-62)**2)
        bands(c, x, y, 1, 'sddndnddnndn')
        if x%32 in (1, 2, 3, 15, 16):
            bands(c, x, y+6, 1, 'nddndd')
        if x%32 in (11, 12, 13, 16, 17, 20):
            c.p(x, y+4, 'NIGHT')
        if x%32 < 2:
            bands(c, x, y-1, 1, 'sdnndnddnn')
        elif x%16 in (5, 6):
            c.p(x, y+2, 'SLATE')
    ink(c, 137, 91, """
...........dd........
..........dsid.......
.....dd..dssssdddd...
.dsiisssdsssssssssih.
......dndddddsddddd..
.....dd..ddddsd.....
""")


def docks():
    c = Canvas(W, 264, 'NIGHT')
    orbital_view(c)
    # A single deep reveal, with scarf joints only at the sector boundaries.
    for x in range(W):
        t = math.asin((x-107.5)/108)
        y = round(100-72*math.cos(t))
        c.vl(x, 0, y, 'DUSK')
        c.vl(x, 0, y-17, 'NIGHT')
        bands(c, x, y-17, 1, 'dnddnndndddndddnsndn')
        joint = (t*4)%1
        if joint < .07:
            c.vl(x, y-16, 15, 'NIGHT')
        elif joint < .16:
            bands(c, x, y-10, 1, 'ndsdndn')
        elif .3 < joint < .7:
            bands(c, x, y-6, 1, 'nd')
        # The ceiling steps back above the crane rail.
        bands(c, x, y-26, 1, 'ddndn')
        bands(c, x, y-39, 1, 'dndddndnd')
    for x in (5, 194):
        bands(c, x, 58, 18, 'ndnddddnnddn')
        bands(c, x+3, 67, 9, 'nddnndndddn', True)
    # Broad inset doors in the shadow of the upper promenade.
    c.r(0, 116, W, 80, 'NIGHT')
    bands(c, 0, 115, W, 'dndn')
    bands(c, 0, 131, W, 'dnndn')
    for x in (6, 71, 139, 198):
        bands(c, x, 131, 62, 'dnndddndn', True)
        bands(c, x-2, 135, 13, 'ndsdn')
    for x in (11, 79, 147):
        c.chamfer(x, 134, 58, 62, 11, 'DUSK')
        c.chamfer(x+3, 137, 52, 59, 10, 'NIGHT')
        c.chamfer(x+6, 140, 46, 56, 8, 'DUSK')
        bands(c, x+28, 140, 55, 'nn', True)
        bands(c, x+18, 138, 22, 'sd')
        for dx in (8, 45):
            bands(c, x+dx, 150, 41, 'ndnd', True)
            for y in (154, 178):
                bands(c, x+dx-2, y, 8, 'nddn')
        for y in (147, 171, 186):
            bands(c, x+12, y, 33, 'nd')
        for dx in (16, 38):
            ink(c, x+dx, 143, 'nnnn dsnd')
    for x in (5, 194):
        tower(c, x, 75, 196)
    walkway(c, 125)
    for y in (158, 163, 170):
        wire(c, 13, y, 46, y+2, 15, 'vgbuv' if y == 163 else 'visdv')
    wire(c, 138, 33, 202, 59, 19, 'ndn')
    hoist(c, 124, 35, 79)
    for x in (117, 131):
        for y in (54, 70):
            bands(c, x-2, y, 5, 'isdnv')
    for x in (111, 134):
        ink(c, x, 38, 'sggbv iggrv hrrru bbbbr urruv')
        ink(c, x, 45, 'srrbv iggrv hrrru bbbbr urruv')
    # Bolted rail saddle, directly on the arc above the trolley wheels.
    box(c, 108, 25, 32, 10, 'vdsih')
    bands(c, 120, 25, 7, 'dh')
    bands(c, 120, 32, 7, 'ds')
    for x in (113, 134):
        dial(c, x, 30, 4, 'h', 'di')
    letters(c, 120, 28, '07', 'G')
    # Reflect the work lights across the cradle and deck.
    bands(c, 0, 193, W, 'dnsd')
    for x in (33, 180):
        bands(c, x-6, 141, 13, 'ndsd')
        # Just the penumbra on the doors. The hot light falls on the hull.
        c.ell(x, 170, 12, 17, lambda i, j, k: WARMER[k])
        lamp(c, x, 143, 160)
    tug(c)
    # Reflected lamp light along the engine rim and the curve of the bow.
    ink(c, 31, 163, '.mh.. hi... i....')
    ink(c, 170, 165, 'Gg... .Gg.. ..gg. ...g.')
    quay(c)
    for x in (4, 18, 185, 198):
        parcel(c, x, 188, 'noEf' if x < 15 else 'urbg')
    # Battery cart with a load strapped to the back.
    box(c, 165, 194, 18, 6, 'vrbgG')
    ink(c, 175, 188, '..iiiiv. .iQQisv. .iqqqisv .iqqqiss .iddddis .issssss')
    shadow(c, 174, 202, 14, 1)
    for x in (168, 179):
        dial(c, x, 200, 3, 'h', 'v')
    parcel(c, 165, 189, 'noEf', 9, 6)
    observation(c, 190)
    return c


# -------------------------- Freight Exchange
def ticker(c):
    """Mechanical quotation board. Painted cards show the port's base rates."""
    for x in (49, 160):
        bands(c, x, 98, 22, 'vdisisnv', True)
        bands(c, x-3, 111, 14, 'ihisdv')
    wire(c, 23, 103, 53, 111, 6, 'sbnd')
    wire(c, 164, 113, 211, 87, 8, 'nsdn')
    for x in (53, 164):
        dial(c, x, 105, 3, 'i', 'ds')
    box(c, 33, 115, 150, 41, 'vrbgG', 6)
    bands(c, 40, 116, 136, 'Gg')
    bands(c, 40, 150, 136, 'bg')
    for x in (34, 177):
        for y in (120, 135, 145):
            ink(c, x, y, 'bggrb rrrrb hhhhi hsiis isdns sssdd rrrrb')
    for x in range(46, 174, 22):
        for y in (115, 152):
            ink(c, x, y, 'dsihhisd dsissssd vddhhddv vvvvvvvv')
    cards = [
        ('FUEL', '14', 'F', [4, 3, 4, 1, 3, 2, 1, 0],
         '...Q... ..QQq.. ..QQq.. .QmQQq. QmQQQqq qQQQqqq .qqqqq.'),
        ('RATIONS', '06', 'R', [0, 1, 3, 2, 4, 3, 4, 5],
         '.ggGGg. gGCGGGb gGGgggb brbbbbr bCCCCCg rbbbbbr .rrrrr.'),
        ('PARTS', '42', 'G', [3, 2, 4, 2, 1, 2, 4, 3],
         '..ihi.. hhhmhhh ihssshi hmsvsmh ihssshi hhhmhhh ..ihi..'),
    ]
    for i, (name, price, color, points, icon) in enumerate(cards):
        y = 120+10*i
        for x, w in ((40, 15), (55, 42), (97, 41), (138, 13), (151, 25)):
            bands(c, x, y, w, 'vnddddddnv')
            bands(c, x, y, 10, 'vs', True)
            bands(c, x+w-1, y, 10, 'n', True)
            c.hl(x+2, y+5, w-3, 'NIGHT')
            for u in range(x+6, x+w-2, 9):
                c.p(u, y, 'DUSK')
                c.p(u, y+9, 'DUSK')
            bands(c, x, y+3, 2, 'snvs')
        ink(c, 44, y+1, icon)
        for j, ch in enumerate(name):
            bands(c, 59+5*j, y+1, 8, 'n', True)
            letters(c, 60+5*j, y+2, ch, 'B')
        for x in range(102, 137, 5):
            c.vl(x, y+1, 8, 'SLATE')
        path(c, [(x*5+101, y+2+h) for x, h in enumerate(points)], color)
        ink(c, 142, y+2, ('..F.. .FFF. FFFFF ..F.. ..F..',
                        '..R.. ..R.. RRRRR .RRR. ..R..',
                        '..... ..... GGGGG ..... .....')[i])
        for j, ch in enumerate(price):
            x = 155+j*7
            bands(c, x, y+1, 6, 'snnnnddv')
            letters(c, x+2, y+2, ch, 'C')
        ink(c, 170, y+2, 'ggg g.. g.. g.. ggg')


def belt(c):
    """Return rollers follow the sag between the two loading docks."""
    for x in range(W):
        y = 184+round(6*math.sin((x-10)*math.pi/W))
        bands(c, x, y, 1, 'isndnv')
        if x%5 < 2:
            bands(c, x, y, 1, 'hsisnv')
        if x%24 == 6:
            bands(c, x, y+4, 192-y, 'nsd', True)
            ink(c, x-1, 195, 'vsssv vdddv')
    for x, keys, w, h in ((8, 'nrbg', 11, 7), (21, 'nowW', 8, 5), (51, 'noEf', 12, 6),
                       (79, 'ueca', 9, 7), (90, 'urgg', 7, 5), (135, 'nowW', 11, 6),
                       (165, 'noEf', 9, 7), (175, 'ueca', 12, 6), (204, 'nrbg', 8, 5)):
        y = 184+round(6*math.sin((x-6)*math.pi/W))
        parcel(c, x, y-h, keys, w, h)
    # Optical sorter over the belt. Scanner head, eye, rollers and foot switch.
    for x in (32, 115):
        wire(c, x+4, 177, x+21, 174, 6, 'vsd')
        for dx in (0, 21):
            bands(c, x+dx, 177, 18, 'vhisnv', True)
            box(c, x+dx-2, 191, 9, 6)
        box(c, x-2, 174, 31, 9, 'voEfF')
        bands(c, x+6, 181, 14, 'sqQ')
        for i in (0, 21):
            dial(c, x+i+2, 178, 4, 'm', 'si')
        ink(c, x+10, 176, 'vddvddv vFFvwwv vddvddv')


def freight():
    c = Canvas(W, 264, 'NIGHT')
    # Three tall clerestory windows share a horizon. Heavy mouldings frame
    # uninterrupted panes, with just a transom and one pair of opening lights.
    for x in (36, 108, 180):
        for j, k in enumerate('ndddnndnd'):
            c.rrect(x-33+j, 16+j, 66-2*j, 110-2*j, 33-j, INK[k])
        c.rrect(x-24, 25, 48, 98, 24, 'NIGHT')
        for i in range(x-24, x+24):
            y = 55+round(.0019*(i-185)**2)
            if y >= 100:
                continue
            c.vl(i, y, 100-y, 'DUSK')
            bands(c, i, y, 1, 'sddnddn')
            # Cloud banks track the curve of the horizon across the glazing.
            h = y+15+round(2*math.sin(i/7)+math.sin(i/3))
            if h < 92:
                bands(c, i, h, 1, 'nnndn')
            if i%29 < 2:
                bands(c, i, y-2, 1, 'ddndnn')
            if i%17 in (4, 6, 8):
                c.p(i, y+2, 'SLATE')
        for dx in (-12, 11):
            bands(c, x+dx, 30, 22, 'dn', True)
        bands(c, x-24, 50, 48, 'dsnn')
        bands(c, x-24, 94, 48, 'ndsndn')
        for dx in (-24, 2):
            # A narrow pair of reflections in the upper corner of each pane.
            for i in (0, 4):
                path(c, [(x+dx+4+i, 65), (x+dx+14+i, 55)], 'd')
            bands(c, x+dx, 90, 22, 'dn')
            ink(c, x+dx+9, 89, 'nsssn dndnd .ddd.')
        bands(c, x-2, 25, 74, 'nddn', True)
        for dx in (-22, 18):
            bands(c, x+dx, 53, 43, 'ndn', True)
    for x in (-8, 64, 136, 207):
        tower(c, x, 0, 193)
    for x in range(W):
        y = round(12+.0037*(x-108)**2)
        c.vl(x, 0, y, 'DUSK')
        bands(c, x, y-9, 1, 'nddnnddddsnn')
    for x in (8, 144):
        wire(c, x, 45, x+64, 42, 12, 'ndn')
    bands(c, 0, 23, W, 'nddnndn')
    for x in (39, 101, 113, 144, 199):
        bands(c, x, 21, 5, 'dsndn', True)
    # Clock over the hall, suspended feeder and a crate in transit.
    bands(c, 45, 28, 22, 'isidn', True)
    box(c, 38, 27, 19, 7)
    bands(c, 41, 33, 13, 'bgbr')
    wire(c, 47, 40, 70, 31, 8, 'isv')
    for x in (102, 114):
        ink(c, x-3, 13, 'nsssssn dsnnnsd .sddds.')
    clock(c, 108, 43)
    bands(c, 0, 100, W, 'dndndddnndn')
    for x in (4, 69, 141, 207):
        bands(c, x, 98, 12, 'nddnddn', True)
        ink(c, x+1, 101, 'sdnds ndndn dddnd')
    for x in (10, 185):
        bands(c, x, 111, 21, 'dndn')
        bands(c, x, 145, 21, 'dnddn')
        bands(c, x+5, 112, 33, 'dnd', True)
    hoist(c, 48, 48, 71)
    ink(c, 54, 54, 'vbvvb. vGvvG. vvvvb. viidi.')
    for x in (37, 59):
        path(c, [(48, 80), (x, 86)], 'h')
    parcel(c, 34, 85, 'noEf', 29, 15)
    ink(c, 43, 91, '..F....F.. .FFF..FFF. FFFFFFFFFF ..F....F.. ..F....F..')
    # Low lamps flank the board. The cast light stops at the bezel.
    for x in (23, 192):
        pool(c, x, 133, 11, 18)
        lamp(c, x, 101, 128)
    ticker(c)
    for x in (35, 176):
        bands(c, x, 125, 5, 'Ggbb')
        bands(c, x, 148, 5, 'bgbr')
        ink(c, x, 142, 'Gggrv ggbbr bbbrr')
    walkway(c, 161)
    # Three recessed loading bays behind the sorter.
    for x in (8, 79, 150):
        c.chamfer(x, 168, 59, 29, 6, 'DUSK')
        c.chamfer(x+3, 170, 53, 26, 5, 'NIGHT')
        bands(c, x+9, 171, 41, 'ddn')
    for x, y, keys, w, h in ((16, 176, 'neca', 16, 10), (49, 174, 'nwWR', 12, 12),
                         (83, 175, 'noEf', 23, 13), (106, 180, 'neca', 10, 9),
                         (155, 177, 'nrbg', 21, 10), (176, 174, 'noEf', 15, 12),
                         (165, 171, 'nwWR', 10, 6), (192, 177, 'neca', 14, 9)):
        parcel(c, x, y, keys, w, h)
    bands(c, 0, 190, W, 'ndddnsd')
    belt(c)
    quay(c)
    observation(c, 198, True)
    return c


VENUES = {
    'brassmoor_noodles': (noodles, [[124, 219], [36, 216], [64, 218], [149, 216]],
                          [[-1, 'idle'], [1, 'work'], [-1, 'idle'], [-1, 'idle']], [[10, 206, 214]]),
    'brassmoor_docks': (docks, [[150, 236], [31, 234]], [[-1, 'idle'], [1, 'idle']],
                        [[24, 192, 125], [40, 155, 202], [2, 105, 209]]),
    'brassmoor_freight': (freight, [[35, 234], [159, 233]], [[1, 'idle'], [-1, 'idle']],
                          [[2, 213, 161], [3, 80, 202], [111, 213, 209]]),
}


# Where real passing ships show (game/ui/traffic.gd): window rects and the colours that are open space.
WINDOWS = {'brassmoor_docks': [dict(rect=[8, 4, 200, 92], sky=['VOID'])]}


def write_all(out):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    for name, (paint, feet, crowd, lanes) in VENUES.items():
        paint().save(out/(name+'.png'))
        meta = dict(feet=feet, crowd=crowd, lanes=lanes)
        if name in WINDOWS:
            meta['windows'] = WINDOWS[name]
        (out/(name+'.json')).write_text(json.dumps(meta))


def comparison(before, after=OUT):
    """Run venues.py --compare /path/to/v3 after rendering both generations."""
    pairs = [('workshop_lit', 'WORKSHOP   LIT'),
             ('workshop_dark', 'WORKSHOP   POWER OFF'),
             ('upper_deck', 'UPPER DECK'),
             ('brassmoor_noodles', 'BRASSMOOR   NOODLE BAR'),
             ('brassmoor_docks', 'BRASSMOOR   DOCKS'),
             ('brassmoor_freight', 'BRASSMOOR   FREIGHT EXCHANGE')]
    w = 2*W+24
    rows = []
    for name, title in pairs:
        a, b = [pix.read(Path(root)/(name+'.png')) for root in (before, after)]
        assert len(a) == len(b) and len(a[0]) == len(b[0]) == W
        header = Canvas(w, 18, 'NIGHT')
        for x, tag, key in [(8, 'V3', 'h'), (W+16, 'V4', 'G')]:
            letters(header, x, 7, tag, key)
            header.vl(x+11, 6, 7, 'SLATE')
            letters(header, x+16, 7, title, 'm' if tag == 'V3' else 'B')
            header.hl(x, 16, W, INK[key])
        row = header.img()+Canvas(w, len(a)+2, 'NIGHT').img()
        pix.paste(row, a, 8, 18)
        pix.paste(row, b, W+16, 18)
        rows.extend(row)
    rows.extend(Canvas(w, 6, 'NIGHT').img())
    target = Path(ROOT)/'docs/art/v4/rooms_before_after.png'
    target.parent.mkdir(parents=True, exist_ok=True)
    pix.write(target, pix.scale(rows, 2))


if __name__ == '__main__':
    if sys.argv[1:2] == ['--compare']:
        comparison(sys.argv[2])
    else:
        write_all(sys.argv[1] if len(sys.argv) > 1 else OUT)
