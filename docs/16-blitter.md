# 16 — The BLiTTER: registers, rules and effect techniques

Summary, in this repository's words, of **"The Atari ST(E) BLiTTER in brief"** by The Paranoid
of Paradox (2012), whose full text is in `third_party/blitter-faq/BLIT_FAQ.TXT` (sections are
quoted below as "FAQ c.3.e" etc.). The FAQ in turn relies on Atari's BLiTTER programming manual
(1987, revised 1990) and its sample code, reproduced in the FAQ's appendix.

**State.** Nothing in this page was re-measured by this repository: timings, emulator
behaviour and tricks are the FAQ's statements (2012). Before relying on one for an effect,
test it in Hatari **and** on a real STE (rule 2). Hardware notes already verified in this
repository's projects are in `docs/05` ("Blitter").

## Which machines have one

| Machine | BLiTTER | Notes |
|---|---|---|
| 520/1040 ST, STF, STFM | no | |
| Mega ST | only some (late models, or fitted by a dealer) | |
| STE, Mega STE | **always** (inside the COMBEL chip) | Mega STE: needs more idle cycles before taking the bus, start delayed by about one `nop`; matters for cycle-exact effects |
| TT | never | |
| Falcon030 | always | bit 2 of `$FFFF8007` selects 8 MHz (0) or 16 MHz (1) for it; the 68030 is often as fast or faster |
| Medusa, Hades, Milan | no | |

Detection at run time (FAQ e): XBIOS 64 (`Blitmode`) with mode -1 returns bit 1 = BLiTTER
present. It does not exist on TOS 1.00: read the TOS version word first (word at address 2
in supervisor mode, `$0100` = TOS 1.00 → assume no BLiTTER). The MPP viewer uses another
method (docs/13): read `$FFFF8A2A` under a bus-error trap.

## Registers (`$FFFF8A00`, word access, even addresses only)

| Address | Register | Notes |
|---|---|---|
| `8A00`–`8A1E` | halftone pattern, 16 words | a 16 × 16 pattern; with smudge, a 16-entry lookup table |
| `8A20` / `8A22` | source X / Y increment | bytes added after each word / after each line (signed, even) |
| `8A24` | source address | updated by the BLiTTER |
| `8A28` / `8A2A` / `8A2C` | ENDMASK 1 / 2 / 3 | bits written in the first / middle / last word of each line (1 = write) |
| `8A2E` / `8A30` | destination X / Y increment | as for the source |
| `8A32` | destination address | updated by the BLiTTER |
| `8A36` | X count | words per line, unsigned; latched and restored after each line |
| `8A38` | Y count | lines; counts down to 0: **write it before every start** |
| `8A3A` (byte) | HOP | 0 = all ones, 1 = halftone only, 2 = source only, 3 = source AND halftone |
| `8A3B` (byte) | OP | logical operation (below) |
| `8A3C` (byte) | bit 7 BUSY (write 1 = start, read = running), bit 6 HOG, bit 5 SMUDGE, bits 3–0 first halftone line | |
| `8A3D` (byte) | bit 7 FXSR, bit 6 NFSR, bits 3–0 SKEW | |

OP (result written to the destination, S = source after HOP, D = destination):
0 = 0, 1 = S AND D, 2 = S AND NOT D, **3 = S** (copy), 4 = NOT S AND D, 5 = D (no-op),
6 = S XOR D, 7 = S OR D, 8 = NOT S AND NOT D, 9 = NOT (S XOR D), 10 = NOT D,
11 = S OR NOT D, 12 = NOT S, 13 = NOT S OR D, 14 = NOT S OR NOT D, 15 = 1.

Rules from FAQ b:

- **Initialise every register yourself**: their state when your program starts is unknown.
- Between two jobs with the same set-up, only Y count (and the start bit) need rewriting:
  addresses advance by themselves, X count is restored after each line.
- **Cost per word** depends on HOP and OP: 4 cycles when the result needs neither source nor
  destination reads (OP 0, 3, 12, 15 with HOP 0/1; OP 0, 15 with HOP 2/3), 8 cycles for a
  plain copy (HOP 2, OP 3) or a read-modify-write without source, 12 cycles when both source
  and destination are read (e.g. HOP 2, OP 7). The FAQ's full 4 × 16 table is in section b.
  ENDMASKs other than `$FFFF` are "rumoured" to cost extra (not verified by the author).

## Shifts: SKEW, NFSR, FXSR, ENDMASKs (FAQ c.3.c–3.i)

- Internally the BLiTTER keeps two 16-bit words; SKEW (0–15) selects which 16 bits of that
  32-bit window are written, which *looks* like a right shift with the shifted-out bits carried
  into the next word for free.
- **NFSR** (no final source read): with SKEW ≠ 0 the last word of a line has to be *written*
  without reading a new source word. Then X count = width in words **+ 1**, and the source is
  advanced one word less than the destination per line: adjust the **source Y increment**.
- **FXSR** (force extra source read): reads one word before the line starts, giving a left
  shift of `16 − SKEW`. The source then advances one word more than the destination: adjust the
  Y increments again. FXSR and NFSR together are common (they balance reads and writes).
- The internal buffer is **never cleared**: with SKEW, NFSR or FXSR, stale bits appear at the
  edges unless ENDMASK 1 and 3 hide them.
- Sprite of a width that is a multiple of 16, at x: destination += (x / 16) × 8 (low
  resolution, 4 planes) + y × bytes per line; SKEW = x AND 15. If SKEW = 0, copy as is. If not:
  ENDMASK 1 = `$FFFF` shifted right by SKEW with zeros (`lsr`, never `asr`), ENDMASK 3 = its
  complement, ENDMASK 2 = `$FFFF`, NFSR set, X count + 1, Y increments corrected, and **one
  pass per bitplane** (shifting all planes at once would mix them).
- Any width: the cases multiply (even a 2-pixel block can need both ENDMASKs and NFSR when
  shifted by 15). The FAQ's last appendix gives two ready tables (`bl_shifttab` for more than
  16 pixels, `bl_shifttabs` for up to 16) indexed by shift and width, giving ENDMASK 1, ENDMASK 3,
  SKEW/NFSR/FXSR and an overflow count.

## Masking sprites (FAQ c.3.g)

- Classic mask: AND the background with the inverted silhouette, then OR the sprite.
- The BLiTTER can build the mask itself (transparent colour 0): OR together `NOT` of every plane
  into one buffer (OP 13 per plane), then AND that buffer into each screen plane.
- Free mask: draw the sprite with colours 8–15 only; plane 3 is then the silhouette. Use it with
  OP 4 (NOT S AND D) on the three lower planes.
- Small sprites: put one line's mask in the ENDMASKs, X increment 2 over all planes of that line,
  negative Y increment to come back; one job per line.

## Bus sharing: HOG and BLiT mode (FAQ c.3.j–3.k)

- **HOG** (bit 6 = 1): keeps the bus until the job ends. Fastest; the CPU is stopped, interrupts
  wait (the Shifter and DMA sound still get their slots).
- **BLiT / shared** (bit 6 = 0): 64 bus cycles for the BLiTTER, then 64 for the CPU, plus up to
  7 cycles to take the bus back each time. Interrupts are served within about 64 cycles, but a
  handler longer than that is interrupted again.
- Atari's restart loop: after starting, repeatedly set bit 7 again (e.g. `tas` on `$FFFF8A3C`,
  one useful instruction, branch while busy). The BLiTTER takes the bus again at once instead
  of waiting out the CPU slot: about 90 % of HOG speed, interrupts still served.
- An instruction placed right after the start that needs no bus access (register `divs`,
  `mulu`) runs **in parallel** with the BLiTTER.
- **Pausing**: the FAQ says Atari's documented pause (clear bit 7 in an interrupt handler, restore
  it at the end) "does not work at all"; its advice is HOG mode in small chunks. This repository's
  own project notes (`docs/05`, `docs/06`) instead *use* that pause in a raster handler and only
  warn that bit 7 then reads 0. **The two sources disagree**: if an effect depends on pausing,
  test it on real STE hardware and keep whichever behaviour the machine shows.

Other sources on the same chip: Alive 6 (`docs/19`, with register typos) and Ray / .tSCc.
(`docs/20`: no TT-RAM access, ~40 KB per VBL on an 8 MHz Mega ST, and a claim that X count is
"words + 1" that disagrees with this FAQ: verify before use).

## Effect techniques (FAQ c.1–c.9)

| Technique | How | Notes |
|---|---|---|
| Saturated increment / decrement of a word-per-pixel chunky buffer | halftone = table "value ± 1, clamped", **SMUDGE** (the word read selects the halftone line by its bits 3–0), SKEW to bring the value down to 0–15, HOP 1, OP 3 | smudge works on every read, not once per line; byte buffers: two passes with ENDMASK `$00FF` then `$FF00` (and SKEW 10) |
| "Adding" blobs for a c2p effect | draw 4 blobs with SKEW 0, 3, 6, 9 into separate 3-bit fields of each word (OP 3 then OP 7), let a 64 KB c2p table do the saturated sum | the BLiTTER cannot add; the table does |
| Fast 16-colour chunky copy / remap | SMUDGE + halftone holding the 16 target values, HOP 1, OP 3: 4 cycles per word | beats `movem` only when the data is transformed on the way |
| BLiTTER c2p | per plane, halftone = `$0000`/`$FFFF` per colour bit; SKEW picks the chunky pixel, ENDMASKs pick its 2 destination bits; 8 runs per plane | about 16 cycles per pixel for 4 planes: not faster than a CPU c2p, but no big table, nibble buffers, any even x alignment, dithering via the halftone |
| max2p / m2px | the BLiTTER fills spare bit fields of chunky words, or the 8-bit displacement bytes of generated c2p instructions (ENDMASK `$00FC`) | background pixels or alpha for free |
| Code modified by the BLiTTER | destination = an unrolled routine; X/Y increments skip the parts not to change; ENDMASKs touch only operand bits | for code too big to patch with the CPU |
| Code generated by the BLiTTER | up to 16 instruction words in the halftone, SMUDGE picks one per table entry | limited, but handy for line breaks in big generated blocks |
| Fixed-point "zoom" | source graphics stored with each pixel repeated, so an increment of 2 bytes moves a fraction of a pixel | costs memory, coarse precision |
| Falcon true colour | reduce to 4 bits per component, SMUDGE + halftone decrement table, one run per component with its ENDMASK and SKEW (12 cycles for R, G and B) | the 4 spare bits can hold alpha |
| Sound | spread samples (different source/destination increments) or refill a looping DMA sound buffer | idea only in the FAQ |

The FAQ's "Demo Resource List" names the Paradox demos that use each technique.

## Common mistakes (FAQ d)

1. Reading the result too early in shared mode: wait for the end (restart loop, or HOG).
2. Interrupt timing drifts in shared mode: the BLiTTER takes the bus back every 64 cycles.
3. Crash after a while: Y count not rewritten before a start.
4. Byte-wise chunky data at an odd address: the BLiTTER only takes even addresses.
5. Sprites wrong at some x only: NFSR / FXSR, then the Y increments.
6. Garbage at the sprite edges: stale internal buffer not hidden by ENDMASK 1 / 3.
7. Smudge uses only a few halftone lines: the value read must land in bits 3–0 (SKEW).

## Emulators (FAQ e, 2012)

Hatari: all features, timing accurate "at least at 8 MHz" (the FAQ's statement). STEem: no
smudge, limited halftone. SainT: no FXSR/NFSR, halftone broken. GEM-level emulators: no BLiTTER.
Hatari is still more permissive than the hardware for bus timing (rule 2): test raster or
sync-locked BLiTTER code on a real STE.

## In this repository

- `docs/05` "Blitter" and `docs/06`: bus sharing with raster interrupts (verified in a project).
- `docs/10` (AGT): blitter sprite and playfield routines for the STE.
- `docs/13` (MPP): mode 2 drives the palette changes with the blitter (needs one).
- `docs/05`: check a blitter rewrite of a CPU routine byte for byte (build option running both).
