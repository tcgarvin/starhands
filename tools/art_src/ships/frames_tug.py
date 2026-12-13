"""Put the blueprint tug into the NAV and SHIP mockup frames (180x320)."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'mock_ship_views'))
import blueprint as BP
import frames2 as F2
import frames as F
import console as C
from kit import Img

bp = BP.load(os.path.join(HERE, 'foundry_tug.json'))
OUT = os.path.join(HERE, 'out')
CREW = [(0.9, -0.45, 'robot'), (2.45, -0.5, 'you'), (2.5, 0.5, 'robot'), (3.4, -0.5, 3),
        (3.5, 0.55, 1), (5.0, 0.15, 'robot')]


def nav_pic(w, h):
    im = F2.space(w, h)
    t = BP.top_view(bp, 7.5)
    im.paste(t, 46, (h - t.h) // 2 + 6)
    return im


def ship_pic(w, h):
    im = F2.space(w, h, seed=7, streak=4)
    t = BP.top_view(bp, 16, roof=False, crew=CREW)
    im.paste(t, (w - t.w) // 2 + 4, (h - t.h) // 2 + 6)
    return im


def deck_pic(w, h):
    helm = BP.helm_painting(bp)
    return helm.crop((216 - w) // 2, 0, w, h) if h <= 104 else helm


if __name__ == '__main__':
    F2.screen(nav_pic(180, F2.PIC), 0, F2.nav_counter(None)).save(os.path.join(OUT, 'frame_nav.png'), 3)
    F2.screen(ship_pic(180, F2.PIC), 1, F.ship_counter(C.MAGPIE)).save(os.path.join(OUT, 'frame_ship.png'), 3)
    # DECK: helm painting bottom-anchored under the upper deck, like the workshop
    import views as V
    pic = Img(180, F2.PIC, 'VOID')
    up = V.load(os.path.join(V.ROOMS, 'upper_deck.png'))
    stack = Img(216, 176, 'VOID'); stack.paste(V.load(os.path.join(V.ROOMS, 'hull_top.png')), 0, 0)
    stack.paste(up, 0, 16); stack.paste(BP.helm_painting(bp), 0, 72)
    pic.paste(stack.crop(18, 176 - F2.PIC, 180, F2.PIC), 0, 0)
    F2.screen(pic, 2, F.deck_counter).save(os.path.join(OUT, 'frame_deck.png'), 3)
    print('ok')
