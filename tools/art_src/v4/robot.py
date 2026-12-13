"""Robot parts for chars.py. The contours, including the gaps in handles
and forks, are inked by hand. Coordinates match the human crew rig.
"""
from v3 import ramps

# Each lamp has a bright core and a darker filament that survives a blink.
CODES = {ch: (slot, i) for slot, keys in (
    ('metal', '0sSH'), ('brass', 'xgG+'), ('shell', 'zaA!'),
    ('patch', 'tbB^'), ('eye', 'eEwW'), ('boots', 'D')
) for i, ch in enumerate(keys)}

BLINK = dict(CODES, w=CODES['0'], W=CODES['0'], E=CODES['e'])

ENAMEL = ramps.RAMPS['ENAMEL']['cols']
BRASS = ramps.RAMPS['BRASS']['cols']
NAVY = ['NIGHT', 'SLATE', 'STEEL', 'HAZE']
WHITE = ['SLATE', 'HAZE', 'PALE', 'BONE']
RUST = ['UMBER', 'RUST', 'COPPER', 'ORANGE']
AMBER = ['RUST', 'ORANGE', 'CREAM', 'BONE']
ICE = ['PETROL', 'AQUA', 'CYAN', 'ICE']


def piece(x, y, rows, group='body'):
    return dict(x=x, y=y, rows=rows.split(), group=group)


def head(x, y, rows):
    return piece(x, y, rows, 'head')


# Face plates sit slightly forward of the pivot. The return on the left
# carries a hinge or thumb screw. Leave a dark well around each lamp.
SHAPES = {
    'radio': [
        piece(10, 20, """
        ..0zzzzzzz0
        .z!!AAAAA!Az
        z!AAAAAaaAAaz
        zAAaAAz^BB^az
        zaAaAAzBssBaz
        zaAaAAzbBBbaz
        .zaAAAAaaaAz
        .zaaaAA!AAaz
        ..zggG+Gggz
        ..0ss00sss0
        """),
        head(8, 8, """
        ...aa!!!!AAAAaz
        ..a!HAAAAAAa!AAz
        .z!AA!Aaaaaaaaaz
        .zAAza000000000z
        x+Gxz0s00000000z
        G+gxz00Ww000Ww0z
        Gxggz00EE000EE0z
        .xxaz0000000000z
        .zaAAa000SS000az
        ..zaaaAAAAAAAAz
        ...zzzzzzzzzzz
        """),
    ],
    'bell': [
        piece(9, 20, """
        ....0zzzzzz0
        ..za!!!AAAAaz
        .z!AHAaAAA!AAz
        zaAAaAAAaaAAAAz
        zAAAaAAa^BBB!Az
        zAAazAAaBHsBAaz
        zaAazAAabBBBaa0
        .zaaaaaAAAAaaz
        ..zggGG++GGgz
        ...0zzzzzzz0
        """),
        head(9, 7, """
        ......a!!!Aa
        ....a!!AAAAAaz
        ...a!AAAAAAA!Az
        ..z!AAAAAaaaAAaz
        ..zAAAagG+++GGgx
        .aAAAax+G0000Ggx
        z!AAtb+G00Ww00Gx
        zAaatBGG0Wwww0gx
        .zaatBgG00EE00gx
        ..zaaaxgG0000gx
        ...zaaaagggggx
        ....zzzzzzzz
        """),
    ],
    'can': [
        piece(9, 20, """
        .zzzzzzzzzzzz
        z!!!AAA!AAA!Az
        zAAAAAAbHHbAAz
        zaAaAAAb^^bAaz
        .zaaAAAb^BbAz
        ..zaAAAbBBbaz
        ...zaAAabbaz
        ...0gG+GGgx0
        ...0SssSSss0
        ...0sssssss0
        """),
        head(10, 6, """
        ....aa!!!!Aaa
        ..a!!AAAAAAAaz
        .z!A!AAaaAAAAz
        .zAAAaz0000000z
        .zAAaz00000000z
        .zAaaz0Ww00Ww0z
        x+Ggaz0ww00ww0z
        Ggggaz0EE00EE0z
        xggxaz00000000z
        .zaaAAaAAAAAAz
        .zaaAAAs0s0saz
        ..zaaaaAAAAaz
        ...zzzzzzzzz
        """),
    ],
    'box': [
        piece(10, 20, """
        ...0zzzzzz0
        ..z!AAAAA!az
        ..zAAAaaAAaz
        .zAAAzBBBBaaz
        .zAAAz^BtBbaz
        z!AAAzBBBBbaz
        zAAAaaaaAAAaz
        zaaAAAAAA!AAz
        zggGGG+GGGggz
        .0zzzzzzzzz0
        """),
        head(7, 10, """
        ..aa!!!!AAAAAAaaa
        .a!!HAAAA!AAAAaAaz
        .zAAAag++GgaaG+Ggx
        xGgAagG000Gxg000Gx
        G+gAaG0Ww00G0Ww0gx
        GgxAag0EE00g0EE0gx
        .zAAaag000gag00gx
        .zaaaaAgggAAAggaz
        ..zzzzzzzzzzzzzz
        """),
    ],
}

# The collar squashes behind the chin when breathing.
COLLAR = piece(12, 17, """
..0S0Ss0
.0ss0ss0
xgG++GGgx
.xgggggx
""")

AERIAL = head(10, 3, """
.+G
.Gg
..S
..sS
..xGg
""")
HANDLE = head(11, 5, """
..SGGGGgs
.SGxxxxggs
.gx.....gx
.gx.....gx
xGgx...xGgx
""")
STACK = head(10, 4, """
x+GGgx
.xggx
.SSs0
.Sss0
xGGGgx
""")
# A soft loop of spare cable and a spanner tucked behind the shoulder.
CABLE = piece(5, 21, """
...sSSss
..S0..0s
.s0...0s
.S0...s0
sS....s0
s0....s0
s0....s0
s0....s0
.S0..s0
.sSss0
..000
""")
TOOL = piece(2, 14, """
.S...S
SH...HS
SH..HSs
.SHHSS0
..sHS0
...sHS0
....sHS0
.....sHS0
......sHS0
.......sHS0
""")
KEY = piece(3, 17, """
..G+G
.G..xg
.G..xg
..G+g
...GgGGGG
..G+g
.G..xg
.G..xg
..ggg
""")


def variant(shape, shell, patch, eye, *extras):
    return dict(shape=shape, extras=extras, ramps=dict(
        shell=shell, patch=patch, eye=eye, brass=BRASS,
        metal=['VOID', 'GUNMETAL', 'HAZE', 'PALE'], boots=['VOID']))


# Seat order. Each second paint job also changes the outline.
VARIANTS = [
    variant('radio', ENAMEL, WHITE, AMBER, AERIAL, CABLE),
    variant('bell', RUST, ENAMEL, AMBER, STACK),
    variant('can', WHITE, NAVY, ICE, KEY),
    variant('box', BRASS, NAVY, ICE, HANDLE, TOOL),
    variant('radio', NAVY, WHITE, ICE, TOOL),
    variant('bell', ENAMEL, BRASS, ICE, CABLE),
    variant('can', BRASS, ENAMEL, AMBER, TOOL),
    variant('box', ramps.RAMPS['PLUM']['cols'], WHITE, AMBER, dict(AERIAL, y=5), CABLE),
]

# The hanging clamp is open. At work the top jaw reaches the same
# switch as a human hand, with three more pixels of piston travel.
SHOULDER = piece(8, 20, """
..aaa
.a!!Aaz
z!AAxGx
zAAax+g
.zaazgx
..zzzz
""")
HANG = piece(8, 24, """
.0SSs0
.0sSs0
.x+Ggx
.z!AAz
.zA!Az
.0aaa0
.0SHSs
..H0.S
..S..S
""")
FAR = piece(20, 21, """
zaaaz
zaAAaz
..zaaz
..0Ss0
..0ss0
..xGgx
..zaaz
..zaaz
..0ss0
..sSSs
..S0.S
""")
FAR_WORK = dict(FAR, x=18)
ARMS = {
    'hang': [FAR, HANG],
    'back': [piece(20, 21, """
    zaaz
    zaAaz
    .zaaz
    ..0Ss0
    ...0sgGxxSS
    ....0gaaasS
    .....0zz0.S
    """), piece(3, 23, """
    ......0Ss0
    .....0SSs0
    ....x+Gs0
    ...z!AAg
    ..0aAAz
    .Ss0zz
    S0.S
    s..s
    """)],
    'fwd': [piece(16, 21, """
    ...zaaz
    ..zaAaz
    .zaaz
    .0Ss0
    0ss0
    xGgx
    zaaz
    zaaz
    0ss0
    sSSs
    s0.S
    """), piece(11, 23, """
    0ss0
    0SHSs0
    .0sS+Gz!AAzSHS
    ..0sggAAAAzS
    ....0zaaaz0sS
    """)],
    'reach': [FAR_WORK, piece(12, 22, """
    0ss0
    0SHS0..zAz0SH
    .0sHSsx+!AzH
    ..0sSSgGAazSS
    ...0ssxgzz0
    ....0000
    """)],
    'press': [FAR_WORK, piece(12, 21, """
    ..........zzz
    .00000000x!AAzS
    0SHSSHSsG+AAAzSH
    0ssSSsssGgAAazS
    .0000000xxzzz0sS
    """)],
}
ARMS['pass'] = ARMS['hang']


def leg(path, near):
    # A brass knee between two steel rods. The passing foot lifts two
    # rows by folding the upper rod underneath the skirt.
    rod = ('0Ss0', '0HS0', 'x+Gg', 'xggx', '0HS0', '0Ss0') if near else (
        '0ss0', '0Ss0', 'xGgx', 'xggx', '0Ss0', '0ss0')
    shoe = ('z!AAaz', 'zAAa!Az', '0aasaa0', 'DD.DDD') if near else (
        'zaAaaz', 'zaaaAaz', '0zasss0', 'DD.DDD')
    if len(path) == 4:
        rod = rod[2:]
    left = min(path) - 1
    rows = ['.' * (x - left) + s for x, s in zip(path, rod)]
    rows.extend('.' * (path[-1] - 1 - left) + s for s in shoe)
    return piece(left, 29, ' '.join(rows), 'legs')


STAND = [12, 12, 11, 11, 11, 11], [17, 17, 18, 18, 18, 18]
BACK = [12, 11, 10, 10, 9, 8]
FRONT = [17, 18, 19, 19, 20, 20]
PLANT = [15, 15, 14, 14, 14, 14]
LIFT = [12, 11, 10, 9]
LEGS = {name: [leg(far, False), leg(near, True)]
        for name, near, far in [
            ('stand', *STAND), ('contactA', FRONT, BACK), ('passA', PLANT, LIFT),
            ('contactB', BACK, FRONT), ('passB', LIFT, PLANT)]}

# Use the same ordered layers for previews and runtime. Only the pose
# changes during a cycle, so each chassis and livery is stored once.
DATA = dict(codes=CODES, blink=BLINK, shapes=SHAPES, variants=VARIANTS, arms=ARMS,
            legs=LEGS, collar=COLLAR, shoulder=SHOULDER)


def layers(variant, frame):
    _, legs, arms, hdy, bdy = frame
    far, near = ARMS[arms]
    body, face = SHAPES[variant['shape']]
    parts = [far, *variant['extras'], *LEGS[legs], body, COLLAR, face, near, SHOULDER]
    shift = dict(head=hdy, body=bdy, legs=0)
    return [(i, p['x'], p['y'] + shift[p['group']], p['rows']) for i, p in enumerate(parts)]
