"""Mockups for the ship-views design review (13 Dec 2026), not game code.
Compose the 180x320 frames: python3 tools/art_src/mock_ship_views/frames.py
(writes to ./out next to this file)."""
import os
from kit import Img, load, panel, button, band, seg, ICONS, MARK, stars
import console as C
import views as V

OUT = os.path.join(os.path.dirname(__file__), 'out')
os.makedirs(OUT, exist_ok=True)
W, H = 180, 320
PIC, BANDH, STRIPH = 132, 20, 16
CTOP = PIC + BANDH + STRIPH
LABELS = ['OUTSIDE', 'SHIP', 'DECK']


def header(im, title='MAGPIE', cr='120 CR'):
    w = im.tw(title) + 6
    im.r(2, 2, w, 11, 'VOID'); im.text(title, 5, 4, 'GOLD')
    cw = im.tw(cr) + 6
    im.r(W - cw - 2, 2, cw, 11, 'VOID'); im.text(cr, W - cw + 1, 4, 'CREAM')


def heading(im, y, text, right=None):
    im.r(4, y, W - 8, 10, 'NIGHT')
    im.text(text, 7, y + 2, 'GOLD')
    if right:
        im.text(right, W - 7 - im.tw(right), y + 2, 'SLATE')
    return y + 11


def screen(pic, sel, counter, d=C.MAGPIE, title='MAGPIE'):
    im = Img(W, H, 'VOID')
    im.paste(pic, 0, 0)
    header(im, title)
    band(im, PIC, LABELS, sel, h=BANDH)
    C.strip(im, 0, PIC + BANDH, W, d)
    im.r(0, CTOP, W, H - CTOP, 'VOID')
    counter(im, CTOP + 2)
    return im


# ------------------------------------------------------------- counters
def route_card(im, y, d):
    panel(im, 4, y, W - 8, 34, 'NIGHT', 'RUST', 'ORANGE')
    im.text('Brassmoor', 9, y + 4, 'HAZE')
    im.text('Kettle Reach', W - 9 - im.tw('Kettle Reach'), y + 4, 'HAZE')
    bx, bw = 9, W - 18
    im.r(bx, y + 15, bw, 3, 'DUSK')
    p = int(bw * 0.58)
    im.r(bx, y + 15, p, 3, 'ORANGE')
    im.p(bx + p, y + 13, 'GOLD'); im.hl(bx + p - 1, y + 12, 3, 'GOLD')
    im.text('x%.1f   1h 12m to go' % d['speed'], 9, y + 22, 'CREAM')
    im.text('fare ~41 CR', W - 9 - im.tw('fare ~41 CR'), y + 22, 'SLATE')
    return y + 37


def outside_counter(busy):
    def f(im, y):
        y = route_card(im, y, C.MAGPIE)
        y = heading(im, y, 'ORDERS', 'set by her owner')
        im.text('Haul parts to Kettle Reach', 7, y + 1, 'HAZE')
        im.text('then back to Brassmoor', 7, y + 11, 'SLATE')
        y += 23
        if busy:
            y = heading(im, y, 'ON THIS LANE', '52 ships')
            for i, (a, b, c) in enumerate([('', 'with us', 'oncoming'), ('Haulers', '12', '9'),
                                           ('Miners', '3', '4'), ('Patrols', '1', '0')]):
                col = 'SLATE' if i == 0 else 'HAZE'
                im.text(a, 7, y, col); im.text(b, 92, y, col); im.text(c, 130, y, col)
                y += 9
            im.p(8, y + 3, 'GOLD'); im.hl(7, y + 2, 3, 'GOLD')
            im.text('Grey Tern', 13, y + 1, 'GOLD'); im.text('fleet  2 km ahead', 64, y + 1, 'CREAM')
            y += 12
        else:
            y = heading(im, y, 'NEARBY')
            im.text('Thimble passing, bound', 7, y + 1, 'HAZE')
            im.text('for Brassmoor', 7, y + 11, 'HAZE')
            y += 24
        bw = (W - 12) // 2
        button(im, 4, H - 20, bw, 15, 'CHART')
        button(im, 8 + bw, H - 20, bw, 15, 'HAIL')
    return f


def ship_counter(d, log=True):
    def f(im, y):
        y = C.board(im, 4, y, W - 8, d)
        if log and y < H - 30:
            y = heading(im, y + 3, "SHIP'S LOG")
            im.text('Oda took the Helm from', 7, y + 1, 'HAZE')
            im.text('its robot.  x2.1 -> x2.9', 7, y + 11, 'HAZE')
        im.text('tap a row: seats and who', 7, H - 9, 'SLATE')
    return f


def deck_counter(im, y):
    panel(im, 4, y, W - 8, 42, 'NIGHT', 'RUST', 'ORANGE')
    im.stamp(ICONS['elec'], 9, y + 4, 'GOLD')
    im.text('ELECTRICAL', 19, y + 4, 'GOLD')
    im.text('grade 1', W - 9 - im.tw('grade 1'), y + 4, 'SLATE')
    button(im, 9, y + 14, W - 18, 16, 'START SHIFT   ~14 CR', pressed=True)
    im.p(10, y + 34, 'GREEN'); im.p(11, y + 34, 'GREEN')
    im.text('Rested.  Her robot stands by.', 14, y + 32, 'HAZE')
    y += 46
    y = heading(im, y, 'ON THIS DECK', 'workshop')
    rows = [('elec', 'Electrical', 'hand', 'You', 'GOLD', None),
            ('engine', 'Engine', 'robot', 'robot', 'SLATE', 'TAKE'),
            ('helm', 'Helm', 'hand', 'Oda', 'CREAM', None)]
    for key, name, mk, who, wc, act in rows:
        im.stamp(ICONS[key], 7, y + 1, 'HAZE')
        im.text(name, 17, y + 1, 'HAZE')
        im.stamp(MARK[mk], 78, y + 2, wc)
        im.text(who, 84, y + 1, wc)
        if act:
            button(im, W - 40, y - 1, 36, 11, act)
        y += 12
    y = heading(im, y + 2, 'ELSEWHERE ABOARD')
    im.text('Cargo hold   robot   TAKE', 7, y + 1, 'SLATE')
    im.text('2 more hands in the bunks', 7, y + 11, 'SLATE')


# ------------------------------------------------------------- frames
def main_frames():
    f = {}
    f['outside'] = screen(V.outside(W, PIC), 0, outside_counter(False))
    f['outside_busy'] = screen(V.outside(W, PIC, busy=True), 0, outside_counter(True))
    f['ship'] = screen(V.ship_view(W, PIC), 1, ship_counter(C.MAGPIE))
    f['deck'] = screen(V.deck_view(W, PIC), 2, deck_counter)
    f['ship_mining'] = screen(V.ship_view(W, PIC, 'mining'), 1, ship_counter(C.MAGPIE))
    f['ship_combat'] = screen(V.ship_view(W, PIC, 'combat'), 1, ship_counter(C.TROUBLE, log=False), d=C.TROUBLE)
    f['ship_big'] = screen(V.big_ship_view(W, PIC), 1, ship_counter(C.BIG, log=False), d=C.BIG, title='LONG AUGER')
    return f


# ------------------------------------------------------------- puzzle windows
MACHINE = None


def machine():
    global MACHINE
    if MACHINE is None:
        shot = load(os.path.join(os.path.dirname(__file__), 'electrical_180x320.png'))
        MACHINE = shot.crop(0, 320 - 256, 180, 256)
    return MACHINE


def chip(im, x, y, sel):
    im.r(x, y, 17, 8, 'VOID'); im.frame(x, y, 17, 8, 'DUSK')
    for i in range(3):
        c = 'GOLD' if i == sel else 'SLATE'
        im.r(x + 3 + i * 4, y + 3, 2, 2, c)


def puzzle(w, h, sel, d=C.MAGPIE):
    im = Img(w, h, 'VOID')
    top = h - 256
    m = machine()
    # flanks for wider phones: repeat the machine's edge columns
    for y in range(256):
        for x in range(w):
            sx = x - (w - 180) // 2
            sx = min(179, max(0, sx))
            im.a[top + y][x] = m.a[y][sx]
    if top <= 72:
        pich = top - 8
        pic = [V.outside(w, pich), V.ship_view(w, pich, 'compact'), V.deck_focus(w, pich)][sel]
        im.paste(pic, 0, 0)
        chip(im, w - 20, 2, sel)
        C.tick(im, 0, pich, w, d)
    else:
        bandh = 24 if top >= 150 else 14
        pich = top - bandh - 16
        pic = [V.outside(w, pich), V.ship_view(w, pich), V.deck_view(w, pich)][sel]
        im.paste(pic, 0, 0)
        if bandh >= 20:
            band(im, pich, LABELS, sel, h=bandh)
        else:
            slim(im, pich, sel, bandh)
        C.strip(im, 0, pich + bandh, w, d)
    return im


def slim(im, y, sel, h):
    im.r(0, y, im.w, h, 'VOID')
    n, gap = 3, 2
    bw = (im.w - 4 - gap * 2) // 3
    for i, l in enumerate(LABELS):
        x = 2 + i * (bw + gap)
        face = 'ORANGE' if i == sel else 'NIGHT'
        im.r(x, y + 1, bw, h - 2, face)
        im.text(l, x + (bw - im.tw(l)) // 2, y + 3, 'VOID' if i == sel else 'STEEL')


if __name__ == '__main__':
    fr = main_frames()
    for k, v in fr.items():
        v.save(os.path.join(OUT, k + '.png'))
        v.save(os.path.join(OUT, k + '@3.png'), 3)
    for sel in range(3):
        puzzle(180, 320, sel).save(os.path.join(OUT, 'puzzle64_%d@3.png' % sel), 3)
        puzzle(195, 422, sel).save(os.path.join(OUT, 'puzzle166_%d@3.png' % sel), 3)
    puzzle(195, 356, 1).save(os.path.join(OUT, 'puzzle100_1@3.png'), 3)
    print('ok')
