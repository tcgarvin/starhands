"""Bucket of Bolts cutaway. Run python3 tools/art_src/v4/rooms.py [outdir].

Coordinates are in the full 216-wide painting throughout. The lamp wash is
applied as we paint each plane, before the next object occludes it.
"""
import json
import math
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3.canvas import Canvas, DARKER, WARMER, COOLER, ROOT  # noqa: E402
from v3.rooms import save_alpha  # noqa: E402

OUT = Path(ROOT) / 'game/art/rooms'
W = 216
# Swatches for small hand-pixelled parts, in order of material value.
INK = dict(zip('vndsihmupecatrbgGCBoEfFwWRPqQ', (
    'VOID NIGHT DUSK SLATE STEEL HAZE MIST '
    'UMBER PLUM ESPRESSO CHESTNUT SIENNA PEACH '
    'RUST COPPER BRASS GOLD CREAM BONE '
    'OXIDE ENAMEL SEAFOAM CELADON WINE CRIMSON RED ROSE GLASS FROST').split()))


def ink(c, x, y, rows):
    for j, row in enumerate(rows.split()):
        for i, k in enumerate(row):
            if k != '.':
                c.p(x+i, y+j, INK[k])


def bands(c, x, y, length, keys, vertical=False):
    c.bands(x, y, length, [INK[k] for k in keys], not vertical)


def path(c, pts, key, width=1):
    for a, b in zip(pts, pts[1:]):
        c.line(*a, *b, INK[key], width)


def wire(c, x, y, u, v, sag, keys='dvn'):
    for i in range(x, u+1):
        t = (i-x)/(u-x)
        h = round(y + (v-y)*t + 4*sag*t*(1-t))
        bands(c, i, h, 1, keys)


def shadow(c, x, y, rx, ry=2):
    c.ell(x, y, rx, ry, lambda i, j, col: DARKER[col])
    c.ell(x-1, y, rx*.82, ry*.55, lambda i, j, col: DARKER[col])


def pool(c, x, y, rx, ry, depth=1):
    """Warm navy through plum to copper, keeping the seams in both bands."""
    outer = {k: WARMER[k] for k in ('NIGHT', 'SLATE', 'MIST')}
    outer.update(DUSK='MAUVE', STEEL='SIENNA', HAZE='PEACH', PLUM='ESPRESSO',
                 MAUVE='CHESTNUT', ESPRESSO='CHESTNUT', CHESTNUT='SIENNA')
    hot = dict(PLUM='MAUVE', ESPRESSO='CHESTNUT', MAUVE='SIENNA',
               CHESTNUT='SIENNA', SIENNA='PEACH', PEACH='CREAM')
    for scale, table in ((1, outer), (.59, hot)):
        c.ell(x, y, rx*scale, ry*scale, lambda i, j, col: table.get(col))
    if depth > 1:
        c.ell(x, y, rx*.32, ry*.32, lambda i, j, col: hot.get(col))


def box(c, x, y, w, h, shades='vdsih', rad=2):
    """Cast case, top and left bevel, shaded return and a recessed joint."""
    line, low, face, edge, glint = (INK[k] for k in shades)
    c.rrect(x, y, w, h, rad, line)
    c.rrect(x+1, y+1, w-2, h-2, max(1, rad-1), low)
    c.rrect(x+1, y+1, w-3, h-3, max(1, rad-1), edge)
    c.rrect(x+2, y+2, w-4, h-4, max(1, rad-2), face)
    c.hl(x+rad+1, y+1, min(w-2*rad-2, 6), glint)
    c.vl(x+1, y+rad+1, min(h-2*rad-2, 3), glint)


def dial(c, x, y, r, face='d', rim='bgGr'):
    for i, k in enumerate('v'+rim):
        if i >= r:
            break
        c.ell(x+.5, y+.5, r-i, r-i, INK[k])
    inner = max(1, r-1-len(rim))
    c.ell(x+.5, y+.5, inner, inner, INK[face])


def panels(c, top, bottom, pitch=24, warm=False):
    """Tongue and groove hull liners with a rolled edge and centre spline."""
    for y in range(top, bottom, 16):
        for x in range(-16, W, pitch):
            c.r(x, y, pitch, 16, INK['p' if warm else 'd'])
            bands(c, x, y, pitch, 'ue' if warm else 'ns')
            bands(c, x, y, 16, 'vue' if warm else 'vns', True)
            c.hl(x+4, y+3, pitch-7, INK['u' if warm else 'n'])
            for dx in (4, pitch-4):
                ink(c, x+dx, y+12, 'e. .u' if warm else 's. .n')


def ceiling(c, h):
    for x in range(-36, 264, 20):
        end = round(108 + (x-108)*.76)
        c.line(x, 0, end, h, 'DUSK', 2)
        c.line(x, 0, end, h, 'SLATE')
    bands(c, 0, 0, W, 'vdisv')
    bands(c, 0, h-2, W, 'sdv')
    for x in range(0, W, 24):
        ink(c, x, 0, 'nddn vsis vhsd vssn .vv.')


def deck(c, y, end, vp, pitch=24, warm=False):
    """Plate edges projected from the centre line, with recessed fasteners."""
    span = end-y+1
    for j in range(span):
        k = min(3, j*4//span)
        seam = j in (0, span//3, span*2//3)
        base = ('uecc' if warm else 'ndss')[k]
        high = ('ecaa' if warm else 'dsii')[k]
        c.hl(0, y+j, W, INK[base if not seam else ('u' if warm else 'n')])
        for u in range(-W, 2*W, pitch):
            x = round(108 + (u-108)*(y+j-vp)/(end-vp))
            c.p(x, y+j, INK['p' if warm else 'v'])
            if not seam:
                c.p(x+1, y+j, INK[high])
                if j in (1, span//3+1, span*2//3+1):
                    c.hl(x+2, y+j, min(11, pitch//2), INK[high])
                if j in (span//3-1, span-2):
                    c.p(x+3, y+j, INK['e' if warm else 'd'])


def lip(c, y):
    bands(c, 0, y, W, 'hissvndnv')
    for x in range(2, W, 22):
        ink(c, x, y, 'dihi vsds vnsi vddd .nv. .dd. .ss. .dn.')
        c.hl(x+7, y+2, 10, 'DUSK')


def port(c, x, y, r):
    c.ell(x+1, y+2, r+1, r+1, 'VOID')
    for j, k in enumerate('ishdn'):
        c.ell(x, y, r-j, r-j, lambda u, v, old: INK[k] if u+v < x+y else INK['dsniv'[j]])
    for u in range(x-r, x+r):
        for v in range(y-r, y+r):
            dx, dy = u+.5-x, v+.5-y
            if math.hypot(dx, dy) <= r-5:
                # Crescent horizon, the station and its lit tramway.
                b = dy + .37*dx - .025*dx*dx
                k = 'vn'[dy > -3+dx*.55]
                if b >= 2:
                    k = 'Qqisd'[min(4, int(b-2))]
                if 4 <= b < 5 and u % 5 < 2:
                    k = 'G'
                c.p(u, v, INK[k])
    ink(c, x-4, y-5, '.s.. ihi. .s.. ...m')
    for a in range(8):
        t = (a+.5)*math.pi/4
        c.p(x+math.cos(t)*(r-2), y+math.sin(t)*(r-2), 'MIST' if 2 < a < 7 else 'STEEL')


def lamp(c, x, top, y, lit=True):
    bands(c, x-1, top, y-top-4, 'ivn', True)
    ink(c, x-3, top, 'visssdv .vdddv.')
    ink(c, x-7, y-8, '''
......isv......
.....vgbbv.....
....rGGggrr....
...rGCgggbbr...
..rGGggggbbbr..
.rGgggggbbbbrv.
uGggggggggbbbrv
veeeeeeeeeeeeuv
''')
    ink(c, x-5, y, '.gGCCBCCGg. ..gGCCCGg.. ....ggg....' if lit else
        '.siiiiiisd. ..siiiisd.. ....ddd....')


def ladder(c, top, end):
    for y in range(top+4, end, 7):
        bands(c, 191, y, 11, 'hisv')
    for x in (189, 200):
        bands(c, x, top, end-top, 'isdv', True)
        for y in range(top+2, end-3, 21):
            ink(c, x-1, y, 'viiiiv dhhisd vssddv')
        shadow(c, x+2, end, 4, 1.5)


def stool(c, x, y):
    shadow(c, x+2, y, 10)
    ink(c, x-7, y-17, '''
...uwwwwwwwu...
.uWRRPPPRRRWwu.
uWRRWWWWWWWWwwu
uWWWWwwwwwwwuuu
.ugggbbbbbbbru.
..vessssdddev..
.....vihsv.....
.....vhisv.....
.....vhisv.....
.....visdv.....
.....visdv.....
..vhimmhhhisd..
..vdddsisdddv..
.....visdv.....
....viiisdv....
..vihhhissddv..
.vissssssdddnv.
..vvvvvvvvvvv..
''')


def steam(c, x, y):
    ink(c, x, y, '...h.. ..h... ..m... ...h.h ...m.i ..h... .m..h. .h..m. ...h..')


def bowl(c, x, y):
    ink(c, x, y, '''
.........g.b
........G.b.
.BBBBBBGBgB.
BtGgCGGbrcbh
.hBBBBBBBBi.
..qfFFFFEo..
...hmmhhs...
....iiis....
''')


def mug(c, x, y):
    ink(c, x, y, 'BBBBB.. hrreehi hBmmh.i hmmhihi .hhis..')


# ----------------- Workshop. Keep the spinning area within the 50% wipe.
FX, FY = 110, 40


def impeller(c, phase):
    x, y = FX+.5, FY+.5
    c.ell(x, y, 10.8, 10.8, 'VOID')
    for b in range(4):
        theta = (b+phase/4)*math.pi/2
        def turn(i, j):
            return (x + i*math.cos(theta)-j*math.sin(theta),
                    y + j*math.cos(theta)+i*math.sin(theta))
        lit = math.sin(theta)+math.cos(theta) < 0
        c.poly([turn(*p) for p in [(1, -1), (8, -5), (10, -2), (10, 1), (7, 2), (2, 1)]],
               'HAZE' if lit else 'STEEL')
        c.poly([turn(*p) for p in [(2, 0), (8, -5), (10, -2), (6, -2)]],
               'MIST' if lit else 'HAZE')
    c.ring(x, y, 9.8, 11, 'NIGHT')
    c.ring(x, y, 6.7, 7.5, 'DUSK')
    for u, v in ((-7, -7), (7, -7), (-7, 7), (7, 7)):
        c.line(FX, FY, FX+u, FY+v, 'DUSK')
    dial(c, FX, FY, 4, 'i', 'rg')
    ink(c, FX-1, FY-1, 'hi. isd .dv')


def blower(c, phase):
    # Copper intake over a thinner, clamped return. Three collar straps.
    bands(c, 56, 48, 82, 'dissnv')
    for x in (68, 87, 130):
        bands(c, x, 47, 8, 'nhsdv', True)
    for x in (70, 78):
        colors = 'vbgGbruv' if x == 70 else 'vihiisdv'
        for j, k in enumerate(colors):
            c.vl(x+j, 8, 14, INK[k])
            c.clip = (x, 22, 94, 48)
            c.ring(94, 22, 23-(x-70)-j, 24-(x-70)-j, INK[k])
            c.clip = None
            c.hl(94, 45-j-(x-70), 9, INK[k])
        bands(c, x-1, 10, 10, 'vihsdv')
        bands(c, x-1, 21, 10, 'vsid')
    c.chamfer(94, 24, 37, 37, 6, 'VOID')
    box(c, 92, 22, 37, 37, 'vdsih', 7)
    for x in (96, 122):
        for y in (26, 52):
            ink(c, x, y, 'ihd hsn dnv')
    dial(c, FX, FY, 16, 'v', 'dnsib')
    impeller(c, phase)
    ink(c, 119, 54, 'vdddvdv vGGbviv')
    wire(c, 121, 56, 137, 40, 6, 'iv')
    # Thermostat and capillary line
    bands(c, 110, 11, 12, 'ibdv', True)
    dial(c, 111, 16, 7, 'm', 'rgi')
    c.line(111, 17, 113, 14, 'RUST')
    c.p(111, 17, 'VOID')


def breakers(c, lit):
    shadow(c, 173, 84, 22, 3)
    for x, keys in ((162, 'vhisddv'), (173, 'vgGbru')):
        bands(c, x, 8, 34, keys, True)
        for y in (13, 29):
            bands(c, x-1, y, 9, 'visdv')
    box(c, 155, 35, 34, 50, 'vdoEf', 5)
    bands(c, 158, 36, 26, 'Fff')
    box(c, 158, 37, 31, 46, 'voEfF', 4)
    box(c, 161, 41, 24, 23, 'vosEf', 2)
    # Analogue charge dial behind glass, separate cutouts for three breakers.
    ink(c, 163, 43, '''
.siiiiiiis..vdddddv.
hmmBBBBmmhi.viisidv.
mBiBBBBBiBm.vdddddv.
mBBBBBvBBBm.viiiidv.
hmBBBvBBBmivddddddv.
sihhvhhhiis.vsisidv.
.vvvvvvvvv..vvvvvvv.
''')
    for x in (163, 170, 177):
        ink(c, x, 50, 'vvvvvv vddddv vddddv vvvvvv vsissv vsddsv vdvvsv vdvvsv vdvvsv vddddv vvvvvv')
        ink(c, x+1, 51, 'ofFo EFFE' if lit else 'wRRw WRRW')
        ink(c, x+1, 57 if x == 170 else 54, 'hmmh siis dddn')
    for y in (44, 66):
        ink(c, 186, y, 'sv hi ms hi sd')
    # Chipped left jamb and the projecting brass pull at hand height (158,75).
    ink(c, 158, 65, 'Fd.. .iF. .EfF ..iE')
    box(c, 160, 67, 12, 13, 'vdsih')
    ink(c, 163, 69, 'vvvvvv vddsdv vdiidv vddidv vddidv vddsdv vddsdv vddsdv vvvvvv')
    ink(c, 156, 72, '.rrr....... rGGGb...... rGgbbGGGGgv rggbbbbbbrv rbbbrvvvvvv .rrrv......')
    ink(c, 175, 65, 'fffff.... FssE..s.. .sio..E.. .dih..... .dih..... .dii..... .dss..... .vss..... ..oo.....')
    for y in range(74, 80, 2):
        bands(c, 175, y, 9, 'of')
    for x in (161, 181):
        ink(c, x, 81, 'hissd dddnv vvvvv')
    # Flexible power lead curling over the cutaway, taped twice at the bend.
    pts = [(175, 82), (175, 87), (173, 90), (165, 94), (163, 98), (163, 104)]
    for width, key in ((5, 'v'), (4, 'r'), (3, 'b'), (1, 'G')):
        path(c, pts, key, width)
    bands(c, 174, 81, 7, 'vhisv')
    for x, y in ((171, 91), (168, 93)):
        c.line(x, y, x+2, y+3, 'SLATE', 2)
        c.line(x, y, x+2, y+3, 'MIST')


def bench(c):
    shadow(c, 106, 86, 32, 3)
    for x in (77, 128):
        bands(c, x, 73, 14, 'visddv', True)
        bands(c, x-1, 85, 8, 'isv')
    box(c, 83, 72, 39, 12, 'vedsi')
    for x in (86, 104):
        ink(c, x, 78, 'issssssssssssssv ssdiihhhhidsssdv ssddddddddssdsdv nnnnnnnnnnnnnnnv')
    c.poly([(76, 68), (133, 68), (136, 73), (73, 73)], 'SIENNA')
    bands(c, 74, 72, 62, 'tacue')
    bands(c, 78, 68, 54, 'at')
    for x in (74, 130):
        ink(c, x, 72, 'mhhhhis hisisi. idddds. dddddv.')
    # Take-out, one abandoned glove, and a ring spanner with the cart's red tape.
    steam(c, 79, 55)
    bowl(c, 77, 63)
    ink(c, 91, 66, '..g.g.gg .agagggg .abgbbb. cbgbbbr. .crrrr..')
    ink(c, 101, 67, '...........h.m. .hm......mhmmh. msihhWRWRhii... .ii..wwww......')
    # Blue cast vice. Separate sliding jaw, workpiece, lead screw and tommy bar.
    ink(c, 115, 61, '''
.hmmmh...hmmmh..
.dhhhs.ggihhhd..
.siiid.ggsiisd..
.vqhhqqggqqqsv..
..vqqqqqqqqsv...
...vsssqqqsv....
....viisssdv....
...vhqqqqqisv...
..visiiiiiisdv..
..vddvvvvvdddv..
''')
    ink(c, 123, 70, '...hs.. viihisv vhhhssv ..sisd. .ihhsd. ...is.. ...is.. ..ihhs. ...dd..')


def cart(c):
    # Open toolbox on casters. The empty wrench clips line up with the borrowed tool.
    shadow(c, 47, 89, 19, 3)
    for x in (33, 53):
        dial(c, x, 87, 4, 'i', 'ds')
    box(c, 31, 55, 26, 16, 'vuwWR', 3)
    box(c, 34, 57, 20, 12, 'vuwWR')
    ink(c, 37, 59, 'i...........i. hhh..h.h...hh. .i...i.i...i.. .i...v.v...i.. .W.........i.. .R........hhh. .w.........ii.')
    c.r(55, 69, 5, 16, 'UMBER')
    bands(c, 56, 69, 16, 'wwuv', True)
    box(c, 27, 68, 30, 18, 'vuwWR', 2)
    bands(c, 29, 68, 28, 'uhiidv')
    ink(c, 32, 65, '...i.........b..... .hmhi...h...gGg..ii smssihh..s.rGGgmhh. .ssddhhiiis.bbmhsd.')
    for y in (75, 80):
        bands(c, 30, y, 24, 'RWWu')
        ink(c, 37, y, 'uimmmmhhhu .vssssssv. ..uuuuuu..')
    ink(c, 48, 75, 'BBBh. BWhh. mhh..')
    ink(c, 58, 65, 'ihhhhi is..is is..is is..is is..is id..is ...vis ...vii ...vdd')
    # A spare coil hung off the side.
    for x in (58, 60):
        c.ring(x, 77, 4, 6, 'RUST', 8)
        c.ring(x, 77, 5, 6, 'BRASS', 8)
    bands(c, 55, 69, 8, 'dhs')


def workshop(lit=True, phase=0):
    c = Canvas(W, 104, 'NIGHT')
    panels(c, 10, 80)
    bands(c, 0, 61, W, 'isnv')
    bands(c, 0, 77, W, 'sdv')
    for x in (9, 58, 134, 202):
        bands(c, x, 9, 71, 'visisdnv', True)
        for y in (16, 55, 73):
            bands(c, x-1, y, 10, 'sidnv')
    ceiling(c, 10)
    deck(c, 80, 94, 30, 22)
    lip(c, 95)
    port(c, 39, 34, 19)
    wire(c, 3, 12, 68, 10, 6)
    wire(c, 115, 7, 172, 9, 14)
    wire(c, 122, 8, 199, 9, 10, 'isv')
    # Coat with one sleeve turned out and a brass peg.
    ink(c, 55, 24, '''
.......hiv.....
......vGgv.....
.....pbbbbp....
....pRwwwwRp...
...wRWWwwRRWw..
..wRWWRwRWwWWp.
.wRWwWwgwWwwWw.
pWWwwWwgwWwwWwp
pWWwpWwwwWWwWWp
wRwpwWwgwWWwWWp
wWwpWWwwwWWwwWp
wWwpWwwggWwwpwp
wWppWwrrrWWppwp
wW.pWWwgwWwp.bw
gb.pWWwgwWWp.gg
br.pWwwwwWWp.rr
...pWwwwwWWp...
...pwwpppwwp...
....pp...pp....
''')
    blower(c, phase)
    # Pencil sketch and a second folded work order pinned to the bulkhead.
    ink(c, 133, 48, '...mhhhhh ..maRRhhi .mhhmmhhi .hssshhhi .hmmmhssi .hssshmhi .hmmihhh. .hhiihh.. .hii.....')
    if lit:
        c.clip = (0, 10, W, 80)
        pool(c, 149, 32, 22, 25, 2)
        c.clip = (0, 80, W, 95)
        pool(c, 148, 88, 26, 6)
        pool(c, 40, 84, 16, 4)
        c.clip = None
    lamp(c, 148, 6, 25, lit)
    lamp(c, 43, 6, 14, lit)
    ladder(c, 0, 83)
    bench(c)
    cart(c)
    breakers(c, lit)
    if lit:
        bands(c, 158, 36, 8, 'Bm')
        c.vl(156, 41, 8, 'CELADON')
        c.hl(31, 55, 14, 'PEACH')
    else:
        # The red status lamps remain powered. Keep the cool glass and
        # stars outside the power circuit, and the cabinet's identity hue.
        dim = dict(DARKER)
        for k in 'BRASS COPPER GOLD CREAM PEACH SIENNA CHESTNUT BONE'.split():
            dim[k] = COOLER[DARKER[k]]
        dim.update(VOID='VOID', NIGHT='SOOT', GOLD='IRON', CREAM='PEWTER',
                   RED='WINE', CRIMSON='PLUM', ROSE='MAUVE', RUST='PLUM',
                   BRASS='GUNMETAL', COPPER='ASH', CELADON='ENAMEL')
        c.remap_fn(lambda x, y: math.hypot(x+.5-39, y+.5-34) > 14 and
                   not (51 <= y <= 52 and 164 <= x <= 181 and (x-164)%7 < 4), dim)
    return c


def foreground():
    c = Canvas(W, 104, None)
    for y in range(104):
        edge = 10 + round(18*max(0, 1-y/32)**2 + 7*max(0, (y-77)/26)**2)
        c.hl(0, y, edge, 'VOID')
        ink(c, edge-5, y, 'nvndd')
    for y in (28, 72):
        bands(c, 3, y, 10, 'dnvvn')
        ink(c, 9, y+1, 'dd dn')
    path(c, [(0, 71), (23, 84), (23, 104)], 'v', 4)
    path(c, [(0, 71), (23, 84), (23, 104)], 'd')
    bands(c, 18, 95, 12, 'dnnvvvvvv')
    return c


def fan_anim():
    strip = Canvas(92, 23)
    x, y = FX-11, FY-11
    for n in range(4):
        c = workshop(phase=n)
        for j in range(23):
            strip.a[j][23*n:23*n+23] = c.a[y+j][x:x+23]
    # The motion sidecar (game/ui/motion.gd): the fan turns while the room has power.
    return strip, dict(texture='res://art/rooms/workshop_anim.png', props=[
        dict(id='fan', at=[x, y], size=[23, 23], frames=4, ms=115, when=dict(powered=True))])


def herbs(c, x, y):
    ink(c, x, y, '''
....g.....g.....
....b.....b.....
...g.......g....
...b.......b....
..g...Ff....g...
..b.FfEf.Ff.b...
..fFEoEofEfFff..
.ffEfEofEfEEfFf.
fEoEoggggoEofEof
E.EoGgbbbroEoo.E
o.f.rbbbbr.E.f.o
.fE..rbbr..f.E.f
E.o...rrr..E.o.E
o.Ff.......o..f.
...E......f...E.
...o......E...o.
..f.......o.....
..E.............
''')


def kettle(c, x, y):
    ink(c, x, y, '''
.....viiiiiv....
....vh.....iv...
....is..gg.si...
....si.hmmhis...
..v.hmBBBBmmiv..
.Bmvhmmmmmhhisv.
..hhmBmmhhhissv.
...hmBmmhhhisdv.
....hmhhhiissdv.
....siissssddv..
.....vddddddv...
''')


def upper_deck():
    c = Canvas(W, 56, 'NIGHT')
    panels(c, 6, 38)
    ceiling(c, 7)
    deck(c, 38, 47, -12, 19)
    lip(c, 48)
    pool(c, 116, 24, 27, 18)
    pool(c, 116, 42, 24, 4)
    # Twin berths. An unmade lower bunk, a photograph and a tucked-in blue quilt.
    shadow(c, 50, 39, 34)
    box(c, 16, 5, 63, 35, 'vdsiq', 10)
    c.rrect(19, 8, 57, 29, 8, 'NIGHT')
    for i, y in enumerate((9, 23)):
        c.rrect(22, y, 50, 10, 4, 'VOID')
        c.ell(30, y+4, 7, 5, 'PLUM')
        c.ell(30, y+3, 4, 3, 'MAUVE')
        ink(c, 28, y, 'rgggr .BCg.')
        bands(c, 22, y+8, 51, 'mhisdv')
        ink(c, 24+i*2, y+5, '..BBBBmh. .BBBmBmmh hmmmmmhhhi ihhhhiisss')
        ink(c, 34, y+4, ('''
.......Qqq....QQqqq..........
...QqqqqQQqqqqqqqqQqqq.......
.QqqqqssqqqqqsqqqqqqqQQqq....
qqqsssssqqqqssssssqqqqqqqqqqq
qssssddsssssssssdssssssssssss
ssdddddddddddddddddddddsssssd
''' if not i else '''
.........WRRRRW..........WRW.
........WRWWWWWRW....WRRRWWWW
...RRWWWRWWwwwWWRRRWWWRWWWwww
.RRWWWWRWWwwwwwWWWWWWWWwwwwww
WWWWwwWRWWwwpppwwwpppwwwwwwpp
wwwwppWRWWwwppppppppppppppppp
......RWwwwwp................
......WWwwwwp................
......Wwwwwwp................
.......wwwwpp................
.......pgppg.................
'''))
        for k in range(3+i):
            x = 72-k*4-i*2
            bands(c, x-4, y+1, 10+(k%2), 'pwaW', True)
            c.p(x-2, y+11, 'WINE')
        bands(c, 53, y, 21, 'gb')
    ink(c, 39, 10, 'iiihi hmBhi hgsBi ihhii')
    ink(c, 40, 35, 'WWwwpp. Wwwwpp. wwpppp. wppppp. gggggg. bbbbbb.')
    # Reading nook and string of clipped photos.
    wire(c, 73, 6, 107, 7, 6, 'iv')
    for x, y in ((81, 11), (89, 13), (98, 12)):
        ink(c, x, y, '..g... hmmmmh hssqqh hqqiih hiissh mmmmmm')
    port(c, 165, 20, 14)
    # Fitted galley with a warm hob, tap, drainboard and a partly open drawer.
    shadow(c, 117, 39, 33)
    box(c, 87, 26, 60, 14, 'voEfF')
    for x in (90, 109, 128):
        box(c, x, 30, 17, 8, 'voEfF')
        ink(c, x+5, 32, 'viiiii. .hmmhs. .vooov.')
    bands(c, 86, 26, 61, 'mhhisv')
    bands(c, 91, 27, 12, 'sd')
    ink(c, 94, 21, '.hmmhi. hi...s. is..... is..... hhhi... issi...')
    bands(c, 106, 27, 18, 'gCGb')
    ink(c, 103, 31, 'vhv vsv vGv vvv')
    bands(c, 145, 20, 18, 'sdv', True)
    bands(c, 142, 20, 5, 'ihs')
    kettle(c, 106, 16)
    steam(c, 104, 10)
    mug(c, 126, 23)
    mug(c, 134, 23)
    bands(c, 110, 31, 15, 'ishF')
    ink(c, 115, 33, 'ummmmmmu .vvvvvv.')
    herbs(c, 131, 5)
    lamp(c, 119, 4, 13)
    ladder(c, 6, 56)
    # A slouchy kit bag and one stray sock at the end of the berth.
    shadow(c, 79, 43, 9)
    ink(c, 71, 32, '''
.....uiiiu.....
....ee...ee....
..ubgbbbbbrru..
.ubbbebbbbecru.
ubbbcgbbbbgccru
ecccceccccecccu
ecccreccccerrru
errrrecrrreerru
.eeegeeeeeggeu.
..uuuuuuuuuuu..
''')
    ink(c, 60, 40, 'hmm.. .hm.. .hhmm .iihi')
    return c


def hull_top():
    c = Canvas(W, 16)
    for x in range(W):
        y = 3+round(10*((x-108)/108)**2)
        bands(c, x, y, 1, 'mhissddsnddnd' if x < 100 else 'hissddnsnddnd')
        if (x-7)%21 < 3:
            bands(c, x, y+1, 14-y, 'nsi'[(x-7)%21], True)
        elif (x-7)%21 in (5, 18):
            c.p(x, y+3, 'HAZE')
    bands(c, 0, 14, W, 'nv')
    ink(c, 49, 1, 'm....i... hm..h... .hiis..h ..issiis ...dsdd. ....is..')
    ink(c, 134, 0, '..wRw.. .wRPRw. ..www.. .ihhsi. vsddsdv')
    for x in (79, 154):
        box(c, x, 6, 25, 7)
        for i in range(6):
            bands(c, x+4+i*3, 8, 3, 'ni', True)
    for x, y in [(3, 7), (29, 2), (35, 6), (64, 1), (182, 4), (201, 3), (211, 8)]:
        c.p(x, y, 'HAZE')
    return c


def write_all(out):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    workshop().save(out/'workshop_lit.png')
    workshop(False).save(out/'workshop_dark.png')
    save_alpha(foreground(), out/'workshop_fg.png')
    strip, meta = fan_anim()
    strip.save(out/'workshop_anim.png')
    motion = Path(out).parent/'motion'
    motion.mkdir(exist_ok=True)
    (motion/'workshop.json').write_text(json.dumps(meta, indent=1) + '\n')
    upper_deck().save(out/'upper_deck.png')
    hull_top().save(out/'hull_top.png')


if __name__ == '__main__':
    write_all(sys.argv[1] if len(sys.argv) > 1 else OUT)
