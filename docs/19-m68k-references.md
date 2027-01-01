# 19 — 68000 / ST programming references (indexed sources)

Outside documents worth opening during a project, with what each contains, where it agrees or
disagrees with this repository, and how to reach it from a cloud session. Nothing is copied
here: links and our own notes only. Access checked on 2026-12-16 from a cloud session (the
environment's allowlist; see `docs/01` for the network).

| Source | Use it for | Access from a session |
|---|---|---|
| Perihelion's 68000 tutorials | learning 68000 on the ST from zero; **appendices**: hardware registers, IKBD, cycle tables | Git clone works; site needs `nguillaumin.github.io` (added) |
| M68000 peephole optimisations | faster / shorter instruction sequences, multiply / divide by constants, with cycle counts | `gist.github.com` works |
| Alive 6 "Some minor hints and notes on STE coding" | STE pitfalls: hardware scroll, 4096 colours, blitter, DMA sound, LMC1992, joypads, cookies, Mega STE / TT / Falcon compatibility | `alive.atari.org` works |
| FX Robin, "4 bitplanes de l'Atari ST" | beginner explanation of interleaved bitplanes and the palette, in French, with a C program | `www.fxjavadevblog.fr` works |
| *The Atari Compendium* (S. Sanders, 1994) | every TOS call (GEMDOS, BIOS, XBIOS, AES, VDI, Line-A) with bindings, cookies, IKBD, memory map | PDF in the owner's private repository; **page index in `docs/21`** |
| Ray / .tSCc. "Programming the blitter" and its "docs" menu | blitter, unrolling, c2p, mapping, 3D, fixed point, YM sample replay | site not readable here; saved pages summarised in `docs/20` |

## Perihelion: "The Atari ST MC68000 Assembly Language Tutorials"

- Site: https://nguillaumin.github.io/perihelion-m68k-tutorials/index.html — source:
  `https://github.com/nguillaumin/perihelion-m68k-tutorials` (AsciiDoc + `src/`, last commit
  `ee7b7a7`, 2025-06-10). Written by perihelion of poSTmortem (2002–2003), converted by
  N. Guillaumin. No licence file in the repository: read it there, do not copy it here.
- Fetch in a session: `git clone --depth 1 https://github.com/nguillaumin/perihelion-m68k-tutorials`
  (the git proxy allows it even when `github.com` web pages are refused).
- `src/` holds the tutorials' sources with a Makefile for **vasm** and a `.st` image for Hatari:
  the same tool chain as this repository.

| Tutorial | Subject |
|---|---|
| 1–4 | theory, Devpac, number bases and traps (GEMDOS/BIOS/XBIOS calls), addressing modes |
| 5 | screen memory, branching |
| 6 | executable structure, loading files, Degas `.PI1` pictures |
| 7–8 | scrollers; 8-pixel-per-VBL scroll with double buffering |
| 9 | Timer B rasters, borders, interrupts |
| 10 | masks (AND/OR) |
| 11 | sprites (masking, shifting) |
| 12 | joystick and mouse through the IKBD |
| 13 | YM2149 sound chip basics |
| 14 | playing `.ym` music files |
| 15 | palette fades |

**Appendices** (`appendixes/` in the repository) are the most useful day to day:
`hardware-register-listing.txt` (1476 lines), `ikbd.txt`, `m68k-execution-times.txt`,
`m68k-instruction-set.txt`, `pixel-timings.txt` (8 MHz, 50 Hz: 512 cycles = 128 NOPs per
scanline).

## M68000 peephole optimisations (flamewing)

- https://gist.github.com/flamewing/ad17bf22875be36ad4ae26f159a94f8b — a table "don't use /
  use instead / time saved / space saved / notes" for: general cases, address register
  tricks, rotates, logical and arithmetic shifts, **multiplication by constants** (high word
  needed or not) and **division by constants**. Times are in 68000 notation
  `cycles(reads/writes)`. Written for the Mega Drive 68000 (same CPU, same timings as the ST).
- Many entries carry "**wrong flags**", "needs a free register" or a value range: read the
  notes before using one.
- Relation to this repository:
  - vasm already applies some of these by default (`move.l #x,Dn` → `moveq`, `add` → `addq`,
    `jsr` → `bsr`…). For an **identical rebuild** of an existing binary, none may be applied:
    `-no-opt` (rule 6).
  - In **cycle-counted code** (fullscreen, syncscroll, rasters: `docs/14`) an "optimisation"
    changes the timing: recount the NOPs.
  - Rule 7: measure before and after.

## Alive 6: "Some minor hints and notes on STE coding" (The Paranoid)

- https://alive.atari.org/alive6/ste.php (index) and `ste1.php` … `ste11.php` (chapters).
  Same author as the BLiTTER FAQ (`docs/16`), earlier text, Q&A format "this does not work →
  why".

| Chapter | Points to keep (the article's statements) |
|---|---|
| 1 Hardware scroll | screen base `$FF8201/03/0D`: **write the low byte last** (writing high/mid clears it); `$FF8205/07/09` counter is writable on STE (immediate effect); line offset `$FF820F` in words, multiple of 4 in low resolution, and with a pixel offset ≠ 0 the extra word read must not be skipped; STE glitch when `$FF8265` goes from >0 to 0 in the VBL: Atari advises setting video registers from an HBL after the VBL; Falcon base multiple of 4, TT multiple of 8 |
| 2 4096 colours | STE colour nibble bit order is 0-3-2-1 (values 1-8-4-2): a black-to-white fade is `$000, $888, $111, $999…` |
| 3 Blitter | see `docs/16` for the fuller FAQ; small blocks (≤ 32 × 16, 1–2 planes) are faster with the CPU; on Falcon the 68030 copies 4–5 × faster |
| 4 DMA sound | address registers in the same order as the screen base (low byte last); signed samples; stereo word = left high byte, right low byte; start/end latched, taken at the next loop; **wait one VBL after starting DMA sound before touching Shifter registers**; Timer A can count sample ends; no 6 kHz on Falcon |
| 5 LMC1992 / Microwire | write the mask `$FF8924` before data `$FF8922`; 11-bit packets starting with `10`; done when `$FF8922` reads back what was written; save and restore both at exit; no LMC on Falcon |
| 6 Extended ports | `$FF9200/9202` joysticks/joypads, paddles `$FF9210–16`, light pen `$FF9220/22`; supervisor only; **STE and Falcon only (not Mega STE, not TT)**: agrees with pitfall 7 |
| 8 TOS | cookie jar at `$5A0` from TOS 1.06; standard cookies `_CPU _FPU _FRB _MCH _SND _SWI _VDO`; list of common others |
| 9 Other machines | compatibility chart ST / Mega ST / STE / Mega STE / TT / Falcon; Mega STE `$FF8E21` (bit 0 = 16 MHz, bit 1 = cache), write it only after checking `_MCH`; Falcon as an STE: caches off, CPU and blitter at 8 MHz |

Errors and disagreements found while indexing (do not copy blindly):

- Ch. 3 gives the blitter restart loop on **`$FFFF8A3B`**: the busy bit is in `$FFFF8A3C`
  (as in `docs/16`). It also writes ENDMASK 2/3 as `$FFFF82AA/82AC` (should be `8A2A/8A2C`).
- Ch. 3 says NFSR cannot help a one-word shifted copy; the 2012 FAQ (`docs/16`) explains
  NFSR as the normal tool for shifted copies. Prefer the FAQ, test on hardware.
- Ch. 8 says the Mega STE is "bit 5" of the `_MCH` low word; ch. 9 and this repository use
  `_MCH = $00010010` (bit 4). Compare the whole value (pitfall 7).

## FX Robin, "4 bitplanes de l'Atari ST"

- https://www.fxjavadevblog.fr/atari-st-4-bitplanes/ (French, 2021, licence CC BY-SA, reviewed
  by Vincent Rivière): screen memory in 320 × 200, palette at `$FF8240` (ST 3 bits, STE 4 bits
  in the 0-8-1-9… order), blocks of 4 words = 16 pixels, and a C program (m68k-atari-mint GCC +
  libcmini) that sets pixels and the palette.
- Good to explain the layout to a newcomer; the C build matches `scripts/get-cross-mint.sh`.

## Ray / .tSCc. "Programming the blitter" and other docs

- http://s390174849.online.de/ray.tscc.de/blitter.htm, with a "docs" menu of other technical
  documents.
- **Not readable from a cloud session**: the host is on the allowlist, but the site is served
  over plain HTTP only, and the session proxy carries HTTPS only (its HTTPS answers with a TLS
  error).
- The owner saved the pages (2026-12): kept in the private companion repository
  (`documentation/ray-tscc-site.zip`) and **summarised in `docs/20`**. Missing from that save:
  "blitter gouraud", "blitter fading" (Falcon) and the source-code downloads.
