#!/usr/bin/env python3
"""bx3d_pack.py: packs pre-rendered frames into a BX3D-style tile codec for
the Atari ST low resolution (docs/21): one 16-colour palette, one shared
library of 8x8 tiles, one map of tile numbers per frame.

  tools/bx3d_pack.py --seq 'out/knot/rot_*.png' --seq 'out/knot/light_*.png' \\
      --tiles 4096 -o build/knot.bx3 --preview out/knot_preview.png

  tools/bx3d_pack.py --info build/knot.bx3            # header of a packed file
  tools/bx3d_pack.py --unpack build/knot.bx3 out/dec  # back to PNG frames

All frames must have the same size (multiples of 16 x 8 are used as is, others
are padded with the background). Each --seq is a sequence the player loops.

File format (big-endian):
  0  "BX3D"            4  version (1)       6  cols   8  rows   (cells)
  10 x0  12 y0 (cell position on the 40 x 25 screen)
  14 number of tiles   16 number of frames  18 number of sequences
  20 palette, 16 words (ST: 0RGB 3 bits each; --ste: STE 4-bit order)
  52 sequences: first frame, frame count (words)
  .. maps: frames x rows x cols words (tile number)
  .. tiles: 32 bytes each = 8 rows of 4 bytes (bitplane 0..3 of that row),
     the layout movep.l writes to the screen
"""
import argparse
import glob
import struct
import sys

import numpy as np
from PIL import Image

BAYER = np.array([[0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26],
                  [12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22],
                  [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25],
                  [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]])
WEIGHT = np.array([0.30, 0.59, 0.11]) ** 0.5       # perceptual weighting of RGB distances


def kmeans(x, k, weight=None, iters=12, seed=1):
    """Plain k-means (numpy only). Returns centres and labels."""
    rng = np.random.default_rng(seed)
    w = np.ones(len(x)) if weight is None else weight.astype(float)
    k = min(k, len(x))
    c = x[rng.choice(len(x), k, replace=False, p=w / w.sum())].copy()
    lab = np.zeros(len(x), int)
    for it in range(iters):
        lab = nearest(x, c)
        s = np.zeros_like(c)
        np.add.at(s, lab, x * w[:, None])
        n = np.bincount(lab, w, k)
        live = n > 0
        c[live] = s[live] / n[live, None]
        dead = np.flatnonzero(~live)
        if len(dead):                              # re-seed empty clusters on the worst-served points
            err = ((x - c[lab]) ** 2).sum(1) * w
            c[dead] = x[np.argsort(err)[-len(dead):]]
    return c, nearest(x, c)


def nearest(x, c, chunk=4096):
    out = np.empty(len(x), int)
    c2 = (c * c).sum(1)
    for i in range(0, len(x), chunk):
        a = x[i:i + chunk]
        out[i:i + chunk] = np.argmin(c2[None, :] - 2 * a @ c.T, 1)
    return out


def st_levels(ste):
    n = 16 if ste else 8
    return np.round(np.arange(n) * 255 / (n - 1))


def pairs(pal_w):
    """All pairs of palette colours (i <= j), as weighted RGB."""
    i, j = np.triu_indices(len(pal_w))
    return i, j, pal_w[i], pal_w[j] - pal_w[i]


def mix(v, pal_w, noise, chunk=8192):
    """Best two-colour mix for each weighted RGB pixel: returns the two palette
    indices, the share of the second one (0..1) and the squared error. A pair
    of distant colours gives a coarse pattern: 'noise' penalises it."""
    i, j, a, d = pairs(pal_w)
    dd = np.maximum((d * d).sum(1), 1e-9)
    ia = np.empty(len(v), int); ib = np.empty(len(v), int)
    rr = np.empty(len(v)); ee = np.empty(len(v))
    for o in range(0, len(v), chunk):
        x = v[o:o + chunk]
        r = np.clip((x @ d.T - (a * d).sum(1)[None, :]) / dd[None, :], 0, 1)
        r = np.round(r * 64) / 64
        # |x - a - r d|^2 expanded, to avoid a (pixels, pairs, 3) array
        e = ((x * x).sum(1)[:, None] - 2 * x @ a.T + (a * a).sum(1)[None, :]
             - 2 * r * (x @ d.T - (a * d).sum(1)[None, :]) + r * r * dd[None, :])
        k = np.argmin(e + noise * r * (1 - r) * dd[None, :], 1)
        n = np.arange(len(x))
        ia[o:o + chunk], ib[o:o + chunk], rr[o:o + chunk], ee[o:o + chunk] = i[k], j[k], r[n, k], e[n, k]
    return ia, ib, rr, ee


def make_palette(pix, ncol, ste, noise):
    """pix: (n,3) non-background pixels. Colour 0 is the background (black).
    k-means gives a first palette on the machine's colour grid; each entry is
    then moved one step at a time while the error of the dithered result drops."""
    lev = st_levels(ste)
    rng = np.random.default_rng(1)
    sample = pix[rng.choice(len(pix), min(len(pix), 60000), replace=False)].astype(float)
    c, _ = kmeans(sample * WEIGHT, ncol - 1, iters=25)
    q = np.abs((c / WEIGHT)[:, :, None] - lev[None, None, :]).argmin(2)
    pal = np.vstack([[0, 0, 0], q])
    test = sample[:6000] * WEIGHT
    cost = lambda p: mix(test, lev[p] * WEIGHT, noise)[3].sum() + (len(p) - len(np.unique(p, axis=0))) * 1e12
    best = cost(pal)
    for _ in range(6):
        moved = False
        for k in range(1, ncol):
            for ch in range(3):
                for step in (-1, 1):
                    t = pal.copy(); t[k, ch] += step
                    if not 0 <= t[k, ch] < len(lev):
                        continue
                    e = cost(t)
                    if e < best:
                        best, pal, moved = e, t, True
        if not moved:
            break
    order = np.argsort(pal[1:] @ np.array([30, 59, 11])) + 1      # dark to bright: colour 15 = text colour
    return np.vstack([pal[:1], pal[order]])


def dither(frames, pal_rgb, noise):
    """Ordered dithering (Bayer 8x8 aligned on the tile grid) between the two
    palette colours that mix best. Position-stable: the same gradient gives the
    same tile wherever and whenever it appears."""
    n, h, w, _ = frames.shape
    thr = ((np.tile(BAYER, (h // 8 + 1, w // 8 + 1))[:h, :w] + 0.5) / 64).ravel()
    out = np.empty((n, h, w), np.uint8)
    pw = pal_rgb * WEIGHT
    for i in range(n):
        ia, ib, r, _ = mix(frames[i].reshape(-1, 3) * WEIGHT, pw, noise)
        idx = np.where(thr < r, ib, ia)
        idx[frames[i].reshape(-1, 3).max(1) < 8] = 0
        out[i] = idx.reshape(h, w)
    return out


def cut(idx):
    """(n,h,w) -> (n, rows, cols, 64) tiles."""
    n, h, w = idx.shape
    return idx.reshape(n, h // 8, 8, w // 8, 8).transpose(0, 1, 3, 2, 4).reshape(n, h // 8, w // 8, 64)


def features(tiles, pal_rgb):
    """Vector used to compare tiles: 2x2 averages (what the eye sees of a dither
    pattern) + the pixels themselves at a lower weight (keeps edges in place)."""
    rgb = (pal_rgb[tiles] * WEIGHT).reshape(-1, 8, 8, 3)
    low = rgb.reshape(-1, 4, 2, 4, 2, 3).mean((2, 4)).reshape(len(tiles), -1)
    return np.concatenate([low * 2.0, rgb.reshape(len(tiles), -1) * 0.35], 1).astype(np.float32)


def reduce_tiles(uniq, counts, budget, pal_rgb):
    feat = features(uniq, pal_rgb)
    centres, lab = kmeans(feat, budget, counts, iters=10)
    keep = np.empty(len(centres), int)
    d = ((feat - centres[lab]) ** 2).sum(1)
    order = np.lexsort((d, lab))                   # per cluster, the member nearest to the centre
    first = np.r_[True, lab[order][1:] != lab[order][:-1]]
    keep[lab[order][first]] = order[first]
    used = np.unique(lab)
    remap = -np.ones(len(centres), int)
    remap[used] = np.arange(len(used))
    reps = uniq[keep[used]]
    lab = nearest(feat, features(reps, pal_rgb))   # final choice among the kept tiles
    return reps, lab


def planar(tiles):
    """(n,64) colour indices -> (n,32) bytes: 8 rows x 4 bitplane bytes."""
    t = tiles.reshape(-1, 8, 8).astype(np.uint8)
    out = np.zeros((len(t), 8, 4), np.uint8)
    for p in range(4):
        out[:, :, p] = np.packbits((t >> p) & 1, axis=2)[:, :, 0]
    return out.reshape(-1, 32)


def chunky(tiles32):
    b = np.unpackbits(tiles32.reshape(-1, 8, 4, 1), axis=3)       # (n, row, plane, 8)
    return sum(b[:, :, p, :].astype(np.uint8) << p for p in range(4)).reshape(-1, 64)


def st_word(c, ste):
    if ste:
        f = lambda v: (v >> 1) | ((v & 1) << 3)
        return f(c[0]) << 8 | f(c[1]) << 4 | f(c[2])
    return c[0] << 8 | c[1] << 4 | c[2]


def word_rgb(wd):
    ch = [(wd >> 8) & 15, (wd >> 4) & 15, wd & 15]
    if any(c & 8 for c in ch):
        return [(((c & 7) << 1) | (c >> 3)) * 17 for c in ch]
    return [round(c * 255 / 7) for c in ch]


def read(path):
    d = open(path, "rb").read()
    magic, ver, cols, rows, x0, y0, nt, nf, ns = struct.unpack_from(">4s8H", d, 0)
    if magic != b"BX3D" or ver != 1:
        raise SystemExit("not a BX3D v1 file")
    pal = struct.unpack_from(">16H", d, 20)
    seqs = [struct.unpack_from(">2H", d, 52 + 4 * i) for i in range(ns)]
    o = 52 + 4 * ns
    maps = np.frombuffer(d, ">u2", nf * rows * cols, o).reshape(nf, rows, cols)
    o += nf * rows * cols * 2
    tiles = np.frombuffer(d, np.uint8, nt * 32, o).reshape(nt, 32)
    if o + nt * 32 != len(d):
        raise SystemExit("size mismatch")
    return dict(cols=cols, rows=rows, x0=x0, y0=y0, pal=pal, seqs=seqs, maps=maps, tiles=tiles, size=len(d))


def decode(b):
    """Packed file -> (frames, h, w, 3) RGB."""
    rgb = np.array([word_rgb(wd) for wd in b["pal"]], np.uint8)
    t = chunky(b["tiles"])[b["maps"]]                          # (n, rows, cols, 64)
    n, r, c, _ = t.shape
    return rgb[t.reshape(n, r, c, 8, 8).transpose(0, 1, 3, 2, 4).reshape(n, r * 8, c * 8)]


def info(b):
    m = b["maps"]
    print("window %d x %d cells (%d x %d pixels) at cell %d,%d" % (b["cols"], b["rows"], b["cols"] * 8, b["rows"] * 8, b["x0"], b["y0"]))
    print("%d tiles (%d bytes), %d frames (%d bytes of maps), file %d bytes" % (len(b["tiles"]), b["tiles"].size, len(m), m.size * 2, b["size"]))
    print("palette: " + " ".join("%03X" % p for p in b["pal"]))
    for i, (first, count) in enumerate(b["seqs"]):
        s = m[first:first + count].astype(int)
        one = [(s[j] != s[j - 1]).sum() for j in range(count)]
        two = [(s[j] != s[j - 2]).sum() for j in range(count)]
        print("sequence %d: frames %d..%d; cells changed per frame: mean %.0f, max %d; against 2 frames back "
              "(double buffer): mean %.0f, max %d of %d" % (i + 1, first, first + count - 1, np.mean(one), max(one), np.mean(two), max(two), s[0].size))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--seq", action="append", default=[], metavar="GLOB", help="frames of one sequence (repeatable)")
    ap.add_argument("-o", "--output", help="packed file to write")
    ap.add_argument("--tiles", type=int, default=4096, help="maximum size of the tile library")
    ap.add_argument("--colors", type=int, default=16)
    ap.add_argument("--ste", action="store_true", help="12-bit STE palette (default: 9-bit, all machines)")
    ap.add_argument("--noise", type=float, default=0.8, help="penalty on mixing distant colours (0 = most exact colours, coarser patterns)")
    ap.add_argument("--x0", type=int, help="cell column of the window on screen (default: centred)")
    ap.add_argument("--y0", type=int, help="cell row of the window on screen (default: centred)")
    ap.add_argument("--preview", help="PNG contact sheet decoded from the packed file")
    ap.add_argument("--info", metavar="FILE")
    ap.add_argument("--unpack", nargs=2, metavar=("FILE", "DIR"))
    o = ap.parse_args()
    if o.info:
        return info(read(o.info))
    if o.unpack:
        import os
        os.makedirs(o.unpack[1], exist_ok=True)
        for i, f in enumerate(decode(read(o.unpack[0]))):
            Image.fromarray(f).save("%s/frame_%03d.png" % (o.unpack[1], i))
        return
    if not o.seq or not o.output:
        ap.error("--seq and -o are required")

    frames, seqs = [], []
    for pattern in o.seq:
        names = sorted(glob.glob(pattern))
        if not names:
            raise SystemExit("no file matches " + pattern)
        seqs.append((len(frames), len(names)))
        frames += [np.array(Image.open(n).convert("RGB")) for n in names]
    h, w = frames[0].shape[:2]
    if any(f.shape[:2] != (h, w) for f in frames):
        raise SystemExit("frames of different sizes")
    ph, pw = -h % 8, -w % 16
    src = np.stack([np.pad(f, ((ph // 2, ph - ph // 2), (pw // 2, pw - pw // 2), (0, 0))) for f in frames])
    n, h, w, _ = src.shape
    rows, cols = h // 8, w // 8
    if cols > 40 or rows > 25:
        raise SystemExit("frames larger than the 320 x 200 screen")
    x0 = ((40 - cols) // 2 if o.x0 is None else o.x0) & ~1      # the player draws cells by pairs: even column
    y0 = (25 - rows) // 2 if o.y0 is None else o.y0

    lev = st_levels(o.ste)
    pix = src.reshape(-1, 3)
    pal = make_palette(pix[pix.max(1) >= 8], o.colors, o.ste, o.noise)
    pal = np.vstack([pal, np.zeros((16 - len(pal), 3), int)])
    pal_rgb = lev[pal]
    idx = dither(src, pal_rgb[:o.colors], o.noise)
    cells = cut(idx).reshape(-1, 64)
    uniq, inv, counts = np.unique(cells, axis=0, return_inverse=True, return_counts=True)
    inv = inv.ravel()
    print("%d frames, %d x %d cells, %d cells in all, %d different tiles after dithering" % (n, cols, rows, len(cells), len(uniq)))
    if len(uniq) > o.tiles:
        reps, lab = reduce_tiles(uniq, counts, o.tiles, pal_rgb)
        uniq, inv = reps, lab[inv]
        used = np.unique(inv)                      # drop tiles nobody chose in the final pass
        remap = np.zeros(len(uniq), int); remap[used] = np.arange(len(used))
        uniq, inv = uniq[used], remap[inv]
        print("reduced to %d tiles" % len(uniq))
    blank = np.flatnonzero((uniq == 0).all(1))     # tile 0 = background, handy for the player
    if len(blank) and blank[0] != 0:
        b0 = blank[0]
        perm = np.arange(len(uniq)); perm[0], perm[b0] = b0, 0
        uniq = uniq[perm]; inv = perm[inv]
    if len(uniq) > 65535:
        raise SystemExit("more than 65535 tiles")
    maps = inv.reshape(n, rows, cols)

    out = struct.pack(">4s8H", b"BX3D", 1, cols, rows, x0, y0, len(uniq), n, len(seqs))
    out += struct.pack(">16H", *[st_word(c, o.ste) for c in pal])
    for s in seqs:
        out += struct.pack(">2H", *s)
    out += maps.astype(">u2").tobytes() + planar(uniq).tobytes()
    open(o.output, "wb").write(out)

    b = read(o.output)                             # verify by decoding what was written
    dec = decode(b)
    info(b)
    mse = ((dec.astype(float) - src) ** 2).mean()
    exact = ((pal_rgb[idx].astype(float) - src) ** 2).mean()
    blur = lambda a: a.reshape(n, rows, 4, 2, cols, 4, 2, 3).mean((3, 6))
    mse2 = ((blur(dec.astype(float)) - blur(src.astype(float))) ** 2).mean()
    print("PSNR against the source frames: %.1f dB (%.1f dB with every tile kept); on 2x2 averages: %.1f dB"
          % (10 * np.log10(255 ** 2 / mse), 10 * np.log10(255 ** 2 / exact), 10 * np.log10(255 ** 2 / mse2)))
    if o.preview:
        per = min(n, 8)
        pick = [int(i * n / per) for i in range(per)]
        sheet = np.vstack([np.hstack([src[i] for i in pick]), np.hstack([dec[i] for i in pick])])
        Image.fromarray(sheet).save(o.preview)
    return 0


if __name__ == "__main__":
    sys.exit(main())
