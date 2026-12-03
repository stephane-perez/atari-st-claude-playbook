# 16 — Making an ST demo run on every Atari, and saving / restoring the system

Sources: Leonard / Oxygene, *Writing low level stuff on every ATARI* (15/08/2004; an HTML backup was
supplied by the owner, the original site `leonard.oxg.free.fr` is not reachable from the cloud
sandbox), the NoExtra framework (`CORE.S`, option `STF_INITS`, "source code from Arnaud Carré" =
Leonard), the DNT Crew `INITHARD.S` / `HARD_SYS.S` and `GO2STE.S`, and Pierre Terdiman's
`EXAMPLE.S` (see `docs/18`). Everything below is **read from those sources and that article**; the
Demomaker-specific part at the end says what was run in Hatari.

## 1. Detect the machine (do it first, a boot sector is a good place)

Cookie jar: pointer in `$5A0`; list of (id.l, value.l) pairs ended by id 0. **A TOS without a cookie
jar is an old STF** (TOS 1.04 has none; TOS 1.62 on STE has one).

| Cookie | Value | Machine |
|---|---|---|
| `_MCH` | `$0000xxxx` (or no cookie jar) | STF / STFM |
| `_MCH` | `$00010000` | STE |
| `_MCH` | `$00010010` (bit 4 of the long) | Mega STE |
| `_MCH` | `$0002xxxx` | TT |
| `_MCH` | `$0003xxxx` | Falcon |
| `CT60` | any | Falcon CT60 (68060 accelerator) |

Another STE test without cookies (NoExtra `CORE.S`, `TEST_STE`): wait for a VBL, write a byte to
`$FF8209` (video counter, low byte), read it back: it only sticks on an STE-class machine.

## 2. Video

- ST / STE / Mega STE: `clr.b $FF8260` (low resolution) and `move.b #2,$FF820A` (50 Hz), after a
  VBL wait. On a US/60 Hz machine the demo otherwise runs at 60 Hz.
- TT: use the ROM through XBIOS `Setscreen(-1,-1,0)` (low resolution) instead of the registers.
- Falcon / CT60: ask the monitor first (XBIOS `$59`, Falcon only: 1 or 3 = RGB, else VGA), then load
  a 320 x 200 50 Hz register set: `$FF8282 $FF8286 $FF828A $FF82A2 $FF82A6 $FF82AA` (longs),
  `$FF820A.w`, `$FF82C0.w`, `$FF8266.w`, `$FF8260.b`, `$FF82C2.w`, `$FF8210.w`. Leonard's tables:
  RGB = `$300027 $70229 $1E002A $2710265 $2F0081 $211026B, $0200 $185 $0000 $0000 $0050`;
  VGA = `$170011 $2020E $D0012 $4EB04D1 $3F00F5 $41504E7, $0200 $186 $0000 $0005 $0050`.
- Falcon "STE bus compatibility" (DNT `GO2STE.S`): `move.b #$45,$FF8007` in supervisor mode makes
  the Falcon behave like an STE for the bus (then pick an STE-compatible resolution).

## 3. CPU, caches, memory

- TT / Falcon: switch the caches off (they break self-modifying code and DMA loading):
  `moveq #0,d0` then `movec d0,cacr` (`dc.l $4E7B0002` for an assembler that does not know MOVEC).
  CT60: XBIOS call 160 with parameter 0 / opcode 5 (`clr.w -(a7); move.w #5,-(a7); move.w #160,-(a7);
  trap #14`).
- Mega STE: `clr.b $FF8E21` gives 8 MHz and no cache (the ST speed).
- Falcon: **do not use memory below `$1000`** (the CPU's virtual memory tables live there). On an ST,
  `$100..$2FF` is free (probably `$100..$6FF`).
- 68060 (CT60) has **no MOVEP**: avoid it or use a second code path.
- TT / Falcon sound chip: registers are shadowed; **do not use MOVEM** to write `$FF8800/$FF8802`
  (some music players do): write `$FF8800` (select) and `$FF8802` (data) only.
- Falcon internal speaker: bit 6 of YM register 14 (the register that also selects the floppy
  side); keep it off (`SPEAKER=$6060` OR-ed into the side value).

## 4. Timing and music

The VBL is **not 50 Hz** on TT / Falcon / CT60. Run the music (and anything else tied to 50 Hz) from
a Timer A interrupt: `clr.b $FA19; bset #5,$FA07; bset #5,$FA13; move.b #245,$FA1F;
move.l #timerA,$134; move.b #7,$FA19` (prescale 200, count 245 = 50 Hz). If the demo's main loop
calls the player at full speed on an ST, patch that call with NOPs and only start the interrupt on
the other machines.

## 5. Trackloading

Do not rely on the ST's tight FDC timing: replace the NOPs between FDC commands by a wait routine
(`move.w d0,-(a7); move.w #16-1,d0; .w: dbf d0,.w; move.w (a7)+,d0`), which is slower but works on
faster CPUs.

## 6. Save / restore the system (checklist built from INITHARD, CORE.S and the Terdiman example)

Save **before** touching anything, with interrupts masked (`move #$2700,sr`), restore in the same
spirit, in this order of dependence:

1. Keyboard: pause the IKBD (`$13`) first; resume (`$11`) and **re-enable the mouse (`$08`)** at the
   end; flush the ACIA (`$FFFC00` status / `$FFFC02` data) and empty the BIOS key buffer; clear the
   Shift/Alt/Ctrl state (`Kbshift`) so the desktop does not see a stuck Alt. INITHARD resets the
   ACIA (`$03` then `$96` = interrupts on, or `$16` = off) and sends the IKBD soft reset (`$80,$01`).
2. Video: `$FF820A` (sync), `$FF8260` (resolution), base address (`$FF8201/03/0D`), STE `$FF8265`
   (hscroll) and `$FF820F` (line width), the 16 palette words. Restore the screen address and rez
   through `Setscreen` (XBIOS 5) and finish with `Vsync` (XBIOS 37).
3. YM2149: save the 15 registers (`$FF8800` select, read back), silence it (volumes 0, mixer
   `$27`/`$3F`, ports `$FF`), restore the registers at exit.
4. MFP (`$FFFA01..$FFFA2F`): GPIP, AER, DDR, IERA/IERB, IPRA/IPRB, ISRA/ISRB, IMRA/IMRB, VR (set `$40`
   = software end-of-interrupt mode while you work), timer control (TACR, TBCR, TCDCR) **and the
   timer data registers** (TADR..TDDR). The data registers cannot be read back reliably while a timer
   runs: INITHARD stops each timer, waits for the counter to wrap to 1 and reads it (the "TxDR
   trick"). If you cannot, restore the standard TOS values.
5. Vectors: `$68` HBL, `$70` VBL, `$110` Timer D, `$114` Timer C (the 200 Hz system tick), `$118`
   ACIA, `$120` Timer B, `$134` Timer A; INITHARD saves the whole blocks `$60-$7F`, `$100-$11F`,
   `$120-$13F`. `$484` (conterm: key click / repeat / bell) is a byte: clear bits 0-2 during the demo.
6. Exceptions: replace `$08..$24` (bus error ... trace) with your own handlers during development;
   INITHARD stores the registers at `$200` and loops on a colour flash (a "pseudo colorshock") so a
   crash is visible and diagnosable; restore the originals at exit.
7. Sound and DMA: stop sample playback (`$FF8901`), restore the LMC1992 volumes if you changed them.
8. After an overscan or a sync change: a **Shifter reset** (toggle `$FF8260` 1 -> 0 and the sync
   `$FF820A` 0 -> 2 several times across a couple of VBLs) puts the video back on track.
9. Changing resolution/frequency live: do it **in sync with the beam** (INITHARD's `ChangeResol`
   copies the ROM method with Timer B counting 240 lines and waiting for a quiet period) or you
   can corrupt the bitplanes of an ST.

CPU meter used by the frameworks (same idea as Demomaker's Alternate key): colour 0 is changed while
the main loop works, so the coloured band at the top of the screen is the time used; NoExtra's
`CORE.S` does it with the Alt scancode `$38` read directly from `$FFFC02`.

## 7. Verified in Hatari (Demomaker, 2026-12)

Only the items below were run; the rest of this file is from the sources.
- Video forced to 50 Hz after `Setscreen`, `Kbshift` for Alt, IKBD mouse off / on, conterm bits,
  masking Timer C/D with restore: STF (TOS 1.04) and STE (TOS 1.62): see `atari-dck2/docs/`.
- Cookie `_MCH` detection: STE (TOS 1.62) and STF (TOS 1.04, no cookie jar).
- Mega STE / TT / Falcon: see the "Compatibility" section of `atari-dck2/docs/architecture.md` for
  what was actually run.
