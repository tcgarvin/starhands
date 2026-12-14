"""Kettle Reach. Run from the repo root with python3 tools/art_src/v4/kettle.py."""
import json
import math
import random

from venues import Canvas, OUT, letters, box, dial, wire, kettle, mug, steam, stool
from v4.rooms import INK

COL = dict(INK, k='SOOT', K='GUNMETAL', l='IRON', L='PEWTER', D='DEEPSEA',
           z='ICE', T='TEAL', Y='CYAN', M='EMBER', A='FLARE', O='ORANGE')


class Plate(Canvas):
    def __init__(self):
        super().__init__(216, 264)
        self.rng = random.Random(119)

    def p(self, x, y, c):
        super().p(x, y, COL.get(c, c))

    def strip(self, x, y, n, keys, vert=False):
        self.bands(x, y, n, keys, not vert)

    def stamp(self, x, y, pattern):
        for j, row in enumerate(pattern.split()):
            for i, k in enumerate(row):
                if k != '.':
                    self.p(x+i, y+j, k)


def sky(c, h):
    # Scalloped vapour, feathered only at the boundary of each condensation.
    for y in range(h):
        for x in range(216):
            d = max(r-math.hypot(x-u, (y-v)*1.5) for u, v, r in
                    [(7, 78, 48), (53, 66, 33), (76, 68, 22), (102, 48, 24),
                     (141, 30, 38), (177, 19, 26), (208, 3, 35)])
            d += 2*math.sin(x*.27+y*.14)+c.rng.uniform(-2, 2)
            if d > 0:
                c.p(x, y, 'DDDDTTqqQ'[min(8, int(d/4))])
            if c.rng.random() < .008:
                c.p(x, y, c.rng.choice('qqQz'))
    for x, y in [(17, 13), (59, 31), (95, 11), (129, 67), (82, 84)]:
        c.stamp(x, y, '..z .zQ .Qq qD')


def sail(c, x, y, w, h):
    for s in (-1, 1):
        for i in range(1, w+1):
            t = i/w
            u = x+s*i
            a = y+round(h*(.62*t+.12*math.sin(t*math.pi)))
            b = y+h-round(h*(.38*t+.09*math.sin(t*math.pi)))
            c.vl(u, a, b-a, 'Q' if s < 0 else 'q')
            c.vl(u, a, (b-a)//3, 'z' if s < 0 else 'Q')
            c.p(u, a, 'z')
            c.p(u, b, 'Q')
        c.line(x, y+h//2, x+s*w, y+round(h*.62), 'D')
        for t in (.34, .68):
            i = round(w*t)
            c.line(x, y+round(h*.62), x+s*i, y+round(h*(.62*t+.12*math.sin(t*math.pi))), 'Q' if s > 0 else 'q')
            c.line(x, y+round(h*.62), x+s*i, y+h-round(h*(.38*t+.09*math.sin(t*math.pi))), 'D' if s > 0 else 'q')
    c.strip(x-1, y-2, h+22, 'qk', True)
    c.r(x-2, y+h//2, 4, 3, 'o')
    c.p(x, y+h//2, 'O')


def tank(c, x, top, r, base, far=False):
    """Lathed pressure vessel with a cold shoulder and reflected furnace light."""
    h = int(.67*r)
    for y in range(top, base):
        a = max(0, 1-(y-top)/h)
        w = round(r*math.sqrt(1-a*a))
        for i in range(-w, w+1):
            t = i/max(w, 1)
            light = .72-.52*t-.69*t*t+.55*a
            k = ('koEEf' if far else 'voEfF')[min(4, max(0, int(light*3.45)))]
            if abs(i) == w:
                k = 'q' if i < 0 else 'k'
            elif y < top+3:
                k = 'Q' if not far else 'f'
            elif not far and base-y < 7+round(12*(1-t*t)):
                k = 'M' if base-y < 4+round(6*(1-t*t)) else 'c'
            elif -.69 < t < -.59 and not far:
                k = 'F'
            elif t > .9 and not far:
                k = 'o'
            c.p(x+i, y, k)
    # Project meridians from the crown to the tangent of the shell.
    for t in (-.82, -.28, .52, .89):
        for j in range(h):
            u = x+round(r*t*math.sqrt(1-(1-j/h)**2))
            if j > 1:
                shade = c.get(u, top+j)
                c.p(u, top+j, {'CELADON': 'f', 'SEAFOAM': 'E',
                               'ENAMEL': 'o', 'OXIDE': 'k'}.get(shade, 'o'))
        if t in (-.82, .52):
            c.vl(x+round(r*t), top+h, base-top-h, 'o' if t < 0 else 'k')
    for i in range(-r+1, r//2):
        j = top+h-round(h*math.sqrt(1-(i/r)**2))
        c.strip(x+i, j, 1, 'zQq' if -r*.78 < i < 0 else 'Qq')
    cap = max(3, r//6)
    c.strip(x-cap, top-2, 2*cap+1, 'QfEok')
    span = base-top-h
    for y in (top+h, top+h+span//2, base-11):
        for i in range(-r-1, r+2):
            j = y+round((1-(i/r)**2)*min(5, r/6))
            c.strip(x+i, j, 1, 'Eok' if far else ('FfEok' if i < 0 else 'fEokk'))
            if i % 7 == 0:
                c.strip(x+i, j+1, 2, 'qk' if far else 'Fk')
    if far:
        c.strip(x-3, top-4, 7, 'fEoko')
        c.strip(x-1, top-9, 5, 'qk', True)
        c.p(x, top-10, 'Q')
    else:
        for _ in range(r):
            i = c.rng.randrange(-r+2, r-1)
            j = c.rng.randrange(top+h, base)
            c.hl(x+i, j, c.rng.randint(1, 3), 'E' if i < 0 else 'k')
        c.strip(x-r, base-4, r*2, 'kMAv')


def pipe(c, x, y, n, vert=True, hot=False):
    c.strip(x, y, n, 'kMCOOAMkv' if hot else 'kqFfEEokv', vert)
    for i in range(20, n-1, 29):
        u, v = (x, y+i) if vert else (x+i, y)
        c.strip(u, v, 9, 'M' if hot else 'o', not vert)
        c.p(u+int(vert), v+int(not vert), 'C' if hot else 'F')
    for i in range(5, n-3, 29):
        u, v = (x-2, y+i) if vert else (x+i, y-2)
        c.strip(u, v, 13, 'klofkv', not vert)
        c.p(u+1, v+1, 'Q')


def gauge(c, x, y, r):
    dial(c, x, y, r, 'B', 'ofEo')
    for i in range(-3, 4):
        a = i*.62
        c.p(x+round((r-5)*math.sin(a)), y-round((r-5)*math.cos(a)), 'A' if i > 1 else 'K')
    c.line(x-1, y+1, x+r-6, y-3, 'M')
    c.r(x-1, y-1, 3, 3, 'k')


def patch(c, x, y, number):
    box(c, x, y, 18, 12, 'voEfF')
    c.r(x+2, y+2, 14, 8, 'o')
    letters(c, x+5, y+3, number, 'F')
    for u in (x+1, x+15):
        for v in (y+1, y+9):
            c.strip(u, v, 2, 'Fk')


def valve(c, x, y):
    for i, n in [(-3, 10), (0, 14), (2, 8)]:
        c.vl(x+i, y+3, n, 'o')
    dial(c, x, y, 7, 'o', 'rbv')
    for i in (-1, 1):
        c.line(x-4, y-4*i, x+4, y+4*i, 'A')
    c.strip(x-1, y-1, 3, 'Clk')


def still(c, x, y, base):
    c.strip(x, y, base-y, 'kqfEfooKkoov', True)
    for j in range(y, base-7, 15):
        c.strip(x-2, j, 16, 'Qfok')
        c.strip(x+2, j+6, 7, 'kAOk')
        c.vl(x+5, j+6, 4, 'o')
    c.strip(x+3, y-10, 10, 'kqEok', True)
    c.stamp(x+2, y-17, '...O ..OA.A .AOC.O .OCCA. .OCOA. ..OA.. kfffffk')


def walk(c, y, x=0, w=216):
    c.strip(x, y-11, w, 'Qk')
    c.hl(x, y-6, w, 'K')
    for u in range(x, x+w, 12):
        c.strip(u, y-10, 11, 'Ek', True)
        c.line(u, y+3, u+6, y+9, 'l', 2)
    c.strip(x, y+1, w, 'qovsov')
    for u in range(x+3, x+w-4, 12):
        c.hl(u, y-11, 4, 'z')
        c.strip(u, y+1, 2, 'FkoEkk')


def floor(c, focus, top):
    # Foreshortened plates fan out beneath a stepped pool of firelight.
    depth = 237-top
    for y in range(top, 237):
        t = y-top
        scale = 1+t/54
        for x in range(216):
            dx = abs(x-focus)
            d = (dx/48)**2 + (t/depth)**2
            ramp = 'MkA' if d < .91 else 'Kkl'
            if d < .38:
                ramp = 'AMO'
            u = round((x-focus)/scale+20) % 40
            if t == depth//2 or (depth > 30 and t == depth*4//5):
                k = 1
            elif t == depth//2+1:
                k = 2
            else:
                k = 1 if u == 0 else 2 if u == 1 else 0
            c.p(x, y, ramp[k])
    if top > 200:
        c.ell(focus, top+1, 22, 1, 'C')
    for x in (2, 172):
        c.strip(x, 231, 42, 'lokvk')
        for i in range(x+1, x+41, 4):
            c.strip(i, 232, 2, 'KlK')
    c.strip(0, 237, 216, 'lKvkE')
    for x in range(8, 216, 24):
        c.strip(x, 237, 2, 'Fokvk')
    c.r(0, 242, 216, 22, 'o')


def cantina():
    c = Plate()
    sky(c, 56)
    for x, y, r in [(19, 38, 12), (31, 39, 9), (45, 34, 8), (52, 30, 11)]:
        c.ell(x, y, r, r, 'D')
        c.ell(x, y+2, r-3, r-3, 'T')
    sail(c, 27, 18, 10, 15)
    sail(c, 189, 21, 9, 13)
    # Tilted roof lights set into the squat drum.
    for x in range(216):
        bend = round(24*((x-108)/108)**2)
        for y in range(185):
            d = math.hypot((x%72-36)*.77, y-23-bend//2)
            if d < 16 and x//72 != 1:
                continue
            if d < 23 and x//72 != 1:
                k = 'QqkofEk'[int(d)-16]
            else:
                t = y-bend
                k = 'oEEo'[x//46 % 4] if t > 54 else 'loE'[x//25 % 3]
                if (x-108)%36 in (1, 2, 3):
                    k = 'kof'[(x-109)%36]
                if t in range(49, 58) or t in range(119, 128):
                    k = 'kKlofEokv'[t-(49 if t < 100 else 119)]
                if 41 < y-bend//2 < 137 and abs(x%72-36) < (y-18)//3 and k in 'koE':
                    k = dict(k='E', o='f', E='F')[k]
            c.p(x, y, k)
    for x in range(216):
        bend = round(24*((x-108)/108)**2)
        c.strip(x, 2*bend-5, 1, 'vkofEok')
        c.strip(x, 46+bend, 1, 'koq')
        if x%8 == 3:
            c.strip(x, 2*bend-3, 2, 'Fk')
    for x in (34, 181):
        c.strip(x-13, 61, 27, 'kqQzQqE')
        for i in (-10, 0, 10):
            c.vl(x+i, 61, 6, 'o')
    for x in range(0, 216, 9):
        c.strip(x, 53+round(24*((x-108)/108)**2), 2, 'Fo')
    for x in (5, 56, 142, 199):
        pipe(c, x, 0, 173)
    wire(c, 6, 63, 94, 76, 14, 'ov')
    wire(c, 125, 71, 205, 63, 21, 'ov')
    pipe(c, 0, 131, 216, False, True)
    for x in (21, 161):
        box(c, x, 98, 32, 28, 'voEfF')
        for j in range(4):
            c.strip(x+5, 103+5*j, 22, 'koE')
    # Cap on its peg and a long scarf.
    c.stamp(30, 95, '..kk....k ..Ll....l .kMMMMMMM.k .MAAAAAAMvk MAOOOOAAMkk MMMMMMMMMMM kkkkkkkk...')
    c.stamp(24, 92, '.....ll.... ....kllk... ...kMMMMk.. ..kMAAAAMk. .kMAOOAAAMk kMMMMMMMMMk kAAAMkkkkkk')
    c.strip(38, 102, 28, 'kMAOMk', True)
    for j in (123, 126):
        c.hl(39, j, 4, 'C')
    # Oilskin on a hook, pinned snapshots and a wireless with a bent aerial.
    c.stamp(15, 100, '....Lk ...kLk ..kccack .kacceeck kaccceccck kaccceccck kacecececk kacecececk')
    c.strip(15, 108, 19, 'kacecccecak', True)
    c.strip(15, 124, 11, 'kkaeek')
    for x, y in [(154, 84), (166, 81), (180, 79)]:
        c.stamp(x, y, 'BBBBBBBBB BqqqMqqqB BqQqqqqqB BqqqqqqqB BqEqqqEqB BEoEoEooB BoooooooB BBBBBBBBB BBBBBBBBB')
    c.line(184, 113, 193, 95, 'k', 2)
    box(c, 161, 111, 29, 19, 'vecat')
    for x in range(165, 177, 3):
        c.strip(x, 115, 11, 'ek', True)
    c.strip(178, 115, 8, 'kCOAM')
    for x in (180, 185):
        dial(c, x, 124, 2, 'i', 'v')
    valve(c, 49, 76)
    floor(c, 104, 176)
    for x in range(216):
        y = 141+round(30*((x-108)/108)**2)
        c.strip(x, y, 1, 'kafEM'+'c'*10+'eMk'+'a'*3+'cMekKokMAk')
        if x%13 == 2:
            c.vl(x, y+4, 11, 'e')
            c.p(x, y+9, 'a')
    for x in range(0, 216):
        y = 141+round(30*((x-108)/108)**2)
        c.p(x, y+10, 'e')
        if x%13 == 4:
            c.hl(x, y+6, 3, 'a')
            c.hl(x, y+19, 2, 't')
    c.ell(104, 192, 24, 2, 'O')
    c.hl(89, 193, 31, 'C')
    c.ell(105, 185, 49, 6, 'k')
    for x in (73, 127):
        box(c, x, 169, 10, 18, 'vurbg')
    c.strip(88, 0, 76, 'koEEffFffEEEEEEooookKKoooooookkv', True)
    for y in (7, 34, 48):
        c.strip(84, y, 40, 'kQfEokv')
    for x in range(74, 136):
        c.strip(x, 3+round(7*(1-((x-105)/31)**2)), 1, 'koEfEok')
    for x in range(89, 120, 6):
        c.strip(x, 13, 2, 'Fk')
        c.strip(x, 36, 2, 'Fk')
    tank(c, 104, 57, 43, 178)
    pipe(c, 52, 90, 79, True, True)
    for x in (66, 136):
        c.strip(x, 136, 34, 'oEMAO', True)
        for y in (138, 149, 166):
            c.strip(x, y, 4, 'kOf')
    gauge(c, 104, 99, 15)
    for x in (76, 125):
        box(c, x, 93, 8, 19, 'voEfF')
        c.strip(x+3, 96, 12, 'kv', True)
        c.strip(x+3, 102, 6, 'CO', True)
    c.strip(48, 123, 113, 'FflKkMAOk')
    for x in range(50, 160, 8):
        c.strip(x, 125, 2, 'Fk')
    for x in range(52, 161, 16):
        c.strip(x, 123, 2, 'qEkoEMkMk')
    kettle(c, 61, 112)
    steam(c, 59, 105)
    for x in (84, 120, 131, 146):
        mug(c, x, 118)
    for r, col in enumerate('kMOAMvk'):
        c.rrect(75+r, 133+r, 58-2*r, 44-2*r, 13-r, col)
    c.rrect(82, 140, 44, 30, 6, 'A')
    for x in range(84, 124):
        y = round(151+4*math.sin(x*.53)+3*math.cos(x*.88))
        c.vl(x, y, 169-y, 'O')
        c.vl(x, y+6, 169-y-6, 'C')
    for x in range(88, 124, 7):
        c.strip(x, 140, 30, 'MkA', True)
    c.strip(82, 146, 44, 'MA')
    for y in (143, 160):
        c.strip(71, y, 10, 'OlKMk')
    c.strip(129, 150, 13, 'kCOAMk')
    c.strip(83, 179, 43, 'MAMk')
    for x in range(88, 125, 5):
        c.strip(x, 179, 2, 'OCO')
    for x, y in [(49, 198), (173, 183), (128, 226)]:
        stool(c, x, y)
    # Pellet scuttle with scoop.
    c.ell(17, 216, 15, 3, 'k')
    c.strip(7, 201, 14, 'kqfEEoEEookoEEookAMk', True)
    c.ell(16, 201, 11, 4, 'F')
    c.ell(16, 201, 10, 3, 'k')
    for x in range(9, 24, 4):
        c.stamp(x, 198+x%3, '.Qq qDo ooo')
    c.line(19, 200, 28, 182, 'e', 3)
    c.line(19, 200, 28, 182, 'a')
    c.stamp(25, 179, 'kLLLLk kK..Kk .kllk. ..kk.')
    c.strip(7, 211, 20, 'lfok')
    # Card table.
    c.ell(175, 215, 21, 4, 'k')
    pipe(c, 170, 190, 25)
    for j, k in enumerate('kMcaE'):
        c.ell(175, 194-j, 23, 6, k)
    for x, y in [(161, 189), (165, 188), (177, 191), (180, 187)]:
        c.stamp(x, y, 'BBBBk BMBBk BBBBk kkkkk')
    mug(c, 187, 185)
    return c


def boom(c, points, radius):
    for (x, y), (u, v) in zip(points, points[1:]):
        wire(c, x, y, u, v, radius*3, 'vovvov')
        wire(c, x, y, u, v, radius*3+5, 'vEov')
        for j, key in enumerate('kQffEEoMk'):
            c.line(x, y-radius+j*radius//4, u, v-radius+j*radius//4, key, radius//4+1)
        if radius > 5:
            for t in (.14, .43, .59, .86):
                i = round(x+t*(u-x))
                j = round(y+t*(v-y))
                c.line(i-2, j-radius, i+1, j+radius, 'o')
                c.strip(i-2, j-radius+1, 2, 'zq')
                c.strip(i, j+4, 2, 'Fk')
        for t in (.22, .29, .72):
            i = round(x+t*(u-x))
            j = round(y+t*(v-y))
            c.line(i-2, j-radius-2, i+1, j+radius, 'k', 5)
            c.line(i-1, j-radius-1, i+2, j+radius, 'l', 2)
            c.hl(i-1, j-radius, 3, 'Q')
    for x, y in points:
        dial(c, x, y, radius+5, 'E', 'oFfov')
        dial(c, x, y, radius-2, 'C', 'rb')
        if radius > 5:
            c.stamp(x-4, y-4, '...COO... .CCOOMMM. .COOMMAM. COOMMAMMM OOMMAMMOO OMMAMMOOC .MAMMOOC. .MMOOOCC. ...OOC...')
        for i in range(6):
            c.p(x+round(radius*math.cos(i*1.047)), y+round(radius*math.sin(i*1.047)), 'F')


def dock():
    c = Plate()
    sky(c, 210)
    sail(c, 47, 9, 34, 53)
    sail(c, 89, 62, 17, 28)
    for x, y, r in [(105, 105, 20), (70, 103, 16), (9, 55, 13), (39, 79, 17)]:
        tank(c, x, y, r, 209, True)
    still(c, 50, 80, 144)
    patch(c, 27, 97, '12')
    for y in (73, 89, 106, 123):
        walk(c, y, 0, 25)
    c.strip(3, 51, 14, 'QfEok')
    for x in (5, 11):
        c.strip(x, 38, 14, 'qEok', True)
        c.strip(x-1, 41, 6, 'fok')
        c.hl(x, 37, 2, 'O')
    pipe(c, 24, 89, 117)
    tank(c, 17, 132, 26, 210)
    valve(c, 14, 161)
    patch(c, 21, 154, '04')
    walk(c, 126, 26, 90)
    # Cut into the near bow. Plates fan towards the distant end of the spar.
    for x in range(108, 216):
        t = (x-108)/108
        y = round(106-148*math.sqrt(t))
        c.vl(x, y, 215-y, 'k')
        for j in range(y, 200):
            a = (j-y)/(201-y)
            k = 'QqLllKKooEoKkkkM'[min(15, int(a*16))]
            if abs(a-.38) < .045:
                k = 'F' if a < .35 else 'f'
            if .22 < a < .29 and (x//3)%5:
                k = 'D' if a < .27 else 'q'
            if int(a*100) in (6, 17, 33, 48, 61, 84, 93):
                k = 'o' if a < .61 else 'K'
            c.p(x, j, k)
        if x%8 == 3:
            for a in (.06, .48, .84):
                j = y+round((201-y)*a)
                c.strip(x, j+2, 2, 'Lk' if a < .61 else 'lk')
    for x in range(117, 216, 14):
        y = 189-(x-117)//7
        c.strip(x, y, 12, 'KkMAOMk')
        c.vl(x+2, y+2, 3, 'k')
    for x, y in [(143, 86), (201, 58), (188, 167), (131, 161)]:
        for j in range(3):
            c.strip(x, y+3*j, 11, 'ko')
    for x, y in [(133, 79), (161, 52), (194, 23)]:
        box(c, x, y, 21, 10, 'voEfF')
        c.strip(x+4, y+3, 13, 'kMAO')
    letters(c, 170, 70, '08', 'F', 3)
    for x, y, r in [(124, 121, 12), (178, 134, 32)]:
        dial(c, x, y, r, 'o', 'ofEov')
        dial(c, x, y, r-6, 'v', 'rgbre')
        for i in range(12):
            a = math.pi*i/6
            c.r(x+round((r-4)*math.cos(a)), y+round((r-4)*math.sin(a)), 2, 2, 'L')
    boom(c, [(57, 150), (91, 113), (124, 121)], 4)
    walk(c, 197)
    c.strip(0, 199, 216, 'k'+8*'K'+'okvk')
    c.strip(0, 187, 216, 'qEok')
    for x in range(5, 216, 28):
        c.strip(x, 200, 8, 'lok', True)
        c.hl(x, 201, 2, 'L')
    boom(c, [(34, 183), (99, 147), (178, 134)], 10)
    box(c, 13, 189, 42, 25, 'voEfF')
    gauge(c, 33, 200, 9)
    # Open heater louvres below the rail.
    box(c, 76, 198, 51, 17, 'voEfF')
    c.strip(79, 202, 45, 'MAOOCCCOOAM')
    for x in range(81, 124, 5):
        c.strip(x, 202, 11, 'Mk', True)
    floor(c, 101, 213)
    # Service chest, sockets and a spanner on the lip.
    box(c, 166, 198, 23, 16, 'voEfF')
    c.strip(169, 202, 17, 'okMOk')
    c.stamp(169, 195, 'L..L...... .LLL....ll ..llllllll .ll.....ll')
    for x in (3, 190):
        box(c, x, 194, 23, 28, 'voEfF')
        c.strip(x+4, 198, 15, 'kkAOOk')
        for j in range(3):
            c.strip(x+4, 208+3*j, 14, 'ko')
        c.r(x+5, 205, 3, 2, 'C')
    for x in (2, 52, 141, 193):
        c.strip(x, 188, 10, 'zQq')
    # Reel and returned hose, wet catch pan, tagged clipboard.
    for r in (16, 12, 8):
        dial(c, 45, 204, r, 'o', 'vqEo')
    dial(c, 45, 204, 5, 't', 'vrb')
    wire(c, 42, 213, 78, 206, 13, 'vEov')
    c.ell(44, 220, 18, 2, 'k')
    c.strip(19, 221, 25, 'qEkkDqok')
    c.hl(25, 224, 9, 'Q')
    c.stamp(15, 180, '....L ...kLk kcccLLccck kBBllBBBBk kBBBBBBBBk kBKKKKKBBk kBBBBBBBBk kBKKKBBBBk kBBBBBBBBk kBKKKKKBBk kBBBBBBBBk kBBBBBAABk keeeeeeeek')
    for x in (53, 131):
        for j in range(6):
            c.hl(x-j, 218+j, j+6, 'kOOAMA'[j])
    # Near mooring bit with lunch pail.
    c.ell(191, 235, 24, 4, 'k')
    c.strip(180, 214, 21, 'kqfEEoEEoookkkkoookkAMk', True)
    for y in (231, 209):
        c.strip(174, y, 34, 'qfEook')
    c.stamp(181, 196, '....kkkkkk ....l....l ....l....l .kQQQQQQQQQQk kfEEEEEEEEEEEk kkkkkkkkkkkkkk kOAAAAAllAAAMk kOAAAAAkkAAAMk kOAAAAAAAAAAMk kOAAAAAMAAAAMk kMMMMMMMMMMMMk kkkkkkkkkkkkkk')
    wire(c, 155, 211, 188, 220, 15, 'voEov')
    return c


def coop():
    c = Plate()
    sky(c, 115)
    sail(c, 112, 0, 23, 34)
    for x, y, r in [(25, 7, 24), (66, 39, 15), (104, 45, 16),
                    (147, 16, 21), (192, 10, 28)]:
        tank(c, x, y, r, 119, True)
    still(c, 72, 19, 90)
    patch(c, 26, 30, '03')
    valve(c, 140, 38)
    walk(c, 62)
    for x in (12, 177):
        pipe(c, x, 1, 111)
    wire(c, 89, 52, 114, 51, 30, 'vEov')
    for x in (55, 160):
        c.strip(x, 29, 33, 'kqok', True)
        c.stamp(x-5, 26, '....kqqqk ...kffEEEk ..kEEEEEook .klllllllllk kkkkkkkkkkkkk ..qQzzzzzQq ...qQQQQQq')
    for x, y, r in [(45, 80, 48), (151, 78, 64)]:
        tank(c, x, y, r, 212)
    pipe(c, 0, 104, 216, False)
    pipe(c, 86, 97, 115, True, True)
    pipe(c, 194, 83, 129)
    for x in (7, 202):
        for y in range(115, 210, 8):
            c.strip(x, y, 9, 'kEfok')
        c.strip(x, 112, 99, 'kE', True)
        c.strip(x+8, 112, 99, 'ko', True)
    for x in (40, 154):
        c.strip(x-9, 75, 18, 'FfEok')
        c.strip(x-4, 69, 9, 'kffEoo')
    patch(c, 165, 88, '17')
    valve(c, 21, 100)
    # Slates on chains.
    for x in (32, 68):
        c.strip(x, 96, 29, 'klo', True)
    box(c, 19, 116, 63, 56, 'voEfF')
    c.r(23, 120, 55, 47, 'k')
    letters(c, 27, 125, 'FUEL', 'F', 2)
    letters(c, 60, 125, '11', 'B', 2)
    c.hl(23, 138, 55, 'E')
    for j, (item, price) in enumerate([('RATIONS', '9'), ('PARTS', '55')]):
        letters(c, 28, 143+j*11, item, 'F')
        letters(c, 73-len(price)*4, 143+j*11, price, 'B')
        for i in range(56, 64, 3):
            c.p(i, 147+j*11, 'l')
    c.hl(23, 151, 55, 'o')
    c.hl(34, 166, 8, 'B')
    gauge(c, 145, 103, 12)
    for i, k in enumerate('koFfEokMAk'):
        c.rrect(99+i, 116+i, 92-2*i, 70-2*i, 17-i, k)
    c.strip(108, 131, 73, 'MAOCOMk')
    for x in range(112, 180, 9):
        c.strip(x, 139, 32, 'KoEok', True)
    c.strip(109, 165, 72, 'MAAOOOCCOOMk')
    for x, y in [(114, 149), (127, 143), (140, 146), (153, 143), (166, 150)]:
        c.strip(x+3, y, 5, 'kFfok', True)
        c.strip(x+2, y-1, 7, 'lKk')
        c.rrect(x, y+4, 11, 171-y, 3, 'M')
        c.strip(x+1, y+7, 166-y, 'OCBOOOAAO', True)
        c.strip(x+1, y+9, 9, 'CCO')
        c.strip(x+2, 161, 7, 'MCCCM')
        c.hl(x+4, 163, 3, 'M')
        c.hl(x+2, 173, 7, 'C')
    c.strip(82, 176, 116, 'FflKkMOAAAMk')
    for x in (99, 179):
        c.line(x, 186, x+7, 204, 'k', 5)
        c.line(x+1, 187, x+8, 204, 'A')
    c.stamp(91, 165, '.....CC .....Ml ...CCCCO. ..CBOOOOA. .CBOOOOOAM CBOOOOOOAAM kkkkkkkkkkk MMMMMMMMMMM')
    c.strip(90, 173, 13, 'kOM')
    for x in (107, 118):
        c.strip(x, 169, 10, 'BBBBCCace')
        c.hl(x+2, 171, 6, 'K')
        c.hl(x+2, 173, 4, 'K')
    c.line(123, 175, 131, 168, 'k')
    for x in range(114, 174, 9):
        c.strip(x, 195, 7, 'okMAAOkE')
        c.hl(x+2, 198, 3, 'C')
    for x in (111, 180):
        c.strip(x, 126, 3, 'Fk')
    c.stamp(68, 174, '....llLl. ...lKk... ..lK..... .kkk..... oEfo..... oEEo..... koook....')
    # Meter with a hose returned to the hook.
    wire(c, 42, 184, 78, 177, 27, 'vsov')
    box(c, 21, 175, 41, 35, 'voEfF')
    gauge(c, 35, 189, 11)
    c.strip(26, 202, 20, 'kMAOk')
    c.strip(50, 181, 20, 'kOCAk', True)
    for y in range(185, 200, 4):
        c.hl(49, y, 3, 'k')
    floor(c, 137, 212)
    # Tray of change, curled shop cat and tally slate.
    c.strip(131, 173, 15, 'kqEok')
    for x in (133, 137, 140):
        c.strip(x, 172, 3, 'CO')
    for x in range(87, 196, 17):
        c.strip(x, 176, 2, 'qEkoEMkMkMAk')
    for x in (119, 145, 171):
        c.strip(x, 131, 2, 'kMAMMkk')
    for x in (110, 145, 178):
        c.strip(x, 117, 2, 'koFkoEMMk')
    for x in (35, 65):
        c.strip(x, 116, 2, 'FkEo')
        c.strip(x, 167, 2, 'koFk')
    c.strip(110, 205, 63, 'kMAOOCC')
    for x in range(111, 173, 6):
        c.strip(x, 205, 6, 'ko', True)
    c.stamp(164, 165, 'k....k kfkkfk....kkkkkk kFfffk..kffoooook kFFFFFkFfffoofoook kFeFFeFfffoofoofook kFFCCFFffffoofoofok .kFCCFffffoofooffok ..kffFCFFffffoooook .kCCkkCCkkkkffffok .kkkkkkkkkFFFFFok')
    box(c, 5, 147, 13, 21, 'voEfF')
    c.r(7, 150, 9, 15, 'k')
    for y in (152, 159):
        for x in range(8, 16, 2):
            c.vl(x, y, 4, 'F')
        c.line(8, y+4, 14, y, 'B')
    for x in (4, 181):
        for i in range(4):
            u = x+2+i*7
            c.stamp(u, 200-i%2*3, '.qQQ. ..qE. ..qE. .qQEE qQEook qQEook qQEook qQEook qQEook qQEook')
        c.strip(x, 208, 32, 'FfEokooEEokEEokk')
        for u in range(x+1, x+32, 9):
            c.strip(u, 209, 14, 'fok', True)
            c.strip(u, 210, 2, 'Fk')
    for x in (41, 104):
        c.ell(x, 230, 7, 2, 'k')
        c.strip(x-2, 208, 22, 'kqEok', True)
        dial(c, x, 206, 4, 'f', 'vQ')
    wire(c, 41, 210, 104, 210, 10, 'vbrv')
    return c


if __name__ == '__main__':
    for name, paint, feet, lanes in [
        ('cantina', cantina, [[54, 221], [126, 212], [15, 224]], []),
        ('dock', dock, [[127, 235], [47, 231]], [[54, 157, 197]]),
        ('coop', coop, [[61, 234], [150, 232]], [[31, 168, 62]])]:
        c = paint()
        meta = dict(feet=feet, crowd=[[1 if x < 90 else -1, 'idle'] for x, y in feet], lanes=lanes)
        if name == 'dock':
            meta['windows'] = [dict(rect=[0, 0, 123, 94], sky=['VOID'])]
        out = OUT / ('kettle_'+name)
        c.save(out.with_suffix('.png'))
        out.with_suffix('.json').write_text(json.dumps(meta)+'\n')
