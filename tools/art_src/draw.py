from pathlib import Path
import re,json,zlib,struct
root=Path(__file__).resolve().parent
pal={k:bytes.fromhex(v) for k,v in re.findall(r'const (\w+) := Color\("(\w+)"',Path('/Users/timg/code/spacehands/game/core/palette.gd').read_text())}
parts=[]
special={}
sockets={}
def add(name,y,art,colors='',x=None):
    rows=art.split()
    n=24 if name in ('outer','dark','lit') else 18
    grid=['.'*n]*n
    for i,r in enumerate(rows,y):
        assert len(r)<=n,(name,r)
        a=(n-len(r))//2 if x is None else x
        grid[i]=('.'*a+r).ljust(n,'.')
        assert len(grid[i])==n
    key=dict(zip('fhsd',colors.split()))
    key.update(dict(zip('zvpmagktebwlcu','SOOT VOID PALE MIST HAZE GUNMETAL STEEL GOLD CREAM BRASS BONE COPPER UMBER RUST'.split())))
    used=sorted(set(''.join(grid))-set('.'))
    obj=dict(name=name.upper(),map=grid,key={c:key[c] for c in used})
    assert all(v in pal for v in obj['key'].values())
    if n==24:sockets[name]=obj
    elif name.isupper():parts.append(obj)
    else:special[name]=obj
add('RESISTOR',4,'''
hhhddhhhhddh
hfffddffffddff
hfffddffffddff
pphfffddffffddffpp
mmffffddffffddfsmm
aaffffddffffddfsaa
zzsfffddffffddsszz
sssddssssdds
zzzzzzzzzzzz
''','ORANGE CREAM COPPER UMBER')
add('OSCILLATOR',0,'''
pm
hh
hhff
hhffff
hhffffff
hhffffffff
hhfffdddffff
hhffffdfdffffs
hfffdddfdfdddffs
ffffffffffddffss
ffffffffffffss
ffffffffffss
ffffffffss
ffffffss
ffffss
ffss
ss
zz
''','CYAN BONE PETROL NIGHT')
add('DIODE',2,'''
..h..........hh...
..hhf........hfs..
..hffff......hfs..
..hffffff....hfs..
..hffffffff..hfs..
pphfffffffff.hfspp
mmfffffffffs.hfsmm
aafffffffffssffsaa
zzffffffffss.ff szz
..ffffffss...ffs..
..ffffss.....ffs..
..ffss.......ffs..
..ss.........sss..
..zz.........zzz..
'''.replace('ff s','ffs'),'RED APRICOT WINE')
add('TRANSISTOR',1,'''
hhhhhh
hhhfffffff
hhfffffffffs
hffffffffffffs
hffffffffffffs
hffffffffffffs
ffffffffff ffss
ffffffffffffss
fffffffffffsss
ssssssssssssss
zaazzzzaazzzzaaz
pm...pm...pm
pm...pm...pm
ma...ma...ma
ma...ma...ma
zz...zz...zz
'''.replace('ffffff ff','ffffffff').replace('zaazzzzaazzzzaaz','zaazzzaazzzaaz'),'GREEN CELADON PINE')
add('INDUCTOR',3,'''
.mmm...mmm...mmm..
pmfff.pmfff.pmfff.
mfffsamfffsamfffsa
mf..fsmf..fsmf..fs
mf..fsmf..fsmf..fs
mf..fsmf..fsmf..fs
ff..fsff..fsff..fs
ff..fsff..fsff..fs
ff..faff..faff..fa
fmaafffmaafffmaaff
.ffffs.ffffs.ffffs
.zzzzz.zzzzz.zzzzz
''','VIOLET MIST DUSK')
add('BATTERY',0,'''
.ppp....ppm.
.mma....mma.
hhhhhhhhhh
hffffffffffs
hffffffffffs
hffffffffffs
fffffddffffs
fffffddffffs
fffddddddffs
fffddddddffs
fffffddffffs
fffffddffffs
fffffffffffs
fffffffffffs
ffffffffffss
ssssssssssss
aaaaaaaaaa
zzzzzzzzzz
''','YELLOW BONE BRASS UMBER')
add('CAPACITOR',2,'''
.ppppm....ppppm.
pmmmmma..pmmmmma
maaaaaa..maaaaaa
hhffffs..hhffffs
hfffffs..hfffffs
hfffffs..hfffffs
ffffffs..ffffffs
ffffffs..ffffffs
ffffffs..ffffffs
ffffffs..ffffffs
fffffss..fffffss
.sssss....sssss.
.zzpmz....zpmzz.
...ma......ma...
...zz......zz...
''','BLUE CYAN ORBIT')
add('star',0,'''
...vvv...
...vwv...
vvvweevvv
vweeeeeev
.vweeetv.
..veetv..
.vwetetv.
.vevvvtv.
.vv...vv.
''',x=9)
add('bolt',0,'''
ppmm
aaaa
..weeeett...
.weeeett....
.weeeett.....
.weeeett......
.weeeett.......
..weeeeeeeeeett...
..weeeeeeeeett....
..tttttweeett.....
......weeett......
......weett.......
.....weett........
.....wett.........
....wet...........
....et............
...et.............
...z..............
''')
add('cell',1,'''
ppppmm
aaaaaaaa
ppmmmmmmmmma
akkkkkkkkkka
akwwffffffka
akeeeeeettka
akkkkkkkkkka
akwwffffffka
akeeeeeettka
akkkkkkkkkka
akwwffffffka
akeeeeeettka
akkkkkkkkkka
mmaaaaaaaaaa
kkkkkkkkkk
zzzzzzzzzz
''','YELLOW')
add('anchor',1,'''
akkkk........akkkk
akggg........akggg
akggz........akggz
akggz........akggz
akggz........akggz
akggkkkkkkkkkkkggz
akgggggggggggggggz
akgggggzzzzggggggz
akggggzkkaazgggggz
akggggzakkkzgggggz
akggggzkkkgzgggggz
akgggggzzzzggggggz
akgggggggggggggggz
kkkkkggggggggkkkkk
gggggzzzzzzzzggggg
zzzzz........zzzzz
''')
add('stone',2,'''
ggg...gg
gggggcgggg
gggggccgggg
gggggzccggggg
gggggzzggggggg
ggggggzgggggcggg
gggggggzgggccggg
ggcggggzzzzggggg
gccgggggzgggggggz
gggggggzzggggcczz
ggggggzzggccccczz
ccggggzcccczzzzz
ccccczzzzzzzzz
zzzzzzzzzzzz
''')
for name in ('outer','dark','lit'):
    grid=[list('v'*24) for i in range(24)]
    for y in range(24):
        for x in range(24):
            if x==23 or y==23:grid[y][x]='g'
            elif x==0 or y==0:grid[y][x]='z'
            elif name=='outer' and min(x,y)>1:grid[y][x]='z'
    if name!='outer':
        for x in (1,22):
            for y in range(10,14):
                for i in (x,2 if x==1 else 21):grid[y][i]=('eett' if name=='lit' else 'bbll')[y-10]
            if name=='lit':
                for y in range(14,21):grid[y][x]='t'
                grid[21][2 if x==1 else 21]='t'
        if name=='lit':
            grid[22][3:21]='t'*7+'e'*4+'t'*7
            grid[21][10:14]='ewwe'
    add(name,0,' '.join(map(''.join,grid)))
with (root/'parts.gd').open('w') as out:
    for label,items in [('PARTS',parts),('SPECIALS',special),('SOCKETS',sockets)]:
        data=json.dumps(items,indent='\t')
        print('const '+label+' := '+data+'\n',file=out)
W,H=13*104+24,560
pix=[bytearray(pal['OXIDE']*W) for _ in range(H)]
def paint(obj,x,y,scale,gray):
    for j,line in enumerate(obj['map']):
        for i,ch in enumerate(line):
            if ch=='.':continue
            rgb=pal[obj['key'][ch]]
            if gray:rgb=bytes([round(sum(a*b for a,b in zip(rgb,(.213,.715,.072))))])*3
            p=(x+i*scale)*3
            for r in range(scale):pix[y+j*scale+r][p:p+scale*3]=rgb*scale
for scale,left,top in [(1,12,10),(4,12,130)]:
    for j,well in enumerate([*sockets.values(),sockets['dark']]):
        for i,obj in enumerate(parts+[parts[4],*list(special.values())[1:],None]):
            x,y=left+i*26*scale,top+j*26*scale
            paint(well,x,y,scale,j==3)
            if obj:paint(obj,x+3*scale,y+3*scale,scale,j==3)
            if i==7:paint(special['star'],x+3*scale,y+3*scale,scale,j==3)
for i,obj in enumerate(parts):
    for j,well in enumerate(sockets.values()):
        x,y=384+i*26,10+j*26
        paint(well,x,y,1,False)
        paint(obj,x+3,y+3,1,False)
        paint(special['star'],x+3,y+3,1,False)
def chunk(tag,b):
    return struct.pack('>I',len(b))+tag+b+struct.pack('>I',zlib.crc32(tag+b))
(root/'parts_preview.png').write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',W,H,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(b'\0'+row for row in pix)))+chunk(b'IEND',b''))
print('Silver terminals catch the upper-left light. The gold return trace stays outside the part footprint. The native badge strip checks all seven colours.')
