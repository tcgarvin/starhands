import zlib,struct,json,math,random,os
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
import re
assert list(colors.values())==re.findall(r'Color\("([0-9a-f]+)"',open('game/core/palette.gd').read())
D=os.environ['D']+'/'
def read(n):
 b=open(n+'.png','rb').read();k=4 if b[25]==6 else 3
 data=zlib.decompress(b[b.index(b'IDAT')+4:])
 return [[rgb.index(data[i:i+3]) for i in range(j+1,j+180*k+1,k)] for j in range(0,len(data),180*k+1)]
R='game/art/rooms/'
start(24,1)
for x in range(180):
 y=6+round((x-90)**2/1200)
 r(x,0,1,y,0)
 p(x,y,2);p(x,y+2,0)
 if x%18<3:r(x,y,1,3,2)
 if x%21 in (5,6,9):line(x,23,x+4,17,2)
for _ in range(50):p(random.randrange(180),random.randrange(11,23),random.choice([2,3,4,5]))
for x in range(0,180,21):
 for y in range(24):
  i=x+round((90-x)*(24-y)**2/1900)
  r(i-1,y,4,1,0);p(i+2,y,3 if y>10 else 1)
 r(x-2,21,7,3,0);r(x-1,21,5,1,34);p(x+2,22,35)
for l,u,h in [(0,45,10),(2,45,7),(128,180,9),(148,182,10)]:
 for x in range(l,u):p(x,8+round(h*4*(x-l)*(u-x)/(u-l)**2),0)
for x in [65,80]:r(x,6,1,9,0);p(x,12,4)
box(61,13,24,10,38,11)
stamp(64,16,{'a':13},'..a....a..aaa.aaa .a....aa....a.a.a aaaaa..a..aaa.aaa .a.....a..a...a.a ..a...aaa.aaa.aaa')
br=read(R+'brassmoor')
town=a+br
png(D+'brassmoor',town)
assert read(D+'brassmoor')[24:]==br
json.dump(dict(feet=[[x,87] for x in [20,70,91,115,155]]),open(D+'brassmoor.json','w'))
start(16,0)
for x in range(180):
 y=5+max(0,abs(x-90)-45)**2//240
 r(x,y,1,15-y,32);p(x,y,2)
 if x%24:r(x,y+4,1,10,33);p(x,y+4,4 if y>=6 else 3)
 if x%24 in [3,21]:p(x,y+6,4)
r(0,14,180,1,32);r(0,15,180,1,0)
for x in range(52,128):
 y=3+max(0,abs(x-90)-26)*2//3
 for j,c in enumerate([0,2,32,0]):p(x,y+j,c)
 r(x,y+4,1,9-y,1);p(x,13,0);p(x,14,4)
for x,y,c in [(69,10,5),(79,8,3),(93,11,6),(105,9,4),(109,11,3),(61,11,4)]:p(x,y,c)
for x in [55,71,87,103,119]:
 line(x+4,6,x,12,0,2);line(x+6,6,x+2,12,2)
for x in (28,134):
 box(x,9,18,6,15,16)
 for i in (x+2,x+15):p(i,11,17)
png(D+'hull_top_128',a)
ship=a+read(R+'upper_deck')+read(R+'workshop_lit')
assert len(ship)==len(town)==128
png(D+'preview',[l+r for l,r in zip(town,ship)],3)
