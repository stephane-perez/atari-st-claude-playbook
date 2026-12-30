# 21 - A module player of our own, based on Hacking Lance 13

**Status: idea noted on 30 December 2026, nothing started.** The goal is a desktop program with a graphical
interface that plays ProTracker modules on an STE, with Hacking Lance 13 as the replay routine. This page holds
what is needed to start without redoing the search. Figures were measured **in Hatari only** unless stated.

## Why this routine

Forty-odd builds of public players were compared for Demomaker (December 2026). Hacking Lance 13 was kept for the
STE: raw `M.K.` modules, no interrupt per sample (one call per VBL), three rates, moderate CPU cost.

| Rate | Work memory (module not included) | CPU, Elekfunk 220 KB: average / worst frame | CPU, Arte 139 KB |
|---|---|---|---|
| 12.5 kHz | 240 000 bytes | 8.8 / 16.3 % | 12.5 / 21.6 % |
| 25 kHz | 296 000 bytes | 12.2 / 22.2 % | 16.6 / 30.4 % |
| 50 kHz | 378 000 bytes | 18.7 / 33.7 % | 22.7 / 38.2 % |

8 MHz, first 15 to 25 seconds of each tune. The load grows when the tune gets busier. The memory column is the
rounded-up limit tested by the adapted source before it starts.

Limits: STE sound DMA only (no STF; not tested on Falcon), 4 channels, 50 Hz tick as adapted (see BPM below).

## Where everything is

| What | Where |
|---|---|
| Original, all versions, author's `Read_me.txt`, worst-case modules | `ggnkua/Atari_ST_Sources` (public), `ASM/Paolo Simoes/Hacking Lance 13/` ; version 13 = `HACKL00I.s` |
| Version cut down to the replay and corrected | `atari-demomaker` (private), `engine/lance/hackl13.s` |
| Working stand-alone players, one per rate (load, play, CPU figures, clean exit) | `atari-demomaker`, `tools/modplay/src/HL13_12.s`, `HL13_25.s`, `HL13_50.s`, with `bench3.i`, `end2.i` ; `tools/modplay/build.sh` |
| Comparison of all players, faults found | `atari-demomaker`, `docs/lecteurs-soundtracks.md` (French) |
| Same routine wrapped by spkr / SMFX (version 12) | `ASM/SMFX/Lance/lancehack.s` in the public collection |

The code itself is **not copied here**: this repository is public and the adapted source is in a private one.

Credits to keep: Lance (Marten Range), original 50 kHz replay, "CardWare" ; Paulo Simoes, Hacking Lance 13,
10 May 2013, "Enjoy it and use it if you want". That sentence is a permission, not a formal licence: ask the
authors before a wide release.

## Interface of the adapted source

Block assembled at a fixed address (`org $80000`), called in supervisor mode:

| Offset | Meaning |
|---|---|
| +0 | init, `d0.w` = 1 (12.5 kHz), 2 (25 kHz), 3 (50 kHz) |
| +4 | exit |
| +8 | play, once per VBL |
| +12 long | module length, written by the caller |
| +16 long | start of the work area; the module is copied there first |
| +20 long | end of the work area |
| +24 word | after init: non zero = not enough memory, not started |

`play` swaps the two buffers, then calls `mt_Paula` (DMA registers), `mt_music` (ProTracker data), `mt_mixer`
(next buffer). A program with a GUI should be made relocatable first: either allocate the block with `Malloc`
and drop the `org`, or check that every reference is PC-relative (not verified).

## Faults already corrected (do not start again from the original without them)

1. **Saturated sound**: when the start program was removed, the swap of the two DMA buffers went with it, and the
   mixer wrote into the buffer being played. The swap is the first thing `play` does.
2. **Crash when memory is short**: the original never tests its allocations. The need is now compared with the
   area before init.

## Useful for the interface

- Position: `bt_SongPos(a4)`, `bt_PatternPos(a4)`, `bt_speed(a4)`, `bt_counter(a4)`; per channel (current note,
  sample, volume, for VU meters): `mt_chan1temp` to `mt_chan4temp`.
- Titles: the module header, 20 bytes at 0, then 31 sample descriptions of 30 bytes, length of the song at `$3B6`,
  order list at `$3B8`, `M.K.` at `$438`, patterns from `$43C`.
- Options present in the source and unused so far: `z_global_volume`, `z_trash_idx` (3 to 32 buffers in advance,
  smooths the peaks; must be fed from the main loop, not from the VBL), `z_bpm_active` / `z_autobpmdetect` (tempo
  of BPM modules), `z_read_skips` (less CPU, lower quality).

## Suggested steps

1. Ask the owner: language of the interface (GEM in C, or 68000 with its own screen), resolutions, playlist or
   file selector only, which display (VU meters, pattern, oscilloscope), working in the background or not.
2. Start from `HL13_25.s` as it is; make the replay block relocatable; check the sound against the MODPLAY build.
3. File selector, play / stop / next, position and titles. Keep the VBL call independent of the interface.
4. Options: rate, global volume, BPM, trash mode.
5. Test on 1 MB STE (TOS 1.62), Mega STE at 8 and 16 MHz with cache (TOS 2.06), then on real machines.

Any demo-like display (oscilloscope, scroller) follows the owner's rule: ask for a community routine first.
