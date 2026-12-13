import zlib,struct,json,math,random,os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
colors={'VOID': '090c21', 'NIGHT': '111735', 'DUSK': '1c274b', 'SLATE': '30416a', 'STEEL': '4d6086', 'HAZE': '7788a8', 'MIST': 'abb9cc', 'PALE': 'd9dfdc', 'BONE': 'fff3d6', 'UMBER': '402039', 'RUST': '773329', 'COPPER': 'b85627', 'BRASS': 'dc842d', 'GOLD': 'f5bd4d', 'CREAM': 'ffe39a', 'ESPRESSO': '4b2935', 'CHESTNUT': '854333', 'SIENNA': 'bd6c48', 'PEACH': 'efa477', 'APRICOT': 'ffce96', 'ABYSS': '10245c', 'ORBIT': '19469a', 'PETROL': '12505f', 'PINE': '246044', 'WINE': '7e2748', 'VIOLET': '6333a2', 'BLUE': '2864d9', 'RED': 'e95669', 'GREEN': '50b56b', 'ORANGE': 'ffa336', 'CYAN': '6be4f2', 'YELLOW': 'fff188', 'SOOT': '171b29', 'GUNMETAL': '343945', 'OXIDE': '224348', 'ENAMEL': '367069', 'SEAFOAM': '65a28a', 'CELADON': 'a5c6a2', 'PLUM': '35243f', 'MAUVE': '67405a'}
rgb=list(map(bytes.fromhex,colors.values()))
used={}
def png(name,a,k=1):
 def chunk(t,b):
  return struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
 data=b''.join((b'\0'+b''.join((rgb[i]+b"\xff" if i>=0 else bytes(4))*k for i in row))*k for row in a)
 open(name+'.png','wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',len(a[0])*k,len(a)*k,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))
 if k==1:used[name+'.png']={n:v for i,(n,v) in enumerate(colors.items()) if any(i in row for row in a)}
def start(h,c):
 global a
 a=[[c]*180 for _ in range(h)]
 random.seed(52)
def p(x,y,c):
 if 0<=x<180 and 0<=y<len(a):a[y][x]=c
def r(x,y,w,h,c):
 for j in range(y,y+h):
  for i in range(x,x+w):p(i,j,c)
def line(x,y,u,v,c,w=1):
 n=max(abs(x-u),abs(y-v),1)
 for i in range(n+1):r(x+round((u-x)*i/n),y+round((v-y)*i/n),w,w,c)
def disc(x,y,d,c):
 for j in range(-d,d+1):
  t=int(math.sqrt((d+.35)**2-j*j))
  r(x-t,y+j,2*t+1,1,c)
def box(x,y,w,h,c,l,s=0):
 r(x,y,w,h,s);r(x+1,y+1,w-2,h-2,c);r(x+1,y+1,w-2,1,l);r(x+1,y+1,1,h-2,l)
def stamp(x,y,key,rows):
 for j,row in enumerate(rows.split()):
  for i,b in enumerate(row):
   if b!='.':p(x+i,y+j,key[b])
def stars(h):
 for _ in range(78):p(random.randrange(180),random.randrange(h),random.choice([3,4,5,22,6]))
def crate(x,y,w,h,c,l,s):
 box(x,y,w,h,c,l);r(x+2,y+3,w-4,h-5,s)
 for i in (x+2,x+w-4):r(i,y+1,2,h-2,c);p(i,y+1,l)
 r(x+w-6,y+3,3,2,5)
def pillar(x,h):
 for y,w in [(0,10),(8,7),(h-11,9),(h-5,12)]:
  box(x-w//2,y,w,h-y,34,35);r(x-w//2+2,y+2,1,h-y-4,35)
  p(x-w//2+1,y+1,36)
def poly(c,*v):
 for y in range(min(t[1] for t in v),max(t[1] for t in v)+1):
  xs=[]
  for (x,j),(u,k) in zip(v,v[1:]+v[:1]):
   if min(j,k)<=y<max(j,k):xs.append(round(x+(u-x)*(y-j)/(k-j)))
  xs.sort()
  for l,h in zip(xs[::2],xs[1::2]):r(l,y,h-l+1,1,c)
 for b,d in zip(v,v[1:]+v[:1]):line(*b,*d,c)
start(48,1)
for x in range(3,180,25):
 box(x,3,25,36,2,3,1)
 for i in (x+3,x+21):p(i,9,4)
for y in [12,32,35]:r(0,y,180,1,3)
for x in [2,53,143,177]:pillar(x,39)
for y in [6,22]:
 box(7,y,42,17,38,39)
 r(10,y+3,36,10,1)
 box(10,y+9,36,5,33,4)
 stamp(12,y+6,dict(h=5,m=4,l=3),'..hhhhhh. .hmmmmmmh hmmmllllm lllllllll')
 stamp(21 if y==6 else 17,y+5,dict(b=16,h=17,d=15,s=10),'''
 ...............hhhhhh..
 .......hhhh..hhbbbhbbhh
 ...hhhhbbbhhhbbbbsbbbbb
 .hhbbsbbbsbbbbsbssbbsbb
 hbbbssbbssbbbsbsssbsbbs
 bbsbsbbssbbsbsbsssbssbs
 ssbssbssbbssbssssssddss
 ..dsbssbbsssssdd.......
 ...ddsssssdd...........''')
 r(8,y+13,5,2,35);r(41,y+13,7,2,35)
r(31,33,4,4,10);r(32,32,1,4,16);r(31,36,4,1,15)
for x in [38,45]:r(x,19,2,20,0);r(x,19,1,20,4)
for y in range(21,39,5):r(39,y,6,1,4)
for d,c in enumerate([0,4,33,0,10,12,18,18]):disc(79,17,7-d,c)
r(79,13,1,9,15)
for x in [89,104,119]:
 box(x,5,15,10,34,35);r(x+3,12,4,1,4)
for x in [87,105,123]:
 box(x,27,18,13,34,35);r(x+6,30,6,2,0);r(x+6,30,6,1,4)
r(85,26,56,3,0);r(85,26,56,1,5);r(86,27,54,1,4)
stamp(95,15,dict(k=0,l=5,m=4,d=3,b=12),'''
 .....kkkkk...
 ....k.....k..
 ....k..b..k..
 ....k.mlm.k..
 kk..klllllk..
 .mk.lmmmmmmd.
 .dmklmlmmmmdk
 ..dlmlmmmmmdk
 ...lmlmmmmdkk
 ...dmmmmdddk.
 ....kkkkkkk..''')
for x in [115,122]:r(x,21,5,5,16);r(x,21,5,1,17);r(x+5,22,2,3,16);p(x+5,23,2)
r(100,16,5,1,4);r(99,17,1,3,4);r(105,17,1,3,4)
for x in (60,72):line(66,4,x,17,4)
box(60,16,12,4,16,17);r(62,19,8,3,16)
for x,y in [(61,14),(67,13),(69,16),(59,18),(63,16),(58,21),(60,24),(71,19),(72,22)]:
 stamp(x-2,y-1,dict(h=36,m=35,d=23),'..hm. .hmmd mmd.d md..d')
box(149,2,23,39,1,3);r(152,5,17,33,0)
for y in range(8,39,5):r(155,y,11,2,33);r(155,y,11,1,4)
for x in (154,165):r(x,4,2,35,33);r(x,4,1,35,4)
r(0,0,180,4,0);r(0,1,180,2,33)
box(148,0,25,6,16,17)
for x in range(151,171,5):line(x,4,x+2,2,32,2)
r(0,39,180,9,0);r(0,39,180,1,4)
for x in range(0,180,27):
 box(x,40,27,7,32,33);r(x+3,43,2,1,4)
deck=a;png('upper_deck',a)
start(40,0);stars(40)
for x in range(114,145,5):
 line(x,25,x+5,10,33,3);line(x,25,x+5,10,4);r(x+5,10,3,1,5)
for y in [14,20]:line(114,y,148,y,3)
r(45,3,1,22,4);r(43,9,11,1,4);r(44,3,3,2,11);box(41,14,9,11,33,4)
box(65,12,36,10,33,4)
for x in range(69,97,4):r(x,15,2,5,0)
for x in range(180):
 y=18+max(0,abs(x-90)-33)**2//170
 r(x,y,1,39-y,33);p(x,y,5);p(x,y+1,4)
 if x%24==0:r(x,y+2,1,36-y,32)
 if x%24 in [3,21]:p(x,y+4,4)
for x,y,w in [(26,26,25),(85,20,16),(128,25,22),(59,27,14)]:
 box(x,y,w,10,16,17,15)
 for i in [x+2,x+w-3]:p(i,y+2,4);p(i,y+7,15)
 for _ in range(10):p(random.randrange(x+2,x+w-2),random.randrange(y+3,y+8),10)
for x in [16,103,154]:
 box(x,30,14,8,32,4)
 for i in range(x+3,x+12,3):r(i,33,1,4,0)
r(0,38,180,1,32)
hull=a;png('hull_top',a)
start(150,0);stars(110)
for x in range(25,180):
 y=round(170-math.sqrt(150**2-(x-175)**2))
 for j in range(y,116):
  t=j-y
  c=36 if t==0 else 35 if t<3 else 22 if t<8 else 20 if t<17 else 2 if t<26 else 1
  if 3<t<20 and (x+3*j+round(5*math.sin(x*.19)))%33<4:c=22
  if j>94+(180-x)//7 and (x+j)%2:c=1
  if j>107 and (x+j)%2:c=0
  p(x,j,c)
def arc(t,d):return round(156-d*math.cos(t)),round(166-d*math.sin(t))
for i in range(225):
 t=.28+i*.006
 if i%12==0:
  line(*arc(t,143),*arc(t,166),1,4)
  line(*arc(t,145),*arc(t,165),3)
  line(*arc(t,145),*arc(t+.072,160),3)
 if i%36==12:
  x,y=arc(t,168);box(x-6,y-7,12,15,2,3)
  r(x-4,y-4,7,1,16);p(x-2,y-4,12);r(x-2,y-13,1,6,4)
for i in range(1190):
 t=.28+i*.0013
 for d,c in enumerate([3,1,2,1,0,0,0,0,0,0,0,0,0,0,1,3,4,3,2,2,2,1,1,1,1,3,2,1]):
  x,y=arc(t,143+d)
  if d in (21,22) and i%41<22:c=16 if i%9<4 else 1
  if d==21 and i%41<18 and i%9<3:c=12
  if d>=16 and i%56<4:c=1
  if d<4 or d>=14:p(x,y,c)
for x,y in [(16,17),(65,9),(156,83)]:
 r(x-1,y,3,1,4);r(x,y-2,1,5,4);p(x,y,6)
# tug
r(98,36,1,21,5);r(96,40,7,1,4);p(98,35,12)
box(70,47,19,17,33,4)
for x in range(72,87,4):r(x,45,2,10,3);p(x,45,5)
for x in (64,105):box(x,79,13,9,32,3);r(x-2,87,17,2,1)
poly(0,(49,56),(86,56),(93,46),(112,46),(122,57),(130,59),(135,68),(129,79),(114,84),(54,84))
poly(34,(54,58),(88,58),(96,48),(111,48),(120,59),(129,61),(132,69),(127,77),(111,81),(55,81))
poly(35,(86,60),(95,47),(111,47),(124,61))
r(93,47,19,2,37);r(89,50,24,2,36)
poly(0,(91,58),(95,51),(114,51),(120,58))
for x in (95,101,107,113):
 for j in range(5):
  r(x+j*(1 if x==113 else -1 if x==95 else 0)//2,52+j,4,1,[12,13,14,13,11][j])
poly(16,(83,61),(126,61),(131,67),(128,72),(83,72))
r(84,61,43,1,18);r(85,62,43,4,17);r(85,66,45,2,11)
for x in (88,95,102):box(x,63,6,6,0,15);r(x+2,65,2,2,13)
for x in (113,118):line(x,67,x+3,63,19,2)
box(129,65,6,10,32,4)
for x in range(89,126,7):r(x,74,5,3,0);r(x,74,5,1,35)
for x in (58,72):
 box(x,54,15,27,34,36);r(x+2,56,11,9,35);r(x+3,56,7,1,37)
 r(x+2,69,11,6,33);r(x+4,71,7,1,32)
line(60,79,83,79,10,2);line(83,79,88,74,10,2);r(60,79,22,1,17)
for y in (54,70):
 box(45,y+2,15,11,32,4)
 for x in range(46,56,3):r(x,y+3,1,9,3)
 r(44,y+4,2,7,22);r(43,y+5,2,5,36);r(39,y+7,5,1,35)
 box(53,y,15,15,15,17);r(55,y+2,11,6,11);r(56,y+2,8,1,18)
 r(57,y+1,3,12,33);r(57,y+1,3,4,5)
 for j in [8,10]:r(61,y+j,5,1,0)
disc(76,66,8,0);disc(76,66,7,4);disc(76,66,6,33);disc(76,66,4,0);disc(76,66,3,22);r(74,64,4,1,36)
for y in range(94,150):
 for x in range(180):
  if y>=110 or y>=104+(x+y)%2*4:a[y][x]=0
  elif a[y][x]:a[y][x]=min(a[y][x],2 if y<101 else 1)
title=a;png('title',a)
spec="""1c366363637f636363
7e6363637e6363637e
3e636060606060633e
7c666363636363667c
7f6060607c6060607f
7f6060607c60606060
3e636060676363633e
636363637f63636363
3c181818181818183c
1f060606060666663c
6363666c786c666363
60606060606060607f
63777f6b6b63636363
6373737b6b6f676763
3e636363636363633e
7e6363637e60606060
3e63636363636b663d
7e6363637e6c666363
3e6360603e0303633e
7f1818181818181818
63636363636363633e
636363636336361c08
6363636b6b6b7f7763
6363361c081c366363
636363361c18181818
7f03060c183060607f
3e6363676b7363633e
18387818181818187e
3e6303030e3860607f
3e6303031e0303633e
060e1e3666667f0606
7f6060607e0303633e
3e6360607e6363633e
7f0303060c18181818
3e6363633e6363633e
3e6363633f0303633e
000000000000000000
181830000000000000
000000000000001818
000000000000181830
000018180000181800
181818181818001818
3e6303060c18001818
000000007e00000000
0303060c1830606060"""
chars="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 '.,:!?-/"
glyph={}
assert len(chars)==len(spec.split())==45
for ch,s in zip(chars,spec.split()):
 glyph[ch]=[''.join('#' if b>>i&1 else '.' for i in range(6,-1,-1)) for b in bytes.fromhex(s)]
for ch in 'OP0':
 g=glyph[ch];g[0]=g[0][:3]+'.'+g[0][4:]
open('heading_font.gd','w').write('extends RefCounted\n\n# Space is a blank cell. Use an 8 px advance for fixed spacing.\nconst GLYPHS := {\n'+''.join('\t'+json.dumps(k)+': '+json.dumps(v)+',\n' for k,v in glyph.items())+'}\n')
word='SPACEHANDS'
start(24,-1)
for i,ch in enumerate(word):
 for j,row in enumerate(glyph[ch]):
  for k,b in enumerate(row):
   if b=='#':r(2+i*16+k*2,2+j*2,2,2,12)
for x in (34,98):
 r(x+4,2,6,2,12);r(x+2,4,10,2,12);r(x+6,6,2,2,-1)
for i in [0,2,3,4,6,8,9]:
 x=2+i*16
 for u,v,dx,dy in [(0,0,1,1),(13,0,-1,1),(0,17,1,-1),(13,17,-1,-1)]:
  if a[v+2][x+u]<0 and a[v+2+dy*2][x+u]>=0 and a[v+2][x+u+dx*2]>=0:p(x+u+dx,v+2+dy,12)
# Broad crossbars, chamfered ends and stepped forward lean
for x in (34,98):
 r(x+3,11,8,2,12)
for x in (2,146):
 r(x+6,9,2,2,-1)
for x in (18,130):
 r(x+6,2,2,2,12)
for y,row in enumerate(a):
 shift=(20-y)//6
 a[y]=[-1]*shift+row[:180-shift]
mask={(x,y) for y,row in enumerate(a) for x,c in enumerate(row) if c>=0}
for x,y in mask:r(x-1,y-1,3,4,0)
for x,y in mask:
 c=14 if y<10 else 13 if y<14 else 12
 if (x,y-1) not in mask:c=8 if y<10 else 14
 elif (x,y+1) not in mask:c=11
 elif (x-1,y) not in mask:c=14
 p(x,y,c)
logo=[row[:165] for row in a[:22]];png('logo',logo)
def workshop():
 b=open(os.path.join(os.path.dirname(__file__),'../rooms/workshop_lit.png'),'rb').read()
 i=b.index(b'IDAT');raw=zlib.decompress(b[i+4:i+4+int.from_bytes(b[i-4:i],'big')])
 return [[rgb.index(raw[j:j+3]) for j in range(i+1,i+541,3)] for i in range(0,len(raw),541)]
start(150,-1)
for j,row in enumerate(logo):
 for i,c in enumerate(row):
  if c>=0:p(i+8,j+119,c)
overlay=a
start(152,1)
for j,s in enumerate(['BRASSMOOR','BUCKET OF BOLTS',chars[:18],chars[18:36],chars[36:]]):
 for i,ch in enumerate(s):stamp(12+i*9,51+j*19,{'#':14 if j<2 else 6},' '.join(glyph[ch]))
for j,row in enumerate(logo):
 for i,c in enumerate(row):
  if c>=0:p(i+8,j+13,c)
preview=[l+[0]*4+h for l,h in zip(hull+deck+workshop(),a)]+[[0]*364]*4+[l+[0]*4+[w if w>=0 else v for v,w in zip(l,o)] for l,o in zip(title,overlay)]
png('preview',preview,4)
