# 3D engines in the public collections: what was read, what is useful for Demomaker

Read in detail (not just catalogued): `Mcoder/3D/` (CLAUDE, JC, OBJETS, PASCAL, VINCENT: ~250 000 lines,
mostly successive versions of the same engine; the latest of each family was read), `Mcoder/demos/FINAL/CALC.S`,
`DRAW17.S`, and Pierre Terdiman's `BLOOD/3D_STUFF`, `BLOOD/MISC3/OBJ_FULL.S`, `BLOOD/MISC4/RT_POLY.S` and
`STARS2.S`, `RISING/FALL/FILL8.S`, `POLYZAP*`, `CUBE_ZAP`, `C_O_G/VARIOUS2/K_STARS.S`, `HC.S`.
Nothing below was assembled or run: it is a reading, not a measurement. Licence: no explicit licence in either
repository (the `DRAWPOL.S` header gives it away "to tweak as you like"); keep credits, do not republish elsewhere.

## 1. Mcoder 3D family (Claude / JC / Vincent / Pascal, 1990-91)

One engine, many versions. **Best self-contained version: `CLAUDE/3DNEW5.S`** (2944 lines; same blocks in
`3D_STRU5`, `3D_CLIP2`, `VINCENT/3DNEW.S`, `PASCAL/3D16.S`). Blocks, with line numbers in `3DNEW5.S`:

| Block | Lines | What it does | Interest |
|---|---|---|---|
| Display list ("threaded code") | 430-1100 | An object is a list of `.W` offsets to the projected points and opcodes (`PY3_/4_/6_/7_` = polygon with back-face test, `...V` = no test, `LINP` = 1-plane line, `SPR_` = sprite, `SPH_` = sphere, `ASM_` = own subroutine, `TST_` = visibility test, `PL12` = mid-point). Each opcode ends with `FSUIV` = `move.l (a2)+,a0 / jmp (a0)`; at load time `RELOCOBJECTS` swaps 4-letter tags for routine addresses (`TABRELOC`). Colour is **stored in the object**, there is **no lighting calculation**: the cube faces keep their colour (our cube fix matches this). | **High**: a data format Demomaker's editor could generate, with face colours and hidden-face flags. |
| Back-face test | 454-473 | 2 `muls` on the projected points (sign of the cross product). | Trivial, same as ours. |
| Edge tables | 1141-1260 | `CALCLINE`: for each edge a **"fill tower"** (`rept NBLINE: move.w xa,(a3)+ / add xb,xa` unrolled) entered by `jmp` at the offset matching the edge height; slope = one `divs` per edge, 16.16 with `addx`; Y clip in the edge set-up; min/max Y kept in two registers; separate left/right tables (one for edges going up, one for down: the 2 tables are the **left and right limits**, no sort of crossings is needed because polygons are **convex**). | **High** (this is what our `fx_poly` approximates with buckets). |
| Span fill | 1350-1900 | 4-plane flat fill (`DRAW16NOTRAME`) and 4-plane **2x2 dithered** fill (`DRAWTRAME16`, 16 colours = 8 patterns x 2 rows); the span is done as left mask (`and/eor`), a jump into a table of `movem.l regs,-(a1)` of 0..18 groups (**right to left**, `FFILLn`), right mask. 1-plane variants (`DRAWONEPLANE`, with/without checker pattern, XOR). Colour tables built at start-up (`CALCCOLORT`, 256 entries x 8 bytes). | **High**: faster than our word loops; gives the "plane 3 transparent" trick. |
| X clipping | 2188-2230 | `INITCLIPPING`: tables of `CLIPSIZE` (4096) entries on each side of the screen with the mask and the offset already computed, so X clipping is free (one table read per edge end). Cost: 2 x CLIPSIZE x 8 bytes. | High, memory cost to check (JC `DRAWPOL.S`: CLIPSIZE 2048). |
| Lines | 470-900 | 1-plane line: unrolled `or.w` loops entered by `jmp` at the right count (two versions, DX>DY and DY>DX) with Y/X clipping in the set-up. | Medium: our wire effect now uses SegmentedLine, whose 16-pixel segments are probably faster; compare before using it. |
| Matrix | 2296-2750 | `CALCPROJ`, three versions selected by `MULS`: **14 muls**, **4 muls** (product-to-sum with a combined sine/cosine table), **0 muls** (tables only). `FINAL/CALC.S` = the 14-mul version alone. | High and cheap to integrate: replaces our `m3d.inc`. |
| Point transform | 2755-2800 | `CALCOBJ`: 9 `muls` + 2 `divs` per point, translation and distance in `a0/a3/a5`. | Same cost as ours; the 0-mul matrix does not help here. |
| Misc | 150-300 | VBL counter of frames/second printed with a precomputed `jmp` table, full-screen clear by generated `movem`. | Debug aid only. |

Other files of the family, by interest:
* `JC/DRAWPOL.S` (665 lines): **the same polygon routine as a documented stand-alone module** ("must be usable as an
  INCBIN"): `INITPOLY` once, then `POLYGONE` with `a6` = points, `d6` = count, `d7` = colour x 8; X=0 at screen
  centre; convex only; 4 planes, no dither. Its header says Claude later wrote "a more compact and faster" one (= `3DNEW5`).
* `JC/POLY10.S` (733 lines): the older "100 random polygons per second, faster than Starglider 2" routine, with a known clipping bug. Skip.
* `OBJETS/OBJETS.S` (1541 lines): a **library of objects** built with macros (`Defobjet`, `Hide`, `Affpoly`, `Init_color`):
  cube, "alliance" logo, dodecahedron, ship, ball, pyramid, cylinder, "cubet", "interphase". The `.GFA` files
  (`SPHERE`, `TETRA`, `POLYEDRE`, `GRILLER`) are the generators; `OBJECT*.BIN` and `*.3D` are binary results (not all `.3D` are present).
* `VINCENT/3DNEW.S` (4053 lines): **multi-object scenes**: per-object matrix, view-point matrix, quicksort of objects by Z
  (optimal sorting networks for 2-5 objects, "440 per VBL"), Z clipping of faces (`FACECLIP`), ellipse, integer
  square root, add/remove objects, collision hooks. Only needed if Demomaker gets scenes with several 3D objects.
* `JC/DEMO41.S`, `M3D.S`, `SCROL3D1-3.S`: the demo program around the engine: **generated line and clear code**
  (`genereline`, `genere_cls`: unrolled clears specialised per plane set), 3D scroller (letters as objects), objects
  (spider, cube, mine, torus, digits, letters). `PASCAL/Z3D.S`: more objects (dodecahedron, icosahedron, glider, pyramids).
  Object data: `DC.W n` points then faces through macros (`INV4 plane,-1,p1..p4`).
* `VINCENT/A.S`: a horizontal-line module (1 plane, dithered, 68000 and 68030 variants) + MFP/keyboard/mouse set-up.

## 2. Mcoder lines (`demos/LINE`, `demos/FINAL/DRAW17.S`, 757 lines)

Successive "fast draw" routines; `DRAW9/DRAW17` = "3rd attempt", works in all cases but handles at most 42 points per
call; clip window 64 pixels left/12 words wide; `a1` = x160 table, `usp` = screen, `a7` = return table (`rts` replaced
by `jmp (a6)`), `d7` = pattern; optional drawing into a memory bit-plane (`DRAW14-16`). **Not worth integrating** next
to SegmentedLine (already in `FX_FLINES` and now `FX_WIRE`): the author's own to-do list (horizontal/vertical specials, DIV for long lines) is
exactly what SegmentedLine does.

## 3. Pierre Terdiman (Zappy / Holocaust, Blood, Choice of Gods, 1991-94)

| Technique | Where | What | Interest |
|---|---|---|---|
| **Multiplication by log/exp tables** | `BLOOD/3D_STUFF/3D_UTIL.S` (`ROTATE`, `PREPA_LOG_EXP`), `STARS2.S`, `COEFF2.3D`, `LOG512.LOG`, `EXP512.EXP` | The rotation matrix coefficients are stored as logs; each product = `move.w (log,x),d3 / add.w (coeff),d3 / move.w (exp,d3),d3` = no `muls`. `STARS2.S`: "about 400 stars per VBL" with it; 3-axis rotation formulas in the comments. | **High** for dot effects (torus, curve, stars): our dot effects use 3 `muls` per coordinate. The tables are data files (`LOG512.LOG`, `EXP512.EXP`) that must be shipped or regenerated. |
| Pre-calculated starfield tables | `C_O_G/VARIOUS2/K_STARS.S` ("F.W", 1992) | Tool that precomputes 3D star tables (200 stars in 1.5 s at speed 8, no rotation); formula `X = Xe/Q, Q = |P|/(|P|+Ze)`; parameters on the stack. | Medium: constant-cost starfield. Needs a table buffer in memory. |
| **Generated-span polygon fill** | `RISING/FALL/FILL8.S` (308 lines, "version 7"), `BLOOD/MISC4/RT_POLY.S` (629 lines), `POLYZAP2-6.S` | At start-up, code is generated for every (shift, width) case: `move.l #mask,d(a0)` or `move.l dX,d(a0)` sequences ended by `jmp (a5)`; a table of 320x16 routine addresses is indexed by the span ends. FILL8: **94 nops per full line = 426 lines/VBL** (author's figure). RT_POLY: 31+58 = 89 nops per span, edge tables for 200 lines, Y clipping, horizontal/vertical edges handled. | Medium-high for raw speed, but large generated code and 4-plane/colour specifics: ask the owner before choosing between this and Mcoder's `movem` fill. |
| Precomputed replay of a 3D object | `BLOOD/MISC3/OBJ_FULL.S`, `OBJET2.S`, `HEARTBAL.S`, `SMALLCUB.S` ("Cheater V5 = 513.6 lines/VBL") | Computes 258 VBL of a rotating object, and from the frame-to-frame **changes** generates code that rewrites only the changed words ("`COD_GEN`"), then replays it ("deltapack"); full-screen top/bottom; 4 planes with plane-priority colour rules ("plane n wins over planes < n"). | Interesting but not for a generic editor: needs a heavy precalculation, memory for the generated code, and works for one chosen object. |
| Hyper-cube / dot cubes | `C_O_G/VARIOUS2/HC.S`, `HC_FULL`, `CUBE_HC3`, `HCZOOM*`, `INVERTED/CUBEDAKO` | 4D hyper-cube and cube meshes drawn with VDI polylines (`CONTRL/PTSIN`) in many files; only a few use own line code. | Low. VDI drawing is slow. |
| Dot/flag effects | `C_O_G/VARIOUS3/FLAG.S` (121 points, 50 positions, precomputed), `RISING/STARS/SPHERES*.S`, `MISC3/S_SPHERE.S` (movep-based sprites) | Pre-computed point paths; dot spheres. | Medium for new "points" effects (flag, sphere); not read to the end. |
| Faces | `RISING/FALL/CUBE_ZAP.S`, `LIGHTSEEDS/CUBES_3D.S` | Back-face test then fill with a per-face plane/colour from the data; same idea as Mcoder. | Same as above. |

## 4. What this means for Demomaker (proposal, to decide with the owner)

1. **Polygon / solid faces** (parts 6 and 8): replace the three self-written files (`fx_poly.s`, `fx_faces.s`) by Mcoder's
   polygon block from `3DNEW5.S` (edge tables with the fill tower + `movem` span fill + clip tables), or the stand-alone
   `JC/DRAWPOL.S`. Adaptation work: PRG/INCBIN entry, screen address, point format (`dc.w x,y` per vertex), palette,
   memory for the clip tables (2 x 2048 x 8 bytes for DRAWPOL; check `CLIPSIZE` 4096 in 3DNEW5), a convex-only warning in the editor.
2. **Rotation / projection** (`m3d.inc`): take `CALCPROJ` from `3DNEW5` (14/4/0-mul versions) and its `CALCOBJ`; or the log/exp
   scheme of Terdiman for dot effects. The two are independent.
3. **Object format**: the 4-letter opcode display list is a good target for the `.DMO` object resource (polygon with colour,
   hidden-face test, line) once the editor can load a model; `OBJETS.S` gives ready objects to start with.
4. **Lines**: keep SegmentedLine (done). Do not integrate Mcoder DRAW*.
5. **Performance problem of parts 2, 6, 8, 10** (2 VBL per tick): unrelated to the routines read here. Still unidentified.
6. **Not worth it for now**: Vincent's multi-object sort, Terdiman's precomputed replay, VDI-based hyper-cubes.

Needs a decision from the owner before any adaptation (Demomaker's rule: routines come from the owner, see `atari-dck2/CLAUDE.md`): which polygon filler to use (Mcoder `movem` fill vs
Terdiman generated spans), and whether memory for the clip tables / generated code is acceptable on a 1 MB STE.


## Result of the integration in Demomaker (December 2026)

- **Mcoder polygon engine + CALCPROJ**: integrated (Polygone, Faces pleines, Fil de fer): Hatari 985 -> 802, 1070 -> 722, 800 -> 400 VBL per 400 images.
- **Zappy (Terdiman) log/exp rotation + `COEFF2.3D` perspective table**: integrated in the dot torus. Pitfalls met: (1) a **zero coefficient added to a
  zero coordinate overflows the log index** (`3*LONG_EXP/2 + 3*LONG_EXP/2` > 32767: replace a zero matrix coefficient by log 0 = 1/256);
  (2) the table needs 31 950 bytes of EXP buffer + 17 KB of data; (3) `ROTATE_ALL` as published has an automodified translation with a
  typo (`ADDI.W #..,D2` after the Y load) - we dropped the translation. Measured (Hatari, 144 points, tick repeated 4 times per frame
  to beat the 1-VBL quantisation): **35-40 ms -> 25-30 ms per image (-25 to -30 %)**; about half of what remains is the dot plot, not the rotation.
