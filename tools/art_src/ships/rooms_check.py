"""Room-fit overlay for review (protocol stage 2). Draws outlines over the
hand-drawn views; it is a diagram, never game art.
python3 tools/art_src/ships/rooms_check.py <hull_dir> <out.png>"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'mock_ship_views'))
from kit import Img, load  # noqa: E402
import grid  # noqa: E402

COL = dict(engine='RED', workshop='CYAN', cargo='GOLD', bunks='ROSE', galley='LIME',
           hall='BONE', forepeak='ORANGE', helm='SKY')


def view(d, v, key, rooms, k=4):
    w, h, rows, _ = grid.read_grid(os.path.join(d, v + '.txt'), key)
    base = Img(w * k, h * k, 'NIGHT')
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in key:
                base.r(x * k, y * k, k, k, key[ch])
    # dim the art so the outlines read
    for y in range(base.h):
        for x in range(base.w):
            if (x + y) % 2:
                p = base.a[y][x]; base.a[y][x] = (p[0] // 3, p[1] // 3, p[2] // 3) + tuple(p[3:])
    for i, r in enumerate(rooms):
        x0, y0, x1, y1 = r[v]
        c = COL[r['id']]
        for t in range(2):
            base.hl(x0 * k + t, y0 * k + t, (x1 - x0) * k - 2 * t, c); base.hl(x0 * k + t, y1 * k - 1 - t, (x1 - x0) * k - 2 * t, c)
            base.vl(x0 * k + t, y0 * k + t, (y1 - y0) * k - 2 * t, c); base.vl(x1 * k - 1 - t, y0 * k + t, (y1 - y0) * k - 2 * t, c)
        base.text(str(i + 1), x0 * k + 4, y0 * k + 4, c)
    return base


if __name__ == '__main__':
    d, out = sys.argv[1], sys.argv[2]
    key = grid.read_key(d)
    rooms = json.load(open(os.path.join(d, 'rooms_layout.json')))['rooms']
    s, t = view(d, 'side', key, rooms), view(d, 'top', key, rooms)
    legend_w = 150
    im = Img(s.w + legend_w + 12, s.h + t.h + 16, 'NIGHT')
    im.paste(s, 4, 4); im.paste(t, 4, s.h + 12)
    for i, r in enumerate(rooms):
        im.text('%d %s' % (i + 1, r['name']), s.w + 12, 8 + i * 12, COL[r['id']])
    im.save(out)
