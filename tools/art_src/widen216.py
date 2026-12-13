import os,shutil,re
D=os.environ['D']+'/'
A=os.environ['A']+'/'
def src(n,l,h):return ''.join(open('tools/art_src/'+n+'.py').readlines()[l-1:h])
exec(src('rooms',1,1)+src('rooms',3,44).split('def fan')[0])
rgbpng=png
exec(src('art2',6,11))
assert rgb==list(map(bytes.fromhex,re.findall('Color\\("([0-9a-f]{6})"',open('game/core/palette.gd').read())))
def read(f):
 b=open(f+'.png','rb').read();w,h=struct.unpack('>II',b[16:24]);k=4 if b[25]==6 else 3
 i=b.index(b'IDAT');d=zlib.decompress(b[i+4:i+4+int.from_bytes(b[i-4:i],'big')])
 assert len(d)==h*(1+w*k) and not any(d[::1+w*k])
 return [[rgb.index(d[j:j+3]) for j in range(i+1,i+1+w*k,k) if k==3 or d[j+3]==255] for i in range(0,len(d),1+w*k)],k
def p(x,y,c):
 if -18<=x<198 and 0<=y<len(a):a[y][x+18]=c
exec(src("rooms",232,234).split("dark=")[0])
sheet=[]
for n in 'hull_top hull_top_128 upper_deck workshop_dark workshop_lit brassmoor title'.split():
 old,k=read(A+n);h=len(old);random.seed(h)
 a=[[0]*216 for _ in old]
 for _ in range(16):p(random.choice([-18,180])+random.randrange(18),random.randrange(h),random.choice([2,3,4,5]))
 if h==150:
  exec(src('art2',134,160).replace('25,180','25,198').replace('225','270').replace('1190','1340'))
  exec(src('art2',194,197).replace('range(180)','range(216)').replace('(x+y)','(x-18+y)'))
 elif h in (16,40):
  for x in range(-18,198):
   y=(18+(abs(x-90)-33)**2//170 if h==40 else 5+(abs(x-90)-45)**2//240)
   if y<h-1:
    r(x,y,1,h-1-y,33 if h==40 else 32);p(x,y,5 if h==40 else 2)
    if h==40:p(x,y+1,4)
    p(x,h-2,32)
  if h==16:r(-18,15,216,1,0)
 elif h in (48,64):
  f=39 if h==48 else 48
  r(-18,0,216,f,1)
  for x in [-23,179]:
   box(x,4,26,f-5,2,3,1)
  for y in [11, f-9,f-5]:r(-18,y,216,1,3)
  for x in [-16,-10,186]:
   r(x,3,5,f-3,0);r(x+1,3,3,f-4,15 if x==-10 else 33);r(x+1,3,1,f-5,16 if x==-10 else 4)
   for y in [13,29]:box(x-1,y,7,5,33,4)
  crate(183,f-11,14,11,3,4,1)
  for x in (2,177):pillar(x,f)
  r(-18,0,216,4,0);r(-18,1,216,2,33)
  if h==64:
   r(-18,0,216,7,0);r(-18,2,216,3,33);line(189,1,194,6,1,3)
  r(-18,f,216,1,4)
  if h==48:
   for x in (-27,162,189):box(x,40,27,7,32,33);r(x+3,43,2,1,4)
  else:
   r(-18,49,216,6,3);r(-18,55,216,1,5)
   for x in (-24,0,168,192):
    line(x,49,x-4,54,1);box(x,56,24,8,1,3);r(x+3,59,2,2,4)
 elif h==128:
  r(-18,0,216,90,1)
  exec(src('scene128',42,47).replace('range(180)','range(-18,198)'))
  for x in (-16,-7,185,194):p(x,17+random.randrange(4),4)
  for x in (0,189):
   for y in range(24):
    i=x+round((90-x)*(24-y)**2/1900)
    r(i-1,y,4,1,0);p(i+2,y,3 if y>10 else 1)
  top=a[:24];a=a[24:]
  for x in range(-18,198):
   y=9+round((x-83)**2/145)
   for j,c in enumerate([5,4,3,3,2,3,4,3]):p(x,y+j,c)
   if x%21<2:r(x,0,1,53,0)
   if x%21==2:r(x,0,1,53,3)
  for _ in range(24):p(random.randrange(-18,198),random.randrange(6,47),4)
  exec('if True:\n'+src('rooms',159,164).replace('r(0,','r(-18,').replace(',180,',',216,').replace('range(0,216','range(0,216'))
  line(-15,61,-19,66,2);line(0,61,-4,66,2)
  for x in range(183,198):r(x,30-x//12,1,18+x//12,20)
  for x,y in [(-11,16),(-6,33),(-16,28),(187,11),(193,26),(185,38)]:p(x,y,4)
  for x in (-13,190):
   line(x,4,x,32,33);box(x-3,31,7,5,34,3);r(x-1,34,3,1,17)
  crate(-17,47,14,13,16,17,15);crate(184,49,14,11,3,4,1)
  for x in (-8,184,196):r(x,65,5,1,5)
  exec('if True:\n'+src('rooms',208,213).replace('r(0,','r(-18,').replace(',180,',',216,').replace('range(1,','range(-15,').replace('range(0,','range(-16,'))
  line(-9,74,12,95,2,2);line(177,74,198,95,2,2);line(193,74,214,95,2,2)
  a=top+a
 for row,o in zip(a,old):
  assert len(o)==180
  row[18:198]=o
 (png if k==4 else rgbpng)(D+n,a)
 assert read(D+n)==(a,k)
 for i,row in enumerate(a):
  b=[c for c in row for _ in range(2)]
  sheet.append(b[:])
  if i%3==0:
   for x in (35,396):b[x]=3 if b[x] in [0,1,2,32,33] else 2
  sheet.append(b)
 sheet.extend([[32]*432]*8)
rgbpng(D+'preview',sheet[:-8])
for n,key in [('workshop_anim.json','destination_xy'),('brassmoor.json','feet')]:
 obj=json.load(open(A+n))
 for pair in ([obj[key]] if key=='destination_xy' else obj[key]):pair[0]+=18
 json.dump(obj,open(D+n,'w'),indent=2)
shutil.copyfile(A+'workshop_anim.png',D+'workshop_anim.png')
