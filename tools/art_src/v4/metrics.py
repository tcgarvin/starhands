"""Quality-bar metrics for a painting or sprite PNG (docs/art/v4-quality-bar.md).

  python3 tools/art_src/v4/metrics.py file.png [...]

colours   distinct opaque colours
edge%     share of opaque pixels whose right or lower neighbour differs:
          a rough "detail density" (flat art is low, noise is very high)
flat      the biggest single-colour connected region, in px and as % of the
          picture: large flat areas are what read as "rudimentary"
flat>64   how many single-colour regions are bigger than 64 px (an 8x8 tile)
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'v3'))
import pix  # noqa: E402


def metrics(path):
    img = pix.read(path)
    h, w = len(img), len(img[0])
    op = [[img[y][x][3] > 0 for x in range(w)] for y in range(h)]
    n = sum(map(sum, op))
    cols = {img[y][x][:3] for y in range(h) for x in range(w) if op[y][x]}
    edge = 0
    for y in range(h):
        for x in range(w):
            if not op[y][x]:
                continue
            c = img[y][x]
            if (x + 1 < w and op[y][x + 1] and img[y][x + 1] != c) or (y + 1 < h and op[y + 1][x] and img[y + 1][x] != c):
                edge += 1
    seen = [[False] * w for _ in range(h)]
    sizes = []
    for y in range(h):
        for x in range(w):
            if seen[y][x] or not op[y][x]:
                continue
            c, st, k = img[y][x], [(x, y)], 0
            seen[y][x] = True
            while st:
                i, j = st.pop()
                k += 1
                for a, b in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
                    if 0 <= a < w and 0 <= b < h and not seen[b][a] and op[b][a] and img[b][a] == c:
                        seen[b][a] = True
                        st.append((a, b))
            sizes.append(k)
    big = max(sizes) if sizes else 0
    return dict(size=f'{w}x{h}', colours=len(cols), edge=round(100 * edge / max(n, 1), 1), flat=big,
                flat_pct=round(100 * big / max(n, 1), 1), flat64=sum(1 for s in sizes if s > 64))


if __name__ == '__main__':
    for p in sys.argv[1:]:
        m = metrics(p)
        print(f"{os.path.basename(p):28s} {m['size']:>8s} colours {m['colours']:3d}  edge {m['edge']:5.1f}%  "
              f"flat {m['flat']:5d}px ({m['flat_pct']:4.1f}%)  flat>64 {m['flat64']:3d}")
