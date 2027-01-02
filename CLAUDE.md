# CLAUDE.md — Programming and reverse engineering for the Atari ST with Claude

Working memo for Claude (claude.ai, Claude Code) and for any human taking over this kind of
project: **writing 68000 code, disassembling Atari ST/STE/Mega STE/Falcon binaries, modifying
programs, testing in an emulator, then on real hardware.**

This file is short and normative. Details are in `docs/` (index at the bottom).
Everything written here was met in real work; the pitfalls are not theoretical.

## Mandatory rules

1. **No claim without the bytes or the trace that back it.** A hypothesis is labelled as such.
   A result is "verified" only if a tool confirmed it (byte-by-byte comparison, run in Hatari,
   test on a real machine).
2. **State clearly what is verified in the emulator only.** Hatari is more permissive than the
   real machine (ports, PSG registers, caches). Never write "it works on STE" when only Hatari
   has seen it.
3. **Say frankly when you do not know, or when the cause of a bug is unknown.** "I don't see
   the cause, here is what has been ruled out" beats an invented explanation.
4. **Never conclude "unavailable / impossible" after a single attempt.** Real case: Hatari
   declared "not installable" because `apt-get update` had not been run (docs/09).
5. **Nothing copyrighted in the repository**: no TOS ROM, no game, no commercial program, no
   disassembly of one, no excerpt of original bytes. See `docs/08`.
6. **Reassemble identically before modifying.** A reconstructed source is only touched once it
   gives back the original binary byte for byte (`-no-opt`). Modifications then sit behind
   assembly options (`ifd`), the "no option" build staying identical.
7. **Measure before optimising**, with the real TOS and at the real frequency (50 Hz). A US
   EmuTOS runs at 60 Hz and skews every frame-rate measurement (docs/04).
8. **Number delivered executables** (0.0.1, 0.0.2, …) and show the number on screen or in the
   name, to keep track between trials on a real machine.
9. **Test with the real assembler and the real emulator**, not only with a home-made test
   bench. A simulator written by Claude (CPU, coprocessor…) is for finding bugs before a
   hardware trial, never for guaranteeing the result.
10. **Do not name new projects in `docs/07`.** Case studies added from now on describe the
    game or program by its genre and technique only (e.g. "Platform game"), never by its
    title or the project's name. Existing entries are kept as they are.

## Setup (≈ 5 minutes)

A conversation's workspace is **temporary**: tools, ROMs, games and working files disappear
when it is recycled. At every new session:

```sh
sh scripts/setup-dev.sh [vasm.tar.gz]   # apt-get update + Hatari, Xvfb, xdotool, mtools, Python (Capstone, Unicorn), vasm
cp /path/to/your/ROMs/*.img tos/        # TOS ROMs supplied by the user (never in git)
sh scripts/smoke-test.sh                # proves the chain: vasm -> Hatari -> TOS 1.04/1.62/2.06/4.04
```

- If the workspace network is restricted (allowlist: package repositories, GitHub),
  `get-vasm.sh` falls back to `third_party/vasm/vasm.tar.gz` (vasm 2.0f, unmodified, its own
  non-commercial licence); a newer `vasm.tar.gz` can still be attached and passed as argument.
- Expected ROMs: **1.04 → STF**, **1.62 → STE**, **2.06 → Mega STE**, **4.04 → Falcon**;
  **1.00 → 520 ST** for the 512 KB tests.
- The owner's cloud environment installs everything at start-up from a private companion
  repository (ROMs, cross-mint `.deb`, AGT, stsys, hard-disk images; docs/01). If
  `tos/TOS104.IMG` is missing, run its `install.sh` before anything else.
- No ROM available: EmuTOS 1.3 in Hatari (`docs/04`), never the US image for timing, and
  report "verified with EmuTOS".
- `make` builds the example, `make check` verifies reproducibility.

## Toolbox

| Need | Tool | Detail |
|---|---|---|
| Assemble | `vasmm68k_mot` | `-Ftos -tos-flags=1 -no-opt -nosym` (docs/02) |
| Inspect a PRG | `tools/prg_info.py` | header, relocations, packer signatures |
| Disassemble / emulate the CPU | Capstone, Unicorn | `tools/emu_snippets.py` (tested templates) |
| Recursive disassembly | `tools/m68k_recdis.py` | flow-following study listing, labels file, `--pointer-scan` (docs/03) |
| Identical source | `tools/m68k_mksrc.py` | raw image -> vasm source, checked byte for byte with `--check` (docs/03) |
| PRG -> identical source, cycle listing | `scripts/get-rg-tools.sh`: `rg-dis`, then `rg-asm --dialect devpac --no-opt-size` | 13/13 programs identical (docs/23) |
| Identify / unpack / compare packers, 68000 depacker sources | `rg-pack` | 120 families; ST1 or RG-SPEED rather than Pack-Ice for new code (docs/23) |
| Test without a screen | `tools/hatari_run.py` | Xvfb + xdotool, screenshots, keys, `--shortcut warmreset@SEC` (docs/04) |
| Long or repeated runs | fifo `--cmd-fifo`: `hatari-option --fast-forward yes`; saved state `hatari-path memsave F` + `hatari-shortcut savemem`, restore with `--memstate F` | emulated time is unchanged, so measurements stay valid (docs/04) |
| Hatari debugger entered from the code | `DEBUGHERE` macro = XBIOS `Dbmsg` 11 / msg 5, Hatari option `--bios-intercept yes` | docs/04 (verified; credit Gunstick/ULM) |
| Simulate joysticks | `tools/hatari-joysticks.cfg` | all 6 joysticks on the keyboard, `--down`/`--up` (docs/04) |
| Floppy image | `tools/mkst.py` | dependency-free FAT12 720/820 KB, reproducible |
| GEMDOS calls, memory | `--extra "--trace gemdos"` | `Pexec`/`Mshrink`/`Malloc` in `<out>/hatari.log` (docs/04, docs/05) |
| Texts for the Atari | `tools/txt2st.py` | UTF-8 → ST character set, CR LF, 78 columns |
| IFF pictures | `tools/packiff.py` | ByteRun1 repacking (memory saving) |
| PI1 pictures | `tools/pi1png.py` | PI1 <-> indexed PNG, exact round trip |
| Music (YM) | `tools/ym_emu.py`, `sndh_wrap.py`, `sndh_record.py` | run a player in Unicorn, wrap it as SNDH, record it in Hatari + check (docs/03, docs/04) |
| Pasti floppy image (.STX) | `tools/stx.py` | tracks, protection marks (CRC, timing), flat sector image |
| C/C++ cross compiler (AGT) | `scripts/get-cross-mint.sh` | m68k-atari-mint GCC 4.6.4 built from GitHub or kept `.deb`; `tools/mint-ar` for AGT (docs/10) |
| Pack-Ice 2.3x / 2.40 (`Ice!`/`ICE!`) | `tools/unice.py` | depack one file or `--scan` a dump/image; `unice_fuzz.py` to verify (docs/03) |
| Pack / unpack a PRG | `upx` (`upx-ucl`) | `atari/tos` format; only with the user's agreement (docs/03) |
| Stream a sample from an ACSI disk without blocking | `examples/acsi-stream/` | non blocking ACSI DMA reads, automatic `Fread` fallback (docs/11) |
| Hatari ACSI hard-disk image + bench | `tools/mkacsi.py`, `tools/acsi_bench.py` | MBR + FAT16 1 KB clusters; counters through the control socket (docs/11) |
| Files on SD card / DOS partition | `mtools` | `mcopy -bspm`, `MTOOLS_SKIP_CHECK=1` |

## Typical workflows

- **Demo that must run on every Atari / restore the machine cleanly**: `docs/17-every-atari.md` before writing the
  init and exit code; `docs/18` to find a routine in the public collections.
- **Any TOS call, cookie, system variable or IKBD command**: look it up in the Atari Compendium through the page
  index `docs/21` (PDF in the private repository, `pdftotext -f N -l N`); cross-check its register bits.
- **Demo or game effect** (c2p, texture mapping, 3D, blending, blitter sprites, sample replay on the YM):
  read `docs/20` (Ray / .tSCc. techniques) and `docs/16` (blitter) before writing it, then measure
  (rule 7); `docs/19` lists the other references (Perihelion appendices: registers, IKBD, cycles).
- **Any run longer than ~20 s, or repeated** (init that takes a long time, WAV recording, bug hunt): do not wait in
  real time. Use fast forward (`--fast-forward yes`, AltGr + X) and a **saved state** taken once
  at the interesting moment, then start every trial from it (docs/04 "Saved machine state").
  `hatari-debug <cmd>` through the fifo prints registers / memory while running (PC, `r`, `m`).
- **Write a program**: `.s` source → vasm → Hatari (STF 512 KB first, the most constraining) →
  STE/Mega STE/Falcon → real machine (docs/04, docs/05).
- **Understand a binary**: `prg_info` → unpacking → recursive disassembly → identical
  reassemblable source → shift test → naming → modifications (docs/03).
- **Patch**: prefer rebuilding from an identical source over writing byte patches. If a byte
  patch is unavoidable: check the MD5 and the original bytes before writing. For a large
  compiled program: code appended to the TEXT + enlarged BSS (docs/03, section 10b).
- **512 KB**: every version that makes a program bigger is re-tested on a 520 ST (TOS 1.00 and
  1.04), started from AUTO, with `--trace gemdos` (docs/05).
- **Deliver**: a zip containing the folder ready to copy to the Atari + a `README.TXT`/`TO_TEST.TXT`
  in **plain ASCII without accents** (readable on the Atari) saying exactly what to check.

## Pitfalls to know before starting (the 15 costliest)

1. `apt-get update` before installing anything.
2. vasm optimises by default: without `-no-opt` the binary no longer resembles the original.
3. US EmuTOS = 60 Hz; real French TOS = 50 Hz.
4. Hatari refuses TOS 1.62 in ST mode; TOS 2.06 is accepted in ST mode.
5. A file named "TOS104.IMG" may be a RAM-loaded TOS (256-byte relocator), not a ROM.
6. TOS 2.06 uses more RAM than 1.04: any code assuming a fixed address may break.
7. Reading `$FF9202` (extended joystick ports) on STF or Mega STE: bus error. Compare the
   whole `_MCH` value (Mega STE = `$00010010`). On a real STE, read `$FF9200` before `$FF9202`.
8. A ROM read as a randomness source at `$FC0000` causes a bus error on STE (TOS at `$E00000`).
9. TOS 1.04 leaves the supervisor stack in the bss and GEMDOS writes below the user stack: EmuTOS does not show it.
10. A 16-bit value at an odd address crashes a 68000: `even` after any variable-length text.
11. AZERTY keyboard: compare key codes, not characters.
12. Received "floppy images" are sometimes just packed PRGs: always open the header.
13. An MFP handler runs at mask 6: a slow keyboard (ACIA) handler delays raster interrupts;
    lower the mask to 5 at its start (AEI mode), and measure with `HBL`/`LineCycles`.
14. Hatari fifo key events are scancodes (Esc = `0x01`) and bypass the joystick emulation.
15. Restoring a Hatari saved state clears the breakpoints: set them afterwards.

Full catalogue: `docs/06-pitfalls.md`.

## Documentation index

| File | Content |
|---|---|
| `docs/01-environment.md` | Install and reproduce the environment, network, files to supply |
| `docs/02-vasm-assembler.md` | vasm options, syntax, `-no-opt`, Devpac mode, pitfalls |
| `docs/03-reverse-engineering.md` | Complete method: unpacking → identical source → modification |
| `docs/04-testing-hatari.md` | Headless test bench, measurements, debugger, real machine |
| `docs/05-hardware-and-tos.md` | Machines, TOS versions, memory, cookies, specifics |
| `docs/06-pitfalls.md` | Catalogue of pitfalls met |
| `docs/07-case-studies.md` | Projects carried out and lessons from each |
| `docs/08-law-and-publication.md` | What to publish, what not to publish |
| `docs/09-working-with-claude.md` | Way of collaborating, sessions, resuming, request templates |
| `docs/10-agt-library.md` | AGT (Atari Game Tools, STE game framework): toolchain, build, API, assets — not in the repo |
| `docs/11-acsi-streaming.md` | Non blocking ACSI DMA reads, music streamed from disk, Hatari ACSI bench; what is verified on hardware |
| `docs/12-hd-loaders.md` | Floppy games from hard disk: gamex, HAGA, HAG2 internals, porting a DFC game, driver compatibility, WHDLoad-like design |
| `docs/13-mpp-multipalette.md` | MPP multi-palette / overscan pictures (zerkman/mpp): modes, limits per machine, format — not in the repo |
| `docs/14-stsys-demosystem.md` | ST Synclock Demosystem 1.0 (Evil / DHS): parts, sequencer, music players, fullscreen/syncscroll templates — not in the repo, no licence |
| `docs/15-disk-structures.md` | Atari disk structures: AHDI root sector, GEM/BGM/XGM/ICD, boot sector, FAT, directory entries; MBR/GPT, VFAT long names, FAT32/XHDI ids; testing disk tools in Hatari; Lattice→GCC pitfalls |
| `docs/16-blitter.md` | BLiTTER: machines, registers, HOP/OP, cycle costs, SKEW/NFSR/FXSR/ENDMASKs, sprites and masks, HOG vs shared mode, smudge/c2p/code-generation tricks; full 2012 FAQ in `third_party/blitter-faq/` |
| `docs/17-every-atari.md` | Making an ST demo run on every Atari (Leonard's rules: cookie `_MCH`, video, caches, 8 MHz Mega STE, Timer A music, Falcon/CT60), full save / restore of the system (INITHARD, CORE.S) |
| `docs/18-public-source-collections.md` | Public source collections (DNT Crew, Mcoder, Pierre Terdiman, NoExtra framework): where to find a save/restore, an STF ProTracker replay, scrollers, sprites, packers, FDC code; per-file catalogues in `docs/18-catalog/` |
| `docs/19-m68k-references.md` | Indexed outside references: Perihelion 68000 tutorials (+ register/IKBD/cycle appendices), 68000 peephole optimisations, Alive STE coding notes, ST bitplanes explained; access from a session, errors found |
| `docs/20-ray-tscc-coding-docs.md` | Ray / .tSCc. docs summarised: blitter set-up, loop unrolling and generated code, c2p (movep, tables, delta, nibble), avoiding c2p, interlacing, texture mappers, 3D pipeline (edges, portals, radix sort, clipping), 8 bpp blending, fixed point, YM sample replay |
| `docs/21-atari-compendium.md` | The Atari Compendium (TOS reference, 842 pages): PDF page of every GEMDOS/BIOS/XBIOS/AES/VDI/Line-A call, of each subject and of the memory map; errors found — book not in the repo |
| `docs/22-hacking-lance-player.md` | Project noted for later: a GUI module player for STE based on Hacking Lance 13 (where the sources are, interface, memory, CPU, faults corrected, steps) |
| `docs/23-rg-tools.md` | Reservoir Gods' rg-dis / rg-asm / rg-pack: byte-identical round trip, options that matter, packers compared and measured in Hatari |
