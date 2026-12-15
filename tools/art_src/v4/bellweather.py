"""Bellweather, in the upper air. Bake the venues and export the two NAV grids."""
import json
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix
from v3.canvas import Canvas, RGB, ROOT
from v4.rooms import OUT, W
from v4.venues import TYPE

SPACE = Path(ROOT)/'tools/art_src/space'
DOC = Path(ROOT)/'docs/art/bellweather'
K = dict(zip('givashmpdrtbklqECOFGNTLYX', (
    'GRAPE INDIGO VIOLET AMETHYST STEEL HAZE MIST PALE '
    'DUNE SAND PARCHMENT BONE SOOT LILAC VOID '
    'EMBER COPPER ORANGE FLARE OXIDE ENAMEL SEAFOAM CELADON GLASS FROST').split()))


def stamp(c, x, y, rows):
    for j, row in enumerate(rows.split()):
        for i, ch in enumerate(row):
            if ch != '.':
                c.p(x+i, y+j, K[ch])


def text(c, x, y, word, col):
    for ch in word:
        for j, n in enumerate(TYPE[ch]):
            for i in range(3):
                if int(n) & (4 >> i):
                    c.p(x+i, y+j, K[col])
        x += 4


def band(c, x, y, w, cols, vertical=False):
    c.bands(x, y, w, [K[k] for k in cols], not vertical)


def line(c, col, *pts):
    for u,v in zip(pts, pts[1:]):
        c.line(*u, *v, K[col])


def shape(c, col, *pts):
    c.poly(pts, K[col])
    line(c, col, *pts, pts[0])


def spar(c, a, b, cols='pmssig'):
    x,y = a
    u,v = b
    steep = abs(u-x) < abs(v-y)
    for j,k in enumerate(cols):
        dx,dy = (j,0) if steep else (0,j)
        line(c, k, (x+dx,y+dy), (u+dx,v+dy))


def flag(c, x, y, w, lift, keys='brt'):
    # The lee end curls up, then doubles back on itself.
    a,b,d = keys
    u,v = x-w,y-lift
    h = max(3,w//4)
    shape(c, d, (x,y), (x-w//3,y+1), (x-w*2//3,v), (u,v+1),
          (u+w//3,v+2), (x-w//3,y+h), (x,y+h))
    shape(c, b, (x-2,y+1), (x-w//3,y+1), (u+3,v+1), (x-w//3,y+h-2))
    line(c, a, (x,y+h), (x-w//3,y+h), (u+w//3,v+2), (u,v+1))
    line(c, a, (x-2,y), (x-2,y+h-1))
    if w>=23:
        line(c,d,(x-w//3,y+1),(x-w//3+3,y+h-2))
        line(c,a,(x-7,y+1),(x-7,y+h-1))


def balloon(c, x, y, length):
    line(c, 'h', (x,y+9), (x+length//3,y+length))
    stamp(c,x-5,y,'''
    ....mm.... ..maahh... .paavvii.. mavviivii. mavviivii.
    .paviivii. .paviivi.. ..pavvi... ...pvi.... ....i.....
    .....h.... .....s.... .....mi... .....ii...''')


def district(c, x, y, w, height, dark=False):
    # Tiny suspended settlement. Split fins on the weather side.
    d,f,h = 'sah' if dark else 'ham'
    for dx,dy in ((0,0),(w//4,6)):
        u = x+dx
        v = y-dy
        t = (u+height//2,v-height)
        line(c,d,(u-5,v+6),t,(u+w*2//3,v+7))
        shape(c,f,t,(u,v-6),(u+w//2,v-height//3))
        shape(c,d,t,(u+w//3,v-height//2),(u+w//2,v-height//3))
        line(c,h,t,(u,v-6),(u+w//2,v-height//3))
        line(c,d,(u,v-6),(u+4,v+8))
    for j in (0,6):
        band(c,x-4+j,y+j,w-j,h+d+d+h)
        for i in range(1,w-j-4,5):
            c.hl(x+i+j,y+j+2,2,K[h])
    for i in (3,10,16):
        line(c,d,(x+i,y+10),(x+i+3,y+12+i%7))


def cloud(c, x, y, r, keys):
    # An anvil, scalloped along its sunward rim, with undercut shelves of rain.
    base,mid,lit,rim = keys
    for dx,dy,s in ((-8,5,6),(8,3,5),(4,-1,6),(-1,-3,7),(-6,-1,4),
                    (-10,2,3),(-2,3,5),(6,4,4),(11,6,3),(-5,6,4),(1,8,5)):
        a,b,t = x+dx*r//10,y+dy*r//10,s*r//10
        for du,dv,k in ((0,0,rim),(0,1,lit),(t//4,2+t//6,mid),(t//3,3+t//2,base)):
            c.ell(a+du,b+dv,t,t*.88,K[k])
    for dx,dy,l in ((-11,6,9),(-6,9,11),(3,7,7),(-8,12,13)):
        c.hl(x+dx*r//10,y+dy*r//10,l*r//10,K[mid])


def sunset(seed, sun, bolt, lift=4, traffic=False):
    c = Canvas(W,264,'GRAPE')
    rng = random.Random(seed)
    # Wind-sheared layers. Leave a clear night channel for Traffic under the
    # dark leading edge of the front. No other VOID is used in the venues.
    for j in range(219):
        for x in range(W):
            u = x-sun
            z = j-abs(u)*.07 + lift + 2*math.sin(x/25+seed)
            tone = 'g'
            for limit,k in ((22,'i'),(56,'v'),(92,'a'),(127,'l'),(143,'m'),(152,'p')):
                if z >= limit+(((x+j)%2)*2+(j%2)-1.5)*3:
                    tone = k
            if traffic and j < 65 + (80-x)*.04:
                tone = 'i' if j < 58 + (80-x)*.04 else 'v'
            if traffic and j < 52 + (80-x)*.04:
                tone = 'g'
            if traffic and j < 44 + (80-x)*.04:
                tone = 'q' if j > 8+abs(x-73)*.04 else 'g'
            c.p(x,j,K[tone])
    if traffic:
        for x,y,w,k in ((-4,47,128,'g'),(17,51,72,'i'),(65,45,74,'g'),(123,43,88,'g'),
                        (48,10,78,'g'),(53,12,52,'g'),(3,53,75,'v'),(126,47,63,'i')):
            shape(c,k,(x,y),(x+w//3,y-3),(x+w,y-5))
    # Long wisps and pinholes of light above the cloud tops.
    for _ in range(94):
        x,j = rng.randrange(W),rng.randrange(2,90)
        if j < 58:
            c.p(x,j,K[rng.choice('shaim')])
    for _ in range(45):
        x,j = rng.randrange(-60,W),rng.randrange(50 if traffic else 15,154)
        k = {'GRAPE':'i','INDIGO':'v','VIOLET':'a','AMETHYST':'l','LILAC':'p',
             'MIST':'p','PALE':'b'}.get(c.get(max(x,0),j),'i')
        n = rng.randrange(10,57)
        shape(c,k,(x,j),(x+n,j-4),(x+n//2,j-1))
        c.hl(x+n//3,j+2,n//3,K[k])
    for r,k in ((26,'l'),(21,'p'),(15,'b')):
        c.ell(sun,157,r,r,K[k])
    for j in (149,154,155,161,166):
        c.hl(sun-31+j%9,j,62-j%12,K['p' if j%2 else 'l'])
    for x in range(-15,250,22):
        cloud(c,x,178+rng.randrange(-4,5),rng.randrange(11,23),'hmpp')
    for x in range(-20,260,38):
        cloud(c,x,194+rng.randrange(-3,6),rng.randrange(17,30),'samp')
    x,y = bolt
    cloud(c,x,y,28,'vsmp')
    line(c,'a',(x-2,y-8),(x+4,y-3),(x,y+1),(x+4,y+12))
    line(c,'p',(x-2,y-9),(x+3,y-3),(x-1,y+1),(x+3,y+10))
    line(c,'m',(x+1,y-5),(x+6,y-6),(x+9,y-4))
    return c


def seam(a, b, t):
    return tuple(round(x+t*(y-x)) for x,y in zip(a,b))


def canvas(c, peak, left, right, keys='givahmp'):
    # Taut gores fan out from the head. The battens stand proud; the centre
    # of each panel hollows a little between them. A double hem takes the sun.
    shadow,deep,body,fold,welt,edge,light = keys
    def foot(t):
        a,b = seam(left,right,t)
        return a,b-round(10*math.sin(math.pi*t))
    for i in range(5):
        a,b = foot(i/5),foot((i+1)/5)
        tip = seam(peak,foot((i+.46)/5),.76)
        shape(c,deep,peak,a,b)
        shape(c,body,peak,a,tip,seam(a,b,.85))
        shape(c,fold,peak,a,seam(a,b,.20))
        shape(c,shadow,b,tip,seam(peak,b,.38))
        if abs(a[1]-peak[1]) > 32:
            for t in (.48,.51,.79):
                u,v=seam(peak,a,t),seam(peak,b,t)
                line(c,shadow if t!=.51 else welt,u,v)
            for j in range(7,17):
                x,y=seam(peak,a,j/20)
                c.hl(x+1,y,2,K[edge])
        line(c,welt,peak,a)
        line(c,light,a,b)
        for d in (2,4,5,10):
            line(c,edge if d==2 else shadow,(a[0],a[1]-d),(b[0],b[1]-d))
        for j in range(4,abs(b[0]-a[0])-1,4):
            u,v=seam(a,b,j/abs(b[0]-a[0]))
            c.hl(u,v-3,2,K[welt])
    line(c,light,left,peak,right)
    for x,y in (left,right,peak):
        stamp(c,x-2,y-2,'gmmig mpgsk .hsi. .zip. ..k..')


def deck(c, y, light):
    # Pierced stringer under the back edge, then anti-slip strips in perspective.
    for x in range(-9,220,16):
        spar(c,(x,y-9),(x+8,y-1),'si')
        spar(c,(x+8,y-1),(x+16,y-9),'hg')
    band(c,0,y-11,W,'pmig')
    for j in range(y,238):
        d=j-y
        for x in range(W):
            u=round(108+(x-108)*90/(90+d))
            lightness = abs(u-light+round(d*.6))
            cols = 'gihsisa' if lightness > 40 else 'ivahsah' if lightness > 19 else 'vamhmap'
            k = cols[d%7]
            if u%19 in (0,1):
                k = 'gm'[u%19]
            elif d%7 in (3,5) and u%19 in (3,5,7,9,11,13,15,17):
                k = 'i' if lightness>19 else 'h'
            c.p(x,j,K[k])
    for x in range(0,W,23):
        band(c,x,236,23,'hsig')
        stamp(c,x,236,'pmh .is kig ggg')
    band(c,0,240,W,'mg'+'i'*22)


def rail(c,y):
    for x in range(5,W,32):
        band(c,x,y,31,'mhig',True)
        stamp(c,x-2,y+26,'ghhhisg kpmhssg kiggiig')
    band(c,0,y,W,'phisg')
    band(c,0,y+14,W,'si')
    for x in range(6,W,16):
        stamp(c,x,y,'mmh ish igi ggg')


def cleat(c,x,y):
    c.ell(x+7,y+8,12,2,K['g'])
    stamp(c,x,y,'''
    pmhsg......pmhsg .hhisg....ghsisg ..ghsisssssiigg. ...giimmmhsiig..
    ...drttrrtrddg.. ..dtrrrtrrrrrdg. ...drttrrrdddg.. .gmhhsssiiiiggg.
    gpmmhshhhsmhsigg ggiggggggggggggg''')


def beacon(c,x,y):
    for r,k in ((7,'v'),(5,'a'),(3,'l')):
        c.ell(x,y,r,r*.8,K[k])
    stamp(c,x-3,y-3,'...m... ..mhm.. .ihphi. .mbbbm. .ippmi. .gmmig. .ghsig.')


def shadow(c,x,y,w):
    c.ell(x,y,w,3,K['i'])
    c.ell(x,y,w-3,2,K['g'])


def organ(c):
    # The wind chest is fed from a flared fabric throat above the treble end.
    shadow(c,106,213,48)
    for x in (70,132):
        spar(c,(x,158),(x,210),'gpmhssig')
        stamp(c,x-1,205,'gmmhhhssig gpmmhmsiig gssisssigg gggggggggg')
    spar(c,(119,164),(148,140),'gpshsiig')
    shape(c,'g',(132,147),(141,121),(171,92),(167,135),(145,151))
    shape(c,'v',(132,147),(141,122),(170,93),(155,132))
    shape(c,'a',(136,139),(142,122),(170,93),(149,125))
    shape(c,'i',(169,96),(155,132),(166,133))
    shape(c,'g',(169,99),(162,128),(166,130))
    line(c,'p',(136,147),(155,132),(170,94),(166,134),(143,151))
    for j in (0,6,10):
        line(c,'m',(141+j,124-j),(146+j,139-j),(150+j,146-j//2))
    for x,y,w in ((63,151,87),(67,163,77),(74,133,66)):
        band(c,x,y,w,'ghsiig')
    # Each pipe has a rolled lip, a dark cut-up, a windway and a tapered foot.
    for n,top in enumerate((136,127,116,107,99,90,108,119,128,137,144)):
        x=68+n*7
        bottom=166-abs(n-5)
        band(c,x,top,bottom-top,'gpmhsiig' if n%2 else 'gmhsviig',True)
        stamp(c,x,top,'..ghpmmg .pmhhisg phggggig mmmmhhsg ghsissig')
        for j in (top+8,bottom-15):
            stamp(c,x,j,'mphhssi hmssiii')
        stamp(c,x,bottom-12,'''
        gpmsvii gbmhhsi gpmhssi gggggig gkggggg gppmhsg gmhsiii
        .gmhsig .gphsig ..gmsi. ..gmsi. ..gpsi.''')
        c.vl(x+1,(top+bottom)//2-2,5,K['b'])
        c.vl(x+4,(top+bottom)//2,4,K['a'])
    for x in (65,144):
        spar(c,(x,138),(x,188),'tpig')
        stamp(c,x-1,133,'..t.. .bmt. pmhhg ghisg .gig.')
    band(c,63,165,88,'gpmhsigghsiig')
    for x in (68,75,82,89,96,103,110,117,124,131,138):
        stamp(c,x,167,'iihsiig gpmhsig gmsviig ishsiig .giiig. ..gig..')
    for j in range(4):
        band(c,69+j,178+5*j,76-j*2,'gsvig')
        for x in (75,126):
            stamp(c,x,179+j*5,'rttttrtrdd rrdrtrdrdd')
    for x in (69,134):
        band(c,x,176,32,'gmhssig',True)
    for x in (73,131):
        for y in (179,185,191):
            stamp(c,x,y,'ggggg gtmrg gbrdg .igd.')
    # Two manuals with worn ivory keys, music clips and stops.
    for j in (0,8):
        band(c,79-j//3,176+j,51+j//2,'ggtpphhg')
        for n in range(17+j//4):
            x=79-j//3+n*3
            c.vl(x,178+j,5,K['r'])
            c.hl(x+1,181+j,2,K['b'])
            if n%7 not in (2,6):
                stamp(c,x+2,177+j,'gg ig kg gg')
    band(c,65,192,81,'gthssig')
    band(c,67,199,77,'iiggssig')
    for x in range(83,129,5):
        stamp(c,x,200,'gmhs ghsi ghsi ggii .gss .pmh .hss .igg')
    for x in (69,133):
        stamp(c,x,195,'imhhig gpmmhg giggig ggiigg')
    spar(c,(103,102),(103,76),'pmig')
    beacon(c,104,77)
    flag(c,103,81,37,6)
    flag(c,103,91,23,5,'map')


def bench(c,x,y,w):
    shadow(c,x+w//2,y+13,w//2+4)
    for a in (x+4,x+w-9):
        spar(c,(a,y+4),(a-2,y+11),'mhig')
        spar(c,(a+1,y+3),(a+5,y+12),'hsig')
    band(c,x,y,w,'gtrdriig')
    band(c,x+1,y-1,w-2,'bttr')
    for a in (x+3,x+w-9):
        stamp(c,a,y,'hpmhg ghsig gmsig iggig ghhig')
    for a in (x+12,x+16,x+w-13):
        c.hl(a,y,3,K['r'])


def music(c):
    shadow(c,58,217,13)
    for x in (48,57,66):
        spar(c,(56,209),(x,217),'shg')
    band(c,56,190,22,'mhsig',True)
    stamp(c,54,203,'ghmmsig gmpmhig ggsiigg')
    shape(c,'g',(45,176),(68,174),(71,191),(47,193))
    shape(c,'t',(46,177),(57,178),(59,191),(49,190))
    shape(c,'b',(58,178),(67,175),(69,189),(59,191))
    for x,y in ((48,179),(60,178)):
        for j in (0,1,3,7,9):
            c.hl(x+j//6,y+j,7-j%2,K['r'])
        stamp(c,x+2,y+2,'...g. ...g. .ggg. gg..g .g.g.')
    band(c,47,191,25,'mhig')
    line(c,'b',(67,176),(74,170),(80,171))
    line(c,'t',(68,181),(75,174),(80,171))


def tea(c):
    bench(c,151,198,43)
    stamp(c,165,175,'''
    .......ghig...... ......gpmmig..... ....ggggggggg....
    ..gmpphhshhssig.. .gggggggggggggig. ..ipmmhhhhsisig..
    .iphhhssviisssig. gpmhshiiviiissiig gmhhsiiiiiiissiig
    gmhhsiiiivviihiig gpmmhhsshhhsihsig gghhssssssssiiggg
    gmhhhsvvviiissiig gmhhhsiiiiviisiig gpmhhsiiiiivihiig
    gmhhhsviivvvihiig gpmhhassaaahhmhig .imhhsssssisssig.
    ..giiigggggiiig.. .gmphhssshhshsig. .gaallpppllaaivg.
    .gviivvvvviivigg. .ggggggggggggggg.''')
    stamp(c,159,186,'..ptt... ...r.... ...ig... ghpmhhsg ghsiisig ggiggggg .h......')
    for x in (153,184):
        stamp(c,x,191,'gtttttg.. ggrrrgggg ipbbptghg gmtmtigrg ghtttiig. .gisig... .ggggg...')
    for x,y in ((169,174),(176,170),(161,190)):
        line(c,'p',(x,y),(x-6,y-3),(x-4,y-6),(x-11,y-9))
    stamp(c,177,200,'gtrtttg gttdrtg .gttttg .gttddg .gtttgg ..gggg.')


def swift(c,x,y):
    # The port mark, three tapering feathers.
    for j,w in ((0,29),(5,22),(10,12)):
        u=x+j//2
        shape(c,'a',(u-w,y+j+3),(u+8,y+j-4),(u+13,y+j-1))
        line(c,'m',(u-w,y+j+3),(u+13,y+j-1))


def bandstand():
    c=sunset(31,150,(36,163))
    district(c,7,142,45,47)
    district(c,178,171,32,35)
    balloon(c,53,93,59)
    balloon(c,162,58,68)
    c.skyscape = c.copy()
    rail(c,181)
    deck(c,216,151)
    for a,b in (((-5,154),(74,3)),((24,102),(218,25)),((197,211),(141,-5)),
                ((18,219),(78,3)),((76,5),(219,110)),((212,214),(193,35))):
        spar(c,a,b,'mi')
    canvas(c,(78,-11),(-35,118),(191,39))
    canvas(c,(-11,2),(-19,55),(138,12),'igivhat')
    # Woven-in stripes across the broadest gores of the high canopy.
    for y in range(78):
        for x in range(146):
            if c.get(x,y) != c.skyscape.get(x,y) and (x+2*y)%11==3:
                dye={'VIOLET':'INDIGO','AMETHYST':'VIOLET','INDIGO':'VIOLET'}
                c.p(x,y,dye.get(c.get(x,y)))
    swift(c,70,45)
    spar(c,(16,211),(27,80),'pmhsiig')
    spar(c,(190,39),(200,213),'bhssig')
    for x,y in ((24,91),(191,45),(17,192),(198,174)):
        stamp(c,x-2,y,'grttttrrdg .gdrttttrg .drttttrdg .gdrttrrrg')
    flag(c,190,52,44,1)
    flag(c,191,65,31,4,'mva')
    # Locker pegs, with the sleeves streaming downwind.
    spar(c,(2,117),(52,113),'gmhig')
    for x,y in ((22,118),(43,116)):
        stamp(c,x-2,y-4,'mhig mhig ggig .hig .gmg')
        shape(c,'g',(x,y),(x+6,y+8),(x+4,y+25),(x-6,y+21),(x-14,y+23),(x-6,y+6))
        shape(c,'s',(x,y),(x+5,y+7),(x+2,y+22),(x-5,y+15),(x-12,y+21))
        shape(c,'i',(x,y+2),(x-4,y+14),(x-19,y+12),(x-11,y+9))
        line(c,'m',(x+2,y+3),(x+4,y+7),(x+2,y+21),(x-3,y+19))
        line(c,'h',(x-17,y+12),(x-7,y+14),(x,y+9))
        stamp(c,x-4,y,'gmhhig gshmiig .gmhhig ..giig.')
        line(c,'h',(x-16,y+12),(x-6,y+10),(x-2,y+7))
        stamp(c,x-11,y+9,'hi. .mi ..h')
    organ(c)
    for x,y in ((77,149),(84,136),(91,129),(98,126),(105,116),(112,122),(119,133)):
        stamp(c,x-2,y,'pmhhsig hhsviig ggggggg')
    tea(c)
    # The pilot under the pot spills through the trivet.
    band(c,168,195,11,'valbbla')
    c.hl(167,201,13,K['a'])
    c.hl(170,202,6,K['l'])
    bench(c,21,200,32)
    bench(c,85,210,41)
    music(c)
    cleat(c,24,222)
    cleat(c,173,223)
    stamp(c,28,193,'...igg... ..gmgig.. .gpmmhig. gpmhsssig ggggggggg .ighsiig.')
    # The organist left a key on the seat.
    stamp(c,104,206,'..ggg.... .gpmtg... .gtigtptt .gtttggtg ..ggg..g.')
    spar(c,(3,151),(17,237),'ishg')
    spar(c,(209,236),(225,152),'hig')
    return c


def dray(c):
    """07 against the sun. A strip of white hull paint wraps under the bow."""
    shape(c,'g',(48,151),(35,121),(48,121),(82,145))
    shape(c,'C',(48,147),(37,122),(46,122),(76,145))
    line(c,'O',(36,122),(46,122),(57,130))
    shape(c,'t',(42,130),(52,130),(58,134),(45,134))
    band(c,86,116,21,'phig',True)
    flag(c,86,116,16,2,'bFC')
    stamp(c,85,113,'.gg. gFFg gbOg .gi.')
    band(c,95,124,20,'ghssiig')
    # The belt line falls away quickly over the stern, much more slowly
    # forward. Underbelly in purple shadow with a narrow sunlit return.
    for x in range(41,166):
        u,v=max(0,(78-x)/37),max(0,(x-112)/53)
        top=128+round(15*u*u+22*v**1.5)
        keel=172-round(12*u*u+19*v**2)
        for y in range(top,keel+1):
            col='gOCCCECCCCCCCEEEgig'[round(18*(y-top)/(keel-top))]
            if y in (154,155,156) and y<keel-1:
                col='ptm'[y-154]
            if x%21==7 and y<keel-4:
                col={'C':'E','O':'C','E':'g','p':'r'}.get(col,col)
            if y>=keel-3:
                col='bOCg'[keel-y]
            c.p(x,y,K[col])
    for x in (83,95,105):
        stamp(c,x,129,'tOOOCC.. OOCCC.EE ..CEEEC.')
    shape(c,'g',(104,136),(113,125),(130,125),(144,132),(158,146),(117,146))
    shape(c,'C',(106,136),(114,126),(129,126),(144,133),(155,144),(118,144))
    line(c,'O',(114,126),(129,126),(144,133),(155,144))
    band(c,110,132,32,'Ogg')
    for x,r in ((111,5),(121,6),(131,9)):
        shape(c,'g',(x,134),(x+9,134),(x+11+r,144),(x+r,144))
        shape(c,'Y',(x+1,134),(x+8,134),(x+8+r,142),(x+1+r,142))
        shape(c,'X',(x+1,134),(x+7,134),(x+6,137),(x+3+r,141))
        line(c,'p',(x+2,134),(x+6,134),(x+7,135))
        line(c,'a',(x+r+2,142),(x+r+6,142))
    line(c,'b',(116,145),(150,145),(160,148))
    band(c,91,140,22,'gOCE')
    for i,k in enumerate('gOCgsh'):
        c.chamfer(92+i,141+i,18-2*i,21-2*i,max(0,4-i),K[k])
    stamp(c,97,146,'gggggggg gXppXXYg gXXYYYYg gYYYYsYg gggggggg ........ ......tt ......CC')
    stamp(c,91,147,'phsg migg .... .... .... .... pmig msig')
    text(c,121,148,'07','g')
    for x in (86,110,132,143):
        stamp(c,x,153,'CEEC. pptm. trrm. hhrh. EECE. .gCE. ..EE.')
    for x in (92,101,112,124):
        stamp(c,x,163,'ECggggg gggigii giiiiva .vaaaap')
    # Finned bell, two enamel cowls and a pair of quick-release catches.
    band(c,32,141,56,'gOOCEggsssssssssssggECObg')
    for x in range(35,58,5):
        band(c,x,146,13,'mhsig',True)
        stamp(c,x,157,'amsig pbmhi')
    band(c,31,143,19,'gphsiig',True)
    band(c,32,150,53,'gCOCEg')
    for y in (124,157):
        for j,k in enumerate('gLTN'):
            c.chamfer(58+j,y+j,28-2*j,18-2*j,4-j,K[k])
        band(c,60,y+12,24,'TGGTp')
        band(c,59,y+4,10,'TLNG',True)
        for x in (65,69,73,77):
            band(c,x,y+5,6,'GgT',True)
        stamp(c,79,y+2,'pLLT LTTN TTNG .TNG .TNG .TNG .TNG .NNG .GGG')
        stamp(c,62,y+1,'ppLLLT..LT. LTTTTT..NNN')
        stamp(c,80,y+13,'NNNG. LTTT. bmpm. ppp..')
    for x in (43,57):
        stamp(c,x,149,'gphhsg gmsiig gphhsg gmsiig ggiggg')
    stamp(c,79,145,'OtOCCCCEE COOOCCEE. .CCCCEE..')
    stamp(c,146,148,'...COOOOOCC ..OObbbttOOC .COOttOOOCC. ..CCCCCCEE..')


def chair(c):
    spar(c,(122,59),(69,80),'hs')
    spar(c,(120,63),(69,82),'gi')
    stamp(c,66,77,'.ghhig. gmhhisg gmsghig ghhhisg .gigig. ..pg...')
    for x in (55,76):
        spar(c,(69,83),(x,104),'tg')
    band(c,54,103,24,'gmhsig')
    stamp(c,55,108,'gmhsg...........ghssig ggggg...........gggggg')
    line(c,'g',(58,103),(60,95),(72,95),(74,103))
    stamp(c,66,101,'..gggg.. .gtttrg. grrrrddg gttrtrdg grrrdrdg ggrrrrgg .gggggg.')
    line(c,'t',(60,99),(60,104),(62,110),(61,114),(55,112))


def winch(c):
    shadow(c,109,231,23)
    band(c,87,222,42,'gmhhssiiig')
    for x in (89,121):
        band(c,x,209,20,'gmhssig',True)
        stamp(c,x,224,'gmhmhsg gmpihig ghsssig')
    band(c,93,207,30,'gmptrrddrrttsg')
    for x in range(97,124,4):
        spar(c,(x,208),(x-3,217),'trd')
    for x in (90,119):
        band(c,x,205,18,'gpmhig',True)
    spar(c,(123,214),(134,205),'ghmig')
    stamp(c,131,204,'gttttrg grrrrdg ggggggg')
    stamp(c,101,224,'giiiggiig gphiggmig giigiiiig')
    line(c,'g',(27,202),(45,221),(62,227),(74,227),(95,214))
    line(c,'t',(27,201),(45,220),(62,226),(74,226),(95,213))


def mast():
    c=sunset(56,24,(64,201),lift=-14,traffic=True)
    district(c,92,126,38,40)
    district(c,-12,131,38,56,True)
    balloon(c,39,71,64)
    balloon(c,92,53,47)
    balloon(c,148,88,46)
    c.skyscape = c.copy()
    for a,b in (((89,120),(176,4)),((174,4),(225,177)),((173,4),(108,57)),
                ((177,5),(64,107)),((169,137),(226,36)),((6,206),(59,174))):
        spar(c,a,b,'hi')
    canvas(c,(229,24),(180,100),(254,168),'givahtb')
    for y,x in ((56,110),(94,145),(181,141)):
        spar(c,(x,y),(204,y-7),'phsig')
        spar(c,(x+4,y+4),(173,y+18),'mig')
        flag(c,x,y,28 if y!=56 else 43,4)
    chair(c)
    # Open windward mast. The ladder, stays and spreaders run through the collars.
    for y in range(0,212,15):
        spar(c,(172,y),(187,y+14),'sig')
        spar(c,(187,y),(172,y+14),'hig')
    for x in (168,185):
        band(c,x,0,218,'gmhsvig',True)
    for y in range(2,214,5):
        band(c,174,y,12,'mhg')
    for x in (174,183):
        band(c,x,0,218,'pig',True)
    for y in (5,48,88,128,157,193):
        band(c,164,y,31,'gmhsig')
        for x in (166,186):
            stamp(c,x,y,'pmhssig ghpmhig ghsiisg giggiig')
    for x,y in ((170,43),(170,83),(171,187)):
        beacon(c,x,y)
    flag(c,168,14,70,7)
    flag(c,168,31,41,-3,'pva')
    flag(c,167,112,39,4)
    # Bow bridles carry the ship. The keel hangs free above the rigger walk.
    spar(c,(111,133),(169,65),'mi')
    spar(c,(146,140),(170,107),'pg')
    spar(c,(122,166),(172,196),'pi')
    spar(c,(131,169),(172,191),'rg')
    dray(c)
    spar(c,(154,145),(170,136),'phsig')
    spar(c,(154,156),(170,163),'phsig')
    band(c,158,145,17,'gphsssig',True)
    band(c,156,148,37,'gphsiiig')
    stamp(c,155,146,'gphhsig gmmssig gssssig ghihhig gpiihig ghihhig gssssig gssmhig gpmhhig ggggggg')
    beacon(c,168,151)
    c.r(175,136,10,10,K['g'])
    text(c,176,138,'07','b')
    for x in range(0,216,18):
        band(c,x,187,11,'si',True)
        line(c,'i',(x,201),(x+9,208),(x+18,201))
    band(c,0,187,W,'hs')
    band(c,0,196,W,'phsisg')
    for x in (27,78,144,191):
        stamp(c,x,195,'gpmhsig ghmsiig ggggggg')
    deck(c,219,54)
    for x in (22,184):
        spar(c,(x,215),(x+4,191),'mhssig')
        cleat(c,x-3,216)
    # Winch brake light and its reflection on the pawl.
    winch(c)
    beacon(c,94,210)
    c.hl(94,220,6,K['a'])
    c.hl(95,221,3,K['m'])
    cleat(c,147,222)
    stamp(c,75,227,'...ghhig .gphhhig ghisigig gmhiiig. gghhig.. .ggg....')
    spar(c,(187,161),(213,237),'phsig')
    return c


def vane(c,x,y):
    band(c,x,y-13,50,'pmhig',True)
    beacon(c,x+2,y-10)
    shape(c,'g',(x-24,y-6),(x-13,y-2),(x-8,y+3),(x-13,y+8),(x-23,y+12),(x-17,y+3))
    shape(c,'v',(x-22,y-4),(x-12,y),(x-10,y+3),(x-13,y+6),(x-21,y+10),(x-15,y+3))
    line(c,'p',(x-21,y+10),(x-11,y+5),(x-9,y+3))
    spar(c,(x-17,y+1),(x+24,y+1),'gtbg')
    shape(c,'g',(x+14,y-4),(x+29,y+2),(x+14,y+9),(x+17,y+2))
    shape(c,'t',(x+16,y-2),(x+27,y+2),(x+16,y+7),(x+19,y+2))
    line(c,'b',(x+18,y+6),(x+27,y+2))
    stamp(c,x-2,y-1,'gmmhssig gpmhhssg ghhgghsg ghgmphsg gmhghhig gghhhigg .gggggg.')
    band(c,x-9,y+14,23,'mig')
    text(c,x-12,y+12,'W','b')
    text(c,x+14,y+12,'E','b')


def rates(c):
    for a,b in (((95,125),(135,86)),((138,125),(150,82))):
        spar(c,a,b,'tg')
    for i,k in enumerate('gmhsig'):
        c.chamfer(90+i,123+i,55-i*2,55-i*2,4-i if i<4 else 0,K[k])
    for x in (94,135):
        stamp(c,x,120,'gtttrg gtrrdg gtrtdg gdrrdg gtttdg grtrdg .gggg.')
        stamp(c,x,173,'gpmhig gshsig .gigg.')
    # The chalkboard shows relative prices in tally marks. Actual prices move.
    for j,word in enumerate(('FUEL','RATIONS','PARTS','ORE','CROPS')):
        y=130+j*9
        text(c,98,y,word,'b' if not j else 'm')
        c.hl(95,y+6,45,K['v' if j==0 else 'i'])
        for n in range((2,4,3,5,3)[j]):
            line(c,'t',(129+2*n,y+1),(128+2*n,y+4))
    band(c,89,176,57,'ghmsig')
    stamp(c,118,174,'..ppppp... mhhhhhhhhh')
    stamp(c,131,173,'..drttrrg. .dtttrdrg. .ggrrrggg.')


def gauge(c,x,y,needle):
    # Faceted barometer case, inset scale and marker pointer.
    for j,k in enumerate('gmhsigt'):
        c.chamfer(x+j,y+j,23-2*j,23-2*j,max(0,7-j),K[k])
    stamp(c,x+5,y+5,'''
    ...tbbtbbt... ..btbtbbtbb.. .brbbbbbbbrb. .bbbtbbbbtbb.
    rbbbbbbbbbbbr bbbbbbbbbbbbb tbbbbbbbbbbbt .bbbbbbbbbbb.
    .brbbbbbbbrb. ..bbbbbbbbb.. ...rtttttr...''')
    line(c,'g',(x+11,y+13),(x+needle,y+7))
    stamp(c,x+10,y+12,'ggg grg ggg')
    stamp(c,x+7,y+18,'gmmhssig ggpmhiig .giiigg.')
    band(c,x+2,y+22,20,'ghsig')


def rotor(c,x,y):
    band(c,x,y,22,'mig',True)
    for dx,dy in ((-8,-4),(7,-6),(1,9)):
        shape(c,'p',(x+1,y),(x+dx,y+dy),(x+dx-dy//2,y+dy+dx//2))
        line(c,'s',(x+1,y+1),(x+dx-dy//2,y+dy+dx//2))
    stamp(c,x-1,y-2,'gmhig gpmhg ghgsg .gig.')
    band(c,x-3,y+18,9,'phsig')


def jug(c,x,y,high):
    stamp(c,x,y,'''
    ....gtttg..... ....grrrg..... ....gpmhg.....
    ...gmhhsigggg. ..gpmhhssgpmig .gpmhsssig.gig
    gpmsiivviigghg gmhiivvvaisgig gphivvvaaiiggg
    gmhisvvaaisig. ghhsvvvvvssig. gmhsaviivsiig.
    gmhhsvviissig. gphhhssssshig. .ghhhshhhhisg.
    .gpmhhmmhhiig. ..gggggggggg..''')
    for i in range(high):
        c.hl(x+3,y+13-i,7,K['apsva'[i%5]])
        c.p(x+3,y+13-i,K['p'])
    stamp(c,x+4,y+9,'gttttg gtggtg .gttg.')


def crate(c,x,y,w,h):
    shadow(c,x+w//2,y+h,w//2+2)
    band(c,x,y,w,'gtrd'+('rrdr'*6)[:h-7]+'rdg')
    for a in (x+2,x+w-7):
        band(c,a,y,h,'ghsig',True)
        stamp(c,a,y+2,'gmhig gphig gghig')
    for a,b in ((x,x+w-1),(x+w-1,x)):
        spar(c,(a,y),(b,y+h-2),'gt')
    stamp(c,x+w//2-3,y+h//2-1,'gtttrrg grdrtrg .grtrg. ..ggg..')


def stall(c,x,y,w):
    shadow(c,x+w//2,y+29,w//2+6)
    for i in range(2):
        band(c,x+3,y+5+10*i,w-6,'gsviiivvig')
        for a in range(x+7,x+w-17,16):
            stamp(c,a,y+7+i*10,'hssiiisiisiig .ggggggggggg. ..hmhhmhhig.. ...giiiiig...')
    for a in (x+3,x+w-9):
        band(c,a,y,30,'gmhsig',True)
        stamp(c,a-1,y+24,'gpmhhssg ghmhssig gggggggg')
    band(c,x,y,w,'gmhmsig')
    for a in range(x+3,x+w-6,21):
        stamp(c,a,y,'gpmhhsg ghiiihg ghpmhsg gisssig giiggig')


def market():
    c=sunset(84,76,(75,165),lift=22)
    district(c,86,113,49,44)
    district(c,176,153,36,57)
    balloon(c,65,56,61)
    balloon(c,84,27,58)
    c.skyscape = c.copy()
    rail(c,184)
    deck(c,216,76)
    # The open slot between the stalls frames the sunset.
    for a,b in (((-3,125),(141,-6)),((0,41),(60,217)),((119,215),(170,-4)),
                ((66,109),(15,206)),((164,22),(214,181)),((0,3),(105,126))):
        spar(c,a,b,'hi')
    spar(c,(141,216),(163,15),'pmhssig')
    flag(c,163,16,60,8)
    flag(c,161,35,38,1,'mva')
    canvas(c,(160,41),(87,112),(249,87),'gshtmpb')
    canvas(c,(235,15),(134,100),(248,151))
    spar(c,(86,110),(226,80),'pmhig')
    for x in (89,105,124,151,175,205):
        y=110-round((x-86)*30/140)
        shape(c,'g',(x,y+3),(x+12,y),(x-6,y+15))
        shape(c,'t' if x in (89,151,205) else 'v',(x,y+4),(x+10,y+1),(x-4,y+13))
        line(c,'p',(x-4,y+13),(x+10,y+1))
    spar(c,(194,89),(198,209),'phssig')
    spar(c,(27,68),(31,215),'pmhssig')
    vane(c,27,46)
    flag(c,27,72,30,8)
    canvas(c,(31,77),(-25,114),(84,145),'givatpb')
    spar(c,(-5,118),(84,145),'phsig')
    flag(c,83,145,23,1)
    rates(c)
    stall(c,16,188,66)
    # Dark felt under the instruments keeps the vanes legible against cloud.
    shape(c,'i',(39,163),(74,155),(81,188),(39,188))
    line(c,'a',(39,164),(74,156),(80,187))
    rotor(c,55,166)
    gauge(c,24,162,7)
    rotor(c,71,169)
    stamp(c,23,198,'gtbbbbttg gtrrttrtg .tbbttrtg .trtttbrg .grtttrg. ..gtttg.. ..gggg...')
    stall(c,94,190,104)
    for x,y,n in ((150,154,8),(169,154,6),(163,171,8),(179,173,4),
                  (134,174,5),(149,175,7)):
        if y==154 and x==150:
            band(c,148,169,45,'pmsig')
            spar(c,(185,174),(195,182),'mig')
        jug(c,x,y,n)
    beacon(c,157,141)
    spar(c,(156,100),(156,135),'ig')
    stamp(c,106,185,'..gggggggg... .gptttttttgg. gtbrrrttrtrrg gtttttttttrrg ggggggggggggg')
    for n in range(3):
        stamp(c,112+n*5,181-n,'..hi. .gpmg gphhg ghssg .gig.')
    crate(c,148,202,31,21)
    crate(c,166,212,31,17)
    crate(c,23,211,29,19)
    gauge(c,41,199,15)
    cleat(c,87,222)
    spar(c,(198,150),(212,238),'pmhig')
    spar(c,(16,213),(-10,131),'hsig')
    return c


# Feet use the 180 px frame. Lanes and the window use painting coordinates.
VENUES = {
    'bandstand': (bandstand, [[117,230],[26,222],[57,228],[141,222]],
                  [[-1,'idle'],[1,'idle'],[1,'work'],[-1,'idle']], []),
    'mast': (mast, [[49,232],[124,231]], [[1,'idle'],[-1,'work']],
             [[34,90,195],[98,159,195]]),
    'market': (market, [[101,230],[53,226]], [[-1,'idle'],[1,'idle']], []),
}
WINDOWS = [dict(rect=[0,8,216,40], sky=['VOID'])]


def export_space():
    key = {}
    for row in (SPACE/'key.txt').read_text().splitlines():
        words = row.partition('#')[0].split()
        if words:
            key[words[0]]=RGB[words[1]]
    key['.']=(0,0,0,0)
    layers=[]
    for name in ('port_bellweather','port_bellweather_front'):
        lines=(SPACE/(name+'.txt')).read_text().splitlines()
        rows=[s.strip() for s in lines if s.strip() and not s.startswith('#')]
        assert rows[0]=='256 224' and len(rows)==225 and all(len(s)==256 for s in rows[1:])
        img=[[key[t] for t in row] for row in rows[1:]]
        pix.write(OUT.parent/'space'/(name+'.png'),img)
        layers.append(img)
        if len(layers)==1:
            docks=[tuple(map(int,s.split()[2:])) for s in lines if s.startswith(('# bay ','# berth '))]
    dray=pix.read(OUT.parent/'ships/dray/nav.png')
    views=[]
    for occupied in (False,True):
        view=pix.blank(272,224,RGB['VOID'])
        pix.paste(view,layers[0],16,0)
        if occupied:
            for x,y in (docks[0],docks[2]):
                pix.paste(view,dray,16+x-len(dray[0])//2,y-len(dray)//2)
        pix.paste(view,layers[1],16,0)
        views.append(view)
    DOC.mkdir(parents=True,exist_ok=True)
    pix.write(DOC/'docking.png',pix.scale(pix.hstack(views),4))


def write_rooms():
    for name,(paint,feet,crowd,lanes) in VENUES.items():
        base=OUT/('bellweather_'+name)
        c=paint()
        c.save(base.with_suffix('.png'))
        meta=dict(feet=feet,crowd=crowd,lanes=lanes)
        if paint==mast:
            meta['windows']=WINDOWS
        base.with_suffix('.json').write_text(json.dumps(meta)+'\n')


if __name__=='__main__':
    write_rooms()
    export_space()

