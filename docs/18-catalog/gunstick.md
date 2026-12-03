# Gunstick (ULM) repositories - read in December 2026

Author: **Gunstick / The Fate of ULM (Unlimited Matricks)**, 30+ years of 68000. Source: `github.com/Gunstick/<repo>`,
shallow clones. Licences found in the trees: **autohatari GPLv3, minifull GPL (full text, 35 KB), paradist GPLv2,
checkmate no licence file**. The owner's rule: reuse is welcome, **cite the author**; note that GPL code copied into a
program makes that program GPL-covered (the owner must decide this for a distributed Demomaker).
Everything below is **a reading** of the sources, not a measurement; nothing was run on a real machine.

## 1. autohatari - fast edit/assemble/run loop  (GPLv3, 2021)

`autohatari.sh SRC.s [deps...]` + a `Makefile` rule `.s:` that makes `<name>.tos` with vasm.
- **First start**: Hatari runs normally with the program folder as GEMDOS drive and `AUTO/` empty; after 2.7 s (the
  time TOS needs to reach the AUTO folder) the script sends the "save state" shortcut (`AltGr+k`) with `xdotool`, kills
  Hatari and keeps `.autohatari.sav` as a **boot snapshot taken at the moment AUTO would run**, `bAutoSave = TRUE`.
- **Loop**: `inotifywait` on the sources -> `make` -> copy `NAME.tos` to `AUTO/NAME.prg` -> restore the snapshot -> restart
  Hatari. "Less than one second between source save and running". On assembler error: `zenity` window with the vasm output
  and Hatari is killed (so an old binary is never shown).
- **Debugger from the program** (macro `DEBUGHERE`): `XBIOS Dbmsg` = `trap #14` function 11 with `(word 0, word 5, long 0)`.
  Hatari must be started with `--bios-intercept yes`, then the debugger opens in the terminal at that very instruction.
  **Verified here with Hatari 2.4.1**: with the option the call prints `Dbmsg: 0x0000, 0x0 -> HALT`, opens the debugger
  (`m 0x7000-0x7001` shows memory, `c` returns to the program); **without the option nothing happens** (the call returns).
  Remove the macro from any binary you deliver (what XBIOS 11 does on a real TOS was not checked).
- Not run as a whole (needs `zenity`, a window manager for `xdotool windowmove`, the user's `~/.hatari/hatari.cfg`).

What it adds to our way of working (see `docs/04`): our headless bench already had saved states (`hatari-path memsave`,
`--memstate`) and a fifo; **new** are (a) taking the snapshot automatically at the AUTO-run point, (b) rebuild on file change
(`inotifywait`), (c) `Dbmsg` as a code-level breakpoint. For an interactive desktop session it is the quickest loop known;
for the cloud session (Xvfb, no window to look at) the useful parts are (a) and (c).

## 2. minifull - fullscreen without interrupts  (GPL, ULM 1989 / 2020)

`fulltest.s` (10 KB, one file): a synchronous fullscreen "from one of the first fullscreen routines", extended to
**276 lines** (first line + the two last lines opened). Key points read in the source:
- Enter supervisor with XBIOS 38, `$2700`, saves/restores resolution, IKBD (`$12/$1A`), `$600/$604` "return address and stack"
  convention of the ULM menus; no VBL / Timer interrupt at all: **the main loop is the synchronisation** (`waitvbl_o`
  compares the video counter `$FF8203/$FF8207` with its value, then sync on `$FF8209` with `lsl.l d2,d2`).
- Frame = (placeholder for 4 500 NOP of "VBL code") + top border (60 Hz switch `$FF820A` = 0 then 2) + line 1 with left border
  (`$FF8260` 2 then 0, "HI" switch) + 42..222 lines in `overloop1` + `overloop2` that keeps the 60 Hz switch late so the **lower
  border opens on every line** (old and new GLUE, plus the two bonus lines). Right-border stabiliser uses **MID instead of HI**
  (`RS set 1`; "you will not see a difference in Hatari but only on a real machine").
- Credits an idea of Troed (YouTube talk): the switch back to 50 Hz may come later than the left border opening.
- Constants `overscanlines`, `topborder1stlooptest`, `bgcolors` (colour bars showing where the switches are: very useful to tune).

Compared with our `FX_OVERSCAN` (Evil/DHS "fullscr.st" template with Timer A): minifull needs **no interrupt** (so no clash
with a music player on Timer A/VBL - but it also leaves **no CPU for the music** unless called each frame), gives **+3 lines**
(276 instead of 273) and is shorter. Limits: the whole frame is cycle-counted code (CPU 100 % busy), one frame per call.
**Proposal** (not done, see the summary of the session): a `Plein ecran 276` effect whose `fx_tick` runs one frame of the loop
with `$2700`, with a background/raster pattern from the module; its viability inside the Demomaker sequencer (music IRQ delayed by
one frame) must be measured in Hatari with borders shown and then **tried on a real STF/STE**.

## 3. paradist - Parallax Distorter, fullscreen, 1990  (GPLv2)

`PARADIST.S` (128 KB source), `FULLSCRN.S`, `FULLMEGA.S` (the plain "screen by The Fate of ULM, 1989" fullscreen shell, with the
`$600/$604` menu interface), `includes/` (sine tables, colour tables, `hwscroll.dat`, fonts), `doc/paradist-notes.pdf`
(12 pages of **hand-drawn design sketches**, no text: scans of the line-by-line buffer copying scheme).
What the code does (reading): a fullscreen where **every scanline is individually time-sliced**: per line (512 cycles) it
(1) opens/closes the borders according to a per-line table (`tst.b (a0)+` / `bne links1|mitte|rechts1` choose which of the
border switches happen = line length varies), (2) copies/shifts 20 lines of font data by a per-line shift read from `disttable`
(`distcalcloop` x 4, `do_all`, "call_shifter"), (3) plays a **digitised sound through the YM** (`movep.l d1,$FF8800-512-...(a7)`,
macros `digi1`/`digi2`) (4) updates `$FF8201/03` ("ULM Hardware Scrolling", table `hwscrolldat`, 24 bytes per entry) and the
palette (`hwpalette`). Also an MFP-type detection (`mfp_test`), `$408` exit hook, keyboard disable.
**Reuse for Demomaker: no direct reuse.** Everything is cycle-exact for one STF configuration and uses the CPU fully for the
distorter and the digi; it is a case study for `docs/17`/`docs/12`-style work rather than a module. Ideas worth keeping:
the per-line border-switch table, the hardware-scroll table (`hwscroll.dat`), digi-in-the-line macros.

## 4. checkmate - multi-layer checkerboard, work in progress

Not a demo yet: `Brainstorming.md` (design) + `horiz.s` (benchmark of three horizontal-line routines, with `DEBUGHERE`).
- Idea: 15 layers of checkerboard in the 16 colours, **STE line duplication** so identical lines are not recomputed; the plane
  order trick (layer 1 = plane 0 only, layer 2 = plane 1 ..., then combinations) so big layers write one plane; list of segments
  generated once per VBL, then per scanline pick the colour of each column; estimates 273/20 = 14 px minimum square.
- `horiz.s`: `linealine` (Line-A), `horizline1` (quick and dirty), `horizline2` (**4-plane span, start/end masks from tables
  `startpattern`/`endpattern`, colour = 16 entries x 8 bytes of plane words, middle part `move.l d5,(a0)+ / move.l d6,(a0)+ /
  dbf`**, `n*160` as shifts). `genbitpatterns.py` writes the 137 start/width patterns.
- Reading note (hypothesis, not tested): in `.singlewordline` the mask register used for the data is `d3` (end pattern) where
  `d4` (combined pattern) looks intended; compare with the other two cases before reusing.
- Use for Demomaker: `horizline2` is a clean 4-plane horizontal span routine (could serve `Barres`/Lignes), but the checkerboard
  itself depends on STE line-duplication + generated line lists that do not exist yet in the author's repository.

## Summary of reuse value

| Repo | Value for Demomaker | Action |
|---|---|---|
| autohatari | **High for the workflow** (boot snapshot, auto rebuild, `Dbmsg` breakpoint) | documented in `docs/04`; `Dbmsg` verified |
| minifull | Medium-high: clean interrupt-free 276-line fullscreen | proposal for a new effect, needs real-machine test |
| paradist | Low (study material) | none |
| checkmate | Low-medium (`horizline2` span routine; design notes) | keep as candidate for a checkerboard effect |
