#!/usr/bin/env python3
"""bx3d_render.py: renders a lit 3D object turning on an axis into PNG frames,
the input of bx3d_pack.py (BX3D-style tile codec for the Atari ST, docs/21).

Host tool (numpy + Pillow): z-buffer rasteriser, smooth normals, Blinn-Phong
lighting, optional cast shadows. The light is fixed, the object turns: the
shading changes at every frame ("light sourcing").

  # built-in test object, 64 frames of one turn + 32 frames of orbiting light
  tools/bx3d_render.py --shape knot --frames 64 --light-frames 32 --out out/knot

  # any Wavefront OBJ (colours from "usemtl" + the .mtl "Kd" lines)
  tools/bx3d_render.py --obj model.obj --frames 48 --out out/model

Writes OUT/rot_000.png ... (one turn) and OUT/light_000.png ... (object still,
light turning). Background is black (0,0,0): the packer makes it colour 0.
"""
import argparse
import math
import os
from multiprocessing import Pool

import numpy as np
from PIL import Image


# ---- meshes -------------------------------------------------------------
def tube(curve, n_u, n_v, radius, bands, colours):
    """Tube around a closed curve. curve(t) -> points for t in [0, 2 pi)."""
    t = np.arange(n_u) * (2 * math.pi / n_u)
    p = curve(t)
    d = curve(t + 1e-3) - curve(t - 1e-3)
    d /= np.linalg.norm(d, axis=1)[:, None]
    # parallel-transport frame, then spread the closing twist over the curve
    n = np.zeros_like(p)
    n[0] = np.cross(d[0], [0, 0, 1])
    n[0] /= np.linalg.norm(n[0])
    for i in range(1, n_u):
        v = n[i - 1] - d[i] * (n[i - 1] @ d[i])
        n[i] = v / np.linalg.norm(v)
    v = n[-1] - d[0] * (n[-1] @ d[0])
    v /= np.linalg.norm(v)
    twist = math.atan2(np.cross(v, n[0]) @ d[0], v @ n[0])
    b = np.cross(d, n)
    a = np.arange(n_v) * (2 * math.pi / n_v)
    ang = a[None, :] + (twist * np.arange(n_u) / n_u)[:, None]
    ring = np.cos(ang)[:, :, None] * n[:, None, :] + np.sin(ang)[:, :, None] * b[:, None, :]
    verts = (p[:, None, :] + radius * ring).reshape(-1, 3)
    norms = ring.reshape(-1, 3)
    i, j = np.meshgrid(np.arange(n_u), np.arange(n_v), indexing="ij")
    i1, j1 = (i + 1) % n_u, (j + 1) % n_v
    q = lambda x, y: (x * n_v + y).ravel()
    tris = np.concatenate([np.stack([q(i, j), q(i1, j), q(i1, j1)], 1),
                           np.stack([q(i, j), q(i1, j1), q(i, j1)], 1)])
    band = (i * bands // n_u).ravel() % len(colours)
    col = np.array(colours, float)[np.concatenate([band, band])]
    return verts, norms, tris, col


def shape(name):
    gold, teal, red, white = (1.0, 0.62, 0.10), (0.10, 0.55, 0.75), (0.85, 0.12, 0.10), (0.95, 0.95, 0.95)
    if name == "knot":      # (2,3) torus knot, striped
        c = lambda t: np.stack([(2 + np.cos(3 * t)) * np.cos(2 * t),
                                (2 + np.cos(3 * t)) * np.sin(2 * t), -np.sin(3 * t)], 1)
        return tube(c, 360, 24, 0.52, 18, [gold, teal])
    if name == "torus":
        c = lambda t: np.stack([2 * np.cos(t), 2 * np.sin(t), 0 * t], 1)
        return tube(c, 96, 32, 0.8, 12, [red, white])
    if name == "trefoil":   # thinner knot with more turns: a harder case for the codec
        c = lambda t: np.stack([(2 + 0.8 * np.cos(5 * t)) * np.cos(2 * t),
                                (2 + 0.8 * np.cos(5 * t)) * np.sin(2 * t), -0.8 * np.sin(5 * t)], 1)
        return tube(c, 480, 16, 0.30, 40, [red, white])
    raise SystemExit("unknown shape " + name)


def load_obj(path):
    mats, cur = {}, None
    verts, faces, cols = [], [], []
    colour = (0.8, 0.8, 0.8)
    base = os.path.dirname(path)
    for line in open(path, errors="replace"):
        f = line.split()
        if not f:
            continue
        if f[0] == "mtllib":
            try:
                for l in open(os.path.join(base, f[1]), errors="replace"):
                    g = l.split()
                    if g[:1] == ["newmtl"]:
                        cur = g[1]
                    elif g[:1] == ["Kd"] and cur:
                        mats[cur] = tuple(float(x) for x in g[1:4])
            except OSError:
                pass
        elif f[0] == "usemtl":
            colour = mats.get(f[1], (0.8, 0.8, 0.8))
        elif f[0] == "v":
            verts.append([float(x) for x in f[1:4]])
        elif f[0] == "f":
            idx = [int(x.split("/")[0]) for x in f[1:]]
            idx = [i - 1 if i > 0 else len(verts) + i for i in idx]
            for k in range(1, len(idx) - 1):        # fan
                faces.append([idx[0], idx[k], idx[k + 1]])
                cols.append(colour)
    v, t = np.array(verts, float), np.array(faces, int)
    fn = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])     # area-weighted smooth normals
    n = np.zeros_like(v)
    for k in range(3):
        np.add.at(n, t[:, k], fn)
    n /= np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None]
    return v, n, t, np.array(cols, float)


# ---- rendering ----------------------------------------------------------
def rot(axis, a):
    c, s = math.cos(a), math.sin(a)
    return {"x": np.array([[1, 0, 0], [0, c, -s], [0, s, c]]),
            "y": np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]),
            "z": np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])}[axis]


def raster(xy, z, tris, size, attrs=None):
    """Orthographic z-buffer (larger z = nearer). Returns z, triangle id and
    barycentric weights per pixel."""
    zb = np.full((size, size), -1e9)
    tid = np.full((size, size), -1, int)
    bw = np.zeros((size, size, 3))
    a, b, c = xy[tris[:, 0]], xy[tris[:, 1]], xy[tris[:, 2]]
    area = (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (b[:, 1] - a[:, 1]) * (c[:, 0] - a[:, 0])
    lo = np.floor(np.minimum(np.minimum(a, b), c)).astype(int).clip(0, size - 1)
    hi = np.ceil(np.maximum(np.maximum(a, b), c)).astype(int).clip(0, size - 1)
    for t in np.flatnonzero(np.abs(area) > 1e-9):
        x0, y0, x1, y1 = lo[t, 0], lo[t, 1], hi[t, 0], hi[t, 1]
        px, py = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        w0 = ((b[t, 0] - px) * (c[t, 1] - py) - (b[t, 1] - py) * (c[t, 0] - px)) / area[t]
        w1 = ((c[t, 0] - px) * (a[t, 1] - py) - (c[t, 1] - py) * (a[t, 0] - px)) / area[t]
        w2 = 1 - w0 - w1
        zz = w0 * z[tris[t, 0]] + w1 * z[tris[t, 1]] + w2 * z[tris[t, 2]]
        sub = zb[y0:y1 + 1, x0:x1 + 1]
        m = (w0 >= 0) & (w1 >= 0) & (w2 >= 0) & (zz > sub)
        if m.any():
            sub[m] = zz[m]
            tid[y0:y1 + 1, x0:x1 + 1][m] = t
            bw[y0:y1 + 1, x0:x1 + 1][m] = np.stack([w0[m], w1[m], w2[m]], 1)
    return zb, tid, bw


def render(job):
    (verts, norms, tris, cols, m_obj, light, o) = job
    s = o.size * o.ss
    v = verts @ m_obj.T
    n = norms @ m_obj.T
    k = s * 0.5 * o.fill
    xy = np.stack([s / 2 + v[:, 0] * k, s / 2 - v[:, 1] * k], 1)
    zb, tid, bw = raster(xy, v[:, 2], tris, s)
    hit = tid >= 0
    t = tris[tid[hit]]
    w = bw[hit]
    nn = (n[t] * w[:, :, None]).sum(1)
    nn /= np.maximum(np.linalg.norm(nn, axis=1), 1e-12)[:, None]
    nn[nn[:, 2] < 0] *= -1                       # two-sided
    pos = (v[t] * w[:, :, None]).sum(1)
    l = light / np.linalg.norm(light)
    lit = np.ones(len(pos))
    if o.shadows:                                # shadow map seen from the light
        up = np.array([0, 1, 0.0]) if abs(l[1]) < 0.9 else np.array([1, 0, 0.0])
        ax = np.cross(up, l); ax /= np.linalg.norm(ax)
        ay = np.cross(l, ax)
        to = lambda p: np.stack([s / 2 + (p @ ax) * k * 0.7, s / 2 - (p @ ay) * k * 0.7], 1)
        sz, _, _ = raster(to(v), v @ l, tris, s)
        q = to(pos).astype(int).clip(0, s - 1)
        lit = (pos @ l > sz[q[:, 1], q[:, 0]] - o.bias).astype(float)
    diff = np.clip(nn @ l, 0, 1) * lit
    h = l + np.array([0, 0, 1.0]); h /= np.linalg.norm(h)
    spec = np.clip(nn @ h, 0, 1) ** o.shine * lit * o.specular
    rim = o.ambient * (0.6 + 0.4 * nn[:, 2])
    c = cols[tid[hit]] * (rim + (1 - o.ambient) * diff)[:, None] + spec[:, None]
    img = np.zeros((s, s, 3))
    img[hit] = np.clip(c, 0, 1) ** (1 / 2.2)
    img = img.reshape(o.size, o.ss, o.size, o.ss, 3).mean((1, 3))
    return (img * 255 + 0.5).astype(np.uint8)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--shape", help="built-in object: knot, torus, trefoil")
    g.add_argument("--obj", help="Wavefront OBJ file")
    ap.add_argument("--out", required=True, help="output folder")
    ap.add_argument("--size", type=int, default=160, help="picture side in pixels (multiple of 16)")
    ap.add_argument("--frames", type=int, default=64, help="frames in one turn")
    ap.add_argument("--light-frames", type=int, default=0, help="extra sequence: light turning around a still object")
    ap.add_argument("--axis", default="y", choices="xyz", help="rotation axis (y = vertical)")
    ap.add_argument("--tilt", type=float, default=25, help="object tilted towards the viewer, degrees")
    ap.add_argument("--pre", default="x:90", help="rotation applied to the model first, e.g. x:90 or none")
    ap.add_argument("--light", default="-0.55,0.6,0.6", help="direction to the light (x right, y up, z to the viewer)")
    ap.add_argument("--fill", type=float, default=0.94, help="part of the picture the object may fill")
    ap.add_argument("--ss", type=int, default=3, help="supersampling")
    ap.add_argument("--ambient", type=float, default=0.22)
    ap.add_argument("--specular", type=float, default=0.55)
    ap.add_argument("--shine", type=float, default=40)
    ap.add_argument("--no-shadows", dest="shadows", action="store_false")
    ap.add_argument("--bias", type=float, default=0.06)
    o = ap.parse_args()

    verts, norms, tris, cols = shape(o.shape) if o.shape else load_obj(o.obj)
    verts = verts - (verts.max(0) + verts.min(0)) / 2
    verts = verts / np.linalg.norm(verts, axis=1).max()       # fits a unit sphere: any rotation stays in frame
    pre = np.eye(3)
    if o.pre != "none":
        ax, deg = o.pre.split(":")
        pre = rot(ax, math.radians(float(deg)))
    tilt = rot("x", math.radians(o.tilt))
    light = np.array([float(x) for x in o.light.split(",")])
    jobs, names = [], []
    for i in range(o.frames):
        m = tilt @ rot(o.axis, 2 * math.pi * i / o.frames) @ pre
        jobs.append((verts, norms, tris, cols, m, light, o)); names.append("rot_%03d.png" % i)
    for i in range(o.light_frames):
        a = 2 * math.pi * i / o.light_frames
        l = np.array([math.sin(a) * 0.8 + light[0] * 0, 0.45, math.cos(a) * 0.8 + 0.25])
        jobs.append((verts, norms, tris, cols, tilt @ pre, l, o)); names.append("light_%03d.png" % i)
    os.makedirs(o.out, exist_ok=True)
    with Pool() as pool:
        for name, img in zip(names, pool.imap(render, jobs, chunksize=1)):
            Image.fromarray(img).save(os.path.join(o.out, name))
    print("%d frames of %dx%d, %d triangles -> %s" % (len(jobs), o.size, o.size, len(tris), o.out))


if __name__ == "__main__":
    main()
