# 23 — Reservoir Gods tools: rg-dis, rg-asm, rg-pack

Free command-line tools for Linux / macOS / Windows, with Atari versions of most of them.
Page: https://rg.atari.org/tools/tos-dev/ (Atari versions), https://rg.atari.org/tools/rg-dis/,
`rg-asm/`, `rg-pack/`, `rg-cc/` (cross versions). Licence of the three tested: MIT or Apache-2.0.
No source repository was found for these versions: they are third-party binaries.

```sh
sh scripts/get-rg-tools.sh     # Linux x64, pinned versions and checksums, into .tools/rg/
```

Tested in January 2027: **rg-asm 0.14.41, rg-dis 0.26.18, rg-pack 0.7.4**. New versions come out
almost daily: redo the round trip below before trusting another one.

## What to use them for

| Need | Use |
|---|---|
| Reassemblable source of a GEMDOS program | **rg-dis + rg-asm** (next section); `tools/m68k_mksrc.py` for a raw memory image |
| Quick reading of a binary: TOS calls, system variables, registers named | `rg-dis PROG.PRG` |
| Cycle count next to each instruction | `rg-dis --annotate cycles PROG.PRG`; per function from a source: `rg-asm --dialect devpac --functions --no-emit x.s` |
| Identify or unpack a packed file, 120 families | `rg-pack inspect F --identify`, `rg-pack unpack F -o OUT`, `rg-pack scan F` |
| Choose a packer for your data | `rg-pack battle-pack --speed --verify F` |
| 68000 depacker source for your program | `rg-pack emit-source --family F --version V --mode data -o X.S` |
| Build a program | **vasm stays the reference** (docs/02) |

## Byte-identical round trip (verified)

```sh
.tools/rg/rg-dis PROG.PRG -o prog.s
.tools/rg/rg-asm --format=prg --strip --dialect devpac --no-opt-size prog.s -o new.prg
cmp PROG.PRG new.prg
```

13 programs, 132 bytes to 329 KB (vasm output, a Devpac program, a demo framework's demo, eight
demos made with a demo maker): **13 whole files identical**, header and relocations included.

- **`--dialect devpac` matters.** With the README's command (no dialect, so the vasm preset), rg-asm
  pads TEXT + DATA to a multiple of 4. The 8 programs of the 13 whose size was not one came out
  2 bytes longer, and their BSS addresses moved.
- An identical file does not prove that code and data are told apart correctly: the shift test and
  the naming work of docs/03 remain to be done before modifying.
- **With vasm**, use `rg-dis --dialect vasm` (the default output is refused: `.cpu`, `.prgflags`…)
  and `-m68030 -no-opt -nosym -tos-flags=0`. The 4 small programs came back identical; the 9 large ones did not:
  - data read as code: 8 to 137 bytes differ, because vasm clears the unused high byte of a byte
    immediate (checked on two programs, where every difference is such a zeroed high byte);
  - one program came out 2 bytes longer (cause not investigated);
  - sources using `MOVEC …,CACR` need their `OPT P=68010` line changed to `P=68030`.

## Packers

### Agreement with `tools/unice.py`

A 224 744-byte program packed by rg-pack as Pack-Ice 2.12, 2.31, 2.34 and 2.40, then unpacked by
`unice.py`: identical each time. In rg-pack, **2.31 and 2.34 already write `ICE!`** and the newer bit
stream, only 2.12 wrote `Ice!`: go by the magic, not by the "2.3x" name used in `docs/03`.

### Depack speed measured in Hatari

STF, TOS 1.04, 64 000 bytes of a demo program, 10 passes, 200 Hz counter, interrupts on, output
compared with the original. Hatari 2.4.1 only, not a real machine.

| Format | Packed | Hatari, per pass | rg-pack's own figure | Depacker |
|---|---|---|---|---|
| RG-SPEED 1.0 | 42 837 | **82 ms** | 77 ms | 488 bytes, CC0 |
| ST1 (ZX1) | 35 034 | 583 ms | 540 ms | 214 bytes, free use, mention "ZX1 through ST1" |
| Pack-Ice 2.40 | 35 673 | 1307 ms | 1159 ms | 360 bytes |

`battle-pack --speed` gave figures 5 to 11 % below the measurement, in the same order. Interrupts explain part
of the gap; why it varies from one depacker to another was not investigated.

### Other data (rg-pack's figures, output verified by rg-pack)

Packed bytes / cycles per byte:

| Format | PI1 picture A (32 034) | PI1 picture B (32 034) | MOD (54 562) |
|---|---|---|---|
| RG-SIZE | 16 139 / 1533 | 11 551 / 1172 | 16 672 / 1092 |
| aPLib | 20 517 / 103 | 16 583 / 92 | 23 548 / 91 |
| Atomik 3.5 | 20 800 / 167 | 17 138 / 150 | 23 504 / 156 |
| ST1 | 21 263 / 74 | 17 320 / 72 | 24 606 / 58 |
| Pack-Ice 2.40 | 21 553 / 164 | 17 723 / 152 | 25 012 / 146 |
| LZ4 | 24 423 / 46 | 20 772 / 45 | 32 935 / 45 |
| RG-SPEED | 25 652 / 10 | 21 535 / 11 | 30 529 / 10 |

**Choice**: ST1 instead of Pack-Ice (slightly smaller, about twice as fast, smaller depacker) when
source and destination can be separate buffers; RG-SPEED to load data while something runs; RG-SIZE only when size rules and a
wait is acceptable (6 s for one picture at 8 MHz). Whole programs: RG-SIZE 97 778, Shrinkler
107 610, UPX 118 558 bytes for a 224 744-byte demo; the packed programs were not run.

All three depackers need **separate input and output buffers** as called here, `a0` = packed data,
`a1` = destination, size returned in `d0`. RG-SPEED needs both addresses even.

## Not tested

rg-cc (C23/C++ compiler; compatibility with AGT unknown), the Atari versions of the tools (announced
for a 512 KB ST), DSP, disk image functions (`.STX` included), decompilers, encryption.
