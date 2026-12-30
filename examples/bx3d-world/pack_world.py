#!/usr/bin/env python3
"""pack_world.py: turns the output of ./render (32 views of the island, depth,
height map, hero sprites) into WORLD.BIN, the data of the STE engine world.s.

  pack_world.py RENDER_DIR WORLD.BIN [--tiles 16384] [--preview out.png]

Uses the palette, dithering and tile reduction of tools/bx3d_pack.py.
Layout of WORLD.BIN (big-endian), offsets from the start of the file:
   0 "BXW1"   4 cols  6 rows  8 views  10 tiles  12 sprite sizes
  14 W/2  16 TOP  18 camera height x 256  20,22 hero start x, z (x 256)
  24 palette (16 STE words)
  56 offsets (longs): sin/cos, scale, size index, depth, height map, maps,
     cover, tiles, hero directory, shadow directory, coin directory,
     head-up display directory, coin list; the header is 128 bytes
  sin/cos   views x (sin, cos) words, x 16384
  scale     2048 words: 256 F / d for v = (i - 1024) / 64, d = CAMR - v
  size      2048 bytes: sprite size for that depth
  depth     2048 bytes: 5 d (same unit as the cover bytes)
  height    256 x 256 bytes: (h + 0.5) x 32, 255 = wall
  maps      views x rows x cols words (tile number)
  cover     views x rows x cols bytes: median depth of the cell x 5
  tiles     32 bytes each (8 rows x bitplanes 0-3)
  sprites   directory of longs [size][direction][pose], then records:
            words wide, rows, hot x, hot y; then per row and per 16-pixel
            column: mask word (1 = background kept) + 4 bitplane words
  shadows   directory of longs [size][parity], records: words, rows, hot x,
            hot y, then mask words
"""
import argparse
import os
import re
import struct
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools"))
import bx3d_pack as bp


# Where the hero starts and where the coins are (x, z in world units; see render.c for the scene).
START = (-0.5, 7.6)
COINS = [(-3.2, -1.8), (-1.2, -2.9), (4.9, 1.0), (6.1, -0.3), (0.0, 4.6),      # on rocks
         (-6.5, 0.5), (2.5, -5.5), (3.6, 6.4)]                                  # on the ground


def defines(path):
    return {m.group(1): float(m.group(2)) for m in re.finditer(r"#define\s+(\w+)\s+([-\d.]+)", open(path).read())}


def words(bits):
    """(rows, 16 n) array of 0/1 -> (rows, n) uint16."""
    b = np.packbits(bits.astype(np.uint8), axis=1)
    return (b[:, 0::2].astype(np.uint16) << 8) | b[:, 1::2]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("src")
    ap.add_argument("out")
    ap.add_argument("--tiles", type=int, default=16384)
    ap.add_argument("--noise", type=float, default=0.8)
    ap.add_argument("--red", type=int, default=2000, help="extra red pixels in the palette sample")
    ap.add_argument("--preview")
    o = ap.parse_args()
    D = defines(os.path.join(os.path.dirname(os.path.abspath(__file__)), "scene.h"))
    V, W, H, F, TOP = (int(D[k]) for k in ("VIEWS", "W", "H", "F", "TOP"))
    SIZES, DIRS, POSES, SW, SH, GFR = (int(D[k]) for k in ("SIZES", "DIRS", "POSES", "SW", "SH", "GFR"))
    cols, rows = W // 8, H // 8
    views = np.fromfile(o.src + "/views.rgb", np.uint8).reshape(V, H, W, 3)
    depth = np.fromfile(o.src + "/views.dep", np.uint16).reshape(V, H, W) / 256.0
    height = np.fromfile(o.src + "/height.bin", np.uint8)
    spr = np.fromfile(o.src + "/sprites.rgba", np.uint8).reshape(SIZES, DIRS, POSES, SH, SW, 4)
    coin = np.fromfile(o.src + "/coins.rgba", np.uint8).reshape(SIZES, GFR, SH, SW, 4)

    # palette for the scenery and the hero together (the hero is a tenth of the sample)
    rng = np.random.default_rng(2)
    pv = views.reshape(-1, 3)[rng.choice(V * H * W, 90000, replace=False)]
    ps = spr[..., :3][spr[..., 3] > 0]
    ps = ps[rng.choice(len(ps), 10000, replace=False)]
    pc = coin[..., :3][coin[..., 3] > 0]
    pc = pc[rng.choice(len(pc), 3000, replace=False)]
    v = views.reshape(-1, 3).astype(int)                 # the few red things must keep their colour
    red = np.nonzero((v[:, 0] > v[:, 1] + 70) & (v[:, 0] > v[:, 2] + 70))[0]
    pr = views.reshape(-1, 3)[rng.choice(red, min(len(red), o.red), replace=False)] if o.red and len(red) else pv[:0]
    lev = bp.st_levels(True)
    pal = bp.make_palette(np.vstack([pv, ps, pc, pr]), 16, True, o.noise)
    pal_rgb = lev[pal]
    print("palette:", " ".join("%03X" % bp.st_word(c, True) for c in pal))

    idx = bp.dither(views, pal_rgb, o.noise)
    cells = bp.cut(idx).reshape(-1, 64)
    uniq, inv, counts = np.unique(cells, axis=0, return_inverse=True, return_counts=True)
    inv = inv.ravel()
    print("%d cells, %d different tiles" % (len(cells), len(uniq)))
    if len(uniq) > o.tiles:
        uniq, lab = bp.reduce_tiles(uniq, counts, o.tiles, pal_rgb)
        inv = lab[inv]
        used = np.unique(inv)
        remap = np.zeros(len(uniq), int); remap[used] = np.arange(len(used))
        uniq, inv = uniq[used], remap[inv]
        print("reduced to %d tiles" % len(uniq))
    maps = inv.reshape(V, rows, cols)
    dec = pal_rgb[uniq[maps].reshape(V, rows, cols, 8, 8).transpose(0, 1, 3, 2, 4).reshape(V, H, W)]
    mse = ((dec - views) ** 2).mean()
    print("PSNR against the rendered views: %.1f dB" % (10 * np.log10(255 ** 2 / mse)))

    cover = np.median(depth.reshape(V, rows, 8, cols, 8).transpose(0, 1, 3, 2, 4).reshape(V, rows, cols, 64), axis=3)
    cover = np.clip(np.round(cover * 5), 0, 255).astype(np.uint8)

    # projection tables
    a = np.arange(V) * 2 * np.pi / V
    sincos = np.stack([np.round(np.sin(a) * 16384), np.round(np.cos(a) * 16384)], 1).astype(">i2")
    d = D["CAMR"] - (np.arange(2048) - 1024) / 64.0
    scale = F / d
    px = D["SMIN"] * (D["SMAX"] / D["SMIN"]) ** (np.arange(SIZES) / (SIZES - 1))
    sizeidx = np.abs(np.log(scale)[:, None] - np.log(px)[None, :]).argmin(1).astype(np.uint8)
    depthb = np.clip(np.round(d * 5), 0, 255).astype(np.uint8)

    # sprites: nearest palette colour, one-pixel black outline, cropped
    pw = pal_rgb * bp.WEIGHT

    def record(im, refx, refy):
        """RGBA picture -> words wide, rows, hot spot, then per row and 16-pixel column: mask, 4 planes."""
        h, w = im.shape[:2]
        op = im[..., 3] > 0
        ci = bp.nearest(im[..., :3].reshape(-1, 3).astype(float) * bp.WEIGHT, pw).reshape(h, w)
        grow = op.copy()
        grow[1:] |= op[:-1]; grow[:-1] |= op[1:]; grow[:, 1:] |= op[:, :-1]; grow[:, :-1] |= op[:, 1:]
        ci[~op] = 0
        ys, xs = np.nonzero(grow)
        x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        ww = (x1 - x0 + 15) // 16
        m = np.zeros((y1 - y0, ww * 16), bool); c = np.zeros((y1 - y0, ww * 16), np.uint8)
        m[:, :x1 - x0] = grow[y0:y1, x0:x1]; c[:, :x1 - x0] = ci[y0:y1, x0:x1]
        rec = np.zeros((y1 - y0, ww, 5), ">u2")
        rec[:, :, 0] = words(~m)
        for b in range(4):
            rec[:, :, 1 + b] = words((c >> b) & 1)
        return struct.pack(">2H2h", ww, y1 - y0, refx - x0, refy - y0) + rec.tobytes()

    class Block:
        def __init__(self): self.dir, self.data = [], b""
        def add(self, rec): self.dir.append(len(self.data)); self.data += rec
        def bytes(self, at):
            return struct.pack(">%dL" % len(self.dir), *[at + 4 * len(self.dir) + x for x in self.dir]) + self.data

    hero, coinb, hud = Block(), Block(), Block()
    for z in range(SIZES):
        for r in range(DIRS):
            for p in range(POSES):
                hero.add(record(spr[z, r, p], SW // 2, SH - 2))
        for r in range(GFR):
            coinb.add(record(coin[z, r], SW // 2, SH - 2))
    # head-up display: the coin, then 0-9 and /, 16 pixels apart
    from PIL import ImageDraw, ImageFont
    small = coin[5, 0]
    ys, xs = np.nonzero(small[..., 3])
    hud.add(record(small, xs.min() - 1, ys.min() - 1))
    font = ImageFont.load_default()
    for ch in "0123456789/":
        im = Image.new("RGBA", (14, 16), (0, 0, 0, 0))
        ImageDraw.Draw(im).text((1, 1), ch, font=font, fill=(255, 255, 255, 255))
        hud.add(record(np.array(im), 0, 0))
    shdir, shdata = [], b""
    for z in range(SIZES):
        w, h = int(px[z] * 0.62) | 1, max(3, int(px[z] * 0.22) | 1)
        yy, xx = np.mgrid[0:h, 0:w]
        ell = ((xx - w // 2) / (w / 2)) ** 2 + ((yy - h // 2) / (h / 2)) ** 2 <= 1
        ww = (w + 15) // 16
        for par in range(2):
            m = np.zeros((h, ww * 16), bool)
            m[:, :w] = ell & (((xx + yy) & 1) == par)
            shdir.append(len(shdata))
            shdata += struct.pack(">4H", ww, h, w // 2, h // 2) + words(~m).astype(">u2").tobytes()

    shadow_bytes = lambda at: struct.pack(">%dL" % len(shdir), *[at + 4 * len(shdir) + x for x in shdir]) + shdata
    parts = [sincos.tobytes(), scale_bytes := np.round(scale * 256).astype(">u2").tobytes(), sizeidx.tobytes(),
             depthb.tobytes(), height.tobytes(), maps.astype(">u2").tobytes(), cover.tobytes(),
             bp.planar(uniq).tobytes()]
    head = 128
    offs, pos = [], head
    for p in parts:
        offs.append(pos); pos += len(p) + (len(p) & 1)
    hm = height.reshape(int(D["HMN"]), -1)
    def ground(x, z):
        return hm[int(z * D["HMS"]) + int(D["HMN"]) // 2, int(x * D["HMS"]) + int(D["HMN"]) // 2]
    for x, z in COINS + [START]:
        assert 16 <= ground(x, z) < 255, "coin or start at %g,%g is in water or in a wall" % (x, z)
    coinlist = struct.pack(">H", len(COINS)) + b"".join(struct.pack(">2h", int(x * 256), int(z * 256)) for x, z in COINS)
    tail = []
    for blk in (hero.bytes, shadow_bytes, coinb.bytes, hud.bytes, lambda at: coinlist):
        offs.append(pos); tail.append(blk(pos)); pos += len(tail[-1])
    out = struct.pack(">4s8H", b"BXW1", cols, rows, V, len(uniq), SIZES, W // 2, TOP, int(D["CAMY"] * 256))
    out += struct.pack(">2h", int(START[0] * 256), int(START[1] * 256))
    out += struct.pack(">16H", *[bp.st_word(c, True) for c in pal])
    out += struct.pack(">13L", *offs) + bytes(head - 56 - 52)
    assert len(out) == head
    for p in parts:
        out += p + (b"\0" if len(p) & 1 else b"")
    out += b"".join(tail)
    open(o.out, "wb").write(out)
    print("tiles %d bytes, maps %d, cover %d, sprites %d, file %d bytes" % (len(parts[7]), len(parts[5]), len(parts[6]), sum(map(len, tail)), len(out)))
    if o.preview:
        Image.fromarray(np.vstack([np.hstack([views[0], views[5]]), np.hstack([dec[0], dec[5]])]).astype(np.uint8)).save(o.preview)


if __name__ == "__main__":
    main()
