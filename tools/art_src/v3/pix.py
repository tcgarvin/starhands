"""Tiny standard-library PNG helpers for the v3 art scripts.

Images are lists of rows of (r, g, b, a) tuples. read() handles 8-bit
RGB/RGBA/palette PNGs (all filter types); write() saves RGBA.
"""
import struct
import zlib


def read(path):
    b = open(path, 'rb').read()
    assert b[:8] == b'\x89PNG\r\n\x1a\n', path
    i = 8
    idat = b''
    plte = None
    trns = None
    while i < len(b):
        n, = struct.unpack('>I', b[i:i + 4])
        t = b[i + 4:i + 8]
        d = b[i + 8:i + 8 + n]
        if t == b'IHDR':
            w, h, depth, ct, _, _, lace = struct.unpack('>IIBBBBB', d)
            assert depth == 8 and lace == 0, (path, depth, lace)
        elif t == b'PLTE':
            plte = [tuple(d[j:j + 3]) for j in range(0, len(d), 3)]
        elif t == b'tRNS':
            trns = d
        elif t == b'IDAT':
            idat += d
        i += 12 + n
    k = {2: 3, 6: 4, 3: 1, 0: 1, 4: 2}[ct]
    raw = zlib.decompress(idat)
    stride = w * k
    rows = []
    prev = bytearray(stride)
    p = 0
    for _ in range(h):
        f = raw[p]
        line = bytearray(raw[p + 1:p + 1 + stride])
        p += 1 + stride
        for x in range(stride):
            a = line[x - k] if x >= k else 0
            c = prev[x - k] if x >= k else 0
            u = prev[x]
            if f == 1:
                line[x] = (line[x] + a) & 255
            elif f == 2:
                line[x] = (line[x] + u) & 255
            elif f == 3:
                line[x] = (line[x] + (a + u) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(u - c), abs(a - c), abs(a + u - 2 * c)
                pr = a if pa <= pb and pa <= pc else (u if pb <= pc else c)
                line[x] = (line[x] + pr) & 255
        prev = line
        row = []
        for x in range(w):
            px = line[x * k:x * k + k]
            if ct == 2:
                row.append((px[0], px[1], px[2], 255))
            elif ct == 6:
                row.append(tuple(px))
            elif ct == 3:
                al = trns[px[0]] if trns and px[0] < len(trns) else 255
                row.append(plte[px[0]] + (al,))
            elif ct == 0:
                row.append((px[0], px[0], px[0], 255))
            else:
                row.append((px[0], px[0], px[0], px[1]))
        rows.append(row)
    return rows


def write(path, img):
    h = len(img)
    w = len(img[0])

    def chunk(t, d):
        return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    data = b''.join(b'\0' + bytes(v for px in row for v in px) for row in img)
    open(path, 'wb').write(b'\x89PNG\r\n\x1a\n'
                           + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
                           + chunk(b'IDAT', zlib.compress(data, 9)) + chunk(b'IEND', b''))


def blank(w, h, c=(0, 0, 0, 0)):
    return [[c] * w for _ in range(h)]


def scale(img, k):
    return [[px for px in row for _ in range(k)] for row in img for _ in range(k)]


def paste(dst, src, x, y):
    for j, row in enumerate(src):
        if 0 <= y + j < len(dst):
            d = dst[y + j]
            for i, px in enumerate(row):
                if 0 <= x + i < len(d) and px[3] > 0:
                    d[x + i] = px


def crop(img, x, y, w, h):
    return [row[x:x + w] for row in img[y:y + h]]


def hstack(imgs, gap=8, bg=(24, 24, 32, 255)):
    h = max(len(i) for i in imgs)
    w = sum(len(i[0]) for i in imgs) + gap * (len(imgs) + 1)
    out = blank(w, h + 2 * gap, bg)
    x = gap
    for i in imgs:
        paste(out, i, x, gap)
        x += len(i[0]) + gap
    return out


def vstack(imgs, gap=8, bg=(24, 24, 32, 255)):
    w = max(len(i[0]) for i in imgs)
    h = sum(len(i) for i in imgs) + gap * (len(imgs) + 1)
    out = blank(w + 2 * gap, h, bg)
    y = gap
    for i in imgs:
        paste(out, i, gap, y)
        y += len(i) + gap
    return out
