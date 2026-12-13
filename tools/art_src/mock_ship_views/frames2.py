"""Round 2 mockups: top-down NAV and SHIP (nose right), side-on DECK."""
import os, math
from kit import Img, load, panel, button, stars, ICONS, MARK
import console as C
import views as V
import topdown as T
import frames as F

OUT = os.path.join(os.path.dirname(__file__), 'out2')
os.makedirs(OUT, exist_ok=True)
W, H = 180, 320
BANDH, STRIPH = 14, 16
PIC = 320 - 152 - BANDH - STRIPH          # 138
CTOP = PIC + BANDH + STRIPH
LABELS = ['NAV', 'SHIP', 'DECK']

TUG_ROOMS = [(6, 34, 'engine', 0), (34, 60, 'elec', -1), (34, 60, 'cargo', 1),
             (60, 86, 'bunks', -1), (60, 86, 'galley', 1), (86, 108, 'helm', 0)]


def flip(im):
    o = Img(im.w, im.h, None); o.a = [r[::-1] for r in im.a]; return o


def band(im, y, sel, h=BANDH):
    im.r(0, y, im.w, h, 'VOID')
    gap = 2
    bw = (im.w - 4 - gap * 2) // 3
    for i, l in enumerate(LABELS):
        x = 2 + i * (bw + gap)
        on = i == sel
        im.r(x + 1, y + 1, bw - 2, h - 3, 'ORANGE' if on else 'DUSK')
        im.r(x, y + 2, bw, h - 5, 'ORANGE' if on else 'DUSK')
        im.hl(x + 1, y + 1, bw - 2, 'CREAM' if on else 'SLATE')
        im.hl(x + 1, y + h - 2, bw - 2, 'RUST' if on else 'NIGHT')
        im.text(l, x + (bw - im.tw(l)) // 2, y + 3, 'VOID' if on else 'HAZE')


def space(w, h, seed=11, streak=5):
    im = Img(w, h, 'VOID')
    stars(im, 0, 0, w, h, seed=seed, dens=0.010)
    stars(im, 0, 0, w, h, seed=seed + 3, dens=0.005, streak=streak)
    return im


def nav(w, h, passing=None, mode='cruise'):
    im = space(w, h)
    cy = h // 2 + 4
    if h > 80:
        # Brassmoor's ring falling behind at the left edge, Kettle Reach ahead
        for a in range(360):
            px = -34 + 52 * math.cos(math.radians(a)) * 0.6
            py = cy - 8 + 52 * math.sin(math.radians(a))
            for t, c in enumerate(['DUSK', 'SLATE', 'STEEL', 'HAZE', 'SLATE']):
                im.p(int(px) + t, int(py), c)
        im.text('Brassmoor', 4, 18, 'SLATE')
        kx, ky = w - 16, cy - 30
        im.r(kx, ky + 3, 9, 3, 'SLATE'); im.r(kx + 3, ky, 3, 9, 'SLATE'); im.p(kx + 4, ky + 4, 'CYAN')
        im.text('Kettle Reach', kx - 58, ky + 1, 'STEEL')
    me = T.render('tug', 44)
    im.paste(me, 52, cy - me.h // 2)
    im.p(52 + 6 + 22, cy - me.h // 2 - 4, 'GOLD'); im.hl(52 + 6 + 21, cy - me.h // 2 - 5, 3, 'GOLD')
    if passing == 'oncoming':
        other = flip(T.render('hauler', 64))
        im.paste(other, 96, cy - 30 - other.h // 2 if h > 80 else 2)
    if passing == 'overtaking':
        other = T.render('cutter', 34)
        im.paste(other, 120, cy + 22)
    return im


def ship(w, h, mode='cruise'):
    im = space(w, h, seed=7, streak=4 if mode == 'cruise' else 0)
    L = 120
    m, Wd, cy0 = T.build_mask('tug', L)
    crew = [(16, cy0 - 2, 'robot'), (42, cy0 - 12, 'you'), (48, cy0 + 6, 'robot'),
            (70, cy0 - 10, 3), (68, cy0 + 5, 1), (94, cy0 - 2, 'robot')]
    p = T.render('tug', L, roof=False, rooms=TUG_ROOMS, crew=crew)
    x0 = 4 if mode == 'cruise' else 0
    y0 = (h - p.h) // 2 + 6
    if mode == 'mining':
        # a rock ahead of the bow, the cutter beam from the helm-side arm
        ax, ay = w - 18, y0 + p.h // 2 + 2
        for j in range(-20, 21):
            for i in range(-16, 17):
                q = (i / 16) ** 2 + (j / 20) ** 2 + 0.08 * math.sin(i * 1.3 + j)
                if q < 1:
                    im.p(ax + i, ay + j, 'STONE' if i + j < -10 else ('CHAR' if i + j < 6 else 'SOOT'))
        for i, j in [(-6, -8), (2, 4), (-3, 10), (6, -12), (-9, 2)]:
            im.p(ax + i, ay + j, 'CHALK')
        bx = x0 + p.w - 6
        for i in range(bx, ax - 14):
            im.p(i, ay, 'ACID' if i % 3 else 'LIME'); im.p(i, ay + 1, 'MOSS')
        im.p(ax - 15, ay - 1, 'LIME'); im.p(ax - 14, ay + 2, 'ACID')
    if mode == 'combat':
        foe = flip(T.render('cutter', 52, style='iron'))
        im.paste(foe, w - foe.w + 14, 4)
        for k in range(3):
            im.p(w - 50 - k * 10, 22 + k * 6, 'ROSE'); im.p(w - 49 - k * 10, 22 + k * 6, 'RED')
        for k in range(3):
            im.p(x0 + p.w - 10 + k * 9, y0 - 2 - k * 4, 'ICE'); im.p(x0 + p.w - 11 + k * 9, y0 - 2 - k * 4, 'CYAN')
    im.paste(p, x0, y0)
    return im


def big_ship(w, h):
    im = space(w, h, seed=9, streak=4)
    rooms = [(6, 26, 'engine', 0), (26, 46, 'cargo', -1), (26, 46, 'cargo', 1), (46, 66, 'elec', -1),
             (46, 66, 'galley', 1), (66, 86, 'bunks', -1), (66, 86, 'bunks', 1),
             (86, 106, 'bunks', -1), (106, 126, 'galley', -1), (86, 126, 'cargo', 1),
             (126, 144, 'helm', 0)]
    m, Wd, cy = T.build_mask('liner', 150)
    crew = [(12, cy - 2, 'robot'), (52, cy - 12, 'you'), (60, cy + 6, 1), (74, cy - 10, 2), (96, cy - 12, 3),
            (112, cy + 6, 'robot'), (134, cy - 2, 'robot'), (32, cy + 6, 'robot')]
    p = T.render('liner', 150, roof=False, rooms=rooms, crew=crew)
    im.paste(p, (w - p.w) // 2 + 4, (h - p.h) // 2 + 6)
    return im


def deck(w, h):
    return V.deck_view(w, h)


def screen(pic, sel, counter, d=C.MAGPIE, title='MAGPIE'):
    im = Img(W, H, 'VOID')
    im.paste(pic, 0, 0)
    F.header(im, title)
    band(im, PIC, sel)
    C.strip(im, 0, PIC + BANDH, W, d)
    counter(im, CTOP + 2)
    return im


def nav_counter(passing):
    def f(im, y):
        y = F.route_card(im, y, C.MAGPIE)
        y = F.heading(im, y, 'ORDERS', 'her captain: a robot')
        im.text('Haul parts to Kettle Reach,', 7, y + 1, 'HAZE')
        im.text('then back to Brassmoor.', 7, y + 11, 'SLATE')
        y += 24
        if passing:
            y = F.heading(im, y, 'PASSING')
            name, what = {'oncoming': ('Long Auger', 'hauler, bound for Brassmoor'),
                          'overtaking': ('Wren', 'courier, overtaking us')}[passing]
            im.text(name, 7, y + 1, 'CREAM'); im.text(what, 7, y + 11, 'HAZE')
        button(im, 4, H - 20, W - 8, 15, 'CHART')
    return f


def frames():
    out = {}
    out['nav'] = screen(nav(W, PIC), 0, nav_counter(None))
    out['nav_passing'] = screen(nav(W, PIC, 'oncoming'), 0, nav_counter('oncoming'))
    out['ship'] = screen(ship(W, PIC), 1, F.ship_counter(C.MAGPIE))
    out['deck'] = screen(deck(W, PIC), 2, F.deck_counter)
    out['ship_mining'] = screen(ship(W, PIC, 'mining'), 1, F.ship_counter(C.MAGPIE))
    out['ship_combat'] = screen(ship(W, PIC, 'combat'), 1, F.ship_counter(C.TROUBLE, log=False), d=C.TROUBLE)
    out['ship_big'] = screen(big_ship(W, PIC), 1, F.ship_counter(C.BIG, log=False), d=C.BIG, title='GRAND LUCIA')
    return out


def chip(im, x, y, sel):
    F.chip(im, x, y, sel)


def puzzle(w, h, sel, d=C.MAGPIE):
    im = Img(w, h, 'VOID')
    top = h - 256
    m = F.machine()
    for y in range(256):
        for x in range(w):
            sx = min(179, max(0, x - (w - 180) // 2))
            im.a[top + y][x] = m.a[y][sx]
    if top <= 72:
        pich = top - 8
        if sel == 0:
            pic = nav(w, pich)
        elif sel == 1:   # a deliberate crop centred on your bay, not the whole plan
            full = ship(w, 138)
            pic = full.crop(0, 69 - pich // 2 + 2, w, pich)
        else:
            pic = V.deck_focus(w, pich)
        im.paste(pic, 0, 0)
        chip(im, w - 20, 2, sel)
        C.tick(im, 0, pich, w, d)
    else:
        pich = top - BANDH - 16
        pic = [nav(w, pich), ship(w, pich), deck(w, pich)][sel]
        im.paste(pic, 0, 0)
        band(im, pich, sel)
        C.strip(im, 0, pich + BANDH, w, d)
    return im


def families():
    SIZES = {'tug': [28, 40, 56], 'hauler': [56, 84, 120], 'miner': [34, 50, 72],
             'cutter': [26, 38, 56], 'liner': [70, 104, 150]}
    rows = [[T.render(f, L) for L in ss] for f, ss in SIZES.items()]
    s = Img(380, sum(max(i.h for i in r) + 6 for r in rows) + 6, 'VOID')
    stars(s, 0, 0, s.w, s.h, seed=4, dens=0.006)
    y = 4
    for r in rows:
        x = 6
        for im in r:
            s.paste(im, x, y); x += im.w + 10
        y += max(i.h for i in r) + 6
    return s


def roof_pair():
    m, Wd, cy = T.build_mask('tug', 120)
    crew = [(16, cy - 2, 'robot'), (42, cy - 12, 'you'), (48, cy + 6, 'robot'),
            (70, cy - 10, 3), (68, cy + 5, 1), (94, cy - 2, 'robot')]
    a = T.render('tug', 120)
    b = T.render('tug', 120, roof=False, rooms=TUG_ROOMS, crew=crew)
    s = Img(a.w * 2 + 10, a.h + 6, 'VOID')
    s.paste(a, 3, 3); s.paste(b, a.w + 7, 3)
    return s


if __name__ == '__main__':
    for k, v in frames().items():
        v.save(os.path.join(OUT, k + '.png'), 3)
    for sel in range(3):
        puzzle(180, 320, sel).save(os.path.join(OUT, 'puzzle64_%d.png' % sel), 3)
        puzzle(195, 422, sel).save(os.path.join(OUT, 'puzzle166_%d.png' % sel), 3)
    families().save(os.path.join(OUT, 'families.png'), 3)
    roof_pair().save(os.path.join(OUT, 'roof.png'), 4)
    print('ok')
