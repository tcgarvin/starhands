"""Bramblewick, the Orchard. Bake the rooms and the two NAV source grids."""
import json
import math
from pathlib import Path
from random import Random
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3.canvas import Canvas, ROOT
from v4.venues import letters, OUT

K = dict(zip('vxgmolfechtpuaidsPBGOCAkITSQyFrbREHN',
             ('VOID SOOT BOG MOSS OLIVE LICHEN FERN ESPRESSO COCOA BRONZE TAWNY '
              'PLUM MAUVE ORCHID LILAC DUNE SAND PARCHMENT BONE GOLD ORANGE CREAM '
              'LIME GUNMETAL IRON PEWTER GLASS FROST OXIDE SEAFOAM RUST COPPER BRASS '
              'ENAMEL CELADON WINE').split()))
WOOD = 'vxeecccchht'
IVY = 'vxggmmmooll'
FAR = 'vxggggmm'
BARK = 'vxeecccmmool'
WICK = 'vgmooolP'


class Tree(Canvas):
    def mark(self, x, y, rows, flip=False, tint=None):
        for j, row in enumerate(rows.split()):
            for i, k in enumerate(row[::-1] if flip else row):
                if k != '.':
                    self.p(x+i, y+j, K[tint.get(k, k) if tint else k])

    def bar(self, x, y, n, keys, upright=False):
        self.bands(x, y, n, [K[k] for k in keys], not upright)

    def path(self, key, pts, w=1):
        for a, b in zip(pts, pts[1:]):
            self.line(*a, *b, K[key], w)

    def shade(self, x, y, rx, ry, change):
        table = {K[a]: K[b] for a, b in change.items()}
        self.ell(x, y, rx, ry, lambda i, j, k: table.get(k))

    def contact(self, x, y, r):
        self.ell(x+2, y, r+2, 2, K['g'])
        self.ell(x, y, r, 1, K['x'])

    def limb(self, pts, ramp=WOOD):
        """Draw through (x,y,radius) knuckles. Follow the taper with cambium
        streaks. Keep the lit fluting on the upper left through a fork."""
        skin = {}
        length = 0
        for (x, y, r), (u, v, s) in zip(pts, pts[1:]):
            dx, dy = u-x, v-y
            span = math.hypot(dx, dy)
            reach = math.ceil(max(r, s))
            for j in range(max(0, min(y, v)-reach), min(self.h, max(y, v)+reach+1)):
                for i in range(max(0, min(x, u)-reach), min(self.w, max(x, u)+reach+1)):
                    t = min(1, max(0, ((i-x)*dx + (j-y)*dy)/span**2))
                    a, b, rad = i-x-t*dx, j-y-t*dy, r+(s-r)*t
                    d = math.hypot(a, b)
                    if d > rad or d/rad >= skin.get((i, j), (2,))[0]:
                        continue
                    skin[i, j] = (d/rad, a, b, rad, length+span*t, (b*dx-a*dy)/span)
            length += span
        for (i, j), (d, a, b, rad, z, grain) in skin.items():
            light = .46 - (.39*a + .54*b)/rad + .19*(1-d)
            if rad > 5:
                wave = grain + math.sin(z*.115+grain*.25)*.74 + .5*math.sin(z*.26)
                ridge = math.sin(wave*1.07) + .5*math.sin(wave*2.42-z*.09)
                light += .089*ridge
                if ridge < -1:
                    light -= .17
            if rad > 1.5 and d*rad > rad-.84:
                light = .02 if light < .8 else .64
            k = ramp[min(len(ramp)-1, max(0, int(light*len(ramp))))]
            self.p(i, j, K[k])

    def fissures(self):
        """Short transverse cracks cross the grain of the thick bark.
        Break at the first change of colour, like lichen on one ridge."""
        shade = {K[a]: K[b] for a, b in zip('vxgmoechl', 'xgffmpdso')}
        seen = set()
        for y in range(212):
            for x in range(self.w):
                col = self.get(x, y)
                if (x, y) in seen or col not in shade:
                    continue
                todo, patch = [(x, y)], []
                while todo:
                    i, j = todo.pop()
                    if (i, j) in seen or self.get(i, j) != col:
                        continue
                    patch.append((i, j))
                    seen.add((i, j))
                    todo.extend(((i-1, j), (i+1, j), (i, j-1), (i, j+1)))
                if len(patch) < 79:
                    continue
                sx = max(i for i, j in patch) - min(i for i, j in patch)
                sy = max(j for i, j in patch) - y
                def layer(p):
                    i, j = p
                    return (i+j//4 if sx > sy else j-i//4)
                patch.sort(key=layer)
                n = len(patch)//52+1
                cuts = {layer(patch[k*len(patch)//n]) for k in range(1, n)}
                for i, j in patch:
                    if layer((i, j)) in cuts:
                        self.p(i, j, shade[col])

    def rope(self, a, b, bright=True):
        x, y = a
        u, v = b
        n = max(abs(x-u), abs(y-v), 1)
        for j in range(n+1):
            i, h = x+round((u-x)*j/n), y+round((v-y)*j/n)
            self.p(i+1, h+1, K['x'])
            self.p(i, h, K[('Pst' if bright else 'sdc')[j % 3]])

    def tie(self, x, y):
        self.mark(x-3, y-2, '.sPttc. etssPtc .ctPsc. sPPssPe ..ceec.')

    def spray(self, x, y, facing=1, lit=True):
        self.mark(x-(8 if facing < 0 else 0), y-6, """
            ...ml...o
            ...olm.oo
            ....omol.
            ....gm..m
            ..mogmolo
            .oomggmm.
            .gm...g..""", facing < 0, None if lit else dict(l='o', o='m', m='g', g='x'))

    def leaves(self, x, y, w, h, sun=1):
        """Lapped leaves, with a broken fringe on the lower edge."""
        rng = Random(33*x+y)
        for j in range(h, -h-1, -4):
            span = round(w*math.sqrt(1-(j/(h+1))**2))
            for i in range(-span, span+1, 5):
                tint = min(3, max(0, sun + rng.choice([-1, 0, 0, 1]) - round(j/h)))
                shade = ('xxgg', 'xggm', 'gmmo', 'gmol')[tint]
                self.mark(x+i-3, y+j+rng.randint(-2, 1),
                          '..looom .oommmg ommmmgg mmmgg.. ggg....',
                          rng.choice([0, 1]), dict(zip('gmol', shade)))

    def burl(self, x, y, n=1):
        for j, k in enumerate('echcex'):
            self.ell(x, y+j//3, (6-j)*n, (9-j*1.55)*n, K[k])
        self.mark(x-3, y-5, '.htth ht... h....')

    def lamp(self, x, top, y):
        self.rope((x, top), (x, y), False)
        for r in (14, 8):
            self.shade(x, y+7, r, r*1.2, dict(g='e', x='p', p='e', e='c', c='h', m='d', d='s', o='t'))
        self.mark(x-5, y-2, """
            ....mg..... ...mloog... ..olooomg.. .golmGomm..
            .choGCOhc.. .hOGCBCGo. .tOGCBBCOc. .hOGCBCGOc.
            .chGCCCohc. ..cOGGOhc.. ...cmohc... ....goe.... .....h.....""")

    def fruit(self, x, y, big=False, flip=False):
        if big:
            self.mark(x-6, y-6, """
                .....c..om... .....h.looog. ....ommmgg... ..paaumaaap..
                .paBiiiiaaap. paiiiiaaaaaup paiiaaauaaaup paiaaaauaauup
                paaaaaauaauup .uaaaauuauup. .puaauuuuaup. ..puuuuaaup..
                ...ppuuupp... .....ppp.....""", flip)
        else:
            self.mark(x-3, y-4, '...c.om ..mool. .piaup. piBaaap piaaaup pauuuup .puuup. ..ppp..', flip)


def gallery(c, x, y, w, light):
    """A loft glazed between two burls. y is the gallery tread."""
    c.limb([(x-4, y-3, 3), (x+w//2, y+4, 5), (x+w+5, y-5, 4)], 'vxgeeccm')
    c.rrect(x, y-21, w, 21, 9, K['x'])
    for i in range(x+4, x+w-6, 7):
        v = y-17 + round(4*((i-x-w/2)/(w/2))**2)
        c.bar(i, v, y-v, 'ceggme', True)
        if (i//7+light) % 4 in (0, 1):
            c.bar(i+1, v+1, 3, 'htPthc' if light else 'gmmmgg')
            c.bar(i+1, v+8, 3, 'cthc' if light else 'gmmg')
    for i in range(x+1, x+w, 5):
        c.bar(i, y-6, 7, 'cx', True)
    c.bar(x, y-6, w, 'mcx')
    c.bar(x-2, y, w+4, 'scex')
    c.leaves(x+w//2, y-20, w//2, 5, 0)


def hollow(seed):
    """The very back is all in green penumbra. A gap above the membrane
    projects a fan of interrupted shafts across two layers of root streets."""
    c = Tree(216, 264, 'BOG')
    rng = Random(seed)
    for i in range(36):
        x = rng.randint(0, 216)
        c.limb([(x, 215, 8), (x-12, 130, 5), (x+20, 72, 6), (x+15, -5, 2)], 'xxgggm')
    for j in range(44):
        c.leaves(rng.randrange(216), rng.randrange(190), rng.randint(6, 24), 6, 0)
    if seed == 1:
        gallery(c, 68, 112, 76, 1)
        gallery(c, 140, 59, 58, 0)
        gallery(c, 4, 150, 42, 0)
    else:
        gallery(c, 5, 96, 58, 1)
        gallery(c, 130, 157, 66, 0)
        gallery(c, 65, 66, 46, 0)
    for x, y in [(5, 207), (153, 227), (26, 244)]:
        c.limb([(x, y, 13), (x+27, y-42, 6), (x+29, y-71, 9), (x+54, y-119, 3)], 'vxxgggmm')
        c.limb([(x+31, y-65, 6), (x+9, y-86, 4), (x-4, y-112, 2)], FAR)
    for x, w, h in [(5, 12, 125), (38, 23, 180), (67, 6, 148), (78, 3, 135), (100, 17, 96)]:
        for j in range(h):
            for i in range(x+j//2, x+j//2+w+j//14):
                k = c.get(i, j)
                if k and (j < h-25 or rng.random() > .58):
                    c.p(i, j, {'SOOT':'BOG', 'VOID':'PLUM', 'BOG':'MOSS', 'MOSS':'OLIVE',
                               'COCOA':'BRONZE', 'ESPRESSO':'COCOA'}.get(k))
    for j in range(90):
        x, y = rng.randrange(215), rng.randrange(185)
        if 0 < x-y//2 < 115:
            c.hl(x, y, rng.choice([1, 1, 2]), K[rng.choice('olP')])
    return c


def crown(c, offset):
    c.limb([(-8, 56, 22), (38, 34, 14), (69, 32, 11), (109, -10, 7)], BARK)
    c.limb([(43, 32, 9), (80, 19, 5), (106, 26, 3), (123, 23, 1)], IVY)
    c.limb([(225, 80, 26), (179, 32, 19), (159, -12, 11)], BARK)
    c.limb([(186, 42, 10), (141, 31, 6), (119, 1, 2)], WOOD)
    # One little gap in the waxed membrane.
    c.ell(80, 20, 25, 15, K['m'])
    c.ell(80, 20, 20, 13, K['o'])
    c.ell(80, 20, 16, 10, K['l'])
    c.path('P', [(67, 23), (84, 22), (96, 15)], 2)
    c.path('m', [(79, 29), (77, 20), (62, 15)], 2)
    c.path('m', [(77, 20), (88, 10)], 2)
    for i, x in enumerate(range(-4, 233, 24)):
        c.leaves(x, (i*17+offset)%25-4 if i != 4 else -5, 23, 15, 1)
        if i % 3:
            y = 40+(i*23+offset)%31
            c.path('m', [(x, 24), (x-3, y-8), (x, y)])
            for j in range(y, 33, -7):
                c.spray(x-2, j, 1 if j % 2 else -1, j % 3 == 0)


def dapple(c, spots):
    # Inner spots share the rake of the breaks in the roof.
    for x, y, size in spots:
        rng = Random(x+31*y)
        for j in range(size):
            i = x+rng.randint(-size*2, size*2)
            v = y+rng.randint(-size, size)
            r = rng.randint(2, 6)
            for k in range(2):
                c.shade(i+k, v, r-2*k, 1+(r>3), dict(
                    x='g', g='m', m='o', o='l', l='P', p='u', e='c', c='h', h='t',
                    d='s', s='P', t='P', P='B', u='a', a='i'))


def floor(c, spots):
    # A root planed flat, still showing the grain and the annual rings.
    rng = Random(94)
    c.r(0, 210, 216, 30, K['g'])
    for j in range(211, 235):
        for i in range(216):
            f = math.sin(.07*i+.13*j) + math.sin(i*.19)*.4
            n = int((j+.8*f)*1.3)%7
            c.p(i, j, K[('gecddcg' if j < 218 else 'gmmddsm')[n]])
    for x in range(-30, 245, 22):
        c.path('g', [(x, 211), (x+(x-112)//11, 222), (x+(x-112)//6, 234)])
    for i in range(125):
        c.hl(rng.randrange(216), rng.randrange(212, 235), rng.randint(1, 7), K[rng.choice('mgcs')])
    for x, y in [(87, 226), (136, 217), (10, 223), (189, 231)]:
        for j, k in enumerate('gmcdg'):
            c.ell(x, y, 10-2*j, 3.5-.65*j, K[k])
    c.bar(0, 234, 216, 'thcegx')
    for x in range(-5, 220, 13):
        c.mark(x, 234, 'sc..t. ec.hh. .eee.. .gggm. .x..g.')
    dapple(c, spots)


def band(c):
    c.r(0, 240, 216, 24, K['m'])
    c.bar(0, 240, 216, 'hg')


def ladder(c, x, y, lean, h):
    c.contact(x+8, y, 12)
    for i in (0, 15):
        c.limb([(x+i, y, 2), (x+i+lean//2-1, y-h//2, 2),
                (x+i+lean, y-h, 2)], 'xecchtP')
        c.path('h', [(x+i+lean-1, y-h+7), (x+i+lean-4, y-h+3)], 2)
    for j in range(6, h, 9):
        u = x+round(j/h*lean)-1
        c.path('e', [(u-1, y-j), (u+17, y-j-1)], 3)
        c.path('t', [(u, y-j), (u+16, y-j-1)])
        for i in (0, 15):
            c.mark(u+i-1, y-j-i//15-1, 'sct. cPcs .scP .esc')


def hammock(c, x, y, width, rise, depth, loaded):
    # The two selvages sag differently, leaving a crescent of woven cloth.
    for i in range(width+1):
        t = i/width
        bow = 4*t*(1-t)
        top = round(y+t*rise+bow*depth)
        h = round((20 if loaded else 13)*bow**1.5)
        if i < width//7 or i > width-width//7:
            h = 1
        for j in range(h+1):
            cloth = 'xBPttPsPstssddcex' if loaded else 'xPsoomolommmggex'
            k = cloth[round((len(cloth)-1)*j/max(1, h))]
            if j in (0, 1, h) and h < 3:
                k = 'Pts'[i%3]
            if 2 < j < h-2:
                if (i+j//2)%12 in (0, 1, 4):
                    k = 'a' if loaded and j < 10 else 'u' if loaded else 's'
                elif (i-j)%5 == 0 and j%2 == 0:
                    k = 's' if loaded else 'g'
            c.p(x+i, top+j, K[k])
        if h > 10 and i % 5 == 0:
            c.mark(x+i, top+h, 'sc .t .s .e')
    for i, j in [(x, y), (x+width, y+rise)]:
        c.tie(i, j)
    if not loaded:
        return
    # Rolled pillow, plum patchwork hanging over the near side and one
    # empty boot on its lace.
    c.mark(x+22, y+17, """
        ....ppppppp..... ..pPPPPPtttpp... .pPBBPPPPPttsp..
        pPPPPPPPtPttssp. pststtttttsssdpp .cdsssssssdddep.""")
    for i in range(30):
        u = 3*math.sin(i*.42)+math.sin(i*.77)
        v = round(24+abs(i-15)*.12-2*math.sin(i*.1)+u*.25)
        n = round(25+math.sin(i*.53)*1.5-(i/8-2)**2*2)
        for j in range(n):
            k = 'puaai'[min(4, max(0, int(2.6+u*.4-j*.058)))]
            if j < 2:
                k = 'i' if j else 'u'
            if j in (7, n-6, n-4) or abs((i%8)-4)+abs(j-12) == 3:
                k = 'P' if u > 0 else 'a'
            c.p(x+33+i, y+v+j, K[k])
        if i % 3 == 1:
            c.vl(x+33+i, y+v+n, 3, K['a'])
    c.path('s', [(x+70, y+34), (x+72, y+42), (x+72, y+46)])
    c.mark(x+68, y+41, """
        ..xxxxxxxx. ..xPttthhx. ..xhcchcx.. ...xcchcx.. ...xhtccx..
        ...xcthcx.. ...xcchhcx. ...xhhthccxx ..xecchhttthx
        ..xeccchhhhcx ..xxeeeeecccx ..xsxxxxxxxex ...xxxxxxxxx.""")


def cask(c, x, y):
    c.contact(x+15, y+35, 19)
    for j in range(31):
        n = round(((j-15)/9)**2)
        for i in range(n, 30-n):
            k = 'xecchthhchhcccex'[round((i-n)/(29-n*2)*15)]
            if (i-n//2) % 5 == 3:
                k = 'c' if i < 14 else 'e'
            if j in (4, 5, 6, 22, 23, 24):
                k = ('xITPPssIkx' if j in (4, 22) else 'xkIITTkkgx')[i//3]
            c.p(x+i, y+j, K[k])
    for j, k in enumerate('xhtdc'):
        c.ell(x+15, y, 14-j, 4-j*.75, K[k])
    c.mark(x+10, y+10, """
        ...eeee... ..ettthe.. .ehtPthce. .echhhhce. .eccthcce.
        ..eethce.. ...xthhthe ...xcttPho ....xeeeho ........he""")
    c.limb([(x-6, y+36, 5), (x+4, y+29, 5), (x+25, y+32, 4), (x+34, y+25, 2)])
    c.limb([(x+22, y+32, 4), (x+30, y+36, 2)])
    c.mark(x+17, y+24, '...P... xxxxxxx xPssscx xPtsscx xssddcx .xcccx.')


def bowl(c, x, y):
    for i, j in [(-4, -5), (4, -6), (0, -10), (0, -4)]:
        c.fruit(x+i, y+j)
    c.mark(x-9, y-3, """
        xtPPPPtttthhhhthcx .ctttthhhhhhhhhcx. ..chhhhhhhhcccex..
        ...echhhcccccex... ....xeeccceeex.... ......xxxxxx......""")


def swing():
    c = hollow(1)
    # Wide split on the left, a high cleft for the second bed.
    c.limb([(-9, 220, 27), (25, 164, 20), (33, 96, 19), (22, 55, 14), (4, -8, 10)], BARK)
    c.limb([(29, 139, 16), (60, 109, 12), (64, 83, 9), (50, 53, 4), (55, 37, 1)])
    c.limb([(61, 98, 8), (80, 62, 4), (99, 53, 1)], IVY)
    c.burl(34, 102)
    c.limb([(109, 70, 1), (120, 64, 5), (130, 53, 9), (133, 22, 12), (172, -10, 21)], BARK)
    c.limb([(126, 51, 6), (108, 29, 4), (117, 14, 1)])
    c.limb([(228, 223, 37), (190, 170, 23), (194, 115, 15), (166, 46, 15), (183, 0, 8)])
    c.limb([(217, 206, 10), (198, 172, 20), (155, 122, 12), (144, 107, 13), (150, 77, 6), (143, 54, 2)], BARK)
    c.limb([(147, 117, 9), (128, 99, 5), (123, 85, 1)])
    c.limb([(170, 67, 8), (197, 48, 7), (224, 45, 3)], IVY)
    c.burl(151, 115)
    for x, y, w in [(44, 57, 25), (127, 50, 17), (31, 131, 21), (198, 96, 18), (161, 137, 13)]:
        c.leaves(x, y, w, 7)
    gallery(c, 76, 201, 58, 1)
    crown(c, 12)
    hammock(c, 23, 51, 102, -2, 23, False)
    c.lamp(96, 29, 101)
    c.lamp(172, 61, 94)
    floor(c, [(70, 218, 9), (119, 225, 13), (152, 219, 5), (42, 228, 4)])
    c.limb([(-7, 226, 17), (44, 202, 11), (51, 178, 12), (47, 134, 8), (69, 106, 5), (66, 91, 2)], BARK)
    c.limb([(48, 148, 9), (30, 128, 6), (25, 108, 3), (14, 92, 1)])
    c.limb([(218, 227, 18), (171, 189, 12), (158, 155, 9), (153, 127, 8), (161, 99, 4)])
    c.limb([(155, 144, 7), (132, 126, 4), (127, 112, 2)], IVY)
    c.fissures()
    ladder(c, 8, 218, 18, 132)
    dapple(c, [(53, 138, 8), (157, 146, 9), (129, 54, 6), (178, 194, 7)])
    # Cups grow on the finger roots at the keg.
    c.limb([(50, 176, 4), (65, 169, 3), (89, 170, 1)])
    for x in (61, 72, 83):
        c.path('h', [(x, 169), (x+2, 164)])
        c.mark(x-3, 169, '.ccch... .h..h... xstttcx. xPsstcxh xtssdcxh xssddcxc .xcccx..')
    cask(c, 35, 181)
    c.lamp(39, 136, 158)
    hammock(c, 53, 122, 99, 2, 26, True)
    # An empty rope swing kicked away from the vertical.
    for x in (191, 207):
        c.rope((x, 57), (x-17, 178))
        c.tie(x-17, 177)
    c.path('x', [(170, 179), (195, 176)], 4)
    c.path('h', [(170, 179), (195, 176)], 3)
    c.path('P', [(170, 179), (195, 176)])
    c.limb([(211, 222, 13), (169, 212, 8), (155, 200, 4), (136, 198, 2)], BARK)
    c.limb([(175, 215, 7), (149, 219, 4), (137, 215, 1)])
    bowl(c, 157, 198)
    # A pair of slippers and a tiny wheeled duck on a pull cord.
    c.contact(82, 216, 7)
    c.mark(76, 211, '..ppp..ppp.. .paaupaiiap. puiiaupuaaup .puuup.pppp.')
    c.contact(132, 230, 7)
    c.path('s', [(137, 228), (144, 227), (149, 230), (152, 227)])
    c.mark(125, 220, """
        ......hhh... .....htBth.. .....htxtttt .....httth..
        h...httth... hhtttttth... .hhtththh... ..cchhhc....
        ..xPx.xPx... ..xxx.xxx...""")
    for x, y in [(54, 116), (142, 131), (30, 197), (187, 215), (65, 175), (128, 99)]:
        c.spray(x, y)
    band(c)
    return c


def pulley(c, x, y):
    c.tie(x, y-7)
    for n, k in enumerate('xthcet'):
        c.ell(x, y, 6-n, 6-n, K[k])
    c.mark(x-2, y-8, 'sPsc. .httc .cthc .ethc .ehhc .ecce .thhc .hPIc .hIke .cec.')


def hamper(c, x, y, r, full, hook=None):
    """Rim at y. Alternate willow rods bend behind the uprights."""
    if hook:
        c.rope(hook, (x-r+1, y))
        c.rope(hook, (x+r-1, y))
        c.tie(*hook)
    else:
        c.contact(x, y+r+1, r)
    c.ell(x, y, r, 5, K['s'])
    c.ell(x, y, r-2, 4, K['e'])
    if full:
        if r >= 19:
            for i, j in [(-10, -8), (0, -13), (10, -7), (-1, -3), (-14, -2), (13, -1)]:
                c.fruit(x+i, y+j, True, i > 4)
            c.spray(x-6, y-11, -1)
        else:
            for i in range(-r+4, r-1, 6):
                c.fruit(x+i, y-3-3*(i%4 == 0))
            c.fruit(x+1, y-8)
    for j in range(r+1):
        w = r-round((j/r)**2*r*.3)
        for i in range(-w, w+1):
            h = round(3*(1-(i/w)**2))
            front = (round(i*r/w)+j//3*3)%6
            key = ('htPtsc', 'tPPtsc', 'sstdcd')[j%3][front]
            if j <= 2:
                key = ('x', 'PBPt'[i%4], 'tsth'[i%4])[j]
            if i > w//3 or j > r-4:
                key = dict(P='t', t='s', h='c', s='d', c='e', B='P').get(key, key)
            if abs(i) == w or j == r:
                key = 'x'
            c.p(x+i, y+j+h, K[key])
    for i in (-r+2, r-2):
        c.tie(x+i, y+1)
    if hook and r > 16:
        c.rope(hook, (x+8, y+4))
        c.mark(x+5, y+2, '..cPc. .cttc. xPPPPx xBtPPx xPcctx xPtttx .xssx. ..xx..')


def net(c, x, y, top):
    c.rope((x, top), (x, y-27))
    for i, j, r in [(0, 9, 8), (0, 1, 12), (0, -6, 9), (0, -12, 6)]:
        c.ell(x+i, y+j, r, 9, K['p'])
    for i, j in [(0, -13), (-4, -5), (5, -6), (1, 3), (-6, 6), (2, 11)]:
        c.fruit(x+i, y+j, True)
    for j in range(-26, 20):
        r = round(13*(1-(abs(j+1)/26)**1.6))
        for i in range(-r, r+1):
            if (i+j)%8 == 0 or (i-j)%8 == 0 or abs(i) == r:
                c.p(x+i, y+j, K['s' if i > 3 or j > 7 else 'P'])
    c.tie(x, y-26)
    c.tie(x, y+19)


def spring(c, x, y):
    c.rope((x, 93), (x, y))
    c.mark(x-3, y-4, '..sP... .sxxP.. .I..T.. .sTTI.. ..Ik... ..Ik...')
    c.chamfer(x-6, y, 13, 29, 3, K['x'])
    c.bar(x-5, y+2, 24, 'ITIkxxkgsIk', True)
    for j in range(5, 24, 3):
        c.mark(x-2, y+j, '..ITP.. TTI..c. Ik...s.')
    c.bar(x-4, y+15, 9, 'eOhe')
    c.mark(x-3, y+26, 'kITTIk. ..kkI.. ..IIk.. ..TI.k. ..TIkI. ...TT..')
    for i in (-13, 13):
        c.rope((x, y+31), (x+i, y+49))
    c.ell(x, y+49, 15, 4, K['x'])
    c.ell(x, y+48, 14, 3, K['I'])
    c.ell(x, y+47, 13, 2, K['k'])
    c.fruit(x-4, y+44)
    c.fruit(x+3, y+45)
    c.bar(x-12, y+49, 25, 'Ts')
    c.mark(x-10, y+48, 'BBPP..T..II')


def prices(c, x, y):
    for dx in (6, 42):
        c.rope((x+23, y-30), (x+dx, y+1))
    c.limb([(x-3, y+46, 4), (x+34, y+47, 5), (x+51, y+40, 2)])
    c.chamfer(x, y, 48, 46, 5, K['x'])
    c.chamfer(x+2, y+2, 44, 42, 3, K['g'])
    c.limb([(x-1, y+1, 3), (x+30, y, 3), (x+47, y-3, 1)])
    for i in (0, 47):
        c.limb([(x+i, y+44, 3), (x+i+1, y+24, 2), (x+i-1, y, 3)])
        c.tie(x+i, y+1)
    for j in (6, 11, 16, 22, 29, 35, 41):
        c.hl(x+3+j%7, y+j, 9, K['f'])
        c.hl(x+22-j%5, y+j-2, 20, K['f'])
    c.fruit(x+9, y+9)
    letters(c, x+17, y+7, 'CROPS', 'C')
    c.mark(x+39, y+6, '..l.. .lll. l.l.l ..l.. ..l..')
    c.hl(x+6, y+15, 36, K['m'])
    for j, (word, n) in enumerate([('FUEL', 2), ('PARTS', 3), ('RATIONS', 1)]):
        yy = y+18+j*8
        letters(c, x+5, yy, word, 'h')
        for i in range(n):
            c.line(x+36+3*i, yy+4, x+37+3*i, yy, K['P'])
    c.hl(x+25, y+43, 5, K['B'])
    c.mark(x+10, y+41, 'ccccccc ctttttc .ehhhe.')


def baskets():
    c = hollow(2)
    # Heavy fruiting spur bending under the load, forked at both ends.
    c.limb([(-7, 228, 28), (22, 143, 21), (19, 77, 24), (42, 44, 17), (45, -11, 13)], BARK)
    c.limb([(6, 138, 5), (19, 108, 15), (51, 82, 13), (92, 71, 9), (115, 34, 4), (112, 8, 2)])
    c.limb([(202, 220, 24), (178, 155, 18), (181, 97, 23), (204, 39, 17), (194, -4, 12)], BARK)
    c.limb([(195, 50, 13), (150, 29, 7), (128, 31, 3), (118, 24, 1)])
    c.limb([(191, 137, 5), (186, 118, 12), (162, 87, 14), (117, 79, 12), (91, 60, 5), (72, 59, 2)], BARK)
    c.limb([(155, 91, 10), (132, 105, 8), (87, 103, 5), (62, 116, 2)])
    c.limb([(129, 106, 7), (112, 119, 4), (90, 121, 2)], IVY)
    c.burl(191, 111, 1.3)
    c.burl(24, 80)
    crown(c, 39)
    for x, y, w in [(51, 70, 21), (129, 75, 30), (170, 85, 13), (181, 149, 15), (31, 130, 15)]:
        c.leaves(x, y, w, 7)
    # Distant walkway and the rope returning behind the bearing.
    gallery(c, 67, 207, 85, 0)
    c.rope((58, 73), (116, 47), False)
    c.rope((116, 47), (154, 59), False)
    pulley(c, 116, 47)
    c.fissures()
    floor(c, [(82, 226, 9), (158, 218, 9), (29, 219, 6), (106, 218, 7)])
    dapple(c, [(130, 101, 9), (57, 70, 7), (187, 119, 6)])
    c.lamp(39, 93, 119)
    c.lamp(162, 43, 66)
    # Two clusters still on the tree and a full sack in a diamond net.
    for x, y in [(87, 107), (120, 106), (144, 94), (68, 79), (183, 48)]:
        c.path('m', [(x, y-7), (x, y+12)])
        for i, j in [(-5, 3), (5, 7), (0, 15)]:
            c.fruit(x+i, y+j, True, i == 5)
        c.spray(x-2, y+2, -1)
        c.spray(x, y+5)
    net(c, 39, 72, 28)
    pulley(c, 39, 37)
    ladder(c, 182, 222, -26, 119)
    c.limb([(-5, 225, 17), (33, 205, 12), (59, 191, 6), (67, 170, 2)])
    c.limb([(21, 209, 8), (52, 214, 4), (70, 207, 2)], IVY)
    prices(c, 26, 145)
    spring(c, 151, 133)
    pulley(c, 151, 111)
    c.rope((97, 81), (80, 210))
    c.rope((109, 82), (106, 143))
    pulley(c, 103, 82)
    hamper(c, 106, 172, 22, True, (106, 143))
    # Unloaded wickerwork, spilled fruit, a glove, and a loose end.
    hamper(c, 39, 205, 14, False)
    hamper(c, 168, 203, 15, True)
    c.contact(82, 213, 8)
    for r in (8, 5, 3):
        c.ring(82, 212, r-1, r, K['s'], r*.5)
    c.rope((81, 213), (96, 219), False)
    for x, y in [(58, 216), (65, 219), (117, 224), (157, 223)]:
        c.contact(x, y+3, 4)
        c.fruit(x, y)
    c.contact(136, 231, 7)
    c.mark(128, 224, """
        ....th.......... .x..ht...xx...x. xccchthhtthtthx. xhtshthtttthhx..
        xhcshhhhtthtthx. xccsccccchhhcx.. .xxeeeeeecccxx..""")
    c.spray(51, 201)
    c.spray(172, 194, -1)
    band(c)
    return c


def samara(c, x, y, flip=False, small=False):
    if small:
        c.mark(x, y, '...l.o ..omoo .mggm. auom.. iap... up....', flip)
    else:
        c.mark(x, y, """
            .........ml.... .......mol..ml. ......gol..ol..
            .....moom.olm.. .....omg.oom... ....loggmomm...
            ...gommgggg.... ..mooggmm...... .uauggg........
            aiiaup......... aPiaup......... uaaap.......... .upp...........""", flip)


def open_space():
    c = Tree(216, 264, 'NIGHT')
    rng = Random(47)
    for j in range(100):
        x, y = rng.randrange(216), rng.randrange(155)
        c.p(x, y, K[rng.choice('kIkTp')])
    # Long bare finger roots on the night side of the tree.
    for pts in [[(233, 21, 26), (165, 37, 14), (132, 58, 8), (120, 79, 4), (97, 89, 1)],
                [(163, 39, 11), (129, 30, 7), (83, 6, 2), (61, 10, 1)],
                [(139, 54, 6), (110, 52, 5), (96, 39, 3), (80, 36, 1)],
                [(116, 51, 4), (99, 57, 2), (84, 57, 1)],
                [(130, 64, 4), (135, 81, 2), (154, 88, 1)],
                [(-10, 145, 19), (41, 115, 7), (56, 86, 4), (52, 62, 1)],
                [(46, 107, 6), (71, 103, 3), (82, 96, 1)],
                [(53, 96, 3), (68, 79, 2), (71, 66, 1)]]:
        c.limb(pts, 'vxxxppggm')
    for x, y, f, s in [(80, 72, 0, 0), (91, 67, 1, 1), (106, 64, 0, 1),
                        (155, 96, 1, 0), (145, 104, 0, 1), (68, 43, 0, 1)]:
        samara(c, x, y, f, s)
    # Use a temporary colour for the negative space through the whole painting.
    c.remap(0, 0, 216, 211, {'VOID':'SOOT'})
    return c


def engine_pod(c, x, y):
    for i, k in enumerate('vFHE'):
        c.chamfer(x+i, y+i, 27-i*2, 16-i*2, 4-i, K[k])
    c.bar(x+2, y+10, 23, 'yykkg')
    c.bar(x+4, y+3, 19, 'FF')
    for i in range(4):
        c.mark(x+4+4*i, y+5, 'EyF yvE yvE yvE yvE ykk EFF')
    c.mark(x+20, y+2, 'HHF.. FFFE. .FEEy .EFyy .EEyy .EEyy .EEyy .Eyyy .yyyx .ykxx')
    c.bar(x+4, y+1, 7, 'BHF')
    c.mark(x+4, y+12, 'kkkykkkykkkykkk fmmfmfmfmfmfmfm')


def dray(c):
    """Foundry side elevation. The swept bow is high enough to see sky
    beneath the keel. Green reflections pick up the embracing root tips."""
    c.poly([(43, 118), (57, 118), (92, 139), (58, 144)], K['v'])
    c.poly([(45, 119), (56, 119), (87, 138), (59, 142)], K['b'])
    c.path('G', [(45, 119), (55, 119), (81, 135)])
    c.path('B', [(51, 126), (62, 126), (80, 137)], 2)
    c.path('r', [(54, 130), (66, 130), (81, 140)], 3)
    c.bar(94, 115, 17, 'xTkv', True)
    c.mark(82, 116, '..ooooooooll .looolllooll ollmlolmmoom mmmmgmgmmmmm gg..........')
    c.mark(94, 113, '.G. PCP .h.')
    c.bar(101, 123, 16, 'xITkgk')
    for x in range(47, 178):
        fore = max(0, (x-118)/59)
        aft = max(0, (80-x)/33)
        y = 128+round(15*aft**2+23*fore**1.7)
        v = 173-round(17*aft**2+20*fore**1.9)
        for j in range(y, v+1):
            t = (j-y)/(v-y)
            k = 'vGGGGOORRRRRRbbbbbbbbrrrrcexv'[round(t*28)]
            if 153 <= j <= 156 and x < 171:
                k = 'BPPt'[j-153] if x < 153 else 'GORb'[j-153]
            if v-j < 4:
                k = 'xgmc'[v-j]
            if (x+(j-128)//4)%18 == 0:
                k = dict(G='O', R='b', b='r', B='t', P='s').get(k, k)
            c.p(x, j, K[k])
    for x in (83, 96, 106):
        c.mark(x, 129, 'GOCCCGO. OOOOGGb. RRORRRb. RbRRRb..')
    c.mark(103, 135, 'RRbrbRROO. RRRRbRROOr')
    c.mark(56, 125, 'GGRR. ROORR .ORbb')
    # visor, brow, cheek and the hatch
    c.poly([(113, 131), (120, 124), (133, 124), (148, 130),
            (164, 146), (122, 146)], K['x'])
    c.path('G', [(117, 130), (122, 125), (132, 125), (147, 132), (164, 148)], 2)
    c.path('b', [(119, 131), (146, 131), (154, 139)], 2)
    for i in range(3):
        x, u = 119+10*i, 125+12*i
        c.poly([(x, 134), (x+8, 134), (u+9, 145), (u, 145)], K['y'])
        c.path('S', [(x, 134), (x+6, 134), (u+5, 141), (u, 140)], 2)
        c.path('Q', [(x+1, 134), (x+6, 134), (x+8, 136)], 2)
        c.path('H', [(u, 144), (u+5, 144)])
    c.bar(122, 146, 37, 'rGO')
    c.mark(158, 146, 'bRRb... OGGRbb. ROGGORb .bbOOGG')
    c.mark(165, 151, 'OROOOOORR. .OGCCCCGGR ..RbRRRbrr')
    c.path('l', [(146, 164), (163, 158), (170, 157)])
    c.path('r', [(95, 156), (95, 136), (116, 136), (122, 144)], 3)
    c.path('G', [(96, 154), (96, 136), (115, 136), (121, 144)], 2)
    for i, k in enumerate('vrGbkx'):
        c.chamfer(99+i, 139+i, 19-i*2, 24-i*2, max(0, 4-i), K[k])
    c.mark(105, 145, 'kQQQQSk kQSyyyk kSyyyxk kxxxxkk IIIkkkk')
    c.mark(111, 152, 'GGG bbk')
    for i in (143, 154):
        c.mark(100, i, 'TIx Ikx TIx')
    c.r(126, 149, 11, 8, K['R'])
    letters(c, 128, 150, '12', 'e')
    for x in (89, 119, 142):
        c.mark(x, 152, 'bGRb. tBPPs .PssP .htss .brbb')
    for x in (97, 120, 131):
        c.mark(x, 164, 'rrbbbr. .rcccre .eeemm.')
    # Turbine cowling with the Foundry longitudinal band.
    for i, k in enumerate('xrRbk'):
        c.chamfer(40+i, 138+i, 50-i*2, 26-i*2, 5-i, K[k])
    c.bar(32, 141, 19, 'xTIIkx', True)
    for x in range(39, 84, 6):
        c.bar(x, 142, 17, 'xIkxkk', True)
        c.mark(x, 142, 'xTTkkx kITkkx kkkxxk')
        c.mark(x, 156, 'gmmgkx gllmgx gmmggx')
    c.bar(33, 148, 57, 'xGORbrx')
    for x in (39, 56, 78):
        c.mark(x, 147, '.TIkk ITIIk TIkIk TIkIk IIkkk Ikxkk Ikxkk .kkk.')
    c.bar(89, 139, 12, 'bRGO', True)
    engine_pod(c, 64, 124)
    engine_pod(c, 64, 158)
    c.mark(86, 142, 'rROGGOR. bRGGORR. .RROORR. ..bRbb..')
    dapple(c, [(82, 133, 3), (143, 158, 3)])


def gangway(c):
    # Foreshortened root bridge from the near right to the open hatch.
    c.limb([(225, 221, 22), (178, 209, 13), (141, 191, 9), (109, 165, 3)], WOOD)
    c.poly([(100, 162), (116, 162), (209, 207), (159, 209)], K['d'])
    for j in range(46):
        x, u = 100+round(j*1.29), 116+2*j
        c.hl(x, 162+j, u-x, K['htscddsc'[j%8]])
        c.hl(x, 162+j, 3, K['t'])
        c.hl(u-3, 162+j, 3, K['m'])
        if j%4 == 0:
            c.hl(u-8, 162+j, 5, K['P'])
    for x, y, h in [(118, 164, 9), (145, 178, 12), (171, 192, 14), (199, 206, 18),
                    (102, 164, 8), (118, 177, 11), (139, 193, 14), (159, 208, 17)]:
        c.limb([(x, y, 2), (x-2, y-h, 1), (x-5, y-h-4, 1)])
        c.path('c', [(x-1, y-h+5), (x+3, y-h-2)], 2)
        c.tie(x-1, y-h)
    for pts in [[(117, 155), (143, 166), (171, 178), (198, 188)],
                [(101, 156), (117, 166), (138, 179), (158, 191)]]:
        c.path('e', pts, 3)
        c.path('P', pts)
    c.bar(103, 161, 12, 'Tkx')


def tendrils():
    c = open_space()
    c.limb([(-8, -7, 30), (32, 39, 21), (28, 89, 14), (9, 154, 22), (-3, 214, 26)], BARK)
    c.limb([(212, -4, 33), (180, 41, 20), (206, 116, 17), (187, 182, 20), (221, 222, 30)], WOOD)
    c.limb([(6, 115, 17), (34, 80, 10), (41, 55, 6), (65, 36, 2)])
    c.limb([(182, 57, 15), (156, 25, 12), (92, -12, 8)], BARK)
    c.limb([(183, 59, 8), (157, 66, 4), (150, 57, 2)], IVY)
    c.burl(27, 62)
    c.burl(203, 103, 1.5)
    crown(c, 4)
    for x, y, w in [(33, 47, 20), (184, 69, 16), (211, 127, 14), (9, 109, 12)]:
        c.leaves(x, y, w, 6)
    c.limb([(-6, 208, 20), (41, 194, 11), (61, 165, 8), (63, 128, 7),
            (79, 114, 3), (86, 119, 1)], IVY)
    c.limb([(224, 155, 15), (179, 171, 9), (132, 156, 9), (114, 126, 6),
            (124, 113, 3), (133, 115, 1)], IVY)
    c.limb([(211, 96, 11), (187, 117, 10), (179, 140, 5), (162, 158, 1)], BARK)
    # A long, inhabited lower seam behind the nearer walking plane.
    c.limb([(-6, 221, 22), (84, 216, 14), (138, 213, 10), (216, 193, 17)], BARK)
    gallery(c, 50, 207, 95, 1)
    c.lamp(42, 79, 101)
    c.lamp(183, 86, 110)
    dray(c)
    # Near fingers grip the engine block and curl over the bow.
    c.limb([(-6, 178, 16), (33, 169, 10), (48, 158, 7), (49, 145, 5),
            (55, 139, 3), (59, 143, 1)], IVY)
    c.limb([(18, 175, 9), (44, 184, 7), (67, 185, 6), (81, 175, 5),
            (81, 165, 3), (77, 164, 1)], IVY)
    c.limb([(227, 158, 21), (180, 174, 12), (159, 169, 8), (149, 157, 5),
            (151, 151, 3), (155, 152, 1)], IVY)
    c.limb([(182, 172, 8), (168, 167, 4), (165, 161, 2)], IVY)
    for x, y, f in [(33, 161, -1), (50, 181, -1), (71, 182, 1), (169, 168, 1), (193, 159, -1)]:
        c.spray(x, y, f)
    c.fissures()
    floor(c, [(57, 220, 9), (146, 224, 9), (167, 221, 6)])
    gangway(c)
    dapple(c, [(190, 146, 5), (143, 189, 5), (66, 183, 4), (22, 91, 6)])
    # Sap take-off above a glass reservoir, hook pole and dockside box.
    for i in (0, 5):
        pts = [(11+i, 147), (19+i, 170), (19+i, 195), (40+i, 206)]
        c.path('x', pts, 4)
        c.path('h', pts, 2)
        c.path('l', pts)
    c.contact(41, 222, 11)
    c.bar(32, 198, 23, 'xchegomllmoomggcex', True)
    c.bar(33, 196, 15, 'xhtchx')
    c.bar(33, 216, 15, 'xthcex')
    c.mark(40, 203, 'xTxx xPPx xkIx xlmx xomx xolx xllx xolx xIIx')
    c.path('x', [(20, 224), (37, 170)], 4)
    c.path('t', [(21, 224), (38, 170)], 2)
    c.mark(36, 164, '..kITTk. .kTPPTTk .ITk..Ik .ITk..Ik .ITk.Ik. .ITk.... kITk.... kkkk....')
    c.tie(28, 203)
    c.contact(176, 225, 19)
    for x in range(162, 190, 7):
        c.fruit(x, 207)
    c.bar(158, 207, 35, 'xPtheccehcccehcccex')
    for i in (159, 165, 183, 189):
        c.bar(i, 208, 17, 'htce', True)
    c.mark(172, 211, 'xPPPPPx xPtPPPx xPcccPx xPttPPx xPPPPtx xxxxxxx')
    c.spray(172, 205)
    c.rope((190, 222), (201, 232))
    for i in (4, 6, 9):
        c.ring(193, 230, i-1, i, K['s'], i*.5)
    c.remap(0, 0, 216, 211, {'VOID':'PLUM'})
    c.remap(27, 32, 165, 113, {'NIGHT':'VOID'})
    c.remap(0, 0, 216, 211, {'NIGHT':'SOOT'})
    band(c)
    return c


VENUES = {
    'swing': (swing, [[86, 229], [52, 224], [23, 231], [132, 225], [159, 231]],
              [[1, 'idle'], [-1, 'idle'], [1, 'idle'], [-1, 'idle'], [-1, 'idle']], []),
    'tendrils': (tendrils, [[118, 230], [48, 228]],
                 [[-1, 'idle'], [1, 'idle']], [[54, 141, 206]]),
    'baskets': (baskets, [[59, 230], [126, 228]],
                [[1, 'idle'], [-1, 'idle']], [[85, 145, 206]]),
}


def write_rooms():
    for key, (paint, feet, crowd, lanes) in VENUES.items():
        target = OUT/('bramblewick_'+key)
        c = paint()
        c.save(target.with_suffix('.png'))
        meta = dict(feet=feet, crowd=crowd, lanes=lanes)
        if key == 'tendrils':
            meta['windows'] = [dict(rect=[27, 32, 165, 113], sky=['VOID'])]
        target.with_suffix('.json').write_text(json.dumps(meta)+'\n')


# NAV. The fore layer covers only the near fingers and the portion of bark
# that the arriving hull can pass behind.
SPACE = Path(ROOT)/'tools/art_src/space'
FORKS = [(39, 28), (26, 70), (30, 112), (37, 154), (25, 196)]
INSIDE = 49
ROOTWOOD = 'vxxeeccchhm'
SHADE = 'vxxppeecgmm'


def street(c, x, y, panes, slope=0, lit=True):
    """A continuous narrow seam of rooms in a root, at NAV scale."""
    for i, k in enumerate(panes):
        v = y+round(slope*i/len(panes))
        u = x+3*i
        c.bar(u, v-2, 3, 'egxxce' if lit else 'pxxxgx')
        if k != '-':
            c.bar(u, v, 2, {'a':'Pt', 'b':'th', 'c':'cc', 'd':'mg', 'e':'Gh', 'f':'hh'}[k])


def bridge(c, x, y, w, sag, depth=False):
    for i in range(w):
        v = y + round(sag*4*i*(w-i)/w**2)
        c.bar(x+i, v, 1, 'gececxx' if depth else 'cmdhcxx')
        c.vl(x+i, v+1, 2, K['x'])
        if i%5 == 0:
            c.vl(x+i, v, 4, K['m' if depth else 's'])
            if i%10 == 0:
                c.p(x+i, v-1, K['h' if depth else 'P'])
        if i%6 == 2:
            c.hl(x+i, v+5, 2, K['c' if depth else 't'])


def lantern_house(c, x, y, h):
    c.vl(x, y, h, K['m'])
    c.mark(x-4, y+h-1, """
        ...omo... ..moomg.. .gmgmgmg. .xcchcex. .phPhtcp. .xeeccex.
        .ghhtthg. ..echtc.. ...xex... ....c....""")


def town(c):
    c.r(56, 0, 200, 224, K['x'])
    # Shadowed streets between the trunks, cut off at the outer edge.
    for pts in [
            [(112, -12, 38), (135, 68, 32), (176, 129, 23), (174, 229, 25)],
            [(274, 30, 45), (216, 64, 31), (162, 73, 14), (127, 121, 10)],
            [(262, 211, 37), (236, 158, 29), (245, 101, 16), (276, 78, 14)],
            [(162, 240, 39), (207, 173, 28), (194, 100, 21), (213, -21, 11)]]:
        c.limb(pts, SHADE)
    for x, y, panes, rise in [
            (148, 10, 'bcdf--dcfcd-b', -3), (191, 20, 'cdd-cd-dbbabc', 4),
            (212, 44, 'c--bfbcb-dcd-cdb', -3), (181, 78, 'dab--ccdabddccdf', 2),
            (167, 139, 'ccdbbbb-c-dbdf', 5), (202, 125, 'cdcc-ddccd--bccbfcb', -3),
            (191, 184, 'df-dbbabc--bd', -4), (216, 202, 'bcbcc-cbdf-dccb', 4)]:
        street(c, x, y, panes, rise, False)
    bridge(c, 140, 53, 76, 7, True)
    bridge(c, 163, 150, 75, 7, True)
    bridge(c, 199, 87, 68, 5, True)
    # Main splits. The root at right dives back into the wood behind the
    # long occupied fork above the player's bay.
    for ramp, pts in [
            (ROOTWOOD, [(271, 105, 21), (213, 92, 25), (179, 59, 16), (163, 13, 12), (126, -13, 9)]),
            (SHADE, [(225, 91, 15), (207, 45, 12), (213, 30, 10), (204, -6, 7)]),
            (SHADE, [(212, 38, 8), (229, 8, 5), (260, -3, 3)]),
            (ROOTWOOD, [(282, 166, 25), (233, 156, 20), (198, 179, 15), (184, 205, 11), (185, 238, 9)]),
            (SHADE, [(227, 160, 14), (192, 158, 10), (170, 129, 6), (139, 121, 3)]),
            (BARK, [(119, 249, 40), (129, 186, 31), (107, 123, 36), (85, 58, 25), (107, -18, 32)]),
            (ROOTWOOD, [(105, 135, 29), (134, 96, 25), (132, 54, 18), (106, 23, 12), (104, -7, 7)]),
            (ROOTWOOD, [(123, 113, 18), (162, 94, 12), (186, 58, 8), (213, 48, 4)]),
            (BARK, [(127, 185, 22), (167, 212, 16), (224, 222, 7), (258, 195, 5)]),
            (ROOTWOOD, [(72, -11, 28), (58, 39, 17), (76, 82, 25), (62, 147, 26), (68, 242, 32)]),
            (BARK, [(86, 38, 18), (57, 12, 13), (17, 3, 5), (9, -6, 2)]),
            (IVY, [(61, 198, 13), (37, 221, 10), (4, 232, 3)])]:
        c.limb(pts, ramp)
    for x, y, r in [(93, 26, 1.7), (169, 67, 1), (239, 154, 1.3),
                    (134, 80, 1.6), (107, 167, 1.4), (68, 139, .8), (150, 202, 1)]:
        c.burl(x, y, r)
    # Moss like islands on the morning side. Each splits into fingers.
    for x, y, dx, dy in [(69, 1, 8, 24), (125, 6, 13, 11), (87, 97, 14, 29),
                         (145, 91, 22, -13), (134, 177, 5, -27), (92, 190, 7, 32),
                         (205, 89, -14, -21), (206, 181, 28, -21), (177, 212, -10, -21)]:
        c.limb([(x, y, 6), (x+dx//2, y+dy//2, 4), (x+dx, y+dy, 1)], IVY)
        c.limb([(x, y, 3), (x+dx//2-5, y+dy//2, 2), (x+dx-8, y+dy, 1)], FAR)
    for x, y, panes, rise in [
            (50, 7, 'bfda-bbcd', 3), (98, 7, 'abbff-cdebc', 4),
            (62, 41, 'abca--bdabfedb', -3), (67, 47, 'bcbfdb-dbdcc', -3),
            (105, 64, 'cdeba-d', 1), (66, 82, 'afccbdaabcc--dbf', 4),
            (85, 94, 'c-fbbabdc', 2), (69, 116, 'bcafcc-bab', -4),
            (86, 141, 'ff-baabcabccbfecf', -5), (85, 147, 'decfbadfcc', -4),
            (107, 182, 'cbedf-acbd', 5), (60, 174, 'ccfbabdbce', -3),
            (56, 210, 'a-bcafbbccbdcea', 4), (119, 216, 'c-efacfbbd', 1),
            (152, 23, 'ccf-dcbbbb', -1), (197, 100, 'bcdfbc-fbcdcb', 3),
            (223, 109, 'bbcff-dbfb-cd', 1), (201, 173, 'ccbcaffdc', -6),
            (237, 171, 'c-dccff', -2), (165, 216, 'ff-cdbb-bc', 4)]:
        street(c, x, y, panes, rise, x < 148)
    bridge(c, 105, 39, 66, 6)
    bridge(c, 124, 113, 83, 8)
    bridge(c, 58, 185, 45, 5)
    bridge(c, 138, 178, 62, 6)
    for x, y, h in [(144, 48, 7), (151, 48, 13), (173, 126, 7), (181, 125, 4),
                    (159, 189, 9), (225, 97, 9), (83, 195, 3)]:
        lantern_house(c, x, y, h)


def berth(c, front, x, y, number):
    # Outstretched fingers with a dark cleft between them. Each has grown
    # to a different length. The two small pods outboard are guides.
    k = number-21
    a, b, d = [(17, 26, 2), (21, 15, -2), (22, 25, 1), (23, 17, -1), (13, 20, 2)][k]
    c.limb([(x+47, y-17, 15), (x+17, y-10, 12), (x-2, y-17, 5),
            (x-a, y-15, 3), (x-a-5, y-10+d, 1)], BARK)
    c.limb([(x+1, y-16, 4), (x-12, y-11, 2), (x-16, y-6, 1)], IVY)
    c.limb([(x+45, y+14, 16), (x+19, y+10, 11), (x-3, y+15, 6),
            (x-b, y+13, 3), (x-b-4, y+9-d, 1)], ROOTWOOD)
    c.limb([(x-1, y+14, 4), (x-10, y+10, 3), (x-9, y+5, 1)], IVY)
    c.limb([(x+25, y-2, 14), (x+11, y, 11), (x-1, y+1, 8)], 'vxxppxxxg')
    c.limb([(x+46, y-14, 14), (x+30, y-4, 15), (x+28, y+15, 11),
            (x+17, y+22, 4)], BARK)
    street(c, x+1, y-14, ['cbacdc', 'eb-bcd', 'baeafc', 'b-cbaa', 'bfbaec'][k], 1)
    c.bar(x-9, y+10, 28, 'shcx')
    for i in (0, 4, 11):
        c.mark(x-6+i, y+7, 'cc. htc ehe')
    c.mark(x-17, y-16, '...mm... ..olmmo. .looooog .mGPhGhg ..chche. ...ege..')
    c.mark(x-16, y+11, '.mloom. ogGPhog .hhchc. ..ege..')
    # Narrow tip curls on the near side. The dark crease keeps a
    # recognisable hull between the two fingers.
    front.limb([(x+26, y-11, 7), (x+13, y-14, 5), (x+4+d, y-11, 3),
                (x+1+d, y-6, 2), (x+4+d, y-3, 1)], IVY)
    front.limb([(x+27, y+9, 8), (x+8, y+13, 5), (x-3+d, y+10, 3),
                (x-8+d, y+6, 2), (x-7+d, y+3, 1)], IVY)
    front.limb([(x+10, y+12, 4), (x+7, y+7, 3), (x+8, y+3, 2),
                (x+11, y+2, 1)], WICK)
    front.limb([(x+27, y+13, 6), (x+18, y+3, 6), (x+20, y-8, 5),
                (x+15, y-12, 2)], BARK)
    front.mark(x+15, y-6, """
        ...moolom.... .mollmooog... .omhhtthhog.. .mceeeeecmg..
        .hcggggggch.. .hcggggggch.. .hcggggggch.. .hcggggggch..
        .hcggggggch.. .ceeeeeeech.. ..chhtthhc... ...ecccce....""")
    letters(front, x+17, y-2, str(number), 'C')
    front.mark(x+14, y+8, '...omol.. ..lolommo .mmmoggg. gggg.....')
    if k in (0, 3):
        front.spray(x+11, y-11, -1, False)


def write_space():
    c = Tree(256, 224, None)
    front = Tree(256, 224, None)
    town(c)
    for n, (x, y) in enumerate(FORKS, 21):
        berth(c, front, x, y, n)
    for x, y, f in [(7, 22, False), (9, 49, True), (3, 99, True),
                    (4, 142, False), (12, 165, True), (12, 217, False)]:
        samara(c, x, y, f, True)
    # A short freely moving feeler below the occupied fork.
    c.limb([(104, 127, 3), (113, 128, 2), (117, 125, 1)], IVY)
    # Our arrival disappears into the deep cleft. The other ships never
    # travel beyond x+24. Copy only the bark that can cover them.
    for i, (x, y) in enumerate(FORKS):
        for j in range(y-10, y+11):
            for u in range(x+17, INSIDE+48 if i == 2 else x+24):
                if front.get(u, j) is None:
                    front.p(u, j, c.get(u, j))
    key = {None: '.'}
    for line in (SPACE/'key.txt').read_text().splitlines():
        if line and not line.startswith('#'):
            ch, name = line.split()
            key[name] = ch
    header = [f'# bay {FORKS[2][0]} {FORKS[2][1]}', f'# inside {INSIDE}']
    header += [f'# berth {x} {y}' for i, (x, y) in enumerate(FORKS) if i != 2]
    for name, layer in [('port_bramblewick', c), ('port_bramblewick_front', front)]:
        rows = [''.join(key[k] for k in row) for row in layer.a]
        (SPACE/(name+'.txt')).write_text('\n'.join(header+['256 224']+rows)+'\n')


if __name__ == '__main__':
    write_rooms()
    write_space()

