# BXWORLD (docs/21): a BX3D-style world for the STE. Renders the island, packs it,
# plans the demo route, assembles the engine.
#   make -C examples/bx3d-world          -> build/bx3d-world/BXWORLD.PRG (about 1.2 MB)
#   make -C examples/bx3d-world test     -> plays the demo in Hatari (needs tos/TOS162.IMG)
# Needs a C compiler with OpenMP, Python 3 with numpy and Pillow, vasm.
ROOT  ?= ../..
VASM  ?= $(ROOT)/.tools/vasm/vasmm68k_mot
OUT   ?= $(ROOT)/build/bx3d-world
# tiles in the library: 8192 runs on a 2 MB STE with room to spare; 16384 is a little
# sharper and needs 262 KB more (it still starts on a bare 2 MB machine, 35 KB to spare)
TILES ?= 8192
CC    ?= cc

all: $(OUT)/BXWORLD.PRG

$(OUT)/render: render.c scene.h
	mkdir -p $(OUT)
	$(CC) -O3 -ffast-math -fopenmp -Wall -o $@ render.c -lm

# 32 views (colour and depth), height map, hero and coin sprites
$(OUT)/views.rgb: $(OUT)/render
	$(OUT)/render $(OUT)

$(OUT)/WORLD.BIN: $(OUT)/views.rgb pack_world.py scene.h $(ROOT)/tools/bx3d_pack.py
	python3 pack_world.py $(OUT) $@ --tiles $(TILES) --preview $(OUT)/preview.png

# the keys of the demo, from the height map of this very WORLD.BIN
$(OUT)/demo.i: $(OUT)/WORLD.BIN route.py
	python3 route.py $(OUT)/WORLD.BIN -o $@

$(OUT)/BXWORLD.PRG: world.s $(OUT)/WORLD.BIN $(OUT)/demo.i
	$(VASM) -Ftos -tos-flags=1 -no-opt -nosym -quiet -I$(OUT) -o $@ world.s

test: $(OUT)/WORLD.BIN $(OUT)/demo.i
	python3 test_world.py $(OUT)

clean:
	rm -rf $(OUT)
.PHONY: all test clean

# 720 KB floppy image with the program packed by UPX (NRV; not LZMA: minutes at 8 MHz)
floppy: $(OUT)/BXWORLD.PRG
	cp $(OUT)/BXWORLD.PRG $(OUT)/PACKED.PRG
	upx --best -q $(OUT)/PACKED.PRG
	python3 $(ROOT)/tools/mkst.py $(OUT)/BXWORLD.ST BXWORLD $(OUT)/PACKED.PRG:BXWORLD.PRG
.PHONY: floppy
