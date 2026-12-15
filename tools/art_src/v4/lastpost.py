"""Last Post, permanently at anchor. Bake with python3 tools/art_src/v4/lastpost.py."""
import json
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix
from v3.canvas import Canvas, ROOT, RGB
from v4.rooms import OUT, W
from v4.venues import TYPE

SRC = Path(ROOT)/'tools/art_src'
DOC = Path(ROOT)/'docs/art/lastpost'
K = dict(zip('vndlgkiHeobtcsparwRPhBfFLQJAm', (
    'VOID NIGHT DUSK SLATE GUNMETAL SOOT IRON PEWTER '
    'ESPRESSO COCOA BRONZE TAWNY CHESTNUT SIENNA PEACH APRICOT '
    'CRIMSON WINE RED ROSE SABLE BONE FROST ICE LIME CHARTREUSE FERN ACID MIST').split()))


class Liner(Canvas):
    def fill(self, x, y, w, h, key):
        self.r(x, y, w, h, K[key])

    def hbar(self, x, y, w, keys):
        self.bands(x, y, w, [K[k] for k in keys])

    def post(self, x, y, h, keys):
        self.bands(x, y, h, [K[k] for k in keys], False)

    def put(self, x, y, rows):
        for j, row in enumerate(rows.split()):
            for i, k in enumerate(row):
                if k != '.':
                    self.p(x+i, y+j, K[k])

    def text(self, x, y, text, key, scale=1):
        for ch in text:
            for j, row in enumerate(TYPE[ch]):
                for i in range(3):
                    if int(row) & (4 >> i):
                        self.fill(x+scale*i, y+scale*j, scale, scale, key)
            x += 4*scale

    def panel(self, x, y, w, h, keys='hetbs'):
        # Edge, return, face, bevel, polish
        edge, low, face, high, shine = keys
        self.fill(x, y, w, h, edge)
        self.fill(x+1, y+1, w-2, h-2, low)
        self.fill(x+1, y+1, w-3, h-3, high)
        self.fill(x+2, y+2, w-4, h-4, face)
        self.fill(x+1, y+1, max(1, w//4), 1, shine)

    def wash(self, x, y, rx, ry, table):
        self.ell(x, y, rx, ry, lambda i, j, k: table.get(k))


def glaze(source, dest):
    return {K[a]: K[b] for a, b in zip(source, dest)}


GLOW = glaze('heobtcspwrRkgid', 'eobspsparRPgio')
DIM = glaze('eobtcspawrRP', 'heobecstewrR')


def shade(c, x, y, w, h=3):
    c.wash(x+3, y, w, h, DIM)
    c.wash(x, y, w*.78, h*.6, DIM)


def side_light(c, top, bottom, pitch, offset, slant):
    # At grazing incidence, the raised jambs catch the light before the flat wall.
    # Keep the dark directions of wood grain even in the strongest reflection.
    warm = glaze('obtcsp', 'bstspa')
    shade_side = glaze('obtcspa', 'eobocst')
    for y in range(top,bottom):
        for x in range(W):
            phase = (x-offset-(y-top)*slant)%pitch
            table = shade_side if phase < pitch*.23 else warm if phase > pitch*.63 else None
            if table:
                c.p(x,y,table.get(c.get(x,y)))


def dust(c, x, y, w, h, n):
    rng = random.Random(w*21+x)
    for _ in range(n):
        i, j = rng.randrange(x,x+w), rng.randrange(y,y+h)
        c.p(i, j, K[rng.choice('tppaaB')])


def cornice(c, y):
    c.hbar(0, y, W, 'hbtsoecssssssscobtscoeh')
    for x in range(2, W, 18):
        c.panel(x, y+6, 16, 7, 'costp')
        c.put(x+5, y+6, 'sstss sptps stots .tct. ..t..')
    for x in range(0, W, 6):
        c.post(x, y+15, 3, 'tbo')
    c.hbar(0, y+18, W, 'atbce')


def starfield(c, bottom):
    c.fill(0, 0, W, bottom, 'v')
    rng = random.Random(143)
    for _ in range(bottom*2):
        c.p(rng.randrange(W), rng.randrange(bottom), K[rng.choice('ddlliiHtm')])


def wishbone(c, x, y):
    # Split ion wake, with a broken string of ice between the tails.
    for i in range(43, 0, -1):
        for offset in (-.56, .18):
            j = y+round(offset*i)
            c.hbar(x+i, j-1, 1, 'JAJ' if i > 23 else 'JALJ' if i > 11 else 'ALQL')
            if i < 32 and i not in (12, 20, 23):
                c.put(x+i, j, 'Q' if i < 8 else 'L')
    for dx, dy in ((8,-1),(13,-3),(18,0),(23,-5),(26,-2),(35,-9),(36,-1)):
        c.put(x+dx, y+dy, 'Ff .l' if dx%2 else 'f')
    c.put(x-3, y-3, '...A... ..JLQ.. .LQBFQ. AQBBFQL .LFBQQ. ..AQA.. ...J...')


def balconies(c, y, levels, sky=True):
    """Rows on the facing wing. Seen end-on in the distance at the right."""
    for x in range(W):
        depth = (240-x)/240
        pitch = int(6+depth*10)
        top = y+int(depth*17)
        phase = int(29*(1-depth)+19*(1-depth)**2)
        for level in range(levels):
            j = top+level*pitch
            c.hbar(x,j,1,'itgo' if not sky else 'Higk')
            c.fill(x,j+4,1,pitch-4,'g' if level == 0 else 'e')
            slot = (x+phase)%8
            if slot in (1,2,3):
                c.fill(x,j+3,1,pitch-4,'n')
                if (x+phase)//8%5 in (0,2,3) and slot != 3:
                    c.fill(x,j+4,1,max(1,pitch-8),'p' if slot == 1 else 'b')
            if slot == 5:
                c.fill(x,j+2,1,pitch-3,'i')
            c.put(x,j+pitch-4,'H' if sky else 't')
            if slot%4 == 0:
                c.fill(x,j+pitch-3,1,3,'i')
        c.hbar(x,top+levels*pitch,1,'ptbose')


def windows(c, top, sill, pitch, offset):
    """The saloon's French windows, with inset glass, fluted jambs and deep capitals."""
    for x in range(offset, W, pitch):
        c.hbar(x, top, pitch, 'heobtso')
        c.post(x-6, top+4, sill-top, 'etapbotsbsapae')
        c.post(x-3, top+10, sill-top-17, 'cbptscob')
        c.hbar(x-7, top+5, 16, 'atboetb')
        c.hbar(x-7, sill-8, 16, 'ptbsoetb')
        c.post(x+7, top+7, sill-top-6, 'ec')
        c.post(x+pitch-8, top+7, sill-top-6, 'pa')
        c.hbar(x+7,top+20,pitch-14,'oet')
        c.post(x+pitch//2,top+7,13,'bt')
        c.post(x-4, sill-27, 19, 'tpspcsoob')
        dust(c, x+3, sill-45, pitch-3, 42, 11)
    c.hbar(0,sill,W,'aaptsoeb')


def parquet(c, top, pitch, offset):
    """Basket-weave oak under the long reflections. Vary the seams with depth."""
    rng = random.Random(505)
    y, row = top, 0
    while y < 240:
        h = 6+row*2
        w = h+9
        for dx in range(-10, 10):
            start = 106+dx*w
            odd = (dx+row)%2
            for j in range(h):
                i = start+round(dx*2*j/h)
                for u in range(w+1):
                    x = i+u
                    phase = (x-offset-(y+j-top)*.36) % pitch
                    d = min(phase,pitch-phase)
                    light = 0 if d < 5 else 1 if d < 9 else 2 if d < 12 else 3
                    if j in (1,h-2) and d > 10:
                        light += 1
                    if j == h-1 or u == w-1:
                        light -= 2
                    elif (int((u if odd else j)*3/(w if odd else h))%2):
                        light -= 1
                    if (odd and u%7 == 0 or not odd and j%4 == 1) and rng.randrange(6) == 0:
                        light += 1
                    c.p(x,y+j,K['heobstpa'[max(0, min(7,light+3))]])
        y += h
        row += 1
    for _ in range(60):
        x, y = rng.randrange(W), rng.randrange(top,240)
        if c.get(x,y) in ('PEACH','APRICOT'):
            c.hbar(x,y,rng.randrange(2,7),'a')


def carpet(c, y, centre, width):
    for j in range(y,240):
        r = width//2+(j-y)//3
        c.hbar(centre-r,j,2*r,'w')
        c.hbar(centre-r+5,j,2*r-10,'r')
        for x in [centre-r, centre+r-5]:
            c.post(x,j,1,'etwrP' if j%6 == 0 else 'ebwRw')
        if j%4 == 1:
            c.hbar(centre+(j%7)-6,j,5,'R')
            c.hbar(centre-12,j,4,'w')


def rope(c, left, right, bottom, spans=2):
    pitch = (right-left)//spans
    for i in range(spans):
        for j in range(pitch+1):
            t = j/pitch
            c.hbar(left+i*pitch+j,bottom-14+round(15*t*(1-t)),1,'Rrwe')
    for i in range(spans+1):
        x = left+i*pitch
        shade(c,x,bottom,6,2)
        c.post(x-1,bottom-14,13,'ate')
        c.put(x-2,bottom-18,'.at.. aBpte .pbo. .tbo.')
        c.put(x-4,bottom-3,'...pbo... .atttbbe. ptbbbooeh eeehhhhhh')


def lamp(c, x, y):
    # Silk shade, scallop-free box pleats. Spill under the hem.
    c.wash(x, y-3, 14, 12, GLOW)
    c.wash(x, y-4, 8, 7, GLOW)
    c.fill(x-6,y-15,13,8,'e')
    c.put(x-6,y-16,'''
......a...... ..wprRRRrrw.. ..RPRRrRrrw.. .wPRRRrRrrrw.
.RPraRrRrRrw. rPRpapRpRRrrw RppaaaappRRrw aaaaBBBaapppt
ewt..aBa..pwe ....eatbe.... ....eptbe.... ....eptbe....
.....pbo..... ....pttbo.... ...atbtbbe... ..tbbooeeeh..''')


def cart(c, x, y, w, h):
    for i in (x+3,x+w-6):
        c.put(i-2,y-6,'..bo.. .hggkh hHikgh hikkkh .hkkh.')
        c.post(i,y-h,h-5,'etbo')
    c.hbar(x-1,y-9,w+2,'aptboe')
    c.post(x-1,y-h-5,h-2,'etbe')
    c.hbar(x-5,y-h-6,8,'pte')
    c.hbar(x+1,y-h,w-3,'tb')


def table(c, x, y):
    shade(c,x,y,17)
    c.post(x-2,y-19,17,'etbboe')
    c.hbar(x-7,y-3,15,'tboe')
    c.hbar(x-15,y-22,31,'taapbtobe')
    for i in (-12,-2,8):
        c.post(x+i,y-18,4,'ptb')
    lamp(c,x,y-22)
    c.hbar(x-13,y-17,27,'bce')
    c.put(x+7,y-27,'..t... .aaaap .paapa .pttt. eebbb.')


def ballroom():
    c = Liner(W,264)
    starfield(c,150)
    for y, key in ((80,'n'),(93,'d'),(100,'l'),(106,'i'),(110,'H'),(113,'p'),(118,'a')):
        c.fill(0,y,W,152-y,key)
    balconies(c,100,3)
    wishbone(c,126,77)
    windows(c,29,145,40,-12)
    cornice(c,7)
    c.hbar(0,0,W,'eoccsss')
    for x in range(-12, W, 20):
        c.panel(x,153,20,15,'octsp')
    c.hbar(0,164,W,'ptbce')
    parquet(c,169,40,-12)
    side_light(c,30,167,40,-12,.12)
    for x in range(8,W,40):
        c.wash(x+10,155,15,12,GLOW)
    for x in (38,178):
        c.wash(x,152,15,13,DIM)
    for x, side in ((0,1),(215,-1)):
        curtain(c,x,side)
    c.wash(108,28,51,37,DIM)
    chandelier(c)
    clock(c,108,84)
    orchestra(c)
    for x in (37,179):
        table(c,x,191)
    rope(c,58,158,186,3)
    chair(c,23,221)
    drinks(c,169,227)
    return c


def curtain(c, x, side):
    for y in range(168):
        w = int(16+11*(abs(y-106)/80)**1.5)
        for j in range(w):
            fold = int(j*18/w)
            key = ('eewwwrwwerrrwrReww' if y < 48 else 'ewwwrrrwerRrrRrwrR')[fold]
            if 102 <= y <= 107:
                key = 'tboapt'[y-102]
            c.p(x+j*side, y, K[key])
    c.put(x+side*15-2,105,'ptpo .to. .bo. .to. .to. ppto ttbo tbbo')


def chandelier(c):
    c.wash(108,42,31,23,GLOW)
    for x in (89,107,125):
        c.post(x,0,23,'ota')
    for i in range(-7,8):
        x = 108+5*i
        y = 19 if abs(i)>4 else 27 if abs(i)>1 else 36
        h = 10+((8-abs(i))%3)*5
        c.post(x-1,18,y+h-18,'epat')
        c.post(x-1,y+1,h,'tBap' if i%2 else 'pBBt')
        c.put(x-1,y+h-4,'apB pBa aBp .a. .B.')
    for x,y,w in ((68,15,81),(82,25,53),(96,34,25)):
        c.hbar(x,y,w,'otatbo')
        for i in range(x+2,x+w-2,5):
            c.put(i,y,'pB ap ot tb')
    for x,y in ((79,28),(118,42),(98,33)):
        c.put(x,y,'..a.. ..B.. aBBBa ..B.. ..a..')


def clock(c, x, y):
    c.panel(x-12,y-13,25,27,'heotb')
    c.panel(x-10,y-10,21,21,'ocapt')
    for dx in (-5,0,5):
        for d in (-8,8):
            c.put(x+dx,y+d,'o')
            c.put(x+d,y+dx,'o')
    c.line(x,y,x-4,y-2,K['h'],2)
    c.line(x,y,x+5,y-6,K['h'])
    c.line(x,y,x+1,y+6,K['r'])
    c.put(x-1,y-1,'otp tbe .e.')
    c.hbar(x-14,y-14,29,'atbe')
    c.hbar(x-13,y+11,27,'tboe')


def orchestra(c):
    # Three risers. Low fan of resonators on the pianola's wind chest.
    shade(c,108,178,52,7)
    for i in range(3):
        x, y = 65-i*3,160+i*6
        c.hbar(x,y,216-2*x,'pRrwco')
        for j in range(x+3,210-x,9):
            c.put(j,y+3,'wwr oco bto')
    c.wash(106,128,30,24,DIM)
    for i in range(-5,6):
        x, y = 106+i*4,104+abs(i)*4
        c.post(x,y,35-abs(i)*4,'hatb')
        c.put(x,y,'eaap hboo .ptb .ptb .ptb heoo .tbp')
        c.put(x,y+13,'hboe hhto hpto')
    c.hbar(84,127,47,'epbobh')
    # A piano roll on two axles, cut paper feeds into the tracker.
    c.panel(87,130,42,34,'hocsp')
    c.panel(90,132,36,14,'ehoct')
    for x in (90,119):
        c.post(x,133,12,'opatbo')
        c.put(x,136,'bobtbo oetabe obatte oobeoe')
    c.hbar(97,131,22,'htBtbh')
    c.fill(99,136,18,9,'a')
    for x,y in ((100,140),(102,138),(105,142),(106,137),(109,140),(110,141),(114,138)):
        c.fill(x,y,2,1,'e')
    c.hbar(96,144,24,'atoh')
    c.hbar(88,147,40,'tpheBBBatoh')
    for i in range(18):
        c.post(90+i*2,149,3 if i%7 in (0,1,3,4,5) else 1,'h')
        c.put(90+i*2,153,'t')
    for x in (88,123):
        c.post(x,155,9,'hatbo')
    c.hbar(104,161,9,'h')
    c.put(104,162,'tobeatobt aoo.ato..')
    for i in range(17):
        if i%7 not in (2,6):
            c.post(92+i*2,150,2,'h')
    c.panel(94,157,28,5,'hecbt')
    for i in range(4):
        c.put(98+i*6,158,'ato boe')
    # Snare on a pair of feet, with two articulated beaters and a red bellows.
    c.post(73,129,34,'htbo')
    c.hbar(66,133,19,'aapto')
    c.put(72,131,'.pae. apbbe .eee.')
    for i in range(7):
        c.post(78+i*2,137+i//2,15-i//2,'Rw' if i < 6 else 'ph')
    c.hbar(75,151,18,'tebo')
    for x in (67,80):
        c.post(x,157,8,'hot')
    c.put(64,146,'''
..eetaaaaaaaaate.. .taBBBBBBBBBaaaao. etptaataaaaataapoe
hbttpaaaaaaptttboh hpaptttttttptptboh htwrtrrrrrrtwrtboh
htwrtrrrrrrtwrtboh htwrtrrrrrrtwrtboh htwrtrrrrrrtwrtboh
htwrtrrrrrrtwrtboh htwrtrrrrrrtwrtboh hbeobowwwwwtbeobeh
eptptttttttptpttoe .boobbbbbbbbooboe. ..eeeeeeeeeeeeee..''')
    for x, u, v in ((65,72,144),(87,77,143)):
        c.line(x,138,u,v,K['h'],2)
        c.line(x,138,u,v,K['p'])
        c.put(x-1,136,'ote tbo eoe')
        c.put(u-1,v-1,'aa. Bap .po')
    c.wash(139,143,15,22,DIM)
    c.wash(139,143,11,18,DIM)
    # Violin on a yoke. The bow runs out to a pinned eccentric crank.
    c.fill(130,139,16,20,'h')
    c.post(138,126,37,'hobbe')
    c.hbar(133,161,15,'tatbo')
    c.post(149,141,21,'hti')
    c.hbar(137,147,16,'ptoe')
    c.put(131,122,'''
......otb.... .....eaabe... ....theoe....
......pto.... .....heoet... ......ato.... ......ato....
......ato.... ......ato.... ......ato.... ......ato....
...htpatapce.. ..etpsptsssoe. ..bpstbtbcsco. ..bascbtbcscp.
..epsebtbecse. ...esobtbose.. ...opsbtbsse.. ..bpstbtbtsoe.
.etpccbtbccsoe .bpseeptbeecso htpsobpttoccso htpsbbptbbccoe
htpstppatsscce ebpstboeotssce .bpptboeotsco. ..ebsbobbsce..
....eeoeee....''')
    c.line(126,148,153,136,K['h'],2)
    c.line(126,148,153,136,K['B'])
    c.put(148,134,'.bbto aptbo obeeo .obe. .btbo ..tbo ...bo ...bo ...to ..pte .apbo .boee')


def chair(c, x, y):
    shade(c,x+8,y,15)
    c.panel(x,y-32,17,25,'ecstp')
    c.panel(x+2,y-29,13,17,'owrRP')
    for i in (x+1,x+16):
        c.post(i,y-13,13,'etoe')
    c.hbar(x,y-14,21,'ptRRrwwebo')
    c.put(x+6,y-18,'...r.r... ...rrr... ..ppapaa. ..aBBBBB. .aBoobBa. .aBBBBBa. atBoobbB. BBBBBBBa. .paaaap..')


def drinks(c, x, y):
    shade(c,x+16,y,22)
    cart(c,x,y,34,27)
    c.fill(x+3,y-23,28,14,'e')
    for i in range(3):
        c.put(x+7+7*i,y-20,'..pt. .bts. etsb. etsoe etppe ebsoe eeoee')
    c.hbar(x-1,y-28,36,'aaptbtoe')
    for i in (3,11,19):
        c.put(x+i,y-37,'BmaaaB mititB H...ip .mtap. ..aH.. ..ta.. ..ta.. .mBaH.')
    c.put(x+25,y-43,'..tb.. ..to.. ..go.. ..Hg.. .gHge. giHige giHige gpppte gaapoe gibige giiiie ggggke ekkkke')
    c.put(x+4,y-25,'apaaaaaaa ppaBapapa apapaatat taaaptttt aptppttbt tpattttob ptttbtoob tttabbobo ttbpbbooo')


# ----- Launch deck. Only the open hatch admits moving ships.
WINDOWS = {'lastpost_doors': [dict(rect=[53,49,110,48], sky=['VOID'])]}


def closed(c, x):
    c.panel(x,40,46,138,'hcbsp')
    c.panel(x+4,45,38,128,'eospt')
    c.post(x+8,48,120,'bts')
    c.post(x+34,48,120,'bts')
    for j in (51,84,140):
        c.panel(x+10,j,25,27,'cbspa')
        c.panel(x+14,j+3,17,21,'bcstp')
        c.post(x+21,j+4,19,'pt')
    c.post(x+21,48,120,'oeba')
    c.fill(x+6,112,34,25,'p')
    c.hbar(x+6,112,34,'bs')
    c.hbar(x+6,135,34,'sa')
    for i in (x+2,x+37):
        for y in (52,94,138):
            c.panel(i,y,7,13,'hoitp')
            c.hbar(i,y+4,8,'tHig')
            c.put(i+2,y+9,'a. H.')
    c.panel(x+13,68,19,29,'eotpa')
    c.fill(x+16,71,13,23,'e')
    c.post(x+17,72,21,'giiiiigbbto')
    c.post(x+18,73,14,'Hp')
    c.hbar(x+16,86,13,'tob')
    for y in (47,166):
        c.hbar(x+5,y,35,'tbo')
        for i in range(x+7,x+37,7):
            c.put(i,y,'ap oe')
    c.put(x+15,146,'..bb... .haat.. .httt.. .aptt.. .tboo.. hoobpht eeooooe .oehh..')
    dust(c,x+6,80,28,29,6)


def davit(c, x, direction, clamp):
    # Telescoping jib, drop block, twin falls, and saddle.
    anchor = x-14*direction
    start = min(x,anchor)
    c.post(anchor-4,38,78,'eptboctsbhe')
    c.panel(anchor-6,57,13,17,'hegHt')
    c.hbar(start-4,54,23,'haptbseh')
    c.hbar(start,58,13,'gti')
    c.post(anchor-3,61,11,'tgigite')
    c.hbar(anchor-4,66,9,'eoito')
    c.put(anchor-2,62,'goaog giHig giiig')
    c.panel(x-4,53,9,14,'hcgip')
    c.put(x-2,56,'ppppp tgoob tgiib tgiib eiiiH ebboe')
    for i in (x-2,x+2):
        c.post(i,66,clamp-66,'gi')
    c.panel(x-4,clamp-11,10,13,'hegHt')
    c.hbar(x-2,clamp-8,6,'tsotbo')
    c.post(x-1,clamp,6,'gHik')
    c.hbar(x-6,clamp+5,15,'ktibgk')
    c.put(x-2,clamp+5,'eppe hRPr hwRw heeh')


def courser(c):
    """Night Mail, using our native broadside drawing. Warm the paint in the window light."""
    path = SRC/'ships/courser'
    colours = {}
    for line in (path/'key.txt').read_text().splitlines():
        words = line.partition('#')[0].split()
        if words:
            colours[words[0]] = words[1]
    colours.update(g='SIENNA', G='PEACH', b='CHESTNUT', r='COCOA', C='APRICOT',
                   y='TAWNY', v='SOOT', s='GUNMETAL', i='IRON', h='PEWTER', m='PALE')
    for j, row in enumerate((path/'side.txt').read_text().splitlines()[1:]):
        for i, k in enumerate(''.join(row.split())):
            if k != '.':
                c.p(52+i,112+j,colours[k])
    for x,y in ((69,124),(147,135)):
        c.hbar(x-4,y,9,'tHigk')
        c.post(x-2,y-5,6,'gHiig')
        c.put(x-1,y-1,'aPb rRw')
    c.wash(161,146,9,11,GLOW)
    c.put(159,142,'.a. aBa BBB aBa .a.')


def cradle(c):
    c.hbar(29,165,158,'tiigkkgtHiogk')
    for x in range(33,181,13):
        c.put(x,169,'igtitgo ggigigo khiikik .ggggg.')
    c.hbar(44,163,126,'atogk')
    courser(c)
    for x in (79,122):
        c.hbar(x,165,27,'igk')
        c.panel(x+1,163,24,9,'kgibs')
        c.hbar(x+4,166,18,'tHg')
        for i in (x,x+19):
            c.put(i,158,'..ptbe ..bibe .tHige .piige tpigge kigggk kggggk')
            c.put(i+1,168,'gaHg gHik kggk')
    c.hbar(99,166,17,'ggtHgkk')
    for x in (57,151):
        c.put(x,169,'giiiiig gRPPPRg ewrrrwe kkkkkkk')


def muster(c):
    c.panel(8,141,43,45,'hoctb')
    c.fill(11,144,37,39,'e')
    c.text(17,146,'MUSTER','a')
    c.hbar(13,152,33,'tp')
    for x in (13,30):
        c.fill(x,155,16,25,'t')
        for i, name in enumerate(('LEE','VALE','HO') if x == 13 else ('ROY','FINN','KIM')):
            c.text(x+1,156+i*8,name,'e')
            c.hbar(x,162+i*8,15,'b')
    c.put(45,156,'..a ..B .ta atp .t.')
    c.hbar(7,182,45,'atboe')


def rings(c, x, y):
    for j in (y,y-6,y-12):
        c.put(x,j,'''
..hrrrrrrrrrrrrrrrrrrrrh..
.hRPaaPaapRRRRRpaaPaaPRwh.
hRrRBBBaapRRRRRpaaBBBRRrwh
hRrrBaapppRRRRRppaaBBRrrwh
hwrrppptttrrrrrtttppprrrwh
.eewwwwwoowwwwwoowwwwwee..
...hhhhhhhhhhhhhhhhhhh....''')
    x, y = x+17, y-12
    for r,k in ((11,'h'),(10,'w'),(9,'R'),(7,'r')):
        c.ring(x+.5,y+.5,5,r,K[k])
    for i in range(-10,11):
        for j in range(-10,11):
            if 26 <= i*i+j*j <= 94 and min(abs(i),abs(j)) <= 2:
                c.p(x+i,y+j,K['B' if i+j<0 else 'a'])
    c.ring(x+.5,y+.5,5,6,K['e'])
    c.put(x-7,y-6,'..P. .P.. P...')


def desk(c, x, y, w):
    shade(c,x+w//2,y,w//2+4)
    c.panel(x+2,y-27,w-4,26,'heost')
    c.panel(x+7,y-22,w-14,17,'ocbts')
    c.panel(x+10,y-19,w-20,11,'oecst')
    for i in (x+3,x+w-9):
        c.post(i,y-24,21,'etbsco')
    c.hbar(x,y-31,w,'aaptsboeh')
    c.hbar(x+1,y-5,w-2,'otboh')


def doors():
    c = Liner(W,264)
    starfield(c,188)
    for x in range(-12,216,26):
        c.panel(x,0,26,20,'eospt')
        c.fill(x+4,1,18,15,'e')
        c.post(x+5,0,15,'ogggiitiibggoiiip')
        c.hbar(x+5,9,17,'et')
    cornice(c,17)
    for x in (-43,2,168,213):
        closed(c,x)
    # Receding stateroom balconies across the launch well.
    c.clip = (48,42,168,164)
    c.fill(48,101,120,64,'d')
    balconies(c,91,6)
    wishbone(c,90,85)
    c.clip = None
    for x in (45,160):
        c.post(x,40,130,'hetapbbochge')
        for y in (49,78,112,146):
            c.hbar(x-1,y,13,'ptbboe')
            c.put(x+2,y+2,'ooppppe orPPPRw ewwwwwe')
    c.panel(41,24,134,24,'hoctb')
    c.hbar(43,28,130,'ptscocse')
    for x in (49,139):
        c.panel(x,29,28,9,'kectp')
        c.hbar(x+3,32,22,'rRPr')
        c.hbar(x+8,32,11,'PBP')
    c.hbar(42,43,132,'ptbceh')
    c.panel(91,24,34,23,'hetpa')
    c.text(98,28,'03','e',3)
    davit(c,69,1,121)
    davit(c,147,-1,126)
    cradle(c)
    # Specks walk the service deck. The velvet rope is on the public side.
    c.hbar(0,177,W,'eobsoobsptbbboeh')
    for x in range(8,216,18):
        c.post(x,181,10,'ct')
    c.hbar(0,184,W,'bt')
    c.hbar(0,188,W,'tsohe')
    side_light(c,44,164,54,6,.1)
    for x in (8,174):
        c.fill(x,114,34,21,'p')
        c.text(x+7,117,'02' if x==8 else '04','c',3)
    muster(c)
    parquet(c,193,49,12)
    carpet(c,193,107,39)
    for x in (7,140):
        rope(c,x,x+67,210)
    for j in range(30):
        radius = 10+j//2
        c.hbar(125-j//2-radius,163+j,radius*2,'bothc'[j%5])
        for x in (125-j//2-radius,124-j//2+radius):
            c.post(x,163+j,1,'apoe')
    for x in (115,134):
        c.post(x,156,11,'hto')
        c.put(x-1,155,'eptoe trRrp ewrwe')
    for x,u in ((115,84),(134,134)):
        c.line(x,157,u,174,K['e'],3)
        c.line(x,157,u,174,K['R'],2)
    c.hbar(79,188,56,'tboe')
    for x in (82,132):
        c.post(x,174,18,'hato')
        c.put(x-1,171,'eptte trRrp pPBRt .rwre .eoe.')
    shade(c,179,216,22)
    rings(c,161,208)
    desk(c,7,227,50)
    lamp(c,25,196)
    c.put(35,186,'''
...hiiiih... ..pHmHHmog.. .paBBBBBBto. .tBtttaBBto. .tBBBBBBBto.
.tBooobbBto. .tBtttBBato. .tBoobBBato. .taaaaaaato. .oooooooogh.''')
    dust(c,32,92,15,18,5)
    dust(c,170,90,13,20,4)
    c.line(44,194,48,187,K['e'])
    c.put(47,187,'Ba ap')
    return c


# ----- Arrivals and left luggage
def pigeonholes(c):
    c.fill(0,78,W,110,'o')
    for x in range(3,216,15):
        for row in range(5):
            y = 86+row*15
            number = (x//15)+10+row*15
            c.panel(x,y,15,16,'obesb')
            c.fill(x+2,y+2,10,6,'h')
            if number in (12,15,16,20,22,23,26,30,34,37,47,53):
                c.put(x+2,y+3,'...tttttp. .tbaaaaaa. .ppaabbap. pptppptttb bbbbbbooob')
            if number in (11,19,29,28,36,48):
                c.put(x+3,y+5,'rrwrree rRrRrwo wwwwwoe')
            c.fill(x+3,y+9,9,6,'t')
            c.text(x+4,y+9,str(number),'o')
    c.hbar(0,82,W,'ptboe')
    for x in (-4,104,208):
        c.post(x,78,95,'eotpbsptsoe')
        c.hbar(x-2,83,15,'patbce')


def board(c):
    # Split flaps on individual spindles. A sliver of red on the turning price.
    for x in (129,186):
        c.post(x,77,37,'etbo')
        c.hbar(x-1,89,6,'ptboe')
    c.panel(116,98,83,58,'heosp')
    c.panel(119,102,77,50,'ochbt')
    c.hbar(123,105,69,'oh')
    c.text(139,106,'EXCHANGE','t')
    for i,(label,price) in enumerate((('FUEL','14'),('RATIONS','09'),('PARTS','32'),('ORE','18'))):
        y = 113+i*9
        for j,ch in enumerate(label.ljust(8)+price):
            x = 123+j*6+(6 if j>=8 else 0)
            c.hbar(x,y,5,'ggggkkkk')
            c.text(x+1,y+1,ch,'a' if j<8 else 'B')
            c.put(x,y+3,'o...o')
            if (i,j)==(2,9):
                c.hbar(x,y+6,5,'rw')
        c.put(171,y+2,'bbb .b.')
    for x in (117,196):
        for y in (99,153):
            c.put(x,y,'tp be')
    c.wash(151,100,33,5,GLOW)
    c.hbar(137,98,41,'ttpa')
    c.hbar(143,100,29,'Ba')


def hood(c):
    c.panel(11,114,97,69,'hebst')
    c.hbar(8,111,103,'hptbsco')
    c.fill(20,133,79,44,'k')
    for x in range(21,99,7):
        c.post(x,137,32-(x//7)%3,'hgkkkki')
    for x in (12,94):
        c.post(x,128,47,'eptbstsoebtbe')
        c.hbar(x-1,135,15,'patso')
        c.hbar(x-1,166,15,'ptboe')
    c.hbar(10,117,99,'atbocsssssscsssssbotbeh')
    # Paired route plates and an illuminated baggage number
    for x,name in ((15,'MILKGLASS'),(66,'KETTLE')):
        c.panel(x,121,39,14,'ohebt')
        c.text(x+2 if x==15 else x+8,126,name,'a')
    c.panel(54,118,12,19,'eowpa')
    c.text(57,122,'2','B',2)
    c.hbar(26,141,67,'etb')
    c.wash(59,145,36,14,GLOW)
    c.wash(59,145,27,8,GLOW)
    c.hbar(28,141,62,'tpa')
    c.hbar(39,143,40,'aB')
    c.put(99,147,'eooobe epppbe eRPRwe errrwe ebbbbe eotobe eooobe')


def belt(c):
    shade(c,112,198,108,6)
    c.panel(22,178,175,20,'heoct')
    c.hbar(26,183,168,'btboc')
    for x in range(27,190,15):
        c.panel(x,186,14,9,'eocbt')
        c.put(x+4,188,'bobobo bobobo bobobo bobobo')
    # The return run disappears behind the rubber curtain on the left.
    c.hbar(21,165,180,'etboggggggggggggikkk')
    for x in range(22,199,6):
        c.line(x,169,x-3,180,K['k'])
        c.line(x+1,169,x-2,180,K['i'])
    c.hbar(17,179,184,'Hpigtobe')
    for x in range(24,197,15):
        c.put(x,181,'ggiigg ggpigg')
    for x in (17,197):
        c.post(x,168,17,'kgiiHig')
        c.put(x,166,'..gtbbe. .gHigit. gHikgiig')
        c.put(x,178,'eHppptb eatstbo eibeigg ekgiggk egiHigk .ggggk.')
    for x in (80,135,179):
        c.put(x,187,'....p.... .p..ap... .ap..ap.. ..ap..ap. .ap..ap.. .p..ap... ....p....')


def trunk(c, x, y, w, h, leather, tag=''):
    """Hand grips, corner caps, piano hinge, two buckles and a dangling claim check."""
    dark,low,face,lit = leather
    c.hbar(x-1,y,w+5,'kg')
    y -= h
    c.put(x+w//2-5,y-4,'..hhhhhh.. .hpttttbh. .tboeeoob. bto....otb')
    c.panel(x,y,w,h,'h'+low+face+lit+'a')
    c.hbar(x+1,y+4,w-2,low+dark+lit)
    c.post(x+w-4,y+1,h-2,low+low+dark)
    for i in (x+4,x+w-9):
        c.post(i,y+1,h-2,dark+'bto')
        c.put(i,y+4,'eppe atpb tboo otoo')
    c.put(x+w//2-2,y+4,'beot aapt teth booe')
    for i in (x+1,x+w-5):
        c.put(i,y+1,'ttpb bo.. o...')
        c.put(i,y+h-4,'b... to.. ptbo')
    if tag:
        c.fill(x+w//2-5,y+h-8,10,6,'a')
        c.text(x+w//2-4,y+h-8,tag,'o')
    else:
        c.put(x+w-7,y+7,'..t.. ..o.. .pop. .aaa. aBBap aooap aBBap paat.')


def trolley(c):
    # High-backed hotel truck, one short handle worn bright.
    shade(c,179,227,24,4)
    cart(c,158,228,43,46)
    c.post(156,181,38,'etbbo')
    c.hbar(148,176,13,'hptbo')
    c.hbar(149,177,7,'a')
    trunk(c,162,217,37,20,'eobt','31')
    trunk(c,164,197,30,16,'ewrR')
    c.put(188,209,'ot... baaaa atBBa aoooB aBBBa aaapa .taat .btto')


def counter(c):
    desk(c,7,230,63)
    c.panel(16,207,45,14,'ohebt')
    c.text(29,212,'CLAIM','p')
    # Ticket spindle, curling stubs and a well-used ledger
    c.post(23,178,20,'oiH')
    c.put(23,176,'.m. iHi')
    for dx,y in ((-1,193),(1,190),(-2,187),(0,184)):
        c.put(20+dx,y,'...i..pa. .atBteaa. aatapoatb taatato..')
    c.hbar(19,197,10,'tbo')
    c.put(32,191,'''
..tttttt...tttttt.. .aBBBBBpa.aaBBBBBp. .aaootaaatabbbbaap.
.aBBBBBaatatBBBBap. paootbaaatatotobaat paaaaaaaatataaaaaat
paoootaaatatotooaat aaaBBaaaatapaaaaaaa oooooooooeooooooooo
..ooooooeeeoooooo..''')
    c.line(41,197,47,187,K['h'])
    c.put(44,186,'...ta .apa. apb..')
    # Service bell
    c.wash(58,197,10,4,GLOW)
    c.put(53,187,'''
.....tbe..... ....patoe.... .....to...... ....pppao....
...aBBatbo... ..pBaptttbo.. .pBaptbtbboe. .aaptbtbbboe.
.aatbbbbbooe. ebttttbbbbooe hhooooooooohh .ettttbbbboe.''')
    c.hbar(59,200,3,'p')


def claim():
    c = Liner(W,264)
    starfield(c,90)
    c.fill(0,30,W,52,'d')
    c.fill(0,45,W,40,'l')
    balconies(c,37,3,False)
    windows(c,-16,74,32,-4)
    for x in range(-2,216,32):
        c.hbar(x,43,24,'bet')
    # The upper promenade, with a walk behind the sill and above the cubbies.
    c.hbar(0,70,W,'sobtptsobteh')
    for x in range(0,W,9):
        c.post(x,61,10,'oc')
    c.hbar(0,60,W,'bt')
    pigeonholes(c)
    c.fill(0,159,W,36,'c')
    for x in range(0,216,21):
        c.panel(x,160,21,34,'oebst')
    c.hbar(0,77,W,'atboecbo')
    side_light(c,3,160,32,-4,.21)
    c.remap(0,0,W,77,glaze('ascpt','sccsb'))
    for x in (70,121):
        c.post(x,0,26,'eptb')
        c.hbar(x-1,13,6,'apte')
    # The old line's winged trunk, in vitreous relief, hung over the gallery.
    c.panel(58,20,80,29,'heotb')
    c.panel(61,23,74,23,'ohwst')
    for j in range(3):
        for x in (67+4*j,111):
            c.hbar(x,29+4*j,17-4*j,'apb')
    c.put(92,25,'..tttttttt.. .apeeeeeepa. .ap......pa. .ap......pa.')
    c.panel(86,28,23,14,'eatpa')
    c.hbar(87,33,21,'obe')
    for x in (90,102):
        c.post(x,29,12,'boe')
        c.put(x,34,'apa pbo')
    c.put(96,33,'oao ope btb')
    dust(c,9,42,188,29,38)
    board(c)
    hood(c)
    parquet(c,195,32,-4)
    belt(c)
    trunk(c,33,173,24,17,'ewrR')
    trunk(c,64,176,38,23,'ecsp','07')
    trunk(c,108,173,21,14,'egit')
    trunk(c,141,175,37,19,'eobt','16')
    c.put(68,165,'..FFf. .Fmmfl Fmllfl mmllli .iigg.')
    c.put(168,165,'eaaaae pRPRRa PRRRRa tppppt')
    # A case in the act of going through, bending the last two rubber strips.
    for x in (26,33,40):
        c.post(x,145,10,'kgkkgig')
        c.line(x,154,x+3,158,K['g'],4)
    counter(c)
    trolley(c)
    return c


# ----- Flank, at NAV scale
BAY = (22,112)
INSIDE = 39
BERTHS = [(27,28),(24,70),(24,154),(28,196)]


def suites(c,x,y,w,lights,style):
    """One passenger deck. Two-pixel windows behind individual balcony rails."""
    trim,lintel,shade,face,low,top = style
    c.hbar(x,y,w,trim+lintel+shade*2+face*5+low+trim+lintel+low)
    for i in range(0,w-4,6):
        a = x+i
        light = lights[(i//6)%len(lights)]
        c.post(a,y+2,8,low+shade+low+low+shade+face)
        c.hbar(a+1,y+3,4,low)
        if light != '.':
            c.fill(a+2,y+4,2,3,light)
            c.put(a+2,y+6,face+low)
        if i%24 == 0:
            c.post(a,y+2,8,lintel+face)
        if i%30 == 12:
            c.hbar(a+1,y+2,5,trim+face)
        c.hbar(a+1,y+7,5,top)
        c.put(a+3,y+8,lintel+low)
    c.hbar(x,y+10,w,trim+lintel+low)
    for i in range(16,w,42):
        c.put(x+i,y+9,face+low+low+' '+top+top+trim+' '+lintel*3)


def slot_row(c,x,y,n,lights,body):
    for i in range(n):
        key = lights[i%len(lights)]
        c.post(x+i*5,y,3,body)
        if key != '.':
            c.fill(x+i*5+1,y+1,2,1,key)


def funnel(c):
    # Three heavy bands around the base of the liner's one surviving stack.
    c.fill(157,0,99,60,'e')
    for y in (-5,8,21,34,47):
        suites(c,155,y,105,'i...o.t..o.','bognke')
    c.hbar(161,51,90,'bcoeeeeegkk')
    c.hbar(168,47,76,'scocoh')
    c.fill(177,0,53,46,'w')
    for x, width, key in ((178,3,'s'),(181,6,'r'),(191,3,'r'),(217,10,'e'),(227,4,'h')):
        c.fill(x,0,width,46,key)
    for y in (8,14,36):
        c.hbar(177,y,54,'oe')
    c.hbar(177,10,54,'tboc')
    c.hbar(177,21,54,'etssscce')
    c.hbar(177,31,54,'rsrw')
    c.hbar(175,42,57,'bbcoceeh')
    for x in (171,231,237):
        c.post(x,-1,50 if x != 237 else 29,'btogk')
        c.hbar(x-1,23,7,'bobek')
    for x in (183,213,222):
        c.post(x,39,7,'obi')
    for y in range(0,46,4):
        c.hbar(219,y,4,'o')
    for i in range(3):
        c.hbar(190+i*2,16+i*2,19-i*4,'t')
    c.hbar(159,52,97,'bcoeg')
    c.hbar(168,49,75,'itb')


def plating(c):
    """Hull strakes, paint touched up plate by plate below the saloon."""
    rng = random.Random(391)
    for j in range(8):
        y = 142+j*12
        x = 16
        while x < 256:
            w = rng.randint(19,39)
            face = rng.choice(('c','c','c','o') if j < 4 else ('o','o','e','o'))
            c.fill(x,y,w,12,face)
            c.hbar(x,y,w,'o' if j < 4 else 'e')
            key = 'b' if j < 4 else 'c'
            c.post(x,y+1,11,key)
            c.hbar(x+1,y+1,w-2,key)
            if rng.randrange(4)==0:
                c.hbar(x+2,y+2,5,key)
                c.hbar(x+3,y+3,2,key)
            for i in (2,w-3):
                c.put(x+i,y+3,'e')
                c.put(x+i,y+9,'e')
            x += w
    c.hbar(27,140,229,'ooeptabcc')
    c.hbar(27,151,229,'o')
    c.hbar(27,164,229,'baatb')
    c.hbar(27,169,229,'rwwwwwwwwweeo')
    c.hbar(27,180,229,'pstboc')
    c.hbar(27,213,229,'cboewwwrrrwww')
    slot_row(c,63,154,40,'..pt..a....pt...b','ehke')
    slot_row(c,55,202,41,'.b....o.b......','ehhe')
    # Ship's name cut into the old boot stripe. The nav view also mirrors it,
    # so the three wing bars carry her insignia in either direction.
    c.text(95,172,'LAST POST','a')
    for j in range(3):
        for x in (67+4*j,135):
            c.hbar(x,172+j*2,22-4*j,'p')
    for x in (163,207):
        c.panel(x,187,28,11,'heoct')
        c.post(x+13,189,7,'eo')
        c.hbar(x+3,191,21,'eo')
        c.put(x+10,190,'tbo oeo')
    for x in (80,118,184,199,245):
        c.hbar(x,186,7,'oc')
        c.post(x+1,188,5,'boeo')
        c.hbar(x+1,192,6,'co')


def promenade(c):
    c.fill(29,0,227,224,'o')
    for y,x,lights in ((-8,65,'.b..t..s..'),(5,60,'at.t..b..a..'),
                       (18,53,'s..a.bt...'),(31,49,'p..p..ss..a.'),
                       (44,43,'..pa..t.a..')):
        c.fill(33,y,x-33,13,'e')
        suites(c,x,y,215,lights,'tsgoeb')
        c.post(x-3,y,11,'pbco')
        c.hbar(x-6,y+10,20,'ape')
    funnel(c)
    for y,lights in ((57,'pa..a.tb..sa.'),(70,'t...t.a.a..a'),
                     (83,'..a..pp..a..'),(108,'tp..a..t..a..'),
                     (121,'a..a..t..t.aa')):
        suites(c,41,y,221,lights,'psheoa')
    c.hbar(37,96,219,'patboeceeecb')
    for x in range(53,256,18):
        c.post(x,96,11,'patb')
        c.post(x+4,100,6,'oe')
        c.hbar(x+6,102,8,'b')
        c.hbar(x+6,103,2,'p')
    c.hbar(37,106,219,'pt')
    for x in (80,152,224):
        for y,h in ((57,39),(108,26)):
            c.post(x,y,h,'bptsoc')
            c.hbar(x-1,y,8,'pat')
            c.hbar(x-1,y+h-4,8,'btpe')
            c.post(x+1,y+7,h-14,'ps')
            for i in range(y+8,y+h-6,6):
                c.put(x+2,i,'so bt')
    # Sliding sun blinds and a pair of darkened suites.
    for x,y,w in ((94,61,10),(162,86,17),(115,113,11),(62,124,8),(234,73,14),(106,34,21)):
        c.hbar(x,y,w,'tssb')
        c.hbar(x+1,y+3,w-2,'bo')
    for x in (64,102,177,209):
        c.hbar(x,16,23,'ptb')
        c.hbar(x+2,14,18,'bos')
        slot_row(c,x+4,12,3,'bt.','oeec')
    c.hbar(27,134,229,'paatsc')
    plating(c)
    # Slipping into the shadow of the stack, one bulkhead at a time.
    for y,h,x in ((0,56,225),(56,40,186),(96,39,171),(135,29,180),(164,60,193)):
        c.remap(x,y,256-x,h,glaze('BapstbRr','aptbboww'))
        c.remap(x+33,y,223-x,h,glaze('aptsbro','tsbcoee'))
    # The fore-and-aft ribbon is continuous, even in shadow.
    c.hbar(161,171,95,'r')
    c.hbar(161,177,95,'e')
    for x in (72,112,157,198,238):
        c.put(x,139,'ppptottt bbbocbob ccboeocc ..ooeo.. ..boeo.. ..boeo.. ..cocb..')
    for x,y in ((88,94),(119,94),(149,94),(179,94),(209,94)):
        c.hbar(x,y,23,'ptoe')
        for i in (x+1,x+19):
            c.post(i,y+2,8,'be')
            c.put(i-1,y+8,'oto eoe')
        # Furled canvas above a few empty boat racks
        if x in (88,149):
            c.put(x+3,y+5,'..eooobooboboooe.. .bttppptttpttttbo. pttpaattbtptptttoo .btsbbtbbsbtbtsbe. ..cocoocoeoooooe..')
    for x,y in ((71,45),(95,6),(123,20),(147,46),(141,8)):
        c.put(x,y,'eebbbboe btttsttb srrrwrsc ecceoeoe ..o..o..')


def berth(c, front, x, y, num):
    # The open doors are pockets cut into the stern. Empty throat, stepped
    # lintels and a horizontal guide at each side of the 19-pixel ship lane.
    for j in range(y-20,y+22):
        for i in range(x):
            c.a[j][i] = None
    c.fill(x,y-16,38,33,'k')
    c.fill(x,y-12,21,25,'v')
    for i in (x+3,x+10,x+16):
        c.post(i,y-12,25,'ngk')
        for j in (-9,6):
            c.put(i,y+j,'oo sR bw')
    for j in (-7,7):
        c.hbar(x,y+j,21,'ng')
    for j in (-13,11):
        c.hbar(x-4,y+j,23,'egi')
        c.hbar(x+3,y+j,6,'pap')
    # Service decks continue beyond the line of the retracted door.
    c.hbar(x-9,y-20,53,'pbcoeh')
    c.hbar(x-9,y+14,52,'tptbsoec')
    slot_row(c,x-5,y+16,8,('t.a..bb.','..t.t..p','..pp.t..')[num%3],'oeec')
    c.hbar(x-12,y+18,37,'tpse')
    for i in range(x-10,x+21,5):
        c.post(i,y+15,3,'t')
    c.hbar(x-10,y+15,31,'t')
    c.hbar(x-8,y-17,43,'bsoig')
    # Two different reaches of the squared launch davits.
    end = x-(16,20,19,15,22)[num-1]
    c.hbar(end,y-16,x+21-end,'eaptbog')
    c.hbar(end+5,y-13,x+7-end,'oco')
    for i in range(end+5,x+12,7):
        c.put(i,y-14,'tbo obt boe')
    c.put(end+8,y-18,'...etttbe.. ..btptpboe. .ptbbobcbe. .bbooiiooe. .eoeiiiioe. ..ookkkoo..')
    c.hbar(end+3,y+10,x+19-end,'kitbspoe')
    c.hbar(end+7,y+12,x+9-end,'oeto')
    for i in (x-6,x+4):
        c.put(i,y+10,'iippH gbboo gebo.')
    c.post(end+1,y-16,6,'tgig')
    c.post(end+5,y+10,6,'otbe')
    for i,j in ((end-1,y-14),(end+3,y+10)):
        c.put(i,j,'.eppe. eRPRRe wPBPRw eRrrre .ewe..')
    # Near cheek and number stile. The sliding wall hides the bow of a
    # half-moored ship and all 48 px when the player's tail reaches INSIDE.
    lip = x+15
    c.post(lip-2,y-14,28,'etbasceobptsc')
    # Recessed pocket for the leaf. Guide tracks run into the deckhead.
    c.post(lip+15,y-16,32,'oeiigego')
    for j in range(-12,15,5):
        c.hbar(lip+16,y+j,5,'gib')
    for j in (-7,4):
        c.put(lip+15,y+j,'bggoiboe bteketoe opweieee etoegoeo')
    c.hbar(lip+15,y-16,9,'ptsb')
    c.hbar(lip+15,y+13,9,'bsoe')
    c.hbar(lip-6,y-17,22,'haptsboe')
    c.hbar(lip-6,y+11,22,'pbtsoee')
    c.panel(lip+2,y-9,13,19,'hoctp')
    c.fill(lip+4,y-6,9,13,'p')
    c.text(lip+6,y-5,str(num),'e',2)
    for j in (-9,5):
        c.put(lip-4,y+j,'ecbbe bRPRb eRBRo eerwe')
    for j in (-14,10):
        c.put(lip+9,y+j,'oooboo obttbo eoeoee')
    c.hbar(x-8,y-18,15,'pt')
    c.hbar(x-7,y-17,12,'b')
    c.hbar(x+7,y-20,18,'op')
    if num in (2,4):
        c.hbar(x-9,y-19,17,'otc')
        c.put(x-8,y-22,'..P.. .rRr. .bei. pttbb')
    if num in (1,3,5):
        c.hbar(x+1,y+13,13,'igk')
        c.put(x+3,y+9,'...ppppt. ..tbooeob btsboobbp eeoceoeoe')
    for j in range(y-11,y+12):
        for i in range(lip-2,INSIDE+48 if num==3 else x+25):
            front.p(i,j,c.get(i,j))
    # Jaws at keel and roof level, clear of the flight path.
    for i in (x-3,x+8):
        front.put(i,y+8,'..iit. .Hptiig ibbiigg ggggggg')
        front.put(i,y-11,'ggggggg itbggig .tbiig. ..ii..')


def exterior():
    c = Liner(256,224,None)
    front = Liner(256,224,None)
    promenade(c)
    # The tops and bottoms of the next two doors, cropped by the picture.
    for num,(x,y) in enumerate(BERTHS[:2]+[BAY]+BERTHS[2:],1):
        berth(c,front,x,y,num)
    for y in (0,218):
        c.hbar(26,y,39,'bseoec')
        slot_row(c,30,y+1,6,'.sp.aa','ehhc')
    return c,front


def write_space():
    path = SRC/'space'
    key = {}
    for line in (path/'key.txt').read_text().splitlines():
        words = line.partition('#')[0].split()
        if words:
            letter,name = words
            key[name] = letter
    header = f'# bay {BAY[0]} {BAY[1]}\n# inside {INSIDE}\n'
    header += ''.join(f'# berth {x} {y}\n' for x,y in BERTHS)
    for suffix,c in zip(('', '_front'),exterior()):
        name = 'port_lastpost'+suffix
        rows = [''.join(key[k] if k else '.' for k in row) for row in c.a]
        (path/(name+'.txt')).write_text(header+'256 224\n'+'\n'.join(rows)+'\n')
        pix.write(OUT.parent/'space'/(name+'.png'),
                  [[RGB[k] if k else (0,0,0,0) for k in row] for row in c.a])


def docking_review():
    space = OUT.parent/'space'
    port = pix.read(space/'port_lastpost.png')
    front = pix.read(space/'port_lastpost_front.png')
    views = []
    for occupied in (False, True):
        view = pix.blank(276,224,RGB['VOID'])
        pix.paste(view,port,20,0)
        if occupied:
            for hull,(x,y) in (('dray',BAY),('courser',BERTHS[1])):
                ship = pix.read(OUT.parent/'ships'/hull/'nav.png')
                pix.paste(view,ship,20+x-len(ship[0])//2,y-len(ship)//2)
        pix.paste(view,front,20,0)
        views.append(view)
    DOC.mkdir(parents=True, exist_ok=True)
    pix.write(DOC/'docking.png',pix.scale(pix.hstack(views),4))


# Feet use the centre 180. Walker lanes and the traffic mask use the full 216.
VENUES = {
    'lastpost_ballroom': (ballroom, [[87,231],[37,215],[57,220],[119,217],[139,224]],
                          [[1,'idle'],[1,'idle'],[-1,'idle'],[1,'idle'],[-1,'idle']], []),
    'lastpost_doors': (doors, [[80,228],[129,231]], [[1,'idle'],[-1,'idle']],
                       [[55,79,185],[143,188,185]]),
    'lastpost_claim': (claim, [[73,227],[119,230]], [[1,'idle'],[-1,'idle']],
                       [[18,96,72],[115,195,72]]),
}


def write_all():
    for name,(paint,feet,crowd,lanes) in VENUES.items():
        c = paint()
        c.fill(0,240,W,24,'s')
        c.hbar(0,240,W,'t')
        c.save(OUT/(name+'.png'))
        meta = dict(feet=feet,crowd=crowd,lanes=lanes)
        if name in WINDOWS:
            meta['windows'] = WINDOWS[name]
        (OUT/(name+'.json')).write_text(json.dumps(meta))
    write_space()
    docking_review()


def review():
    """Optional cross-port proof, using only finished PNGs. No edits to their sources."""
    from v3.ramps import lightness
    from v4 import chars

    def quarter(img):
        result = []
        for j in range(0,len(img),4):
            row = []
            for i in range(0,len(img[0]),4):
                patch = [p for line in img[j:j+4] for p in line[i:i+4]]
                row.append(tuple(round(sum(ch)/len(patch)) for ch in zip(*patch)))
            result.append(row)
        return result

    shades = {value: (round(lightness(name)*255),)*3+(255,) for name,value in RGB.items()}
    def grey(img):
        return [[shades[p] for p in row] for row in img]

    ports = 'brassmoor kettle sunstead cinder milkglass bramblewick bellweather stitch undertow lastpost'
    rows = []
    for slot in ('social','ships','trade','space'):
        images, labels = [], []
        for port in ports.split():
            if slot == 'space':
                paths = [OUT.parent/'space'/('port_'+port+s+'.png') for s in ('','_front')]
                if not all(p.exists() for p in paths):
                    continue
                img = pix.blank(256,224,RGB['VOID'])
                for p in paths:
                    pix.paste(img,pix.read(p),0,0)
            else:
                spec = json.loads((Path(ROOT)/'game/data/locations'/(port+'.json')).read_text())
                path = OUT/(spec['venues'][slot]['art']+'.png')
                if not path.exists():
                    continue
                img = pix.read(path)
            images.append(img)
            g = grey(img)[:240]
            mean = round(sum(p[0] for r in g for p in r)/(len(g)*len(g[0])))
            label = Liner(len(img[0]),12,'VOID')
            label.text(3,4,port.upper()+'   '+slot.upper()+'   '+str(mean),'a')
            labels.append(label.img())
        mono = [grey(i) for i in images]
        strip = pix.hstack([quarter(i) for i in images+mono])
        rows.append(pix.vstack([pix.hstack(labels,4),pix.hstack(images,4),pix.hstack(mono,4),strip],3))
    pix.write(DOC/'comparison.png',pix.vstack(rows,4))

    tall, small = [], []
    for name,(_,feet,crowd,_) in VENUES.items():
        img = pix.read(OUT/(name+'.png'))
        for i,(x,y) in enumerate(feet):
            person = chars.render(chars.SHEET_LOOKS[(0,3,2,6,9)[i]])
            if crowd[i][0] < 0:
                person = [row[::-1] for row in person]
            pix.paste(img,person,x+18-16,y-39)
        tall.append(pix.crop(img,10,2,195,262))
        small.append(pix.crop(img,18,104,180,160))
    pix.write(DOC/'phones.png',pix.scale(pix.vstack([pix.hstack(tall),pix.hstack(small)]),2))


if __name__ == '__main__':
    write_all()
    if '--review' in sys.argv:
        review()

