"""Spacehands room paintings, art direction v3 ("depth").

Run from the repo root:  python3 tools/art_src/v3/rooms.py [outdir]
Writes into game/art/rooms/ (or outdir):
  workshop_lit.png / workshop_dark.png  216x104  the Bucket of Bolts workshop
  workshop_fg.png                       216x104  foreground rib (drawn over people)
  workshop_anim.png + .json             fan loop
  upper_deck.png                        216x56   bunks and galley above
  hull_top.png                          216x16   the hull crown against space
  brassmoor.png + brassmoor_fg.png      216x192  Brassmoor concourse and berth

Rules (docs/art-direction-v3.md): one-point perspective with the vanishing
point at the middle of the room, 14-16 px walking surfaces, upper-left key
light, one darker step in every inside corner and under every object, lamps
as a core plus solid halo bands and an elliptical floor pool, backgrounds
paler and lower in contrast, foreground dark and at most 10% of the picture.
"""
import json
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
from canvas import Canvas, UP, DOWN, WARM, ROOT  # noqa: E402

W = 216
PAD = 18           # the 180-wide design frame starts at x=18


def floor_plane(c, y0, y1, vp, cols, seams=24, seam_col='NIGHT', lit=None):
    """A receding walking surface from y0 (back) to y1 (front), lightening
    toward the viewer in bands, with seams converging on vp."""
    n = len(cols)
    for y in range(y0, y1 + 1):
        k = min(n - 1, (y - y0) * n // (y1 - y0 + 1))
        c.hl(0, y, W, cols[k])
    # cross seams (plate joints) get further apart toward the viewer
    for t in (0.18, 0.45, 0.8):
        y = round(y0 + (y1 - y0) * t)
        c.hl(0, y, W, seam_col)
    for xf in range(-200, W + 200, seams):
        for y in range(y0, y1 + 1):
            f = (y - vp[1]) / (y1 - vp[1])
            x = round(vp[0] + (xf - vp[0]) * f)
            c.p(x, y, seam_col)
            if lit and y > y0 + 2:
                c.p(x + 1, y, lit)


def ao_under(c, x, y, w, depth=2):
    """Contact shadow: darken what is under an object by one step."""
    c.remap(x, y, w, depth, DOWN)


def rivets(c, x, y, w, step, col='STEEL', shade='NIGHT'):
    for i in range(x, x + w, step):
        c.p(i, y, col)
        c.p(i + 1, y + 1, shade)


def porthole(c, cx, cy, r, view):
    """A round window: lit frame ring, inner shadow, the view inside."""
    c.ring(cx, cy, r - 3.5, r + .5, 'SLATE')
    # frame lit from the upper left, shaded lower right
    for y in range(cy - r - 1, cy + r + 2):
        for x in range(cx - r - 1, cx + r + 2):
            d = math.hypot(x + .5 - cx, y + .5 - cy)
            if r - 3.5 <= d < r + .5:
                a = math.atan2(y + .5 - cy, x + .5 - cx)
                lightness = -math.cos(a + math.pi / 4)   # 1 at upper-left
                if lightness > .55:
                    c.p(x, y, 'HAZE' if d < r - 1.5 else 'STEEL')
                elif lightness < -.5:
                    c.p(x, y, 'DUSK')
    c.ring(cx, cy, r + .5, r + 1.5, 'NIGHT')
    c.ell(cx, cy, r - 3.5, r - 3.5, 'VOID')
    view(c, cx, cy, r - 3.5)
    # inner shadow cast by the frame (upper-left inside edge)
    for y in range(cy - r, cy + r):
        for x in range(cx - r, cx + r):
            d = math.hypot(x + .5 - cx, y + .5 - cy)
            if r - 4.5 <= d < r - 3.5 and (x - cx) + (y - cy) < 0:
                c.p(x, y, 'NIGHT')
    for a in range(8):
        t = a * math.pi / 4 + math.pi / 8
        x, y = round(cx + math.cos(t) * (r - 1.5) - .5), round(cy + math.sin(t) * (r - 1.5) - .5)
        c.p(x, y, 'MIST' if math.cos(t + math.pi / 4) < 0 else 'SLATE')


def space_view(c, cx, cy, r):
    rnd = random.Random(7)
    for _ in range(int(r * r / 5)):
        x, y = rnd.randint(-int(r), int(r)), rnd.randint(-int(r), int(r))
        if x * x + y * y < r * r:
            c.p(cx + x, cy + y, rnd.choice(['SLATE', 'STEEL', 'HAZE']))
    # a far piece of Brassmoor's ring, pale and low in contrast
    for x in range(int(cx - r), int(cx + r) + 1):
        y = cy + 3 + round(((x - cx) / r) ** 2 * -4) + (x - cx) // 3
        for j, col in enumerate(['STEEL', 'SLATE', 'DUSK']):
            if (x - cx) ** 2 + (y + j - cy) ** 2 < (r - .3) ** 2:
                c.p(x, y + j, col)


def cylinder_v(c, x, y, h, cols):
    for i, col in enumerate(cols):
        c.vl(x + i, y, h, col)


def cylinder_h(c, x, y, w, cols):
    for j, col in enumerate(cols):
        c.hl(x, y + j, w, col)


def elbow(c, cx, cy, r, cols, quadrant):
    """A pipe elbow: a quarter annulus banded like the pipe. quadrant is the
    corner the bend sweeps round: 'tl', 'tr', 'bl', 'br'."""
    n = len(cols)
    for y in range(cy - r - n - 1, cy + r + n + 2):
        for x in range(cx - r - n - 1, cx + r + n + 2):
            dx, dy = x + .5 - cx, y + .5 - cy
            if quadrant[0] == 't' and dy > 0 or quadrant[0] == 'b' and dy < 0:
                continue
            if quadrant[1] == 'l' and dx > 0 or quadrant[1] == 'r' and dx < 0:
                continue
            d = math.hypot(dx, dy)
            k = int(d - r)
            if 0 <= k < n:
                c.p(x, y, cols[n - 1 - k] if quadrant in ('tl', 'tr') else cols[k])


COPPER_PIPE = ['UMBER', 'RUST', 'COPPER', 'GOLD', 'BRASS', 'COPPER', 'RUST']   # top/left lit
IRON_PIPE = ['SOOT', 'STEEL', 'HAZE', 'SLATE', 'DUSK', 'NIGHT']


def rib(c, x, y0, y1, knee=10, left=True, right=True):
    """A structural rib: a banded column whose top sweeps into the ceiling
    beam with a curved knee on each side (the room's dominant curve)."""
    cols = ['HAZE', 'STEEL', 'STEEL', 'SLATE', 'SLATE', 'DUSK', 'NIGHT', 'VOID']
    for i, col in enumerate(cols):
        c.vl(x + i, y0, y1 - y0, col)
    # knees: quarter discs that fill the corner between column and beam
    for side, ok in ((-1, left), (1, right)):
        if not ok:
            continue
        cx = x - knee if side < 0 else x + 8 + knee
        for yy in range(y0, y0 + knee + 1):
            for xx in range(min(cx, x + (6 if side > 0 else 0)), max(cx, x + (6 if side > 0 else 0)) + 1):
                if side < 0 and not (cx <= xx < x):
                    continue
                if side > 0 and not (x + 8 <= xx < cx):
                    continue
                d = math.hypot(xx + .5 - cx, yy + .5 - (y0 + knee))
                if d >= knee:
                    edge = d < knee + 1
                    c.p(xx, yy, ('HAZE' if side < 0 else 'DUSK') if edge else ('SLATE' if side < 0 else 'DUSK'))
    # wall shadow to the right of the column
    c.remap(x + 8, y0 + knee if right else y0, 2, y1 - y0 - (knee if right else 0), DOWN)


# ===================================================================== workshop
WS_H = 104
WS_FLOOR = (80, 94)      # walking surface (back edge, front edge)
WS_FEET = 91
VP = (108, 30)


def workshop(lit=True):
    c = Canvas(W, WS_H, 'DUSK')
    rnd = random.Random(3)
    # --- ceiling: beam face, then the underside receding to the back wall
    c.r(0, 0, W, 3, 'VOID')
    c.hl(0, 3, W, 'SLATE')
    c.hl(0, 4, W, 'DUSK')
    c.r(0, 5, W, 5, 'NIGHT')
    for xf in range(-120, W + 120, 18):
        c.line(xf, 5, round(VP[0] + (xf - VP[0]) * 0.8), 9, 'DUSK')
    c.hl(0, 10, W, 'NIGHT')       # AO where the ceiling meets the wall
    # --- back wall: painted panels, seams lit top-left
    c.r(0, 11, W, 69, 'DUSK')
    for x in range(-4, W, 26):
        c.vl(x, 11, 52, 'NIGHT')
        c.vl(x + 1, 11, 52, 'SLATE')
    for y in (11, 36):
        c.hl(0, y, W, 'SLATE')
        c.hl(0, y + 25, W, 'NIGHT')
    rivets(c, 3, 13, W, 13, 'STEEL', 'NIGHT')
    # wainscot and kick rail
    c.r(0, 63, W, 17, 'NIGHT')
    c.hl(0, 62, W, 'STEEL')
    c.hl(0, 63, W, 'SLATE')
    c.hl(0, 64, W, 'VOID')
    for x in range(6, W, 22):
        c.chamfer(x, 67, 16, 10, 2, 'DUSK')
        c.hl(x + 2, 67, 12, 'SLATE')
    c.hl(0, 79, W, 'VOID')        # AO at the floor
    # side walls in perspective at the very edges (bleed)
    for y in range(11, 80):
        f = (y - VP[1]) / (WS_FLOOR[1] - VP[1])
        xl = round(VP[0] + (0 - VP[0]) * 0.79) - 3
        c.r(0, y, xl, 1, 'NIGHT')
        c.r(W - xl, y, xl, 1, 'NIGHT')
    # --- floor
    floor_plane(c, WS_FLOOR[0], WS_FLOOR[1], VP, ['SOOT', 'NIGHT', 'DUSK', 'DUSK', 'SLATE'], 22, 'VOID', None)
    c.hl(0, WS_FLOOR[0], W, 'VOID')
    # front lip of the deck and the services under it
    c.hl(0, 95, W, 'HAZE')
    c.hl(0, 96, W, 'STEEL')
    c.r(0, 97, W, 2, 'SLATE')
    c.hl(0, 99, W, 'NIGHT')
    c.r(0, 100, W, 4, 'VOID')
    for x in range(4, W, 16):
        c.p(x, 97, 'MIST')
        c.p(x + 1, 98, 'DUSK')
    cylinder_h(c, 0, 100, W, ['GUNMETAL', 'SOOT'])
    for x in range(10, W, 30):
        c.r(x, 100, 3, 3, 'SLATE')

    # --- left bay: porthole, coat on a hook, crates
    porthole(c, PAD + 22, 36, 14, space_view)
    # crates: front face, lit top plane, right side return (left of VP)
    def crate(x, y, w, h, face, top, side, edge):
        c.r(x, y, w, h, face)
        c.r(x, y - 3, w, 3, top)
        c.hl(x, y - 3, w, edge)
        c.r(x + w, y - 2, 2, h + 2, side)
        c.p(x + w, y - 3, side)
        c.vl(x, y, h, edge)
        for i in range(x + 3, x + w - 2, 5):
            c.vl(i, y + 2, h - 4, side)
        c.hl(x, y + h - 1, w, side)
        ao_under(c, x - 1, y + h, w + 4, 2)
    crate(PAD + 4, 66, 22, 17, 'CHESTNUT', 'SIENNA', 'ESPRESSO', 'PEACH')
    crate(PAD + 8, 50, 14, 13, 'SLATE', 'STEEL', 'DUSK', 'HAZE')
    c.stamp(PAD + 10, 72, {'x': 'ESPRESSO'}, "x.xx.x\nx.x..x\nxx.x.x")
    # --- rib between left bay and centre (coat hangs on it)
    rib(c, PAD + 42, 11, 80, 9)
    c.stamp(PAD + 44, 22, {'a': 'MIST', 'b': 'STEEL'}, "ab\n.b\n.b")
    coat = """
....aa....
...abba...
..aBBBBa..
.aBBBBBBa.
.aBBMBBBa.
aBBBMBBBBa
aBBBMBBBBa
aBBBBBBBBa
aBBBMBBBBa
aBBBBBBBBa
aBBBBBBBBa
aBBBMBBBBa
aBBBBBBBBa
.aBBBBBBa.
.aaaaaaaa.
"""
    c.stamp(PAD + 40, 24, {'a': 'PLUM', 'B': 'WINE', 'b': 'MAUVE', 'M': 'MAUVE'}, coat)
    c.remap(PAD + 50, 26, 2, 14, DOWN)

    # --- centre bay: copper pipes sweeping into the fan housing, bench
    fx, fy = PAD + 92, 40           # fan centre
    # the signature gesture: a 6 px copper main drops from the ceiling and
    # sweeps through a 20 px elbow into the fan housing (behind it), with a
    # wall shadow displaced 2 px down-right
    pipe = ['GOLD', 'BRASS', 'COPPER', 'COPPER', 'RUST', 'UMBER']
    shadow = [lambda x, y, o: DOWN.get(o, o)] * 6
    ex, ey, er = 96, 19, 20
    for cols, d in ((shadow, 2), (pipe, 0)):
        cylinder_v(c, ex - er - 6 + d, 10 + d, ey - 10, cols)
        elbow(c, ex + d, ey + d, er, cols, 'bl')
        cylinder_h(c, ex + d, ey + er + d, 12, cols[::-1] if cols is pipe else cols)
    # a flange where it meets the ceiling and a clamp halfway round
    c.r(ex - er - 7, 10, 8, 2, 'GUNMETAL')
    c.hl(ex - er - 7, 10, 8, 'STEEL')
    # housing: chamfered recessed box
    c.chamfer(fx - 17, fy - 17, 35, 35, 5, 'NIGHT')
    c.chamfer(fx - 16, fy - 16, 33, 33, 4, 'STEEL')
    c.chamfer(fx - 15, fy - 15, 31, 31, 4, 'SLATE')
    c.chamfer(fx - 13, fy - 13, 27, 27, 3, 'VOID')
    c.chamfer(fx - 12, fy - 12, 25, 25, 3, 'SOOT')
    c.hl(fx - 12, fy - 12, 22, 'VOID')
    c.vl(fx - 13 + 1, fy - 10, 20, 'VOID')
    c.line(fx - 13, fy - 11, fx - 11, fy - 13, 'HAZE')
    c.hl(fx - 11, fy - 16, 22, 'HAZE')
    c.vl(fx - 16, fy - 11, 22, 'HAZE')
    c.hl(fx - 11, fy + 17, 23, 'DUSK')
    for i in (-12, 12):
        for j in (-12, 12):
            c.p(fx + i, fy + j, 'MIST')
    fan_blades(c, fx, fy, 0, lit)
    ao_under(c, fx - 15, fy + 18, 32, 2)
    # pipes: drop from the ceiling, sweep right, plunge into the housing top
    # second, thinner iron pipe passing behind the housing (overlap)
    cylinder_h(c, PAD + 50, 58, 70, ['STEEL', 'SLATE', 'DUSK', 'NIGHT'])
    c.chamfer(fx - 16, fy - 16, 33, 33, 4, None)
    for xx in range(fx - 17, fx + 18):
        for yy in range(57, 63):
            pass
    # redraw the housing bottom edge over the iron pipe so the pipe goes behind
    c.r(fx - 14, 57, 29, 2, 'SLATE')
    c.hl(fx - 13, 57, 27, 'SOOT')
    c.p(PAD + 49, 58, 'HAZE')
    c.r(PAD + 48, 57, 2, 5, 'GUNMETAL')       # pipe clamp
    c.vl(PAD + 48, 57, 5, 'STEEL')
    # bench: top plane below eye level, front face, legs, contact shadow
    bx, bw, btop = PAD + 58, 42, 70
    c.r(bx, btop, bw, 4, 'GUNMETAL')
    c.hl(bx, btop, bw, 'STEEL')
    c.hl(bx + 1, btop + 1, bw - 2, 'HAZE')
    c.r(bx, btop + 4, bw, 4, 'SLATE')
    c.hl(bx, btop + 4, bw, 'STEEL')
    c.hl(bx, btop + 7, bw, 'NIGHT')
    for lx in (bx + 2, bx + bw - 5):
        c.r(lx, btop + 8, 3, WS_FLOOR[0] + 4 - btop - 8, 'NIGHT')
        c.vl(lx, btop + 8, WS_FLOOR[0] + 4 - btop - 8, 'SLATE')
    c.remap(bx - 1, WS_FLOOR[0], bw + 4, 4, DOWN)
    c.remap(bx + 1, btop + 8, bw - 2, 8, DOWN)
    # things on the bench: toolbox, mug with steam, a vice
    c.chamfer(bx + 4, btop - 6, 12, 6, 1, 'RED')
    c.hl(bx + 5, btop - 6, 10, 'ORANGE')
    c.r(bx + 4, btop - 3, 12, 1, 'WINE')
    c.r(bx + 8, btop - 8, 4, 2, 'MIST')
    c.r(bx + 9, btop - 7, 2, 1, 'RED')
    c.r(bx + 22, btop - 5, 4, 5, 'BONE')
    c.vl(bx + 25, btop - 5, 5, 'MIST')
    c.p(bx + 26, btop - 4, 'MIST')
    c.p(bx + 26, btop - 3, 'MIST')
    c.r(bx + 23, btop - 4, 2, 1, 'UMBER')
    c.r(bx + 31, btop - 7, 7, 7, 'GUNMETAL')
    c.hl(bx + 31, btop - 7, 7, 'STEEL')
    c.r(bx + 29, btop - 5, 11, 2, 'STEEL')
    c.hl(bx + 29, btop - 5, 11, 'MIST')

    # --- right bay: electrical cabinet (enamel), lamp over the work spot
    rib(c, PAD + 120, 11, 80, 9)
    cx0, cy0, cw, ch = PAD + 140, 36, 26, 46
    # side return (right of VP: we see its left side) and top plane
    c.r(cx0 - 3, cy0 + 1, 3, ch - 1, 'OXIDE')
    c.vl(cx0 - 3, cy0 + 1, ch - 1, 'SOOT')
    c.r(cx0 - 2, cy0 - 3, cw + 2, 3, 'SEAFOAM')
    c.hl(cx0 - 1, cy0 - 3, cw, 'CELADON')
    c.rrect(cx0, cy0, cw, ch, 2, 'ENAMEL')
    c.vl(cx0, cy0 + 2, ch - 4, 'SEAFOAM')
    c.hl(cx0 + 2, cy0, cw - 4, 'CELADON')
    c.vl(cx0 + cw - 1, cy0 + 2, ch - 4, 'OXIDE')
    c.hl(cx0 + 2, cy0 + ch - 1, cw - 4, 'OXIDE')
    # door inset and the breaker panel
    c.rrect(cx0 + 3, cy0 + 4, cw - 6, ch - 10, 2, 'OXIDE')
    c.rrect(cx0 + 4, cy0 + 5, cw - 8, ch - 12, 2, 'ENAMEL')
    c.r(cx0 + 6, cy0 + 8, cw - 12, 14, 'SOOT')
    c.hl(cx0 + 6, cy0 + 8, cw - 12, 'VOID')
    for i in range(4):
        bxx = cx0 + 7 + i * 3
        c.r(bxx, cy0 + 12, 2, 6, 'GUNMETAL')
        c.p(bxx, cy0 + 12 + (0 if (i + lit) % 2 else 3), 'BONE' if lit else 'MIST')
        c.p(bxx + 1, cy0 + 12 + (0 if (i + lit) % 2 else 3), 'PALE' if lit else 'STEEL')
    for i, col in enumerate(['GREEN', 'YELLOW', 'GREEN'] if lit else ['RED', 'WINE', 'RED']):
        c.p(cx0 + 8 + i * 4, cy0 + 9 + 1, col)
    # handle and a chip of worn enamel at the latch
    c.r(cx0 + cw - 7, cy0 + 26, 2, 6, 'MIST')
    c.vl(cx0 + cw - 6, cy0 + 26, 6, 'STEEL')
    c.r(cx0 + cw - 8, cy0 + 24, 3, 2, 'CELADON')
    c.p(cx0 + cw - 9, cy0 + 33, 'GUNMETAL')
    # a big disconnect switch on the cabinet's left: where the hand goes
    dx0, dy0 = cx0 + 1, 68
    c.chamfer(dx0, dy0, 8, 10, 1, 'GUNMETAL')
    c.hl(dx0 + 1, dy0, 6, 'STEEL')
    c.r(dx0 + 2, dy0 + 2, 4, 6, 'SOOT')
    c.p(dx0 + 5, dy0 + 2, ('GREEN' if lit else 'RED'))
    c.r(dx0 - 3, dy0 + 4, 6, 2, 'BRASS')
    c.hl(dx0 - 3, dy0 + 4, 6, 'GOLD')
    c.r(dx0 - 4, dy0 + 3, 2, 4, 'RUST')
    # vents at the foot
    for y in range(cy0 + ch - 7, cy0 + ch - 3, 2):
        c.hl(cx0 + 6, y, cw - 12, 'OXIDE')
    ao_under(c, cx0 - 3, cy0 + ch, cw + 5, 3)
    # the cable: out of the cabinet, across the floor, down to the machine
    cab = ['RUST', 'COPPER', 'BRASS']
    for t in range(60):
        f = t / 59
        x = round(cx0 + 18 + f * -10 + math.sin(f * 3) * 4)
        y = round(cy0 + ch - 2 + f * (WS_H - cy0 - ch + 2))
        for k, col in enumerate(cab):
            c.p(x + k, y, col)
    # emergency strip lamp on the ceiling, and the hanging work lamp
    lx, ly = PAD + 128, 18
    c.vl(lx, 5, ly - 5, 'SOOT')
    c.vl(lx + 1, 5, ly - 5, 'GUNMETAL')
    shade = """
...aaaa...
..abBBBa..
.abBBBBBa.
abBBBBBBBa
cccccccccc
"""
    c.stamp(lx - 4, ly, {'a': 'RUST', 'b': 'GOLD', 'B': 'BRASS', 'c': 'UMBER'}, shade)
    if lit:
        # halo: two solid warm bands where the light strikes the wall, then
        # an elliptical pool on the floor; no beam, no checkerboard
        def inside(x, y, rx, ry, cx=lx + .5, cy=ly + 4.5):
            return ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1
        c.remap_fn(lambda x, y: inside(x, y, 17, 15) and 11 <= y < 80, WARM)
        c.remap_fn(lambda x, y: inside(x, y, 9, 8) and 11 <= y < 80, {k: UP.get(v, v) for k, v in WARM.items()})
        c.remap_fn(lambda x, y: inside(x, y, 24, 6, lx + .5, 87.5) and 80 < y <= 94, WARM)
        c.remap_fn(lambda x, y: inside(x, y, 14, 3.5, lx + .5, 87.5) and 80 < y <= 94,
                   {'MAUVE': 'SIENNA', 'PLUM': 'MAUVE', 'SIENNA': 'PEACH', 'UMBER': 'CHESTNUT'})
        c.hl(lx - 2, ly + 5, 6, 'CREAM')
        c.hl(lx - 1, ly + 6, 4, 'BONE')
    else:
        c.hl(lx - 2, ly + 5, 6, 'GUNMETAL')
        c.hl(lx - 1, ly + 6, 4, 'SOOT')

    # --- far right: ladder down from the upper deck (continues above)
    lad = PAD + 174
    for side in (lad, lad + 9):
        c.vl(side, 0, WS_FLOOR[0] + 2, 'STEEL')
        c.vl(side + 1, 0, WS_FLOOR[0] + 2, 'SLATE')
    for y in range(4, WS_FLOOR[0], 7):
        c.hl(lad + 2, y, 7, 'HAZE')
        c.hl(lad + 2, y + 1, 7, 'NIGHT')
    ao_under(c, lad, WS_FLOOR[0] + 2, 12, 2)

    if not lit:
        # power's out: everything a step darker (the view outside stays)
        keep = lambda x, y: math.hypot(x + .5 - (PAD + 22), y + .5 - 36) < 10.5
        dark = {k: v for k, v in DOWN.items()}
        c.remap_fn(lambda x, y: not keep(x, y), dark)
        # the cabinet's red fault lamps still glow
        for i, col in enumerate(['RED', 'WINE', 'RED']):
            c.p(cx0 + 8 + i * 4, cy0 + 10, col)
    return c


def fan_blades(c, fx, fy, phase, lit):
    """Four broad blades round a hub, turned by phase (0..3 = 0..67.5 deg),
    behind a two-ring grille."""
    c.ell(fx + .5, fy + .5, 10, 10, 'VOID')
    for b in range(4):
        a0 = b * math.pi / 2 + phase * math.pi / 8
        pts = [(fx + .5 + math.cos(a0 - .15) * 2.5, fy + .5 + math.sin(a0 - .15) * 2.5),
               (fx + .5 + math.cos(a0 - .05) * 9.5, fy + .5 + math.sin(a0 - .05) * 9.5),
               (fx + .5 + math.cos(a0 + .55) * 9.5, fy + .5 + math.sin(a0 + .55) * 9.5),
               (fx + .5 + math.cos(a0 + .6) * 2.5, fy + .5 + math.sin(a0 + .6) * 2.5)]
        mid = a0 + .25
        face = math.cos(mid + math.pi / 4)        # < 0: faces the light
        col = ('HAZE' if lit else 'STEEL') if face < -.3 else (('STEEL' if lit else 'SLATE') if face < .4 else 'SLATE')
        c.poly(pts, col)
        x, y = round(fx + .5 + math.cos(a0 - .05) * 8 - .5), round(fy + .5 + math.sin(a0 - .05) * 8 - .5)
        c.p(x, y, 'MIST' if lit and face < 0 else col)
    c.ell(fx + .5, fy + .5, 2.4, 2.4, 'GUNMETAL')
    c.p(fx, fy, 'MIST')
    c.ring(fx + .5, fy + .5, 6, 7, 'SOOT')
    c.ring(fx + .5, fy + .5, 10, 11.2, 'NIGHT')
    c.hl(fx - 9, fy, 19, 'SOOT')
    c.vl(fx, fy - 9, 19, 'SOOT')


def workshop_fg():
    """Foreground rib at the left edge, drawn over the people: near-black,
    its inner edge sweeping from the ceiling into a vertical column, with a
    1 px DUSK rim on the lit edge."""
    c = Canvas(W, WS_H, None)
    c.a = [[None] * W for _ in range(WS_H)]

    def edge(y):
        if y < 28:   # a curve from (39, 0) to (22, 28)
            t = y / 28
            return 22 + (39 - 22) * (1 - t) ** 2
        return 22 - (y - 28) * 4 / 76
    for y in range(WS_H):
        e = round(edge(y))
        c.r(0, y, e, 1, 'VOID')
        c.p(e, y, 'DUSK')
        c.p(e - 1, y, 'NIGHT')
    for y in (40, 70):
        c.r(9, y, 3, 2, 'NIGHT')
        c.p(9, y, 'SLATE')
    return c


def fan_anim():
    """Four frames of the fan, cut from the lit painting each time."""
    fx, fy = PAD + 92, 40
    frames = []
    for ph in range(4):
        c = workshop(True)
        fan_blades(c, fx, fy, ph, True)
        frames.append([row[fx - 11:fx + 12] for row in c.a[fy - 11:fy + 12]])
    strip = Canvas(23 * 4, 23)
    for i, f in enumerate(frames):
        for j, row in enumerate(f):
            for k, col in enumerate(row):
                strip.a[j][i * 23 + k] = col
    meta = {"texture": "workshop_anim.png", "target": "workshop_lit.png",
            "destination_xy": [fx - 11, fy - 11],
            "frames_xywh": [[i * 23, 0, 23, 23] for i in range(4)],
            "frame_ms": 115, "loop": True, "blend": "replace"}
    return strip, meta


# ================================================================== upper deck
UD_H = 56
UD_FEET = 46


def upper_deck():
    c = Canvas(W, UD_H, 'DUSK')
    vp = (108, 14)
    # ceiling under the hull: ribs curving overhead
    c.r(0, 0, W, 5, 'NIGHT')
    c.hl(0, 4, W, 'VOID')
    for x in range(-8, W, 36):
        c.r(x, 0, 4, 5, 'SLATE')
        c.vl(x, 0, 5, 'STEEL')
    # back wall, a little warmer (living quarters): plum and mauve panels
    c.r(0, 5, W, 33, 'PLUM')
    for x in range(10, W, 30):
        c.vl(x, 5, 33, 'VOID')
        c.vl(x + 1, 5, 33, 'MAUVE')
    c.hl(0, 5, W, 'VOID')
    c.hl(0, 37, W, 'VOID')
    floor_plane(c, 38, 47, vp, ['SOOT', 'NIGHT', 'DUSK', 'SLATE'], 20, 'VOID')
    c.hl(0, 38, W, 'VOID')
    # interdeck: the deck's front lip, then structure down to the workshop
    c.hl(0, 48, W, 'HAZE')
    c.hl(0, 49, W, 'STEEL')
    c.r(0, 50, W, 2, 'SLATE')
    c.r(0, 52, W, 4, 'VOID')
    for x in range(6, W, 16):
        c.p(x, 50, 'MIST')
    for x in range(0, W, 24):
        c.r(x, 52, 10, 4, 'NIGHT')
        c.hl(x, 52, 10, 'DUSK')
    # bunks: one recessed capsule surround (radius 10) holding two berths
    c.rrect(PAD + 1, 6, 54, 32, 10, 'MAUVE')
    c.rrect(PAD + 2, 7, 52, 30, 9, 'VOID')
    c.rrect(PAD + 3, 8, 50, 29, 8, 'NIGHT')
    for y in range(8, 30):
        pass
    for i, by in enumerate((7, 22)):
        bx = PAD + 2
        c.r(bx + 4, by + 8, 42, 4, 'SLATE')                 # mattress
        c.hl(bx + 4, by + 8, 42, 'STEEL')
        c.r(bx + 14, by + 7, 30, 4, 'WINE' if i else 'ORBIT')   # blanket
        c.hl(bx + 14, by + 7, 30, 'MAUVE' if i else 'BLUE')
        c.r(bx + 5, by + 6, 7, 3, 'PALE')                    # pillow
        c.hl(bx + 5, by + 6, 7, 'BONE')
        c.hl(bx + 2, by + 12, 46, 'DUSK')                   # berth lip
        c.hl(bx + 2, by + 13, 46, 'STEEL')
        # curtain over the far end, folds as vertical bands
        for k in range(12):
            col = ['MAUVE', 'PLUM', 'SIENNA', 'MAUVE'][k % 4]
            c.vl(bx + 36 + k, by + 1, 12, col)
        c.hl(bx + 34, by + 1, 16, 'BRASS')
    # the surround's lit rim (upper-left) and a blanket over the lower lip
    for y in range(6, 38):
        for x in range(PAD + 1, PAD + 56):
            if c.get(x, y) == 'MAUVE' and (x < PAD + 12 or y < 10):
                c.p(x, y, 'SIENNA' if (x < PAD + 4 or y < 7) else 'MAUVE')
    c.r(PAD + 24, 35, 10, 4, 'WINE')
    c.hl(PAD + 24, 35, 10, 'MAUVE')
    c.remap(PAD + 2, 38, 56, 2, DOWN)
    # galley shelf: kettle, mugs, a jar, a hanging plant
    gx = PAD + 70
    c.r(gx, 20, 46, 2, 'CHESTNUT')
    c.hl(gx, 20, 46, 'SIENNA')
    c.r(gx, 22, 46, 1, 'UMBER')
    c.remap(gx, 23, 46, 2, DOWN)
    c.ell(gx + 8, 16, 5, 4, 'HAZE')
    c.ell(gx + 7, 15, 3, 2.5, 'MIST')
    c.r(gx + 7, 10, 3, 2, 'STEEL')
    c.r(gx + 13, 14, 3, 2, 'STEEL')
    for i, col in enumerate(['RED', 'BONE', 'CYAN']):
        c.r(gx + 22 + i * 6, 16, 4, 4, col)
        c.p(gx + 26 + i * 6, 17, col)
    c.r(gx + 40, 13, 5, 7, 'PETROL')
    c.hl(gx + 40, 13, 5, 'CYAN')
    c.vl(gx + 34, 5, 6, 'STEEL')
    for (px, py) in [(gx + 31, 11), (gx + 33, 12), (gx + 36, 11), (gx + 32, 14), (gx + 37, 13), (gx + 35, 15), (gx + 30, 14)]:
        c.r(px, py, 2, 2, 'GREEN')
        c.p(px, py + 1, 'PINE')
    c.r(gx + 31, 9, 7, 3, 'COPPER')
    c.hl(gx + 31, 9, 7, 'BRASS')
    # galley counter below, top plane visible, then cupboards
    c.r(gx - 2, 27, 50, 3, 'STEEL')
    c.hl(gx - 2, 27, 50, 'MIST')
    c.r(gx - 2, 30, 50, 8, 'SLATE')
    for k in range(3):
        c.chamfer(gx + 1 + k * 16, 31, 13, 6, 1, 'DUSK')
        c.r(gx + 8 + k * 16, 33, 3, 1, 'HAZE')
    c.remap(gx - 2, 38, 52, 2, DOWN)
    # a small round viewport between galley and ladder
    porthole(c, PAD + 142, 20, 9, space_view)
    # the ladder hatch continues the workshop ladder up through the floor
    lad = PAD + 174
    for side in (lad, lad + 9):
        c.vl(side, 6, UD_H - 6, 'STEEL')
        c.vl(side + 1, 6, UD_H - 6, 'SLATE')
    for y in range(9, UD_H, 7):
        c.hl(lad + 2, y, 7, 'HAZE')
        c.hl(lad + 2, y + 1, 7, 'NIGHT')
    c.r(lad - 2, 48, 14, 1, 'NIGHT')
    # warm lamp over the galley
    lx = PAD + 92
    c.vl(lx, 5, 3, 'GUNMETAL')
    c.remap_fn(lambda x, y: math.hypot(x + .5 - (lx + 1), (y + .5 - 10) * 1.2) < 10 and 5 < y < 27, WARM)
    c.remap_fn(lambda x, y: math.hypot(x + .5 - (lx + 1), (y + .5 - 10) * 1.2) < 5 and 5 < y < 27, {'MAUVE': 'SIENNA', 'PLUM': 'MAUVE'})
    c.remap_fn(lambda x, y: ((x + .5 - (lx + 1)) / 16) ** 2 + ((y + .5 - 27.5) / 2.5) ** 2 <= 1, {'STEEL': 'SIENNA', 'MIST': 'PEACH', 'SLATE': 'MAUVE'})
    c.stamp(lx - 2, 7, {'a': 'BRASS', 'b': 'GOLD', 'c': 'CREAM'}, ".aa.\nabba\n.cc.")
    return c


# ==================================================================== hull top
def hull_top():
    c = Canvas(W, 16, 'VOID')
    rnd = random.Random(11)
    for _ in range(40):
        c.p(rnd.randrange(W), rnd.randrange(10), rnd.choice(['SLATE', 'STEEL', 'HAZE', 'MIST']))
    for x in range(W):
        top = 3 + round(((x + .5 - 108) / 108) ** 2 * 10)
        for y in range(top, 16):
            d = y - top
            col = ['HAZE', 'STEEL', 'SLATE', 'SLATE', 'DUSK'][min(d, 4)]
            # upper-left key: the left shoulder of the hull is brighter
            if d == 0 and x > 120:
                col = 'STEEL'
            if d == 1 and x < 90:
                col = 'HAZE' if x % 2 == 0 else 'STEEL'
            c.p(x, y, col)
        if x % 27 == 5:
            for y in range(top + 1, 16):
                c.p(x, y, 'NIGHT')
                c.p(x + 1, y, 'STEEL')
        if x % 9 == 0 and top + 3 < 15:
            c.p(x, top + 3, 'HAZE')
    c.hl(0, 14, W, 'NIGHT')
    c.hl(0, 15, W, 'VOID')
    # a beacon on the crown: core plus two solid rings
    bx = 108 + 22
    c.vl(bx, 0, 4, 'STEEL')
    c.p(bx, 0, 'RED')
    c.p(bx - 1, 0, 'WINE')
    c.p(bx + 1, 0, 'WINE')
    # a dish on the left shoulder
    c.stamp(48, 2, {'a': 'MIST', 'b': 'STEEL', 'c': 'SLATE'}, "a....\nba..a\n.bbab\n..cb.\n..c..")
    return c


# =================================================================== brassmoor
BM_H = 192
BM_FLOOR = (112, 127)
# player first, then passers-by
BM_FEET = [[90, 124], [25, 116], [44, 120], [132, 116], [157, 122]]
# how each stands: [facing, action] (player first): two groups and the player
BM_CROWD = [[1, 'idle'], [-1, 'work'], [-1, 'idle'], [1, 'work'], [-1, 'idle']]


def brassmoor():
    c = Canvas(W, BM_H, 'VOID')
    rnd = random.Random(21)
    vp = (108, 64)
    # --- the sky and Brassmoor's ring, pale and low in contrast (crop-able)
    for _ in range(110):
        c.p(rnd.randrange(W), rnd.randrange(112), rnd.choice(['DUSK', 'SLATE', 'STEEL', 'HAZE']))
    cx, cy, R = 30, 330, 318
    for x in range(W):
        for j, col in enumerate(['HAZE', 'STEEL', 'STEEL', 'SLATE', 'SLATE', 'DUSK', 'NIGHT']):
            y = round(cy - math.sqrt(R * R - (x - cx) ** 2)) + j
            c.p(x, y, col)
        y0 = round(cy - math.sqrt(R * R - (x - cx) ** 2))
        if x % 12 == 0:
            c.vl(x, y0, 6, 'NIGHT')
        if x % 12 == 1:
            c.p(x, y0 + 2, 'MIST')
    # inner rim of the ring, further away: thinner and dimmer
    for x in range(W):
        y = round(cy - math.sqrt((R - 30) ** 2 - (x - cx) ** 2)) + 10
        c.p(x, y, 'DUSK')
        c.p(x, y + 1, 'SLATE' if x % 7 else 'STEEL')
    # --- concourse: the glazed barrel vault, seen from under its front arch
    top = 30
    # back wall with tall round-headed windows between teal pillars
    c.r(0, top + 14, W, BM_FLOOR[0] - top - 14, 'DUSK')
    bays = [(PAD - 22, 34), (PAD + 18, 34), (PAD + 58, 34), (PAD + 98, 34), (PAD + 138, 34), (PAD + 178, 34)]
    for bx, bw in bays:
        # window: a rounded arch, the ring beyond seen through glass
        for y in range(top + 18, BM_FLOOR[0] - 22):
            for x in range(bx + 4, bx + bw - 4):
                r = (bw - 8) / 2
                cxw = bx + 4 + r
                if y < top + 18 + r and math.hypot(x + .5 - cxw, y + .5 - (top + 18 + r)) > r:
                    continue
                c.p(x, y, 'NIGHT')
        # the distant ring's underside through the glass: pale bands
        for x in range(bx + 4, bx + bw - 4):
            for j, col in enumerate(['SLATE', 'STEEL', 'SLATE', 'DUSK']):
                y = 78 + j + (x - 100) // 14
                if c.get(x, y) == 'NIGHT':
                    c.p(x, y, col)
            yb = 64 + (x * 7) % 5
            if c.get(x, yb) == 'NIGHT' and x % 5 == 0:
                c.p(x, yb, 'STEEL')
        # mullions and the arch frame (lit upper-left)
        r = (bw - 8) / 2
        cxw = bx + 4 + r
        for y in range(top + 17, BM_FLOOR[0] - 21):
            for x in range(bx + 3, bx + bw - 3):
                d = math.hypot(x + .5 - cxw, y + .5 - (top + 18 + r))
                on_arch = y < top + 18 + r and r <= d < r + 1.3
                on_side = y >= top + 18 + r and (x in (bx + 3, bx + bw - 4))
                if on_arch or on_side:
                    c.p(x, y, 'STEEL' if (x < cxw) else 'SLATE')
        c.vl(round(cxw), top + 18, BM_FLOOR[0] - top - 40, 'SLATE')
        c.hl(bx + 4, 66, bw - 8, 'SLATE')
        c.hl(bx + 3, BM_FLOOR[0] - 22, bw - 6, 'STEEL')
        c.hl(bx + 3, BM_FLOOR[0] - 21, bw - 6, 'NIGHT')
    # pillars: teal enamel cylinders with brass collars
    for px in [PAD - 4 + 40 * k for k in range(6)]:
        cylinder_v(c, px, top + 10, BM_FLOOR[0] - top - 10, ['SEAFOAM', 'CELADON', 'SEAFOAM', 'ENAMEL', 'ENAMEL', 'OXIDE', 'SOOT'])
        for y in (top + 10, BM_FLOOR[0] - 8):
            c.r(px - 1, y, 9, 3, 'BRASS')
            c.hl(px - 1, y, 9, 'GOLD')
            c.hl(px - 1, y + 2, 9, 'RUST')
        c.remap(px + 7, top + 13, 2, BM_FLOOR[0] - top - 13, DOWN)
    # the vault: curved ribs overhead, a soffit over the back wall
    for x in range(W):
        y = top + round(((x + .5 - 108) / 108) ** 2 * -10) + 10
        c.r(x, 0 + top, 1, max(0, y - top), 'NIGHT')
        c.p(x, y, 'STEEL')
        c.p(x, y + 1, 'SLATE')
        c.p(x, y + 2, 'VOID')
    for k in range(-6, 7):
        xb = 108 + k * 18
        c.line(xb, top, round(108 + (xb - 108) * 0.85), top + 8, 'DUSK')
    c.hl(0, top, W, 'SLATE')
    c.hl(0, top - 1, W, 'STEEL')
    c.hl(0, top - 2, W, 'NIGHT')

    # the dominant curve: one great elliptical arch across the concourse,
    # upper-left edge lit, underside dark; the clock hangs in front of it
    acx, acy, arx, ary, th = 108, 90, 102, 58, 10
    for y in range(20, acy + 1):
        for x in range(W):
            d = math.hypot((x + .5 - acx) / arx, (y + .5 - acy) / ary)
            # thickness measured roughly in px along the normal
            k = (d - 1) * min(arx, ary)
            if 0 <= k < th:
                col = 'HAZE' if k < 1.2 and x < 150 else ('STEEL' if k < 3 and x < 120 else ('SLATE' if k < th - 2 else ('DUSK' if k < th - 1 else 'NIGHT')))
                if k < 1.2 and x >= 150:
                    col = 'SLATE'
                c.p(x, y, col)
    for t in range(9):
        a = math.pi * (0.1 + 0.8 * t / 8)
        x, y = acx - math.cos(a) * (arx + 3.5), acy - math.sin(a) * (ary + 3.5)
        c.p(round(x), round(y), 'HAZE')
    # --- the noodle cantina (left): awning, warm counter, lamp
    nx, nw = PAD + 2, 58
    c.r(nx, 70, nw, 42, 'PLUM')
    c.r(nx + 3, 74, nw - 6, 20, 'UMBER')
    for k in range(4):
        c.r(nx + 8 + k * 13, 76, 9, 6, 'ESPRESSO')
        c.hl(nx + 8 + k * 13, 76, 9, 'CHESTNUT')
        c.p(nx + 9 + k * 13, 79, 'GOLD')
    # awning: scalloped stripes, rounded front edge
    for x in range(nx - 3, nx + nw + 3):
        col = 'RED' if ((x - nx) // 6) % 2 == 0 else 'BONE'
        c.vl(x, 64, 6, col)
        if ((x - nx) % 6) in (0, 5):
            c.p(x, 70, col)
        else:
            c.p(x, 70, col)
            c.p(x, 71, col)
    c.hl(nx - 3, 63, nw + 6, 'WINE')
    c.remap(nx - 3, 70, nw + 6, 2, {'BONE': 'PALE', 'RED': 'WINE'})
    # sign
    c.chamfer(nx + 14, 52, 30, 10, 2, 'VOID')
    c.chamfer(nx + 15, 53, 28, 8, 2, 'WINE')
    c.stamp(nx + 22, 53, {'a': 'CREAM', 'b': 'GOLD'}, "....a..a....\n.....a..a...\nbbbbbbbbbbbb\n.aaaaaaaaaa.\n..aaaaaaaa..")
    c.vl(nx + 20, 44, 8, 'GUNMETAL')
    c.vl(nx + 38, 44, 8, 'GUNMETAL')
    # counter: top plane, front face, stools
    c.r(nx, 96, nw, 3, 'SIENNA')
    c.hl(nx, 96, nw, 'PEACH')
    c.r(nx, 99, nw, 12, 'CHESTNUT')
    c.hl(nx, 99, nw, 'ESPRESSO')
    for k in range(5):
        c.vl(nx + 4 + k * 12, 100, 10, 'ESPRESSO')
    c.remap(nx, 111, nw + 2, 3, DOWN)
    # steaming bowl and the cook's pot
    c.r(nx + 10, 93, 7, 3, 'BONE')
    c.hl(nx + 11, 95, 5, 'MIST')
    c.r(nx + 36, 90, 9, 6, 'GUNMETAL')
    c.hl(nx + 36, 90, 9, 'STEEL')
    for k, (sx, sy) in enumerate([(13, 90), (14, 88), (13, 86), (39, 87), (40, 85), (41, 83)]):
        c.p(nx + sx, sy, 'MIST')
    # lamp over the counter: core, two halo bands, pool
    lx, ly = nx + 28, 62
    def warm_pool(cx, cy, rx, ry, y0, y1, table):
        c.remap_fn(lambda x, y: ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1 and y0 <= y < y1, table)
    warm_pool(lx, 82, 34, 24, 72, 112, WARM)
    warm_pool(lx, 120, 34, 6, 113, 128, WARM)
    warm_pool(lx, 120, 18, 3, 113, 128, {'MAUVE': 'SIENNA', 'PLUM': 'MAUVE', 'SIENNA': 'PEACH'})
    for k in range(3):
        c.p(nx + 10 + k * 18, 72, 'CREAM')
        c.p(nx + 10 + k * 18, 73, 'GOLD')

    # --- the departure clock, hung from the vault on two rods
    kx, ky = PAD + 92, 54
    c.vl(kx - 6, top + 10, ky - top - 18, 'GUNMETAL')
    c.vl(kx + 8, top + 10, ky - top - 18, 'GUNMETAL')
    c.ell(kx + .5, ky + .5, 11, 11, 'RUST')
    c.ell(kx + .5, ky + .5, 10, 10, 'BRASS')
    c.ell(kx - .5, ky - .5, 9, 9, 'GOLD')
    c.ell(kx + .5, ky + .5, 8, 8, 'BONE')
    c.ring(kx + .5, ky + .5, 7, 8, 'PALE')
    for a in range(12):
        t = a * math.pi / 6
        c.p(round(kx + math.cos(t) * 6), round(ky + math.sin(t) * 6), 'STEEL')
    c.line(kx, ky, kx, ky - 5, 'VOID')
    c.line(kx, ky, kx + 4, ky + 1, 'WINE')
    c.p(kx, ky, 'VOID')

    # --- freight (right): conveyor and stacked crates
    fx = PAD + 124
    c.r(fx, 98, 60, 4, 'GUNMETAL')
    c.hl(fx, 98, 60, 'STEEL')
    c.r(fx, 102, 60, 3, 'SOOT')
    for k in range(10):
        c.ell(fx + 3 + k * 6, 103.5, 1.6, 1.6, 'STEEL')
    for k in range(3):
        c.vl(fx + 4 + k * 26, 105, BM_FLOOR[0] - 105, 'NIGHT')
    c.remap(fx, BM_FLOOR[0], 62, 2, DOWN)

    def crate(x, y, w, h, face, top_c, side, edge, mark=None):
        c.r(x, y, w, h, face)
        c.r(x + 2, y - 3, w, 3, top_c)
        c.line(x, y - 1, x + 2, y - 3, edge)
        c.hl(x + 2, y - 3, w, edge)
        c.r(x + w, y - 2, 2, h + 1, side)
        c.vl(x, y, h, edge)
        c.hl(x, y + h - 1, w, side)
        if mark:
            c.r(x + w // 2 - 2, y + h // 2 - 2, 4, 4, mark)
    crate(fx + 4, 86, 16, 12, 'COPPER', 'BRASS', 'RUST', 'GOLD', 'UMBER')
    crate(fx + 24, 88, 12, 10, 'ENAMEL', 'SEAFOAM', 'OXIDE', 'CELADON')
    crate(fx + 40, 82, 18, 16, 'SLATE', 'STEEL', 'DUSK', 'HAZE', 'GOLD')
    crate(fx + 43, 70, 12, 12, 'WINE', 'MAUVE', 'PLUM', 'RED')
    # a cargo hook on a chain from the vault, a crate hanging off it
    for y in range(top + 10, 62, 2):
        c.p(PAD + 166, y, 'STEEL')
        c.p(PAD + 166, y + 1, 'SLATE')
    c.stamp(PAD + 163, 62, {'a': 'GOLD', 'b': 'BRASS'}, ".aa.\na..a\n...b\n..bb")
    # --- the concourse floor
    floor_plane(c, BM_FLOOR[0], BM_FLOOR[1], vp, ['SOOT', 'NIGHT', 'DUSK', 'DUSK', 'SLATE'], 20, 'VOID')
    c.hl(0, BM_FLOOR[0], W, 'VOID')
    warm_pool(lx, 120, 34, 6, 113, 128, WARM)
    warm_pool(lx, 120, 18, 3, 113, 128, {'MAUVE': 'SIENNA', 'PLUM': 'MAUVE', 'SIENNA': 'PEACH'})
    # platform edge: lit lip, hazard stripes, the drop into the berth
    c.hl(0, 128, W, 'HAZE')
    c.hl(0, 129, W, 'STEEL')
    for x in range(W):
        c.r(x, 130, 1, 3, 'GOLD' if ((x // 4) % 2) else 'SOOT')
    c.hl(0, 133, W, 'NIGHT')
    # --- the berth: a recessed dock well with walls in perspective
    vp2 = (108, 150)
    c.r(0, 134, W, BM_H - 134, 'NIGHT')
    for y in range(134, BM_H):
        f = (y - 134) / (BM_H - 134)
        inset = round(10 + 14 * (1 - f))
        c.r(0, y, inset, 1, 'DUSK')
        c.r(W - inset, y, inset, 1, 'DUSK')
        c.p(inset, y, 'SLATE')
        c.p(W - inset - 1, y, 'VOID')
    c.r(0, 134, W, 3, 'VOID')
    for x in range(30, W - 20, 24):
        c.vl(x, 137, 40, 'DUSK')
    # docking clamps: curved arms from the walls
    for side in (-1, 1):
        x0 = 108 + side * 70
        for t in range(24):
            a = t / 23
            x = round(x0 - side * a * 12)
            y = 140 + round(a * 14 - math.sin(a * math.pi) * 3)
            c.r(x - 1, y, 3, 2, 'GUNMETAL')
            c.p(x - 1, y, 'STEEL')
    # the berthed tug, three-quarter view: rounded hull, lit roof, warm cabin
    tug(c, 108, 168)
    # berth floor and a dock sill
    c.r(0, 184, W, 8, 'SOOT')
    c.hl(0, 184, W, 'GUNMETAL')
    for x in range(0, W, 12):
        c.vl(x, 185, 7, 'VOID')
    # cool guide lights along the berth sides, two solid rings each
    for x in (20, 196):
        c.p(x, 176, 'CYAN')
        c.p(x - 1, 176, 'PETROL')
        c.p(x + 1, 176, 'PETROL')
    return c


def tug(c, cx, cy):
    """A little orange tug, nose right, about 92x26, rounded at both ends."""
    w, h = 92, 22
    x0, y0 = cx - w // 2, cy - h // 2
    # hull: a long capsule; lit roof band, orange flank, dark belly
    for y in range(h):
        for x in range(w):
            rx = w / 2
            dx = (x + .5 - rx) / rx
            dy = (y + .5 - h / 2) / (h / 2)
            # blunt stern, rounder nose
            k = 4 if dx < 0 else 2
            if abs(dx) ** k + dy ** 2 > 1:
                continue
            t = y / h
            col = 'BRASS' if t < .18 else ('ORANGE' if t < .32 else ('COPPER' if t < .62 else ('RUST' if t < .82 else 'UMBER')))
            if t < .1 and dx < .3:
                col = 'GOLD'
            c.p(x0 + x, y0 + y, col)
    # a stripe and hull seams
    c.hl(x0 + 8, y0 + 13, w - 20, 'BONE')
    c.hl(x0 + 8, y0 + 14, w - 20, 'PALE')
    for sx in range(x0 + 20, x0 + w - 16, 16):
        c.vl(sx, y0 + 4, h - 8, 'RUST')
    # cabin: a rounded glasshouse on top, warm inside
    c.rrect(x0 + 48, y0 - 9, 26, 12, 4, 'RUST')
    c.rrect(x0 + 49, y0 - 8, 24, 10, 3, 'COPPER')
    c.rrect(x0 + 52, y0 - 6, 18, 6, 2, 'UMBER')
    c.r(x0 + 53, y0 - 5, 6, 4, 'GOLD')
    c.r(x0 + 61, y0 - 5, 6, 4, 'CREAM')
    c.hl(x0 + 53, y0 - 5, 6, 'CREAM')
    c.hl(x0 + 50, y0 - 8, 20, 'BRASS')
    # engine pod at the stern and a lamp on the nose
    c.rrect(x0 - 6, y0 + 4, 12, 13, 3, 'GUNMETAL')
    c.vl(x0 - 6, y0 + 7, 7, 'STEEL')
    c.r(x0 - 7, y0 + 8, 2, 5, 'CYAN')
    c.vl(x0 - 8, y0 + 9, 3, 'PETROL')
    c.p(x0 + w - 3, y0 + 7, 'CREAM')
    c.p(x0 + w - 2, y0 + 7, 'YELLOW')
    # shadow on the berth below
    c.remap(x0, y0 + h, w, 3, DOWN)


def brassmoor_fg():
    """Foreground: a dark pillar foot and rail on the right edge of the
    concourse, over the people."""
    c = Canvas(W, BM_H, None)
    c.a = [[None] * W for _ in range(BM_H)]
    x0 = PAD + 172
    for y in range(52, 134):
        c.r(x0, y, W - x0, 1, 'VOID')
        c.p(x0, y, 'DUSK')
        c.p(x0 + 1, y, 'NIGHT')
    for y in range(40, 52):
        d = 52 - y
        c.r(x0 + d // 2, y, W - x0, 1, 'VOID')
        c.p(x0 + d // 2, y, 'DUSK')
    c.r(x0 + 2, 100, W - x0 - 2, 2, 'NIGHT')
    # a short diagonal guard rail from the pillar down to the platform edge
    for t in range(40):
        f = t / 39
        x, y = round(204 - 26 * f), round(107 + 21 * f)
        c.r(x, y, 2, 2, 'VOID')
        c.p(x, y, 'SLATE')
    c.r(176, 120, 3, 9, 'VOID')
    c.vl(176, 120, 9, 'DUSK')
    return c


def write_all(out):
    os.makedirs(out, exist_ok=True)
    workshop(True).save(os.path.join(out, 'workshop_lit.png'))
    workshop(False).save(os.path.join(out, 'workshop_dark.png'))
    save_alpha(workshop_fg(), os.path.join(out, 'workshop_fg.png'))
    strip, meta = fan_anim()
    strip.save(os.path.join(out, 'workshop_anim.png'))
    json.dump(meta, open(os.path.join(out, 'workshop_anim.json'), 'w'), indent=2)
    upper_deck().save(os.path.join(out, 'upper_deck.png'))
    hull_top().save(os.path.join(out, 'hull_top.png'))
    brassmoor().save(os.path.join(out, 'brassmoor.png'))
    save_alpha(brassmoor_fg(), os.path.join(out, 'brassmoor_fg.png'))
    # where people stand on the concourse: x in the 180 design frame, y in
    # the painting; keep any other notes (e.g. tappable places) as they are
    jp = os.path.join(out, 'brassmoor.json')
    notes = json.load(open(jp)) if os.path.exists(jp) else {}
    notes['feet'] = BM_FEET
    notes['crowd'] = BM_CROWD
    json.dump(notes, open(jp, 'w'))


def save_alpha(c, path):
    from canvas import RGB
    import pix
    pix.write(path, [[RGB[v] if v else (0, 0, 0, 0) for v in row] for row in c.a])


if __name__ == '__main__':
    write_all(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'game/art/rooms'))
