"""Stitch, in the Sound. Run from the repository root to bake the art."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from v3 import pix
from v3.canvas import Canvas, ROOT, RGB
from v4.venues import letters, OUT

SRC = Path(__file__).resolve().parents[1]
K = dict(zip('vkgitcwhbmpqsladfzyuTAXroOGHenF', (
    'VOID SOOT GUNMETAL IRON PEWTER CHALK PALE BONE BERRY MAGENTA PINK BUBBLEGUM '
    'MAUVE ORCHID LILAC DEEPSEA GLASS ICE CYAN FROST PETROL TEAL AQUA '
    'RUST COPPER ORANGE GOLD CREAM OXIDE ENAMEL SEAFOAM').split()))
SHADOW = {K[a]: K[b] for a,b in zip('kgitcwhbmpqsla', 'vkgittwbbmpbsl')}
LIGHT = {K[a]: K[b] for a,b in zip('kgitcbmpsl', 'gitwwmpqla')}


class Yard(Canvas):
    def p(self, x, y, c):
        super().p(x, y, K.get(c, c))

    def tile(self, x, y, rows):
        self.stamp(x, y, K, '\n'.join(rows.split()))

    def bar(self, x, y, n, colors, vert=False):
        self.bands(x, y, n, colors, not vert)

    def path(self, pts, col, width=1):
        for a,b in zip(pts, pts[1:]):
            self.line(*a, *b, col, width)

    def block(self, x, y, w, h, colors='vkgit'):
        edge, shade, face, bevel, shine = colors
        self.r(x, y, w, h, edge)
        self.r(x+1, y+1, w-2, h-2, shade)
        self.r(x+1, y+1, w-3, h-3, face)
        self.vl(x+1, y+1, h-3, bevel)
        self.hl(x+1, y+1, w-3, bevel)
        self.vl(x+1, y+1, min(h-3,4), shine)
        self.hl(x+2, y+1, min(w-4,4), shine)

    def shade(self, x, y, w, h):
        self.remap(x,y,w,h,SHADOW)

    def cast(self, x, y, w, distance):
        self.poly([(x,y),(x+w,y),(x+w+distance,y+4),(x+3,y+4)],
                  lambda i,j,col: SHADOW.get(col))
        self.hl(x,y,w+4,'v')


def weave(c, x, y, w, h, step, depth, warp, weft, perspective=False):
    """Shadow at each turn where a strap dives under its neighbour."""
    for j in range(h):
        for i in range(w):
            a,u = divmod(round((i-w/2)/(1+j/90))+w//2 if perspective else i, step)
            b,v = divmod(j, depth)
            across = (a+b)%2
            ramp = weft if across else warp
            along, side, length, width = (u,v,step,depth) if across else (v,u,depth,step)
            index = 1 if along < 2 or along == length-1 else 2
            if side == 0:
                index += 1
            elif side == width-1:
                index = 0
            elif side == width-2 or (along == 2 and side < width//2):
                index -= 1
            c.p(x+i, y+j, ramp[index])


def comb(c,x,y,n,up=False,pitch=9):
    c.bar(x,y,n,'vtigiigkv')
    for i in range(x+2,x+n-3,pitch):
        c.bar(i,y-6 if up else y+7,7,'itggkv',True)
        c.tile(i,y+1,'gkkgi kkkki ttggi igggi gkkki')
        c.hl(i+1,y+6,3,'k')


def strip(c,x,y,h):
    c.bar(x-5,y-2,h+4,'vgtigctwwwwctigkv',True)
    for j in (y-3,y+h//2,y+h-3):
        c.block(x-6,j,19,6,'kgitw')
        c.tile(x-3,j+2,'gik..ttttt..gik')
    for j in (y+h//4,y+h*3//4):
        c.tile(x-5,j,'ittggi.....iggtti giiigg.....ggiiig')
    for j in (y+6,y+h//2+7):
        c.vl(x,j,h//2-10,'w')
        c.vl(x+6,j,h//2-10,'w')


def deck(c, y):
    weave(c,0,y,216,240-y,16,7,'kbmp','kbsl',True)
    c.remap_fn(lambda x,j: j>=y and x < 52+(j-y)*2, LIGHT)
    c.remap_fn(lambda x,j: j>=y and x > 132+(j-y), dict(PINK='MAGENTA',MAUVE='GUNMETAL',ORCHID='MAUVE'))
    for j in range(y+4,237,7):
        for x in range(3,216,4):
            c.hl(x,j,2,'b' if x<130 else 'k')
    c.bar(0,y-5,216,'vigtgkv')
    for x in range(4,216,18):
        c.tile(x,y-4,'gtiik kgggk')
    for x in range(128,216,16):
        for y0 in range(y+6,237,7):
            dx=round(x+(x-108)*(y0-y-3)/90)
            c.tile(dx,y0,'kggkk kkkgk bggkk')
    c.bar(0,237,216,'kgv')
    for x in range(0,216,17):
        c.tile(x,237,'iikk itig gkkg')


def wall(c):
    weave(c,0,0,216,225,16,16,'kbsb','kggi')
    for x in range(6,216,16):
        c.bar(x,0,210,'kb',True)
    for y in range(6,206,16):
        c.bar(0,y,216,'kb')
        for x in range(6,216,16):
            c.tile(x-1,y-1,'kggk kggk')
    for x in (2,12,38,64,151,180,199):
        c.bar(x,0,218,'kmmbv',True)
        for j in range(x%39,207,39):
            c.block(x-2,j,9,8)
            c.tile(x,j+3,'kggkv tttig')
    for y in (8,49,108,154):
        c.bar(0,y,216,'kgigkk')
        for x in range(8,216,12):
            c.hl(x,y+1,6,'k')
    c.remap_fn(lambda x,y: x>126 or y<27, dict(IRON='GUNMETAL',MAUVE='BERRY'))
    c.remap_fn(lambda x,y: x<51 and 36<y<207, LIGHT)


def spool(c,x,y,pale=False):
    c.tile(x,y,'..ttt.. .wwti.. ittiitg vkgggkv .qpmpb. .pppmb. .qpppb. .pppmb. .qpmpb. .mppmb. tiiiigk kggggkv')
    if pale:
        c.remap(x,y,7,12,dict(BUBBLEGUM='BONE',PINK='PALE',MAGENTA='CHALK',BERRY='GUNMETAL'))


def mug(c,x,y):
    c.tile(x,y,'vtttttv. wkkkkcvg wtccctww wtttti.g wtittigg ttiiiik. .gkkkv..')


def pad(c,x,y,n):
    c.block(x-1,y+6,n*10+3,10)
    for i in range(n):
        u=x+i*10
        c.tile(u,y,'..pppppp.. .qqpppppm. qppppppppm pppmmppppm pppmbmppmm mppmmppmmm mmmmmmmmbb bmmmmmmbbb kbbbbbbbbk')
    for u in (x+2,x+n*10-6):
        c.bar(u,y+13,8,'kitgkv',True)
        c.tile(u-1,y+19,'iggggkv vkkkkkv')
    c.cast(x,y+21,10*n,23)


def mending_lamp(c,x,y,flip):
    c.path([(x-14*flip,y+31),(x-14*flip,y+8),(x-5*flip,y-4),(x,y-4),(x,y)],'v',4)
    c.path([(x-14*flip,y+31),(x-14*flip,y+8),(x-5*flip,y-4),(x,y-4),(x,y)],'t',2)
    c.block(x-14*flip-2,y+6,7,7)
    c.tile(x-6,y,'....vttigkv... ...vwtiiigkv.. .vwtitiiiggkv. vttiiiiiggggkv kwwwwwwwwwwwtk .cwwhhhhhhwct.')


def quilt_block(c,x,y):
    # Rotated half-square triangles. Four pale pairs of chevrons meet
    # around the central sawtooth block. A split square is still on the pins.
    pattern = ['mpmbpbmpm','pbqmbmqbp','mpQmbmQpm','bmqWqWqmb','pbBqpqBbp',
               'bmqWqWqmb','mpQmbmQpm','pbqmbmqbp','mpmbpbmpm']
    ramps = dict(m='bbmp',p='bmpq',b='kbsb',q='mpqw',w='lawh')
    for j,row in enumerate(pattern):
        for i,key in enumerate(row):
            u,v=x+12*i,y+12*j
            for dy in range(12):
                for dx in range(12):
                    a=11-dx if i>4 else dx
                    b=11-dy if j>4 else dy
                    k=key.lower()
                    if key=='Q':
                        k='w' if a>=b else 'm'
                    if key=='W':
                        k='w' if a+b<11 else 'p'
                    if key=='B':
                        k='p' if (a>=b if i==4 else b>=a) else 'b'
                    if i==j==4 and abs(dx-5)+abs(dy-5)<4:
                        k='m'
                    s=2
                    if dx==0 or dy==11: s=0
                    elif dx>=10 or dy==10: s=1
                    elif dx==1 or dy==0: s=3
                    elif (dx==5 and dy%4<2) or (dy==6 and dx%4<2): s=1
                    elif (i+j)%3==0 and dy in (3,4) and dx<8: s=3
                    col=ramps[k][s]
                    if dx==0 or dy==11:
                        col='s' if k in 'wpq' else 'k'
                    if i%2==j%2 and dy<8 and dx in (3,7):
                        col=ramps[k][min(3,s+1)]
                    c.p(u+dx,v+dy,col)
    c.remap_fn(lambda i,j: x<=i<x+20+(j-y)//5 and y<=j<y+108, dict(LIGHT,BUBBLEGUM='PALE'))
    # Frame casts an angular shadow across the far margin.
    c.remap_fn(lambda i,j: x<=i<x+108 and y<=j<y+108 and
               (i>x+89+(j-y)//7 or j<y+3+(i-x)//16), SHADOW)
    for dy in range(2,108,4):
        for dx in range(11,108,12):
            c.vl(x+dx,y+dy,2,'l' if dx<90 else 's')
    u,v=x+72,y+72
    c.r(u,v,12,12,'k')
    for a in range(0,12,3):
        c.vl(u+a,v,12,'m')
        c.hl(u,v+a,6+a//3,'p')
    c.tile(u-1,v+5,'..qq....... .qppq...... .ppppq..... qpppppq.... mmmppppq... bmbmbmbmq..')
    c.line(u+6,v+6,u+14,v-5,'w')
    c.tile(u+13,v-7,'.ww w.g wg.')
    c.path([(u+15,v-6),(u+18,v-4),(u+18,v+12),(u+24,v+16),(u+28,v+16)],'q')


def quilt():
    c=Yard(216,264,'SOOT')
    wall(c)
    # Suspended loft, reels in the upper racks and a pair of load straps.
    for x in (42,152):
        c.bar(x,0,205,'vqpmmmbbkv',True)
        for j in (13,54,121,169):
            c.block(x-2,j,14,10)
            c.bar(x,j+3,10,'kpmmb')
    for x in (57,86,116,131):
        c.bar(x,0,37,'ksbbk',True)
        c.block(x-2,20,9,16)
    comb(c,33,31,141)
    for x in range(8,216,34):
        c.block(x,7,18,9)
        c.tile(x+3,10,'ggkkkkgkggkk tggiiiggiigg iggkkkggkggg')
    for x in (2,12,38,64,151,180,199):
        for y in (22,49):
            c.tile(x-1,y,'ggkggg itttig kgggkk')
    for x in (4,74,167):
        for i in range(4 if x!=74 else 7):
            spool(c,x+8*i,44,i%3==1)
        c.bar(x-2,56,38 if x!=74 else 61,'itgkkv')
    c.remap(0,0,216,61,dict(PALE='PEWTER',PINK='MAGENTA',BUBBLEGUM='ORCHID',PEWTER='IRON'))
    for x in (166,201):
        c.bar(x,62,129,'vkgigkv',True)
    for y in (79,109,139):
        for i in range(3):
            spool(c,174+9*i,y-12,(i+y)%4==0)
        c.bar(169,y,34,'tigkkv')
    c.remap(163,63,53,128,dict(PALE='PEWTER',PINK='MAGENTA',BUBBLEGUM='ORCHID',PEWTER='IRON'))
    strip(c,22,70,113)
    deck(c,210)
    # Stretcher, with square pins, lacing and a folded return at the foot.
    for x in (44,161):
        c.bar(x,66,147,'vwtiggkgkv',True)
        c.block(x-2,206,14,8)
        c.cast(x,214,11,19)
    for y in (66,183):
        c.bar(43,y,130,'vtiigkkigv')
        for x in range(48,170,9):
            c.tile(x,y+2,'kgi tig gkv')
            c.bar(x,y+6 if y==66 else y-3,6,'tgb',True)
    quilt_block(c,54,75)
    for y in range(82,181,12):
        for x in (46,160):
            c.tile(x,y,'...ttti.. .igkkki.. wtcmmmtig .ggkkkg..')
    c.bar(61,179,96,'pqpppmmmbbk')
    for x in range(62,157,8):
        c.tile(x,179,'mq.. pm.. .b.. .bp. .mm. .bm. ..b. ..k.')
        c.bar(x+2,188,3+(x%3),'mb',True)
    mending_lamp(c,59,124,1)
    mending_lamp(c,152,99,-1)
    for x,y in ((55,130),(148,105)):
        c.poly([(x-1,y),(x+12,y),(x+24,y+19),(x-3,y+19)],lambda i,j,a: LIGHT.get(a))
    # The cloth is warm. One old grey cat asleep on the folded part.
    c.tile(89,167,'''
        ...v.......v....vvvvvvv.......
        ..vgv.....vgv.vgtttiiigvv.....
        ..vitvgggvtigvttwtiitigigv....
        ..vittwttttigttttiiigiiiggv...
        ..vttttwtttigtiitiiigiiiigv...
        ..vwiittiittigtgiitiiiigiigv..
        .vwtvvtwtvvttigigiiiiigiiigv..
        .viwwwbwwttiiigiiiiggiiiggv...
        .vgiwwwwtiiggkkkkkgggggggv....
        .vtwwtttwttigtttiiiiiiiiggv...
        vwtwittwttiigtgggggggggggv....
        .vgggkkggggkvvvvvvvvvvvvv.....
    ''')
    for x in (57,131):
        c.bar(x,184,30,'wtigkv')
        spool(c,x+1,172,x==57)
    mug(c,141,177)
    # Open shears, two needles stuck through a cushion.
    c.tile(68,178,'...tt...tt... .vt..t.t..tv. .vttttgttttv. ....igtg..... ..twwigwwttti twti.....iitt')
    c.shade(68,165,12,12)
    c.tile(69,166,'..w....t.. ..t...w... ...w..t... ...t.t.... ....tt.... ....ii.... ...qppp... ..qpppmm.. .qpmpmmmm. .mmmmmbbb. ..bbbbbk..')
    pad(c,48,193,4)
    pad(c,133,193,4)
    for x in (54,65,77,139,151,163):
        c.tile(x,201,'tiiik tkgig ikgig ikgik kggik vkkkv')
    c.shade(128,194,51,21)
    # Steam rising from a square tea urn on its transit crate.
    c.block(17,185,28,28,'vbgit')
    c.bar(21,186,24,'pmmb',True)
    c.bar(36,186,24,'pmmb',True)
    c.block(25,191,11,12)
    c.tile(27,194,'kgggkkv wtttiig ikkkggg .tttii.')
    c.cast(16,213,30,20)
    c.block(20,165,18,20,'kgitw')
    c.tile(19,160,'.......vttiv...... ......vkgggkv..... ...vttttttttttiv.. ..vwwtttiiiiggikv. .vkkggggggggkkkkv.')
    c.tile(35,171,'..kkgggk. ..wttttg. .wtiikkv. .igk.....')
    c.tile(24,169,'wtttiik wkkkkik wcyttik .kkkkkv ..tig.. ..gik..')
    c.tile(28,149,'..t.. .t... .t... ..it. ...t. ..t.. ..c.. .c... ..t..')
    mug(c,37,178)
    c.block(174,175,35,39)
    for x in (178,187,196):
        spool(c,x,163,x==187)
        c.bar(x,177,33,'mpmb',True)
    for y in (180,193,205):
        c.bar(175,y,32,'gitgk')
        c.block(187,y-2,9,8)
    c.shade(174,175,39,39)
    for j in (80,110,140,165):
        c.tile(200,j,'ttiiiigk igggggkk ikkkgikk ggggggkk')
    for x in (82,111):
        c.block(x,55,9,7)
    for x in (64,103,142):
        c.block(x,65,8,8)
        c.tile(x+2,68,'ggkv wtig')
    c.cast(173,214,33,24)
    c.path([(81,215),(87,218),(99,218),(102,221),(100,224),(94,224),(91,222),(88,222)],'q')
    c.tile(74,213,'titttitiiit tgppmqppmii igmpmppmptt tgbmbmmbmii igkkkkkkgit')
    return c


def skeleton(c,x,y,drop,lit=True):
    """A second hull in slings. See through the open bays between ribs."""
    for dx in (11,47):
        c.bar(x+dx,y-drop,drop+6,'gb',True)
        c.line(x+dx+1,y-drop,x+dx+6,y+4,'s')
    c.path([(x+2,y),(x+27,y-3),(x+53,y-4),(x+69,y+3),(x+51,y+11),
            (x+14,y+14),(x+1,y+11),(x+1,y)],'k',2)
    c.path([(x+2,y),(x+27,y-3),(x+53,y-4),(x+69,y+3)],'i')
    c.path([(x+2,y+6),(x+65,y+4)],'g')
    c.path([(x+5,y+12),(x+14,y+14),(x+52,y+11),(x+68,y+4)],'i')
    for j in range(9):
        u=x+8+6*j
        v=y-min(4,(j+2)//2)
        c.path([(u,v),(u+2,v+3),(u+2,v+12),(u,v+15)],'k',2)
        c.path([(u,v),(u+1,v+3),(u+1,v+11),(u,v+14)],'i')
        c.vl(u,v+3,4,'g')
        c.hl(u,v+1,2,'t')
    for dx,dy,w,h in ((1,1,8,10),(10,0,5,6),(16,-1,6,5),(23,-2,6,3),
                      (11,8,12,5),(24,7,5,6),(30,8,6,4),(44,-4,9,4),(51,-2,6,9)):
        c.r(x+dx,y+dy,w,h,'i' if dy<6 else 'g')
        c.hl(x+dx,y+dy,w,'t' if dy<6 else 'i')
        c.vl(x+dx+w-1,y+dy+1,h-1,'g' if dy<6 else 'k')
    c.tile(x-3,y+2,'igtigk iggkgk tkkgki giiiit ggggki tkkgki iggkgk igtigk')
    c.poly([(x+58,y-2),(x+70,y+3),(x+57,y+10)],'g')
    c.line(x+57,y-2,x+68,y+3,'t')
    c.hl(x+57,y+3,9,'k')
    c.tile(x+18,y-6,'..ittttitii. .iggggkgkggg igkkkkkigkii ttitiiiiiigg')
    for dx,dy in ((12,0),(48,-3)):
        c.bar(x+dx+4,y-drop,drop+16+dy,'kmb',True)
        c.tile(x+dx+3,y+dy-5,'ttiig igkgk kgggk')
        c.tile(x+dx+3,y+dy+13,'titig igggk kkkkk')
        c.line(x+dx,y+dy+14,x+dx+5,y+dy+16,'b')
    if not lit:
        c.shade(x-3,y-6,74,24)


def steam(c):
    # Wind-torn billows. Broken ice edges, dark lanes and ragged fringes.
    from math import hypot, sin
    for x in range(44,154):
        for y in range(8,89):
            u=x+sin(y*.45)*2+sin(x*.8+y*.3)
            v=y+sin(x*.35)*2+sin(y*.7+x*.7)
            d=max(r-hypot(u-a,(v-b)*1.35) for a,b,r in (
                (55,58,14),(70,49,18),(84,40,16),(98,34,21),
                (117,28,16),(128,36,8),(78,60,8),(104,21,12)))
            if d>0:
                k='d'
                if 4<d<9 and v<49 and x>73: k='T'
                if 7<d<9 and v<40 and 89<x<115: k='f'
                if d>11 and v>26 and x<101: k='v'
                if 11<d<15 and v>33 and 69<x<96: k='f'
                if 13<d<15 and v>33 and 79<x<96: k='u'
                if d<2 and (x+y)%2: continue
                c.p(x,y,k)
    c.tile(88,38,'...uu... ..uzuu.. .uzzuf.. .ufuf... ff......')
    for x,y in ((59,25),(75,15),(92,64),(139,46),(126,15),(117,51),(66,71),
                (112,89),(80,84),(144,75),(79,29),(101,53),(139,21),(106,13)):
        c.p(x,y,'t' if x%2 else 'f')


def wheel(c,x,y,r):
    for j,k in enumerate('vitgk'):
        c.ell(x+.5,y+.5,r-j,r-j,k)
    for dx,dy in ((0,1),(1,0),(1,1),(-1,1)):
        length=(r-3 if dx*dy==0 else (r-2)*7//10)
        c.line(x-dx*length,y-dy*length,x+dx*length,y+dy*length,'i',2)
    c.block(x-4,y-4,10,10,'vkgit')
    c.tile(x-2,y-2,'ittig tigkk igkkg kgggk vkkkv')
    c.tile(x-r,y-3,'..wti .wti. .wtg. .ctg. .ctg. .ti..')
    c.tile(x+r-5,y-4,'vttigk wttigg tiiggv ikkggv gkkkv.')


def foundry(c):
    # Paint in local coordinates, lifting the nose one pixel per ten.
    ship=Yard(148,68,None)
    ship.poly([(25,40),(8,8),(20,8),(62,36)],'v')
    ship.poly([(25,38),(10,9),(19,9),(55,34)],'o')
    ship.path([(10,9),(19,9),(41,23)],'O',2)
    ship.path([(14,16),(23,16),(32,22)],'w',2)
    ship.tile(17,20,'rrooorrr .rrooorrr .rrroooor ..rrrrroo')
    ship.bar(66,6,16,'viigk',True)
    ship.tile(53,6,'........pttttk ..pppppqqpmmbk mmmmmmbmbbbbk. bbmbbb........')
    ship.tile(66,4,'.tt. iwyt kggg')
    ship.block(75,12,14,7)
    # Upper and lower chines, chipped ceramic belt, panel lines.
    for x in range(17,144):
        aft=max(0,52-x)
        nose=max(0,x-98)
        a=16+aft*2//5+round(23*(nose/45)**1.45)
        b=58-aft//3-round(17*(nose/45)**1.55)
        for y in range(a,b+1):
            k='vHGGGOOOOOOOOOOooooooorrrrkkv'[round(28*(y-a)/(b-a))]
            if y in (40,41,42) and a+1<y<b-2: k='wct'[y-40]
            if (x-y//6)%18==3 and a+2<y<b-2:
                k=dict(G='O',O='o',o='r',r='k',w='t',c='i').get(k,k)
            if y==b-2: k='b'
            if y==b-1: k='m' if x<65 else 'r'
            ship.p(x,y,k)
    # Bridge with three sloping panes reflecting the strip.
    ship.poly([(82,21),(87,14),(103,14),(118,21),(137,37),(91,37)],'v')
    ship.path([(86,18),(89,15),(103,15),(116,21),(135,36)],'O',2)
    ship.bar(87,18,25,'Gor')
    for x,run in ((87,5),(98,7),(109,12)):
        ship.poly([(x,22),(x+9,22),(x+run+10,34),(x+run,34)],'d')
        ship.line(x,22,x+7,22,'f',2)
        ship.line(x+1,22,x+run//2+2,27,'u',2)
        ship.line(x+4,22,x+run//2+4,26,'z')
        ship.line(x+run+1,32,x+run+7,32,'f')
    ship.path([(92,36),(128,36),(136,40)],'r',2)
    ship.hl(92,36,33,'O')
    ship.tile(128,38,'OGOo.. OOOOor .ooOGOo .rooOOO ..rrrooo')
    for x in (62,80,98,115):
        ship.tile(x,45,'oooooor. rrrrrrrk .ooooorr ..rrrork ...rrrrk')
        ship.tile(x+1,40,'wwc. ctic .iit')
    ship.block(65,25,21,25,'vroOG')
    ship.block(68,27,15,22)
    ship.tile(70,29,'itttttttig wzuuuuuudg tfzufffddg ifffuddddg iggggggggk gkkkkkkkgg')
    ship.tile(79,39,'kkk wwt iig gkg')
    for y in (30,41):
        ship.tile(66,y,'wti tgk')
    ship.tile(73,20,'OOGHGGGOO. ooooooooOr rrrrrrrrro')
    ship.tile(102,44,'OO. OO. OOo .oo .rr')
    # Split engine bell and gold spine.
    ship.block(11,26,49,23,'vroOG')
    ship.block(3,29,39,17)
    for x in (3,9,15,21,27,33):
        ship.bar(x,29,17,'tigkk',True)
        ship.tile(x,30,'wwt wti tig igk')
        ship.tile(x,41,'gig igk gkg kbb')
    ship.bar(1,36,54,'vHGOrk')
    for x in (6,29,52):
        ship.tile(x,35,'vttigv wtiigk tiiigk igigkk gggkkk gkgkkk vkkkvv')
    for y in (15,45):
        for j,k in enumerate('vFne'):
            ship.chamfer(24+j,y+j,35-2*j,17-2*j,max(0,4-j),k)
        ship.bar(28,y+2,25,'FFnn')
        ship.bar(27,y+12,28,'nnnee')
        for x in range(30,47,4):
            ship.bar(x,y+6,6,'nev',True)
            ship.hl(x,y+6,2,'F')
        ship.tile(25,y+3,'..wwF .wFFn wFnnn tFnne tFne. iFne. iFne. iFne. .ne..')
        ship.tile(50,y+3,'wFn.. Fnnn. nneen .neee .nee. .nee. .nee. .nen. .nnn. .eee.')
        ship.tile(31,y+1,'wzFFFnnnnn ...FnnFFnn')
    for y,row in enumerate(ship.a):
        for x,col in enumerate(row):
            if col: c.p(31+x,120+y+(78-x)//10,col)
    c.r(124,161,9,7,'o')
    letters(c,125,162,'07','v')


def arc(c,x,y):
    c.tile(x-6,y-5,'....X.....y.. .....y...X... ....X.y.y.... .....XyX..... ...XXyzyyXX.. XyyyzzwwzyyyX ....yyzyXX... ...X.yXy.y... ..y..X..y.... .....y.......')
    for dx,dy in ((-7,-7),(-4,5),(7,3),(5,-8),(-11,-2),(9,-3),(3,7)):
        c.p(x+dx,y+dy,'y')
        c.p(x+dx+1,y+dy+1,'A')


def loom():
    c=Yard(216,264)
    wall(c)
    # Only the square cutout is open to live traffic.
    c.r(54,9,100,100,'v')
    steam(c)
    c.bar(51,4,107,'kbgigkg')
    c.line(55,35,83,10,'g')
    c.line(151,40,120,9,'g')
    skeleton(c,78,66,58)
    for x in (90,126):
        c.bar(x,9,52,'gi',True)
        c.tile(x-1,32,'giig titg gkkg')
    for x in (54,151):
        c.bar(x,0,110,'igkig',True)
    c.bar(58,84,93,'ggk')
    c.bar(58,88,93,'kgk')
    for x in range(59,151,12):
        c.tile(x,84,'igggk gkkgk .igk. .kgk. .kkk.')
    for x in (66,140):
        c.vl(x,11,73,'g')
    # Nested, staggered heddles on sliding straps.
    for x in (6,29,41,166,196,207):
        c.bar(x,0,197,'vpmmbbk',True)
    for x,y in ((1,24),(154,41),(11,64),(162,81)):
        comb(c,x,y,46)
        c.bar(x+5,y-13,35,'kgigvk')
        for a in range(6):
            c.bar(x+7+6*a,y-8,8,'igk',True)
        c.shade(x,y-13,46,28)
    for x in (23,184):
        wheel(c,x,48 if x<50 else 65,18)
        c.bar(x-2,70 if x<50 else 85,42,'gmmk',True)
    c.remap(155,0,61,109,dict(PEWTER='IRON',IRON='GUNMETAL',PINK='MAGENTA'))
    for x in (6,29,41,166,196,207):
        for y in (6,52,91):
            c.block(x-1,y,10,8)
            c.tile(x+1,y+2,'gkkggi iggggi gmpmbi')
    c.remap_fn(lambda x,y: x<52 and y>14 and y<98, LIGHT)
    for x in range(0,216,12):
        c.bar(x,107,96,'kgk',True)
    for y in range(115,208,12):
        c.bar(0,y,216,'gkv')
    # Lifted comb and parted warp, fanned into side tensioners.
    for x in range(40,181,9):
        u=x-38 if x<110 else x+36
        c.line(x,110,u,149,'b',3)
        c.line(x,110,u,149,'m')
    for x in range(31,190,9):
        c.bar(x,88,16,'kbmk',True)
        c.tile(x-1,92,'giigg itkkg itbkg ggggk')
    comb(c,23,101,172)
    for x in (0,184):
        c.bar(x,97,112,'kgigkmbbkgkkgigigkgigmbbkgik',True)
        for y in range(115,182,10):
            c.bar(x,y,32,'ggigkk')
            c.bar(x,y+1,22,'pmb')
    c.shade(112,99,104,101)
    c.remap(0,111,112,89,dict(SOOT='VOID',IRON='GUNMETAL'))
    for x in range(40,181,9):
        dx=-1 if x<110 else 1
        c.line(x+1,114,x+1+dx*19,133,'p' if x<110 else 'm')
        c.tile(x+dx*7,118,'kkk iii tig ggk')
    c.remap_fn(lambda x,y: x<56+(y-100)//6 and 98<=y<=200,LIGHT)
    strip(c,21,85,101)
    for x in (61,172):
        c.bar(x,86,39 if x==61 else 50,'itk',True)
        c.tile(x-2,122 if x==61 else 134,'gttig gkgig .iti. ..i.. ..ti. t.ti. itt..')
    # Half-closed weave. A service walk lies immediately below it.
    weave(c,19,178,183,25,12,8,'kmpq','vbmp')
    c.shade(141,181,75,21)
    for x in (38,50,62,147,159,171):
        u=x+13 if x<80 else x-14
        c.line(x,159,u,183,'b',4)
        c.line(x,159,u,183,'m',2)
    foundry(c)
    for x,y in ((69,182),(150,168)):
        c.bar(x,y,16,'vpmmbk',True)
        c.block(x-2,y-2,10,7)
        c.tile(x,y,'gkwtik kggigk')
    # A loose armour plate being welded in the next square.
    c.block(177,158,32,29)
    c.tile(179,161,'wttttttttggik tiigggkkkgkig iggkkgitiikii')
    c.path([(199,148),(195,151),(181,151),(179,158)],'g',3)
    c.path([(199,148),(195,151),(181,151),(179,158)],'t')
    c.bar(180,172,25,'tiggkg')
    c.block(187,164,17,8,'kgitw')
    for x in (181,193,200):
        c.tile(x,179,'kgggi tiigk igggg kggig')
    c.bar(178,159,14,'TTAf',True)
    arc(c,181,157)
    comb(c,10,199,205,True)
    deck(c,219)
    c.bar(0,206,216,'gikgigik')
    for x in range(4,216,18):
        c.bar(x,205,13,'itgk',True)
        c.tile(x+5,207,'kgkgkkgigk ggiikgkkkg')
        c.tile(x-1,214,'ttiigk gkkggk giiigk')
    wheel(c,26,198,15)
    c.remap(0,177,53,40,LIGHT)
    wheel(c,194,199,14)
    # Cable splicer, clamps, a pair of protective lenses left on the case.
    c.cast(75,228,34,22)
    c.block(77,211,32,17,'vkgit')
    c.bar(79,216,28,'vgpbk')
    for x in (80,100):
        c.block(x,214,6,10)
    c.tile(86,208,'..iiigggig.. .vkkkkkkkkg. titit..ititi izufdkidufdg ifdfdkigfddg .iiiikkgigg.')
    c.path([(106,222),(119,222),(121,227),(135,227),(138,223)],'v',3)
    c.path([(106,222),(119,222),(121,227),(135,227),(138,223)],'i')
    c.tile(136,220,'..igggiii .ttgitwtg viggigigg kkggkkggg ..gggigi.')
    return c


def pulley(c,x,y):
    c.tile(x,y,'''
        ..vttttgv.. .vwtiiiigv. vwtggkkgigv vtigttikigv vigtiigkkgv
        viktiiikigv viggggkkiiv .giikkgiig. ..giiiigg.. ...vkkkv...
    ''')


def drawer(c,x,y,n,opened):
    # Each drawer rides on a pair of telescoping slides. Opening the
    # lower ones reveals the bins and the cables hooked to the front lip.
    c.r(x,y,32,32,'k')
    c.bar(x+1,y+1,30,'vggik')
    for i in (2,24):
        c.bar(x+i,y+6,25,'giigk',True)
    if opened:
        dx=-opened
        dy=opened+4
        c.poly([(x,y+3),(x+31,y+3),(x+31+dx,y+dy+3),(x+dx,y+dy+3)],'g')
        c.poly([(x+32,y+3),(x+32+dx,y+dy+3),(x+32+dx,y+dy+30),(x+32,y+30)],'k')
        for i in (0,11,25):
            c.line(x+31,y+4+i,x+31+dx,y+4+i+dy,'t' if i==0 else 'i',2)
        for i in (2,27):
            c.line(x+i,y+5,x+i+dx,y+dy+3,'t',2)
        for i in (4,14,21):
            c.tile(x+i-3,y+6,'..tigk. .wtiigk wtikgig tiikggk kgiiigk .ikkgk.')
            c.tile(x+i-6,y+10,'.tggig. twtikg. iggigk. vkggkv.')
        x+=dx
        y+=dy
    c.bar(x+1,y+2,30,'vitigkvgggggggggggggggiikgigg')
    for a in (1,27):
        c.bar(x+a,y+3,26,'kitg',True)
        for b in (4,13,24):
            c.tile(x+a,y+b,'tigk gkgk kigg')
    c.bar(x+4,y+26,23,'gik')
    for a in (7,19):
        c.tile(x+a,y+2,'gggik iiiit iiiig tttik kkggg')
        c.tile(x+a,y+25,'tkigg gkgki iiigk gkgki kitig ttkgg')
    # Stencil and hand pull sit in a single pressed recess.
    c.bar(x+4,y+6,23,'tggggggggggggg')
    for i in (4,25):
        c.bar(x+i,y+6,14,'ikg',True)
    c.bar(x+8,y+7,16,'kiiiiiiiiiig')
    c.bar(x+15,y+6,13,'kk',True)
    letters(c,x+9,y+7,f'{n:02}','B' if opened else 'h' if n<=12 or n%4==0 else 'v',2)
    c.bar(x+5,y+19,22,'ikvvkg')
    c.tile(x+5,y+20,'tig...............tig. wtig.............wtig. tiiggggggggggggggiiig. .wttttttttttttttttig.. ..igggggggggggggggg...')
    for i in (4,25):
        c.tile(x+i,y+8,'tig gkg')
        c.tile(x+i,y+16,'tig gkg')
    c.tile(x+23,y+26,'vgik')
    for a in (2,27):
        c.tile(x+a,y+18,'ggkg ttti iigk')
    if opened:
        c.remap(x+1,y+2,30,29,LIGHT)
        c.tile(x+23,y+26,'TyXk')
        c.bar(x+3,y+4,24,'tttc')
        for i in (2,26):
            c.tile(x+i,y+1,'vkigv tiitg gkkig itigg vggkv')


def board(c,x,y):
    c.block(x,y,51,57)
    c.r(x+3,y+3,44,50,'k')
    for j,name in enumerate(('SELL','PARTS','BUY','ORE','FUEL','RATIONS')):
        v=y+6+j*8
        if j in (0,2):
            c.r(x+4,v-1,42,7,'b')
            letters(c,x+7,v,name,'B')
        else:
            letters(c,x+7,v,name,'m')
            c.tile(x+38,v,('.i... .gi.. tttig .gi.. .i...' if j==1 else '...i. ..ig. gittt ..ig. ...i.'))
    c.tile(x+30,y+51,'..ittgi. .vwwttci vkkkgggg')


def gear(c,x,y):
    c.tile(x,y,'''
        .....vtigk..... ..vigvtwigvgi.. .vtwtitiiiitig. .giitwwttttigk.
        ..itwiggggtiik. vwtwigkkkkgtigv tiwtikv..kgtitg gittiik..kgiigg
        vtiwigkkkkgtigv ..itigggggiggk. .vtiiiiiiiiigk. .giigtiggigggk.
        ..vkgvtigkvkk.. .....vggkv.....
    ''')


def trolley(c,x,y):
    for i in (4,32):
        pulley(c,x+i,y+38)
    c.cast(x+3,y+47,42,25)
    for a,b in ((1,17),(23,17),(11,0)):
        u=x+a
        v=y+b
        c.block(u,v,22,19,'vkgit')
        c.bar(u+2,v+3,18,'igk')
        for i in (4,14):
            c.bar(u+i,v,18,'mpmb',True)
            c.tile(u+i,v+7,'tiig ikkg giig')
        c.tile(u+8,v+9,'wtik wtik tggg')
    c.path([(x+1,y+32),(x+1,y+5),(x-7,y+5)],'g',4)
    c.path([(x+1,y+32),(x+1,y+5),(x-7,y+5)],'w')
    c.bar(x-1,y+35,49,'vtiigkk')
    for i in (2,34):
        c.tile(x+i,y+35,'ggggigki tittttig kiggiigk .ggggkk.')
    c.tile(x+20,y+35,'vttiiigv wtgkggtk itgmpmik kgigggkk vkggggkv')


def drawers():
    c=Yard(216,264,'SOOT')
    wall(c)
    for x in (20,77,147,188):
        c.bar(x,0,198,'vpmmbbk',True)
    for x in (157,171,187):
        c.bar(x,0,140,'gikk',True)
        for y in (17,68):
            pulley(c,x-4,y)
    wheel(c,178,47,20)
    c.remap(156,0,60,104,dict(IRON='GUNMETAL',PEWTER='IRON',PINK='MAGENTA'))
    # Square strapped bank. The upper rows recede into unlit storage.
    opened={12:6,15:7,23:11}
    for j in range(6):
        y=-34+36*j
        for i in range(4):
            x=13+36*i
            n=4*j+i+1
            drawer(c,x,y,n,0)
            c.bar(x-4,y-4,36,'pmbk',True)
            c.bar(x-4,y-4,36,'mpmb')
            c.tile(x-5,y-5,'tiiggk gpmmbk gmpiig tpmgig gbbgig kkkkkk')
    c.bar(153,0,183,'kpmmbvk',True)
    c.remap(0,0,155,71,dict(PEWTER='IRON',IRON='GUNMETAL',GUNMETAL='SOOT',SOOT='VOID',VOID='BERRY',PINK='MAGENTA'))
    c.remap(0,0,155,35,dict(IRON='MAUVE',MAGENTA='BERRY'))
    c.remap_fn(lambda x,y: 0<=x<94+(y-110)//3 and 70<=y<179,LIGHT)
    c.remap_fn(lambda x,y: x>126 and y>=72 and y<179,dict(PEWTER='IRON',IRON='GUNMETAL',GUNMETAL='SOOT',SOOT='VOID',VOID='BERRY'))
    for j in range(5):
        y=2+36*j
        for i in range(5):
            x=9+36*i
            c.bar(x-1,y-3,36,'gpmmbg',True)
            c.bar(x-1,y-5,36,'gpmmbg')
            c.tile(x-2,y-6,'gttiiigk ikkkgggk igpmmggi ttppmmig igpmmggk ikkkgiik gggggkkk')
            if j<2 or i>3: c.remap(x-2,y-6,8,36,dict(PINK='ORCHID',PEWTER='IRON'))
            if i<2 and j>1: c.remap(x-2,y-6,8,36,LIGHT)
    for y in range(14,179,36):
        for x in (9,45,81,117,153):
            c.tile(x-1,y,'iiggig ipmmbg ibbbgi gttgig')
    # A deep cast shadow under each projecting bin.
    for n,d in opened.items():
        x=13+(n-1)%4*36
        y=-34+(n-1)//4*36
        c.shade(x+6,y+12,37,26+d)
        c.shade(x-d,y+30+d,37,8)
        drawer(c,x,y,n,d)
        for a in (4,28):
            pulley(c,x+a-5,y-9)
            c.line(x+a,y-2,x+a-d,y+d+7,'k',2)
            c.line(x+a,y-2,x+a-d,y+d+7,'p')
            c.tile(x+a-d-1,y+d+4,'gttig itgig gkgik igggk')
        if n==12: c.shade(x-d,y,39,45)
    strip(c,14,49,135)
    deck(c,216)
    c.block(37,181,122,32)
    c.bar(65,182,16,'ictwwtig')
    c.bar(99,182,9,'ictwwtig')
    c.bar(43,189,106,'kggggkkk')
    c.bar(49,196,97,'igkgv')
    c.bar(44,202,109,'igggkk')
    # Sorting comb with three missing bolts.
    for i in range(5):
        x=111+7*i
        c.bar(x,177,12,'igtigk',True)
        if i not in (1,3,4):
            c.tile(x+2,175,'tttwiig gwtttig giiiggk ..tig.. ..iig.. ..ggk..')
    c.bar(109,186,38,'wtigkk')
    # Delivery chute and its shallow tray. The loose gear leans on a bolt.
    c.block(69,192,68,16)
    c.r(73,195,59,9,'v')
    c.bar(65,202,73,'igkkkv')
    c.block(63,205,76,11)
    c.cast(63,216,75,23)
    c.bar(66,206,69,'twiiig')
    c.bar(83,208,36,'pmb')
    for x in (66,125):
        c.tile(x,206,'igggkkgii wtttitiii ikkgiigkg gggggiggg')
    gear(c,88,192)
    c.remap(67,186,70,29,LIGHT)
    c.tile(106,198,'...twi.......... ...witg...t.i.t. ...tiiwwttwtwtwt ...ittigigigigig ...tigkkkkkkkkkk ...ggkv.........')
    # Card punch, partly filled card still protruding.
    c.block(142,168,47,49)
    c.block(146,172,37,23,'vkgit')
    c.bar(150,178,29,'igvvki')
    c.tile(153,179,'vttttttttttttttv .wwwwwwwwwwwwwc. .wtwtwtwwtwtwtc. .wgwgwgwwgwgwgc. .wwwwwwwwwwwwwc. .wgwgwgwgwwwgwc. .wwwwwwwwwwwwwc. .tttttttttttttc.')
    c.tile(173,187,'ggkkg tiyXk tgyXk gggkk')
    for x in (148,159,170):
        c.block(x,197,10,12,'vbmpt' if x==148 else 'vkgit')
    c.cast(143,217,46,28)
    board(c,151,110)
    c.shade(186,168,30,45)
    for x in (1,203):
        c.bar(x,0,216,'vgiikbmbggik',True)
        for y in range(4,211,24):
            c.block(x-1,y,14,10)
            c.bar(x+1,y+3,10,'kgkk')
            c.tile(x+2,y+2,'tig..tig ggg..ggg')
        c.shade(x-1,0,14,211)
        for y in range(9,211,24): c.bar(x-1,y,14,'gigi')
    c.bar(23,227,193,'vigiik')
    for x in range(29,215,18):
        c.tile(x,228,'igkkig itggig')
    trolley(c,18,178)
    c.remap(9,178,57,50,LIGHT)
    c.remap(19,177,44,39,dict(PEWTER='CHALK'))
    c.tile(47,183,'..wtig.. .tiiigv. .kggkkv.')
    c.tile(185,211,'kgggikk gittiig kiikkig')
    for x in (157,172,187):
        for y in (7,79):
            c.block(x-3,y,11,8)
            c.tile(x,y+2,'kkig iiig kkgg')
        c.bar(x,94,15,'vpmmbk',True)
        pulley(c,x-2,93)
    c.tile(99,221,'..tti.. .tigig. .tigig. .giiiig ..ggkk. .......')
    c.tile(110,220,'..........itttg .t.t.t.t.twtitg tiwititititttig gigigigigigiigk ..........gkkk.')
    return c


ROOMS = {
    'quilt': (quilt, [[110,232],[22,225],[44,230],[134,225],[160,231]],
              [[-1,'idle'],[1,'work'],[-1,'idle'],[1,'work'],[-1,'idle']], []),
    'loom': (loom, [[137,233],[35,231]], [[-1,'idle'],[1,'idle']],
             [[47,73,211],[117,168,211]]),
    'drawers': (drawers, [[122,234],[50,232]], [[-1,'idle'],[1,'idle']], []),
}


def rooms():
    for name,(paint,feet,crowd,lanes) in ROOMS.items():
        c=paint()
        c.r(0,240,216,24,'i')
        c.bar(0,240,216,'mpg')
        path=OUT/('stitch_'+name)
        c.save(path.with_suffix('.png'))
        meta=dict(feet=feet,crowd=crowd,lanes=lanes)
        if name=='loom':
            meta['windows']=[dict(rect=[59,11,92,73],sky=['VOID'])]
        path.with_suffix('.json').write_text(json.dumps(meta)+'\n')


# Exterior. The five openings are threaded onto the same continuous warp.
BERTHS = [(26, 28), (34, 70), (30, 112), (24, 154), (32, 196)]
INSIDE = 43


def webbing(c, x, y, cols, rows, pitch, width, bright=False):
    """Open basket weave. The edge of the crossing casts onto the lower tape."""
    warp = 'qpmmpmbk' if bright else 'pmmmbmbk'
    weft = 'pmmbmmbk' if bright else 'mbbbmbkv'
    for j in range(rows*pitch):
        b, v = divmod(j, pitch)
        for i in range(cols*pitch):
            a, u = divmod(i, pitch)
            if min(u, v) >= width:
                continue
            across = u >= width or (v < width and (a+b)%2)
            side, along = (v, u) if across else (u, v)
            col = (weft if across else warp)[round(7*side/(width-1))]
            if along == width and (a+b)%2 == int(not across):
                col = 'k' if across else 'b'
            elif width >= 6 and side == 1 and along in (1,2):
                col = 'p' if bright else 'm'
            c.p(x+i, y+j, col)


def anchor(c, x, y, length, vertical=False):
    """A hollow beam with tension keys and a toothed return."""
    def put(u, v, w, h, ink):
        if vertical:
            c.r(x+v, y+u, h, w, ink)
        else:
            c.r(x+u, y+v, w, h, ink)
    c.bar(x, y, length, 'vigkkgikv', vertical)
    for u in range(2, length-4, 6):
        put(u, 2, 3, 4, 'g')
        put(u, 2, 1, 3, 'i')
        put(u+1, 3, 1, 2, 'v')
        put(u, 7, 3, 4, 'k')
        put(u, 7, 1, 3, 'i')
        put(u+1, 7, 1, 3, 'g')
    for u in range(4, length-8, 29):
        put(u, 1, 7, 1, 't')
        put(u+1, 1, 4, 1, 'c')
        put(u+7, 5, 4, 1, 'b')


def loft(c, x, y, spans, levels, phase):
    """Workshop floors slung together, two panes to a light well."""
    w = spans*12+5
    c.r(x, y, w, levels*7+5, 'v')
    c.bar(x, y, w, 'igmb')
    for n in range(levels):
        j = y+4+n*7
        c.bar(x+1, j, w-2, 'kkkvigk')
        for a in range(spans):
            u = x+3+12*a
            c.bar(u-1, j, 6, 'gk', True)
            for i in range(3):
                k = 'ctgkwwgikkg'[(phase+5*a+2*n+i)%11]
                c.hl(u+1+3*i, j+1, 2, k)
                c.p(u+1+3*i, j+2, 'g' if k in 'ct' else 'k')
            if (a+n+phase)%4 == 0:
                c.hl(u+2, j+4, 5, 'k')
    for u in (x, x+w-4):
        c.bar(u, y-2, levels*7+8, 'imbk', True)
        c.tile(u-1, y+1, 'tiiggk igkigk giiigk')
        c.tile(u-1, y+levels*7, 'itgigk gkkkgk')


def sling(c, x, y, top):
    """The lower slip. A new bow riveted to an exposed keel, engine still out."""
    # Through the gaps, the far side of each rib is in shadow.
    for dx in (16, 57):
        c.line(x+dx-7, top, x+dx, y+8, 'b')
        c.vl(x+dx-1, top, y+9-top, 'g')
    c.path([(x,y+3),(x+15,y-6),(x+38,y-8),(x+71,y-5),(x+75,y+4),
            (x+71,y+11),(x+19,y+11),(x,y+3)], 'k', 2)
    for j in range(8):
        u = x+30+j*6
        v = y-8+j//2
        c.path([(u,v),(u-2,v+4),(u-2,y+6),(u,y+11)], 'g')
    c.bar(x+8, y+1, 70, 'igkk')
    c.line(x+24, y-7, x+73, y-5, 'i')
    c.hl(x+21, y+11, 52, 'i')
    for j in range(8):
        u = x+30+j*6
        v = y-8+j//2
        c.path([(u,v),(u+3,v+4),(u+3,y+7),(u,y+11)], 'g', 2)
        c.path([(u,v),(u+2,v+4),(u+2,y+7),(u,y+11)], 'i')
        c.hl(u, v, 3, 't')
        c.vl(u+2, v+4, 3, 't')
        c.hl(u, y+11, 3, 'g')
    c.poly([(x,y+3),(x+15,y-6),(x+31,y-8),(x+35,y+5),(x+30,y+12),
            (x+18,y+11)], 'g')
    c.poly([(x,y+3),(x+15,y-6),(x+30,y-8),(x+33,y+1)], 'i')
    c.path([(x,y+3),(x+15,y-6),(x+30,y-8)], 'c')
    c.path([(x,y+4),(x+19,y+11),(x+31,y+11)], 'k')
    c.tile(x+10,y-4,'.....ttttttttig ...igkkkkkkkggk ..igkkgkkgkkgkk ittiiiiiiiiiiig')
    c.tile(x+4,y+3,'ttiiiiiigiiiiiiiiigggg .gggggkggggkggggggkkkk ...gggkgiiiggggkkgkkkg')
    for dx, dy, w, h in ((24,-7,7,6),(31,-7,6,5),(37,-7,6,4),(26,5,13,6),
                         (40,6,6,5),(47,6,5,5),(61,-5,10,4),(66,4,7,7)):
        c.r(x+dx,y+dy,w,h,'i' if dy<0 else 'g')
        c.hl(x+dx,y+dy,w-1,'t' if dy<0 else 'i')
        c.vl(x+dx+w-1,y+dy,h,'k')
    for dx in (18,59):
        u = x+dx
        c.bar(u, top, y+14-top, 'mbk', True)
        c.line(u-8,y+10,u,y+14,'m')
        c.tile(u-1,y-10,'tiiig igkgk gkkgk')
        c.tile(u-2,y+11,'giitig immbgk kkkkkk')
        c.tile(u-2,top,'ttiiigk igkkigk .gttgk. ..igk..')


def shipyard(c):
    # Recessed net visible through the apertures. Leave the sky clear.
    for x in range(47, 256, 13):
        c.vl(x, 0, 224, 'b' if x in (60,164,229) else 'k')
    for y in range(3, 224, 13):
        c.hl(40, y, 216, 'k')
    for x,y,u,v in [(44,0,88,48),(79,94,171,0),(94,224,223,93),
                    (101,103,227,224),(167,17,256,99),(218,0,256,38)]:
        c.line(x,y,u,v,'g')
        c.line(x+4,y,u+4,v,'k')
    for x in (59, 158, 224, 247):
        c.bar(x, 0, 224, 'bbkgk', True)
    for y in (24, 75, 133, 195):
        c.bar(46, y, 210, 'bgkk')
    loft(c,125,-4,7,3,4)
    loft(c,181,43,7,2,2)
    loft(c,129,173,9,2,3)
    loft(c,86,205,6,3,1)
    webbing(c,210,-8,6,5,9,5)
    webbing(c,182,133,8,4,10,7)
    webbing(c,147,192,7,4,12,7)
    # The next row of slips, seen between uprights.
    anchor(c,178,66,80)
    skeleton(c,187,100,24)
    anchor(c,215,180,51,True)
    for j in (0,122,210):
        anchor(c,172,j,88)
    for u in (184,198,234):
        c.bar(u,122,104,'mbkg',True)
    loft(c,202,193,5,2,0)
    c.remap(155,0,101,224,dict(PALE='PEWTER',CHALK='IRON',PINK='MAGENTA'))
    # A bank of combs drawn down against broad dyed straps.
    webbing(c,147,-7,3,5,12,7)
    webbing(c,165,72,2,5,10,5)
    webbing(c,231,115,3,6,12,6)
    for x in (155,172,240):
        c.bar(x,0,224,'mbbkgk',True)
    anchor(c,163,0,224,True)
    for j in (32,116,185):
        c.tile(161,j,'tiiiiiigggk igkkkgggggk igmmmbmbbgk gkkggkkgkgk kiiigggigkk')
    for j in (22,57,86,116,176):
        c.bar(176,j,80,'mbbk')
        for x in (183,211,248):
            c.tile(x,j-1,'igggk immig kgigk')
    loft(c,172,22,4,2,1)
    loft(c,187,156,6,3,5)
    c.remap(174,0,82,224,dict(PEWTER='IRON',IRON='GUNMETAL',PALE='PEWTER',
                              CHALK='IRON',PINK='MAGENTA'))
    # Short combs interleave against the web in the next shop.
    for x,y in ((181,6),(223,39),(189,132),(226,180)):
        c.bar(x,y,34,'igkggk')
        for u in range(x+2,x+32,5):
            c.bar(u,y+4,10,'igk',True)
            c.tile(u-1,y+3,'giggk gmmgk kggkk')
            c.bar(u+2,y+9,7,'bk',True)
        c.bar(x+1,y+15,34,'gigkk')
        c.hl(x+4,y+1,6,'t')
    for x,y in ((182,45),(228,70),(203,164),(246,202)):
        c.tile(x,y,'gkkkkkkkkkg gttgtigccgk kkkkkkkkkkk')
    c.tile(217,104,'..T.. XTXX. ....X')
    # Near slips. The two builds face opposite ways and differ in plating.
    anchor(c,56,15,108)
    skeleton(c,87,54,31)
    for x in (98,134):
        c.tile(x-2,21,'tiiitg igkkig kgggkk .gigk.')
        c.tile(x-1,34,'iigg igkk')
    c.tile(109,52,'..X.. .y... XyyX. ..X.y')
    sling(c,85,151,124)
    c.tile(121,156,'...X.. .X.y.. ..yyX. .X..X.')
    for x,y in ((76,26),(147,71),(94,164),(149,138)):
        c.tile(x,y,'tiigggkk igkkikgk gggiigkk kkkkkkkk')
    # Short work platforms and their safety lines.
    for x,y,n in ((94,41,18),(128,69,25),(91,167,22),(124,138,28)):
        c.hl(x,y-3,n,'g')
        for u in range(x,x+n,4):
            c.vl(u,y-3,4,'g')
        c.bar(x,y,n,'igk')
        c.hl(x+2,y,5,'c')
        c.tile(x+n-5,y-5,'ggigk iggkk gkkgk')
    for x,y,n in ((109,22,16),(148,21,43),(91,124,40),(150,125,10)):
        c.vl(x,y,n,'i')
        c.tile(x-1,y+n-2,'gigk tigg gkig .ik.')
    c.line(82,23,96,37,'m')
    c.line(137,126,155,143,'b')
    c.tile(86,54,'tggk cttg tgkg kkkk ticg gggk')
    c.tile(92,151,'ttitiigg gkkgkkgk')
    loft(c,73,-6,4,2,2)
    loft(c,94,72,5,1,3)
    loft(c,105,102,5,2,1)
    anchor(c,73,117,88)
    anchor(c,73,172,95)
    webbing(c,65,180,6,5,11,7)
    # Load-bearing selvage. Alternate the wide bands with open squares.
    for x in (45,56,67,78):
        c.bar(x,0,224,'pmmmbbkv',True)
    for y,ny in ((-13,4),(33,2),(77,2),(133,2),(165,2),(207,2)):
        webbing(c,39,y,4,ny,11,7,True)
    anchor(c,69,0,224,True)
    for y in (16,37,82,128,167,205):
        c.tile(68,y,'ttiiiiiigggk igggkkgggkgk immpmmmbbggk iggggiiggkgk gkktggkgikkk')
    for x,y,n in ((43,19,3),(50,53,2),(35,146,3),(49,186,3)):
        loft(c,x,y,n,2,y%5)
    # The bridge behind the centre loom carries the shuttle cable.
    c.r(40,96,51,32,'k')
    webbing(c,42,95,5,3,10,7,True)
    c.bar(84,96,32,'igkgigk',True)
    for y in (96,122):
        anchor(c,39,y,52)
    for x in (93,101):
        c.bar(x,99,24,'mbk',True)
        for y in (99,120):
            c.tile(x-1,y,'tiigk immbg gkkik')
    # Cinches at the return of the broad tapes, and strands reaching
    # off the page to the next uprights.
    for x,y in ((56,5),(58,41),(60,74),(63,113),(52,138),(61,171),(60,210)):
        c.tile(x,y,'tiiiiiigk igkkkkigk igpmmbigk igpmmbigk igkkkkigk gttiiiggk')
        c.vl(x+1,y+1,4,'c')
    for x,y in ((75,1),(70,62),(82,103),(70,144),(75,192)):
        c.tile(x,y,'gitik titig iwtgk iwtgk iwtgk iwtgk iwtgk iwtgk itigk giigk kkkkk')
    c.bar(73,91,94,'tigk')
    for x in (73,156):
        c.tile(x,87,'..igggig.. ttigggiigk igggkkgigk gkiiiiikgk immmmbbmgk ggggkggigk kkgiigkkkk ..gggggk..')
    for x,y in ((80,4),(149,36),(88,132),(151,198),(166,64)):
        c.bar(x,y,12,'igk',True)
        c.vl(x,y+2,7,'c')
    # Stranded cables across the cut edge between approaches.
    for i,y in enumerate((4,48,90,132,174,216)):
        for j in (0,3):
            c.line(0,y+(-9 if i%2 else 9)+j,22,y+j,'m' if not j else 'b')
        c.bar(0,y,69,'mbk' if i%2 else 'pmbk')
        c.hl(0,y-3,54,'b')
        for x in (6+i%3*4, 37+i%2*5):
            c.tile(x,y-1,'igiiik igpmbk gkigik kgggkk')


def berth(c, front, x, y, number):
    # Back heddle. The bright outside post is behind a visiting ship.
    for u in (x-16,x-9,x-3,x+3,x+9):
        c.vl(u,y-14,29,'g' if u==x-16 else 'k')
    for j in (-9,-4,2,8):
        c.hl(x-15,y+j,28,'k')
    c.bar(x-18,y-16,33,'tiggk',True)
    c.vl(x-18,y-9,18,'c')
    c.vl(x-18,y-6,12,'w')
    c.bar(x+12,y-17,35,'vpmmbbkgigkmbbk',True)
    c.bar(x-20,y-11,22,'pm',True)
    c.tile(x-21,y+number%4-4,'tttig igkkg ipmmg ikggg giigk')
    # Stow the spare lines at alternating corners.
    for i in range(1+number%3):
        c.bar(x-13+i*3,y-11 if number%2 else y+6,6,'bk',True)
    for s in (-1,1):
        # Threads open in two fans. Just the near fan crosses a nose.
        for d in (0,4,8):
            c.line(x-12+d,y+13*s,x-16+d//2,y+5*s,'b',2)
            c.line(x-12+d,y+13*s,x-16+d//2,y+5*s,'m')
            c.line(x+1+d,y+13*s,x+12+d//2,y+4*s,'b',2)
            c.line(x+1+d,y+13*s,x+12+d//2,y+4*s,'p')
        j = y-18 if s<0 else y+12
        c.bar(x-19,j,39,'vtigkkv' if s<0 else 'vtiiigv')
        c.bar(x-12,j+2,35,'pmb')
        c.hl(x-9,j+2,11,'q')
        for u in range(x-13,x+14,4):
            v = y-14 if s<0 else y+10
            c.tile(u,v,'tig tig igk .k.' if s<0 else '.i. tig igk gkk')
        for u in (x-20,x+10):
            c.tile(u,j-1,'''
                .tttttigk. twigggiiik tigkkggigk iggpmmbbgk
                iggmmmbbgk iggkkggigk igiiiiiggk kkkkkkkkkk
            ''')
        c.tile(x-14,j+1,'tiiiiiiiiik gkkkkkkkkgk gXXgXXgXXgk kkkkkkkkkkk')
        if s>0:
            c.hl(x-13,j+3,8,'g')
            c.hl(x-12,j+3,6,'w')
        c.tile(x+5,y-10 if s<0 else y+7,
               'tigg.. .itig. ..kiig ...kkg' if s<0 else '...gig ..gitg .gtig. tigk..')
    # Bolted number plate at the near edge.
    c.block(x+11,y-7,13,15)
    c.r(x+13,y-5,9,10,'k')
    c.hl(x+13,y-5,9,'m')
    c.hl(x+13,y+4,9,'b')
    letters(c,x+14,y-2,str(number),'B')
    c.remap(x+14,y-2,7,5,dict(BONE='PALE'))
    c.tile(x+8,y-4,'itg wtg wig wig wig wig wig wtg itg')
    for i in range(5):
        u=x-8+i*4
        c.tile(u,y-20,'igk gmk gkk')
        if (number+i)%3:
            c.tile(u,y+17,'igg kmb .mb')
    # Spare tensioners in different positions on each frame.
    u=x+21
    for j in {14:(-14,8),15:(9,),16:(-13,9),17:(-12,),18:(8,)}[number]:
        c.tile(u,y+j,'tiiigggk igkkgigk immbggik gkkgigkk ggggggkk')
    for j in range(y-10,y+11):
        for u in range(x+8, INSIDE+48 if number==16 else x+24):
            front.p(u,j,c.get(u,j))
        for u in range(x,x+8):
            if abs(j-y)>=4 and c.get(u,j) not in (None,'SOOT','VOID'):
                front.p(u,j,c.get(u,j))


def write_space():
    space = SRC/'space'
    c = Yard(256,224,None)
    front = Yard(256,224,None)
    shipyard(c)
    for number, (x,y) in enumerate(BERTHS,14):
        berth(c,front,x,y,number)
    # The inner cradle. A short comb catches the tapes below the keel.
    c.bar(116,101,18,'imbk',True)
    c.tile(115,100,'tiiigk igkkgk igmmgk kggggk')
    for u in (93,101,116):
        for j in range(102,123):
            for i in range(4 if u==116 else 3):
                front.p(u+i,j,c.get(u+i,j))
    for layer in (c,front):
        for u in range(92,121,5):
            layer.tile(u,117,'tig igk igk gkk')
        layer.bar(91,121,31,'igkk')
    key = {None: '.'}
    for line in (space/'key.txt').read_text().splitlines():
        if line and not line.startswith('#'):
            ch, name = line.split()
            key[name] = ch
    header = [f'# bay {BERTHS[2][0]} {BERTHS[2][1]}', f'# inside {INSIDE}']
    header += [f'# berth {x} {y}' for i,(x,y) in enumerate(BERTHS) if i != 2]
    for name,layer in [('port_stitch',c),('port_stitch_front',front)]:
        rows = [''.join(key[k] for k in row) for row in layer.a]
        (space/(name+'.txt')).write_text('\n'.join(header+['256 224']+rows)+'\n')


if __name__ == '__main__':
    write_space()
