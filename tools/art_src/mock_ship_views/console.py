"""The ship status console in three sizes, from one data model."""
from kit import Img, ICONS, MARK, STATE, seg

# One model: speed (result), hull (health), then the ship's fitted systems
# in a fixed order. Each system: level (how hard it's being worked, 0.1 =
# robot floor), health (ok / damaged / offline) and who holds it.
MAGPIE = {
    'speed': 2.9, 'trend': 1, 'hull': 0.92,
    'systems': [
        dict(key='elec', name='Electrical', level=0.71, who='you', health='ok'),
        dict(key='engine', name='Engine', level=0.10, who='robot', health='ok'),
        dict(key='helm', name='Helm', level=0.44, who='hand', name_who='Oda', health='ok'),
        dict(key='cargo', name='Cargo', level=0.10, who='robot', health='ok'),
    ],
}

TROUBLE = {
    'speed': 1.4, 'trend': -1, 'hull': 0.38,
    'systems': [
        dict(key='elec', name='Electrical', level=0.71, who='you', health='ok'),
        dict(key='engine', name='Engine', level=0.30, who='robot', health='damaged'),
        dict(key='helm', name='Helm', level=0.62, who='hand', name_who='Oda', health='ok'),
        dict(key='weapons', name='Weapons', level=0.55, who='hand', name_who='Gus', health='ok'),
        dict(key='shields', name='Shields', level=0.0, who='robot', health='offline'),
        dict(key='cargo', name='Cargo', level=0.10, who='robot', health='ok'),
    ],
}

BIG = {
    'speed': 4.6, 'trend': 1, 'hull': 0.81,
    'systems': [
        dict(key='elec', name='Electrical', level=0.71, who='you', health='ok'),
        dict(key='engine', name='Engine', level=0.66, who='hand', name_who='Moss', health='ok'),
        dict(key='helm', name='Helm', level=0.80, who='hand', name_who='Cora', health='ok'),
        dict(key='weapons', name='Weapons', level=0.10, who='robot', health='ok'),
        dict(key='shields', name='Shields', level=0.10, who='robot', health='ok'),
        dict(key='sensors', name='Sensors', level=0.10, who='robot', health='ok'),
        dict(key='mining', name='Mining', level=0.52, who='hand', name_who='Gus', health='damaged'),
        dict(key='life', name='Air', level=0.10, who='robot', health='ok'),
        dict(key='cargo', name='Cargo', level=0.10, who='robot', health='ok'),
    ],
}


def state_of(s):
    if s['health'] != 'ok':
        return s['health']
    return s['who']


def hull_col(h):
    return 'GREEN' if h > 0.66 else ('MUSTARD' if h > 0.33 else 'RED')


def speed_col(d):
    return 'CREAM'


# ------------------------------------------------------------------ TICK 8 px
def tick(im, x, y, w, d, bg='VOID'):
    """8 px: speed, hull, then one icon per system with a 1px level line.
    Rides on the seam above a puzzle."""
    im.r(x, y, w, 8, bg)
    cx = x + 2
    im.stamp(ICONS['speed'], cx, y, 'CREAM')
    cx = im.micro('x%.1f' % d['speed'], cx + 8, y + 1, 'CREAM') + 1
    im.stamp(['.#.', '###'] if d['trend'] > 0 else ['###', '.#.'], cx, y + 2,
             'GREEN' if d['trend'] > 0 else 'ORANGE')
    cx += 6
    hc = hull_col(d['hull'])
    im.stamp(ICONS['hull'], cx, y, hc)
    cx = im.micro('%d' % round(d['hull'] * 100), cx + 8, y + 1, hc) + 4
    for s in d['systems']:
        st = state_of(s)
        ic, on, off = STATE[st]
        im.stamp(ICONS[s['key']], cx, y, ic)
        seg(im, cx, y + 7, 7, s['level'], on, off, w=1, h=1, gap=0)
        if s['who'] in ('you', 'hand') and st not in ('damaged', 'offline'):
            im.p(cx + 7, y, 'GOLD' if s['who'] == 'you' else 'CREAM')
        cx += 10
    return cx


# ----------------------------------------------------------------- STRIP 16 px
CELL = 22


def strip(im, x, y, w, d, max_cells=None):
    """16 px: a speed plate, a hull plate, then 22 px system cells."""
    im.r(x, y, w, 16, 'NIGHT')
    im.hl(x, y, w, 'DUSK')
    im.hl(x, y + 15, w, 'VOID')
    # speed plate
    im.r(x + 1, y + 2, 30, 12, 'VOID')
    im.stamp(ICONS['speed'], x + 2, y + 4, 'GOLD')
    ex = im.text('x%.1f' % d['speed'], x + 9, y + 4, 'CREAM')
    im.stamp(['.#.', '###'] if d['trend'] > 0 else ['###', '.#.'], ex + 1, y + 6,
             'GREEN' if d['trend'] > 0 else 'ORANGE')
    # hull plate
    hx = x + 33
    hc = hull_col(d['hull'])
    im.stamp(ICONS['hull'], hx + 1, y + 2, hc)
    seg(im, hx + 1, y + 11, 4, d['hull'], hc, 'DUSK', w=4, h=2, gap=1)
    im.micro('%d' % round(d['hull'] * 100), hx + 10, y + 3, hc)
    cx = hx + 23
    im.vl(cx - 2, y + 2, 12, 'DUSK')
    room = (x + w - cx) // CELL
    systems = d['systems']
    more = 0
    if len(systems) > room:
        more = len(systems) - (room - 1)
        # fixed positions: the fit order never reshuffles; the overflow
        # cell carries a fault pip if anything hidden needs attention
        hidden = systems[room - 1:]
        systems = systems[:room - 1]
        fault = any(s['health'] != 'ok' for s in hidden)
    for s in systems:
        st = state_of(s)
        ic, on, off = STATE[st]
        if st == 'damaged':
            im.r(cx, y + 1, CELL - 1, 14, 'WINE')
        im.stamp(ICONS[s['key']], cx + 1, y + 2, ic)
        mk = 'robot' if s['who'] == 'robot' else 'hand'
        mc = {'you': 'GOLD', 'hand': 'CREAM', 'robot': 'SLATE'}[s['who']]
        if st == 'offline':
            mc = 'DUSK'
        im.stamp(MARK[mk], cx + 10, y + 3, mc)
        if s['who'] == 'you':
            im.hl(cx + 10, y + 1, 3, 'GOLD')
        if st == 'damaged':
            im.stamp(['#', '#', '#', '.', '#'], cx + 16, y + 3, 'RED')
        seg(im, cx + 1, y + 11, 5, s['level'], on, off, w=3, h=2, gap=1)
        cx += CELL
    if more:
        im.r(cx, y + 2, CELL - 3, 12, 'VOID')
        im.text('+%d' % more, cx + 2, y + 4, 'HAZE')
        if fault:
            im.r(cx + 14, y + 3, 2, 5, 'RED'); im.r(cx + 14, y + 9, 2, 2, 'RED')
    return y + 16


# ----------------------------------------------------------------- BOARD rows
def board(im, x, y, w, d, row=11, title=True):
    """The full console: one row per system. The row IS the duty seat, so
    status and who's working it are read together."""
    if title:
        im.text('SPEED', x + 2, y + 2, 'GOLD')
        ex = im.text('x%.1f' % d['speed'], x + 34, y + 2, 'CREAM')
        im.text('robots alone x1', ex + 6, y + 2, 'SLATE')
        y += 12
    rows = [dict(key='hull', name='Hull', level=d['hull'], who=None, health='hullrow')] + d['systems']
    for i, s in enumerate(rows):
        if i % 2 == 0:
            im.r(x, y, w, row, 'NIGHT')
        if s['health'] == 'hullrow':
            c = hull_col(s['level'])
            im.stamp(ICONS['hull'], x + 2, y + 2, c)
            im.text('Hull', x + 12, y + 2, 'HAZE')
            seg(im, x + 62, y + 4, 10, s['level'], c, 'DUSK', w=4, h=3, gap=1)
            im.micro('%d%%' % round(s['level'] * 100), x + 114, y + 3, c)
            im.text('integrity', x + 134, y + 2, 'SLATE')
            y += row
            continue
        st = state_of(s)
        ic, on, off = STATE[st]
        im.stamp(ICONS[s['key']], x + 2, y + 2, ic)
        nc = {'damaged': 'RED', 'offline': 'SLATE'}.get(st, 'HAZE')
        im.text(s['name'], x + 12, y + 2, nc)
        seg(im, x + 62, y + 4, 10, s['level'], on, off, w=4, h=3, gap=1)
        im.micro('%d%%' % round(s['level'] * 100), x + 114, y + 3, on if st != 'offline' else 'SLATE')
        if st == 'offline':
            who, wc = 'offline', 'SLATE'
        else:
            who = {'you': 'You', 'robot': 'robot'}.get(s['who'], s.get('name_who', 'hand'))
            wc = {'you': 'GOLD', 'robot': 'SLATE'}.get(s['who'], 'CREAM')
        if st == 'damaged':
            who = who + ' !'
        mk = 'robot' if s['who'] == 'robot' else 'hand'
        im.stamp(MARK[mk], x + 134, y + 3, wc)
        im.text(who, x + 140, y + 2, wc)
        y += row
    return y
