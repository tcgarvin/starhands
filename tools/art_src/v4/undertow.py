"""Undertow, on the floor of the Sound. Bake the venues and export the two NAV grids."""
import json
import math
from pathlib import Path
import random
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix
from v3.canvas import Canvas, RGB, ROOT
from v4.rooms import OUT, W
from v4.venues import TYPE

SPACE = Path(ROOT) / 'tools/art_src/space'
K = dict(zip('vnaobsNcplfgLChimwtudreAEOFG', (
    'VOID NIGHT ABYSS ORBIT BLUE SKY NEBULA COBALT PERIWINKLE LAVENDER '
    'FERN ACID LIME CHARTREUSE HAZE STEEL MIST PALE PEACH APRICOT '
    'GUNMETAL CHESTNUT SIENNA ORANGE OXIDE ENAMEL SEAFOAM CELADON').split()))


class Room(Canvas):
    def __init__(self):
        super().__init__(W, 264)

    def ink(self, x, y, rows):
        for j, row in enumerate(rows.split()):
            for i, k in enumerate(row):
                if k != '.':
                    self.p(x+i, y+j, K[k])

    def word(self, x, y, text, k):
        for ch in text:
            for j, mask in enumerate(TYPE[ch]):
                for i in range(3):
                    if int(mask) & (4 >> i):
                        self.p(x+i, y+j, K[k])
            x += 4

    def bar(self, x, y, length, keys, vertical=False):
        self.bands(x, y, length, [K[k] for k in keys], not vertical)

    def path(self, pts, key, width=1):
        for a, b in zip(pts, pts[1:]):
            self.line(*a, *b, K[key], width)

    def disk(self, x, y, rx, ry, keys):
        for j, k in enumerate(keys):
            self.ell(x+.5, y+.5, rx-j, ry-j, K[k])

    def pad(self, x, y, w, h, r, keys):
        for j, k in enumerate(keys):
            self.rrect(x+j, y+j, w-2*j, h-2*j, max(0, r-j), K[k])

    def cord(self, x, y, u, v, sag, keys='vnav'):
        for i in range(u-x+1):
            t = i/(u-x)
            j = round(y+(v-y)*t+4*sag*t*(1-t))
            if i:
                self.path([(x+i-1,last),(x+i,j)], keys[0])
            self.bar(x+i, j, 1, keys)
            last = j

    def frill(self, x, y, w, pitch, depth, keys):
        for i in range(w):
            t = 2*(i%pitch)/pitch-1
            j = round(depth*math.sqrt(1-t*t))
            self.bar(x+i, y+j, 1, keys)
            if i%pitch == pitch//2:
                self.p(x+i, y+j+1, K['p'])


def glimmer(c, x, y, w, k='b', high='s'):
    """A broken net of reflected wave crests, with points of light at the seams."""
    for a, b, t in [(0,0,k),(11,2,k),(19,-2,high),(26,-1,k),(34,3,k),(40,1,high)]:
        if a >= w:
            break
        if a:
            c.line(x+u, y+v, x+a, y+b, K[t])
        if a in (11, 26):
            c.path([(x+a,y+b),(x+a-4,y+b+4),(x+a-13,y+b+5)], k)
        u, v = a, b


def kelp(c, x, y, h, direction, keys='vnao', size=1):
    """Ribbon weeds with split leaves and little bladders."""
    def stem(j):
        return x + direction*round(4*math.sin(j/11)+j*.09)
    for j in range(h):
        a = stem(j)
        c.bar(a, y-j, 1, keys[:2]*size, True)
    for j in range(3, h-4, 7*size):
        a, b = stem(j), y-j
        d = (1 if (j//(7*size))%2 else -1)*direction
        length = min(h-j+6, size*(10+j%5))
        for i in range(length):
            u = round((.49+.25*math.sin(i/4))*i)
            t = round(size*2*math.sin(math.pi*i/length))
            c.hl(a+d*u-t, b-i, 1+2*t, K[keys[1]])
            c.p(a+d*u-t, b-i, K[keys[2 if i > 3 else 0]])
        if j%3:
            c.ink(a+2*d, b-2, keys[3]+keys[2]+' '+keys[2]+'.')


def chimes(c, x, y):
    for dx, dy, r, side in [(0,0,6,1),(13,-3,5,1),(24,-4,4,-1),(33,-6,3,-1),(41,-7,2,1)]:
        for j in range(-r+1, r):
            a = x+dx+int(j%5 == 1)
            b = y+dy+j
            w = round(math.sqrt(r*r-j*j))
            c.hl(a-w, b, w*2+1, K['n'])
            if -r+1 <= j < r-1:
                c.hl(a-side*w, b, 1+(j < 0), K['t' if j >= 0 else 'u'])
        c.hl(x+dx-r+1, y+dy-r+1, r+1, K['p'])


def sleeper(c, x, y, scale):
    # The tip of the fluke is lost behind the kelp.
    for points in [
        [(0,16),(2,10),(9,6),(29,3),(43,3),(53,0),(51,4),(69,7),(92,13),
         (110,12),(121,6),(116,12),(110,17),(92,18),(63,23),(42,29),
         (23,29),(7,25),(1,21)],
        [(30,24),(38,33),(55,41),(51,35),(43,24)],
        [(104,14),(115,5),(130,2),(120,10),(115,15),(129,23),(115,21),(107,16)]
    ]:
        c.poly([(x+round(u*scale), y+round(v*scale)) for u,v in points], K['n'])


def sea(c, bottom, moons, whale, seed):
    rng = random.Random(seed)
    for y in range(bottom):
        for x in range(W):
            u = x+y*.31+1.4*math.sin(y/8)
            light = 1.35-y*.012+.26*math.sin(x/25+y/16)
            for l, r, intensity in [(39,56,.58),(84,91,.65),(92,123,1),(127,133,.54),(167,196,.48)]:
                if l < u < r:
                    light += intensity
            c.p(x, y, K['aob'[min(2,max(0,int(light+.35)))]])
    for a,b,w in [(5,47,37),(96,16,40),(144,40,38),(68,104,43),(22,99,37),(116,74,36)]:
        glimmer(c,a,b,w,'o','b')
    for _ in range(72):
        a, b = rng.randrange(W), rng.randrange(2, 42)
        c.hl(a, b, rng.randrange(2, 15), K[rng.choice('boobps')])
    chimes(c, *moons)
    sleeper(c, *whale)
    for j in range(158):
        a,b = rng.randrange(W), rng.randrange(bottom)
        c.p(a,b,K[rng.choice('oobpls')])
    for x in (8, 28, 50, 159, 181, 211):
        kelp(c, x, bottom, rng.randrange(33, bottom-27), rng.choice([-1,1]), 'naoo')
    for a,b in [(37,56),(83,93),(107,88),(184,65),(57,115)]:
        c.ink(a,b,'.oo. o..b .bb.')
    for x,y in [(7,33),(29,61),(189,47),(211,18)]:
        kelp(c, x, bottom, bottom-y, 1 if x<100 else -1, 'vafg', 2)


def wet(c, x, y, h):
    c.vl(x, y, h, K['o'])
    c.vl(x+1, y+2, h//2, K['b'])
    c.ink(x-1, y+h, '.o. bso soa .a.')


def rib(c, x, y, height, lean=0):
    for i in range(height):
        a = x+round(lean*math.sin(math.pi*i/height))
        keys = 'vnaocaaNnvaov'
        if i%29 in (2,3,4,5,6):
            keys = ['vpcbooocccnav','vsbpccaaNooav','vopcaaNnnacan','vnaaaaNnnaaan','vvnnnnnnvvvnv'][i%29-2]
        c.ink(a, y+i, keys)


def deck(c, y, pools):
    rng = random.Random(y)
    for j in range(y,240):
        distance = j-y
        for x in range(W):
            u = round((x-103)*64/(distance+45))+106
            k = 'aNacaa'[(u//24+distance//8)%6]
            if distance%8 < 2:
                k = 'no'[distance%8]
            if u%24 < 2:
                k = 'vn'[u%24]
            if distance%8 == 2 and u%24 in (4,21):
                k = 'p'
            c.p(x,j,K[k])
    for _ in range(75):
        a,b = rng.randrange(W),rng.randrange(y,238)
        c.hl(a,b,rng.randrange(2,9),K[rng.choice('acno')])
    for x,j in pools:
        for rx,ry,pairs in [(40,7,'aocpNb'),(23,4,'obps')]:
            table = {K[a]:K[b] for a,b in zip(pairs[::2],pairs[1::2])}
            c.ell(x,j,rx,ry,lambda a,b,k: table.get(k))
        glimmer(c,x-19,j-2,42,'p','s')
        c.hl(x-6,j,9,K['s'])
    c.bar(0,237,W,'anv')
    for x in range(4,W,24):
        c.bar(x,237,17,'ocn')
        c.ink(x+2,237,'pa av')


def lamp(c, x, y, top):
    c.bar(x-1, top, y-top-6, 'vov', True)
    for rx, ry, low, high in [(16,19,'naN','aoc'),(10,13,'aocbpn','ffggga')]:
        table = dict(zip(map(K.get,low),map(K.get,high)))
        c.ell(x+.5,y+2,rx,ry,lambda i,j,k: table.get(k))
    c.ink(x-5,y-10,'''
    ...vopav... ...vpplv... ...vnaav... ....fgf.... ....gLg....
    ...fgLLf... ...gLCLg... ..fgCCLLf.. .fgLCCLLgf. .gLwCCCLLg.
    fgCwCCCCLLf fLCCCCCCLLf fgLCCCCLLgf .fgLLLLLgf. ..fgggggf..
    ...vpcav... ....vnv....''')


def horn(c, x, y, size, right):
    """Cast shell, six flutes opening from the ferrule to a rolled scalloped lip."""
    def point(i,j):
        return x+round((i-19)*size*right), y+round((j-43)*size)
    def fill(pts,k):
        c.poly([point(i,j) for i,j in pts],K[k])
    def ridge(pts,k,w=1):
        c.path([point(i,j) for i,j in pts],k,w)
    stem, top = point(5,0)
    c.bar(stem-2,0,top+5,'vanov',True)
    c.path([(stem-3,0),(stem-10,top//2),(stem-10,top-13),(stem,top)],'v',2)
    c.path([(stem-3,0),(stem-10,top//2),(stem-10,top-13),(stem,top)],'c')
    for b in range(14,top,25):
        c.ink(stem-3,b,'vobpoav vccaaav .vnnnv.')
    c.pad(stem-6,top-3,13,15,4,'vpcan')
    c.ink(stem-4,top,'ohswpppca aaopocaaa vvvnnnnvv .obbbcoa. .ssplppa. .bcnaaaav .oLgvvvv.')
    fill([(0,9),(11,9),(13,16),(19,22),(28,26),(40,28),(47,27),
          (47,40),(36,51),(-5,52),(-9,46),(-3,34),(1,21)],'v')
    fill([(1,10),(10,10),(12,18),(23,27),(42,30),(40,39),(-6,46),(1,25)],'a')
    for i, (a,b) in enumerate([(-8,2),(0,12),(10,23),(21,34),(32,46)]):
        u = 2+i*2
        mid = (a+b)//2
        edge = 44-i*3
        fill([(u,9),(u+2,9),(u+2+i,18),(u+6*i//2,25),(b,edge),(a,edge+6),(u-1,26)],'c')
        ridge([(u,11),(u+1,19),(u+i*2,26),(mid,edge+1)],'p' if i!=1 else 'b',3)
        ridge([(u,11),(u+1,19),(u+i*2,26),(mid,edge)],'s' if i<3 else 'l')
        ridge([(u,18),(u+i,26),(a,edge+2)],'a')
    for j,k in enumerate('vpspcv'):
        ridge([(-1,9+j),(10,9+j)],k)
    # Scalloped oval seen from below, tilted towards the listener.
    for d,k in enumerate('vlsbcanv'):
        for i in range(-27+d,28-d):
            r = math.sqrt(1-(i/(28-d))**2)
            scallop = 1.7*math.cos(i*.58)
            j = round(43-.25*i-(11-d+scallop)*r)
            end = round(43-.25*i+(12-d+scallop)*r)
            a,b = point(i+19,j)
            _,e = point(i+19,end)
            c.vl(a,b,e-b+1,K[k])
    for i in range(-21,22,6):
        ridge([(19+i,32-round(i*.25)+abs(i)//6),(19+i//3,42)],'N')
    ridge([(1,53),(6,54),(10,55),(15,54),(18,55),(23,54)],'w')
    ridge([(10,45),(15,42),(22,40),(26,40)],'g',2)
    ridge([(13,45),(18,43),(23,42)],'C')
    c.ink(x-2,y-1,'.LLg. LwCCg gLLgf .fff.')


def lounge_seat(c, x, y, n):
    c.disk(x+n*9,y+6,n*9+4,4,'v')
    c.pad(x,y-12,n*18,20,7,'vNcan')
    for i in range(n):
        a = x+i*18
        b = y-26-(i%2)*3
        c.pad(a-1,b,21,y-b-4,9,'vpcN')
        c.ink(a+3,b+3,'..pppppp.. .plppcccp. pppcccccac pccccaaccc cccccaaacc ccccaavacc .ccaaccpc. .cccaccac. ..cccccc..')
        c.pad(a-2,y-11,22,13,6,'vNpc')
        c.ink(a+1,y-9,'..ppplllppppp... .pplppppcpccpc. ppppccccacccccp. ccccccccpccaaac. ..ccccacaccaN.. ...aNaNaaNNa...')


def listening():
    c = Room()
    sea(c,176,(59,39),(45,55,1.04),17)
    for x,y,h,d in [(7,185,105,1),(64,179,55,1),(148,179,73,-1),(207,184,90,-1)]:
        kelp(c,x,y,h,d,'vfgL')
    for a,b,h in [(47,86,21),(53,81,8),(139,63,11),(174,90,35),(36,115,14),(184,103,5)]:
        wet(c,a,b,h)
    # Scalloped armour of the observation blister and the hydrophone leads.
    for x in range(W):
        height = 5+round(29*(abs(x-110)/112)**3)
        c.vl(x,0,height+4,K['n'])
        c.bar(x,height,1,'acpnav')
    for a,b,d in [(0,92,27),(14,93,18),(136,221,17),(138,200,24),(5,49,48)]:
        c.cord(a,-8,b,0,d,'vaonv')
    for a in (-3,10,186,199):
        rib(c,a,0,214,(-5 if a<50 else 6))
    for a in (19,177):
        c.bar(a,32,144,'vacaav',True)
        for b in (47,93,142):
            c.ink(a-1,b,'voobppav vpcaaocv vnnannnv')
    glimmer(c,76,164,43,'o','b')
    glimmer(c,112,155,34,'o','p')
    c.bar(0,171,W,'vsbpocaanvan')
    c.frill(0,182,216,18,6,'cpcaavn')
    c.bar(0,194,W,'NcaanaacNnnavvvaa')
    for a in range(10,W,18):
        c.bar(a,192,17,'vcan',True)
    deck(c,209,[(50,219),(119,229),(175,216)])
    lounge_seat(c,22,204,4)
    lounge_seat(c,126,205,4)
    # The borrowed set leaves an empty hook. One curled lead snakes down the wall.
    c.pad(12,127,49,43,8,'vaocn')
    c.frill(12,126,48,12,4,'vpcan')
    for x in (22,37,52):
        c.ink(x-2,136,'abppa aicpa apopa .aov. .apa. .vav.')
        if x==37:
            continue
        c.pad(x-7,139,15,17,7,'vlcn')
        c.ink(x-5,143,'..a.....a.. .a.......a. a.........a')
        for a in (x-8,x+3):
            c.pad(a,147,6,10,3,'vpc')
            c.ink(a+1,149,'osl. bba. ocaa oLa. acn.')
        c.cord(x-6,156,x+7,154,7 if x==52 else 12,'vov')
    c.bar(10,169,52,'vppbaNv')
    c.pad(153,125,48,45,6,'vpcan')
    c.word(158,131,'SONG LOG','l')
    c.hl(158,138,36,K['c'])
    for j, counts in enumerate(((4,4,3),(4,1),(4,4,4))):
        b = 141+8*j
        c.ink(158,b,'..l. .p.p p..l .pp. ..p.')
        for i,count in enumerate(counts):
            a = 165+i*10
            for k in range(count):
                c.vl(a+k*2,b+k%2,5,K['h' if k!=2 else 'm'])
            if count==4:
                c.line(a-1,b+5,a+7,b,K['l'])
    c.bar(151,169,53,'vpbcnv')
    c.hl(168,168,6,K['w'])
    c.ink(180,165,'vccccccv phhhhhhp immmmmi. vvvvvvv.')
    lamp(c,50,113,26)
    lamp(c,168,107,15)
    horn(c,136,126,.70,1)
    horn(c,93,145,1,-1)
    # A short fluted tea stand and a full pot on a warming pad.
    c.disk(109,219,22,4,'vn')
    c.disk(109,215,17,4,'vpc')
    c.bar(101,190,24,'vancaopcaaoccaaNv',True)
    c.disk(109,194,26,7,'vnca')
    c.disk(109,190,27,6,'vpoa')
    c.frill(84,193,50,10,3,'pcaNv')
    c.ink(97,187,'...ggggggggggg... .ffgLLLLLLLLLggf. fgggggggggggggggf')
    c.ink(92,176,'''
    .........vvv.......... .........lsp.......... .......vpppppv..vvv...
    .vsv..vlspppppvplaav.. vplpv..nnnnnnnna..opv. .aspavplllllppca..acv.
    ..cpppswsbpppppca.ccv. ...pppslbboobobcaacv.. ....bsbbobobooocaav...
    .....bbbooooocaavv.... .....occaaaaaaccv..... ......vfgLLggfv.......
    .......vvvvvvv........''')
    c.ink(95,166,'..p. .l.. p... .p.. ..p. .l.. .p.. p... .p..')
    for a,b in [(88,185),(120,183),(111,188)]:
        c.ink(a,b,'vggggv. lCLLlpv spccalp bpccacv .coav.. .vvv...')
    c.ink(120,194,'vpppllpca pspcppcpn cbcacbpcn cbcapbpcn abpacbpcn .bcacbca. .pplpppl. .a.a..a..')
    return c


def dray(c):
    """07 at the end of a dive. The painted fin, twin pods and stepped wheelhouse."""
    c.poly([(62,158),(40,129),(54,129),(86,148)], K['v'])
    c.poly([(61,154),(42,130),(53,130),(79,147)], K['r'])
    c.path([(43,130),(53,130),(74,144)],'t')
    c.path([(46,132),(53,132),(68,142)],'e',2)
    c.path([(50,137),(56,137),(63,141)],'m',2)
    c.bar(95,119,17,'visnv',True)
    c.ink(82,119,'...........rrrvv. ......rreeeeeetc. ..reeeeerrrrr.nn. .rrerrr...... .rrr.........')
    c.pad(102,125,17,13,4,'vhin')
    c.ink(105,128,'oooobbboob sbbbssssbo caaaaaaaaa')
    for x in range(48,177):
        stern, bow = max(0,(78-x)/30), max(0,(x-124)/52)
        roof = 132 + round(14*stern**2+26*bow**1.5)
        keel = 178 - round(13*stern**2+16*bow**1.8)
        for j in range(roof,keel+1):
            k = 'vutAAAAeeeeeeeerrrrrNNnv'[round((j-roof)*23/(keel-roof))]
            if 158<=j<=160:
                k='wmh'[j-158]
            if (x+j//6)%18==1:
                k = dict(A='e',e='r',r='N',w='h',t='e').get(k,k)
            if j==keel:
                k='v'
            c.p(x,j,K[k])
    # Wheelhouse, low visor and mullions.
    c.poly([(115,136),(120,130),(134,130),(148,137),(160,150),(121,150)],K['v'])
    c.path([(118,135),(121,131),(134,131),(146,137),(157,148)],'t',2)
    c.path([(119,134),(134,134),(143,137)],'e',2)
    for x,r in [(119,3),(129,5),(139,9)]:
        c.poly([(x,138),(x+7,138),(x+r+7,148),(x+r,148)],K['o'])
        c.path([(x,138),(x+5,138),(x+4+r//2,143)],'s',2)
        c.path([(x+1,138),(x+5,138)],'w')
        c.path([(x+r,146),(x+r+5,146)],'a')
    c.path([(122,149),(155,149),(164,155)],'r',3)
    c.path([(122,149),(155,149),(164,155)],'A')
    c.pad(96,140,25,26,5,'rtAe')
    c.pad(101,143,15,22,5,'vricn')
    c.ink(104,146,'ahsssssha oswsbbboa obsbboooa aoooooaaa nnnnnnnnn .hh....ii .i......i .......tt .......rr')
    for j in (147,157):
        c.ink(100,j,'hmi idn')
    c.word(130,152,'07','v')
    c.ink(153,155,'..eAAAArt.. .eAtttuAee. eAAuuuteeer eAteeeerrrr .eeerrrrr..')
    for x in (97,120,145):
        c.ink(x,158,'hwmw. hmh.. .iih. .rre. ..rr.')
    c.pad(42,143,49,24,6,'vreAr')
    c.pad(35,146,41,18,5,'vhidn')
    for a in range(38,69,6):
        c.bar(a,147,16,'viidnv',True)
        c.ink(a,147,'vwmv .hi. .i..')
        c.ink(a,159,'sbo. obo. aon.')
    c.bar(35,153,53,'vrAeNv')
    for x in (44,59):
        c.ink(x,152,'vihihiv hmiiiin iiiiidn hihiidn ddiddnv niiiinv')
    c.bar(34,148,14,'vhsbvn',True)
    for y in (128,160):
        c.pad(65,y,28,18,5,'vFO')
        c.bar(68,y+12,21,'EOEE')
        for x in range(69,86,4):
            c.bar(x,y+5,7,'vnF',True)
            c.ink(x,y+4,'OFO EEF')
        c.ink(69,y+1,'GmGFFFF..FOO. FFFF.O.OOO .O.......E')
        c.ink(87,y+3,'GFO. FFEO OFEO OOEO OOEO OEEO OEEO OEE. OEE. EEE. .EE.')
        c.ink(86,y+12,'EEEnn .ffgf .gLLf')
    c.ink(87,144,'vEEEnv gLLLgf gCCLgf .ffff.')
    c.ink(76,149,'AAuutAAte AteAeAee eeeeerre rrrrrrrr')
    # The water turns the pod and the keel into blue silhouettes.
    table = {K[a]:K[b] for a,b in zip('vNrEeOFGihdnA','vnacooobcbanp')}
    c.remap(38,168,139,12,table)
    for x,y,h in [(53,139,9),(67,137,23),(79,144,8),(91,151,17),(119,148,21),
                  (124,155,11),(148,151,16),(164,156,11),(171,159,6)]:
        wet(c,x,y,h)
        c.ink(x-1,y,'pss .sb .b.')
    for x in (43,72,96,125,158,170):
        y=168+x%3
        c.ink(x-5,y-2,'..s....s... ...b..b... .bswsssbb.. bssbbobsssb ooaoobbobbo ..aooo..oo.')
        c.hl(x-4,y+4,8,K['s'])


def impeller(c,x,y):
    c.disk(x,y,18,18,'vnacon')
    for i in range(6):
        t = math.pi*i/3+.25
        u,v = x+round(13*math.cos(t)),y+round(13*math.sin(t))
        c.line(x-1,y-1,u-1,v-1,K['c'],3)
        c.line(x-1,y-1,u-1,v-1,K['p'])
        c.ink(u-1,v-1,'ppc slp pan')
    for i,k in enumerate('vlpca'):
        c.ring(x+.5,y+.5,15-i,16-i,K[k])
    c.disk(x,y,6,6,'vpcai')
    c.ink(x-2,y-3,'hmmhi imhii iiddn .ddn.')
    c.ink(x+6,y+7,'vcccv pllpav pcccan paaanv .vvvn.')


def pump(c):
    c.disk(35,224,29,4,'v')
    c.pad(6,119,48,103,13,'vnacn')
    c.pad(12,123,39,30,9,'vpcav')
    for x in (16,26,36):
        c.pad(x,128,9,17,3,'afg')
        c.bar(x+2,130,5,'LLg')
        c.ink(x+2,139,'gLLgg gggff fgfff fffnf')
    c.ink(37,130,'gLCCg LLCCL gLLLg .ggg.')
    c.bar(10,146,43,'vfgfacNv')
    c.frill(10,122,42,14,4,'pca')
    for x in (14,22,38,46):
        c.bar(x,154,64,'vocaav',True)
        for y in (157,180,208):
            c.ink(x-1,y,'vpcboav vacaaav vnnnnnv')
    c.disk(33,162,10,10,'vpcanhi')
    c.ink(29,157,'..mm.mm.. .m..d..m. m.......m ...i..L.. m....L..m ....L.... ..ndnnn..')
    c.line(33,163,30,159,K['v'])
    c.pad(12,174,44,43,8,'vcoa')
    for x in range(18,54,6):
        c.bar(x,179,36,'cnan',True)
    impeller(c,36,191)
    c.bar(11,211,44,'vpoacnnv')
    for x in (18,40):
        c.ink(x,213,'cchhcc pamiav caaaan nvvvvn')
    c.ink(49,199,'vafggfav naLLLgan vafggfav vvnnnnvv')


def suits(c):
    c.disk(192,222,32,5,'v')
    c.pad(160,169,57,54,9,'vcon')
    for x in (163,186,207):
        c.bar(x,173,45,'vocaa',True)
    c.bar(159,174,57,'vpcanv')
    for x in (163,184):
        c.ink(x+4,173,'vaaaav vphpcv vvnnvv ..ha.. ..ia..')
        c.disk(x+8,187,10,10,'vpoac')
        c.ink(x,181,'''
        .....hsssbpp..... ...lobbbbboocp... .cbbnnnnnnnnacp..
        .obvssssbooonac.. aponssbbooaavaop. psansbbboaaavacp.
        pboabbboaaaavacp. cbonooooaaanvacp. ..cannnnnnnvnap..
        .cpcacoooooocpa.. ..aaapppaaapaa...''')
        c.bar(x,193,17,'vpcanv')
        for i in (0,8):
            c.ink(x+i,198,'''
            ..vvv.. .vppav. .pcnav. .pcnav. .pccav. .abocv. vobocav vbbocav
            pbboocv pbboocv sbcooav pbcooav poaooav boacoav boaocav poacaav
            bcaacav pcaaacv ppavccv vvv.vvv''')
    c.bar(159,217,56,'vpoaanv')
    c.ink(177,193,'..vhhv. .hiddn. .i..in. .ihhiv. ..vvv..')


WINDOW = dict(rect=[34,64,148,32],sky=['ORBIT','BLUE','ABYSS'])


def lock():
    c = Room()
    sea(c,120,(83,42),(55,45,.76),52)
    # All gate hardware in the traffic strip uses distinct inks from the sea.
    for x in range(W):
        y = round(13+28*(abs(x-108)/110)**2)
        c.vl(x,0,y+2,K['v'])
        c.bar(x,y-8,1,'acaaNvvcaoan')
        t = (x%30-15)/15
        c.bar(x,y+3,1,'vncaaav'[:3+round(4*math.sqrt(1-t*t))])
    c.frill(0,-6,W,24,9,'ncaanvn')
    for x in range(0,W,24):
        c.ink(x+10,6,'nppcan vnoanv .vnv..')
    for x in (-8,5,19,184,198,211):
        rib(c,x,0,182,6 if x<100 else -6)
    for x in (29,186):
        for y in (43,67,91):
            c.disk(x,y,10,14,'vncNn')
            c.ink(x-3,y-3,'accppca vphhhav naiiiav vaaaaan vnnnnnv')
    c.bar(0,100,W,'vpcaanNavn')
    c.frill(0,97,W,24,6,'vppacnv')
    c.remap(34,64,5,32,{'ABYSS':'NEBULA','ORBIT':'COBALT','BLUE':'PERIWINKLE'})
    c.remap(177,64,5,32,{'ABYSS':'NEBULA','ORBIT':'COBALT','BLUE':'PERIWINKLE'})
    # Far gallery and gate leaves.
    c.r(0,109,W,66,K['n'])
    for x in range(1,W,16):
        c.bar(x,121,50,'vnaanNacaav',True)
        c.bar(x,109,7,'acn',True)
        c.ink(x+5,124,'naacn ncoan vnnnv')
    c.bar(0,115,W,'apcaNv')
    c.frill(0,118,W,18,5,'caanv')
    for x in (193,):
        lamp(c,x,126,102)
    # Broken reflection in the lock well. Tightest ripples against the hull.
    rng = random.Random(101)
    for j in range(165,208):
        c.hl(0,j,W,K['aoaaannaanv'[(j-165)//4]])
        for i in range(12):
            x = rng.randrange(W)
            c.hl(x,j,rng.randrange(2,17),K[rng.choice('oobban' if j<187 else 'oaanv')])
    hull = Room()
    hull.a = [row[16:]+['VOID']*16 for row in c.a]
    dray(hull)
    for y in range(118,178):
        c.a[y][49:194] = hull.a[y][33:178]
    for i in range(108):
        a,b = rng.randrange(56,182),rng.randrange(173,194)
        keys = 'ooobac' if b<180 else 'nnaco'
        c.hl(a,b,rng.randrange(1,10),K[rng.choice(keys)])
    for x in (87,110,136,164,167):
        b = 174+x%9
        c.vl(x,167,b-167,K['b'])
        c.vl(x,170,3,K['s'])
        c.ink(x-4,b,'..s...s.. bbsbbssbb .bbbbbbo. ...oo....')
        c.hl(x-6,b+4,10,K['b'])
    glimmer(c,61,190,42,'o','b')
    c.bar(0,201,W,'vcaNaavnaav')
    c.frill(0,200,W,18,5,'pbaanv')
    deck(c,211,[(65,222),(138,230)])
    for x in (78,112):
        c.pad(x,210,27,7,3,'vca')
        for i in range(3,24,3):
            c.bar(x+i,212,3,'vn',True)
    pump(c)
    suits(c)
    # Deep reveal at the great gate. Leave the traffic colours alone.
    shadow = {'NIGHT':'NIGHT','ABYSS':'NIGHT','ORBIT':'ABYSS','COBALT':'NEBULA',
              'NEBULA':'NIGHT','PERIWINKLE':'COBALT'}
    c.remap_fn(lambda x,y: y<116 and (x<34 or x>=182 or y<=19 or y>=100)
               or y>=119 and (x<53 or x>172 or y>=195),shadow)
    c.remap(39,27,137,67,{'NIGHT':'VOID'})
    c.remap(0,180,W,58,{'NEBULA':'COBALT','COBALT':'PERIWINKLE'})
    glimmer(c,21,201,32,'o','p')
    for a in (63,97,143,154):
        c.hl(a,168+a%2,15,K['b'])
        c.hl(a+2,168+a%2,6,K['s'])
    glimmer(c,110,184,42,'o','s')
    c.ink(109,160,'..s..... ...bb... ...ss.. ..sbo.. ...b... ..b.... ...s... ..b.... ..bs...')
    c.ink(92,222,'..aca.. ..pccp. .pcappv .ccoppv .aocopv vcooppv vcooppv vccappv vpplppv .vvvnv.')
    c.ink(100,225,'...pppv. ..pcpcpv .pcccppv .acccppv vccpplpv .vvvvvv.')
    return c


def capsule(c,x,y,live):
    # Sealed pear, with a screw plug on the neck, glass docket and safety shoes.
    c.ink(x-10,y,'''
    ........vvvvv........ .......vpsppav....... .......vpcacav.......
    ......vpaannnav...... ......vopsssppv...... .....vopppcccccav.....
    ....vssbboccccaav.... ...vslsbboooccccav... ..vbslsbbooooccacav..
    ..vbsbbbooooccccacv.. .vbsbbboooooccccacav. .vbsbbooooccccaacpav.
    vpcaaaaaaaaaaaaaacppv vssllssssssppppppppav vccbbobboobbbbooocacv
    vavvaaaaaaaaaaaavvaav vpbpaancppppcanaccpcv vssbaacpllllpcaaccpav
    vpbpaacpclccpcaaccpav vpbbaacpllllpcaaccoav .vopcannnnnnnnaaccav.
    .vppppppppppppppppav. ..vcicccaaaaaacccav.. ...vannaannnaannav...
    ....vpcooobaacccv.... ......vccpppcav...... .......vvvvvvv.......''')
    if live:
        c.remap(x-8,y+5,16,17,{K[a]:K[b] for a,b in zip('obsclp','gLCfCL')})
        c.ink(x-4,y+14,'gggLLLggg faaannnaf fnwwwwwaf facgggLaf faLLgLLaf faLggLLaf fnaaaaaff')


def tube(c, x, top, bottom, r, bend, joints, cargo=None):
    # Hand-set runs of blown glass. Each hose bows out to clear its neighbour.
    def axis(b):
        return x+round(bend*math.sin((b-top)*math.pi/(bottom-top))**2)
    for b in range(top,bottom+1):
        a = axis(b)
        c.hl(a-r,b,r*2+1,K['n'])
        c.ink(a-r,b,'vacoa')
        c.frill(a-r,b+1,2*r,8,2,'caanv')
        c.ink(a+r-4,b,'acnav')
        if r>9:
            c.ink(a-r+5,b,'aN')
            c.ink(a+r-6,b,'Na')
            if b%21<3:
                c.hl(a-r+5,b,r*2-10,K['a'])
    if cargo is not None:
        capsule(c,axis(cargo+13),cargo,False)
    for b in range(top,bottom+1):
        a = axis(b)
        t = (b+(x*19)%35)%53
        if t<29:
            c.p(a-r+2,b,K['s' if t<5 and r>9 else 'b'])
        if t<11:
            c.p(a+r-2,b,K['o'])
        if t in (2,6,7) and r>9:
            c.hl(a-r+3,b,6 if t<6 else 3,K['p'])
    if r >= 10:
        for j in range(top+17,bottom-10,43):
            for i in range(8):
                a = axis(j+i)-r+4
                c.hl(a,j+i,8-i,K['o'])
                c.p(a+7-i,j+i,K['b' if i<4 else 'p'])
                if i<4:
                    c.hl(a+10-i,j+i,2,K['o'])
    for b in joints:
        a = axis(b)
        c.pad(a-r-2,b-4,2*r+5,10,4,'vcan')
        c.bar(a-r,b-2,2*r+1,'pcoan')
        c.ink(a-r,b-2,'pslpocv ocpcacv aaavacv nnnvncav')
        c.frill(a-r,b+1,2*r,8,2,'caanv')
        c.ink(a+r-4,b-2,'ppaac clacc ancna nnvna')


def slate(c):
    c.pad(142,117,59,65,8,'vacpn')
    c.frill(144,115,56,14,6,'vpcaanv')
    for i,(word,value) in enumerate(zip(['FUEL','RATIONS','PARTS','ORE','CROPS'],['18','08','60','13','06'])):
        y = 128+10*i
        c.hl(148,y+7,46,K['a'])
        c.word(149,y,word,'l')
        c.word(184,y,value,'L' if i==1 else 'h')
    c.bar(140,177,62,'vpcaanv')
    c.ink(151,175,'...iiiii .hwwwwww')
    c.ink(181,172,'..vaava. .vpicpcv .phihihv .ppppppv .vvvvvvv')


def bale(c, x, y):
    c.pad(x,y,31,18,5,'vaf')
    for j,k in enumerate('gfggffg'):
        a = x+2+j%3
        b = y+2+j*2
        c.hl(a,b,26,K[k])
        c.ink(a+1,b-1,'fggf...gfg..ggff....fggf .fgg...ff....gff..fgffg.')
    c.ink(x+9,y+3,'ffgLLggf. .ggffgggf ..ffggg.. .fgfgggg. .gggffff.')
    for i in (6,22):
        c.bar(x+i,y+1,16,'vicav',True)
        c.ink(x+i,y+6,'ihhii icaci vvvvn')
    c.ink(x+12,y+9,'nmmmmmv nhdhhhv nmmhimv nhhhhhv nvvvvvv')


def catch(c,x,y):
    c.disk(x+17,y+16,22,3,'v')
    c.pad(x,y,36,17,4,'vpcn')
    for a,b in [(x+17,y-7),(x+4,y-5),(x+12,y-1)]:
        c.ink(a,b,'''
        ..............s.. ....spplll...sb.. ..lswwssssp.sbo..
        .lwvsssbobssbo... ssmhsbbobbobbo... .ppooaoaac..bbp..
        ...aaaaaa....co..''')
    c.bar(x-1,y+3,38,'vpbacnaacaav')
    for a in (x+2,x+29):
        c.bar(a,y+3,13,'vpcan',True)
        c.ink(a+1,y+5,'hi ia')
    c.ink(x+13,y+6,'acpcccppca aaaaaaaaaa nnnnnnnnnn .nnnnnnnn. .aaccaaaa.')


def receiver(c):
    c.disk(97,215,32,6,'vn')
    c.pad(69,172,56,44,12,'vNocn')
    for a in (72,80,108,116):
        c.bar(a,182,28,'vcpcaav',True)
        c.ink(a,201,'accocav copspca vacpaan vnnnnnv')
    c.bar(72,208,51,'vpcanv')
    c.pad(85,184,24,20,5,'vpcav')
    c.ink(89,189,'aafgLLgggLgggfaa aaagfggfgffgffaa aaaaaaffaaaaana. nnnnnnnnnnnnnnnn')
    c.word(91,196,'03','l')
    c.ink(102,195,'nafffan afLLLfa afLCLfa afffffa nnnnnnn')
    for a in (76,108):
        c.bar(a,151,30,'vpcnav',True)
    c.disk(97,175,25,10,'vpcna')
    c.disk(97,174,21,6,'vfg')
    c.ell(97,173,17,4,K['f'])
    capsule(c,97,149,True)
    c.frill(73,174,48,12,5,'vgLLgfcnv')
    c.ink(79,164,'...s.. .b.... ..b... ...s..')
    c.ink(110,156,'...s.. ..b... .p.... ..s... ..b...')
    # Raised stop paddle and ratchet over the rim.
    c.path([(117,182),(124,168)],'v',4)
    c.path([(118,182),(125,168)],'p',2)
    c.pad(121,162,10,9,4,'vpcb')
    c.disk(118,182,5,5,'vcpn')


def tubes():
    c = Room()
    sea(c,131,(127,34),(114,55,.70),87)
    kelp(c,172,131,51,1,'vafg')
    c.bar(96,109,120,'vpcaaNv')
    c.frill(96,113,120,15,6,'coanv')
    c.r(0,122,W,92,K['n'])
    for a in range(3,W,17):
        c.bar(a,124,87,'vnaacNaavn',True)
    for x in (7,20,188,201):
        rib(c,x,0,212,4)
    c.r(0,0,96,136,K['v'])
    for x in (9,26,56,77):
        tube(c,x,-9,202,8,-3,[24+x%7,89,178])
    for x in (134,163,192):
        c.cord(x-62,-2,x,1,13+x%11,'vacnv')
    c.cord(107,52,198,9,52,'vaaNv')
    c.cord(108,59,194,23,44,'voavn')
    tube(c,32,-8,207,13,13,[12,66,118,179],80)
    tube(c,65,-7,158,9,-3,[31,97,150])
    tube(c,97,-5,139,16,-12,[29,76,111,137],40)
    # Rubber lips round the open nozzle.
    c.disk(97,142,22,6,'vpcan')
    c.disk(97,144,16,5,'vfgf')
    c.hl(90,146,14,K['L'])
    c.cord(10,11,61,12,43,'vanv')
    c.cord(11,19,61,21,37,'vcanv')
    lamp(c,168,91,11)
    wet(c,177,81,20)
    glimmer(c,117,100,43,'o','p')
    deck(c,210,[(54,226),(97,222),(171,229)])
    tube(c,15,89,224,10,6,[99,166,217])
    tube(c,48,147,220,13,7,[151,193,217])
    tube(c,136,96,211,11,-10,[102,147,196])
    for a,b,r in [(15,89,10),(48,147,13),(136,96,11)]:
        c.disk(a,b,r+1,6,'vpcna')
        c.hl(a-r+3,b-3,6,K['s'])
    slate(c)
    c.disk(165,214,41,4,'vn')
    c.pad(126,188,76,28,8,'vacN')
    for x in (130,156,177):
        c.pad(x,195,21,14,4,'vnca')
        c.ink(x+6,198,'vpppppppv viiiiiccv vvvvvvvvn')
    c.pad(120,184,85,12,6,'vpoa')
    c.frill(122,189,81,9,4,'caanv')
    # Punch, punched strips and the pad of damp packing slips.
    c.ink(143,176,'...hhhh.. .vpssspcv .vpcccaav ...hiva.. ...ivva.. ..vhiva.. .vhiiicv. vpppppppv vnnaaaaan vvvvvvvvv')
    c.ink(148,184,'hmhhmmhihhmmhhhi hhmihhihhhimmihh')
    c.ink(167,182,'...hmmmmmhmh. ..hmhhihhihi. .mmhhhhhhhhhi hhhhhhhhhhhhi .ippppppppppa')
    c.ink(158,179,'.vvv. hiiih hpcih hpcch hppih nnnnn')
    c.ink(155,187,'vhhhhhhhv hmiihhihh hhmhihmmm hmhiiihmm hmiihhmih hhmmmmmih .hmmhmhi. .ihimhhi. .ihhhihi. .iiiiihi. .vnvnvnv.')
    bale(c,10,200)
    bale(c,32,194)
    bale(c,21,179)
    catch(c,14,208)
    catch(c,171,211)
    receiver(c)
    return c


# Feet are in the central 180. Lanes and traffic are in the full painting.
VENUES = {
    'listening': (listening, [[61,227],[124,217],[22,221],[156,226],[98,233]],
                  [[1,'idle'],[-1,'idle'],[1,'idle'],[-1,'idle'],[-1,'idle']], []),
    'lock': (lock, [[115,232],[51,229]], [[-1,'idle'],[1,'idle']],
             [[38,95,115],[115,177,115]]),
    'tubes': (tubes, [[46,231],[128,228]], [[1,'idle'],[-1,'work']], []),
}


def write_rooms():
    for venue,(paint,feet,crowd,lanes) in VENUES.items():
        c = paint()
        c.r(0,240,W,24,'ORBIT')
        c.hl(0,240,W,'COBALT')
        name = 'undertow_'+venue
        c.save(OUT/(name+'.png'))
        notes = dict(feet=feet,crowd=crowd,lanes=lanes)
        if venue == 'lock':
            notes['windows'] = [WINDOW]
        (OUT/(name+'.json')).write_text(json.dumps(notes)+'\n')


def write_space():
    key = {'.': (0,0,0,0)}
    for line in (SPACE/'key.txt').read_text().splitlines():
        fields = line.partition('#')[0].split()
        if fields:
            letter, name = fields
            key[letter] = RGB[name]
    layers = []
    berths = []
    for suffix in ('','_front'):
        stem = 'port_undertow'+suffix
        rows = []
        for line in (SPACE/(stem+'.txt')).read_text().splitlines():
            if line.startswith('#'):
                if not suffix:
                    tag, *coords = line[1:].split()
                    if tag == 'bay':
                        bay = tuple(map(int,coords))
                    if tag == 'berth':
                        berths.append(tuple(map(int,coords)))
            else:
                rows.append(line)
        assert rows.pop(0)=='256 224' and len(rows)==224 and all(len(row)==256 for row in rows)
        image = [[key[k] for k in row] for row in rows]
        pix.write(OUT.parent/'space'/(stem+'.png'),image)
        layers.append(image)

    dray = pix.read(OUT.parent/'ships/dray/nav.png')
    views = []
    for occupied in (False,True):
        view = pix.blank(272,224,RGB['VOID'])
        pix.paste(view,layers[0],16,0)
        if occupied:
            for x,y in (bay,berths[1]):
                pix.paste(view,dray,x+16-len(dray[0])//2,y-len(dray)//2)
        pix.paste(view,layers[1],16,0)
        views.append(view)
    target = Path(ROOT)/'docs/art/undertow/docking.png'
    target.parent.mkdir(parents=True,exist_ok=True)
    pix.write(target,pix.scale(pix.hstack(views),4))


if __name__ == '__main__':
    write_rooms()
    write_space()

