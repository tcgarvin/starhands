"""Milkglass, on the salt sea. Bake with python3 tools/art_src/v4/milkglass.py."""
import json
import math
import random
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix
from v3.canvas import Canvas, RGB, ROOT
from v4.rooms import OUT
from v4.venues import TYPE

SPACE = Path(ROOT) / 'tools/art_src/space'
DOC = Path(ROOT) / 'docs/art/milkglass'
K = dict(zip('vndsihmpcbSwDgfIBkurRPLCHtEoFAOGZea',
             ('VOID NIGHT DUSK SLATE STEEL HAZE MIST PALE CLAY BLUSH SHELL IVORY '
              'DEEPSEA GLASS FROST ICE BONE SOOT GUNMETAL WINE CRIMSON ROSE LIME '
              'CHARTREUSE RUST COPPER BRASS ORANGE FLARE ENAMEL OXIDE GOLD CREAM SEAFOAM RED').split()))


def bar(c, x, y, length, keys, vert=False):
    c.bands(x, y, length, [K[k] for k in keys], not vert)


def tile(c, x, y, rows):
    for j, row in enumerate(rows.split()):
        for i, k in enumerate(row):
            if k != '.':
                c.p(x+i, y+j, K[k])


def typeface(c, x, y, text, key, size=1):
    for ch in str(text):
        for j, bits in enumerate(TYPE[ch]):
            for i in range(3):
                if int(bits) & (4 >> i):
                    c.r(x+i*size, y+j*size, size, size, K[key])
        x += size*4


def line(c, pts, key, w=1):
    for a, b in zip(pts, pts[1:]):
        c.line(*a, *b, K[key], w)


def plate(c, x, y, w, h, keys='vsihm'):
    # Recessed top, reflected light along the foot.
    border, shade, body, light, edge = (K[k] for k in keys)
    c.chamfer(x, y, w, h, 1, border)
    c.r(x+1, y+1, w-2, h-2, body)
    c.hl(x+1, y+1, w-2, shade)
    c.vl(x+w-2, y+1, h-2, shade)
    c.hl(x+1, y+h-2, w-2, light)
    c.hl(x+2, y+h-2, min(6, w-4), edge)
    c.vl(x+1, y+2, h-4, light)


def tint(c, x, y, rx, ry, cold=True):
    for r, src, dst in ((1, 'vndsicbShm', 'ndDggmhpmf' if cold else 'ndicbbSwSw'),
                        (.58, 'ndDgimhfp', 'dDgfhmfII' if cold else 'sscbSwwwB')):
        lut = {K[a]: K[b] for a, b in zip(src, dst)}
        c.ell(x, y, rx*r, ry*r, lambda i, j, p: lut.get(p))


def salt(c, x, y, w, h, beds='cbbcbSbbSSwwS', face=0):
    """Bedding planes with pinch-outs, inclusions and short saw kerfs."""
    rng = random.Random(131*x+29*y+w)
    for j in range(h):
        k = beds[j % len(beds)]
        bar(c, x, y+j, w, k)
        a = x + rng.randrange(4)
        while a < x+w:
            length = min(rng.randint(2, 19), x+w-a)
            change = rng.choice((-1, 1))
            alt = 'cbSw'[max(0, min(3, 'cbSw'.index(k)+change))]
            bar(c, a, y+j, length, alt)
            a += length+rng.randrange(7, 55)
    for _ in range(w*h//128):
        a, b = rng.randrange(x, x+w-3), rng.randrange(y, y+h-1)
        tile(c, a, b, rng.choice(('S.w .S.', 'b.. cc.', '.ww .S.', 'b.c .b.')))
    if face:
        for i in range(x+face, x+w, face):
            bar(c, i, y, h, 'bS', True)
            tile(c, i-1, y, 'cbS .c.')


def deck(c, y, end=240, pitch=32):
    rng = random.Random(y)
    for j in range(y, end):
        bar(c, 0, j, 216, {0:'b', 1:'S', 2:'p', 9:'S', 10:'B', 17:'p'}.get(j-y, 'w'))
        for _ in range(5):
            bar(c, rng.randrange(216), j, rng.randrange(2, 13), rng.choice('SppBw'))
    for x in range(108-5*pitch, 216+pitch, pitch):
        a = x+round((x-108)/7)
        c.line(x, y+1, a, end-1, 'SHELL')
        c.line(x+1, y+2, a+1, end-1, 'BONE')
        tile(c, a+3, end-4, 'SS. .wB')
    bar(c, 0, end-2, 216, 'BS')


def flats(c, horizon, end, comet):
    rng = random.Random(horizon)
    for _ in range(83):
        c.p(rng.randrange(216), rng.randrange(horizon), K[rng.choice('siiihmp')])
    x, y = comet
    for length, rise, key in ((48, 17, 'C'), (39, 3, 'L')):
        for i in range(length):
            j = y - round(i*rise/length)
            if i < length-10 or i % 5 < 3:
                c.p(x+i, j, K[key])
            if i < length//2:
                c.p(x+i, j+1, K['L'])
    tile(c, x-2, y-1, '..CBB. .IBBBC ..IC..')
    tile(c, x+12, y-6, '................f ......II......... .......I.......I. I................')
    for i in range(216):
        top = horizon+round(((i-108)/45)**2)
        bar(c, i, top, 1, 'BwSSwbSwwp')
        c.vl(i, top+10, end-top-10, 'IVORY')
    for j in range(horizon+7, end):
        for _ in range(5):
            bar(c, rng.randrange(216), j, rng.randrange(3, 32), rng.choice('bpSSw'))
    for a in (0, 1):
        for j in range(1, end-horizon-6):
            i = 100+round((j**1.6)*.95)+a*(j+2)
            bar(c, i, horizon+6+j, 2+j//4, 'b' if j%3 else 'S')
    # Brine huts on the far shore.
    for x, w in ((7, 27), (29, 16), (55, 7), (149, 22), (164, 8), (183, 36)):
        y = horizon+round(((x-108)/45)**2)
        h = rng.randrange(2, 7)
        c.r(x, y-h, w, h+1, 'HAZE')
        bar(c, x-1, y-h, w+2, 'mp')
        for i in range(x+2, x+w, 4):
            bar(c, i, y, 2, 'I')
        if h > 4:
            bar(c, x+3, y-h-5, 5, 'h', True)
            c.p(x+3, y-h-5, 'ROSE')


def crawler(c, x, y):
    tile(c, x, y, """
    .......P......................
    .......i.......kkkkkkk........
    ..hhh..s......kmppppphk.......
    .kmmhkkk..kkkkkgIDgfDDk.......
    .kiskhpikkbSSbkgfDggDDk.......
    .kmmkhmikkbcbckDDDDssskk..ik..
    kkkkkkkkkkkkkkhmmbbbSSSwkkihk.
    kippihhhbhhhhiihhcchhhikkihhk.
    .kkkkkkkkkkkkkkkkkkkkkk.kiphk.
    .kimmimimimikkimmimimikkkipmk.
    .kiskiskskhikkiskiskshik..ipmk
    ..kkkkkkkkkk..kkkkkkkkk...kkkk
    """)


def steam(c, x, y, bends, scale=1):
    """Alternately split and rejoin the ribbons at the curl."""
    for i, offset in enumerate(bends):
        j = y-i
        a = x+offset*scale
        if i < len(bends)-3:
            bar(c, a-1, j, 2+int(i%12 < 5), 'I')
            if 4 < i < len(bends)-7 and i%13 in range(4, 10):
                bar(c, a-4, j, 2, 'p')
        elif i%2:
            c.p(a, j, 'ICE')


CURL = (0,0,-1,-2,-2,-3,-3,-3,-2,-2,-1,0,2,3,4,5,5,5,5,4,4,3,2,0,-2,-3,-4,-4,-4,-3,-2,0,2,4,7)
WISP = (0,1,2,2,3,3,3,2,1,-1,-2,-4,-5,-5,-5,-4,-3,-2,0,1,1,1,0,-2)


def pool(c, x, y, w, h, deep):
    rng = random.Random(x)
    for j in range(h):
        inset = round((h-j)*.39)
        length = w-inset*2
        a = x+inset
        shade = ('DDggg' if deep else 'Dggff') + ('g' if deep else 'f')*h
        bar(c, a-2, y+j, length+4, 'I')
        bar(c, a, y+j, length, shade[j])
        for i in range(8):
            b = rng.randrange(a+1, a+length-11)
            col = rng.choice('gffD' if deep else 'gffI')
            if abs(b-105) < 18+int(j*.4):
                col = rng.choice('fIfp')
            bar(c, b, y+j, rng.randint(2, 11), col)
        if j%3 == 1:
            bar(c, a, y+j, rng.randrange(4, 12), 'f')
            bar(c, a+length-7, y+j, 7, 'f')
    for _ in range(w*h//90):
        i = rng.randrange(x+15, x+w-20)
        j = rng.randrange(y+2, y+h-1)
        tile(c, i, j, rng.choice(('..II fI..', 'I..II', 'ffI..', 'II..p', '...fI ffI..')))
    bar(c, x, y+h-2, w, 'fI')


def towels(c):
    # Peg rack. One strap is still dangling, one bare hook.
    plate(c, 9, 100, 50, 49, 'dcbSw')
    bar(c, 11, 103, 46, 'cSwb')
    for x in (15, 29, 42, 53):
        tile(c, x, 104, 'ksk hmk mps .s.')
    for x, h in ((12, 7), (39, 4)):
        line(c, [(x+1,111+h),(x+4,106),(x+9,111+h)], 'k')
        tile(c, x, 109+h, 'kkkkkkkkkkk kIfgkkkIfgk kgDDgkgDDgk .kkk...kkk.')
    bar(c, 6, 121, 56, 'ksimpk')
    for x, width, h, colors in ((11,10,20,'ihmp'), (24,14,24,'gIfI'), (41,12,18,'rcbS')):
        a,b,d,e = colors
        c.r(x, 121, width, h, K[d])
        bar(c, x, 121, h, a+b, True)
        bar(c, x+width-4, 122, h, b+a+b, True)
        bar(c, x+1, 121, width-2, e)
        bar(c, x, 118+h, width, b+e+d+a)
        tile(c, x+2, 123, e+e+'. '+e+'..')
        bar(c,x+3,125,h//3,e,True)
        bar(c,x+2,115+h,width-4,a+e)
    # Token abacus.
    plate(c, 15, 87, 36, 13)
    for j, n in ((90, 5), (94, 2)):
        bar(c, 18, j, 30, 'nm')
        for i in range(7):
            tile(c, 18+3*i+(9 if i>=n else 0), j-1, 'rc bS Sw')


def pump(c):
    for x in (170, 187):
        bar(c, x, 88, 71, 'ksifImsk', True)
        for j in (94, 145):
            bar(c, x-1, j, 10, 'vhimv')
    plate(c, 159, 102, 42, 39)
    plate(c, 162, 105, 24, 31, 'dihmp')
    bar(c, 165, 108, 18, 'sDDDDDDDDs')
    tint(c, 174, 113, 15, 9)
    typeface(c, 167, 110, '42', 'I')
    tile(c, 176, 110, 'II. I.I .I.')
    for j in (121, 125, 129):
        bar(c, 166, j, 15, 'nshp')
    bar(c, 188, 106, 9, 'nDDDDDDDDDDDDDDDDDDs')
    for j in (109,113,117,121):
        bar(c, 190, j, 5, 'fI' if j > 109 else 'gi')
    tile(c, 189, 128, '.kkkkk. krRPPck kcRRRck .kkkkk.')
    bar(c, 131, 143, 52, 'nsgfIgsn')
    for x in (136, 149, 174):
        bar(c, x, 142, 10, 'dihms', True)


def tea(c):
    # Feet and a slatted bench projecting over the apron.
    for x in (156,196):
        bar(c, x, 202, 19, 'ksihmk', True)
        bar(c, x-2, 219, 11, 'ipk')
    bar(c, 151, 198, 58, 'kSwwbcbwk')
    tile(c, 164, 175, """
    .......kkk.......
    ......khphk......
    ..kkkkkkkkkkkkk..
    .kshmmppppppphsk.
    .kksssssssssskkk.
    .kmhiihhhhhhhisk.
    .kmhihmmmhmphisk.
    .kmhigDDDDghhisk.
    .kphigDffDghhisk.
    .kphigDIfDghhisk.
    .kphigDffDghhisk.
    .kmhigDDDDghhisk.
    .kmhiihhhhhhhisk.
    .kmpmmmmmmmppmhk.
    .kkssiiiiiiiiskk.
    .kcbSSSSSSSSSbck.
    .kccccccccccccck.
    ..kkkkkkkkkkkkk..
    ...kmk.....kmk...
    ...kmk.....kmk...
    ...kmk.....kmk...
    ...kmk.....kmk...
    ...kkk.....kkk...
    """)
    tile(c, 158, 185, '..kkk.. ...h... kkkkkkk kpphhmh kskkkkk .k.....')
    for x in (155, 185, 195):
        tile(c, x, 192, 'kcccck.. kwwSSkk. kwwSbksk kwwSbkk. .bSSb... ..kk....')
    steam(c, 188, 191, WISP[:12])


def baths():
    c = Canvas(216, 264)
    flats(c, 59, 84, (79, 51))
    for x in (6, 50, 154, 204):
        bar(c, x, 12, 76, 'ksihpmisk', True)
        for j in (29, 72):
            bar(c, x-1, j, 11, 'nishmpk')
    bar(c, 0, 0, 216, 'ddssiiisdhhisdhmmphiiimmpw')
    for x in range(-12, 216, 36):
        bar(c, x, 1, 22, 'sddsiihmp')
        bar(c, x+5, 11, 31, 'sihm')
        bar(c, x, 16, 10, 'nshmp')
    bar(c, 0, 79, 216, 'vssihmpwwSb')
    salt(c, 0, 90, 216, 124, 'cbcbSbSSbbSSw')
    # Four diminishing spillways, flanked by sunken slab seats.
    for n in range(4):
        a = 51+10*n
        j = 124-9*n
        salt(c, a, j, 216-a*2, 10, 'wSwccbbSSw')
        bar(c, a+1, j, 214-a*2, 'Bw')
    for x in (66, 129):
        tint(c, x+11, 130, 21, 20)
        plate(c, x, 126, 21, 8)
        bar(c, x+3, 128, 15, 'gfIf')
    c.remap(0,91,216,4,{'CLAY':'WINE','BLUSH':'CLAY','SHELL':'BLUSH'})
    towels(c)
    pump(c)
    for i in range(3):
        j = 149+i*15
        w = 49-9*i
        for a in (0, 216-w):
            bar(c, a, j, w, 'pwwBwSbcbbSwbcb')
            bar(c, a+5, j+4, w-12, 'cw')
    for a in (0, 177):
        bar(c,a,157,39,'bbcr')
        bar(c,a,169,39,'cbSSw')
    # Soap, three neatly folded hand towels and an open locker.
    plate(c, 6, 153, 28, 22, 'dsiim')
    bar(c, 9, 156, 21, 'n'*15)
    for a,j,w in ((10,166,18),(11,161,16),(13,157,14)):
        bar(c,a,j,w,'pmhim')
        tile(c,a+2,j,'I. hg gh')
    tile(c,32,144,'..gggggg... .gfIIIIfg.. gfffffffgg. ihppppppmhi .ksiiiiisk.')
    pool(c, 42, 142, 132, 16, False)
    pool(c, 18, 171, 180, 37, True)
    for x, y, h, w in ((91, 115, 31, 34), (68, 158, 18, 16), (132, 158, 18, 16)):
        bar(c, x-4, y-3, w+8, 'diipwk')
        rng = random.Random(x)
        for i in range(w):
            k = rng.choice('ggffI')
            bar(c, x+i, y, h, k, True)
            bar(c, x+i, y, 1, 'IIpf')
            bar(c, x+i, y+rng.randint(5,h-4), 3, 'I' if k=='f' else 'f', True)
        for i in range(13):
            a = x+rng.randrange(-4, w+2)
            b = y+h+rng.randrange(-1,4)
            tile(c, a, b, '..I.. .IIIf IIIff')
        bar(c, x-5, y+h+4, w+10, 'I')
    # Two bath caps, one pair of tinted cutter's goggles, towel on the other.
    tile(c, 88, 175, """
    ....kkkkkk.... ...kRRPPPRk... ..kRRPPRRRRk.. ..krrRRRRrrk..
    ..kkkkkkkkkk.. ..kIfgkkIfgk.. ..kgDDkkgDDk.. ..cbSSbbSSbc..
    ...cbSccSbc... ....cbbbcc.... ..gggffgggg... fffIIffggIIIf.
    """)
    tile(c, 115, 170, """
    .....gmmg..... ....gpIIpg.... ...gmpIImhg... ..gppppmmfmg..
    ..gmmmmffhmg.. ..gphhhhhhhg.. ..kcbbbbbcck.. ..cbSkbSkbc...
    ..cSSbbSSbc... ...bScSSbc.... ....cbbbc..... ..ggffgggg....
    ffIIIfgggfIIf.
    """)
    for x,y,bend in ((83,146,CURL), (133,145,WISP), (56,184,CURL), (154,184,WISP), (106,166,WISP)):
        steam(c, x, y, bend, -1 if x>110 else 1)
    for x in (35, 51):
        line(c, [(x,212),(x,185),(x+3,182),(x+7,182),(x+10,185),(x+10,196)], 'd', 4)
        line(c, [(x+1,212),(x+1,185),(x+4,183),(x+7,183),(x+11,185),(x+11,196)], 'm', 2)
        bar(c, x+1, 187, 21, 'I', True)
        bar(c, x+8, 197, 8, 'If')
    # Broken light on the surface, with the cascade reflected below it.
    for x,y in ((74,188),(133,185),(102,196),(67,201),(125,202),(84,195)):
        tile(c,x,y,'..IfI....... IIIII...III. ....fII.....')
    deck(c, 208)
    tint(c,113,209,32,6)
    for x in (19,186):
        bar(c,x,227,19,'mhhhmp')
        for a in range(x+1,x+18,3):
            bar(c,a,228,2,'idim',True)
    for x,y in ((28,212),(58,214),(146,218),(125,230)):
        tile(c,x,y,'.mpp.hhh. mphpppppp ..h...pm.')
    for x in (34, 50):
        tile(c, x, 208, 'dImsd dImsd kmmmk .iii.')
    c.ell(181,220,30,3,'SHELL')
    c.ell(181,220,24,1,'BLUSH')
    tea(c)
    for x,y in ((71,211),(78,214)):
        c.ell(x+3,y+7,5,2,'SHELL')
        tile(c,x,y,'..cc.. .bSPc. cRPRRc crrrRc .cbbc. .bSbc. .cbbc. .cccb.')
    for x,y in ((104,216),(92,224),(111,230),(136,212)):
        tile(c,x,y,'..pm. .mpmp mmpp. .m... ..p.. mmp..')
    return c


def courser(c):
    """Post boat, freshly out of the Night Mail run. The salt lights the keel."""
    # Windsock, tail stripe and single flared bell.
    bar(c, 51, 119, 18, 'kimk', True)
    tile(c, 39, 118, '..........PaaP ..PaaaaaaaaRRR aaaRRRrrr...rr RRr...........')
    c.poly([(46,125),(63,125),(96,144),(59,156)], 'SOOT')
    c.poly([(48,126),(62,126),(93,145),(60,154)], 'COPPER')
    line(c, [(50,126),(62,126),(87,141)],'E',3)
    line(c, [(52,134),(69,134),(84,141)],'a',3)
    line(c, [(52,134),(69,134),(84,141)],'w')
    bar(c, 39, 150, 29, 'knisnssisnnssihmk')
    for x in (38,42,53):
        bar(c, x, 148, 21, 'khisk', True)
    # Shoulder, belly and taper to the stem lamp.
    for x in range(64, 172):
        t = max(0,(x-132)/40)
        top = 138+round(18*t**1.7)+max(0,79-x)//3
        low = 181-round(20*t**1.9)-max(0,80-x)//2
        for y in range(top,low+1):
            key = 'kttEEEEEEEEEttttttHHHtbSwk'[round(25*(y-top)/(low-top))]
            if y in (166,167,168,169,170) and y < low-2:
                key = 'BBwaR'[y-166]
            if (x+y//12)%17==0:
                key = dict(E='t',t='H',H='t',b='S').get(key,key)
            c.p(x,y,K[key])
    # Enamel power pack.
    for k, a,b,w,h in (('k',56,143,30,33),('O',57,144,28,31),('A',58,145,26,27)):
        c.chamfer(a,b,w,h,5,K[k])
    bar(c, 62, 145, 18, 'eA')
    bar(c, 62, 172, 18, 'egf')
    for j in (149,155,161):
        bar(c, 61, j, 19, 'Okkie')
        tile(c, 60, j, 'AO Ok Oi Ae')
    tile(c, 77, 168, 'epp Aem')
    # Red hatch and envelope with the worn slot above.
    plate(c, 87, 145, 18, 19, 'kraPB')
    bar(c, 90, 148, 12, 'rkkP')
    tile(c, 90, 153, '''
    BBBBBBBBBBBB BrBBBBBBBBrB BBrBBBBBBrBB BBBrBBBBrBBB
    BBBBrrrrBBBB BBBrBBBBrBBB BBrBBBBBBrBB BrBBBBBBBBrB
    ''')
    # Cream eyebrow above the raked bridge panes.
    c.poly([(102,125),(137,125),(151,141),(110,141)],'RUST')
    plate(c, 99, 122, 40, 6, 'ktGZB')
    bar(c, 105, 123, 27, 'BB')
    for x in (105,116,127):
        c.poly([(x,129),(x+10,129),(x+18,139),(x+7,139)], 'SOOT')
        c.poly([(x+2,130),(x+9,130),(x+15,138),(x+8,138)], 'DEEPSEA')
        line(c, [(x+4,131),(x+7,131),(x+11,135)], 'g',2)
        line(c, [(x+7,135),(x+10,135),(x+12,137)], 'f')
    bar(c, 108, 140, 42, 'GZt')
    for x in (107,139):
        plate(c, x, 148, 11, 10, 'HkDgf')
        tile(c, x+2, 150, 'gfIIfgg gffggDD fgDDDDg DDDDggf')
    plate(c, 119, 144, 18, 30)
    plate(c, 121, 146, 14, 25, 'knsih')
    tile(c, 124, 149, 'kkkkkkkk kgffIIgk kgffggDk kgfggDDk kDDDDDDk khhhhhhk')
    bar(c, 125, 158, 6, 'kGZk')
    bar(c, 123, 167, 9, 'di')
    bar(c, 116, 173, 23, 'kmip')
    plate(c, 154, 152, 13, 12, 'HtEGZ')
    bar(c, 158, 154, 7, 'ksihimpk', True)
    tile(c, 166, 154, 'GZZBB. ZBBBBZ ZBBBBZ ZBBBBZ ZBBBBZ GZZBB. tGGG..')
    for x in (89, 134):
        bar(c, x, 179, 9, 'dihmk', True)
        bar(c, x-5, 185, 16, 'khmpk')
    for x,y in ((95,142),(113,161),(144,162),(151,148),(101,174),(74,169)):
        tile(c,x,y,'Ht .G')


def ladder(c, x, top, h):
    for j in range(top+2,top+h,6):
        bar(c, x, j, 11, 'sip')
    for a in (x,x+9):
        bar(c, a, top, h, 'ksmk', True)
        for j in range(top+5,top+h,24):
            bar(c, a-1, j, 6, 'nihk')


def clamp(c, x, end):
    bar(c, x, 99, end-99, 'ndhmpisk', True)
    plate(c, x-5, 90, 18, 16)
    bar(c, x-2, 93, 12, 'niisn')
    bar(c, x, 100, 9, 'gfI')
    bar(c, x-2, 109, 12, 'ksihmk')
    plate(c, x-3, end-9, 14, 11, 'ksihm')
    bar(c, x-6, end, 20, 'ksihpmk')
    for a in (x-3, x+8):
        tile(c,a,end+1,'nssn hpph .is.')


def blocks(c, x, y, count):
    for j in range(count):
        a = x + (j%2)*3
        b = y-8*(j+1)
        bar(c, a, b, 23, 'wBSbSSbc')
        bar(c, a+20, b+1, 6, 'bcb', True)
        bar(c, a+4, b, 7, 'ih', True)
        tile(c, a+13, b+3, 'b.Sw. ..S..')


def trench():
    c = Canvas(216,264)
    flats(c, 55, 81, (127,31))
    crawler(c, 27, 62)
    blocks(c, 164, 75, 2)
    # The far cut and melt seam get progressively colder in the slot.
    salt(c, 0, 76, 216, 62, 'wSSbSbcbccbbSSb')
    bar(c, 0, 111, 216, 'bbcbSSmpIfggggDggfffgDDDgDDDDDDssddn')
    for x in range(0,216,16):
        bar(c, x, 142, 64, 'sdni', True)
    for j in (154,171,186):
        bar(c, 0, j, 216, 'disD')
    bar(c, 0, 201, 216, 'gffIIhissdd')
    for i in (6, 180):
        ladder(c, i, 73, 129)
    # Side cheeks are staggered in depth, retaining a long floor of ice.
    for left,w in ((True,37),(False,31)):
        for j in range(3):
            width = w-7*j
            a = 0 if left else 216-width
            salt(c, a, 101+18*j, width, 19, 'wwSbSbcbbccbbSSSww')
        a = 0 if left else 216-w
        bar(c, a, 153, w, 'bSwwmpIfggfgDDgffIffgDg')
        bar(c, a, 176, w, 'DDggfgDDssgggffffpm')
    # Beam with two independently traversing saddles.
    bar(c, 0, 91, 216, 'ksimksssiihpmk')
    for i in range(1,216,24):
        bar(c, i, 96, 18, 'dhhd')
        tile(c, i+19, 94, 'dkd ihh ipp ihi ihp dkd')
    plate(c, 94, 90, 33, 15)
    typeface(c, 99, 95, 'SLOT 3', 'I')
    for x,h in ((24,7),(27,4),(32,6),(185,11),(191,7),(194,4),(202,6)):
        bar(c,x,159,h,'gfI',True)
        bar(c,x+1,159+h,2,'I',True)
    for x in (33,165):
        tint(c, x+9, 104, 20, 18)
        bar(c, x, 101, 18, 'dgfIId')
    # Ice delivery lines with dogleg and sight glasses.
    for x, j, a in ((0,178,63),(152,185,67)):
        bar(c,x,j,a,'ndgfIgsk')
        for i in range(x+5,x+a,21):
            bar(c,i,j-1,10,'kishmk',True)
    tint(c, 100, 201, 92, 23)
    tint(c, 170, 157, 17, 14, False)
    courser(c)
    clamp(c, 65, 142)
    clamp(c, 146, 144)
    # Inspection seals and scuffs on both saddles.
    for a,j in ((65,142),(146,144)):
        tile(c,a-1,j-6,'kksssskk khfffihk khIIImhk kksssskk')
        for b in (a-4,a+9):
            tile(c,b,j+1,'ki. ipm .ik')
    for x in (44,49,54,59):
        bar(c,x,151,16,'s',True)
    tile(c,60,128,'GEEE.. EGtEE. EEttEG')
    # Coupling, flexible hose and drain valve.
    line(c, [(0,160),(18,160),(25,181),(38,191),(64,191),(71,182),(71,171)],'k',6)
    line(c, [(0,162),(18,162),(25,183),(38,193),(64,193),(73,183),(73,173)],'g',3)
    line(c, [(0,163),(18,163),(25,184),(38,194),(64,194),(73,184),(73,174)],'I')
    plate(c,68,167,12,11)
    bar(c,70,170,8,'nffI')
    steam(c, 32,188,WISP)
    steam(c, 178,200,CURL,-1)
    deck(c,213)
    c.ell(36,220,30,3,'SHELL')
    c.ell(176,226,20,3,'SHELL')
    c.ell(100,226,9,2,'SHELL')
    # Capped inlet on the second link to the ledge.
    line(c,[(216,198),(206,198),(201,218),(190,218)],'k',6)
    line(c,[(216,200),(207,200),(203,220),(190,220)],'g',3)
    line(c,[(216,201),(208,201),(204,221),(190,221)],'f')
    bar(c,0,207,216,'ksihmpSw')
    blocks(c, 13, 221, 3)
    blocks(c, 38, 221, 2)
    tile(c,38,189,'..kkkkkkk.. .kiimmmmik. .khkkkkkhk. .khikkkihk. kkkkkkkkkkk kmhiiihiiik kmhiihhiihk kmhhiihihik kmmmmmmmmmk .kikkkkkik.')
    bar(c,36,199,15,'kimpk')
    # A skate loaded with the last two bags of outgoing post.
    for x in (22,40):
        tile(c,x,227,'.kkk. khmhk kmimk .kkk.')
    bar(c,16,223,35,'ksihpk')
    bar(c,46,204,20,'kimk',True)
    bar(c,45,203,9,'kshk')
    for x,y in ((18,206),(32,208)):
        tile(c,x,y,"""
        ....bbbbb..... ....cSwbc..... ....kkkkk.....
        ...cbSSSbc.... ..cbSwSSSbc... .cbSwSSSSbbc..
        .cbSwSSSSbbc.. cbSwSSSSSSbbc. cbSwrrrRRRbbc.
        cbSwrBrrBRbbc. cbSwrBBBBRbbc. cbSwrrrrrrbbc.
        cbSSSSSSSSbbc. cbbbbbbbbbbbc. .ccccccccccc..
        """)
        bar(c,x+1,y+15,12,'bcS')
    # Latching post, job card and tether on the near lip.
    plate(c, 160,197,32,29)
    plate(c, 163,199,26,15,'nDggi')
    tint(c,175,206,22,17)
    bar(c,166,202,20,'DDDDDDDDD')
    typeface(c,168,204,'H2O','I')
    tile(c,181,204,'ffI ffI .f. .f. ...')
    for x in range(164,179,5):
        tile(c,x,216,'kkkk hpms ikks')
    tile(c,180,215,'kwwwwwSk kbbbSbSk kwwwwwSk kbbSbbSk kwwwwwSk kSwSSSSk .kkkkkk.')
    for x in (154,178):
        bar(c,x,225,8,'bp')
    for x in (73,142):
        bar(c,x,211,7,'himwk')
    tile(c,92,220,'.......kkk... ..kk..kmpmk.. .khmkkhkkk... ..kkhphk..... ...khiihkkkk. ..khhkkiimmk. .khmk..kkkk.. .kkk.........')
    return c


def crate(c, x, y, w=21, h=16):
    plate(c,x,y,w,h,'kcbSw')
    bar(c,x+1,y+2,w-2,'wc')
    for i in (x+2,x+w-5):
        bar(c,i,y,h,'sih',True)
        tile(c,i,y+2,'nmi .i.')
        tile(c,i,y+h-4,'npi')
    bar(c,x+6,y+6,w-12,'ccw')
    tile(c,x+7,y+9,'..bw bb..')


def can(c, x, y):
    tile(c,x,y-20,"""
    ....kkkkkkk..
    .ihkk.....kk.
    .pskkiiiiikk.
    ..kkkkkkkkkk.
    .kimmpppmihk.
    kihhhhhhhiiik
    khipppppppisk
    khigDDDDDgisk
    kmigDDfDDgisk
    kmigDfffDgisk
    kmigffIffgisk
    kmigffIffgisk
    khigDfffDgisk
    khigDDDDDgisk
    kihmmmmmmhiik
    kimhhhhhhhiik
    ksihppppphiik
    kimmhhhhhhimk
    .kppppppppmk.
    ..kkkkkkkkk..
    """)


def ticket(c, x, y, n):
    tile(c,x,y,'...k.. ...h..')
    plate(c,x-3,y+2,14,9,'ksdih')
    typeface(c,x,y+4,n,'B')


def beam_scale(c, x, y):
    plate(c,x+3,y-7,31,8)
    bar(c,x+13,y-32,26,'kiimpisk',True)
    bar(c,x+7,y-18,23,'dsipk')
    for a in (x+1,x+28):
        line(c,[(a-5,y-11),(a+4,y-28),(a+13,y-11)],'s')
        bar(c,a-5,y-12,19,'sphik')
        bar(c,a+2,y-30,6,'kpmk')
    bar(c,x+2,y-29,33,'ksihpmk')
    plate(c,x+12,y-34,13,12,'dihmp')
    tile(c,x+15,y-31,'ssddsss mmmimmh .hhikh. ..hkk.. ..hkh.. ...k...')
    tile(c,x-1,y-17,'..kk.kk.. .khmkhmk. ksihsihik kpppiimkk kkkkkkkkk')
    tile(c,x+28,y-17,'....Sbc.. ..SwbSSc. .bSSwwSbb bSwSSSbbc SSSbbbccS')
    bar(c,x+12,y-5,13,'nDgI')


def lamps(c,x,y):
    for a in (x-9,x+6):
        bar(c,a,0,y,'dihk',True)
        for b in (12,y-14):
            bar(c,a-1,b,6,'kimpk')
    tint(c,x,y+7,34,32,False)
    plate(c,x-13,y-5,27,8)
    bar(c,x-18,y,37,'kimpkk')
    bar(c,x-15,y+4,31,'cSwBB')
    bar(c,x-13,y+9,27,'wS')
    bar(c,x-12,y+6,25,'BBB')
    for a in (x-16,x+13):
        bar(c,a,y+2,8,'kihk',True)


def prices(c):
    for x in (133,181):
        bar(c,x,62,66,'ksihmk',True)
        plate(c,x-3,59,12,8)
        tile(c,x+1,61,'nnnn nmpn nhin nnnn')
        bar(c,x-1,94,8,'khipk')
    tint(c,161,137,45,35)
    plate(c,124,106,72,59)
    plate(c,127,109,66,53,'dhmpI')
    bar(c,131,111,58,'sgfIfgs')
    for j,(word,value) in enumerate((('FUEL','06'),('RATIONS','17'),('PARTS','32'),('ORE','11'))):
        y = 118+10*j
        bar(c,130,y,60,'sDDDDDDDDg')
        typeface(c,133,y+2,word,'I')
        for a in range(164,176,4):
            c.p(a,y+6,'GLASS')
        typeface(c,179,y+2,value,'w')
        tile(c,170,y+3,'.f. fff' if j in (1,2) else 'SSS .S.')
    for x in (126,191):
        for y in (109,158):
            tile(c,x,y,'km hk')


def lectern(c):
    c.ell(105,224,31,4,'SHELL')
    c.ell(105,223,25,2,'BLUSH')
    # Square salt inlay with the stepped cut mark and a glass melt-drop.
    plate(c,83,216,46,8)
    plate(c,87,188,38,30,'ksihp')
    plate(c,90,191,32,25,'kcbSw')
    bar(c,93,195,26,'cccccccccccccccccS')
    for i in range(3):
        bar(c,96+3*i,209-i*3,20-6*i,'Sw')
    tile(c,102,196,'...D... ..DgD.. ..DfD.. .DgIfD. DgfIIfD DgfIIfD .DgffD. ..DDD..')
    for x in (84,122):
        bar(c,x,186,32,'kihmpik',True)
        bar(c,x-1,211,9,'ksimhk')
    bar(c,76,181,60,'kmpwBSSbckimhk')
    bar(c,82,189,48,'cbSww')
    # Striker block, gavel, loose bidding sheets and the closing bell.
    bar(c,79,178,20,'ksipk')
    line(c,[(87,169),(107,177)],'k',4)
    line(c,[(87,170),(107,178)],'b',2)
    tile(c,80,163,"""
    ....kkkkkkkkk..
    ...khpppppppmk.
    ...kihhhhhhhik.
    ....kcbSSbck...
    ....kcbSSbck...
    ....kcbSSbck...
    ....kcbSSbck...
    ....kcbSSbck...
    ...kihhhhhhhik.
    ...khpppppppmk.
    ....kkkkkkkkk..
    """)
    tile(c,101,181,'iiippppppppppsi ppBBBBBBBBBBpmi .hmppppppppmh.. ...BBBBBBBBBB.. ...pphipihipp.. ....ppppppppp..')
    tile(c,116,166,"""
    ......kkk......
    .....khpmk.....
    ......ksk......
    ....kkkkkkk....
    ...khipppmhk...
    ..khpmhhhiisk..
    ..kmpmihhiisk..
    ..kmpmhhhiisk..
    ..kmpmhhhiisk..
    .khpmhhhhhihsk.
    kmmpppppppmmhsk
    kkkkkkkkkkkkkkk
    ......ihi......
    .kkkkkkkkkkkkk.
    khimmmmmmpmmmik
    kkkkkkkkkkkkkkk
    """)


def steps():
    c = Canvas(216,264)
    # A cold salt cellar. The public gallery climbs up either side
    # of a recessed slab bearing the guild's cut-and-drop device.
    salt(c,0,0,216,82,'cccbcbSSbcbccbc')
    ice(c,0,14,216,34)
    c.remap(0,0,216,58,{'ICE':'FROST','FROST':'GLASS','GLASS':'DEEPSEA',
                         'IVORY':'SHELL','SHELL':'BLUSH','BLUSH':'CLAY'})
    bar(c,0,4,216,'bbccbbbSSwp')
    for side in (0,1):
        for i in range(4):
            w = 29+i*21
            a = 216-w if side else 0
            y = 23+i*13
            bar(c,a,y,w,'mpwcccbbbcSww')
            bar(c,a,y-6,w,'ih')
            for t in range(a+2,a+w,12):
                bar(c,t,y-5,5,'ih',True)
            for t in range(a+8,a+w-6,18):
                bar(c,t,y+4,9,'bbcc')
                tile(c,t+1,y+5,'ihhihhi hppppph')
    for x in (88,122):
        bar(c,x,0,28,'dihmpk',True)
    plate(c,83,12,50,47,'sihmp')
    plate(c,86,15,44,40,'dcbSw')
    bar(c,89,18,38,'c'*34)
    for i in range(3):
        bar(c,92+5*i,47-i*5,32-10*i,'bSw')
    for j in range(15):
        w = j//2+1 if j<11 else (6,5,4,2)[j-11]
        bar(c,108-w,21+j,2*w,'D')
        if w>1:
            bar(c,109-w,21+j,2*w-2,'g' if j<8 else 'f')
    tile(c,105,29,'I.. II. IIf .ff')
    bar(c,0,72,216,'wScccbSSw')
    salt(c,0,81,216,15,'SSbbbcbbbSSw')
    # Receding seating wings and a stair cut between the lots.
    for n in range(4):
        y = 97+n*31
        x = 53-n*11
        bar(c,0,y-5,216,'SppwwBSS')
        salt(c,0,y+3,216,20,'ccccbbbbbbSSSbbbSSSS',42)
        bar(c,0,y+2,216,'wpcc')
        bar(c,x-5,y+4,226-x*2,'rcc')
        bar(c,x-4,y+21,224-x*2,'ccSw')
        for t in (x-5,218-x):
            bar(c,t,y+4,19,'bcS',True)
        bar(c,0,y+23,216,'bSww')
        for a,w in ((0,x-4),(220-x,x-4)):
            bar(c,a,y+4,w,'BwwppSSbbbSSbbSSwwS')
            bar(c,a+2,y+7,w-5,'Bb')
        # Painted lot number on a clay slip face, with a white undercut.
        bar(c,x,y+3,20,'c' * 18+'bSw')
        bar(c,x+1,y+4,17,'b')
        typeface(c,x+6,y+7,4-n,'w',2)
        bar(c,x+3,y+18,13,'S')
        for j in range(4):
            a = 99-2*n
            bar(c,a-2,y+j*7-1,22+n*4,'bbcccbb')
            bar(c,a,y+j*7-1,18+n*4,'wBpSccS')
            bar(c,a+2,y+j*7+2,14+n*4,'b')
    lamps(c,57,65)
    lamps(c,161,65)
    crate(c,17,78,24,17)
    crate(c,37,82,16,13)
    blocks(c,76,96,2)
    ticket(c,86,88,'41')
    crate(c,121,80)
    blocks(c,158,95,1)
    can(c,26,126)
    can(c,40,126)
    ticket(c,39,117,'32')
    crate(c,65,112)
    ticket(c,78,119,'33')
    blocks(c,14,158,3)
    blocks(c,50,158,1)
    ticket(c,36,150,'21')
    can(c,76,158)
    ticket(c,83,150,'22')
    prices(c)
    crate(c,4,171,22,19)
    can(c,54,189)
    can(c,66,189)
    ticket(c,62,180,'11')
    blocks(c,122,189,2)
    ticket(c,137,181,'12')
    crate(c,191,173)
    bar(c,0,212,216,'bbSSwp')
    # A split lid, two unclaimed stubs and an ink bottle.
    line(c,[(192,171),(210,166)],'c',3)
    line(c,[(192,171),(210,166)],'w')
    tile(c,194,168,'....mm.... ..ippihm.. .ippmpppi. immmmmmmih')
    tile(c,73,185,'...kkk.. ...ihh.. ...kkk.. ..kgfgk. .kDDgDDk .kDDDDgk .kiiiigk ..kkkkk.')
    deck(c,217)
    tile(c,81,228,'....hhhhhh. .hhhhpppph. .hpwBpppph. .hphhhhhh.. .hpppphh... .hhhhhh....')
    beam_scale(c,148,212)
    lectern(c)
    # Auction paddles and a chalk pencil abandoned on the nearest tread.
    for x,j,digit in ((11,212,8),(19,217,6)):
        bar(c,x+4,j,15,'ksmk',True)
        plate(c,x,j-5,11,12,'ksihm')
        typeface(c,x+4,j-2,digit,'B')
    line(c,[(134,225),(142,223)],'h',2)
    line(c,[(134,225),(142,223)],'B')
    return c


# Cliff face. The coordinates are the centreline at the outer end of each
# trench. Our packet travels further along its rails before coming to rest.
BAY = (21, 112)
INSIDE = 30
SLOTS = [(34, 29), (25, 70), BAY, (30, 154), (17, 197)]
BERTHS = [p for p in SLOTS if p != BAY]


def panes(c, x, y, w, cold=False, dim=False):
    rng = random.Random(y*281+x)
    for i in range(x, x+w-2, 3):
        k = rng.choice('hgmmhp' if dim else ('gffIIpD' if cold else 'mSSwBpih'))
        if rng.randrange(6):
            bar(c,i,y,rng.choice((1,2,2)),k)


def gallery(c, x, y, w, floors, deep=False):
    """Stepped apartments hewn into the seam, with a common service deck."""
    rng = random.Random(x+97*y)
    for i in range(floors):
        b = y+i*6
        a = x+rng.choice((0,0,7,14))
        end = x+w-rng.randrange(12)
        bar(c,a,b,end-a,'bciihm' if deep else 'cnsdih')
        panes(c,a+3,b+2,end-a-6,i%2,deep)
        for j in range(a+9,end-3,24):
            bar(c,j,b,5,'ihm' if deep else 'sih',True)
        bar(c,a-3,b+4,end-a+6,'mS' if deep else 'mw')
    bar(c,x-3,y-2,w+2,'Swb' if deep else 'wbc')
    j = y+floors*6
    bar(c,x-5,j,w+7,'bSww' if deep else 'kismp')
    for i in range(x,x+w-9,15):
        if rng.randrange(3):
            bar(c,i,j+1,7,'hmp')
    for i in range(x+5,x+w-9,28):
        if rng.randrange(2):
            tile(c,i,y-6,'..hi..... ..ih.... .hhhmmmi. mmmmppphi')


def ice(c, x, y, w, h):
    rng = random.Random(y)
    for i in range(w):
        offset = round(1.3*math.sin(i/26)+.6*math.sin(i/6))
        for j in range(h):
            t = (j+offset)/h
            k = 'SSmpIffgggDggffIpmS'[max(0,min(18,int(t*19)))]
            if (i+j//3)%29 < 3 and k in 'Dgf':
                k = {'D':'g','g':'f','f':'I'}[k]
            c.p(x+i,y+j,K[k])
    for _ in range(w//3):
        i = rng.randrange(x,x+w-5)
        bar(c,i,rng.randrange(y+1,y+h-1),rng.randrange(2,6),rng.choice('fgmI'))


def warm_vent(c, x, y, bends):
    # A narrow vent with two broken threads visible against the dark.
    for i, offset in enumerate(bends):
        if i%9 != 7:
            bar(c,x+offset,y-i,1+(i%7<4),'p' if i%5 else 'I')
        if 1<i<12:
            c.p(x+offset+3,y-i,'MIST')
    tile(c,x-2,y,'siiiih hpppmi issisi mmmmpp')


def cliff(c):
    # Individual shelves carry out of frame at different depths.
    beds = ('cbSbbSSwSbbcbSSSbbSw','SSbcbccbbbSbSSwSSbb','bSSwwbSbcbbSww')
    cuts = [(0,110),(3,87),(7,56),(10,39),(14,31),(20,46),(36,43),(42,24),
            (48,17),(52,28),(60,34),(80,29),(84,23),(89,10),(94,16),(99,25),
            (122,24),(125,13),(131,8),(135,18),(139,30),(147,41),(164,38),
            (169,24),(174,14),(181,6),(186,19),(206,23),(211,16),(216,4),(222,0)]
    for i,((y,a),(end,_)) in enumerate(zip(cuts,cuts[1:]+[(224,0)])):
        salt(c,a,y,256-a,end-y,beds[i%3])
        bar(c,a,y,1,'w')
        bar(c,a,end-1,256-a,'w' if i%2 else 'S')
    # The world's surface runs into the top edge beyond the excursion track.
    bar(c,61,5,75,'wwpSww')
    bar(c,43,10,65,'wBSp')
    crawler(c,48,0)
    for i in range(9):
        bar(c,79+i*4,8,2,'bS')
    ice(c,85,32,171,17)
    ice(c,51,73,204,23)
    ice(c,44,122,212,13)
    ice(c,82,173,174,25)
    ice(c,54,212,127,12)
    # Deeper in, a lift shaft, the long hotel and a line of settling beds.
    for a,b,w,n in ((191,-5,83,3),(164,18,73,1),(208,53,72,3),
                    (177,87,93,1),(187,106,59,2),(209,139,65,3),
                    (188,162,93,1),(175,201,88,2)):
        gallery(c,a,b,w,n,True)
    for a,b,end in ((210,0,49),(221,75,137),(191,137,205),(230,186,224)):
        bar(c,a,b,end-b,'bcihmhhimhb',True)
        for j in range(b+6,end,9):
            bar(c,a-2,j,15,'hmp')
        bar(c,a-4,b+11,19,'ihhhpphhmS')
    # Set back the last street. Keep the foreground terraces clear.
    c.remap(176,0,80,224,{'DEEPSEA':'GLASS','GLASS':'HAZE','ICE':'PALE',
                          'CLAY':'BLUSH','IVORY':'SHELL','STEEL':'HAZE'})
    for a,b,w,n in ((106,1,73,2),(78,19,81,1),(128,37,58,2),(68,52,76,1),
                    (107,68,77,1),(79,83,67,2),(93,106,87,2),(125,131,72,1),
                    (77,146,83,2),(101,166,81,1),(64,182,85,2),(116,201,56,2),
                    (51,217,55,2)):
        gallery(c,a,b,w,n)
    # Vertical service cuts interrupt only short runs of the beds.
    for a,y,h in ((95,28,24),(156,52,34),(110,119,30),(164,136,32),(88,163,21),
                  (143,177,32),(99,195,31)):
        bar(c,a,y,h,'cihisihb',True)
        for j in range(y+2,y+h,6):
            bar(c,a-2,j,12,'sip')
        tile(c,a-3,y+h//3,'ksssssssssssk ihfIfhifIfhii iihhhmhiiimhi mpppppppppppm')
    for x,y in ((79,41),(53,88),(85,127),(68,169),(45,215)):
        bar(c,x,y,24,'bcchhmp')
        panes(c,x+3,y+2,18)
    for x,y in ((132,60),(170,100),(132,156),(104,209)):
        warm_vent(c,x,y,WISP[:15])


def slot(c, front, x, y, number):
    ours = (x,y) == BAY
    throat = x+(45 if ours else 17)
    stop = throat+14
    # A black reveal inside the cliff, guide lights receding along both rails.
    c.r(x,y-13,stop-x,27,'NIGHT')
    bar(c,x,y-12,stop-x,'siiDgg')
    bar(c,x,y+7,stop-x,'Dggihm')
    for i in range(x+5,stop,7):
        bar(c,i,y-10,20,'ds',True)
        bar(c,i,y-2,2,'ii')
    for j in (-10,9):
        bar(c,x,y+j,stop-x,'DD')
        for a in range(x+1,stop-2,6):
            tile(c,a,y+j-1,'ggg fIf gfg')
    # Two different stepped wing lengths. Low loaders on the bottom lip.
    for j in (-15,12):
        a = x-(12 if j>0 else 8)-number%3
        bar(c,a,y+j,stop-a+2,'ksihmp')
        for i in range(a+2,stop-3,11):
            tile(c,i,y+j+1,'hiiis pmmhi shhss')
        tile(c,a-1,y+j,'khhhhk iffffi gfIIfg hffffi kmppmk')
        bar(c,a+8,y+j+3,stop-a-9,'hmp')
    for i in range(x-3,throat-5,12):
        tile(c,i,y+10,'..ssii.. .hmmmmm. kishhhhik')
    for i in range(x,throat-4,7):
        bar(c,i,y-12,3,'gfI')
        bar(c,i,y+12,3,'If')
    # The near wall masks just the last few pixels of a moored bow.
    bar(front,throat,y-12,26,'ksihpmhc',True)
    for j in (-11,6):
        tile(front,throat-4,y+j,'''
        ...ksssssssk ..kihhhhhhhk .khmpmmmimsk khisgggggihk kihgfIIIfgik
        .kshhhhhhisk ..kmmmmmmmhk ...kkkkkkkkk
        ''')
    bar(c,throat+8,y-12,22,'ccbbcbSSSbbccbbSSbwSbbSSS')
    plate(c,throat+10,y-9,16,18,'dsihp')
    bar(c,throat+12,y-7,12,'D'*14)
    typeface(c,throat+15,y-5,number,'I',2)
    bar(c,throat+10,y+9,16,'bcSw')
    for a in (throat+9,throat+26):
        bar(c,a,y-7,15,'cb',True)
    # Cover the tip as far as the longest bow, including a pixel of bob.
    limit = INSIDE+48 if ours else x+24
    for j in range(y-11,y+12):
        for i in range(throat+8,limit):
            front.p(i,j,c.get(i,j))
    for j in (-10,9):
        for a in range(x-4,throat-4,6):
            tile(c,a,y+j-1,'gggg fIIf gffg')
    # Cargo, switches and handrails on the interstitial ledges.
    a = x-4 if number%2 else x+4
    if number != 1:
        bar(c,a,y-20,21,'imm')
        for i in range(a,a+21,5):
            bar(c,i,y-20,5,'i',True)
        tile(c,a+6,y-20,'..siss.. ihpmhhi. iiiiiiss kkihmmhk .kk..kk.')
    else:
        bar(c,x,y-18,21,'Swb')
    if number in (2,4,5):
        warm_vent(c,x-10,y-16,WISP[:14])
    if number == 3:
        warm_vent(c,x-7,y-16,CURL[:18])
    if number in (1,3,4):
        tile(c,x+23,y+17,'..khhhk...... .shimmsihhhh. kisiisshpmphk hppppppmmpphi')


def exterior():
    c = Canvas(256,224,None)
    front = Canvas(256,224,None)
    cliff(c)
    for n,(x,y) in enumerate(SLOTS,1):
        slot(c,front,x,y,n)
    return c,front


def write_space():
    alphabet = {}
    for line_text in (SPACE/'key.txt').read_text().splitlines():
        words = line_text.partition('#')[0].split()
        if words:
            symbol, colour = words
            alphabet[colour] = symbol
    for suffix, canvas in zip(('', '_front'), exterior()):
        name = 'port_milkglass'+suffix
        header = [f'# bay {BAY[0]} {BAY[1]}', f'# inside {INSIDE}']
        header.extend(f'# berth {x} {y}' for x,y in BERTHS)
        rows = [''.join(alphabet[p] if p else '.' for p in row) for row in canvas.a]
        (SPACE/(name+'.txt')).write_text('\n'.join(header+['256 224']+rows)+'\n')
        pix.write(OUT.parent/'space'/(name+'.png'),
                  [[RGB[p] if p else (0,0,0,0) for p in row] for row in canvas.a])


def docking_review():
    space = OUT.parent/'space'
    port = pix.read(space/'port_milkglass.png')
    front = pix.read(space/'port_milkglass_front.png')
    tug = pix.read(OUT.parent/'ships/dray/nav.png')
    mail = pix.read(OUT.parent/'ships/courser/nav.png')
    views = []
    left = 24
    for docked in (False,True):
        view = pix.blank(left+256,224,RGB['VOID'])
        pix.paste(view,port,left,0)
        if docked:
            pix.paste(view,tug,left+INSIDE,BAY[1]-len(tug)//2)
            x,y = BERTHS[1]
            pix.paste(view,mail,left+x-len(mail[0])//2,y-len(mail)//2)
        pix.paste(view,front,left,0)
        views.append(view)
    pix.write(DOC/'docking.png',pix.scale(pix.hstack(views),4))


WINDOWS = {'milkglass_trench': [dict(rect=[0,4,216,51],sky=['VOID'])]}
VENUES = {
    'milkglass_baths': (baths, [[87,230],[12,181],[42,228],[122,221],[165,234]],
                        [[1,'idle'],[1,'idle'],[-1,'idle'],[1,'idle'],[-1,'idle']], []),
    'milkglass_trench': (trench, [[111,233],[53,231]], [[-1,'idle'],[1,'idle']],
                         [[61,151,76],[75,148,205]]),
    'milkglass_steps': (steps, [[46,232],[135,233]], [[1,'idle'],[-1,'idle']],
                        [[57,73,98],[98,119,98],[146,177,85]]),
}


def write_all():
    DOC.mkdir(parents=True, exist_ok=True)
    for name,(paint,feet,crowd,lanes) in VENUES.items():
        c = paint()
        c.r(0,240,216,24,'BLUSH')
        c.hl(0,240,216,'PALE')
        c.save(OUT/(name+'.png'))
        meta = dict(feet=feet,crowd=crowd,lanes=lanes)
        if name in WINDOWS:
            meta['windows'] = WINDOWS[name]
        (OUT/(name+'.json')).write_text(json.dumps(meta)+'\n')
    write_space()
    docking_review()


if __name__ == '__main__':
    write_all()
