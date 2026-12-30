#!/usr/bin/env python3
"""route.py: writes the demo of BXWORLD (demo.i): the keys of a route that collects every coin.

    route.py WORLD.BIN -o demo.i

It applies the game rules of world.s (same integer arithmetic) to the height map of
WORLD.BIN, walks from point to point like a player (jumps when a step blocks the way) and
records the keys. It fails if a coin is missed. It is a planning aid, not a proof: the
route is then played by the real program (the demo), which must end with every coin and,
with the debug dump, at the position printed here.

The route is ROUTE below: ("go", x, z) walks to a point, ("hop", x, z) also jumps over
gaps (from rock to rock), ("turn", n) turns the camera n quarter... 4 views (45 degrees)."""
import struct, sys, math
import numpy as np
ROUTE = [("go", 0.0, 4.6), ("turn", 1), ("go", 3.6, 6.4), ("go", 4.9, 1.0), ("hop", 6.1, -0.3), ("turn", 1),
         ("go", 2.5, -5.5), ("go", 0.6, -1.6), ("go", -1.6, -0.6), ("go", -3.2, -1.8), ("hop", -1.2, -2.9),
         ("turn", 1), ("go", -4.5, -0.3), ("go", -6.5, 0.5), ("turn", 5)]

W = open(sys.argv[1], 'rb').read()
offs = struct.unpack_from('>13L', W, 56)
sincos = np.frombuffer(W, '>i2', 64, offs[0]).reshape(32, 2).astype(int)
hm = np.frombuffer(W, np.uint8, 65536, offs[4])
nc = struct.unpack_from('>H', W, offs[12])[0]
coins = [struct.unpack_from('>2h', W, offs[12] + 2 + 4 * i) for i in range(nc)]
SPEED, GRAV, JUMPV, STEPUP = 3932, 524, 9809, 26214
STICK = {28: 'ul', 0: 'u', 4: 'ur', 24: 'l', 8: 'r', 20: 'dl', 16: 'd', 12: 'dr'}   # stick direction -> keys

def ground(x, z):
    ix = (((x >> 8) * 3) >> 6) + 128; iz = (((z >> 8) * 3) >> 6) + 128
    b = hm[((iz & 255) << 8) | (ix & 255)]
    return None if b == 255 else (int(b) << 11) - 32768

class G:
    def __init__(s):
        sx, sz = struct.unpack_from('>2h', W, 20)
        s.x, s.z = sx << 8, sz << 8; s.y = ground(s.x, s.z); s.vy = 0; s.on = True
        s.cy = [ground(x << 8, z << 8) + 9830 for x, z in coins]; s.got = [False] * nc; s.t = 0; s.keys = []
        s.view = 0; s.cool = 0
    def tryit(s, dx, dz):
        g = ground(s.x + 5 * dx, s.z + 5 * dz)
        if g is None: return 'wall'
        if g - s.y > STEPUP: return 'step'
        s.x += dx; s.z += dz; return None
    def step(s, stick, jump, cam=0):
        s.keys.append((STICK[stick] if stick is not None else '') + ('j' if jump else '') + {0: '', -1: '1', 1: '2'}[cam] or '-'); s.t += 1
        if s.cool: s.cool -= 1
        elif cam: s.view = (s.view + cam) & 31; s.cool = 3
        blocked = None
        if stick is not None:
            h = (s.view + 16 - stick) & 31
            dx = (int(sincos[h, 0]) * SPEED * 4) >> 16; dz = (int(sincos[h, 1]) * SPEED * 4) >> 16
            blocked = s.tryit(dx, dz)
            if blocked:
                if s.tryit(dx, 0): s.tryit(0, dz)
        g = ground(s.x, s.z)
        if g is None: g = s.y
        if s.on:
            if jump: s.vy = JUMPV; s.on = False
            elif s.y - g > 6000: s.on = False
            else: s.y = g
        else:
            s.vy -= GRAV; y = s.y + s.vy
            if y <= g: y = g; s.vy = 0; s.on = True
            s.y = y
        for i, (cx, cz) in enumerate(coins):
            if not s.got[i] and abs((cx << 8) - s.x) <= 36000 and abs((cz << 8) - s.z) <= 36000 and -45000 <= s.cy[i] - s.y <= 65536:
                s.got[i] = True
        return blocked
    def goto(s, tx, tz, r=0.25, limit=900, hop=False):
        """walk towards a point (world units); jump when a step blocks the way, or (hop) at an edge"""
        best, since = 1e9, 0
        for _ in range(limit):
            ex, ez = tx * 65536 - s.x, tz * 65536 - s.z
            d = math.hypot(ex, ez) / 65536
            if d < r and s.on: return True
            if d < best - 0.02: best, since = d, 0
            else: since += 1
            if since > 120: break
            a = math.atan2(ex, ez)                       # heading: 0 = +z, quarter turn = +x
            h = round(a / (2 * math.pi) * 8) % 8 * 4
            stick = (s.view + 16 - h) & 31               # the view is a multiple of 4: one of the 8 directions
            jump = False
            if s.on and hop:
                dx = (int(sincos[h, 0]) * SPEED * 4) >> 16; dz = (int(sincos[h, 1]) * SPEED * 4) >> 16
                g = ground(s.x + 6 * dx, s.z + 6 * dz)
                jump = g is None or s.y - g > 20000
            b = s.step(stick, jump)
            if b == 'step' and s.on: s.step(stick, True)
        print('STUCK going to %.1f,%.1f at %.2f,%.2f y %.2f' % (tx, tz, s.x / 65536, s.z / 65536, s.y / 65536), file=sys.stderr)
        return False
    def turn(s, n):
        target = (s.view + 4 * n) & 31
        while s.view != target: s.step(None, False, 1 if n > 0 else -1)
        for _ in range(10): s.step(None, False)          # a short rest
    def script(s):
        out, i = [], 0
        while i < len(s.keys):
            j = i
            while j < len(s.keys) and s.keys[j] == s.keys[i]: j += 1
            out.append('%d:%s' % (j - i, s.keys[i])); i = j
        return ' '.join(out)



BITS = dict(u=1, d=2, l=4, r=8, j=16, **{'1': 32, '2': 64, '-': 0})


def main():
    g = G()
    for a in ROUTE:
        if a[0] == "turn": g.turn(a[1]); ok = True
        else: ok = g.goto(a[1], a[2], hop=a[0] == "hop")
        print('%-22s %s  at %.2f,%.2f y %.2f  step %d  coins %s' % (a, 'ok' if ok else 'FAILED', g.x / 65536, g.z / 65536, g.y / 65536,
              g.t, ''.join('X' if c else '.' for c in g.got)), file=sys.stderr)
    print('route: %d steps (%.1f s), hero %d %d %d view %d coins %d' % (g.t, g.t / 50, g.x, g.y, g.z, g.view, sum(g.got)), file=sys.stderr)
    if not all(g.got):
        sys.exit("route.py: the route misses a coin")
    text = "; written by route.py: game steps, keys\nscript:\n"
    for e in g.script().split():
        n, k = e.split(':'); text += "        dc.w    %d,%d\n" % (int(n), sum(BITS[c] for c in k))
    text += "        dc.w    0\n"
    if len(sys.argv) > 3 and sys.argv[2] == "-o": open(sys.argv[3], "w").write(text)
    else: print(g.script())


if __name__ == '__main__':
    main()
