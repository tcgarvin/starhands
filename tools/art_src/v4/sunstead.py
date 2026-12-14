"""Sunstead under glass. Run python3 tools/art_src/v4/sunstead.py [outdir]."""
import json
import math
from pathlib import Path
from random import Random
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v4.venues import Canvas, letters, OUT, W


# Local swatches for stamps, bevels and folded edges.
K = dict(zip('xpfgmboikdtwBalyYECsFQRrTuh',
             ('BOG PINE LEAF GREEN MINT MOSS OLIVE LICHEN LIME DUNE SAND PARCHMENT '
              'BONE OCHRE MUSTARD LEMON YELLOW ESPRESSO COCOA SABLE FROST ICE RED '
              'CRIMSON TAWNY BRONZE PEACH').split()))


class Garden(Canvas):
    def tile(self, x, y, rows):
        self.stamp(x, y, K, '\n'.join(rows.split()))

    def bar(self, x, y, n, keys, vertical=False):
        self.bands(x, y, n, [K[k] for k in keys], not vertical)

    def slab(self, x, y, w, h, keys='xpfgm', radius=2):
        edge, shade, face, bevel, light = keys
        for i, k in enumerate((edge, shade, face)):
            self.rrect(x+i, y+i, w-i*2, h-i*2, max(1, radius-i), K[k])
        self.hl(x+radius, y+1, w-radius*2, K[light])
        self.vl(x+1, y+radius, h-radius*2, K[bevel])

    def oval(self, x, y, w, h, keys):
        for j, k in enumerate(keys):
            self.ell(x, y-j, w-j, h, K[k])


def sky(c, sx, sy):
    for x in range(W):
        for y in range(125):
            d = math.hypot(x-sx, y-sy)
            key = 'Q' if y > 63 or d < 39 else 'F'
            if (x+2*y) % 79 in (0, 1, 5, 6, 7, 8, 9):
                key = 'B' if key == 'Q' else 'Q'
            c.p(x, y, K[key])
    # Folded heliostats on a curved spar beyond the panes.
    for x in range(-9, 240, 24):
        y = 84-round(.0017*(x-sx)**2)
        lean = (x-sx)//5
        c.line(x, y, x+24, y-lean//3, 'LEAF', 2)
        for j, key in enumerate('oyB'):
            c.poly([(x+j, y), (x+lean-10+j, y-19), (x+lean-7+j, y-33),
                    (x+lean+6-j, y-21), (x+4-j, y-3)], K[key])
        c.line(x+lean-6, y-31, x+1, y-2, 'LEMON')
        c.line(x+lean-7, y-20, x+lean+4, y-23, 'PARCHMENT')
        c.tile(x-1, y-2, 'oyyo pwwp .pp.')
    for x, y in ((18, 33), (57, 48), (165, 47), (196, 30)):
        c.tile(x-3, y-4, '...Y... ...B... ..YBY.. YBBBBBY ..YBY.. ...B... ...Y...')
    if sy < 0:
        return
    for i in range(24):
        a = i*math.pi/12
        r = (54, 21, 32, 20)[i % 4]
        c.line(sx, sy, round(sx+r*math.cos(a)), round(sy+r*math.sin(a)), 'YELLOW')
    for r, key in ((16, 'y'), (15, 'Y'), (12, 'B')):
        c.ell(sx, sy, r, r, K[key])


def rib(c, cx, base, w, h, keys, bottom):
    for j, k in enumerate(keys):
        r = w-j
        for side in (-1, 1):
            x, y = cx, base-h+j
            for i in range(1, 65):
                a = i*math.pi/128
                u = cx+side*round(r*math.sin(a))
                v = base-round((h-j)*math.cos(a))
                c.line(x, y, u, v, K[k], 2)
                x, y = u, v
            c.vl(x, base, bottom-base, K[k])


def vault(c, cx, heights):
    for x in range(-220, 450, 54):
        c.line(x, 0, cx, 113, 'LICHEN', 2)
        c.line(x, 0, cx, 113, 'BONE')
    for i, (w, top) in enumerate(heights):
        base = 86+int(w*.12)
        rib(c, cx, base, w, base-top, ('iBm', 'oBim', 'pBwif', 'xpmyifp')[min(i, 3)], 180)
        for x in (cx-w, cx+w-4):
            c.bar(x-2, base-2, 9, 'BYlop')


def sprig(c, x, y, flip, light):
    rows = ['.....x..', '.mp.xxpp', '.gfp.pfp', '..fgpgm.', 'x..pfg..',
            'fgppp..x', '.mgfpggp', '...pfm..', '...p....']
    for j, row in enumerate(rows):
        if light:
            row = row.translate(str.maketrans('xpf gm', 'pbokmY'))
        c.tile(x-4, y-7+j, row[::-1] if flip else row)


def bed(c, x, y, w, h=14, fruit=False):
    rng = Random(x+y*3)
    c.r(x, y-7, w, 9, 'PINE')
    for i in range(x, x+w, 4):
        sprig(c, i, y-rng.randrange(7), i%8 < 4, rng.randrange(3) == 0)
        if fruit and rng.randrange(3) == 0:
            c.tile(i-2, y-5, '.p. hRR rRr .x.')
    c.r(x, y, w, h, 'PINE')
    for i in range(x+1, x+w-4, 8):
        c.bar(i, y+2, h-4, 'ofggffp', True)
        c.p(i+2, y+5, 'MINT')
    c.bar(x-1, y, w+2, 'BYlp')
    c.bar(x, y+h-2, w, 'bx')
    for i in range(x+14, x+w-4, 27):
        c.bar(i, y, h, 'pifp', True)
        c.tile(i, y+1, 'Yyyl plap .pp.')


def deck(c, start):
    for y in range(start, 240):
        for x in range(W):
            t = (x-108)*140//(y-99)
            j = (239-y) % 6
            key = ('tiwwwi' if y < 223 else 'toiwwi')[j] if abs(t+(y-220)//2) < 64 else ('booooi' if y < 223 else 'boiooi')[j]
            if t % 23 == 0:
                key = 'b'
            elif t % 23 in (2, 3, 4) and j == 5:
                key = 'Y'
            c.p(x, y, K[key])
    c.bar(0, 237, W, 'ibp')
    for x in range(9, W, 24):
        c.tile(x, 237, 'obwwb ioito bpbbp')
    c.r(0, 240, W, 24, 'LEAF')
    c.hl(0, 240, W, 'LEMON')


def vines(c, x, y, n, drop):
    rng = Random(x+n)
    for i in range(n):
        a = round(y+drop*math.sin(i*math.pi/n)+2*math.sin(i/6))
        c.bar(x+i, a, 1, 'obpx')
        if i % 4 == 0:
            sprig(c, x+i, a+rng.randrange(-1, 9), i % 8, rng.randrange(4) == 1)
        if i % 29 == 9:
            c.tile(x+i, a+5, '..b... .pfpp. pggpmp .pfggp .mgfp. ..pgp. ..fp.. ...p..')


def shadow(c, x, y, w, h=4):
    for i, k in enumerate('obp'):
        c.ell(x, y, w-i*3, h-i, K[k])


def wall_tools(c, x, y):
    c.bar(x, y, 28, 'xpmgfp', True)
    c.bar(x-2, y-2, 10, 'BYlap')
    c.tile(x-8, y+4, '..B.. ..d.. .tdt. ..T.. ..T.. ..T.. ..d.. Bwwwi .wiib .wib. ..b..')
    c.tile(x+2, y+10, '...RRR... ....d.... .Bwwwwww. .tdddddwt ......dwt .......Q.')
    c.tile(x+6, y+17, '...pppp... ..pm..fp.. ..p....p....Bm .BwwwwwwB..mw. pgmggggfp.mw.. pgmgfffpfmw... pgfffffppp.... .ppppppp......')


def table():
    c = Garden(W, 264)
    sky(c, 109, -40)
    vault(c, 108, [(32, 74), (47, 59), (69, 37), (94, 10), (132, -29)])
    deck(c, 151)
    for x in (-4, 145):
        bed(c, x, 115, 75, 33)
        bed(c, x, 145, 75, 15, True)
    # The bakehouse pass, striped ticking and hanging pans.
    c.slab(65, 93, 87, 58, 'xdtwB', 5)
    c.r(70, 102, 77, 31, 'DUNE')
    for x in range(72, 146, 8):
        c.bar(x, 105, 25, 'alllylla', True)
    for x in (75, 87, 131):
        c.vl(x, 103, 11, 'DUNE')
        c.oval(x, 117, 5, 4, 'dtu')
    for x in (96, 107, 119):
        c.tile(x, 120, '.YYBYY. .pwBwp. BwwwwwB .ttttt. .ddddd.')
        c.tile(x+3, 111, '.B B. B. .Y .. .B')
    c.bar(67, 126, 83, 'BYwtd')
    for x in range(65, 150, 8):
        c.rrect(x, 94, 8, 13, 3, 'PINE')
        c.bar(x, 95, 8, 'Yyyyylala' if x%16 == 1 else 'Bwwwwiwtt')
    for x in range(66, 151, 16):
        c.slab(x, 132, 15, 17)
        c.tile(x+4, 135, 'ppppppp pYlylyp .ppppp. ....... pgggggp pgggggp pgggggp pfffffp')
    for x in (34, 176):
        c.bar(x, 64, 99, 'xdwTtdb', True)
        for j in (81, 125, 153):
            c.bar(x-2, j, 11, 'Ylax')
    # Straw hat, with a red ribbon left loose.
    c.oval(38, 110, 12, 4, 'dly')
    c.rrect(32, 99, 12, 10, 4, 'MUSTARD')
    c.bar(34, 100, 8, 'Yyyl')
    c.bar(31, 105, 14, 'Rr')
    c.line(43, 108, 49, 116, 'CRIMSON', 2)
    for x in (9, 52, 158, 194):
        c.bar(x, 128, 2, 'wtwtwtwtwt')
        c.tile(x-3, 132, '...m... .R.p.R. hRRpRRh .rRprr. ...p... .RRp... hRrpgg. .r.pp..')
    for side in (-1, 1):
        for j in range(0, 121, 13):
            sprig(c, 108+side*(75+round(4*math.sin(j))), 40+j, j%2, j%3 == 0)
        for x in range(0, 79, 7):
            y = round(46-49*math.sqrt(1-(x/79)**2))
            for dy in (0, 14):
                sprig(c, 108+side*(x+24), y+dy, dy%2, x%3 == 0)
    for x, y, n, drop in [(0, 30, 77, 20), (140, 43, 76, 12), (0, 5, 216, 16),
                           (44, 61, 125, 16), (0, 67, 55, 11), (164, 63, 52, 16)]:
        vines(c, x, y, n, drop)
    # Broad bean leaves curling over the near lattice.
    for x, y in ((8, 22), (27, 9), (51, 19), (75, 12), (137, 10),
                 (158, 18), (176, 11), (201, 24), (17, 52), (187, 54)):
        c.tile(x-6, y-5, '..ggg..gggm.. .gmmggggmmgf. ggggmgmgmggfp gggggmmgggffp fgggggpggffpp .ffggmpgffpp. ..pffmpffpp.. ...ppmpfpp... ....ppppp.... ......p......')
        c.tile(x+4, y+3, '...p.. ggpggp .pfpgp ..pggp ..pgfp ...pp. ...p..')
    for i in range(152):
        y = 49+round(23*math.sin(math.pi*i/152))
        c.p(32+i, y, 'DUNE')
        if i % 30 == 15:
            c.tile(29+i, y, '...d... ..ddd.. .allya. lYBBBYl lYBBBYl .aYYya. ..ddd..')
    c.bar(0, 158, W, 'iwwttbp')
    wall_tools(c, 15, 132)
    c.line(185, 151, 211, 148, 'DUNE', 5)
    c.line(185, 149, 211, 146, 'SAND')
    for x in (187, 207):
        c.p(x, 151-(x-185)//9, 'BOG')
    # Long left bench, three pulled-out chairs opposite.
    shadow(c, 108, 214, 55, 10)
    for x in (73, 143):
        shadow(c, x, 219, 11, 3)
    for i in range(31):
        c.hl(60-i//2, 177+i, 17, 'MOSS')
    for x, y in [(67, 172), (54, 201), (142, 173), (150, 192), (162, 211)]:
        shadow(c, x, y+5, 14)
        for dx in (-5, 5):
            c.bar(x+dx, y-9, 15, 'Eutd', True)
        if x > 100:
            c.slab(x-8, y-16, 19, 9, 'EdTwB')
            c.slab(x+3, y-31, 10, 19, 'xpfgm' if y == 192 else 'EdTwB', 4)
            c.vl(x+7, y-27, 10, 'DUNE')
    for j, k in enumerate('EdTw'):
        c.poly([(65, 155-j), (78, 155-j), (60, 194-j), (44, 194-j)], K[k])
    c.line(66, 154, 48, 189, 'BONE')
    c.line(70, 154, 54, 183, 'TAWNY')
    for x in (69, 139):
        c.bar(x, 195, 24, 'EdutTtddE', True)
        c.bar(x-1, 214, 11, 'atdE')
    for y in range(146, 206):
        w = 24+(y-146)*24//55
        c.bar(108-w, y, 2*w, 'wTudE')
        for i in (-2, -1, 1, 2):
            c.p(108+i*w//3, y, 'SAND')
        c.hl(108-w//4, y, w//2, 'LEMON' if y%9 else 'YELLOW')
    for side in (-1, 1):
        for j in range(1, 6):
            x = 108+side*(7+7*j)
            c.line(x, 204, x-side*2, 197, 'TAWNY')
            c.line(x+1, 204, x+1-side*2, 197, 'BONE')
        for j in range(4):
            y = 152+j*14
            x = 108+side*(21+j*6)
            c.line(x, y, x+side*4, y+9, 'BONE')
            c.line(x+1, y, x+1+side*4, y+9, 'TAWNY')
    c.bar(96, 206, 24, 'ylyylllayYl')
    for x in range(97, 120, 3):
        c.vl(x, 217, 3, 'PARCHMENT')
    for x, y in ((91, 152), (124, 155), (83, 171), (133, 176), (76, 195), (141, 198)):
        c.ell(x, y, 8, 2, 'DUNE')
        c.tile(x-6, y-7, '.........w.B .......gg.B. .BBYBYBYBYB. BThRRyggTwwB .Bwwwwwwwwt. ..pggggffp.. ...pffffp... ....dddd....')
        c.tile(x-5, y+1, 'tttttttttd BBBBBBBBwt')
        c.tile(x+8 if x < 108 else x-10, y-5, 'BtB www .t. .w. .w. .t.')
    for x, y in ((108, 161), (106, 193)):
        c.oval(x, y, 11, 3, 'dtB')
        c.tile(x-8, y-8, '...YYYYYYYYY... .yywyywyywyyy.. lyyTyyTyyTyyyl. lyyyyyyyyyyyyla .aTTTTTTTTTTaa. ..aaaaaaaaaaa..')
    c.tile(107, 164, '..BBBBB.... ...wBt..... ...wBt.ttt. ..Bwwwtt.t. .Bggggft.t. Bmmgggfftt. Bmgggffpp.. Bgggfffpp.. .gffffpp... ..ppppp.... ..ddddd....')
    c.tile(87, 187, 'BBBBB.. RhRRrRR RhYRr.r RRRRrrr .rrr...')
    for x in (93, 98, 101, 126):
        c.hl(x, 196+x%5, 2, 'DUNE')
    # Cut loaf, enamel stew pot and the abandoned place setting.
    c.line(109, 186, 115, 180, 'LICHEN', 3)
    c.line(109, 185, 115, 179, 'BONE')
    c.line(115, 179, 120, 174, 'ESPRESSO', 3)
    c.p(118, 176, 'SAND')
    c.tile(96, 185, '.YYy. .ylTa ylTTa lTTaa .aaa.')
    shadow(c, 103, 161, 12, 3)
    c.tile(93, 146, '............wB...... ...........wi....... ..........wi........ ....BBBBBwiBBBB..... ..BwRRylRwgglRrwB... .BwwwwwwwwwwwwwwwB.. pppggmggggggggffpppp p.pggmgfffffffffp..p pppfgmfffffffffppppp ...pfgfffffffppp.... ...pffffffffffpp.... ....ppppppppppp.....')
    c.line(106, 151, 113, 142, 'BOG', 2)
    c.line(107, 151, 114, 142, 'BONE')
    c.oval(106, 152, 3, 1, 'pi')
    c.oval(127, 187, 10, 2, 'dt')
    c.tile(118, 175, '.....dddddd..... ...dt......td... ..dt..gp....td.. .dt.hRRr.yyl.td. .d..RRrrylalp.d. ..yhrrgphRRrgg.. .yyyyllRRRrrggf. BwwwwwwwwwwwwwwB .TdtTdtTdtTdtTd. .tTdtTdtTdtTdtT. ..TdtTdtTdtTdt.. ...dddddddddd...')
    c.tile(80, 197, 'rrrrrrrrrrrrrrrr rBBwwwtBwwwwBwr rwdwwwtBwdwdwwr rwwddwtBwwddwwr rwddwwtBwwwwwBr rwwwwwtBwwwBBwr rrrrrrrdrrrrrrr')
    c.tile(123, 195, '..fff... .f..f... BwwwwBF. mggggpQp mgfffppp .pppppp. ..ddddd.')
    for x, y in ((80, 155), (150, 186)):
        c.tile(x, y, '..ppp.. .p...p. .pYyyp. xpppppx .pBwip. .pBwip. .pwtip. .pwaip. xpppppx .ddddd.')
    for x in (-7, 181):
        bed(c, x, 208, 42, 20, True)
    return c


def barge(c):
    shadow(c, 108, 176, 81, 9)
    for x in (68, 150):
        shadow(c, x, 180, 16)
    for x, sign in [(76, -1), (138, 1)]:
        for j, key in enumerate('xpiwx'):
            c.line(x+j, 160, x+sign*10+j, 177, K[key])
        c.slab(x+sign*10-9, 174, 24, 6, 'xpiwB')
        c.bar(x-4, 163, 13, 'ylap')
    # Split rudder and a wind pennant.
    for dx in (9, 0):
        x = 37+dx
        for j, k in enumerate('xpg'):
            c.poly([(x+j, 107+j), (x+12, 107+j), (x+46-j, 144),
                    (x+12+j, 144)], K[k])
        c.line(x+3, 108, x+11, 108, 'MINT')
        c.line(x+6, 120, x+20, 120, 'LEMON', 3)
    c.bar(143, 94, 31, 'xpB', True)
    c.tile(129, 95, '...rrrBBBBrrrr ..RRRRBBBRRRRR RRRRRBBBRRRrrr ...rrBBBrr....')
    # Clear blister with a bucket seat, flight stick and instrument hood.
    for r, k in ((25, 'x'), (24, 'p'), (22, 'm'), (21, 'F')):
        c.ell(154, 135, r, r, K[k])
    c.tile(144, 116, '....BBBBBBBBBB... ..BBww......QQBB. .BBQ..........QQB BQQ.............. BQ...............')
    c.slab(144, 122, 9, 18, 'xduTw')
    c.bar(146, 126, 6, 'thd')
    c.slab(147, 135, 15, 6, 'xduTw')
    c.line(161, 138, 158, 129, 'PINE', 2)
    c.tile(155, 127, 'pRRRp .rrr.')
    c.tile(164, 129, '.mmmmm.. pfYfYfp. pfpfpfpp pppppppp ..pppppp ..pppppp')
    c.line(159, 114, 173, 137, 'PINE', 2)
    c.line(160, 114, 174, 137, 'BONE')
    c.bar(101, 100, 24, 'pwp', True)
    c.tile(99, 97, '..rrr.. .hRRRr. ..rrr..')
    c.bar(97, 116, 11, 'BYlappp')
    # White belly with green rub rail and a recessed service hatch.
    for j, k in enumerate('xptwB'):
        c.poly([(41+j, 136+j), (174, 136+j), (194-j, 148), (189-j, 155),
                (163, 165-j), (52, 165-j), (37+j, 154)], K[k])
    c.bar(45, 147, 144, 'mgfffpp')
    for x in range(55, 174, 13):
        c.vl(x, 154, 6, 'PARCHMENT')
        c.hl(x+3, 156, 5, 'SAND')
    c.slab(143, 140, 24, 20, 'xpfgm', 5)
    letters(c, 151, 147, '09', 'B')
    # Curled seed husk around the bow light.
    for i, k in enumerate('xalyY'):
        c.poly([(166+i, 160), (176, 136+i), (190, 139+i),
                (202-i, 147), (190, 155-i), (176, 160-i)], K[k])
    c.line(171, 156, 195, 147, 'OCHRE', 2)
    c.tile(181, 146, '.xpppx. pYBBByp .pfffp.')
    c.tile(166, 143, 'pppppppp pBttttBp ptTttttp pttttTtp pBttttBp pppppppp')
    for x in (74, 130, 169):
        c.tile(x, 158, '..ttt.t. .tdt.t.. tt......')
    for x in (51, 155):
        c.tile(x, 161, 'xpppppx pRYYRrp .xxxxx.')
    for x in (71, 95, 119):
        c.slab(x, 123, 22, 34, 'xalyY', 6)
        c.bar(x+2, 129, 18, 'Yla')
        c.bar(x+2, 149, 18, 'Yla')
        for i in (3, 16):
            c.bar(x+i, 126, 27, 'awB', True)
        c.tile(x+7, 135, '......pp pp...pgp pgp.pgf. .pfppp.. ...p.... ...p.... ..ppp...')
        c.tile(x+7, 148, 'xppppppx pBwwwwip piipppip .pByylp. .pyllap. .pppppp.')
        c.bar(x+6, 124, 10, 'BYla')
        c.tile(x+2, 132, 'pwwp ptip ptip .pp.')
    for y in (133, 150):
        c.slab(29, y-5, 44, 17, 'xpfgm', 6)
        c.slab(23, y-3, 18, 13, 'xpiwB', 3)
        for x in range(26, 40, 4):
            c.bar(x, y-2, 11, 'xpwi', True)
        c.bar(43, y-4, 14, 'xlyBx', True)
        for x in range(52, 66, 4):
            c.line(x, y, x-2, y+6, 'PINE', 2)
        c.hl(49, y-3, 16, 'MINT')


    # Open boarding well and tread plates.
    c.slab(117, 136, 21, 27, 'xpbiB', 4)
    c.r(120, 139, 15, 21, 'BOG')
    c.tile(121, 141, 'pggggp pmYRfp pppppp')
    for j in range(20):
        x = 119-j//3
        c.hl(x, 160+j, 18+j//3, K['wibp'[j%4]])
        for u in (x, 135):
            c.tile(u, 160+j, 'pYl')
    c.bar(109, 180, 30, 'Bwip')
    c.bar(111, 184, 26, 'ylp')


def produce(c, x, y):
    shadow(c, x+13, y+15, 17)
    for i in range(5):
        c.tile(x+5*i, y-4+i%2, '..gp.. .hRRr. hRRRrr .RRrr. ..rr..' if i%2 else '..pp.. .Yyyl. Yyyyll .yyll. ..ll..')
    c.slab(x, y, 27, 15, 'EdTtw')
    for j in (4, 9):
        c.bar(x+3, y+j, 21, 'dtT')
    for i in (2, 21):
        c.bar(x+i, y+1, 13, 'dwt', True)
        c.p(x+i+1, y+4, 'COCOA')


def terrace():
    c = Garden(W, 264)
    sky(c, 138, 41)
    # A roof seam catches the reflection of the near mirror.
    c.line(68, 0, 96, 69, 'LICHEN', 2)
    c.line(68, 0, 96, 69, 'BONE')
    # Side-on view across the adjoining barrels of glass.
    for x in range(-37, 274, 73):
        for j in range(4):
            rib(c, x+22-j*7, 99, 32+j*2, 30+j*5, 'iBm' if j < 3 else 'pBif', 124)
    rib(c, 104, 113, 120, 131, 'pmBifp', 150)
    c.r(0, 91, W, 50, 'OLIVE')
    for x in range(-30, 240, 31):
        for i in range(3):
            a = x+(x-108)*i//9
            c.bar(a, 91+i*11, 33+i*4, 'mgfggfgilop')
            for j in range(2, 32, 8):
                c.tile(a+j, 90+i*11, '.m..m.. ggmgggm .fgfgf. ..pfp..')
    for x in range(-4, W+20, 24):
        dx = (x-108)//4
        for i in range(33):
            u = x+dx*i//32
            c.bar(u, 91+i, 1, 'pmifp', True)
            if i % 6 == 0:
                sprig(c, u+9, 93+i, i%12, (x+i)%3 == 0)
                sprig(c, u+19, 95+i, i%12 == 0, (x+i)%4 == 0)
    c.bar(0, 124, W, 'mggfppiwip')
    for x in range(5, W, 23):
        c.bar(x, 114, 21, 'pBiop', True)
    c.bar(0, 114, W, 'BYlp')
    c.bar(0, 134, W, 'iwwitpb')
    for x in range(5, W, 23):
        c.bar(x, 125, 16, 'pmiop', True)
        c.tile(x-1, 114, 'mBBBBBm .lyyyl. .paYap. ..ppp..')
    deck(c, 141)
    for x in (-23, 183):
        bed(c, x, 155, 55, 22, True)
    for j, k in enumerate('xpfgyYpi'):
        c.ell(108, 174-j//2, 104-2*j, 28-j, K[k])
    for x in range(27, 195, 20):
        c.line(x, 168, x+(x-108)//6, 190-abs(x-108)//8, 'OLIVE')
    for x in (52, 108, 164):
        c.line(x-7, 193, x, 188, 'YELLOW', 2)
        c.line(x, 188, x+7, 193, 'YELLOW', 2)
    for side in (-1, 1):
        for j in range(1, 5):
            x = 108+side*(38+8*j)
            c.line(x, 170, x+side*4, 182, 'OLIVE')
            c.line(x+1, 170, x+side*4+1, 182, 'YELLOW')
        c.hl(108+side*32-9, 186, 18, 'LEAF')
    for x in (17, 198):
        c.bar(x, 117, 35, 'pwiop', True)
        c.bar(x-3, 116, 11, 'BYlap')
        for j in range(-15, 16, 2):
            c.p(x+2+j, 111+j*j//18, 'ICE')
            c.p(x+2+j, 110+j*j//18, 'BONE')
    barge(c)
    for x, y in ((13, 182), (157, 181)):
        produce(c, x, y)
    c.r(78, 186, 21, 8, 'LICHEN')
    letters(c, 80, 187, '03', 'B')
    c.bar(90, 187, 8, 'YY')
    c.bar(90, 190, 6, 'YY')
    c.bar(0, 201, W, 'iwwiitbp')
    c.bar(0, 209, W, 'mfgffppfpp')
    for x in range(12, W, 32):
        c.bar(x, 208, 12, 'pmyop', True)
        c.tile(x, 213, 'ppppp pBYyp .ppp.')
    c.bar(0, 220, W, 'Yylap')
    for x in range(12, W, 32):
        c.bar(x+1, 201, 7, 'ibw', True)
        c.tile(x-1, 220, 'BYwwYB ltyytl .pppp.')
        c.bar(x+2, 222, 3, 'pb', True)
    # Arrivals easel and hooked irrigation line.
    for x in (180, 199):
        c.bar(x, 174, 27, 'Edtw', True)
    c.slab(176, 165, 30, 28, 'xdtwB')
    c.r(179, 168, 24, 22, 'PINE')
    for i, word in enumerate(('PAD', '03 09', '04 12')):
        letters(c, 181, 169+i*7, word, 'B' if i else 'G')
    wall_tools(c, 58, 202)
    for i in range(4):
        sprig(c, 137+i%2*4, 205+i*5, i%2, i==0)
    for j, k in enumerate('xaly'):
        for a, b in [((40, 207), (52, 192)), ((52, 192), (52, 178)), ((52, 178), (88, 165))]:
            c.line(a[0]+j, a[1], b[0]+j, b[1], K[k])
    c.tile(85, 160, '.ppppppp. pBwwwwwip piippppip .pYyyylp. .ppppppp.')
    # The irrigation reel has been left unspooled.
    c.ell(42, 229, 26, 3, 'MOSS')
    for j, key in enumerate('xly'):
        for a, b in [((38, 215), (49, 229)), ((49, 229), (72, 228)), ((72, 228), (79, 223))]:
            c.line(a[0], a[1]-j, b[0], b[1]-j, K[key])
    c.bar(76, 220, 9, 'pBwpx')
    c.slab(23, 221, 34, 9)
    for i in range(9):
        c.ell(35+i, 212, 13, 14, K['xpaylylya'[i]])
    for r, key in zip((13, 12, 10, 8, 6, 4, 2), 'xpgyapB'):
        c.ell(44, 212, r, r, K[key])
    c.line(44, 212, 50, 208, 'DUNE', 2)
    c.tile(49, 207, 'Bwwd wttd')
    # Single-wheel barrow parked under the arrivals board.
    shadow(c, 21, 196, 18)
    c.oval(13, 195, 6, 5, 'xpi')
    c.ell(13, 193, 2, 2, 'DUNE')
    c.line(16, 192, 42, 184, 'COCOA', 2)
    c.line(31, 188, 32, 196, 'PINE', 2)
    c.tile(10, 181, 'BYYYYYYYYYYYYYYYYYYYYYYY .ylllllllllllllllllllla. ..lyyyyyyyyyyyyyyyyyla.. ...lyyyyyyyyyyyyyyyla... ....laaaaaaaaaaaaaaa.... .....dddddddddddddd.....')
    shadow(c, 169, 231, 30)
    for x in (154, 181):
        c.oval(x, 228, 6, 5, 'xpi')
        c.ell(x, 226, 2, 2, 'DUNE')
    c.line(180, 215, 200, 201, 'DUNE', 3)
    bed(c, 144, 207, 46, 16, True)
    for y in (212, 217):
        c.bar(145, y, 44, 'wTd')
    c.tile(161, 210, 'BBBBBBBB BttttwwB BwwwwtwB BttwwwwB wwwwwwww')
    return c


def sack(c, x, y, size, open_top=False):
    shadow(c, x, y, size+4)
    for j, k in enumerate('dtw'):
        c.rrect(x-size+j, y-2*size+j, 2*(size-j), 2*size-j-1, size//2, K[k])
    for i in range(3):
        c.line(x-size+3+i, y-6, x-size+3+i, y-size-3, 'BONE')
    c.line(x+size-3, y-4, x+size-5, y-9, 'SAND')
    c.line(x-size+2, y-3, x-2, y-5, 'SAND')
    for j in range(2):
        c.line(x+size-3-j, y-2*size+6, x+size-4-j, y-size+3, 'TAWNY')
    c.line(x-size+3, y-2*size+5, x-2, y-2*size+3, 'BONE')
    c.tile(x-3, y-size-4, '...a... .a.a.a. .la.al. ..aaa.. .l.a.l. ..lal.. ...a... ...a...')
    top = y-2*size
    if open_top:
        c.oval(x, top+2, size, 3, 'dtBa')
        c.ell(x, top-3, size-3, 4, 'LEMON')
        for i in range(12):
            c.p(x+(i*7)%(2*size-8)-size+4, top-5+i%4, 'YELLOW' if i%2 else 'MUSTARD')
    else:
        c.tile(x-5, top-5, 'wwB.wwBww. .wBwtwBt.. ..twwtt... .ppgggpp.. ..ttdtt... .Bt.w.tt.. Bt..w..tt.')


def balance(c):
    shadow(c, 107, 184, 33, 5)
    for x in (70, 136):
        shadow(c, x, 178, 16, 3)
    c.slab(84, 173, 46, 12, 'xalyY', 4)
    c.slab(92, 168, 30, 11, 'xpfgm', 4)
    c.bar(102, 124, 50, 'xpayBYylapx', True)
    for y in (131, 158, 166):
        c.bar(100, y, 15, 'Yylad')
    # Knife edge and curved pointer scale behind the beam.
    for r, k in zip((16, 15, 13, 12), 'xpaw'):
        c.ell(107, 127, r, r, K[k])
    for i in range(-4, 5):
        a = i*.31
        c.line(round(107+11*math.sin(a)), round(127-11*math.cos(a)),
               round(107+8*math.sin(a)), round(127-8*math.cos(a)), 'DUNE')
    c.line(107, 127, 104, 115, 'CRIMSON', 2)
    for j, key in enumerate('xYylapx'):
        c.line(69, 128+j, 137, 119+j, K[key])
    for x, y in ((70, 131), (136, 122)):
        for dx in (-16, 0, 16):
            c.line(x, y, x+dx, y+29, 'BOG')
            c.line(x+1, y, x+dx+1, y+29, 'PARCHMENT')
        c.oval(x, y+1, 4, 3, 'xly')
        c.ell(x, y+29, 17, 4, 'DUNE')
        if x < 100:
            c.ell(x, y+28, 13, 5, 'LEMON')
            for i in range(23):
                c.hl(x+(i*7)%19-10, y+24+i%5, 2, 'YELLOW' if i%2 else 'MUSTARD')
        else:
            for dx, h in ((-10, 8), (-2, 12), (6, 6)):
                c.slab(x+dx, y+31-h, 7, h, 'xboiw')
                c.bar(x+dx+2, y+29-h, 3, 'Yla')
        for j, k in enumerate('BYylaadx'):
            c.hl(x-17+j, y+30+j, 35-2*j, K[k])
    c.oval(107, 130, 7, 6, 'xplyB')
    c.ell(107, 127, 3, 3, 'PINE')


def loft(c):
    c.r(0, 0, W, 101, 'MOSS')
    for x in range(0, W, 12):
        c.bar(x, 0, 94, 'pboooobbobbb', True)
    # Narrow skylight between two heavy rafters.
    c.bar(0, 7, W, 'dttwBBBBQQQQQQBBBBYyad')
    for x in range(-5, W, 26):
        c.line(x, 10, x+9, 24, 'LICHEN', 3)
        c.line(x, 10, x+9, 24, 'BONE')
    for x in range(-1, W, 72):
        c.bar(x, 0, 90, 'EdTwtTuddE', True)
        for sign in (-1, 1):
            for i, k in enumerate('EddTTtw'):
                c.line(x+4, 50-i, x+sign*41, 9-i, K[k])
        c.tile(x, 38, 'pppppppppp pmiBiBiip. piffffbp.. .pifffp... ..pibp.... ...pp.....')
    for x, y, size in [(6, 52, 9), (24, 51, 11), (47, 53, 9),
                       (158, 52, 10), (182, 50, 12), (205, 53, 9)]:
        sack(c, x, y, size, x==47)
    for x, w in ((0, 82), (138, 78)):
        c.bar(x, 51, w, 'BYwtTTudddEp')
        for u in range(x+5, x+w, 18):
            c.tile(u, 54, 'dwwtd dTETd dTTTd .dud. .dEd. ..E..')
            c.tile(u+6, 50, 'Yl..y. .y.yY. .ly.l. .la... ..l...')
    for x, end, width in ((87, 68, 8), (102, 72, 3), (136, 71, 10)):
        c.poly([(x, 22), (x+width, 22), (x+width-15, end), (x-20, end)], 'YELLOW')
        c.line(x+2, 22, x-18, end, 'LEMON')
    # Hoist fixed to the ridge, return rope and empty hook.
    c.bar(0, 0, W, 'wtTudE')
    c.bar(108, 2, 26, 'pBwtdp', True)
    for x, h in ((101, 29), (119, 19)):
        c.bar(x, 32, h, 'dYl', True)
    for r, k in zip((10, 9, 7, 5, 3, 1), 'xlydpB'):
        c.ell(111, 32, r, r, K[k])
    c.tile(99, 57, 'pwiip... .pip.... .pip..pi .pip.pip ..pwwwp. ...ppp..')
    c.tile(116, 50, 'pwwwwp .pwwp. .pttp. .dttd. dtwwtd')


def seed():
    c = Garden(W, 264)
    loft(c)
    for x in (0, 173):
        bed(c, x, 81, 45, 94, True)
    c.slab(42, 76, 134, 104, 'xdtwB')
    rng = Random(47)
    # Apothecary jars, some nearly empty, above the card catalogue.
    for x in range(47, 171, 12):
        y = rng.randrange(67, 74)
        c.slab(x, y, 10, 87-y, 'xpFmQ', 3)
        c.bar(x+1, y-2, 8, 'wTd')
        c.r(x+2, y+5, 6, 80-y, K[rng.choice('oTlyg')])
        c.vl(x+2, y+2, 6, 'ICE')
        c.tile(x+3, 78, 'BBBB BttB wwww')
    c.bar(43, 87, 132, 'Bwtdd')
    opened = ((61, 104), (125, 92), (93, 104))
    for y in range(92, 170, 12):
        for x in range(45, 166, 16):
            pull = 3 if (x, y) in opened else 0
            c.r(x, y, 16, 12, 'DUNE')
            c.slab(x, y+pull, 15, 12, rng.choice(('dtwTB', 'dtTwB', 'dtTwB')))
            if pull:
                c.r(x-1, y+12, 17, 5, 'COCOA')
            c.r(x+2, y+3+pull, 10, 6, 'DUNE')
            c.r(x+3, y+3+pull, 9, 5, 'BONE')
            c.tile(x+4, y+4+pull, rng.choice(('...p... .pp.pp. ...p...', '....dd. .ddd... .....d.', '.d..d.. ..dd.d. .d....d')))
            c.vl(x+12, y+4+pull, 4, 'COCOA')
    for x, y in opened:
        c.r(x, y-1, 15, 6, 'COCOA')
        c.tile(x+1, y-5, 'BBBBBB....... BggggB.BBBBB. BwpwwB.BhRrB. BpppwB.BRRrB. BwpwwB.BwgwB. BttttB.BwgwB. wwwwww.BtttB. tttttt.wwwww.')
        c.bar(x-1, y+3, 17, 'Bwt')
    # Recessed bay keeps the swinging pans clear of the card pulls.
    c.slab(63, 110, 90, 65, 'xpfgm', 7)
    for x in range(66, 151, 7):
        c.bar(x, 114, 59, 'pfppppb', True)
    for y in (119, 164):
        c.bar(65, y, 86, 'fgp')
        for x in (76, 106, 136):
            c.tile(x, y, 'pip pmp pfp')
    # Grain hoppers with slide gates, lever knobs and angled chutes.
    for x in (0, 29):
        c.bar(x, 82, 90, 'xpfgp', True)
        c.slab(x, 87, 29, 43, 'xpfgm', 5)
        c.bar(x-1, 86, 31, 'Yylap')
        for j, k in enumerate('xpf'):
            c.poly([(x+j, 126), (x+29-j, 126), (x+19-j, 142),
                    (x+10+j, 142)], K[k])
        c.slab(x+8, 94, 13, 30, 'xpiwB')
        c.r(x+11, 99+x//4, 7, 22-x//4, 'LEMON')
        for i in range(100, 121, 4):
            c.hl(x+11, i, 3, 'OCHRE')
        c.bar(x, 124, 29, 'myap')
        c.bar(x+9, 140, 12, 'pYlap')
        for j, k in enumerate('xpiwB'):
            c.line(x+12+j, 145, x+17+j, 156, K[k])
        c.line(x+18, 142, x+24, 137, 'DUNE', 2)
        c.ell(x+25, 137, 3, 3, 'RED')
    # Hung price slate. Reference prices in credits, in two directions.
    c.bar(151, 52, 53, 'Ywlbp')
    for x in (161, 193):
        c.bar(x, 54, 45, 'dw', True)
        c.tile(x-2, 52, 'YwwwYl ltddtl bByypb .pwwp. .bttb.')
    c.slab(150, 94, 55, 68, 'xdtwB', 4)
    c.r(154, 98, 47, 60, 'PINE')
    for j, (word, price) in enumerate([('SELL', ''), ('CROPS', '4'), ('RATIONS', '10'),
                                     ('WANTED', ''), ('FUEL', '14'), ('PARTS', '48')]):
        y = 102+9*j
        letters(c, 157, y, word, 'B' if price else 'G')
        letters(c, 198-4*len(price), y, price, 'B')
        if not price:
            c.hl(154, y+6, 47, 'LICHEN')
    c.bar(154, 127, 47, 'g')
    for x in (152, 200):
        c.tile(x, 96, 'Byd lad')
        c.tile(x, 156, 'Byd lad')
    c.bar(158, 158, 8, 'Bw')
    deck(c, 175)
    c.slab(29, 174, 157, 35, 'xdtwB')
    for x in range(32, 182, 10):
        c.bar(x, 188, 19, 'pgfffffgpp', True)
        c.p(x+2, 192, 'MINT')
    c.bar(28, 181, 161, 'BwwTtddp')
    for x in range(42, 179, 30):
        c.bar(x, 182, 7, 'tw', True)
        c.tile(x-1, 187, 'iYyw ptlp .pp.')
    c.tile(86, 191, 'ddddddddddddddddddd wtttttttttttttttttw ttdtttttttttttttdtt ddddddddddddddddddd')
    for i in range(4):
        sprig(c, 146+i%2*5, 190+i*5, i%2, i==0)
    balance(c)
    # Open ledger, ink bottle, packet pile and call bell.
    c.oval(69, 183, 13, 2, 'bo')
    c.tile(57, 171, 'EEEEEEEEEEEEEEEEEEEEEE EwBBBBBBBBwBwwwwwwwwBE EwdttttwwwtBtttttttwBE EwBBBBBBBBtBBBBBBBBBBE EwdwwddtwwtBddwdwdwwBE EwdwddwwwwtBdwdwwwwwBE EwwwwwwwwwtBwwwwwwwwBE EwddwwddwwtBdwwdddwwBE EwwwwwwwwwtBwwwwwwwwBE EwwwwwwwwwtBwwwwwwwwBE EdttttttttdtttttttttdE EEEEEEEEEEEEEEEEEEEEEE')
    c.tile(77, 173, '.ppppp. ..wiw.. .pxxxp. pBfxxpp pmfxxpp pfxxxpp .ppppp.')
    for j in range(3):
        c.bar(133+j, 179-3*j, 14, 'Bwtd')
    c.tile(136, 169, 'BBBBBBBBBBB wwgfgwwtttw wwwgwwwwwww')
    shadow(c, 157, 182, 10, 3)
    c.tile(150, 168, '.....ppp..... .....yyl..... ......a...... ....pYYYp.... ...pYByylp... ..pYByyyllp.. ..pyByyyllp.. .pyyyyyyllap. .plyyyyyllap. pYyyyyyyyylap ppppppppppppp .dtttttttttd. ppppppppppppp')
    for x, y, size in [(18, 186, 14), (41, 188, 12), (183, 196, 14), (206, 194, 11),
                       (30, 211, 13), (54, 209, 11), (169, 211, 11), (198, 215, 16)]:
        sack(c, x, y, size, x in (41, 54, 169))
    c.bar(0, 212, W, 'iwwitbp')
    c.bar(0, 219, W, 'Ylofpp')
    for x in range(8, W, 32):
        c.bar(x, 212, 13, 'pmifp', True)
        c.tile(x-1, 218, 'mBBBBBm .lyyyl. .paYap. ..ppp..')
    shadow(c, 177, 232, 16)
    for x in (169, 181):
        c.bar(x, 214, 18, 'Eduw', True)
    c.bar(172, 224, 10, 'tud')
    c.oval(177, 215, 14, 5, 'EduTw')
    c.hl(169, 209, 14, 'BONE')
    # Loose grain, scoop and a folded tally slip.
    sack(c, 35, 232, 13, True)
    c.line(38, 201, 47, 192, 'DUNE', 3)
    c.tile(33, 198, '....wiw. .Biwiw.. Biiiiw.. iwiiw... .iww....')
    for i in range(24):
        c.hl(44+rng.randrange(23), 227+rng.randrange(9), 2, rng.choice(('YELLOW', 'MUSTARD')))
    c.tile(133, 184, 'BBBBBBBBB BttttBttB BwwwwwwwB BtttBBttB BwwwwwwwB BttttwwtB wwwwwwwww')
    return c


VENUES = {
    'sunstead_table': (table, [[111, 235], [64, 234], [28, 230], [155, 232], [33, 168], [149, 168]],
                       [[-1, 'idle'], [1, 'idle'], [1, 'idle'], [-1, 'idle'],
                        [1, 'work'], [-1, 'idle']], [[0, 34, 166], [184, 215, 166]]),
    'sunstead_terrace': (terrace, [[109, 235], [77, 233]],
                         [[-1, 'idle'], [1, 'idle']], [[65, 135, 204]]),
    'sunstead_seed': (seed, [[65, 234], [133, 235]],
                      [[1, 'idle'], [-1, 'work']], [[59, 155, 215]]),
}


def write_all(out):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    for name, (paint, feet, crowd, lanes) in VENUES.items():
        paint().save(out/(name+'.png'))
        (out/(name+'.json')).write_text(json.dumps(dict(feet=feet, crowd=crowd, lanes=lanes)))


if __name__ == '__main__':
    write_all(sys.argv[1] if len(sys.argv) > 1 else OUT)
