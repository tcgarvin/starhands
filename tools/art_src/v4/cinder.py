"""Cinder Cut. Run python3 tools/art_src/v4/cinder.py to bake the rooms and port."""
import json
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix
from v3.canvas import Canvas, RGB, ROOT
from v4.rooms import W, OUT, shadow, wire
from v4.venues import TYPE

# Local shorthand for the cut. Keep the common signwriter's alphabet.
K = dict(zip('vsumtxahckgipwWRPBEFOCdDYbrolnefGH', (
    'VOID SABLE UMBER MAHOGANY MOCHA CHAR ASH STONE CHALK SOOT GUNMETAL IRON PEWTER '
    'WINE CRIMSON RED ROSE BONE EMBER FLARE ORANGE CREAM PETROL TEAL CYAN PALE '
    'RUST COPPER BRASS OXIDE ENAMEL SEAFOAM GLASS FROST').split()))


def stamp(c, x, y, rows):
    for j, row in enumerate(rows.split()):
        for i, k in enumerate(row):
            if k != '.':
                c.p(x+i, y+j, K[k])


def sign(c, x, y, text, key):
    for ch in text:
        for j, row in enumerate(TYPE[ch]):
            for i in range(3):
                if int(row) & (4 >> i):
                    c.p(x+i, y+j, K[key])
        x += 4


def bars(c, x, y, length, keys, upright=False):
    c.bands(x, y, length, [K[a] for a in keys], not upright)


def stroke(c, pts, key, width=1):
    for a, b in zip(pts, pts[1:]):
        c.line(*a, *b, K[key], width)


def case(c, x, y, w, h, keys='vkgip'):
    edge, low, face, high, shine = map(K.get, keys)
    for i, col in enumerate((edge, high, face)):
        c.chamfer(x+i, y+i, w-i*2, h-i*2, max(0, 2-i), col)
    c.hl(x+2, y+h-2, w-4, low)
    c.vl(x+w-2, y+2, h-4, low)
    c.hl(x+3, y+1, min(w-6, 5), shine)


def wheel(c, x, y, r, keys):
    for i, key in enumerate(keys):
        c.ell(x+.5, y+.5, r-i, r-i, K[key])


def strut(c, x, y, u, v, keys='vsamtmaxsv'):
    """Cut baulks. Run the grain along the raking edge, iron dogs across it."""
    steep = abs(v-y) > abs(u-x)
    n = max(abs(u-x), abs(v-y))
    rng = random.Random(x*419+y)
    for j in range(n+1):
        a, b = x+round((u-x)*j/n), y+round((v-y)*j/n)
        row = list(keys)
        if len(keys) >= 8:
            if j%33 in (7, 8, 9, 10, 11, 12, 14):
                row[4] = keys[-3]
            if rng.randrange(4) == 0:
                row[rng.randrange(2, len(row)-2)] = keys[2]
            if j in (4, 5, 6, 7, 8, n-7, n-6, n-5, n-4):
                row = list(('vkgggggggk' if j in (6, 7, n-5) else 'vkiigigggk')[:len(keys)])
                if j in (6, n-5):
                    row[3] = 'c'
        bars(c, a, b, 1, row, steep)


def chain(c, x, y, end):
    for j in range(y, end-3, 6):
        stamp(c, x-1, j, 'viv igk ikg ggv .i. .k.')


def mesh(c, x, y, w, h, key='g'):
    for j in range(h):
        for i in range(w):
            if (i+j)%6 == 0 or (i-j)%6 == 0:
                c.p(x+i, y+j, K[key if (i+j)%6 else 'x'])


def rock(c, seed):
    """Tilted beds of fractured shale. Each slab splits at a different angle."""
    rng = random.Random(seed)
    for j in range(-8, 18):
        i = -40
        while i < c.w:
            w = rng.randint(16, 39)
            x = i + rng.randint(-3, 3)
            y = j*14 - x//3 + rng.randint(-3, 3)
            i += w-4
            a = x+w
            b = y-w//3
            l = rng.randint(3, 10)
            ridge = [(x,y+4), (x+l,y-1), (a-9,b+1), (a-4,b-2), (a+4,b+1)]
            foot = [(a-3,b+14), (a-12,b+20), (x-5,y+22)]
            lo, face, top, glint = rng.choice(['vksx','vsxa','ksxa','vsxa','vskg','vxsx'])
            c.poly(ridge+foot, K[lo])
            c.poly(ridge+[(a-5,b+7), (a-7,b+12), (x+7,y+15), (x-3,y+11)], K[face])
            c.poly(ridge[:-1]+[(a-14,b+6), (x+l,y+6), (x-1,y+8)], K[top])
            stroke(c, [(x-4,y+16), (x+l,y+12), (a-8,b+10)], 'k' if lo == 'v' else 'v')
            stroke(c, [(x+2,y+8), (x+l,y+6), (a-12,b+5)], lo)
            stroke(c, ridge[1:3], glint if rng.randrange(3) == 0 else face)
            stroke(c, [(a-3,b), (a-10,b+7), (a-10,b+10), (a-16,b+14)], lo)
            for z in range(rng.randrange(1, 5)):
                p = rng.randrange(1, w-6)
                q = y-p//3+rng.randrange(3, 13)
                c.line(x+p, q, x+p+4, q-2, K[rng.choice([lo, face, top])])
            if rng.randrange(3) == 1:
                for z in range(0, 12, 3):
                    c.line(x+z, y+10-z//3, x+z+4, y+4-z//3, K[lo])


def glaze(keys):
    return {K[k]: K[t] for k, t in zip('vsumtxahckgip', keys)}


# Red bounced off the rock, then the pool directly under the lens.
RED = [glaze('vsumtmmtcuaht'), glaze('sswwRmwWPumWR')]
HEAT = [glaze('vsummxmtcsaat'), glaze('ssmEFmEFOxmFO')]
WHITE = [glaze('kxaaaagichgip'), glaze('gxatcahcbgipb')]


def wash(c, x, y, rx, ry, light=RED):
    for scale, table in zip((1, .58), light):
        c.ell(x, y, rx*scale, ry*scale, lambda i, j, col: table.get(col))


def lamp(c, x, y, hang):
    bars(c, x-1, hang, y-hang-4, 'vgk', True)
    wash(c, x, y+4, 20, 22)
    stamp(c, x-7, y-7, '''
......viv...... .....vigkv..... ....viiiigv.... ..vvgggggkkvv..
.vigggkkggggkv. vgiipiiigggkkkv vkkwwWWWWWwwkkv .swRRPPPPPRRws.
..wWPPBBBPPRw.. ...wRRPPPRRw... .....wWWWw.....''')


def floor(c, y, pools):
    """Split sleepers with sunk dogs, chalk dust, and red skid reflections."""
    rng = random.Random(y)
    for j in range(y, 240):
        d = j-y
        for x in range(W):
            u = round(101+(x-101)*50/(d+40))
            k = ('xgaxa' if d < 9 else 'gxagx')[u//23%5]
            if d%7 == 0 or u%23 == 0:
                k = 'v'
            elif d%7 == 1 or u%23 == 1:
                k = 'a' if k != 'a' else 'h'
            if d%7 == 2 and u%23 in (3, 20):
                k = 'k'
            c.p(x, j, K[k])
    for _ in range(210):
        x, j = rng.randrange(W), rng.randrange(y, 240)
        c.hl(x, j, rng.randint(1, 5), K[rng.choice('xkxgah')])
    for x, j, r in pools:
        wash(c, x, j, r, 8)
        for _ in range(12):
            a = rng.randrange(-r//2, r//2)
            c.hl(x+a, j+rng.randrange(-5, 6), rng.randrange(1, 6), K[rng.choice('wWtm')])
    for x in (5, 181):
        c.remap(x, y, 31, 237-y, glaze('vsusmxxaxkkga'))
    bars(c, 0, 237, W, 'xkv')
    for x in range(0, W, 28):
        bars(c, x, 237, 21, 'agk')
        stamp(c, x+3, 237, 'hi vk')


def weather(c, outside=False):
    """Cut lines and dust. Keep the grain with the long axis of the material.
    Work on broad faces only, leaving the signwriting and rivets alone.
    """
    chip = dict(v='k', s='k', u='s', k='s', g='k', m='x', w='u', E='m',
                t='m', x='s', a='x', h='a', i='g', p='i', W='w')
    ink = {K[k]: K[v] for k,v in chip.items()}
    seen = set()
    for y in range(240):
        for x in range(W):
            if (x,y) in seen:
                continue
            k = c.get(x,y)
            if k not in ink or (outside and y < 118 and k == 'VOID'):
                continue
            face = []
            todo = [(x,y)]
            while todo:
                a,b = todo.pop()
                if (a,b) in seen or b >= 240 or c.get(a,b) != k:
                    continue
                seen.add((a,b))
                face.append((a,b))
                todo.extend(((a-1,b),(a+1,b),(a,b-1),(a,b+1)))
            # Leave the dust silhouette as well as the sky unscored.
            if len(face) < 54 or (outside and k == 'SOOT' and 24 <= y <= 32 and 70 <= x < 115):
                continue
            dx = max(i for i,j in face)-min(i for i,j in face)
            dy = max(j for i,j in face)-y
            # Shallow cuts in softer rock, steep ones across the planking.
            pitch = 7 + (x+2*y)%5
            for i,j in face:
                u,v = (i,j) if dx >= dy else (j,i)
                grain = u+v//2 if j < 200 else i//3+j
                if k == 'CHAR' and 126 < j < 168 and 144 <= i < 191:
                    grain = j + i//5
                    pitch = 13
                if (grain+2*x-y)%pitch == 0:
                    c.p(i,j,ink[k])


def band(c):
    c.r(0, 240, W, 24, K['m'])
    bars(c, 0, 240, W, 'ax')


def hat(c, x, y, lit=False):
    stamp(c, x, y, '''
....vvvvv..... ..vvtccctmv... .vtctttmmtmv.. .vtmtmmmwgggv.
.vmmtmmwgpciv. vtttttttiicggv vmmmmmmmgggkkv .vssvvvvvvvvv.
..kg....gv.... ...kggggv.....''')
    if lit:
        stamp(c, x+9, y+3, 'iccp cBBb gcci')


def cup(c, x, y):
    stamp(c, x, y, 'vpppppv. vigggivv vicccgip vipiggvi vigigggg vggggkv. .vvvvv..')


def lunch(c, x, y):
    stamp(c, x, y, '''
.vvvvvvvvvvv.. vigpppiiiiggv. vggggggggggkv. vgiikkkiiiigv.
.vccccaaggkv.. vttttcccipiiv. vmmmammgiiigv. vttmmmtgigggv.
vggggggggggkv. viipiiiiiiigv. vgggggggggkkv. .vvvvvvvvvvv..''')


def glove(c, x, y):
    stamp(c, x, y, '..v.v.v.. vthththt. .tmttmmtv ..mtmmtvv .tmtmmmav vmmttmav. .vmmmv.. ...vv...')


def chainwheel(c, x, y, r):
    for i, key in enumerate('vkagxkv'):
        c.ring(x+.5, y+.5, r-i-1, r-i, K[key])
    for j in range(8):
        t = math.pi*j/4+.2
        u, v = x+round((r-4)*math.cos(t)), y+round((r-4)*math.sin(t))
        c.line(x-2, y-2, u-2, v-2, K['k'], 4)
        c.line(x, y, u, v, K['a'])
        c.p(u, v, K['h'])
    wheel(c, x, y, 8, 'vkagxki')


def lift(c):
    # A cage tucked into the left seam. The return chain goes out of sight.
    c.r(8, 0, 55, 208, K['v'])
    for x in (15, 24, 51, 57):
        bars(c, x, 0, 205, 'kgk', True)
    for y in range(13, 194, 26):
        strut(c, 9, y+17, 55, y, 'kxgkk')
    for y in range(0, 90, 6):
        bars(c, 31, y, 14, 'xk')
        stamp(c, 28, y, 'kgg kxk')
    chainwheel(c, 42, 47, 31)
    for x in (12, 71):
        chain(c, x, 46, 114)
    strut(c, 1, 89, 65, 80)
    c.r(13, 101, 49, 104, K['k'])
    for j in range(111, 199, 9):
        bars(c, 28, j, 20, 'xv')
    mesh(c, 14, 107, 45, 91)
    for x in (12, 34, 56):
        bars(c, x, 101, 104, 'vgiigkv', True)
    for y in (99, 136, 191):
        bars(c, 11, y, 52, 'viggkv')
    strut(c, 16, 186, 55, 141, 'vagkv')
    case(c, 31, 143, 13, 15)
    stamp(c, 34, 146, 'viggiv giwgig giRgig ggggig vkkkkv .gipg. .ggkk.')
    chain(c, 51, 95, 169)
    wash(c, 33, 128, 29, 50)
    mesh(c, 16, 106, 18, 29, 'u')
    mesh(c, 40, 106, 15, 29, 'u')
    for j in (138, 141, 153):
        c.hl(19, j, 11, K['W' if j == 138 else 'm'])
    lamp(c, 35, 119, 102)
    mesh(c, 17, 122, 16, 14, 'u')
    mesh(c, 41, 122, 14, 14, 'u')
    case(c, 41, 173, 13, 11, 'vsxah')
    sign(c, 44, 176, '03', 'c')


def charging(c):
    # Three battery buses. Some lamps have gone down the shaft with their owners.
    case(c, 63, 104, 92, 64, 'vsxah')
    for j in range(3):
        y = 108+19*j
        c.r(66, y, 86, 15, K['v'])
        bars(c, 66, y+4, 86, 'xumx')
        bars(c, 65, y+15, 88, 'kgiax')
        for i in range(7):
            x = 68+12*i
            stamp(c, x, y, 'gggggggggg kiikkkkigk .kiggkigk. ..kvvvvk..')
            if (i, j) in ((1, 1), (6, 0), (4, 2), (2, 2)):
                stamp(c, x, y+3, '...gia.. ..g..g.. ..k..k.. ...gg...')
                continue
            stamp(c, x, y+2, '''
..vggggv.. .vhiipigv. viggggggkv vigvkggvkv vigvgcivkv vggkgggvkv
.viggggkv. ..vkkkkv.. .vmmwwmmv. .vmwWWwmv. .vwwWWwwv. .vmmmmmmv.''')
            stamp(c, x+3, y+11, 'wRRw WPPR wRRw .ww.' if (i+j)%4 else 'wWWw wRRw wWWw')
            if (i+j)%4:
                c.hl(x+3, y+16, 4, K['W'])
                c.p(x+5,y+12,K['B'])
    for x in (61, 151):
        bars(c, x, 105, 62, 'vkigkv', True)
        for y in (108, 126, 146, 162):
            stamp(c, x, y, 'giihgk viiigk vggggk')
    bars(c, 59, 101, 100, 'vamtmxsv')
    for x in range(63, 155, 12):
        stamp(c, x, 102, 'tk htt mam')
    case(c, 99, 94, 24, 11)
    stamp(c, 102, 97, 'ggvgvgvgvgvgvgvv vRviviwiwiwiwivR gPgigigigigigigP')
    wash(c, 109, 162, 42, 7)


def beer_cart(c):
    # Bogies and a timber counter bolted to a retired side-tipper.
    shadow(c, 111, 211, 62, 4)
    for x in (74, 147):
        wheel(c, x, 203, 10, 'vkgiaxkgic')
    bars(c, 63, 197, 95, 'vgigkkv')
    for j in range(21):
        i = j//3
        c.hl(54+i, 177+j, 113-2*i, K['vxmmtmmxsmxmmsmmxmxsv'[j]])
    for x in (60, 87, 128, 153):
        strut(c, x, 176, x+(4 if x < 100 else -4), 199, 'vkiggv')
        for y in (182, 193):
            stamp(c, x+2, y, 'ci gk')
    for x in (77, 99, 116, 141):
        stamp(c, x, 188, 'mmxtmtm .sttm.. ...xxm.')
    case(c, 97, 182, 23, 13, 'vkgah')
    sign(c, 101, 186, 'C 12', 'c')
    bars(c, 50, 169, 120, 'vxhttctmxmmxv')
    for x in range(53, 168, 16):
        stamp(c, x, 172, 'cctt.......t ..m....tttmm mm...m...... ...mmttmx... ttm......m.. .xx..mmm....')
        stamp(c, x+2, 177, 'ag hk')
    for x in (51, 158):
        bars(c, x, 170, 10, 'hiigggkgigv')
        stamp(c, x+3, 175, 'pp ik')
    wash(c, 66, 178, 26, 31)
    wash(c, 147, 182, 20, 26)
    # A headlamp left switched on throws a wedge across the dusty bar.
    for outline, table in zip(([(86,168),(122,160),(131,172),(90,171)],
                               [(87,169),(112,165),(123,171)]), WHITE):
        c.poly(outline, lambda x, y, k: table.get(k))
    c.poly([(88,168),(104,164),(116,166),(108,169)], K['h'])
    c.line(88, 168, 104, 166, K['c'])
    for x in (95, 100, 113):
        c.p(x, 166-x%3, K['p'])
    hat(c, 76, 164, True)
    for x, y in ((62,166), (114,166), (124,165), (149,167)):
        cup(c, x, y)
    lunch(c, 132, 161)
    stamp(c, 106, 159, '...ii. ...gv. ...gg. ..gggv .ighigv vighigv vicccgv vicacgv viggggv viggggv vkkkkkv .vvvvv.')
    stamp(c, 70, 174, 'hhcccct hcchcha hihachh aihaaha aihahha ahahhha ghahaag kghaaag .kggaa. ...kk..')


def lamproom():
    c = Canvas(W, 264)
    rock(c, 903)
    lift(c)
    strut(c, 89, -2, 201, 83)
    strut(c, 54, 103, 143, -5)
    strut(c, 157, 116, 222, 18)
    strut(c, 63, 88, 220, 75)
    for y, sag in ((0, 47), (4, 50), (18, 27)):
        wire(c, 34, y, 216, y-12, sag, 'uvv')
    for x in (98, 107, 128, 132, 144):
        wire(c, x, 83, x+14, 102, 6, 'vuv')
    # Miners lower their kit on chains. Masks still hanging under the brims.
    for x, y in ((96,58), (115,41), (140,59), (167,43), (193,50)):
        chain(c, x, 0, y+4)
        if x in (115, 167):
            stamp(c, x-4, y+8, 'gi.....g. gk.....ig .gk.....i ..ig...gi ...iggggg ..vggiggvk ..vikkkgiii ..kigggkigg ...vggigkv ....kvkkv')
        else:
            stamp(c, x-7, y+9, '......ig.. .....gi... ....gk.... ...gk..... ..kg...gg. .vggiiigv. .gggkkgv.. .viiiggv.. ..vkkkv...')
        hat(c, x-6, y)
    lamp(c, 80, 73, 37)
    strut(c, 176, 207, 208, 74)
    strut(c, 52, 204, 67, 85)
    for j in range(4):
        wire(c, 124, 90+j*2, 178, 105+j, 11, 'uv')
    charging(c)
    for i in range(6):
        x = 161+i*7
        bars(c, x, 117, 83-i%3*4, 'sxmmtmx', True)
        stroke(c, [(x+4,120), (x+2,150), (x+5,190)], 's')
    bars(c, 157, 115, 52, 'vgigkv')
    case(c, 159, 125, 35, 30, 'vsxat')
    sign(c, 165, 129, 'SHIFT', 'c')
    c.hl(163, 136, 26, K['a'])
    for x in (163, 173, 183):
        for i in range(4 if x != 183 else 2):
            c.vl(x+2*i, 140+i%2, 7, K['c'])
        if x != 183:
            c.line(x-1, 146, x+7, 140, K['h'])
    bars(c, 158, 153, 37, 'htmxv')
    c.hl(178, 152, 5, K['b'])
    lamp(c, 164, 111, 83)
    floor(c, 205, [(36,213,34),(146,224,43)])
    beer_cart(c)
    # Split-legged miners' perches and a dusty boot scraper on the sill.
    for x in (81, 141):
        shadow(c, x, 218, 11)
        for s in (-1, 1):
            strut(c, x+3*s-2, 202, x+7*s-2, 217, 'vkigv')
        bars(c, x-6, 211, 13, 'igk')
        case(c, x-10, 198, 21, 7, 'vsmtc')
        stamp(c, x-6, 200, 'ttttmmtttmm tmmmtttmmmx')
    glove(c, 99, 224)
    bars(c, 11, 222, 25, 'vagigkv')
    for x in range(13, 35, 3):
        bars(c, x, 221, 6, 'kg', True)
    strut(c, -7, 113, 25, 237)
    strut(c, 213, 139, 186, 235)
    chain(c, 201, 121, 228)
    return c


def ore(c, x, y, kind):
    """Three different cuts of mineral, including the banded iron from seam 3."""
    stamp(c, x, y, [
        '..cv.... .cha.pc. vhagchia iagipggk kgigkgkv vkkkkvvv',
        '.....cc. ..htchm. .hcttmax chtmtmah mtmamaax xxaxxxxv',
        '...ia... ..cgaa.. .chgaah. ghaiaaax hagiiaxk agaxkxiv'][kind%3])


def samples(c, x, y, cols, rows):
    for j in range(rows):
        for i in range(cols):
            a, b = x+i*17, y+j*16
            c.r(a, b, 17, 16, K['v'])
            bars(c, a, b, 16, 'xax', True)
            bars(c, a+3, b+1, 14, 'xk')
            if (i+3*j+x)%7:
                ore(c, a+6, b+3, i+j)
                bars(c, a+3, b+8, 14, 'igggk')
                stamp(c, a+6, b+9, 'ccccccc cxaxcxc chchchc')
                if i == 1:
                    stamp(c, a+3, b+11, 'vipv vggv')
            bars(c, a, b+13, 17, 'ham')
            stamp(c, a, b+13, 'aiiha. kkaggg xxxaa.')
    bars(c, x+cols*17, y, rows*16, 'hagxv', True)


def cores(c, x, y, count):
    # Split cores, one broken and one still wearing the paper depth tape.
    c.r(x, y+1, count*7+6, 39, K['s'])
    bars(c, x-1, y+8, count*7+8, 'vahagkv')
    for i in range(count):
        j = x+i*7+3
        t = y+[4, 1, 5, 0, 15, 3, 7][i%7]
        bars(c, j, t, y+36-t, 'vhcahx' if i%2 else 'vatmax', True)
        stamp(c, j+1, t, 'hcch aaha')
        for k in range(t+6, y+34, 10):
            stamp(c, j+1, k, '...x ..ax .xa. xhh.')
        if i%3 == 0:
            bars(c, j+1, y+19, 4, 'xcca')
    bars(c, x-1, y+26, count*7+8, 'viggkv')
    bars(c, x, y+35, count*7+7, 'vicigkv')
    for j in (x+1, x+count*7):
        bars(c, j, y+24, 15, 'vgigkv', True)
        stamp(c, j+1, y+27, 'ci gk')


def flue(c):
    # Firebrick shaft, offset where the study was cut across a fault.
    for j in range(151):
        a = 13+max(0, min(16, (j-54)//2))
        c.hl(a, j, 25, K['v'])
        c.hl(a+1, j, 22, K['x'])
        c.hl(a+8, j, 13, K['a'])
        c.hl(a+8+(j//7%2)*7, j, 1, K['x'])
        if j%7 < 2:
            c.hl(a+2, j, 20, K['kx'[j%7]])
        if j in (27, 49, 94, 119, 135):
            bars(c, a-2, j-5, 29, 'vgiggk')
            for i in (0, 19):
                stamp(c, a+i, j-5, 'igiii iggig igcig iggkg ggggg vkkkv')
    strut(c, 12, 114, 37, 90, 'vkigaakv')
    chain(c, 23, 98, 156)
    wire(c, 47, 110, 73, 86, 23, 'vuv')


def furnace(c):
    shadow(c, 42, 215, 29, 4)
    case(c, 17, 196, 50, 21)
    for x in (20, 57):
        bars(c, x, 199, 16, 'vkgigkkv', True)
    bars(c, 26, 206, 30, 'vggigkv')
    case(c, 20, 145, 43, 58, 'vkgah')
    for j in range(7):
        for i in range(4):
            a, b = 22+10*i, 149+j*7
            bars(c, a, b, 9, 'axmxmx')
            c.hl(a+1, b, 3, K['h'])
    for y in (152, 190):
        bars(c, 18, y, 48, 'vigggkv')
        for x in (21, 52):
            stamp(c, x, y, 'igiiiigk giipgigk gggggggk kkkkkkkv')
    for i in range(10):
        bars(c, 20+i, 146-i, 43-2*i, 'aghx'[i%4])
    bars(c, 26, 135, 31, 'vgiigkkv')
    case(c, 25, 160, 33, 30)
    c.chamfer(29, 163, 25, 22, 4, K['v'])
    # Damper wheel and feed on right cheek, poker leaning against the left.
    bars(c, 60, 153, 37, 'vgigkv', True)
    wheel(c, 62, 183, 6, 'vighki')
    stroke(c, [(61,184),(67,178)], 'p')
    stamp(c, 66, 176, 'vggv viig vkgg')
    wash(c, 41, 177, 34, 43, HEAT)
    wash(c, 42, 219, 31, 7, HEAT)
    c.chamfer(30, 165, 23, 19, 3, K['E'])
    for x, y in ((31,173), (34,168), (38,173), (42,166), (47,169)):
        c.poly([(x,183), (x+1,y+6), (x+3,y), (x+4,y+6), (x+6,183)], K['F'])
    bars(c, 31, 178, 21, 'FOCCOF')
    stamp(c, 34, 171, '''
..F..O..F..F... .OF.FCO.O..O.O. EFOOCCOFOCOOOOF
vEEOOOOOOOOOFEv vgkkEEEEEEEkggv .vggkkkkkkgagv.
.vgxggggggggkv. ..vkkkkkkkkkv.. ...vxxggxxxv...''')
    bars(c, 26, 184, 31, 'OFEmxv')
    for j in (152, 190):
        for x in (20, 53):
            stamp(c, x, j,'aaattia. gggggggg kgiipigk kggggggk xxxxxxxk')
    for x in (30, 35, 40, 45, 50):
        stamp(c, x, 185, 'tv. xx. xvk')
    strut(c, 13, 215, 26, 171, 'vgiv')
    stamp(c, 23, 167, 'vig.gi. .iggi.. ..igv..')
    for x, y in ((40,167), (46,162), (37,159), (35,170), (52,154), (45,157)):
        c.vl(x, y, x%2+1, K['O' if x%2 else 'F'])


def rates(c):
    case(c, 140, 125, 55, 47, 'vsmah')
    c.r(144, 129, 47, 38, K['x'])
    for i, name in enumerate(('FUEL','RATIONS','PARTS','ORE')):
        y = 131+i*9
        c.hl(146, y+6, 42-i%2*4, K['a'])
        sign(c, 147, y, name, 'c')
        stamp(c, 180, y, ['..c.. .ccc. c.c.c ..c.. ..c..','..c.. ..c.. c.c.c .ccc. ..c..','..... ..... ccccc ..... .....'][i%3])
    bars(c, 139, 169, 57, 'htmxv')
    stamp(c, 149, 167, '....cc..ccc. .cccbb..chc.')
    stamp(c, 181, 165, 'vvvvvvv vhhhhhv vgggggv vaaaaav')


def balance(c):
    """Loaded to the left. The rider and pointer sit off the zero mark."""
    shadow(c, 104, 186, 31, 2)
    case(c, 88, 179, 32, 8)
    bars(c, 100, 139, 41, 'vghciaigv', True)
    for s in (-1, 1):
        strut(c, 102, 164, 102+s*9, 179, 'vighv')
    bars(c, 95, 175, 19, 'vpigkv')
    stamp(c, 101, 131, '...c... ..cpc.. .vpcig. .viggk. .vpgig. .vgigk.')
    strut(c, 78, 142, 131, 136, 'vciggkv')
    for i in range(12):
        c.vl(83+4*i, 143-(4*i+3)//9, 2+i%2, K['k'])
    wheel(c, 104, 142, 6, 'vgpcgi')
    bars(c, 113, 137, 10, 'vphigv', True)
    stroke(c, [(104,143),(106,158)], 'c')
    stamp(c, 102, 156, 'g.g.c.g.g ipppppppi .vgggggv.')
    for x, y in ((80,145), (128,139)):
        for a in (-10, 0, 10):
            c.line(x, y, x+a, y+24, K['p' if a<0 else 'i'])
        stamp(c, x-2, y-3, 'vigiv vicgv vgggv .vkv.')
        if x == 80:
            ore(c, x-6, y+18, 0)
            ore(c, x, y+19, 1)
        else:
            for a in (x-6,x+1):
                stamp(c, a, y+17, '..cc.. .vggv. ..ig.. .ppig. vigigk vigigk vggggk vkkkkk')
        for j, k in enumerate('vcpigkv'):
            c.hl(x-11+j, y+24+j, 23-2*j, K[k])
        stamp(c, x-5, y+26, 'bbbbpp')


def assay():
    c = Canvas(W, 264)
    rock(c, 418)
    strut(c, 53, -5, 9, 124)
    strut(c, 71, 111, 220, 18)
    strut(c, 108, -4, 218, 98, 'vkgiagkkv')
    # Core library, with a ladder pushed against the far end.
    strut(c, 85, 45, 210, 33)
    samples(c, 95, 49, 6, 3)
    cores(c, 100, 4, 7)
    for y in range(21, 113, 9):
        x = 188-(y-21)//3
        bars(c, x, y, 20, 'aigkv')
    for x in (184, 203):
        strut(c, x, 16, x-34, 120, 'vaghkv')
    strut(c, 82, 97, 211, 97)
    strut(c, 205, 82, 180, 210)
    for j in (13, 16, 27):
        wire(c, -1, j, 174, j-35, 36, 'uvv')
    flue(c)
    cores(c, 55, 68, 5)
    c.remap(0, 0, W, 105, glaze('vsusmxxaxkkga'))
    lamp(c, 118, 43, 22)
    # Recessed cashier. A sliding mesh with slotted bottom and a small tray.
    case(c, 68, 102, 75, 78, 'vkgah')
    c.r(72, 106, 66, 69, K['v'])
    mesh(c, 72, 106, 66, 63, 'k')
    for x in (72, 85, 123, 135):
        bars(c, x, 107, 64, 'gkx', True)
    bars(c, 73, 121, 64, 'aigkv')
    case(c, 89, 109, 31, 11)
    sign(c, 94, 112, 'ASSAY', 'c')
    bars(c, 87, 164, 34, 'agkxgkkv')
    stamp(c, 91, 160, '...ccccc.. ..cccaaa.. .hcahhhha. chccchhhh.')
    for j in range(3):
        wire(c, 138, 94+j*2, 210, 111+j, 12, 'uv')
    floor(c, 216, [(117,225,35),(180,229,26)])
    samples(c, 69, 188, 7, 2)
    bars(c, 62, 182, 134, 'vactmmxmkv')
    for x in (67, 117, 181):
        bars(c, x, 186, 33, 'vkigggkv', True)
        stamp(c, x, 213, 'vgiipggv vgiggkgv vgggggkv viiiiggv vgggggkv')
    wash(c, 101, 179, 39, 44)
    wash(c, 73, 154, 17, 45)
    lamp(c, 71, 127, 102)
    lamp(c, 158, 117, 100)
    wash(c, 163, 186, 29, 37)
    rates(c)
    balance(c)
    # Counter weights, a docket spike, pencil, and the assay scoop.
    for x, y in ((137,176), (145,178), (153,179)):
        stamp(c, x, y, '..cc.. .vggv. ..ig.. .ipig. vipigk vigigk vggggk vkkkkk')
    stamp(c, 164, 175, '.....p..... .....i..... ..cccihha.. .hhhhipcca. ..ccchhhha. ..aahhcchh. chhhhchhha. aahhhhhhaa. kkkkkkkkkk.')
    stroke(c, [(159,186), (166,183)], 'c')
    stamp(c, 177, 178, '........ccci. .......ipgggi ..ipppppigggk ppiiiiggigkk. kkkkkk..kkk..')
    furnace(c)
    strut(c, 1, 230, 18, 119)
    strut(c, 206, 116, 192, 228)
    shadow(c, 181, 226, 17, 3)
    cores(c, 171, 185, 3)
    glove(c, 73, 222)
    ore(c, 165, 222, 0)
    stamp(c, 158, 228, 'h..ii..c. ..c.k..ga .kk.....k')
    cup(c, 80, 179)
    return c


def belt(c):
    """Cut through to space. Only the sky is VOID in the traffic mask."""
    edge = [(15,72),(22,61),(19,56),(31,44),(39,43),(39,35),(47,27),
            (65,20),(83,21),(94,13),(111,17),(121,10),(152,9),(164,20),
            (178,26),(180,41),(191,45),(198,74),(186,86),(191,100),
            (163,116),(94,125),(54,118),(35,107),(31,90),(21,87)]
    # Dust filament, backlit along the upper torn edge. Keep the travel lane
    # below it clear except for the few tumbling rocks in the foreground.
    c.remap(0, 0, W, 132, {'VOID':'SOOT'})
    c.poly(edge, K['v'])
    rng = random.Random(724)
    spine = [(36,61),(47,55),(52,47),(57,50),(67,38),(74,36),(77,30),
             (87,31),(94,27),(111,36),(117,35),(121,39),(128,35),
             (135,39),(147,33),(155,39),(166,38),(177,44)]
    # Fingers of opaque dust curl down from the ridge.
    fringe = [(36,62),(53,57),(61,60),(68,54),(72,58),(83,42),
              (87,46),(90,41),(95,42),(100,57),(107,46),(113,48),
              (124,47),(131,57),(136,53),(142,56),(149,42),(156,48),
              (165,44),(177,46)]
    for (x0,y0), (x1,y1) in zip(spine, spine[1:]):
        for x in range(x0, x1):
            y = y0 + round((x-x0)*(y1-y0)/(x1-x0)) + rng.choice([0,0,1,-1])
            for (a,b),(d,e) in zip(fringe, fringe[1:]):
                if a <= x < d:
                    n = max(2, b+round((e-b)*(x-a)/(d-a))-y+rng.randint(-2,2))
                    break
            for j in range(-min(n, 4+x%3), n):
                if c.get(x, y+j) != K['v']:
                    continue
                if j < -3:
                    key = 's' if j == -4 else 'u'
                elif j <= 0:
                    key = ('mWRO' if 61 < x < 106 else 'umWR')[j+3]
                else:
                    key = 's' if j == 1 or j == n-1 else 'k'
                c.p(x, y+j, K[key])
    for x,y,r in ((59,48,14),(77,35,19),(99,37,9),(129,43,12),(159,42,6)):
        for i in range(r):
            c.hl(x-i, y+i, 1+(r-i)//3, K['s' if i > r-4 else 'k'])
        stroke(c, [(x-5,y+7),(x-9,y+10),(x-10,y+14)], 'u')
    for finger in [[(71,38),(69,44),(61,48)], [(87,31),(83,39),(83,43)],
                   [(111,38),(109,43),(105,45)], [(141,40),(138,46),(131,54)]]:
        stroke(c, finger, 's')
    for _ in range(79):
        x, y = rng.randrange(22, 194), rng.randrange(12, 121)
        if c.get(x, y) == K['v']:
            c.p(x, y, K[rng.choice('ggagip')])
    for x, y in ((73,32), (133,83), (166,64), (85,101)):
        stamp(c, x, y, '.g. gpg .g.')
    stamp(c, 43, 70, '''
......ttta..... ....cthaaaa.... ..cchhaaxxsg... .hhaaaxxxgksg.. ahaxxgggkkkksg.
.gxagggkgkkkkk. .sgggkkksssssk. ..kxkksssssss.. ....ssssssss...''')
    stamp(c, 145, 91, '''
.....aaa.......... ...hcchha....xx... ..hhhaachaaaaags.. .ahaxaaaaaaggggks.
.aaaaxxagggggggkk. xxxggggggggkggggk. ssggggkgkkkkkkkks. .kkgkkkkskskkkss..
...kskkkssssss.... ...sssssssss...... .....ssss.........''')
    for x, y in ((54,85), (96,54), (124,96), (170,78), (83,26), (162,49)):
        stamp(c, x, y, '.haa. haggg gkkks .ssk.')
    for x, y in ((70,80), (111,89), (90,61), (164,88), (127,92), (55,36)):
        stamp(c, x, y, 'ag. gks .s.')
    # Keep sky distinct from the ink in front until the last pass.
    c.remap(0, 0, W, 126, {'VOID':'NIGHT'})
    # Pockets of loose spoil between the lintel and the lip.
    for x, y, w, h in ((34,24,25,14),(53,14,23,12),(64,15,17,9),
                       (115,2,27,12),(138,4,22,13),(157,12,14,14),
                       (182,32,16,24),(11,54,20,20),(177,86,23,20)):
        shard(c, x, y, w, h, 'skxa')
    strut(c, 5, 73, 60, 13)
    strut(c, 34, 31, 177, -6)
    strut(c, 158, 1, 207, 63)
    strut(c, 13, 53, 34, 128)
    strut(c, 202, 47, 174, 129)
    strut(c, 6, 93, 46, 128, 'vkgiagkv')
    strut(c, 169, 114, 213, 79, 'vkgiagkv')
    for x, y in ((28,48),(181,32),(24,93),(181,88)):
        case(c, x, y, 13, 9)
        stamp(c, x+2, y+2, 'icggggci iggggggi kgkkkgkk')
    chain(c, 34, 52, 90)
    # Iron dogs and cables in front of the stars also occlude traffic.
    wire(c, 153, 3, 212, 56, 17, 'uv')

    for x in (33, 182):
        lamp(c, x, 101, 80)


def pod(c, x, y):
    """Green enamel housings. Recess the slats behind the rolled leading lip."""
    for j, key in enumerate('vfe'):
        c.chamfer(x+j, y+j, 28-2*j, 17-2*j, 4-j, K[key])
    bars(c, x+3, y+2, 21, 'ffe')
    bars(c, x+2, y+11, 24, 'nnn')
    bars(c, x+3, y+14, 22, 'uw')
    for i in range(4):
        bars(c, x+4+4*i, y+6, 5, 'nve', True)
    stamp(c, x+20, y+4, 'Hf.e fe.n ee.n ee.n .e.n .enn .nnk')
    bars(c, x+2, y+4, 10, 'fn', True)
    stamp(c, x+5, y+1, 'HHff.f..n .f......e')
    stamp(c, x+4, y+11, 'eeneeneeneeneen nffnffnffnffnnn')
    stamp(c, x+23, y+3, 'Hfe. feen eenv .env .env .env .env .env .enn')
    stamp(c, x+25, y+1, 'nv. fnv een')
    stamp(c, x+21, y+11, 'feen. nnnn. kkkk. wwWWw .ww..')


def foundry(c):
    """Foundry 07, broadside. The lower pod rests on the rear saddle."""
    # Swept fin, aerial and pennant in the gap between the speck runs.
    c.poly([(54,150),(40,127),(52,127),(84,146)], K['v'])
    c.poly([(55,148),(42,128),(51,128),(78,146)], K['r'])
    stroke(c, [(43,128),(51,128),(71,141)], 'l')
    stroke(c, [(45,130),(51,130),(65,140)], 'o', 2)
    stroke(c, [(47,135),(56,135),(64,140)], 'c', 2)
    stamp(c, 51, 130, 'Ooo. oro. .ro.')
    stamp(c, 52, 138, 'orrro. rttroo .rrror ..xxrr')
    bars(c, 91, 121, 14, 'vgiv', True)
    stamp(c, 79, 122, '....wwwwwwwww ..WRRRRRRWWWw wRRRRWWwwwwww wwWWww.......')
    stamp(c, 91, 119, '.vv. vRPv vRWv .gg.')
    case(c, 100, 126, 17, 9)
    bars(c, 103, 129, 10, 'kgik')
    # The top edge and keel converge at the bow. Pull the livery stripe
    # around the nose and let the underside pick up the two rail lamps.
    for x in range(44, 173):
        aft = max(0, (81-x)/37)
        fore = max(0, (x-123)/49)
        top = 131 + round(16*aft**2 + 27*fore**1.65)
        keel = 175 - round(15*aft**2 + 15*fore**1.6)
        for y in range(top, keel+1):
            t = (y-top)/(keel-top)
            key = 'vOOllllllloooooooorrrrEEuuv'[round(t*26)]
            if y in (158,159,160):
                key = 'Bch'[y-158] if x < 150 else 'Olr'[y-158]
            if x >= 145 and max(top+1,keel-12) <= y < keel-6:
                key = 'loooFr'[y-keel+12]
            if y == keel:
                key = 'v'
            elif y >= keel-3:
                key = 'wWR'[keel-y-1] if x < 75 or x > 137 else 'uww'[keel-y-1]
            elif y >= max(top+2,keel-7) and (x < 70 or x > 142):
                key = 'W' if y >= keel-5 else 'r'
            if (x+(y-142)//5) % 19 == 2:
                key = dict(O='l', l='o', o='r', r='E', c='h', B='c').get(key, key)
            c.p(x, y, K[key])
    for x in (94, 107):
        stamp(c, x, 132, 'llOOOlll lOlllllo olollllo .oooooor')
    stamp(c, 94, 138, 'OBOOOo. lllloo.')
    # Low, raked glass. Deep shadow below the brow, the cut reflected
    # across the panes, and one narrow red reflection on the forward face.
    c.poly([(114,137),(117,129),(132,129),(146,136),(159,149),(125,149)], K['v'])
    c.poly([(117,136),(119,130),(131,130),(144,136),(156,147),(123,147)], K['o'])
    stroke(c, [(119,130),(131,130),(143,136),(155,147),(161,150)], 'O')
    c.poly([(116,135),(140,135),(154,148),(121,148)], K['v'])
    for x, rake in ((118,4),(128,6),(138,10)):
        c.poly([(x,136),(x+7,136),(x+rake+7,146),(x+rake,146)], K['d'])
        stroke(c, [(x+1,136),(x+5,136),(x+rake+4,141)], 'G', 2)
        stroke(c, [(x+1,137),(x+4,137),(x+5,138)], 'H', 2)
        stroke(c, [(x+rake,145),(x+rake+5,145)], 'g')
    stroke(c, [(143,137),(151,145)], 'i')
    stroke(c, [(145,140),(151,146)], 'R')
    stroke(c, [(119,148),(151,148),(158,152)], 'r', 2)
    bars(c, 122, 148, 29, 'Ol')
    stamp(c, 119, 132, 'lOBOOOOllloo. oollllooooorr rrrrrrrrErrrr')
    stamp(c, 122, 143, 'GGdd. dGGdd .dddd')
    stamp(c, 133, 143, 'GGdd. dGGdd .dddd')
    # The hatch sits in the large raised panel on the navigation sprite.
    stroke(c, [(95,163),(95,141),(117,141)], 'r', 3)
    stroke(c, [(96,163),(96,140),(117,140)], 'O', 2)
    stroke(c, [(96,163),(119,163),(124,158)], 'r', 2)
    case(c, 100, 144, 15, 20, 'vrolO')
    case(c, 102, 146, 11, 17)
    stamp(c, 104, 148, 'vkkkkkv gHHGGdv gHGdddv gdddddv kkkkkkv ....... ....... ....OOk ....ork')
    for y in (149, 157):
        stamp(c, 101, y, 'pig igk')
    c.r(127, 151, 10, 7, K['o'])
    sign(c, 128, 152, '07', 's')
    stamp(c, 116, 152, 'looo. rrroo .OBlr .lllr .rrr.')
    stamp(c, 139, 151, 'lOo... oloo.. rooo.. rrooo. .rooo. .rrooo .Erroo')
    for x in (92, 117, 140):
        stamp(c, x, 158, 'cBBc. hhch. .aah. .rro. ..Er.')
    for x in (94, 109, 126):
        stamp(c, x, 166, 'roooorr .rrrrrE ..EEEu. ..uww..')
    stamp(c, 150, 153, '...roooooor. ..olOBOOllor .olOOBBOllor .oolOOOooorr ..rrrrrrrEE.')
    # Ribbed bell, longitudinal gold rail and hot-side reflections from
    # the left pendant. The two pods straddle the engine block.
    case(c, 43, 141, 46, 25, 'vrolO')
    case(c, 36, 145, 35, 18)
    bars(c, 34, 147, 14, 'vpgkgv', True)
    for x in (40, 46, 52, 58, 64):
        bars(c, x, 146, 16, 'igkkv', True)
        stamp(c, x, 147, 'pi hg ig')
        stamp(c, x, 157, 'Wuk Rwk Rwk Wuk')
    for x in (43, 59):
        stamp(c, x, 144, 'vpiigv iggggk ggkgkv')
        stamp(c, x, 161, 'wRRRww uWWWWu .wwwu.')
    bars(c, 36, 152, 48, 'kOlork')
    bars(c, 35, 153, 17, 'PRW')
    stamp(c, 82, 152, 'rr. ooo ooo rrr EE. ...')
    pod(c, 64, 127)
    pod(c, 64, 160)
    stamp(c, 89, 141, 'wwwggv RPPRWw WRRWWw .www..')
    for x in (47, 62):
        stamp(c, x, 151, 'vppig igigk ppiig iiigk ggkgk vkggv')
    stamp(c, 73, 146, 'olOOOlllro. ollllllloo. orrrrrorrr. .ooooooo...')
    stamp(c, 86, 152, 'rlloo. olOolr ololrr .rrrrE ..EE..')
    stamp(c, 36, 148, 'PR. Rw. Rw. Ww. WW. RP. RP. RW. Rw. Rw. WW. ww.')
    stroke(c, [(144,166),(151,165),(166,160)], 'R')
    stroke(c, [(153,164),(160,162)], 'P')
    stamp(c, 145, 161, 'oFFFo. roFFFr .rrRRR ..WRRW')
    stamp(c, 163, 156, 'looo.. oFFFo. FRRRRF RRRPPR')


def cradle(c):
    # Rails run back to a vanishing point to the right, under the low sling.
    for j in range(7):
        y = 171+j*5
        bars(c, 16, y, 183, 'xagxv')
        for x in range(20+j%3, 200, 22):
            stamp(c, x, y, 'giagv ..xkv')
    for x in (79, 148, 171, 215):
        strut(c, x, 169, x-61, 204, 'vkipigv')
    for x in (54, 164):
        wash(c, x, 193, 41, 11)
    shadow(c, 109, 189, 71, 5)
    shadow(c, 108, 175, 66, 9)
    foundry(c)
    # Flat shoes on two canted saddles. The wheels sit below the tie beam.
    bars(c, 81, 187, 56, 'vigkgv')
    for x, s in ((56,1),(159,-1)):
        left = min(x,x+28*s)-7
        for j in (0, 28*s):
            wheel(c, x+j, 194, 6, 'vgiakp')
        case(c, left, 185, 42, 9)
        for j in (5, 18, 31):
            stamp(c, left+j, 187, 'piggggv bigggkv vkkkkkv')
        shoe = x+22*s
        height = 176 if s == 1 else 173
        for j, key in enumerate('vpiigkv'):
            c.line(x+3*s, 185+j, shoe, height+1+j, K[key])
        # The forward shoe follows the rising keel.
        for i in range(-8, 9):
            y = height if s == 1 else height-round(i/4)
            bars(c, shoe+i, y, 1, 'vpiik' if abs(i) > 5 else 'vigkv')
            if abs(i) == 6:
                stamp(c, shoe+i, y+1, 'c g')
        # Wedge driven in from the outside, its heel catching the lamp.
        c.poly([(x-4*s,185),(x+6*s,177),(x+6*s,185)], K['m'])
        stroke(c, [(x-4*s,184),(x+5*s,177)], 't')
        stroke(c, [(x+3*s,180),(x+3*s,184)], 'h')
    for x in (49, 162):
        wash(c, x, 192, 27, 10)
        stamp(c, x, 188, 'vwwwwwwv wWRPPRWw wWPPPPWw .wwwwww.')


def skip(c, x, y):
    for j in (-7, 7):
        wheel(c, x+j, y+14, 4, 'vgik')
    ore(c, x-9, y-4, 1)
    ore(c, x-1, y-6, 2)
    ore(c, x+3, y-4, 0)
    for i in range(14):
        u = i//3
        c.hl(x-13+u, y+i, 27-2*u, K['vciakggggggikv'[i]])
    for i in (-8, 0, 8):
        bars(c, x+i, y+3, 9, 'iak', True)
    stamp(c, x-2, y+5, 'viciv viigk vggkv')


def cutter(c):
    # A pneumatic cutting shoe clamped to a track in the right wall.
    strut(c, 197, 117, 185, 178, 'vkgiaigkv')
    case(c, 180, 149, 20, 15)
    bars(c, 188, 148, 14, 'gipigk', True)
    wire(c, 187, 161, 214, 125, 22, 'wuv')
    strut(c, 184, 151, 177, 139, 'vgigkv')
    for r, light in ((15, glaze('vksddkdDDkdDD')), (8, {'PETROL':'TEAL','GUNMETAL':'PETROL'})):
        c.ell(179, 138, r, r, lambda i,j,k:light.get(k))
    for a, b in ((167,130), (160,138), (175,124), (184,134), (169,147), (185,148)):
        c.line(179, 138, a, b, K['D'])
    stamp(c, 175, 133, '''
....D..... ....D..D.. ....Y.D... ..D.bY.... ...Ybb....
DDYbbbYYDD ...YbY.... ..D.Y.D... .D..D..D.. ....D.....''')
    for x, y in ((171,143),(176,152),(168,137),(173,126),(185,130),(170,145)):
        c.p(x, y, K['b'])


def winch(c):
    shadow(c, 114, 229, 21, 3)
    case(c, 96, 218, 37, 11)
    for x in (100, 125):
        bars(c, x, 218, 10, 'viiagkv', True)
    bars(c, 100, 207, 29, 'vkiipigagggkkv')
    for x in range(105, 124, 3):
        strut(c, x, 208, x-3, 217, 'igk')
    for x in (97, 122):
        case(c, x, 204, 8, 18)
    wheel(c, 128, 216, 9, 'vgiakgkic')
    stroke(c, [(127,216),(134,209)], 'i', 2)
    stamp(c, 133, 206, 'vttmv vmmmv vxxxv')
    wire(c, 55, 219, 111, 217, 11, 'vuv')
    wire(c, 54, 217, 111, 216, 10, 'muv')
    stamp(c, 50, 214, 'gi..gi. ig..gii. .ippiggv ..gggkv.')


WINDOWS = {'cinder_mouth': [dict(rect=[16, 9, 182, 109], sky=['VOID'])]}


def mouth():
    c = Canvas(W, 264)
    rock(c, 441)
    belt(c)
    strut(c, -5, 105, 81, 132)
    strut(c, 138, 129, 220, 98)
    for x in (11, 197):
        chain(c, x, 70, 164)
    bars(c, 42, 118, 129, 'xkggkx')
    bars(c, 15, 124, 181, 'vgkkgkkv')
    bars(c, 23, 126, 165, 'aiagkv')
    for x in (27, 71, 144, 181):
        bars(c, x, 115, 14, 'kgak', True)
    for x in (28, 193):
        lamp(c, x, 157, 123)
    cradle(c)
    cutter(c)
    # Far shift walk and the skip run. Speck sole rows are 126 and 207.
    bars(c, 0, 201, W, 'kggaaaigkv')
    for x in range(10, 211, 31):
        bars(c, x, 201, 9, 'gag', True)
    for x, y in ((25,181), (190,181), (8,191)):
        skip(c, x, y)
    floor(c, 216, [(49,222,33),(159,226,36)])
    for x in range(7, 216, 40):
        bars(c, x, 205, 13, 'vkigkv', True)
        stamp(c, x-1, 214, 'giipiggk giiggggk vgggkkkv')
    bars(c, 0, 208, W, 'vhiagkv')
    for x in range(10, 216, 20):
        stamp(c, x, 209, 'giccigk giggigk vggggkv')
    winch(c)
    strut(c, 1, 158, 21, 236)
    strut(c, 209, 163, 188, 239)
    lunch(c, 33, 216)
    glove(c, 143, 225)
    # Exchange the temporary sky colour for VOID only after all struts are in.
    c.remap(0, 0, W, 118, {'VOID':'SABLE'})
    c.remap(0, 0, W, 126, {'NIGHT':'VOID'})
    return c


# ------------------ The hollow end, from the belt
BAY = (18, 53)
INSIDE = 12  # Left edge of the tug in port texture coordinates.
SPACE = Path(ROOT)/'tools/art_src/space'


def shard(c, x, y, w, h, keys):
    """Long cleavage planes. The upper left scarp catches the sun."""
    a, b = x+w, y+h
    l, r = x+w//3, a-w//4
    t, f = y+h//3, b-h//3
    c.poly([(x,t),(l,y),(r,y+1),(a,t),(a-1,f),(r,b),(x+2,b-1)], K[keys[0]])
    c.poly([(x,t),(l,y),(r,y+1),(a,t),(r,f),(l,b-1),(x+1,f)], K[keys[1]])
    c.poly([(x,t),(l,y),(r,y+1),(a-2,t),(l,t+1),(x+1,f)], K[keys[2]])
    stroke(c, [(x,t),(l,y),(r-1,y+1)], keys[3])
    stroke(c, [(l,b-3),(l+2,f),(r,t)], keys[0])
    c.hl(l+2, t+1, 2, K[keys[2]])


def asteroid(c):
    edge = [(5,35),(11,29),(16,29),(22,23),(28,24),(38,20),(48,22),
            (55,18),(65,20),(71,16),(80,19),(84,25),(94,26),(98,31),
            (103,33),(102,38),(109,43),(110,51),(115,55),(113,61),
            (108,63),(108,69),(100,72),(97,80),(91,79),(83,86),(74,85),
            (66,94),(57,92),(53,89),(45,92),(35,86),(26,86),(19,80),
            (11,79),(5,72),(13,62),(19,44),(4,41)]
    c.poly(edge, K['s'])
    c.poly(edge[:17]+[(99,60),(69,80),(47,86),(16,71),(23,48),(5,41)], K['x'])
    # Long fault on the night side, rubble broken off the sunward edge.
    for x, y, w, h in ((90,54,21,15),(80,61,22,18),(59,70,29,17),(47,79,21,13),
                       (78,74,14,10),(44,63,19,21),(93,39,16,16),(74,29,19,31)):
        shard(c, x, y, w, h, 'vsux')
    for x, y, w, h in ((8,60,26,19),(25,68,25,18),(35,74,17,13),(47,56,32,24),
                       (53,38,24,25),(67,27,27,25),(85,30,17,11),(77,49,16,18)):
        shard(c, x, y, w, h, 'sxah')
    for x, y, w, h in ((66,17,17,16),(79,25,15,13),(45,19,29,17),(27,21,23,16),
                       (13,24,18,16),(5,29,15,12),(6,66,18,12),(23,74,14,9),
                       (55,32,18,13),(49,65,14,13)):
        shard(c, x, y, w, h, 'xahc')
    for x, y, w, h in ((76,39,12,10),(67,57,16,13),(89,43,11,12),(35,69,14,9),
                       (33,26,13,10),(54,24,9,7),(10,32,9,6),(21,66,9,9)):
        shard(c, x, y, w, h, 'sxah')
    for ridge in ([(5,35),(11,29),(16,29),(22,23),(28,24)],
                  [(28,24),(38,20),(48,22)], [(54,19),(61,18),(65,20)],
                  [(65,20),(71,16),(80,19)], [(84,25),(94,26),(97,30)],
                  [(5,72),(9,67),(12,67)]):
        stroke(c, ridge, 'c')
    shard(c, 13, 26, 11, 8, 'xahc')
    shard(c, 55, 15, 7, 13, 'xahc')
    shard(c, 82, 23, 8, 10, 'xahc')
    shard(c, 97, 52, 12, 10, 'suxa')
    shard(c, 36, 78, 14, 10, 'sxah')
    shard(c, 62, 78, 9, 13, 'sxua')
    stroke(c, [(92,63),(97,62),(101,57),(105,58)], 'm')
    stroke(c, [(94,62),(97,61)], 't')
    stroke(c, [(83,58),(87,57),(91,54)], 'm')
    c.hl(86, 56, 2, K['t'])
    stroke(c, [(55,88),(60,83),(61,79),(68,77)], 'x')
    rng = random.Random(68)
    for _ in range(160):
        x, y = rng.randrange(5, 111), rng.randrange(21, 92)
        if c.get(x, y) in ('ASH','CHAR','UMBER','SABLE'):
            c.line(x, y, x+rng.randrange(1,5), y-2,
                   lambda i,j,k: {'ASH':'STONE','CHAR':'SABLE','UMBER':'CHAR','SABLE':'VOID'}.get(k))


def derrick(c):
    # Split legs, cage winding sheave, signal and spill chute.
    for x in (26, 57):
        strut(c, x, 27, 39, 7, 'vgiak')
    for y in (11, 17, 23):
        bars(c, 36, y, 11, 'aigk')
        stroke(c, [(36,y),(46,y+6)], 'i')
    for x in (35, 45):
        bars(c, x, 5, 22, 'vpig', True)
    bars(c, 32, 7, 20, 'ciagkv')
    wheel(c, 41, 7, 6, 'vipgki')
    stroke(c, [(40,2),(17,25)], 'g')
    stroke(c, [(43,2),(71,19)], 'i')
    stamp(c, 34, 0, '.R. RPR wWw .g. .i. .i. .g.')
    bars(c, 26, 23, 36, 'iagkv')
    for x in (28, 49):
        stamp(c, x, 20, 'ipppiiigv igwwwwigv igRPPWigv kkkkkkkkv')
    strut(c, 79, 44, 110, 20, 'vpigxkv')
    for x in range(83, 111, 5):
        y = 44-round((x-79)*24/31)
        stamp(c, x, y, 'ig. iig gkg vgv')
    strut(c, 91, 37, 108, 34, 'vigk')
    bars(c, 108, 21, 17, 'vigkv', True)
    stamp(c, 106, 16, '.wPRw. .vWwv. iggggiv ppiiigk vkgigkv vkkkkkv')


def bore(c, x, y):
    stamp(c, x, y, '''
...haaax... ..hgvvvkx.. .agvwwwvkx. xgvwRRWwvkx
xgvwPPWwvks xkvwwwwvvks sxxxxxxgkks .agigigak.. ..kkkkkk...''')


def exterior():
    c = Canvas(116, 96, None)
    asteroid(c)
    derrick(c)
    for x, y in ((70,29), (81,46), (72,65), (39,72)):
        bore(c, x, y)
    wire(c, 76, 39, 88, 55, 7, 'uv')
    wire(c, 77, 72, 90, 54, 6, 'uv')
    # Squared-off drift through the left end, far cheek and deep stops.
    c.poly([(16,37),(53,35),(68,42),(70,63),(56,70),(15,68)], K['k'])
    c.poly([(17,40),(53,39),(62,44),(62,62),(54,66),(16,66)], K['v'])
    for x in (33, 47, 56):
        bars(c, x, 39, 27, 'kgk', True)
        for y in (42, 60):
            stamp(c, x, y, 'gwwg gRRk kwwk')
    for y in (45, 57):
        bars(c, 21, y, 31, 'kv')
    for x in (23, 41):
        stamp(c, x, 40, 'vagggaggggv vggggxgggv. .vvvvvvvv..')
        stamp(c, x, 62, '..kkgggggk.. .vpiigpiigv. vggggggggggv')
    stamp(c, 19, 43, 'gwwww. .WRPw. ..ww..')
    stamp(c, 19, 61, '..ww.. .WRPw. gwwww.')
    for y in (35, 65):
        bars(c, 12, y, 45, 'vpiagkv')
        for x in range(16, 56, 8):
            stamp(c, x, y+1, 'iigk pcig ggkk')
    strut(c, 18, 44, 29, 36, 'vigkv')
    strut(c, 17, 59, 27, 67, 'vigkv')
    for y in (37, 64):
        stamp(c, 12, y-2, 'vgggggv viwwwiv vwRRRwv vRPBPWv vwRRRwv .vkkkv.')
    # Continue the near cheek over the bow to the inner edge of the rock face.
    front = Canvas(c.w, c.h, None)
    for y in range(42, 65):
        for x in range(63, 84):
            front.p(x, y, c.get(x, y))
    shard(front, 58, 34, 15, 20, 'sxah')
    shard(front, 57, 53, 17, 16, 'sxah')
    bars(front, 54, 35, 36, 'vpiaggkv', True)
    for y in (39, 53, 64):
        stamp(front, 53, y, 'vgggggggv vipppiiig vgiigiggk vkkkkkkkv')
    strut(front, 44, 36, 55, 46, 'vpiagkv')
    strut(front, 43, 67, 57, 57, 'vgiagkv')
    for y in (39, 63):
        stamp(front, 51, y, 'vgiggv iwRRwi wRPPWw kwWWwk vkkkkv')
    return c, front


def write_space():
    key = {}
    for line in (SPACE/'key.txt').read_text().splitlines():
        words = line.partition('#')[0].split()
        if words:
            letter, name = words
            key[name] = letter
    for suffix, c in zip(('', '_front'), exterior()):
        name = 'port_cinder'+suffix
        header = f'# bay {BAY[0]} {BAY[1]}\n# inside {INSIDE}\n{c.w} {c.h}\n'
        rows = [''.join(key[p] if p else '.' for p in row) for row in c.a]
        (SPACE/(name+'.txt')).write_text(header+'\n'.join(rows)+'\n')
        pix.write(OUT.parent/'space'/(name+'.png'),
                  [[RGB[p] if p else (0,0,0,0) for p in row] for row in c.a])


def docking_review():
    """Empty and at the end of arrival, in ship_view.gd draw order."""
    space = OUT.parent/'space'
    port = pix.read(space/'port_cinder.png')
    front = pix.read(space/'port_cinder_front.png')
    tug = pix.read(OUT.parent/'ships/foundry_tug/nav.png')
    views = []
    left = 20  # Leave space outside the mouth for the approach.
    for occupied in (False, True):
        view = pix.blank(left+len(port[0])+4, len(port), RGB['VOID'])
        pix.paste(view, port, left, 0)
        if occupied:
            pix.paste(view, tug, left+INSIDE, BAY[1]-len(tug)//2)
        pix.paste(view, front, left, 0)
        views.append(view)
    target = Path(ROOT)/'docs/art/cinder/docking.png'
    target.parent.mkdir(parents=True, exist_ok=True)
    pix.write(target, pix.scale(pix.hstack(views), 4))


VENUES = {
    'cinder_lamproom': (lamproom, [[91,224],[24,219],[46,226],[141,220],[162,226]],
                        [[-1,'idle'],[1,'work'],[-1,'idle'],[1,'idle'],[-1,'idle']], []),
    'cinder_mouth': (mouth, [[143,233],[39,232]], [[-1,'idle'],[1,'idle']],
                     [[42,85,126],[100,166,126],[37,91,207],[137,183,207]]),
    'cinder_assay': (assay, [[119,231],[36,232]], [[-1,'idle'],[1,'idle']], []),
}


def write_all():
    for name, (paint, feet, crowd, lanes) in VENUES.items():
        c = paint()
        weather(c, paint == mouth)
        band(c)
        c.save(OUT/(name+'.png'))
        meta = dict(feet=feet, crowd=crowd, lanes=lanes)
        if name in WINDOWS:
            meta['windows'] = WINDOWS[name]
        (OUT/(name+'.json')).write_text(json.dumps(meta))
    write_space()
    docking_review()


if __name__ == '__main__':
    write_all()
