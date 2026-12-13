import os,re,json,zlib,struct,math
pal={k:bytes.fromhex(v) for k,v in re.findall(r'const (\w+) := Color\("(\w+)"',open(os.environ['PAL']).read())}
key=dict(zip('zmaphesolcbgrwxfytud','SOOT MIST HAZE PALE CELADON ENAMEL SEAFOAM OXIDE CYAN COPPER BRASS GOLD RUST BONE GUNMETAL ORANGE YELLOW STEEL CREAM CHESTNUT'.split()))
icons={}
def start():
 global A
 A=[list('.'*24) for _ in range(24)]
def box(x,y,w,h,c):
 for j in range(y,y+h):
  for i in range(x,x+w): A[j][i]=c
def tile(x,y,*rows):
 for j,row in enumerate(rows):
  for i,c in enumerate(row):
   if c!='.':box(x+i,y+j,1,1,c)
def save(n):
 for y in reversed(range(23)):
  for x in range(24):
   if A[y][x]!='.' and A[y+1][x]=='.':A[y+1][x]='z'
 rows=list(map(''.join,A))
 icons[n]=dict(name=n.upper(),map=rows,key={c:key[c] for c in sorted(set(''.join(rows))-set('.'))})
start()
for x in [6,14]:
 box(x,1,4,21,'a');box(x,1,2,21,'m');box(x,1,1,21,'p')
 box(x-1,3,6,17,'x')
box(3,4,18,15,'o');box(2,5,20,13,'o');box(2,5,19,12,'e');box(3,4,17,1,'h');box(2,5,1,11,'s')
box(5,6,14,11,'s');box(5,6,14,10,'z');box(6,7,12,9,'o')
tile(7,6,'.....wwll','....wlll','...wlll','..wlll','.wllllllll','lllllllle'.replace('e','l'),'....llll','...llll','..llll','..ll','.l')
for y in (6,14):
 for x in (3,19):box(x,y,1,2,'m')
save('electrical')
start()
def crate(x,y,w,h):
 box(x,y,w,h,'r');box(x,y,w-1,h-1,'b');box(x,y,w-1,1,'g');box(x,y,1,h-1,'g')
 box(x+2,y+2,w-4,h-4,'d')
 for i in range(h-4):
  j=round(i*(w-6)/(h-5))
  for k in (j,w-6-j):box(x+2+k,y+2+i,2,1,'b')
crate(6,2,12,8)
box(2,10,20,1,'z')
crate(1,11,11,10);crate(12,11,11,10)
for x in (): 
 box(x,11,3,10,'x');box(x,11,2,9,'a');box(x,11,1,9,'m')
 tile(x-1,14,'pppp','mxxa','maaa')
box(10,2,4,8,'x');box(10,2,2,8,'m')
tile(10,4,"pppp","mxxa","maaa")
save('cargo')
for gear in [False,True]:
 start()
 for j in range(23):
  for i in range(23):
   x,y=i-11,j-11
   d=math.hypot(x,y)
   a,b=sorted(map(abs,(x,y)))
   t=min(a,(b-a)*.707)
   light=x+y<0
   c='.'
   if gear:
    if d<=8.75 or (t<=2 and d<=11.2):
     c='m' if light else 'a'
     if d<6.6:c='t'
     if d<5.8:c='z'
     if d<4.6:c='c'
     if d<3.7:c='f'
     if d<2.3:c='y'
   else:
    if t<(1.1 if d>8 else 0.6) and d<=11.15:c='g' if light else 'b'
    if 6.55<d<=8.65:c=('u' if light else 'b') if d>7.45 else ('g' if light else 'c' if d<6.6 else 'b')
    if d<3.1:c='r'
    if d<2.6:c='g'
    if d<1.6:c='m'
   A[j][i]=c
 if gear:
  for y in range(23):
   for x in range(23):
    if A[y][x] in 'ma':
     if (not y or not x or A[y-1][x]=='.' or A[y][x-1]=='.'): A[y][x]='p'
     elif A[y+1][x]=='.' or A[y][x+1]=='.':A[y][x]='t'
 else:tile(10,10,'ppa','pma','aat')
 save('engine' if gear else 'helm')
open('icons.gd','w').write('extends RefCounted\n\nconst ICONS := '+json.dumps(icons,indent='\t')+'\n')
def chunk(k,v):
 return struct.pack('>I',len(v))+k+v+struct.pack('>I',zlib.crc32(k+v))
def pixel(x,y):
 grey=y>=148;y%=148
 scale=1 if y<36 else 4
 x-=168 if scale==1 else 0
 y-=4 if scale==1 else 36
 k,x=divmod(x,28*scale)
 c='VOID'
 if 0<=k<4 and y>=0:
  x=x//scale-2;y=y//scale-2
  c='OXIDE'
  if 0<=x<24 and 0<=y<24:c=key.get(list(icons.values())[k]['map'][y][x],c)
 v=pal[c]
 return bytes([round(sum(a*b for a,b in zip(v,(.213,.715,.072))))])*3 if grey else v
open('icons_preview.png','wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',448,296,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(b'\0'+b''.join(pixel(x,y) for x in range(448)) for y in range(296))))+chunk(b'IEND',b''))
