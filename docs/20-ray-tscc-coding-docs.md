# 20 — Ray / .tSCc. coding docs: effects, c2p, mapping, 3D, sound

Summary, in this repository's words, of the "docs" of **ray / .tSCc.**'s "16/32 bit atari page"
(2002–2005, mirror `http://s390174849.online.de/ray.tscc.de/`). The site is plain HTTP and cannot
be read from a cloud session (`docs/19`); the owner saved its pages, kept unmodified in the
private companion repository as `documentation/ray-tscc-site.zip` (no licence: not copied here).
Credit Ray when reusing an idea, as he asks.

**State.** Read only: no snippet was assembled or run here. Cycle counts and claims are Ray's.
Before relying on one, measure it (rule 7) in Hatari at 8 MHz and on the real machine (rule 2).

| Page | Main use | Machines |
|---|---|---|
| Programming the blitter | register set-up in one `(a0)+` sequence, shared-mode restart loop | Mega ST, STE, Mega STE (Falcon: CPU faster) |
| Unrolling loops | `rept`, generated code, jumping into an unrolled loop, cache-sized loops | all; 68030 rules differ |
| c2p part I / II | chunky → planar with `movep.l` and tables, line doubling, delta conversion, nibble buffers | ST / STE |
| Avoiding c2p | preshifted "double-bit" textures written straight with `movep.l` | ST / STE |
| High colour interlacing | more colours / transparency by alternating two screens, with a pixel pattern | ST and up |
| Fast affine / arbitrary mapping | prestepping, 1-, 2- and 5-instruction mappers, tiled mapper for any texture size | ST to Falcon |
| Edge buffering, portal rendering, frustum clipping | 3D pipeline: shared edges, convex sectors and portals, radix sort, cheap culling and 2D clipping | all |
| 8 bpp colour mixing | 64 KB blend table, luminance-sorted palette tricks | TT 256 colours, Falcon 8 bpp |
| Fixed point | 8.8 / 16.16 arithmetic, rounding, `swap`, `addx` split | all |
| Sample replay via the YM2149 | 8-bit samples through the YM volume registers on Timer A | ST, STE; **not Falcon** |

Pages listed in the site's menu but **not in the saved archive**: "blitter gouraud" (`gouraud.htm`)
and "blitter fading" (`blitfade.htm`), both Falcon. The source downloads are on **one page,
`code.htm`** (base `http://s390174849.online.de/ray.tscc.de/`, files under `files/`), reached from
every page's menu and from the fixed-point and blitter articles; the YM article links
`files/da_table.zip` directly. See "Sources" at the end of this page for what was received.

## Programming the blitter

- Same registers as `docs/16`; Ray adds: the blitter **cannot see TT-RAM** (buffers in ST-RAM);
  about 40 KB can be copied per VBL on an 8 MHz Mega ST (one screen is 32 KB); use absolute
  short addressing (`$FFFF8Axx.w`) for single registers and an `(a0)+` sequence starting at
  `$FFFF8A20` to load the whole set (X/Y increments as one long, address, three ENDMASKs, …,
  HOP/OP as one word, then the control byte last with `bset #7`).
- Halftone line number: incremented or decremented after each row according to the sign of the
  destination Y increment, wrapping every 16.
- HOG mode: because of the 680x0 prefetch, the instruction after the start is not guaranteed to
  run only after the blit; test the busy bit.
- Shared mode with the restart loop (`bset #7` / `nop` / `bne`) keeps interrupts alive; Ray used
  it for an interlace TSR on the Mega ST.
- **Disagreement to check**: Ray writes that X count is "words per row **+ 1**", and his example
  uses X count 5 with a destination Y increment that only adds up if 4 X increments happen per
  row. The 2012 FAQ (`docs/16`) and Alive (`docs/19`) say X count = words per row, the Y
  increment replacing the X increment after the last word. Verify in Hatari (and on hardware)
  before copying Ray's numbers.

## Unrolling loops

- On the cacheless 68000 (ST, STE, Mega ST) remove `dbra` with `rept`; when the code is large,
  **generate** it at start-up into a BSS buffer (copy a template N times, end with `rts`, call it).
- Patch constant offsets straight into the generated instructions (e.g. `move.b off(a1),(a2)+`
  instead of fetching the offset from a table): one memory access less per pixel.
- Variable counts: unroll for the maximum and **jump into** the unrolled block backwards by
  `count × block length` (shifts and adds instead of `muls`; keep block lengths powers of 2 when
  possible, or use a jump table).
- Cached machines are the opposite: on the 68030 (TT, Falcon) keep loops **under 256 bytes** so
  they stay in the instruction cache, partially unroll (e.g. 32 copies + `dbra`), keep code in
  fast RAM and screens in ST-RAM; on the 030 `(an,rn.l)` is faster than `(an,rn.w)`. The Mega
  STE has a 16 KB cache (Ray never coded it: size loops to fit is his guess).
- Claim: a 160 × 100 rotozoomer in about 3 VBLs on a plain ST with these tricks and "avoiding c2p".

## Chunky to planar (c2p), parts I and II

- Low resolution is 4 interleaved bitplanes: 4 words = 16 pixels; `movep.l d0,off(a2)` writes the
  4 bytes of a long to `off`, `off+2`, `off+4`, `off+6`, i.e. one byte in each plane = 8 pixels,
  or **4 double-width pixels**. Use `off+1` for the second byte of each plane word.
- Part I: a 256 KB table (16⁴ longs) maps 4 chunky pixels to the planar long; the fetch builds the
  index from two byte pairs (pixels 2 and 3 end up swapped: the table is built accordingly);
  lines are doubled by copying the converted row.
- Part II optimisations, in order:
  1. **pre-shift** chunky values (stored ×4) to drop the `lsl` (each extra shift bit costs
     2 cycles on the 68000);
  2. line doubling: blitter if present, or a raster on every second line re-pointing the video
     counter (STE, Mega STE, TT; not with Timer B already in use, not on VGA), or `movem.l` blocks
     (fast but delays interrupts: rasters may shake);
  3. two 16 KB tables of 2-pixel entries (one pre-shifted) instead of one 256 KB table:
     faster **and** much less memory;
  4. tables at a fixed low address (overwriting the system area, **demo only**) to use a cheaper
     addressing mode;
  5. **delta conversion**: two chunky buffers, `cmpm.l` the new one against the last displayed
     one and skip unchanged groups — pays only when most of the screen is static;
  6. **nibble buffer** (4 bits per pixel): faster fetch and clear, the 256 KB table again, fetch
     with `movem.w`.

## Avoiding c2p

For effects drawn row by row (tunnel, offset distortions): store the texture 4 times,
pre-encoded as the "double bits" of one pixel in each byte of a `movep.l` long and pre-shifted by
0, 2, 4, 6 bits; OR four lookups together and `movep.l` the result: no conversion pass at all.
Costs memory; awkward for triangle mappers (alignment), impossible for column-wise renderers
(Ray's Wolfenstein 3D port keeps a c2p).

## High colour interlacing

- Alternate two screens every VBL to mix two images (more colours, transparency). Switch to
  60 Hz (`$FFFF820A` bit 1 = 0; does not work on the TT) for 30 Hz per image instead of 25.
- The effect must run in one VBL. To cut the flicker, mix the two images in a **pixel pattern**
  (checkerboard) rather than whole frames; only half the pixels are drawn each VBL, which also
  gives a free blur. Examples cited: DHS "Two in One", "UCM 16 intro".

## Texture mapping (affine, arbitrary size)

- Constant gradient (linear triangles, rotozoomer): the texture offset sequence is the same for
  every row: interpolate the longest row once, **buffer the offsets** ("prestepping") and reuse
  them; store the texture twice in a row because the index can run past its end.
- Mappers by machine: **1 instruction** per pixel on the 68000 (offsets patched into unrolled code,
  mapped right to left); **2 instructions** (`move.w (a0)+,d0` / `move.b (a1,d0.l),(a2)+`) or
  delta offsets with `adda` on cached machines; a **5-instruction tiled mapper** keeps u and v as
  fixed-point fields of one register (left-justified) so any texture size tiles by overflow.

## 3D pipeline: edge buffering, portals, sorting and clipping

- **Edge buffering**: faces share edges; interpolate each edge once per frame and keep its
  screen/texture coordinates in a buffer, feeding the mapper edge numbers instead of vertices.
- **Portal rendering** for indoor scenes: convex sectors linked by portal walls, rendered front to
  back recursively; no global sort needed inside a convex sector; simpler than BSP trees.
- **Sorting**: radix sort on face depth (average z of the vertices), O(n), faster than quicksort
  from a few hundred faces down.
- **Culling during the sort**: drop back faces and faces whose three vertices are all outside
  the z range [ZMIN, ZMAX] in the same pass that buckets them by depth.
- **Near/far clipping, "quick and dirty"**: clamp each vertex's z to [ZMIN, ZMAX] before the
  perspective divide (keep the unclamped z for sorting): looks acceptable, costs nothing.
- **Screen-edge clipping**: Cohen–Sutherland outcodes per vertex (right, left, bottom, top);
  reject a triangle when all three share an outside bit; clip the rest in screen space, which an
  edge buffer in the scan converter makes easy. Notes from Ray's 2001 engine ("beams").

## Colour mixing in 8 bits per pixel (TT, Falcon)

- Common 256-colour palette for all layers, and a **64 KB table** `mix[a][b]` holding the nearest
  palette colour to each mixed result (add, subtract, average, max…): one table lookup per pixel;
  a fade folded into the table gives motion blur.
- Without a table: sort the palette by luminance (0.299 R + 0.587 G + 0.114 B) and use byte
  arithmetic on the indices: saturated add (`add.b` + `scs` + `or.b`), "brighter of two"
  (`cmp`/`bls`), average (`add.b` + `roxr.b #1`); process four pixels per long.
- (The page's C pseudo-code for averaging has typos: mixed channel names.)

## Fixed point

- n.m format = value × 2^m stored as an integer; truncate with `asr`/`lsr` by m, round by adding
  the X flag after the shift; multiply then shift right by m, shift the dividend left by m before
  dividing (signed `muls`/`divs`).
- 16.16 truncates with a 4-cycle `swap`, cheaper than `lsr.w #8` on the 68000 (shift time grows
  with the count there, not from the 68020 on). 2.14 for sine/cosine tables.
- Keep integer and fraction in two registers and add with `addx` so the fraction carry goes into
  the integer part: no rounding needed in interpolation loops.

## Sample replay through the YM2149

- Timer A interrupt at (or near) the sample rate writes one table entry per sample to the YM
  volume registers (the 3 channels together emulate an 8-bit DAC); Timer A leaves Timer B free for
  rasters. Keep the rate around **15 kHz at most** (CPU cost grows with the rate); mono only.
- **Unsigned** 8-bit samples (STE DMA sound wants signed ones); pre-shifting samples by 3 bits saves
  instructions at twice the memory. Ray's player keeps the sample pointer in USP (free in
  supervisor mode).
- Does **not** work on the Falcon (no YM shadow registers); use DMA there. Based on AN Cool's TCB
  Tracker documentation (which also covers 4-channel mixing).

## Sources (Ray's downloads)

The owner saved `code.htm` and part of its archives (2026-12); they are in the private companion
repository, `documentation/ray-tscc-code/` (no licence: not copied here). What each one is, from
`code.htm` and a reading of the files (nothing assembled or run here):

| Archive (`files/…`) | Received | Content |
|---|---|---|
| `math68k.zip` | yes | `mth68000.s`, fixed-point math library v1.4 for Devpac (2002–2005): macros on data registers `fint`, `fabs`, `fmul`, `fdiv` (same addressing modes as `muls.w`/`divs.w`), `fsin`, `fcos`, `ftan`, `fatan`, `fetox` (2^x), `fsqrt`, mostly Padé approximations; `dcfix` / `fequ` macros declare constants in scientific notation (e.g. π as 8.8). The stsys 1.0 archive (`docs/14`) carries a slightly different copy of the same file. |
| `math68k_madmac.zip` | not kept | same library for the Madmac assembler: no use with vasm |
| `singen.zip` | yes | `singen32.s`: 32 bytes of 68000 code building a 1024-entry 16.16 sine table by a parabolic approximation (good enough for simple screens and size-limited intros); `singen28.s`: 28 bytes, the author says its table is buggy |
| `pt_replay.zip` | yes | Lance's 50 kHz Protracker replay "converted to the STE by Lance, bugfixes and optimisations by ray//.tSCc." (2003–2005, v1.1): `pt3play.s` (switch `MACHINE` = STE or TT; on TT it allocates with `Mxalloc`; jump tables for pattern and effect commands; Microwire / LMC1992 volume tricks through `$FF8924`/`$FF8922`, mask first), `replay.s` (Lance's example calling it from a 50 Hz **Timer A** interrupt), `nomore.mod` (module by Tinker / Lineout). STE and TT only (no LMC1992 on the Falcon); about 30 % of the CPU on an STE according to Ray. |
| `da_table.zip` | yes | `da_table.s`: the YM volume table Ray recommends for the sample replay above (YM register pokes per 8-bit value) |
| `lz77_v13.zip` | yes | LZ77 / LZSS packer v1.3 (2004–2005, final): `lz77.c` (PC tool, `lz77 p in out` / `lz77 x in out`), `lz77.ttp` (Atari), depackers `lz77_000.s` / `lz77_030.s` (`d_lz77`, a0 = packed data, a1 = destination; about 35 lines). Format: original length (long), then groups of one flag byte + 8 items, each a literal byte or a 2-byte reference (12-bit offset, 4-bit length − 2) into a 4 KB window. The 68000 depacker is the **same routine** as stsys's `sys/lz77_000.s` (label and syntax differences only) and the one AGT wraps for C (`3rdparty/m68k/lz77.s`, `docs/10`). |
| `lz78_v10.zip` | yes | LZ78 packer v1.0 (March 2006): better ratio than LZ77, slower depacking; depackers `lz78_000.s` / `lz78_030.s` (`d_lz78`, about 160 bytes, size-optimised, needs a `decodeStack` buffer), packed data on an even address on a 68000; `lz78.c` written for Pure C / GNU C. |
| `tgaview.zip` | yes | 24-bit TGA viewer (2002, Devpac source + `.ttp` + two sample pictures): see "TGA viewer" below |
| `bgouraud.zip` | no (set aside) | Falcon blitter gouraud / transparent gouraud triangles, CPU vs blitter switch |

**TGA viewer** (`tgaview.s` + `inc/tga.s`, `inc/c2p.s`, `inc/atari.s`; read only, not assembled):

- Shows an uncompressed 24-bit TGA up to 320 × 480 in **12-bit colour on any ST, STE, Mega ST(E)
  or TT** (not the Falcon: not adapted, colours come out inverted in its ST mode).
- Technique: **RGB time interlacing**. The loader converts each row three times (red, green and
  blue bytes, each reduced to 4 bits) with a slow, table-free 16-pixel c2p into three 4-plane
  screens; each screen has a 16-entry palette that is a pure ramp of its own channel. The VBL
  handler cycles screen + palette R → G → B, and the program forces **60 Hz** (`$FFFF820A`
  bit 1 = 0), so each full colour image comes back at 20 Hz: strong flicker, and each channel is
  only lit one frame in three (dim picture).
- **9-bit or 12-bit DAC detection**: set bit 3 of colour 0 (`$FFFF8240`) with `bset.b`, wait one
  HBL, test it with `bclr.b`; on a 9-bit ST the viewer then switches to ramps "optimised for a 9-bit
  DAC". **It answers 12-bit on a real STF** (4 runs out of 4, TOS 1.00) and in Hatari: the missing
  palette bits read back noise, and the byte write also changes the low byte. See `docs/05`; use
  the cookies.
- Vertical scrolling with the cursor keys: the screen base moves by 8 lines (8 × 160 = 1280 bytes,
  a multiple of 256, the only steps an ST shifter allows; finer on STE would need `$FFFF820D`).
- Memory: three 320 × 480 screens = 230 400 bytes + 256 for alignment (`Malloc`), works on 512 KB;
  PRG header asks for TT-RAM / fastload. The register save / restore is "sloppy" by the author's
  own words (palette, resolution, screen base, sync, VBL vector, keyclick only).
- Compare with the "High colour interlacing" article above, which mixes **two** images in a
  pixel pattern to cut the flicker; here three full channel images alternate.

**LZ77 / LZ78 verified (2026-12-16)**, host and CPU emulation only (rule 2: not on a machine):

- `lz77.c` builds with GCC as is; `lz78.c` needs three changes on a 64-bit Linux host: drop
  `#include <ext.h>`, provide `filelength()` (from `fstat`), and make the two bit buffers
  `uint32_t` (declared `unsigned long`, they assume 32 bits: with 64-bit `long` the packer's output
  is wrong and the PC depacker crashes).
- Round trip with the PC tools on an 11 KB text and 32 KB of random bytes: identical. Text: LZ77
  11 260 → 6 908 bytes, LZ78 → 6 655; random data grows (LZ77 +12 %, LZ78 +42 %).
- The four depackers (`lz77_000`, `lz77_030`, `lz78_000`, `lz78_030`), assembled with vasm
  (`-Fbin`, `section` lines removed) and run in Unicorn (68000 / 68030 models) on the PC-packed
  files, give back the original bytes exactly. Instruction counts for the 11 KB text: LZ77 ≈ 45 600,
  LZ78 ≈ 271 000 (about 6 × more, as Ray says: better ratio, slower).

**Three Lance-derived Protracker players are now known** — they are not the same code:

| Player | Where | What it is |
|---|---|---|
| `pt_src50.s` | stsys 1.0 (`/opt/stsys10/sys/`, `docs/14`) | Lance's original 50 kHz replay ("Paula emulator v3", about 30 % CPU), about 2 000 lines |
| `pt3play.s` | Ray's `pt_replay.zip` (private repository) | the same Lance code reworked by Ray (TT fix, jump tables, 030 addressing): about 1 100 of ~2 000 lines differ from stsys's copy after removing comments and spacing |
| `hackl13.s` | Demomaker (`atari-dck2/engine/lance/`) | **"Hacking Lance" v13 by Paulo Simoes (2013)**, a later rewrite based on Lance's replay: 12.5 / 25 / 50 kHz, code generated at init into a 150–300 KB pool, driven from the VBL (no Timer A), about 8 200 lines |

So Demomaker's player is not Ray's: Ray's version needs Timer A in its example and plays at 50 kHz
only, which is why Demomaker keeps Hacking Lance (VBL-driven, frequency choice).

## Related pages here

- `docs/16` (blitter FAQ), `docs/14` (cycle-exact templates), `docs/18` (public sources, other
  c2p / replay code), `docs/19` (other references), `docs/05` (hardware), `docs/06` (pitfalls).
