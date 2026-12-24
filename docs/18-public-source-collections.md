# 17 — Public Atari ST source collections (what is in them, what to reuse)

Four public collections were read in December 2026 for the Demomaker project. The owner states that
they are free or public domain and reusable "as is" in the hacker spirit; this file only **describes**
them (paths, techniques, what each is good for). The code is **not** copied into this repository
(rule 5 of `CLAUDE.md` still applies to commercial work); a project that reuses a routine keeps the
author's name in the file header. Clone commands:

```sh
git clone --depth 1 --filter=blob:none --sparse https://github.com/ggnkua/Atari_ST_Sources.git
(cd Atari_ST_Sources && git sparse-checkout set "ASM/DNT Crew" "ASM/Mcoder")      # about 120 MB
git clone --depth 1 https://github.com/Pierre-Terdiman/Atari_ST.git                # about 145 MB
git clone --depth 1 https://github.com/NoExtra-Team/framework.git                 # 3 MB
```
(`raw.githubusercontent.com` and `git` over HTTPS work from the cloud sandbox; other sites do not.)
Per-file catalogues (title line, size, techniques detected by keyword search) are in
`docs/18-catalog/` (about 1 700 source files, 1.4 million lines): `dnt.md`, `mcoder_demos.md`,
`terd_blood.md`, `terd_cog.md`, `terd_japtro.md`, `terd_rising.md`, `noextra.md`. The tags are a keyword
heuristic, not a verified reading; open the file before relying on one.

## Where to look for what

| Need | Best source (path) | Notes |
|---|---|---|
| Hardware save / restore, ACIA / IKBD, exceptions, resolution change in sync, shifter reset | `ggnkua ... ASM/DNT Crew/INITHARD.S` (+ `HARD_SYS.S` register equates) | `docs/17`, section 6. The most complete one. |
| Shorter save / restore + STF/STE detection + Alt CPU meter + blitter restart macro | `NoExtra-Team/framework CORE.S` (section "Save/Restore System Routines") | options `SEEMYVBL`, `CLEAN_TIMERS`, `STF_INITS` (Leonard's multi-boot), `ERROR_SYS` (Mickael Pointier's error colours), `TEST_STE`. Also `examples/` (LZ7 depacker, Spectrum 512 viewer, STE blitter + bottom border, timer rasters + 8x8 1-plane scroller) and `READ_ME.TXT` (English). |
| Compatibility with every Atari | Leonard's article (backup supplied by the owner), `GO2STE.S` (Falcon STE-bus mode: `$FF8007 = $45`) | `docs/17` |
| ProTracker replay for a plain STF (digi through the YM, 25 / 22 / 19 / 16 / 12 / 9.5 / 6.4 kHz) | `Mcoder/10-19-2007/SNDTRK/PRO12.S` (2 800 lines; "Replay Protracker 1.1B version ST 1.7-1.8", Amiga optimisation by Mcoder, ST optimisation by Terence, 1992-93) | See "STF soundtrack players" below. |
| Mad Max replayer (COSO + digi formats, 3 kHz-class) | `Mcoder/unreleased/MADMAX/DISK/REPLAY/OPTR124.S`, `OPTR125.S`, `MADMAX/NEWMUS2/OPTR123.S`; `INITSTE.S`, `DIG.S`, `KILLDIG.S` | header says "don't spread this source" (public in this mirror; check the author's wish). Not ProTracker. |
| NoiseTracker-style replay with a tiny API | `Terdiman CODE/C_O_G/VARIOUS5/EXAMPLE.S` + `PLAYER.BIN`, `MEGABAL.MUS` | `init(d0 = 0 YM2149 / 1 "ST replay", d1 = Timer D data)`, `+4` VBL, `+8` stop, `+12` change mode; "used registers: d7/a5/a6" (clobbered). Same family as Ninja III (see `atari-dck2/docs/format-dmo.md`). |
| Scrolltext, pre-shifted graphics, left-border-per-line sync | `Mcoder/12-05-2007/TB1/SCROLL/SCROLL.S`; `Mcoder/demos/BIGSPR/BIGSPR14.S`, `FULLSCR/NEW15.S`, `CUBE/CUBE7.S`; `Mcoder/demos/*/TEXT.S` ("scrolltext preprocessor") | 16 pre-shifted copies of the logo, 24-line font copied in 4 byte-wide steps, `rept` unrolled copies. |
| Line drawing | `Mcoder/demos/LINE/DRAW*.S` (fast line routines, optional drawing into a memory bitplane), `Mcoder/demos/FINAL/DRAW17.S` | compare with SegmentedLine (`atari-dck2/engine/segline`). |
| 3D engines, rotation, projection | `Mcoder/3D/` (108 files, 248 000 lines: CLAUDE, OBJETS, JC ...), `Mcoder/demos/FINAL/CALC.S` (projection matrix), Terdiman `C_O_G/*/CALC_3D.S`, `BLOOD/3D_STUFF` | read in detail: see `docs/18-catalog/3d-engines.md` (what is useful, what is not). |
| Dot objects, table-driven point plotting, expander/shrinker | `ggnkua ... ASM/Inner Cirle/Decade Demo/dots/` (`dotplot.s`, `3d_mani2.s`, `smallun*.s`) | `docs/18-catalog/decade-demo.md`. |
| Flexi scroller on arbitrary paths, GigaDist, helix, parallax scroll | `ggnkua ... ASM/Inner Cirle/Decade Demo/` (`flexscr5.s`, `gigadist.s`, `helix.s`, `parascr4.s`) | `docs/18-catalog/decade-demo.md`. |
| Fullscreen without interrupts (276 lines), horizontal 4-plane span, parallax distorter, fast Hatari loop | `github.com/Gunstick/{minifull,checkmate,paradist,autohatari}` (GPL, cite Gunstick/ULM) | `docs/18-catalog/gunstick.md`. |
| Sprites (generated code, 16-pixel columns, restore-free) | Terdiman `C_O_G/SPRITES0..2` (`SPR.S`, `SPR_BLYZ.S`, `NEWTEK.S` = "last sprite routines in generated code") | candidate for a sprite effect. |
| Rasters, "distorters" | Terdiman `C_O_G/RASTERS` (`DIST1-4.S`), `RISING/FALL` (tunnel `TUNNELF5.S`), `Mcoder/10-20-2007/NEOCHROM.TXT` (rasters documentation) | |
| Full-screen / overscan | `Mcoder/demos/FULLSCR`, `Mcoder/12-05-2007/TB2/DISK1/MAIN/MAIN3/4.S`, Terdiman `C_O_G/JOURNEY` (`FULLHARD.S` = variable-length fullscreen + hardware scroller), `noextra/examples` | |
| Non-blocking floppy loader, STE 4-bit fades, blitter effects (plasma, shade bobs, XOR fill), YM oscilloscope, zoomer, blitter MOD replay (BLITSnd) | `github.com/jhubrt/demOS` (Metal Ages / Cybernetics, MIT) | `docs/18-catalog/demos.md`. |
| Packers / depackers | `Mcoder/10-19-2007/PACKERS` (Atomik, Automation, Fire, Ice, Gollum, Pompey, Jek, Bytekill, Minipak + 7 `SOURCES*` folders), `Mcoder/M_PACKER.1_9`, `Mcoder/demos/FULLSCR/PACK14.S`, `LINE/..` ; `noextra/examples/example.LZ7` | candidates to pack the parts of a trackloader demo. |
| Floppy controller (WD1772) trackloading | `DNT Crew/PROGRAM.FDC` (`DNT5_FDC.S`, `WD_1772.S`, `EXEMPLE.S`) | to replace XBIOS `Floprd` (speed, compatibility). Remember Leonard's wait rule (`docs/17`, section 5). |
| Step-by-step explanations for a beginner (timers, borders one at a time, scrollers, sprites, YM music, samples, fades) | `ggnkua ... ASM/Various/James Ingram/Tutorial/` (1994, public domain, credit asked) | section "James Ingram's tutorial" below: texts to read, not code to reuse as is. |
| Boot sectors | `DNT Crew/BOOTSECT`, `BOOT_CDE` (`3D_BOOT`, `DRAWBOOT`, `FULLBOOT`, `HARDBOOT`, `BOOT_V36.S`) | tiny effects in a boot sector. |
| Blitter | `DNT Crew/BLITTER/BLITTER.S`, `BLITZ_24`, `MONOEMUL` (mono emulator using the blitter) | Mega ST / STE only. |
| Falcon / DSP | `DNT Crew/FALC_SCR`, `FS.22`, `DNT_PLAY.27` (module player), `SNDTRACK.DSP` | Falcon only. |

## STF soundtrack players: what was found

1. **`PRO12.S` (Mcoder / Terence): ProTracker 1.1B on a plain ST.** Not a DMA player: the mixing of the
   four voices is computed **in the main loop** (`precalc_digit`, then `mt_music` for the tracker
   logic) into a buffer of YM volume values (tables of 8 or 10 bits, "GRIFF" or normal volume table),
   and a **Timer A interrupt** (`soundchip`, vector `$134`) plays the buffer on the YM at 6.4-25 kHz.
   Words played per VBL at 25 / 22 / 19 / 16 / 12 / 9 / 6 kHz: 518 / 440 / 385 / 316 / 257 / 193 / 129.
   It loads at `$8000` with a sound buffer at `$1000`, clears its own BSS (it crashed when the BSS was
   dirty), supports 15- and 31-instrument modules, and has an equaliser. It needs Timer A, so it
   **conflicts** with any effect that uses Timer A (Demomaker's overscan parts do), and its CPU cost
   is large (the interrupt at 12-25 kHz). Whether it can be wrapped as a Demomaker player is the next
   thing to evaluate (module in memory + the init/play/stop split + a clean Timer A handover).
2. **Ninja III v3.42 / v2.2** (supplied separately, see `atari-dck2`): same family (Timer D, `d7/a5/a6`
   dedicated), not integrated.
3. **Noisetracker player from `C_O_G/VARIOUS5/EXAMPLE.S`**: tiny API above, Timer D; source of
   `player.s` is not in the folder (only `PLAYER.BIN`).
4. **Mad Max replayer** (`OPTR12x.S`): COSO and digi formats (`*.MUS`), not MODs.

## Collections at a glance

- **ggnkua / Atari_ST_Sources `ASM/DNT Crew`** (137 source files): the toolbox of the French DNT crew
  (Nullos): hardware library (`INITHARD`, `HARD_SYS`, `INITPRNT`), blitter, FDC, boot sectors,
  Falcon/DSP (screen drivers, module players, sampling), VCB (Falcon video compatibility 1.4-2.7),
  TOS patches (`XB_PATCH`, `TOS_AES.SYS`), mono emulator, `STATPLAS.030`, sorting (`TRI`, `ALGO_TRI`).
- **ggnkua `ASM/Mcoder`** (about 650 text files, 580 000 lines): Mcoder's disks. `demos/` (BIGSPR, CUBE,
  FINAL, FULLSCR, LINE, MAGNUM, MINI3D, NORTH: 38 000 lines), `3D/` (248 000 lines), `TOKI/` (a game,
  49 000 lines, many scrollers), `unreleased/` (Mad Max music disk and replayers), `10-19-2007/`
  (SNDTRK, PACKERS, MAPEDIT, ELF, UNARJ, 68000 tools), `10-20-2007/` (graphics tools and sprite
  routines), `12-05-2007/` (TB1 / TB2 disks: scroller, overscan main parts), `GAME12`, `DEMINEUR`,
  `NICK`, `M_PACKER.1_9`.
- **Pierre-Terdiman / Atari_ST** (`1989_1994/CODE`, 1 115 text files, 800 000 lines): Zappy's code.
  `BLOOD` (3D, dots, "inverted" effects, flag, boot logo, SPV3 packer tests), `C_O_G` ("Choice of
  Gods": DHARMAQUATION, FLEXI (Paradox / Flexi scroller, recoded 1991), INTRO&JWOL, INVERTED, JOURNEY
  (fullscreen), LIGHTSEEDS (about 6 000 lines of rasters + overscan + 3D + tunnel), RASTERS (distorters),
  SPRITES0-2, VARIOUS 1-5, a 520 ST loader `520LOAD.S`), `JAPTRO` (intro Catseye / Goku, Keops, PMC,
  MCUBE, DBZ, loader), `RISING` (FALL tunnel, STARS, RUBLENK, Hcland flag), `ZAPPY_OLD`, `VMAX`,
  `KEOPSGAME`, `JWOL2`, `MISC`, `OTHERS`, `GFA_STUFF`. Also `Devpac_2_23`, `SommarHack_2019`, `2017_2019`.
- **NoExtra-Team / framework** (14 text files): `CORE.S` (a 970-line demo skeleton: init, double
  buffering, CPU meter, blitter macro, overscan options, save/restore), `READ_ME.TXT`, `A_LIRE.TXT`,
  `examples` (LZ7, SPU, STE, STF), `RMAC` (the same intro for the RMAC assembler), `utils` (NEOchrome 2.24,
  LZ77), `sources/MENU` (a disk menu with a module player and an STF/STE/Falcon compatibility layer).

## Conclusions kept for Demomaker (see `atari-dck2/docs/`) — updated after the whole analysis

Priority order proposed (to be confirmed with the user before any work):

1. **System save / restore**: reuse stsys `sys/init.s` + `sys/exit.s` (see "To do" at the end of this
   file), completed by the checklist of docs/17 (Leonard, INITHARD, CORE.S, Terdiman `SCROLL46.S` MFP
   list). Re-test on STF, STE, Mega STE, Falcon.
2. **Font scroller**: replace the roxl-chain shifting of `fx_fscroll.s` by the **pre-shifted cyclic
   buffer** of Terdiman `SCROLL46.S` (constant cost, no erase, pixel-exact) or by the **column
   (MOVEP) scroller** of `BSCROLL.ASM` for very big fonts. Keep the 1-plane roxl scrollers
   (Zorro 2 `MSCROLL`) as the cheap "small scroll" effect.
3. **STF soundtrack**: the WizzCat replay ST (16 kHz, 6-16 kHz choice, own Timer A/D, takes D5-D7 and
   A6, switches off the other interrupts) or Mad Max `OPTR12x` (choice of timer, D4/A4/A5 free) —
   both are timer-driven YM digits; Demomaker needs a "soundtrack part" mode without Timer B/overscan
   effects, or a register-reservation scheme. For STE: WizzCat STE replay gives the 12.5/25/50 kHz
   choice as an alternative to Lance's fixed 50 kHz. Falcon: DNT DSP player (licence!) or Griff's.
4. **New effects with ready references**: copper bars via a generated chain of Timer B handlers
   (Terdiman RASTERS), flexi scroller (`FLEX_1.S`), bit-bender scroller (`BITBEND.ASM`), dot waves
   (`DOTWAVES.ASM`), vertical 1-plane scroller, shadow bobs, gouraud 3-plane (SO_FAST), polygon
   (Dracula `POLYGONE.ASM`), generated-code sprites (Mcoder article).
5. **Overscan** (fullscreen) parts: only as a dedicated part type after the multi-machine tests;
   references: Terdiman `FULLHARD.S` (compact skeleton), Mcoder `NEW15.S` (macros), Leonard's rules.
6. **Data packers / loaders**: Pack-Ice stays; LZ4 (Arnaud Carré) is the fast alternative;
   the NoExtra `PRGBOOT.S` (452 bytes, checksum $1234) and `LOADER.S` (Pexec chain) are small
   references for the boot sector and for a multi-PRG launcher.

## Technique notes extracted from the collections' text files

### Generated-code sprites (Mcoder, `ggnkua/ASM/Mcoder/unreleased/sprites/ARTICLE3.TXT`)

Article outline by Mcoder (French, 1990s) on "code généré": a program that writes a bigger
68000 program (cloning, not precalculation). Kept points, usable for any sprite/bob engine:

- Basic masked blit: `C = (C AND B) OR A` (A = shape, B = mask, C = screen). Special cases that
  save instructions: `B=0` -> `C=A` (plain `MOVE.L`); `A=0` -> `AND` only; `B=$FFFFFFFF` -> `OR`
  only; `A=NOT B` -> `OR` only; `A=0 and B=-1` -> nothing to draw (skip with `ADDQ`).
- One display routine **per shift (16 routines per sprite)** beats one generic routine with a
  shift in the loop (20-25 sprites 32x32 per frame vs 15-16). Using even X only halves the
  memory (8 shifts). Drawback: memory, and no clipping at the sides.
- Immediate operands in the generated code (`AND.L #x,(A0)` / `OR.L #x,(A0)+`) instead of
  reading tables. Hybrid variant (one routine + 16 pre-shifted tables) credited to Nick (Carebears).
- Register allocation: keep the most frequent values in D0-D7 (two passes: count frequencies,
  then generate); better, a **dynamic** allocator that loads a register just before it is
  reused and frees it afterwards.
- Peephole list: `LEA d(An),An` -> `ADDQ`; offsets instead of `ADDQ/LEA` when fewer than 4
  instructions in between; `.W`/`.B` ops when the value allows; `MOVE.L An,(A0)+` for repeated
  values (An cannot be used with AND/OR); `MOVEM.L` for runs of `MOVE.L`; `ST`, `CLR`, `TAS`,
  `BSET/BCLR` for single-bit/constant bytes; `MOVEP` to write 2-4 bytes; `ADDQ` instead of `OR`
  when the bits were cleared before; do the ORs before the ANDs and merge the masks; `MOVEQ`
  loads, derive one constant from another (`NOT`, `SWAP`, `EXT`, `NEG`, `ADDQ`).
- Generator hints: count cycles inside the generator, support 1-4 planes, leave chosen registers
  free (to embed in a fullscreen or keep registers for an interrupt), try every colour
  permutation of a 3-colour sprite and keep the fastest, store the mask in the source sprite so
  colour 0 can be used inside the sprite, uniform background -> skip the ANDs and generate
  clear routines per shift (`MOVEM.L`), draw lines in a different order (first, last, second,
  before-last...) when the sprite is vertically symmetric.
- Measured claims (of the author, not verified here): TOKI shifted/clipped real-time routine =
  8.75 sprites 32x32 per frame at 50 Hz without erasing; generated code = 20-25.
- Fits Demomaker if a sprite effect is ever added: the generator can run on the ST at load time
  or on the PC at build time (the ST has 512 KB, the generator is slow: "7 and 24 passes").

### BIGSPR / STARDEMO texts (Mcoder, `demos/BIGSPR/`)

Scrolltexts and release notes only (record claim: 22 sprites 32x32 in 8 colours per VBL, not
tracking, Mad Max music). No code information beyond the source `BIGSPR14.S`.

### Packers documentation (`Mcoder/NICK/PACKERS/`)

- `TETRA.DOC` (TetraPack 2.1, Antiaction): two crunchers: "amateur" (normal programs) and
  "professional / mega-crunch" ($0000-$7FF00, for programs that do not use the OS, loaded as
  reloc / plain / track-disk). Questions: low-mem, high-mem (always >= $50000 so the
  decruncher does not overlap the loaded file), scan width = power of two ($800 optimal;
  doubling it doubles crunch time). Not reusable as code here (no source in the doc).
- `TRILOGY.DOC` (Tryit Cruncher 1.01, public domain, 1988): absolute-address programs only.
- For Demomaker, Pack-Ice (`tools/unice.py`, depack in the kernel) stays the packer in use;
  these tools matter only to identify what a user module was packed with.

### Other text files, summary

| File | Content | Use |
|---|---|---|
| `Mcoder/10-20-2007/NEOCHROM.TXT` | NEOchrome Master (Chaos, Delta Force) feature list | none |
| `Mcoder/10-20-2007/TRANSGRF/LISEZMOI.DOC` | TRANSGRAF: graphic format converter (NEO, N_Vision, Degas, Degas Elite...) | formats reference for `load_image` |
| `terd/.../ZAPPY_3RD_SCREEN/SPEED.TXT` | not text (binary) | skip |
| `terd/.../GFA_STUFF/.../FB3.DOC` | Fried Bits Eastern Convention 3 report (35 KB, French) | none |
| `terd/.../FRACLAND/FRACLAND.DOC` | Fractal landscape generator doc | none |
| `terd/.../MISC3/DATA.TXT` | `dc.b` pixel data | none |
| `DNT Crew/DNT_RAM/DNT_RAM.DOC` | binary-ish, not parsed | to check later |

### NoExtra `sources/` (Programmez! magazine articles) — MENU, PIXEL, RASTERS

- `sources/README.md`: sources are examples from the French magazine *Programmez!* (n°203 rasters,
  n°207 menu, n°221 dots/graphics). `PIXEL/` = `point.s`, `display.s` (49-55 lines, plot a dot).
- **`MENU/menu/PLAYER.ASM` (1654 lines): "Replay ST / Replay STe" by WizzCat, 21 May 1991** —
  a ProTracker-family module replayer with two engines selected by equates:
  - **STE** (`MUSON` in supervisor mode, uses **no registers**, Timer A running afterwards,
    `MUSOFF` stops): `FREQ_STE` 0 = 6.259 kHz, 1 = 12.517, 2 = 25.036, 3 = 50.072 (Mega STE/TT);
    `INC_STE = 3579546 / rate * 65536` (fixed-point step), `LEN_STE` 25/50/100/200 buffer parts,
    `MVOL_STE` $80. This is a ready-made template for a **frequency choice 12.5/25/50 kHz** in
    Demomaker (Lance's player has a fixed 50 kHz).
  - **plain ST** (digital audio on the YM, **uses D5-D7/A6**, turns VBL and all other interrupts
    off, returns with SR=$2500, timers A and D running): `FREQ` 0 = 6.144, 1 = 8.192, 2 = 12.288,
    3 = 16.384 kHz (`A_DATA/D_DATA/PARTS/LEN/INC` per rate), `MVOL` >= $40, $60 recommended.
    Not compatible with a VBL/Timer B demo as is (it owns the machine) -> would have to be run as a
    "soundtrack part" with its own screen loop, or adapted (open question).
  - Needs 16 KB workspace after the module ("hangs on an ILLEGAL instruction if too small").
  - Timers: Timer B line `TIMERB_LINE` 57 used for the menu raster, Timer A data `A_DATA`,
    Timer D data `D_DATA`; `$FFFA1D` stops C and D, `$FFFA19` stops A before reprogramming.
- `MENU/menu/EXTRA_V8.s` (1350 l.): the menu itself (font 8x8 `FONT8_8.DAT`, 3D `DATA3D.DAT`,
  cosine table `COSINUS.DAT`, module `BUBBLEG.MOD`); `MENU/loader/LOADER.S` (398 l.): disk
  loader with `LOAD.IMG` / `ERROR.IMG` pictures; `MENU/intros/*.PRG`: collection of intros
  (binaries, not analysed, not to be copied).
- `examples/example.LZ7/lz77_130.s`: LZ77 depacker (the `.LZ7` pictures/music in the same folder
  are packed with it); `examples/example.SPU/`: Spectrum 512 (`.SPU`) display example.

### To do after the analysis (Demomaker)

- **Reuse stsys `sys/init.s` (211 l.) and `sys/exit.s` (105 l.)** (and `sys/cookie.s`, `sys/timers.s`,
  `sys/falcon.s`, `sys/vbl.s`) for the system save/restore of Demomaker's kernels, instead of the
  home-made `sys_quiet` / `sys_restore` / `machine_setup` / `machine_restore` in `engine/seq.inc`.
  Compare both, adopt the stsys code (credit Evil/DHS in the headers), then re-test on STF, STE,
  Mega STE and Falcon. The author of stsys pointed this out: it was not done at the first pass.

### WizzCat / Delta Force "STFM Pro-Tracker Replay" (`wizzcat.s`, 27 KB, supplied by the user, public)

Header: "STFM Pro-Tracker Replay by Wizzcat/Delta Force, savagely ripped from an old PHF intro by
Grz, 21/5/04". It is the same engine as the `PLAYER.ASM` ST half in NoExtra `sources/MENU`
(see above), here as a stand-alone, 1 file, Devpac syntax, with the test loader. Read in full:

- **API**: `muson` (supervisor; computes tables, saves MFP, installs vectors, returns with
  `SR=$2500` and a6 = sample buffer), `musoff` (restores vectors/MFP, clears the YM). Module
  `incbin`ed after the code (`data`), 31-sample ProTracker `.MOD`; the sample area is moved
  to the stack workspace by `prepare` and rebuilt with each loop padded to > 320 bytes
  (+320 bytes of safety); `illegal` if the workspace after the module is too small.
- **Principle (all interrupt-driven, the main program is free)**:
  - **Timer A** (`playvec`, vector $134, data `A_DATA`, prescaler 2 = /10) at the replay rate:
    `move.w (a6)+,d7 / lsl #4 / movem.l snd_tab(pc,d7.w),d5-d7 / movem.l d5-d7,$FF8800.w`.
    It writes **three YM volume registers at once** (regs 8,9,10 in one MOVEM, the value pairs
    are in `snd_tab`, 16 bytes per entry, ~900 entries: a 4-voice sample sum -> 3 channel volume
    combination, the "emulator" table). Tone/mixer register 7 is $FF (tones off), so the chip is
    used as a 3-channel DAC. **It clobbers D5-D7 and keeps its read pointer in A6**: these 4
    registers must never be touched by the main program (same constraint as Ninja).
  - **Timer D** (`timerd`, vector $110, data `D_DATA`, prescaler $06) fires once per buffer of
    `LEN` samples, immediately sets `SR=$2500` so that Timer A can nest, mixes the next buffer
    (4 voices, **fully unrolled `REPT LEN`**: `add.w d2,d0 / addx.w d3,d1 / move.b 0(a0,d1.l),d4 /
    move.b 0(a1,d4.w),d4 / add.w d4,(a3)+`, 16-bit fixed-point step from the `stab` period table,
    volume through a 65x256 table `vtab`), swaps the two buffers `samp1/samp2`, and every
    `PARTS+1` buffers calls `music` (the ProTracker tick, 50 Hz: 4 x 82 samples at 16.384 kHz).
  - MFP set-up: `IERA=$20` (A) and `IERB=$10` (D) only, IMR likewise; `$FA17` bit 3 cleared
    (automatic end of interrupt). **Every other MFP source is disabled** (Timer B, keyboard,
    Timer C...); at `SR=$2500` the VBL (level 4) is masked, so a program must either poll the
    screen / use `SR=$2300` or accept no VBL while the music runs.
  - Parameters (rate, `A_DATA`, `D_DATA`, `PARTS`, `LEN`, `INC=3579546/rate*65536`):
    6.144 kHz (40,164,3,41), 8.192 (30,123,4,41), 12.288 (20,82,6,41), 16.384 (15,123,4,82).
    `MVOL` $60 (>= $40; low = distortion, high = noise).
  - Cost: the unrolled mixing code is large (4 x LEN x ~5 instructions) and the mixing eats a
    large share of the CPU (estimate, not measured: roughly half the frame at 16 kHz). Tables:
    `vtab` 16.6 KB, `stab` 3.5 KB, `snd_tab` ~14 KB, 2 buffers of LEN words, + module + workspace.
- **Verdict for Demomaker (hypothesis, not tested)**: usable as the **STF soundtrack player**
  (type "soundtrack", player "WizzCat"): no Timer B / no keyboard interrupts during the music,
  so (1) incompatible with effects driven by Timer B rasters or overscan, (2) the kernels must
  keep D5-D7/A6 away from effects (the engine's frame variables currently live in A6),
  (3) the sequencer's `wait_vbl` must not depend on a masked VBL. A usable first step is a
  dedicated "STF soundtrack" part type with simple effects (scrollers, pictures, fades), a
  frequency choice (6-16 kHz) and a CPU warning in the editor. To be checked in Hatari (the YM
  DAC is faithfully emulated by Hatari only with its YM-voice-mixing option).

### Mcoder `demos/FULLSCR/NEW15.S` (2877 lines, "version 1.0 15/12/89", STF fullscreen + digit)

Fullscreen (overscan 4 sides) demo, 440x276 usable area, generated code, digitised sound played
through the YM at the same time. What is reusable as a method (not copied):

- **Line budget**: the beam needs 512 cycles per line; 313 lines per frame at 50 Hz. Overscan
  plan used: lines 1-199 `BORD1`, line 200 `BORD2`, lines 201-270 `BORD1`, 271-299 nothing,
  line 300 `BORD2`, 301-313 `BORD1` (`BORD1`/`BORD2` are line macros whose definitions are NOT in this file
  (generated or included elsewhere); the source only says BORD2 is for lines 200 and 300 — the
  reason is unknown here, to be found in another Mcoder file).
  Constant registers during the frame: `A0=$FF8260` (shifter res), `A1=$FF820A` (sync), `A7`=
  digit pointer, `D0=0`, `D1=2` (50 Hz/res values written by `MOVE.B D0/D1,(A0)/(A1)`).
- **`WAIT n,Dreg` macro**: a cycle-exact delay of `n` cycles chosen among 3 loop shapes
  (`DBRA`; `NOP+DBRA`; `NOP NOP DBRA`) plus `NOP` padding, picking the shape with the smallest
  remainder. Useful to rebuild in any Demomaker timing code.
- **`SYNCHRO` macro** (shifter synchronisation at start-up): two dummy `TST.B $FFFC00` (22 cycles
  of a known phase), wait until `$FF8209` (low byte of the video counter) becomes non-zero, then a
  `DBNE` loop sampling it to find the line start; finally `NOT D0 / LSR D0,D0` (D0 = counter)
  shifts the phase so the code lands on the same cycle (table in the source: counter 8 -> 120
  cycles... 56 -> 24). To be repeated after each 60 Hz switch; the `1000`-iteration `DBRA`
  wait lets the shifter settle. Known limitation of this 1989 code: "may not work on old shifters".
- **Digital sound under overscan**: a 10 kHz sample is resampled to 15 kHz at start-up
  (`rallonge`: Bresenham accumulator 10/15 with linear interpolation of the missing sample),
  each sample is pre-multiplied by 6 (3 YM channels x 2 bytes) and expanded into a table
  `NEWDIG` of (register number, volume) byte pairs, 8,9,10 repeating; the main loop then
  outputs one sample **per scanline** (~15.6 kHz) through `MOVEP`/`MOVE.L` to `$FF8800`
  (`A7` pointer). Same idea as the WizzCat player (YM volume DAC), here without any interrupt.
- **Code generation**: version history shows the move from hand code to generated code
  ("3.0: all redone by code generation, worked the same day", "3.2: register optimisation column
  by column"). Macro `COLSTAR` + `nbstarsin/NOSTAR/intstar` = star field in the borders,
  `TRILOC` = vertical sort of the lines for code optimisation, `INSERT/GETMAX` = frequency
  count used to choose which values stay in registers (same two-pass idea as `ARTICLE3.TXT`).
- Not usable by Demomaker as is: fullscreen needs exact cycle timing per machine (STF/STE shifter
  and MegaSTE cache/8 MHz differences, docs/17), and Demomaker's multipart kernel keeps the
  VBL/Timer B world. Candidate only for a future dedicated "overscan" part.

### Terdiman C_O_G: the pre-shifted cyclic-buffer scroller (`DHARMAQUATION/SCROLL46.S`, 790 l.)

**This is the technique to remember for a clean scrolltext** (no "wave" on the letters already
drawn, constant cost per frame). Header: "scroll routine 4/4, without double buffering, 32x32
fonts, the cyclic buffer takes 20480 bytes". Mechanism, read from the code:

1. The font is a 4-plane picture (`FONTS+34`, 160-byte lines, offsets table `CORES_FONTS`).
   A character is cut in **halves of 16 pixels (8 bytes)**: `PART_FONTE` alternates 0 / 8.
2. `BUFFER_SCROLL` holds **4 pre-shifted versions of a 160-byte-wide band of 32 lines**
   (4 x 160 x 32 = 20480 bytes): shifts of 0, 4, 8 and 12 pixels. Step = 4 pixels per VBL.
3. Each VBL calls `GEST_SCROLL`, a 4-state machine (`NO_DEC` 0,4,8,12 -> `DEC_0..DEC_3`).
   Only the **8 new bytes per line** of the band are computed (`HAUT_FONTE` lines): `DEC_0` copies
   the half-char as is; `DEC_1`/`DEC_3` merge the previous half-char (`SOV_ADR`, kept from the
   last call: "very important") shifted by 4 with the new one by `LSL/ROL #4 + AND masks + SWAP +
   OR` on the 2 long words (4 planes); `DEC_2` uses **`MOVEP.L`** (byte-wise 8-pixel shift).
4. The visible band is then **copied to the screen with `MOVEM.L` only** (no shifting):
   `GEST_AFFICH` jumps through a table of **20 unrolled routines `AFF_20_00 ... AFF_01_19`**
   (one per position of the circular read pointer `PT_AFF`, stepping 4 per char), each one
   copying 160 bytes/line as 4 `MOVEM.L` of up to 11 registers, split at the wrap-around point
   of the 160-byte cyclic line. `PT_BUF` (write offset, +8, modulo 160) and `PT_AFF` (read, +4,
   modulo 80) advance together.
5. Cost per frame: 32 lines x (8-byte merge + 160-byte MOVEM copy), nothing proportional to the
   scroll step; no erase needed (the whole band is rewritten) and **no double buffering**
   (the band is overwritten in place; fine here because the copy is fast and done early in the
   frame). Same idea used by the "impeccable" scrolltexts the user quoted (hypothesis).
6. Also in this file: ready-made `WAIT`, `CPU` (colour flash while a key is held: scancode $0F =
   Tab here: the same idea as the Alt CPU meter) and `COUL` macros; **complete MFP save list**
   (IERA, IERB, ISRA, ISRB, IMRA, IMRB, VR, TACR, TBCR, TCDCR, TADR, TBDR, TCDR, TDDR) restored at
   `FIN`, with `$FFFA23 <- $C0` for Timer C data (the OS value); keyboard interrupt chain that
   reads two joystick packets (`$FF`/`$FE` headers) by swapping the `$118` vector; IKBD commands
   `$80 $01` (reset) at start and exit, `$14` (joystick event reporting); `$484` conterm bits 0-2
   cleared during the run and set again; PSG volumes cleared at exit with 3 `MOVE.L` writes.

Demomaker relevance: the current `engine/fx_fscroll.s` shifts the whole strip each frame with
a roxl chain (cost grows with the font size: 32x32 = full bar). **Replacing it by this
shifted-buffer design (4 steps of 4 px, or 8 steps of 2 px with more buffers) would make the
cost independent of the shift and fix the unevenness the user reported.** To do after the
analysis (see the to-do list above).

### Terdiman C_O_G `RASTERS/`: generated chain of Timer B handlers (`RASTOPT2.S`, `DO_TIMER.S`)

- Per-scanline colour changes without a single big handler: at start-up the program **generates
  200-227 tiny Timer B handlers of 20 bytes** from a 5-long template:
  `move.l #<next handler>,$120.w` (opcode `21FC`, vector `$0120`), `move.w (a0)+,$FF8240.w`
  (`31D8 8240`), `bclr #0,$FFFA0F.w` (`08B8 0000 FA0F`, acknowledge in-service bit A0 for Timer
  B), `rte` (`4E73`); the next-handler address is patched in (`PNT += $14`). Timer B is set
  to fire every line (event count mode, data 1); colours are read from a per-line table (`A0`).
- Cost: 1 interrupt per line; fine for a colour bar of one colour (or 1-2 colours), too heavy
  when the main program needs most of the frame. Related files: `DIST*.S`, `DISTBUF*.S`,
  `DISTVAL*.S` (distorter: pre-decoded 1-line buffers `BUF1DEC` / `TAB1DEC` pointer tables per
  line), `PARALAX.S` (parallax), `R_V_H.S`, `RASTERS[2-7].S`, `RASTOPT1/2.S`.
- Demomaker relevance: an easy "copper bars" effect (fixed table of colours per line, selectable
  height, one or two bars moving by sine) with the generated chain; no overscan needed.

### Terdiman C_O_G `FLEXI/FLEX_1.S` (2708 l.)

"Paradox Scroller by Dan Nato/Holocaust, 04/02/90; recoded 10/12/91 by Zappy/Holocaust,
Flexi Killer Scroller" — a vertically-wavy ("flexi") scroller: VBL handler `VBL_FLEXI`
switches the Timer B vector to `tb_FLEXI` (3 colour registers set per interrupt), a
`SCREEN_Y_TABLE` and `PIXEL_TABLE_LEFT/RIGHT` for the line-by-line pixel positions, data
`flexi.dat`, with a star field (250 stars), a 3D part and a decrunch call. Not analysed line by
line; the flexi look is obtained by choosing a vertical offset **per scanline** (and per column)
from a sine table. Candidate effect for Demomaker (name "scroll flexi").

### Terdiman BLOOD `LOGO_KEYBOARD/FULLHARD.S` (436 l., "Fullscreen + Hardscroll", Zappy/Holocaust)

A compact, **working STF fullscreen skeleton** worth studying before writing any overscan part:
- Start-up: supervisor, all exception vectors $08-$20 -> `FIN`, `$68` (HBL) -> `rte`, MFP IER/IMR
  A and B cleared, VBL vector set, **IKBD `$12` (mouse off)**, Timer B vector = `rte`.
- Sync by interrupt: VBL starts a **one-shot Timer A** (prescale 4, data 99); in its handler
  `STOP #$2100` + `MOVE #$2700,SR` + `MOVE #$2300,(SP)` gives a deterministic phase (the
  interrupt wakes the CPU at an exact instruction boundary), then a `DBF` delay and the **top
  border removal**: write 0 to `$FF820A` (60 Hz) then 2 (50 Hz) with 6 `NOP` between.
- Fine phase: `MOVE.B (A6),D7` (`$FF8209`) loop until non-zero, `SUB.W D7,D6 / LSL.W D6,D1` to
  absorb the 0-3 cycle jitter, followed by `DCB n,$4E71` NOP padding.
- Per line (`FULLSCREEN` loop, 228 lines): **left border** `MOVE A4,(A4)` / `MOVE.B #0,(A4)`
  (A4 = `$FF8260`: switch to high res and back to low), **right border** `MOVE.B #0,(A3)` /
  `MOVE A4,(A3)` (A3 = `$FF820A`: 60 Hz then back) separated by `DCB 88,$4E71`-style delays,
  third switch at the end of line for the bottom/stabilising; each phase is padded to 512 cycles.
- **"Hardscroll"** (horizontal fine scroll, STF): before each frame's lines, 9 calls
  `MOVE.L (A2)+,A1 / JSR (A1)` jump into a table (`DATA_HS`, `PT_HARD`) of small routines with a
  different number of NOPs: the delay before the left-border switch is what shifts the picture
  in 4-pixel-ish steps — no STE hardware scroll register needed.
- To port to Demomaker (not done): timings are for an 8 MHz STF; STE, Mega STE, Falcon need
  the other rules of docs/17.

### Terdiman BLOOD `MISC/EXEMPLE.S` — `.BNK` sprite bank format (documented in the file)

`.W` count; then per sprite 3 words+... : width (px), height, `.L`/`.W` offset from file start (the
example's loader adds the base address to the offsets: 8 bytes per header entry); the graphics
follow. Display example copies 4-plane data in units of 16 pixels (`move.l,move.l` per word
column), end-of-line offset `160 - 8*words`. Simple format, a candidate for a "sprite bank"
resource in the .DMO (hypothesis).

### Terdiman JAPTRO `KEOPS/BIG_SPRT.S`, `BIG2SPRT.S` (sprites) and `KEOPS2.S` (3367 l.)

- `BIG_SPRT.S`: a full-screen sized "big sprite" moved in 8 pre-shifted copies (`DÉCALE_BIG_SPRITE`
  called twice per copy); display code **generated at start**: 20 columns x 200 lines of
  `move.l d16(a0),d16(a1)` (opcode `$2368`) followed by `rts` — a pure code-generated blitter of one
  bit plane pair, 2 screens (`SCREEN1/2` aligned by `CLR.B D0`).
- `KEOPS2.S`: constants `_15_KHZ = 38`, `_7_5_KHZ = 38*2`, `_5_KHZ = 100` (Timer data values for a
  digital sample replay at those rates), 3D with `NB_PASSES = 50`, `NB_SEG = 7`, points tables
  `X1..Y15` (offsets of `.W` coordinates) — rasters + sprites + 3D + tunnel/zoom/plasma.
- Related loaders: `JAPTRO/LOADER_GOKU/LOAD*.S` ("Loader principal - Japtro", to be saved by
  Genst as `JAPLOAD.BLC`) and `LOST0/LOAD_D4.S` — track-load + depack loaders; to read when the
  trackloader of Demomaker is revisited.
- `BLOOD/MISC3/OBJ_FULL.S` & `ROTO_WAVE/SMALLCUB.S`: "Cheater V4/V5 = 513.6 lines per VBL!" =
  a polygon/line filler rated in lines per frame (fullscreen 3D), `AFF_BMP3.S` = full colour STE
  BMP viewer ("for the STF it is trivial").

## NoExtra-Team/Sources — `HMD/` and `DEMOS/` (public domain: LICENSE = Unlicense, cloned read-only)

Repository `github.com/NoExtra-Team/Sources` (105 MB, 330 `.s/.asm`; top folders `AL BSW DEMOS ELITE
EMPIRE EXTRA GRAPHICS HMD`). LICENSE: "free and unencumbered software released into the public
domain" -> reusable, binaries included. All demos use the same **CORE.S framework** (docs above:
`NO_BORDER/BOTTOM_BORDER/TOPBOTTOM_BORDER`, `NBECRANS`, `PATTERN`, `SEEMYVBL` (CPU meter on ALT),
`ERROR_SYS`, `STF_INITS`, `TEST_STE`) plus one `include/*.ASM` per effect, `LZ4_183.ASM`
(Arnaud Carré's LZ4 68k depacker, `a0` = source, `a1` = destination) for data, `PLAYER.ASM`
(WizzCat replayers) or SNDH for music.

### What exists, by folder

| Folder | Content |
|---|---|
| `DEMOS/2004/ATARIFOR.UM/NOXTRA.S` | 2497 l., 2004 overscan intro |
| `DEMOS/2011/AC2011/AC2011M1.S` | 6950 l., the largest: music, overscan, scroll, blitter, sprites, rasters |
| `DEMOS/2015/GUESTHMD`, `2016/FACE-B`, `2016/PUBTRO` | intros; FACE-B includes `3RASTERS`, `ASMLINE` (line routine), `SHADBOBS` (shadow bobs, Timer B logo raster), `STARS3D`, `SCROLEND`, `GREATS` |
| `DEMOS/2017/SHORTY/*` | **20+ tiny stand-alone effect demos**, one folder each, same skeleton: `scrol8x8`, `scroll_v`, `scrollp`, `bgscroll`, `rastbars`, `raster`, `rastext`, `rlignes`, `rastapla`, `checkers`, `damiers`, `squares`, `field`, `tube`, `curve`, `bounce`, `carre` (+ `POLY_STF.S` polygon), `textcir`, `greetz`, `hidden`, `montagne`, `girls`, `noextra` |
| `DEMOS/2022/SO_FAST` | Gouraud shading in 3 bitplanes on a 520 STF (`GOURAUD.ASM`, 1053 l.), `MSCROLL`, `BSCROLL`, `FADEIN`, `CLEARFUL`, `DIGITS` |
| `DEMOS/2026/ERFURT`, `2026/GEMTOS` | newest: `BITBEND.ASM` (sinus/bit-bender scroller in 1 plane, Griff/IC + Atomus), `SCROLL_T`, `DAMIER`, `CLS_GEN` (generated clear), `DOTWAVES` (111 sprites 16x16, 1 plane, Angel/HMD), `SCREEN01-04` (4 overscan screens), `SCROL8x8`, `SCROLV1P` (vertical 1-plane), `RASTERS`, `SQUARES`, `TXTASCII` |
| `HMD/HALLOF`, `HMD/UNIVITED`, `HMD/TCP_50` | Hemoroids productions: `WAVE`, `LSCROLL`, `CSCROLL`, `STARSH`, `SIN_WAVE`, `SCROL32F` (32-pixel font), `SMALL_S`, `FIZZMAIN`, `SPECTRUM`, `COPYBLIT`, `FADE_IN`, `INTRO`; TCP_50 = menu + disk loader + boot sectors + `mode0-3.s` + `mppdec.s` (MPP depacker, cf docs/13) |
| `AL`, `BSW`, `ELITE`, `EMPIRE`, `EXTRA` | 31 + 15 + 19 + 3 + 121 further sources (catalogued below) |

### Scrollers found (relevant to the font-scroller quality issue)

1. **1-plane 8x8 scroller** (`SHORTY/scrol8x8`, `SO_FAST/MSCROLL`, Zorro 2): 8-byte glyph copied to a
   2-byte-wide buffer every 8 pixels, then `roxl` chain along a 20-word buffer line
   (`roxl i+38(a1) ... roxl i+0(a1)` x 8 lines, **unrolled**, 1 pixel per VBL), then copy of
   the buffer to **one plane** of the screen (word every 8 bytes). Cost is tiny because only one
   plane moves; the others hold the background. Pixel-exact, no wave. (Same idea as the
   Demomaker 1-plane scroll ROM font effect.)
2. **Pixel-column scroller 64x32** (`SO_FAST/BSCROLL.ASM`, MSD/POV): the font is stored **as
   columns**: each column of `DEPTH`=32 lines x 4 planes is a long word list; per frame the whole
   line is redrawn column by column with `MOVEP.L D3,OFF(A1)` + a second `MOVEP.L` 160 bytes
   below (line doubling x2 = 64 lines high); `char_offset` (0-7) walks inside the glyph.
   No shifting at all, cost proportional to the number of columns (40 words) — constant
   whatever the font height; a good fit for large fonts.
3. **Pre-shifted cyclic buffer 32x32** (Terdiman `SCROLL46.S`, above): 4-pixel steps.
4. **Bit bender / sinus scroller in 1 plane** (`ERFURT/BITBEND.ASM`): parameters `SpeedB`,
   `HZoomB` (height zoom), `ASinusB` (amplitude 46), `VSinusB` (speed 3); the wave on the letters is
   intended there (not for a plain text scroll).
5. **Vertical scroller 1 plane** (`GEMTOS/SCROLV1P`, `SHORTY/scroll_v`).

### Boot sector / loader pieces (`HMD/TCP_50`)

- `boot/PRGBOOT.S`: writes the boot sector with `Floprd/Flopwr` XBIOS 8/9: `$601C` BRA.S header,
  OEM `ZORRO2`, code copied at offset 30, **max 452 bytes** of code (error "DEPASSEMENT DE
  CAPACITE"), checksum word at 510 chosen so the sum of the 256 words is `$1234`; compare with
  Demomaker's `BOOT.BIN` (kernel_t) — same rule (executable boot sector = word sum $1234).
- `boot/BOOT_TCP.S`: "Text boot-sector / virus detector": `addq.l #4,4(sp)` skips the HD test on
  STE; detects a resident reset handler (`$42C` valid + `$426` magic `$31415926` / `$42A` vector =
  own `reset` routine); text through GEMDOS Cconws; sets 50 Hz.
- `loader/LOADER.S` (Maartau/Zorro 2, 2009-2025): a PRG that `Mshrink`s itself, shows an LZ4-packed
  logo, mutes the keyclick (`$484`), resets the IKBD (`$8001`), then chains **"Pexec 0 in a loop"**
  of several demo files chosen with keys 0/1 (with a test at `$40.w`) — simple multi-PRG launcher.

### LZ4 (Arnaud Carré, `lz4-68k`)

`LZ4_183.ASM` (156-167 lines, "lz4_smallest" variant): block depacker, `a0` source / `a1`
destination, `little_endian` fix of the frame header; used by every NoExtra release. Candidate
packer for Demomaker data (faster to depack than Pack-Ice, a bit larger) — tool `lz4` on the PC
side; to test (nothing measured here).

### NoExtra-Team/Sources — other folders (`AL`, `BSW`, `ELITE`, `EMPIRE`, `EXTRA`)

- `AL/AL_00 ... AL_22` (+ `BONUS`): an intro series "AL_xx" (Zorro 2, Atomus; the expansion of "AL" is not stated in the files), 1100-11100
  lines each, all on the CORE framework ("Asm Intro Code Atari ST v0.42/0.44"). `AL_05` = "the DCK
  style". `AL_16/POLYGONE.ASM` (1314 l.): **polygon routine by Dracula/Positivity (03-10-93)**,
  call `a0` = screen, `a1` = vertex coordinates (x,y words, 4 bytes per vertex), `d0.w` = vertex
  count; starts with ymin/ymax/index of ymin search — a clean filler to read for a polygon effect.
  `AL_02/{code,mods}/pt_src50.s` = **Lance's PT replay 50 kHz (the same as `engine/lance/` in
  Demomaker)**, with `replay50.s`: example showing how to **measure its CPU load** (invert
  palette while `mt_Paula` runs, `% = 200*n/625` of raster lines; the header claims ~30 % of the
  CPU at 50 kHz, "four times faster than the first routine", licence "CardWare"). The copy used
  in the NoExtra tree differs from ours only by the TT `machine` flag and `HEAD=%011` (fast RAM for
  TT) — "fix by ray//.tSCc. 2k3" — see the diff in the Demomaker header.
- `BSW/` (15 sources; the expansion of "BSW" is not stated, Zorro 2/MjjProd, Atomus) incl. the big `BSW_145.S` (12600
  l.); `BSW_*/_gfx/*.S` are NEOchrome V2.24 "cut buffer" exports (graphics as assembler source).
- `ELITE/ELITE_00 ... 13` (13 intros, `LZ77_130.ASM` = LZ77 depacker 59 lines, `void d_lz77
  (a0 = packed, a1 = dest)`), `ELITE/_boot/BOOT00.S`, `PRGBOOT.S`: boot sector writer v1.0.
- `EMPIRE/Empire.1-3` (`MAARTAU1-3.S`, 1800-3000 l.).
- `EXTRA/Menu.1 ... Menu.9`: nine disk-magazine menus (EXTRA_V1..V9). `Menu.5` includes a full
  **reverse-engineered disk** (`_src/*.REV/{EASYRIDE,REVERSE,_REBUILD}`: for each program the three
  stages — raw disassembly, cleaned, rebuilt — a good example of the workflow in docs/03, e.g.
  `THE_END`, `WIND` (23277 l.), `INTRO`, `MAIN`, `_REPLAY.SPL/REPLAY_H.S|REPLAY_M.S`: a sample
  replay driven by MFP interrupts (`SETINT`, `SETFREQ`, `SETSND`, `SAVEMFP`/`ENABMFP`), 491 lines,
  not analysed yet). `Menu.9/_anim/asm/COPYBLIT.ASM` (67 l.): **Line-A blitter copy**.
  `EXTRA/_src/loader/st/LOADER.S`: the "double pexec 0" loader; `loader/falcon/`: Falcon loader
  (`LOADER_F.S`, 935 l.) + **Falcon VGA 320x240 16 colours 50 Hz register tables**
  (`320X240V.S` / `320X240R.S` for VGA / RGB: `$FF8282-$FF82AA` horizontal/vertical timing,
  `$FF82C0/$FF82C2` video mode, `$FF8266` ST shift mode, `$FF820A` = `$200`, `$FF8210` line
  width) from "ScreensPain" (Chris/AURA & Scandion/Mugwumps, 1993) — the Falcon video tables
  that docs/17 asks for.

### DNT Crew documentation (`ggnkua/ASM/DNT Crew/`, texts read)

| Folder / file | What it is | Retained |
|---|---|---|
| `DNT_PLAY.27/DSP_PLAY.DOC` (v2.7, Nullos 1994) | **Falcon 030 soundtracker player using the DSP56001** as the mixer: `DSP_PLAY.S` (68030 side), `DSPMIX_0/1/2.ASM` (DSP mixers: plain / with balance / with balance + linear interpolation 50 kHz), `MOD_NTK4.S` (module converter "la moulinette"), `MINIPLAY.S/.TTP` (stand-alone player), `HARD_SYS.S`, `TOS_030.S` (TOS 4.0 macros), `READWRIT.ASM` (DSP host-port macros). **Licence: freeware but NOT public domain** — tell the author for non-profit use, ask permission for commercial use; the files must be distributed together. API: init, then call **`Player+12` at 50 Hz** (registers are saved by the routine); with `NO_TEMPO` removed and the 50 Hz interrupt on Timer D the player reprograms Timer D itself for the module's tempo, only tempos > 49 Hz are accepted (below 48 Hz it may crash, 60 Hz tolerated); `NO_FTUNE` and `NO_FTEST` remove finetune and the frequency test |
| `STEREO!.1_0` (Real Stereo Machine, Nullos 1994) | DSP effects (enhanced mono / stereo); uses the **E-F command (`EFx`, "Funk It") of the MOD format as a voice balance** 0-F left to right | trick: free MOD effect used for panning |
| `FALCPLAY/FALCPLAY.TXT` (Griff / Electronic Images) | "Pro-Tracker V2.1a replay, Falcon 1.0p": 50 kHz 16-bit stereo, 32-bit interpolation, install `.PRG` as the viewer of `.MOD` or as `.TTP` | candidate Falcon soundtrack player (no source read here) |
| `VCB.1_4/1_6/2_7` (VertiConf-Boot, Nullos 1993-94) | boot-sector patch that makes ST games run on a Falcon: the 68030 / hardware differences are "caught up" by a resident corrector | useful list of Falcon incompatibilities (read the doc for the details when working on Falcon) |
| `MONOEMUL/MONO_EMU.DOC` (Mick West, 1988) | mono emulator: run high-resolution-only programs on a colour monitor | none |
| `BOOTSECT/README.TXT` (Nullos 1992), `POVBOOT/*.DOC` | `GAMEBOOT` / `ZOOMBOOT` boot-sector programs, installed with `BOOTER_2.PRG`; label `TEST` equ 0 = desktop, equ 1 = bootable; POV boot = 16x16 logo patterns via `GRABLOGO` + `POVBOOT.PRG` (Boris/Persistence of Vision); warning not to write a boot sector on a game disk | boot sector examples |
| `DNT_RAM.DOC` | compressed/binary file, unreadable here | skip |
| `PROTOCOL.GEM`, `ACCENT.3/302`, `FALC_SCR.20`, `FS.22`, `MONPATCH.3_6`, `DIVERS.DSP` | GEM protocol docs (French), accents accessory, Falcon screen switcher, Monst patch, DSP instruction / XBIOS (`DSPXBIOS.TXT`, `DSP_INST.TXT`) | references only |

Falcon soundtrack options for a future Demomaker player type: (1) Lance's PT 50 kHz: unknown on a Falcon (hypothesis: not working as is, untested)
on a Falcon as is (STE DMA-compatible mode only); (2) the DNT DSP player (licence to respect)
or Griff's Falcon replay (source not seen) would be the natural choices.

### Mcoder: line drawing, Mad Max replayers, packers (summary of the remaining folders)

- `demos/LINE/DRAW*.S` (22 versions, 1990): successive "fast-draw" line routines. `DRAW9.S` =
  "3rd attempt (SUPER)", works in every case, **limited to 42 points maximum** per line call;
  clipping window by `OFFSET_GAUCHE`=64 / `LARGE`=192 pixels (12 words wide); constant registers:
  `A1` = multiplication-by-160 table, `USP` = screen base, `A7` = return table (`RETOUR` macro is
  `JMP (A6)`), `D3` = accumulator, `D4/D5` = DX/DY, `D7` = pattern, `D6`/`A2` free; improvements
  listed by the author: replace SUB/ADD by DIV on long lines, add horizontal/vertical specials.
  `DRAW14-16` = optional drawing into an in-memory bit plane. Compare with Demomaker's
  SegmentedLine (`engine/segline/`) before using any of it; no need as it stands.
- `unreleased/MADMAX/DISK/REPLAY/OPTR123-125.S`, `NEWMUS2/OPTR123.S`: **Mad Max digital replayers
  for the plain ST** (digit through the YM): equates `SORTIE_SON` (0 normal YM digit, 1 STE,
  2 = "register 15, MV16"), `TIMER` (0-3 = Timer A, B, C or D as the sample clock, `EVENT`
  = the matching data register `$FFFA1F/…23`), `FADE` (0 = fade), `EQUALISEUR` (0 = equaliser on),
  `TRK` (separate digit file `ALLDIG2.BIN`); registers left unused by the player (author's
  list): **D4, A4, A5**; a to-do list of tunes to rip (Ninja Remix, International Karate +, Lap,
  Ancool, Tangram). **Timer choice and "free registers" are exactly what Demomaker needs from an
  STF player** (so that its own VBL/Timer B world keeps running); these routines drive a YM digit
  from a timer interrupt, like the `PRO12.S` family, but with the Mad Max format.
- `demos/MAGNUM/MUSIX22.S` (2646 l.): "self-modifying program (no more variables)" digit/music
  player; `demos/CUBE/CUBE7.S` (5331 l.): rotating cube with overscan, digit sound, STE blitter and
  a CPU meter (`CPU=1`, "0 = CPU time" — the earlier idea of the Alt meter).
- `M_PACKER.1_9/` (Mcoder's packer 1.9: `PACK35.TOS`, `DEPACK.S`, `DEPACK2.S`, `HUF11.S` = Huffman
  coder) and `demos/BIGSPR/PACK17.S`, `FULLSCR/PACK14.S`: 1990 packers with their depackers as
  source — not needed (Pack-Ice and LZ4 cover Demomaker).
- `TOKI/TOKI*.S` (TOKI, versions 46-76, the game demo whose scroller is described in
  `ARTICLE3.TXT` as the fastest real-time shifted sprite routine) — a game engine, big; not read.
- `3D/`, `demos/FINAL/{CALC,OBJETS,FIL29}.S`, `demos/MINI3D/3D6.S`: matrix-based 3D (projection
  matrix constant `CALC.S`), objects with a `DRAW` macro; reference for 3D effects, not read in detail.

### Uko / T.AL — `STE_FullScreen_MOD_Play` (noted, not used for now)
https://github.com/Uko-TAL/STE_FullScreen_MOD_Play (2019-2020, free, **credit the author**: Uko, The Arctic Land). STE MOD replay designed for
**fullscreen demos**: fixed execution time (`mp_mix` can be split on the NOPs of a fullscreen routine; `mp_readSong` + `mp_premix` before
the top border, 3-4 lines), modes Classical / Oversampling / Extreme (with or without volume), all STE DMA frequencies. Author's
figures: Extreme 4 % @12.5 kHz and 9 % @25 kHz, Classical 15-92 %. Limits: only effects F and C, 36 notes, no finetune / portamento,
sample memory x3 and several seconds of pre-computation (oversampling / extreme), 6-bit samples in extreme mode; the module has to be
written for it. Not integrated in Demomaker (Lance by Hacking Lance v13 is the default STE player); kept for a future fullscreen part
with music.

## James Ingram's tutorial — "The 68000 programmer's introduction to demo techniques" (1994)

`ggnkua/Atari_ST_Sources`, `ASM/Various/James Ingram/Tutorial/` (add it to the sparse checkout). About 160 KB of English
texts (`.DOC`) with the Devpac sources (`.S`) and the assembled programs, one folder a chapter, common files in `INCLUDES/`.
`README.TXT`: "released into the Public Domain"; every text ends with "All I ask is that you give me a credit for my ideas
or code". Written and tuned on **the author's STE** (delays set with `nop`s, no machine detection): good to **understand** a
technique, not a source of code for "every Atari" (`docs/17`). Read in December 2026; two programs were assembled with vasm
and run in Hatari (below), the rest is from the texts.

| Chapter | Subject | Files worth opening |
|---|---|---|
| `README.TXT`, `NOTES.TXT` | the `$70` vector (VBL), conventions | - |
| `SCROLLER.001` | 32-pixel 4-plane scrollers: pixel by pixel, byte by byte, `MOVEP`, then `MOVEM` from the screen of 2 frames ago | `SCROLL_4.DOC`, `SCROLL_4.S` |
| `SINE_WAV.002` | big sprite distorted line by line with a sine table, pre-shifting | `SINE_1.DOC` |
| `TIMINGS.003` | VBL / HBL / MFP timers, top border, bottom border, both, scroller in the bottom border | `0_INTRO.DOC` (10 KB, the best text of the set), `1_TOP`, `2_BOT`, `4SCROLL`, `TEST.S` (try timer modes) |
| `BORDERS.004` | cycle synchronisation, right border, left + right, full screen | `1_RIGHT.DOC`, `3_FULL.DOC`, `SYNC.S`, `3_FULL.S` |
| `CHIP_MUS.005` | YM registers, a Mad Max tune recorded as a register stream and packed, sound fade, VU bars | `MUSIC.DOC`, `VU.DOC`, `COMPRES2.S`, `INCLUDES/DE_MUS.S` |
| `SAM_STE.006` | STE DMA samples, chaining | `1_PLAY.DOC`, `2_PLAY.DOC` |
| `SAM_FM.007` | samples through the YM (STF) with a timer, fast version, the full-screen case | `1_PLAY.DOC`, `4_FULLSC.DOC` |
| `SPRITES.008` | masked pre-shifted sprite, "infinite" sprites, big sprite, oval path | `1_SPRITE.DOC` (14 KB), `2_TRAIL.DOC` |
| `FADE.009` | palette fades STF / STE | `FADING.DOC` |
| `ALL.010` | a full-screen demo that puts everything together; pre-computation done during the fade-in | `ALL.DOC`, `ALL.S` |
| `BIGSCROL.011` | whole-screen scrolling (left, right, diagonal) with `MOVEM`; a sequencer made of a list (routine, duration, data) | `BIGSCROL.DOC` (21 KB) |
| `TIME.S` | time measurement macros | - |

The other folders of the author (`68000`, `RAM_DISK`, `fat_file`...) are GEM / disk utilities: nothing for a demo, no FDC code.

### What is worth remembering

- **Timer B sequence** (`TIMINGS.003/0_INTRO.DOC`): stop (`clr.b $fffffa1b`), vector `$120`, enable **and** mask bit 0
  (`$fffffa07`, `$fffffa13`: one alone is not enough), data `$fffffa21`, control 8 = event count (one count a displayed
  line); end of handler `bclr #0,$fffffa0f` + `rte`. Control values 1-7 = delay mode with prescaler 4, 10, 16, 50, 64, 100,
  200; 9-15 = pulse extension. Timer C: only mask it (`bclr #5,$fffffa15`) and restore it; it disturbs any cycle-exact
  code ("flickering every few seconds" on the top border when it is left on) - the same thing met with the part rasters
  of Demomaker.
- **Top border**: in the VBL, all interrupts masked, wait about 14 900 cycles (a `dbra` loop of 1 064 turns on his STE), then
  `eor.b #2,$ffff820a.w` / 8 `nop` / `eor.b #2,$ffff820a.w`. **Bottom border**: Timer B on line 199, the handler waits for
  the next line and does the same switch. No machine detection: the delay is the author's.
- **Synchronising with the beam** (`1_RIGHT.DOC`, `SYNC.S`): wait until the video counter low byte `$ffff8209` is not 0,
  then `sub.w d0,d1` (d1 = 16) and `lsl.w d1,d0`, which lasts 8 + 2n cycles: the classic variable-length shift. His
  sentence "updated every 3 microseconds" is not exact; the principle is right.
- **Full screen** (`3_FULL.S`): per line `move.b d3,(a1)` / `move.b d4,(a1)` (resolution: mono then low = left border),
  90 `nop`, `move.b d4,(a0)` / `move.b d3,(a0)` (60 / 50 Hz = right border), 13 `nop`, the second mono switch
  (`move.b d3,(a1)` / `nop` / `move.b d4,(a1)`), 12 `nop`: **512 cycles** (16 + 360 + 16 + 52 + 20 + 48, counted from the
  source). 227 such lines, then the bottom border switch. Lines are **230 bytes**, of which he sees 192 displayed from byte
  8; the first line stays normal (160 bytes) because the synchronisation takes place in it. Inspired by code of TEX
  modified by Digital Insanity, which "didn't work on my STe". All the processor time is in the `nop`s: any effect goes
  in their place, instruction by instruction with its cycle count.
- **Samples and open borders do not mix on an STF** (`SAM_FM.007/4_FULLSC.DOC`): a Timer A sample interrupt in the middle
  of the Timer B border handler makes the border flicker; masking it distorts the sound. Only solution: everything in
  the VBL code with exact timing. On an STE, use the DMA.
- **Scroller by `MOVEM` from the screen of 2 frames ago** (`SCROLL_4.DOC`): with 2 screens swapped every frame, the
  picture of 2 frames ago is exactly one 16-pixel word to the right of the wanted one, so the body of the scroller is
  copied by whole words with `MOVEM.L` (60 cycles for 12 longs against 144 with `MOVE.L` and 264 with `MOVEP.L`, his
  figures) and only the last word comes from the font (`MOVEP.L`, two bytes of a 32-pixel character a frame). Speed is
  fixed at 8 pixels a frame; needs at least 2 screens. `BIGSCROL.DOC` applies the idea to the whole screen.
- **"Infinite" sprites** (`2_TRAIL.DOC`, effect first seen by him in the ULM megademo): 4 to 6 screens in rotation, the sprite is
  drawn and **never erased**; each screen keeps what it received on its previous turns, so the trail seems to move.
  Costs one sprite a frame whatever the number seen.
- **Chip music as a register stream** (`MUSIC.DOC`): a Mad Max player is run once, the 11 YM registers are recorded every
  frame (more than 40 KB), regrouped by register and packed (control byte: bit 7 = 1 block of n equal bytes, 0 = list of n
  bytes; n = 0 means 128): about 26 KB, and playing costs almost nothing and always the same time (which is what a
  full screen needs). The same idea as the YM formats. The original player writes the YM with a `MOVEM` on
  `$ffff8800-$ffff882f` (register numbers and data interleaved): this uses the mirrors of the YM addresses. Known
  compatibility point, **not verified here**: the Falcon does not mirror these addresses.
- **Samples through the YM** (`SAM_FM.007/1_PLAY.DOC`): unsigned sample byte x 4 into a table of 3 volume bytes + 1
  padding byte (table derived from `PLAYBACK.S` of an ST Format cover disk), written to the three volume registers;
  YM register 7 keeps its top bits ("if this is 0 ... the disk drive stops responding": port A direction).

### Two programs assembled and run (Hatari only, STF TOS 1.04)

- `SPRITES.008/2_TRAIL.S` (infinite sprites, ball 32 x 31, 4 planes): works; 16 500 cycles a frame (10 %), measured;
  4 screens + 12 KB of pre-shifted data = 149 KB. **The `INCLUDES/PRE_SHFT.S` of the archive is not the one of the
  author's `2_TRAIL.PRG`**: it shifts zeros into the mask (black rectangles around the sprite, seen); the program's own
  code (disassembled) has `move.w #$ffff,(a2)+` and `moveq #-1,d3` at those two places, which agrees with his text.
- `TIMINGS.003/4SCROLL.S` (top and bottom borders open + 32-pixel scroller in the bottom border): works in Hatari;
  26 000 cycles (16 %) in the VBL, measured. Not tried on an STE or on a real machine (delays set by `nop`s).

