# demOS (Metal Ages / Cybernetics) — catalogue

`git clone --depth 1 https://github.com/jhubrt/demOS` (92 MB). Author J. Hubert alias Metal Ages (Cybernetics), part of
the 1992 code by Krag. **MIT licence** in every source header ("Copyright (c) 2015-2024 J.Hubert"): reuse allowed if the
notice is kept. `EXTERN/` holds third-party code (ARJ depacker by Mr Ni! / TOS-crew, WizzCat, MPP, SDL2): check each.
Read in December 2026 for Demomaker; nothing below is measured (costs are the author's cycle comments or documentation).
Detailed French analysis: `atari-dck2/docs/analyse-demos.md`.

Structure: C (Pure C) + 68000 assembly on a small "system" (`DEMOSDK/`: main / idle threads, state machines, allocators).
The 1992 Relapse screens are stand-alone assembly modules (`modulebootstrap` + init / update / vbl table).
Most Rebirth / BLITZwav / Relapse HD effects need the **blitter** (STE, or STF with blitter); the BLITZwav effects also
need the PCM samples of the BLITSnd player.

| Need | File | Notes |
|---|---|---|
| Floppy loading without stopping the demo | `DEMOSDK/LOAD.S` | FDC driven by interrupts, queue of 3 requests, 2 drives, retries. No blitter. |
| Palette fades with STE 4-bit colours | `DEMOSDK/COLORS.S` (`COL16STST`, `COL164bST`, `COL164b4b`) | 16-step gradients; conversion tables are in `COLORS.C`. |
| Timer B raster op lists (VBL, mid-screen, low border) | `DEMOSDK/RASTERS.S` | generated code. |
| 1-plane frame compression / playback | `DEMOSDK/BITMAP.C` (compressor), `BITMAPEX.S`, `BITMAPE2.S` (opcode and RLE decoders) | animation playback on any ST. |
| 4-voice MOD replay mixed by the blitter + 3 YM voices | `DEMOSDK/BLSZPLAY.S`, docs `DOCS/BLITSnd/` | STE; "less than 18 % of a VBL" (author); needs the PC converter BLSconvert; pre-transposed samples, no portamento. |
| 3D starfield, colour by depth | `FX/STARFILD/STARFILD.S` (3 planes), `STARFI1P.S` (1 plane with trails) | about 120-140 cycles per star from the author's cycle notes (estimate): not faster than Zappy's K_STARS (93 measured). |
| Blitter XOR polygon fill, circle | `FX/VECTOR/VECTOR.S` (`VECcircle` is CPU only), `REBIRTH/SRC/POLYZOOM.S` | display lists prepared in C. |
| Oscilloscope of the YM voices (from PSG registers) and of PCM samples | `FX/SMPLCURV` (assembly templates, code generator in C) | YM mode works with any YM music (SNDH), STF too. |
| Zoomer (horizontal shrink by generated code, Relapse 1992) | `REBIRTH/SRC/FUGIT.S` (`init_zoom`, `zoomer`) | CPU only. |
| Flexi scroller (Krag 1992) | `RELAPSE/SRC/EGYPTIA/EGYPTIA.S` | 30 letters on 6 curves, generated `movem` code, 1 plane; blitter only for the waving background. |
| Shade bobs (rotating, on 13 curves) | `RELAPSE/SRC/SHADE/SHADE.S`, `CURVES.S` | blitter. |
| Blitter plasma | `RELAPSE/SRC/FASTMENU/FASTMENU.S` | blitter. |
| "True colour" slides (palette changed by the blitter during the line) | `REBIRTH/SRC/SLIDES.S` | blitter. |
| Sound-driven screens (10 effects) | `RELAPSE/SRC/GRAFIK_S/GRAFIK_S.S` (3 600 lines) | blitter + DMA sound. |
| Small screens, scrolltexts, top / bottom border | `RELAPSE/SRC/LIQUID`, `CASCADE`, `SPACEF`, `INFO` | CPU, Timer B. |
| Boot-sector intro (3D text + sound, 510 bytes) | `LOVEBYTE/LOVEBOOT.S` | STE or STF with blitter. |
