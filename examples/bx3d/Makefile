# BX3D-ST test program (docs/21): renders the object, packs it, assembles the player.
#   make -C examples/bx3d            -> build/bx3d/BX3D.PRG and bx3d.st (floppy image)
#   make -C examples/bx3d SHAPE=torus FRAMES=64 TILES=2048
ROOT   ?= ../..
VASM   ?= $(ROOT)/.tools/vasm/vasmm68k_mot
OUT    ?= $(ROOT)/build/bx3d
SHAPE  ?= knot
SIZE   ?= 176
FRAMES ?= 120
LIGHT  ?= 40
TILES  ?= 4096

all: $(OUT)/BX3D.PRG $(OUT)/bx3d.st

$(OUT)/frames/done: $(ROOT)/tools/bx3d_render.py
	rm -rf $(OUT)/frames
	python3 $(ROOT)/tools/bx3d_render.py --shape $(SHAPE) --size $(SIZE) --frames $(FRAMES) \
	    --light-frames $(LIGHT) --out $(OUT)/frames
	touch $@

# --y0 1: leaves the title line and the two help lines of the player free
$(OUT)/data.bx3: $(OUT)/frames/done $(ROOT)/tools/bx3d_pack.py
	python3 $(ROOT)/tools/bx3d_pack.py --seq '$(OUT)/frames/rot_*.png' --seq '$(OUT)/frames/light_*.png' \
	    --tiles $(TILES) --y0 1 -o $@ --preview $(OUT)/preview.png

$(OUT)/BX3D.PRG: bx3d.s $(OUT)/data.bx3
	$(VASM) -Ftos -tos-flags=1 -no-opt -nosym -quiet -I$(OUT) -o $@ bx3d.s

$(OUT)/bx3d.st: $(OUT)/BX3D.PRG
	python3 $(ROOT)/tools/mkst.py $@ BX3D $<:BX3D.PRG

clean:
	rm -rf $(OUT)
.PHONY: all clean
