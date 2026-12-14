"""Pure-python animated GIF from snapshot frames, for reviewing motion.

  python3 tools/art_src/motion/gif.py <frames_dir> <out.gif> [--every N] [--scale K]
        [--crop x,y,w,h] [--skip S]

Takes frameNNNNNNNN.png from tools/snapshot.sh (60 fps), keeps every Nth
(default 4, so 15 fps), scales by K (default 2) and loops forever.
"""
import os
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'v3'))
import pix  # noqa: E402


def lzw(indices, min_size):
    clear, end = 1 << min_size, (1 << min_size) + 1
    size, nxt = min_size + 1, end + 1
    table = {(i,): i for i in range(clear)}
    out, bits, nbits = bytearray(), 0, 0

    def emit(code):
        nonlocal bits, nbits
        bits |= code << nbits
        nbits += size
        while nbits >= 8:
            out.append(bits & 255)
            bits >>= 8
            nbits -= 8
    emit(clear)
    cur = ()
    for px in indices:
        k = cur + (px,)
        if k in table:
            cur = k
            continue
        emit(table[cur])
        if nxt < 4096:
            table[k] = nxt
            nxt += 1
            if nxt > (1 << size) and size < 12:
                size += 1
        else:
            emit(clear)
            table = {(i,): i for i in range(clear)}
            size, nxt = min_size + 1, end + 1
        cur = (px,)
    if cur:
        emit(table[cur])
    emit(end)
    if nbits:
        out.append(bits & 255)
    return bytes(out)


def write_gif(path, frames, delay_cs):
    h, w = len(frames[0]), len(frames[0][0])
    count = {}
    for f in frames:
        for row in f:
            for px in row:
                count[px[:3]] = count.get(px[:3], 0) + 1
    keep = sorted(count, key=lambda c: -count[c])[:256]
    colours = {c: i for i, c in enumerate(keep)}
    for c in count:
        if c not in colours:   # dimmed overlays: nearest kept colour
            colours[c] = min(range(len(keep)), key=lambda i: sum((a - b) ** 2 for a, b in zip(c, keep[i])))
    bits = max(1, (len(keep) - 1).bit_length())
    pal = list(keep)
    pal += [(0, 0, 0)] * ((1 << bits) - len(pal))
    b = bytearray(b'GIF89a' + struct.pack('<HHBBB', w, h, 0x80 | (bits - 1), 0, 0))
    b += bytes(v for c in pal for v in c)
    b += b'\x21\xff\x0bNETSCAPE2.0\x03\x01\x00\x00\x00'
    mins = max(2, bits)
    for f in frames:
        b += b'\x21\xf9\x04\x00' + struct.pack('<H', delay_cs) + b'\x00\x00'
        b += b'\x2c' + struct.pack('<HHHHB', 0, 0, w, h, 0)
        data = lzw([colours[px[:3]] for row in f for px in row], mins)
        b += bytes([mins])
        for i in range(0, len(data), 255):
            b += bytes([len(data[i:i + 255])]) + data[i:i + 255]
        b += b'\x00'
    b += b'\x3b'
    open(path, 'wb').write(b)


def main(a):
    src, out = a[0], a[1]
    every, k, cropr, skip = 4, 2, None, 0
    i = 2
    while i < len(a):
        if a[i] == '--every':
            every = int(a[i + 1])
        elif a[i] == '--scale':
            k = int(a[i + 1])
        elif a[i] == '--crop':
            cropr = list(map(int, a[i + 1].split(',')))
        elif a[i] == '--skip':
            skip = int(a[i + 1])
        i += 2
    names = sorted(n for n in os.listdir(src) if n.startswith('frame') and n.endswith('.png'))[skip::every]
    frames = []
    for n in names:
        img = pix.read(os.path.join(src, n))
        if cropr:
            img = pix.crop(img, *cropr)
        frames.append(pix.scale(img, k) if k > 1 else img)
    write_gif(out, frames, max(2, round(100 * every / 60)))
    print('%s: %d frames' % (out, len(frames)))


if __name__ == '__main__':
    main(sys.argv[1:])
