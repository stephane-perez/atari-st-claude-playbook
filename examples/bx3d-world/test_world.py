#!/usr/bin/env python3
"""test_world.py: plays the demo of BXWORLD in Hatari and checks how it ends.

    test_world.py BUILD_DIR [--machine ste|megaste] [--tos FILE] [--keys "30:r 20:rj ..."]
                            [--opt -DNOBLIT ...] [--name NAME] [--display :N]

Assembles world.s with -DSCRIPT -DDUMP: the program starts the demo without waiting for
a key, and when it ends writes DUMP.BIN (counters, hero, both bitmaps) on its GEMDOS
drive. Hatari runs in fast forward: emulated time, hence the counters, do not change.
Printed: pictures / VBLs, mean cycles per picture (idle loop turns subtracted), hero
position, coins; BUILD_DIR/NAME/win.png is the final window decoded from the dump.
With the built-in demo the hero must end where route.py said and with every coin.
--keys plays another script (steps:keys, keys among u d l r j 1 2 -).
Several tests can run at once with different --name and --display.
Emulator only: says nothing about a real STE."""
import argparse, os, re, struct, subprocess, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
VASM = os.environ.get("VASM") or os.path.join(ROOT, ".tools/vasm/vasmm68k_mot")
if not os.path.exists(VASM):
    VASM = "vasmm68k_mot"                 # from the PATH
BITS = dict(u=1, d=2, l=4, r=8, j=16, **{'1': 32, '2': 64, '-': 0})
TOS = dict(st="TOS104.IMG", ste="TOS162.IMG", megaste="TOS206.IMG")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("build")
    ap.add_argument("--machine", default="st", choices=sorted(TOS))
    ap.add_argument("--mem", default="1024", help="KB of RAM (default 1024)")
    ap.add_argument("--tos")
    ap.add_argument("--keys")
    ap.add_argument("--opt", action="append", default=[])
    ap.add_argument("--name", default="test")
    ap.add_argument("--display", default=":99")
    ap.add_argument("--time", type=float, default=0, help="seconds given to Hatari (default: from the script length)")
    o = ap.parse_args()
    build = os.path.abspath(o.build)
    out = os.path.join(build, o.name)
    os.makedirs(out, exist_ok=True)
    expect = None
    if o.keys:
        steps = 0
        with open(os.path.join(out, "demo.i"), "w") as f:
            f.write("script:\n")
            for e in o.keys.split():
                n, k = e.split(":"); steps += int(n)
                f.write("        dc.w    %d,%d\n" % (int(n), sum(BITS[c] for c in k)))
            f.write("        dc.w    0\n")
    else:
        r = subprocess.run([sys.executable, os.path.join(HERE, "route.py"), os.path.join(build, "WORLD.BIN"),
                            "-o", os.path.join(out, "demo.i")], capture_output=True, text=True, check=True)
        m = re.search(r"route: (\d+) steps.*hero (-?\d+) (-?\d+) (-?\d+) view (\d+) coins (\d+)", r.stderr)
        steps = int(m.group(1)); expect = tuple(int(x) for x in m.groups()[1:])
    prg = os.path.join(out, "BXT.PRG")
    subprocess.check_call([VASM, "-Ftos", "-tos-flags=1", "-no-opt", "-nosym",
                           "-quiet", "-DSCRIPT", "-DDUMP", *o.opt, "-I" + out, "-I" + build, "-o", prg,
                           os.path.join(HERE, "world.s")])
    secs = o.time or 12 + steps / 28            # fast forward runs well above real time
    subprocess.run([sys.executable, os.path.join(ROOT, "tools/hatari_run.py"), "--prg", prg, "--tos",
                    o.tos or os.path.join(ROOT, "tos", TOS[o.machine]), "--machine", o.machine, "--mem", o.mem,
                    "--out", out, "--display", o.display, "--hd-out", "--extra", "--fast-forward yes", str(secs)],
                   capture_output=True, text=True, check=True)
    dump = os.path.join(out, "hd", "DUMP.BIN")
    if not os.path.exists(dump):
        sys.exit("%s: no DUMP.BIN: the program did not reach its end in %.0f s" % (o.name, secs))
    d = open(dump, "rb").read()
    nf, nv, wx, wy, view, cur, idle, hx, hy, hz, hvy, got = struct.unpack_from(">2L4HL4lH", d)
    d = d[38:]
    w = open(os.path.join(build, "WORLD.BIN"), "rb").read()
    f = lambda n: (n & 7) * 255 // 7
    pal = np.array([(f((c >> 8) & 15), f((c >> 4) & 15), f(c & 15)) for c in struct.unpack_from(">16H", w, 24)], np.uint8)
    a = np.frombuffer(d[:64000], np.uint8).reshape(2, 200, 20, 4, 2)      # the two screens
    bit = np.unpackbits(a, axis=-1).reshape(2, 200, 20, 4, 16)
    idx = sum(bit[:, :, :, p, :].astype(int) << p for p in range(4)).reshape(2, 200, 320)
    Image.fromarray(pal[idx[cur]]).save(os.path.join(out, "win.png"))
    Image.fromarray(pal[idx[1 - cur]]).save(os.path.join(out, "other.png"))
    print("%s: %d pictures / %d VBLs, %d cycles per picture, window %d,%d, hero %d %d %d view %d coins %d"
          % (o.name, nf, nv, (nv * 160256 - idle * 60) / max(nf, 1), wx, wy, hx, hy, hz, view, got))
    if expect:
        if (hx, hy, hz, view, got) != expect:
            sys.exit("%s: FAILED, route.py expected hero %d %d %d view %d coins %d" % ((o.name,) + expect))
        print("%s: OK, ends where route.py planned, every coin found" % o.name)


if __name__ == "__main__":
    main()
