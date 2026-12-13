import zlib,struct,json,math,random,os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
colors={'VOID': '090c21', 'NIGHT': '111735', 'DUSK': '1c274b', 'SLATE': '30416a', 'STEEL': '4d6086', 'HAZE': '7788a8', 'MIST': 'abb9cc', 'PALE': 'd9dfdc', 'BONE': 'fff3d6', 'UMBER': '402039', 'RUST': '773329', 'COPPER': 'b85627', 'BRASS': 'dc842d', 'GOLD': 'f5bd4d', 'CREAM': 'ffe39a', 'ESPRESSO': '4b2935', 'CHESTNUT': '854333', 'SIENNA': 'bd6c48', 'PEACH': 'efa477', 'APRICOT': 'ffce96', 'ABYSS': '10245c', 'ORBIT': '19469a', 'PETROL': '12505f', 'PINE': '246044', 'WINE': '7e2748', 'VIOLET': '6333a2', 'BLUE': '2864d9', 'RED': 'e95669', 'GREEN': '50b56b', 'ORANGE': 'ffa336', 'CYAN': '6be4f2', 'YELLOW': 'fff188', 'SOOT': '171b29', 'GUNMETAL': '343945', 'OXIDE': '224348', 'ENAMEL': '367069', 'SEAFOAM': '65a28a', 'CELADON': 'a5c6a2', 'PLUM': '35243f', 'MAUVE': '67405a'}
rgb=list(map(bytes.fromhex,colors.values()))
used={}
def png(name,a,k=1):
 def chunk(t,b):
  return struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
 data=b''.join((b'\0'+b''.join(rgb[i]*k for i in row))*k for row in a)
 open(name+'.png','wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',len(a[0])*k,len(a)*k,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))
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
def fan(f):
 disc(94,25,7,0)
 for i in range(4):
  t=i*math.pi/2+f*.39
  for j in range(1,6):
   u=94+round(math.cos(t+j*.09)*j);v=25+round(math.sin(t+j*.09)*j)
   r(u-1,v-1,3,3,3 if j<4 else 4)
 disc(94,25,2,1);disc(94,25,1,5)
def workshop(on):
 start(64,1)
 for x in range(3,180,29):
  box(x,5,29,43,2,3,1)
  for i in (x+3,x+25):p(i,10,4);p(i,42,1)
 r(0,39,180,9,1)
 for y in [11,35,38]:r(0,y,180,2,1);r(0,y,180,1,3)
 for x in [2,48,109,177]:pillar(x,49)
 # riveted scuttle
 for d,c in enumerate([0,3,4,3,0,1,0]):disc(19,24,12-d,c)
 for i in range(8):p(19+round(10*math.cos(i*.785)),24+round(10*math.sin(i*.785)),5)
 for x,y,c in [(16,22,6),(19,27,4),(22,21,4),(23,25,5),(15,26,3)]:p(x,y,c)
 for j in range(4):r(18+j*2,30-j,4-j,1,22)
 box(31,14,14,34,3,4)
 for y in [17,19,21]:r(34,y,7,1,1)
 stamp(33,23,dict(k=0,h=17,b=11,s=10,d=9),'''
 ....kkk.... ....h.k.... ..hhddbb... .hbbsbbsb.. .bbbsbbsbs. bbsbsbbsbs.
 bsdbsbbssbs bsdbsbbssbs hs.bsbbsshs dd.bssbssdd ...sbbsss.. ...dd.dd...''')
 crate(6,37,16,12,35,36,34);crate(21,41,10,8,16,17,15)
 # toolbox clasp and thermos
 r(10,35,7,2,0);r(11,36,5,1,4);r(7,42,14,1,34);r(12,41,3,3,5)
 r(24,35,4,6,4);r(24,34,4,2,32);r(24,37,4,2,24);p(24,35,6)
 # paired heat exchangers
 for x,y in [(54,33),(66,40)]:
  for i,c in enumerate([0,10,11,17,11,10,15,0]):
   r(x+i,0,1,y-i, c);r(x+i,y-i,82-x-i,1,c)
  for j in (12,y-11):
   box(x-1,j,10,5,33,4);r(x+2,j+1,3,1,5)
 box(79,13,30,34,33,4)
 box(82,15,24,21,2,3)
 disc(94,25,9,4);disc(94,25,8,33);fan(on)
 for x in range(84,105,3):r(x,38,2,5,32)
 r(102,32,2,2,36 if on else 9)
 for x in [81,105]:
  for y in [15,44]:p(x,y,5)
 # ceiling and deck
 r(0,0,180,7,0);r(0,2,180,3,33)
 for x in range(0,180,27):line(x,1,x+5,6,1,3)
 box(77,4,34,6,3,4);r(80,6,28,2,37 if on else 33)
 if on:r(82,8,24,1,35);r(79,10,30,1,4)
 r(0,48,180,7,3);r(0,48,180,1,4)
 r(0,55,180,9,0);r(0,55,180,1,5)
 for x in range(0,180,24):
  line(x,49,x-4,54,1);box(x,56,24,8,1,3);r(x+3,59,2,2,4)
 # amber pool
 for y in range(15,55):
  for x in range(110,151):
   d=abs(x-129)-4-(y-15)*.44
   if (d<0 or d<2 and (x+y)%2) and (y>=48 or 113<=x<143):
    c=a[y][x]
    if y<48:
     if on:p(x,y,(39 if d<-3 else 38) if c==2 else (15 if d<-4 else 38))
     elif c==2 and d<-5:p(x,y,38)
    elif on:p(x,y,17 if y==48 or d<-11 else 16 if d<-3 else 15)
 r(129,3,1,10,0)
 stamp(123,10,dict(k=0,s=10,b=12 if on else 11,h=13 if on else 17,l=14 if on else 12),'''
 .....kkk..... ....kbbsk.... ....kbbsk.... ...khbbbsk... ..khbbbbssk.. .khhhhhbbbsk. kkkkklllkkkkk''')
 for x in [118,139]:
  for y in [23,32]:p(x,y,39 if on else 3)
 # lamp bounce and boot space
 r(125,16,9,1,12 if on else 10);r(128,16,3,1,14 if on else 12)
 if on:
  r(127,17,5,1,13);r(125,18,9,1,17)
  r(120,50,19,1,18);r(124,51,13,1,18)
  r(119,55,19,1,18)
 for x,w in [(4,24),(31,15),(53,51),(151,24)]:r(x,49,w,2,2)
 for x in (17,65,90,161):r(x,53,5,1,4)
 # spanner rack
 r(59,42,16,5,1)
 for x in [61,66,71]:
  r(x,41,1,6,4);r(x-1,41,3,1,5);p(x-1,40,5);p(x+1,40,5)
 # distribution cabinet and angled door
 box(143,17,21,31,35,36);box(145,20,17,24,0,34)
 for x in [148,152,156]:
  r(x,22,2,17,10);r(x,22,1,9,11);box(x-1,27,4,7,3,5)
  r(x,29,2,2,36 if on else 33)
 if on:r(144,21,1,22,37)
 for j in range(3):r(148,36+j*2,11,1,33)
 for i in range(10):
  y=17+i//3;r(164+i,y,1,48-y-i//3,0);r(164+i,y+1,1,46-y-i//3,34 if i!=8 else 35)
 r(166,25,5,6,5);r(167,27,3,1,3)
 for y in [22,40]:r(162,y,3,3,4)
 for w,c in [(5,0),(3,10),(1,12)]:
  i=(5-w)//2
  for x,y,u,v in [(151,43,151,49),(151,49,144,55),(144,55,144,64)]:line(x+i,y,u+i,v,c,w)
 box(150,43,7,5,33,5);box(143,59,7,5,33,4)
 return a
def port():
 start(104,1);stars(100)
 for y in range(20,49):
  for x in range(180):
   if a[y][x]==1 and y>29-x//12:p(x,y,20)
 # far rim, radial trusses and inhabited inner rim
 for x in range(180):
  y=9+round((x-83)**2/145)
  for j,c in enumerate([5,4,3,3,2,3,4,3,2,2,1,1,2,3,4,2,1,0]):
   p(x,y+j,c)
  if x%17<4:r(x,y-2,1,8,3)
  if x%17==0:line(x,y+8,91+(x-91)*2//3,y+36,3,2)
  if x%5<3:r(x,y+10,1,2,5 if x%25>4 else 17)
  if x%19<3:r(x,y+3,1,13,3)
  if x%38<6:r(x,y-5,1,6,3)
 for x in range(40,131,5):
  y=random.randrange(35,50)
  r(x,y,5,30,2);r(x,y,4,1,3)
  for j in range(y+3,52,4):r(x+1,j,2,1,random.choice([3,4,2,22]))
 for x in range(0,180,21):r(x,0,2,53,0);r(x+2,0,1,53,3)
 r(0,48,180,14,1);r(0,48,180,2,4)
 for x in [4,57,129,177]:pillar(x,62)
 r(0,0,180,6,0);r(0,3,180,2,34)
 for x in range(0,180,21):line(x,4,x+5,9,0,2)
 r(0,60,180,7,3);r(0,60,180,1,4)
 for x in range(0,180,15):line(x,61,x-4,66,2)
 # rail, stanchions
 r(62,54,62,1,3)
 for x in range(64,125,15):r(x,54,2,6,2)
 for x in [57,129]:
  r(x-2,18,3,1,36);r(x-2,20,3,1,36)
  r(x-2,46,4,4,0);r(x-1,47,2,1,12)
 # departures
 for x in (97,103):r(x,0,2,23,0)
 for d,c in enumerate([0,11,16,0,37]):disc(101,29,12-d,c)
 for i in range(12):p(101+round(math.cos(i*.524)*7),29+round(math.sin(i*.524)*7),15)
 line(101,29,97,27,0);line(101,29,104,24,0);disc(101,29,1,10)
 # noodle shop
 box(1,28,52,33,38,16)
 r(6,35,42,18,39);r(7,36,40,2,12)
 for x in [9,22,39]:
  r(x,39,1,6,15);disc(x,44,2,15)
 for x in [5,46]:r(x,30,3,30,10)
 for x in range(0,52,6):
  r(x,27,6,7,9);r(x,27,5,6,24);r(x,27,5,1,17)
  r(x+1,34,4,1,10)
 stamp(17,15,dict(a=13,b=11,c=18,d=10),'''
 .....b..a..b..... ....b..a..b...... .....a..a..a..... .............aaaa
 ........aaaaa.... .......a..a...... .......a..a...... ccccccccccccccccc .bbbbbbbbbbbbbbb.
 ..bbccccccccbbd.. ...bbbbbbbbbbd... .....ddddddd..... ......ccccc......''')
 for x in [5,46]:
  disc(x,39,4,10);r(x-3,36,7,7,11);r(x-2,36,4,7,12);r(x-1,37,1,5,13);r(x-2,43,5,1,0)
 for x in [12,18,31]:
  r(x,48,5,1,18);r(x+1,49,3,2,16)
 box(2,51,50,10,10,12)
 for x in range(5,50,4):r(x,54,1,6,15)
 for x in [13,26,39]:r(x,58,2,5,0);box(x-3,56,8,4,24,17)
 for x in (18,34):
  r(x,31,2,6,9);p(x,32,12)
 for x in [23,26,39]:r(x,47,2,4,11);p(x,46,13)
 for x in range(3,52,6):p(x,29,17)
 # freight
 crate(134,43,13,12,16,17,15);crate(148,39,16,16,35,36,34);crate(165,47,11,8,4,5,3)
 box(131,54,49,7,32,4)
 for x in range(134,180,5):disc(x,57,1,4);p(x,57,1)
 for x in (151,159):r(x,40,2,14,33);r(x,40,2,1,5)
 line(136,52,144,45,16,2)
 for x in range(4,180,12):r(x,65,5,1,5)
 # berth
 r(0,67,180,8,0);r(0,67,180,1,5);r(0,69,180,3,33)
 for x in range(1,180,16):
  r(x,70,2,1,5);line(x,74,x+10,84,0,2)
 for x in [3,38,146,176]:pillar_base(x)
 r(0,98,180,6,0);r(0,98,180,1,3)
 for x in range(0,180,8):r(x,96,4,2,33)
 for x in [15,30,48,135,157]:
  r(x,72,3,1,12);r(x-2,71,7,1,16)
 # stubby salvage tug
 line(94,79,94,75,4);p(94,75,27)
 box(87,78,22,12,4,5)
 for j in range(6):r(90,80+j,18+j,1,22 if j<4 else 3)
 for x in [92,99,105]:line(x,80,x+2,84,1)
 r(94,80,4,1,36)
 for j,w in enumerate([41,46,49,50,50,48,46,40,35,32]):
  r(72,85+j,w,1,[5,4,4,11,10,33,33,32,32,0][j])
 for x in [78,88,109,117]:box(x,88,5,6,32,3)
 box(65,82,21,10,10,11);box(62,83,8,8,33,4);r(62,85,2,4,36)
 for x in range(72,84,3):r(x,85,2,4,15)
 r(96,87,6,2,5);r(103,87,2,2,5);r(116,87,3,1,18)
 r(70,79,12,3,33);r(71,79,9,1,4)
 r(85,81,3,6,16);r(90,93,17,2,0);r(93,93,10,1,3)
 p(113,86,3);r(111,87,2,1,3);r(95,85,6,1,4)
 return a
def pillar_base(x):
 box(x-4,73,9,28,2,3)
 for y in [78,91]:box(x-5,y,11,5,33,4)
dark=workshop(0);lit=workshop(1)
frames=[]
for i in [1,2,3,4]:
 a=[row[:] for row in lit];fan(i);frames.append([row[87:102] for row in a[18:33]])
strip=[sum(rows,[]) for rows in zip(*frames)]
brass=port()
for name,data in zip(['workshop_dark','workshop_lit','workshop_anim','brassmoor'],[dark,lit,strip,brass]):png(name,data)
sheet=dark+lit+brass
png('preview4',sheet,4);png('preview',sheet)
print('Rendered both rooms and four fan frames.')
regions={'strip':[79,6,30,5],'fan':[87,18,15,15],'indicator':[102,32,2,2],'lamp':[113,10,30,38],'floor':[110,48,41,8],'cabinet':[144,21,14,22]}
def inside(x,y,b):
 i,j,w,h=b
 return i<=x<i+w and j<=y<j+h
assert all(dark[y][x]==lit[y][x] or any(inside(x,y,b) for b in regions.values()) for y in range(64) for x in range(180))
anim=dict(texture='workshop_anim.png',target='workshop_lit.png',destination_xy=[87,18],frames_xywh=[[15*i,0,15,15] for i in range(4)],frame_ms=115,loop=True,blend='replace')
notes=dict(coordinates='Zero based from upper left. Feet are centered on the last boot row. Add (-4,-11) for the 9x12 sprite origin. Rectangles use x,y,width,height.',
 workshop=dict(player_feet=[137,51],cable_exit=[146,63],power_swap_xywh=regions,animation=anim),
 brassmoor=dict(feet=[[20,63],[70,63],[91,63],[115,63],[155,63]]),palette_by_png=used)
for name,obj in [('notes',notes),('workshop_anim',anim)]:
 with open(name+'.json','w') as out:json.dump(obj,out,indent=2)
