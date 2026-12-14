"""Put Astra's hand-drawn tug into the NAV, SHIP and DECK mockup frames (180x320).
Composition only: every hull and room pixel comes from foundry_tug/*.txt."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'mock_ship_views'))
import frames2 as F2
import frames as F
import console as C
import grid
from kit import Img

D = os.path.join(HERE, 'foundry_tug')
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(D, 'preview')


def art(view):
    key = grid.read_key(D)
    w, h, rows, _ = grid.read_grid(os.path.join(D, view + '.txt'), key)
    im = Img(w, h, None)
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in key:
                im.p(x, y, key[ch])
    return im


if __name__ == '__main__':
    nav = F2.space(180, F2.PIC); t = art('nav'); nav.paste(t, 66, (F2.PIC - t.h) // 2 + 6)
    ship = F2.space(180, F2.PIC, seed=7, streak=4); p = art('plan')
    ship.paste(p, (180 - p.w) // 2, (F2.PIC - p.h) // 2 + 10)
    b = art('plan_bridge'); ship.paste(b, (180 - p.w) // 2 + 76, (F2.PIC - p.h) // 2 + 10 - b.h + 4)
    deck = Img(180, F2.PIC, 'VOID'); h = art('deck_helm'); deck.paste(h.crop(18, 0, 180, 104), 0, F2.PIC - 104)
    frames = [F2.screen(nav, 0, F2.nav_counter(None)), F2.screen(ship, 1, F.ship_counter(C.MAGPIE)),
              F2.screen(deck, 2, F.deck_counter)]
    sheet = Img(3 * 180 + 16, 320 + 8, 'NIGHT')
    for i, f in enumerate(frames):
        sheet.paste(f, 4 + i * 184, 4)
    sheet.save(os.path.join(OUT, 'frames.png'), 3)
    print('ok')
