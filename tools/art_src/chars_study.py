from pathlib import Path
import os,re,struct,zlib,math,ast
os.chdir(Path(__file__).resolve().parent)
game=Path('/Users/timg/code/spacehands/game')
rgb=[bytes.fromhex(x) for x in re.findall(r'Color\("([a-f0-9]+)"\)',(game/'core/palette.gd').read_text())]
assert len(rgb)==40
src=(game/'ui/microsprite.gd').read_text()
def array(name):return ast.literal_eval(src.split('const '+name+' := ')[1].split('\n]')[0]+'\n]')
raw=zlib.decompress((game/'art/rooms/workshop_lit.png').read_bytes()[41:])
assert len(raw)==541*64 and not any(raw[::541])
room=[[rgb.index(raw[i:i+3]) for i in range(y+1,y+541,3)] for y in range(0,len(raw),541)]
def png(name,a,k=1):
 def chunk(t,b):
  return struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
 data=b''.join((b'\0'+b''.join(rgb[i]*k for i in row))*k for row in a)
 open(name+'.png','wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',len(a[0])*k,len(a)*k,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))
def canvas(w,h,c=0):return [[c]*w for _ in range(h)]
def rect(a,x,y,w,h,c):
 for j in range(y,y+h):a[j][x:x+w]=[c]*w
def paste(a,x,y,b):
 for j,row in enumerate(b):
  for i,c in enumerate(row):
   if c!=None:a[y+j][x+i]=c
font=dict(zip('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-/', '25755 65656 34443 65556 74647 74644 34553 55755 72227 11152 55655 44447 57755 57775 75557 65644 75571 65655 34216 72222 55557 55552 55775 55255 55222 71247 75557 26227 71747 71717 55711 74717 74757 71111 75757 75717 00700 11244'.split()))
def label(a,x,y,t,c=7):
 for k,ch in enumerate(t):
  for j,n in enumerate(font.get(ch,'')):
   for i in range(3):
    if int(n)&(4>>i):a[y+j][x+k*4+i]=c
skins=[(17,18,19),(15,16,17),(16,17,18),(18,19,14)]
hair=[(15,16,17),(3,5,7),(10,11,29),(0,38,39),(11,13,14),(9,15,16),(2,3,5),(24,27,18)]
cloth=[(10,11,29),(34,35,37),(2,3,5),(4,6,8),(9,24,27),(16,12,13),(22,35,30),(2,4,6)]
# skin, hair, garment
looks=[(0,0,0),(1,1,1),(2,3,2),(3,2,3),(1,4,4),(2,5,5),(3,6,6),(0,7,7)]
def actor(size,n,f=0):
 si,hi,ci=looks[n]
 if size==0:
  lut=dict(zip('SsHhECcPBW',[*skins[si][1::-1],*hair[hi][1::-1],0,*cloth[ci][1::-1],2,9,12]))
  a=canvas(9,12,None)
  for y,row in enumerate(array('BODY')):
   for x,ch in enumerate(row):a[y][x]=lut.get(ch)
  for y,row in enumerate(array('HAIR_STYLES')[1 if not n else 2]):
   for x,ch in enumerate(row):
    if ch!='.':a[y+1][x]=lut[ch]
  return a
 big=size==2
 w,h=(16,28) if big else (12,20)
 a=canvas(w,h,None)
 lut=dict(zip('#sSthHlcCLpPqBbgGyYW', [0,*skins[si],*hair[hi],*cloth[ci],*(cloth[1] if n==2 else (3,4,5)),32,5,12,13,22,30,8]))
 layers={}
 def draw(layer,x,y,rows):
  d=layers.setdefault(layer,{})
  for j,row in enumerate(rows.split()):
   for i,ch in enumerate(row):
    if ch!='.':d[x+i,y+j]=ch
 bob=int(f in (1,2,4))
 if big:
  draw('back',2,2,'..hhhhhhhh. .hHHHHHHHHh hHHHHHHHHHh hHhhhhhhhhHh hHh......hHh hHh......hHh hHh......hHh hHh......hHh hHh......hHh hhh......hhh' if n else '')
  draw('body',3,11,'...ssss... .ssssssss. ssssssssss ssssssssss ssssssssss ssssssssss ssssssssss ssssssssss')
  draw('pants',4,19,'qqPPPPpq qPPPPPPp pPPppPPp pPPp.pPp pqqp.pPp pPPp.pqp pppp.ppp')
  draw('shoes',3,25,'.BBBB.BBB. .BbBB.BBbb BBBBB.BBBB')
  draw('shirt',1,11,'...LLcsscLL... ..LCCcWWcCCL.. .LCCCcggcCCCL. .CCcCCcgCCcCC. .CCcCCcgLLcCC. .ccCLLcgcccCc. .LLcCCcgCCcLL. .ccpcccGccpcc. .tSpBBggBBpSs. .Ss........ss.' )
  draw('head',2,2,'...ssssss... ..sttttttss. .stttSSSSSSs .stSSSSSSSSs .sSSSSSSSSSs sSsSSSSSSSSs sssSSSStSSSs ..sSSSSSSSss ...sSSSSSss. ....sssss...')
  draw('eyes',5,5,'hhh...hh ........ .#....#. .#....#. ....t... ...hh...')
  draw('front',2,0,'..hhHHHHh... .hHllllHHhh. hHlHHHHHHHHh hHHHHhhHHhhH hHHHh..hh... hHHh........ .hh.........' if not n else '...hhhhhh... ..hllllHHh.. .hlHHHHHHHh. hHHHHhhHHHHh hHHhh..hhHHh hHh.......hh hHh.........')
  if not n:draw('hat',2,2,'..gggg.gggg. ggGWYggGWYgg ..gyyg.gyyg.')
  else:draw('beard',5,9,'..hhhh. hHh..hH .hHHHh. ..hhh..')
 else:
  def upper(layer,x,y,rows):draw(layer,x,y+bob,rows)
  if n in (1,3,6):upper('back',1,2,'..hhhhhh.. .hHHHHHHh. hHHhhhhHHh hHh....hHh hHh....hHh hHh....hHh hHh....hHh hHh....hHh hh......hh' if n!=6 else 'hhh hHh hHh hHh hHh hHh hh')
  upper('body',3,7,'..ss.. .ssss. ssssss ssssss ssssss ssssss')
  # near and far boots move in opposite phases
  for k in (1,0):
   strides=[((0,0),(0,0)),((0,0),(0,0)),((-2,0),(2,0)),((2,-2),(-2,0)),((4,0),(-4,0)),((1,0),(-1,-2))]
   dx,dy=strides[f][k]
   x=3+3*k+dx
   draw('pants',3+3*k,13,'ppp ppp')
   draw('pants',x-dx//2,14,'pPp pPp')
   draw('pants',x,15+dy,'ppp ppp ppp' if k else 'qPp PPp ppp')
   draw('shoes',x,18+dy,'bBB BBBb' if not k else 'BBB BBBB')
  upper('shirt',3,8,['LcWWcL CCcLCC CCcgCC LLcgLL CCcgCC BBggBB','LcggcL CCggCC CCggLL CCggcc CCggCC ccggcc','LWWWWL CWWWWC LCCCCL CCqqCC CCCCCC ccccCc','LLssLL CLccLC CCggCC CCggCC LLggLL CCggCC CCggCC CC..CC','LcWWcL CCWWCC CCCgCC LLcgLL CCcgCC ccggcc','LppppL CppppC CCCCCC LLLLLC CCccCC CCccCC CCCCCC cccccc','LcWWcL CCcLCC CCcgCC LLcgLL CCcgCC BBggBB','LWWWWL CWWWWC LCCCCL CCqqCC CCCCCC ccccCc'][n])
  swing=[0,0,2,1,-1,0][f]
  for k in (1,0):
   x=1+8*k
   shift=(-swing if k else swing)
   upper('shirt',x,9,'LL CC' if n!=4 else 'WW WW')
   upper('shirt',x+int(shift/2),11,'Cc cc' if n!=4 else 'WW pp')
   upper('shirt',x+shift,13-abs(shift)//2,'tS Ss')
  upper('head',2,1,'..ssss.. .stttts. stSSSSSs sSSSSSSs sSSSSSSs sSSStSSs .sSSSSs. ..ssss..')
  upper('eyes',4,3,'hh..hh ...... '+('hh..hh' if f==1 else '.#..#.')+' ...... ..hh..')
  if n in (1,4,5):upper('beard',3,6,['h.hhhh. hHh..hh .hHHhh. ..hhh..','..hhhh.','hhh.hh. hHHHHh. .hhhh..'][(1,4,5).index(n)])
  upper('front',1,0,[
  '..hhHHhh.. .hHllHHHh. hHHHHHHHHh hHHh...... .hh.......',
  '...hhhh... ..hlllHh.. .hHHhhHHh. hHH....hHh hHh.....hh',
  '..hhhhh.. .hHlllHh. .hHHHHHhh ..hh...',
  '.hh..hhh.. hllhhllHh. hHHHHHHHHh .hHHh...hh .hHh.....h .hh',
  '',
  '...hhhh.. ..hHHHHh. .hHHHHHHh .hHh .hh',
  'hh..hhh... HlhhlllHh. hHHHHHHHHh .hHh....hh .hh',
  '....hhlhh. ...hlllHHh ..hHHHHhh. ..hh...... ..h'][n])
  if n==0:upper('hat',1,1,'..ggg.ggg. ggGYggGYgg ..gyg.gyg.')
  if n==2:upper('hat',1,0,'...CCCC... ..LCCCCc.. .CCCCggCCC')
  if n==5:upper('hat',1,0,'...gggg.. ..gGGGGg. .GGGGGGGGG')
 for key in ('back','body','pants','shoes','shirt','head','eyes','beard','front','hat'):
  for (x,y),ch in layers.get(key,{}).items():a[y][x]=lut[ch]
 # single dark separating contour inside cell
 for y,row in enumerate(a):
  for x,c in enumerate(row):
   if c==None and any(0<=i<w and 0<=j<h and a[j][i] not in (None,0) for i,j in ((x-1,y),(x+1,y),(x,y-1),(x,y+1))):row[x]=0
 return a
def sketch(h):
 a=canvas(180,h,1)
 def r(*args):rect(a,*args)
 def box(x,y,w,d,c,l):
  r(x,y,w,d,0);r(x+1,y+1,w-2,d-2,c);r(x+1,y+1,w-2,1,l);r(x+1,y+1,1,d-2,l)
 floor=h-17
 for x in range(0,180,30):
  box(x,5,30,floor-5,2,3)
  for y in (10,floor-10):r(x+4,y,2,2,4)
  box(x,floor,30,12,3,5);r(x+3,floor+9,25,1,2)
 for x in (1,48,102,171):
  box(x,0,8,floor,34,35)
  for y in (7,27,floor-9):box(x-1,y,10,6,35,36)
 for x in (58,69):
  r(x,0,9,floor,10);r(x+2,0,4,floor,11);r(x+2,0,1,floor,17)
  for y in range(13,floor,23):box(x-1,y,11,6,33,5)
 for x in (17,112):
  box(x,3,32,8,33,5);r(x+3,8,26,2,14);r(x+6,8,20,1,8)
 for d,c in enumerate([0,3,4,3,0,1,0]):
  for j in range(d-15,16-d):
   t=int(math.sqrt((15-d)**2-j*j));r(28-t,31+j,t*2+1,1,c)
 for x,y in [(25,28),(34,37),(21,33)]:r(x,y,1,1,6)
 for x in (9,30):
  box(x,floor-17,20,18,35,36);r(x+2,floor-10,16,2,34);r(x+8,floor-11,4,5,6)
 u=20 if h==88 else 28
 y=floor-u//2
 box(53,y,48,floor-y,34,36);box(51,y-3,52,6,16,12)
 box(79,y-19,19,16,33,5);box(81,y-17,15,11,22,35)
 for i in range(3):r(84,y-14+i*2,8-i*2,1,30)
 for i in range(3):box(57+14*i,y+4,13,5,3,5)
 y=floor-u-6
 box(138,y,29,floor-y,35,36);box(141,y+3,23,u,32,37)
 for x in (144,150,156):
  r(x,y+5,3,u-6,10);r(x,y+5,1,u-6,12);box(x-1,y+10,6,8,3,5);r(x+1,y+12,2,3,36)
 box(167,y+3,10,u+2,34,35);r(169,y+8,5,6,6)
 for j in range(17):
  x=151-min(8,max(0,j-3));r(x,floor+j,6,1,10);r(x+1,floor+j,2,1,12)
 box(149,floor-4,10,6,33,5)
 return a
def stage(b,i):
 a=[row[:] for row in b]
 for n,x in enumerate(([136,113] if len(a)==64 else [128,95])):
  m=actor(i,n)
  y=len(a)-13+2*n
  rect(a,x-len(m[0])//2,y,len(m[0]),1,1)
  paste(a,x-len(m[0])//2,y-len(m)+1,m if not n else [row[::-1] for row in m])
 return a
def save(name,a):
 assert all(len(row)==len(a[0]) for row in a)
 png(name,a);png(name+'3x',a,3)
a=canvas(564,228)
for i,title in enumerate(['A  /  9X12   CURRENT','B  /  12X20   CREW','C  /  16X28   LARGE']):
 x=6+i*186
 rect(a,x,5,180,12,2);label(a,x+4,9,title,13 if i==1 else 7)
 label(a,x+144,9,'180X64',6)
 paste(a,x,20,stage(room,i))
 h=[64,88,112][i]
 label(a,x,92,['NATIVE SCALE','TALLER DECK','TALLER DECK'][i],36)
 label(a,x+150,92,'180X'+str(h))
 paste(a,x,216-h,stage(room if not i else sketch(h),i))
 rect(a,x,219,180,1,35)
save('compare',a)
a=canvas(214,108)
label(a,6,5,'SPACEHANDS  /  CREW',13);label(a,161,5,'12X20 ART',6)
for i,t in enumerate(['FLIGHT','COAT','BIB','COAT','VEST','APRON','FLIGHT','BIB']):
 x=5+i*26;rect(a,x,15,22,29,2);rect(a,x,39,22,5,3)
 paste(a,x+5,20,actor(1,i));label(a,x+(23-4*len(t))//2,48,t)
for x,t in [(6,'WALK  /  04'),(145,'IDLE  /  02')]:label(a,x,61,t,36)
for i,f in enumerate([2,3,4,5,0,1]):
 x=5+32*i+11*(i>=4);rect(a,x,71,29,31,2);rect(a,x,97,29,1,4)
 paste(a,x+8,77,actor(1,0,f))
save('custom',a)
