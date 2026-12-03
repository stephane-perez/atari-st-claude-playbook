# The Decade Demo (The Inner Circle, 1990-91) - read in December 2026

Path: `ggnkua/Atari_ST_Sources` -> `ASM/Inner Cirle/Decade Demo/` (public domain per the owner; **cite the authors**:
Martin Griffiths "Griff", Matrixx (ST Squad), The Phantom (Electronic Images), Russel Payne, The Fingerbobs...).
Reading only; no routine was run.

| File | Authors / date | What it is | Reuse value for Demomaker |
|---|---|---|---|
| `flexscr5.s` (1 737 l.) | Griff, Jan 1990 | **Flexi scroller**: text warped along arbitrary 2D paths (circle, 43-degree circle, double sine, figure of eight, straight, small sine) + parallax tile background, vertical distorted scroller, VU meter, HBL palette change, bottom border opening. | **High**: a new "text on a curve" capability (see below). |
| `bitben16.s` (547 l.) | Griff, 2 Apr 1991 | 32x32 1-plane **bit bender** ("max 60 % CPU") | Already our `Scroll flexi` (principle). Useful to compare speed. |
| `gigadist.s` (1 845 l.) + `gigadist.inc/wave*.s` | Matrixx, ST Squad 1990 | 3-plane font scrolling **up** the screen, repeated 10 times across, with horizontal distortion; 11 wave tables | Medium-high: a "distorter" scroller with ready waves. |
| `helix.s` (1 136 l.), `griffhel.s` | Matrixx / Griff | **Helix scroller** (twisting ribbon text) | Medium: visual new effect; needs reading for memory/CPU. |
| `parascr4.s` (1 374 l.) | Griff 1990 | **Parallax scroll** (HBL-split layers) | Medium (needs HBL; our kernel has rasters/layers). |
| `intro12.s` (1 548 l.), `intro.scn/wobbler.s` | Griff / Electronic Images | intro screen: rotating **starfield** + big 4-plane sprite + logo wobble | Medium (sprite/wobble). |
| `insig.s` (1 694 l.) | The Fingerbobs | "Insignificant" demo screen | Low (read). |
| `dots/` (50 files) | The Phantom (Electronic Images), Russel Payne | **3D depth-cued dot objects**: `3d_mani2.s` (objects morphing, "angle lookups only 3 times per frame"), `rotate_x.s`, `graph3d.s`, `perspec`; **`dotplot.s` / `plotpont.s`: 16 plot routines of 16 bytes (one per colour), table-driven `xoff`/`yoffs`**; `smallun*.s`, `mr_shrin.s`, `centreit.s`: expander / shrinker (zoom) of dot images | **High** for our dot effects: the plot is the bottleneck (below). |
| `bitsnbob.s/*` | Griff | DMA disk write/load, Pack-Ice 2.1 depacker source, reset screen | Low (we have the playbook's `unice.py`, Pack-Ice use is covered in docs/03). |
| `loader.scn`, `reset.scn`, `willie.scn`, `pipeworx`, `russ`, `gfa/` | various | loader / screens / GFA tools | Low. |

## flexscr5.s in detail (how it works, as read)

1. **Tables, rebuilt only when the wave changes** (`wave0..wave5`, called by `newwave` when the text contains `w<n>`): for each of
   320 columns x 15 font lines it computes where the pixel goes on screen: a **6-byte entry = mask word (1 bit) + screen
   address (long)** (`MOVE D3,(A0)+ / MOVE.L A4,(A0)+`). Two table sets (`table` and `table + 6*320*15`) are used alternately
   with the logical/physical screens: 2 x 28 800 = **57 600 bytes**. The maths uses the sine table `trig` (`MULS` by the radius, `LSL.L #2`, `SWAP`).
2. **Per frame** (`vbl_lp`): a 15-line x 16-pixel strip of the text is scrolled in a small bit buffer (`scr_buf`, `LSR`/`ADD` chain),
   then the **address buffer** (`scbuffer`, 640 x 16 bytes ring) is shifted with `MOVEM` and each 8-pixel group stores the
   address of one of **256 generated routines** `c0..c255` (macro `t`, one per bit pattern of 8 columns).
3. **Draw** (`do_flexscrl`, 600 groups): `JMP (A3)` into `cN`, which for each set bit does `MOVE (A0)+,D2 / MOVE.L (A0)+,A1 / OR D2,(A1)`
   (bits that are 0 only skip 6 bytes of table with `LEA`). Cost is proportional to the number of **set pixels** (about 4 per group
   on average = a few thousand pixels per frame, ~35 cycles each = roughly 20 000-40 000 cycles for a 15-line text), plus clearing the previous frame.
4. Memory (from the BSS): about 57.6 KB tables + 10 KB ring + 2 KB scr_buf + routines `c0..c255` (about 7 KB of code) + the VU/logo data;
   the screens (42 240 bytes each) hold the 17 lines of text rows offset (`log_base1 = log_base + 17*160`).
5. In the Decade Demo it also uses `HBL` timer B for palette changes and opens the bottom border (`bot_bord`, `$FF820A`).

**Fit with Demomaker.** Our `FX_FLEXI` is a per-column vertical offset (bit bender). `flexscr5` adds **any 2D path** (text on a circle,
a figure of eight, etc.) because the warp is a precomputed table. It would be a new effect `Scroll courbe` using the
existing 62 KB "work zone after the back buffer" (one per part with `Scroll fonte` / `Scroll flexi` / `Tore`): the tables (57.6 KB) fit exactly,
the generated routines need ~7 KB in the module (MAXMOD is not binding for modules with resources). What must be adapted: the
hard-coded font (`fontbuf`), the paths (`wave0..5` use `trig` and a few constants -> parameters), the HBL/VBL/music code removed.
The table rebuild takes several frames (do it at init or spread it). **Not implemented** (waiting for the owner's go: it is the largest
of the proposals; estimate 1 day of integration and measurement).

## The dot plot (relevant to what the torus measurements showed)

Measured in Demomaker (Hatari): after switching the torus to Terdiman's log/exp rotation, **about half of the remaining time is the
dot plot** (`gfx.inc: plot`, 2 calls per point, ~300 cycles each: bounds tests, `MULU #160`, shift, mask). `dotplot.s` /
`3d_mani2.s` do it with **precomputed tables `xoff` (word offset + mask, 320 x 4 bytes) and `yoffs` (200 words)** and a `JSR` into one of 16
colour routines (`AND.W D1,(A0)+ / OR.W D0,(A0)+ ...`, 16 bytes each, rts): no multiply, no shift. Expected saving of the order of 100-150 cycles per plot
(not measured). It would speed up the Torus, Courbe, Etoiles... Candidate for the next integration step; needs the owner's go because it changes a
shared primitive.
