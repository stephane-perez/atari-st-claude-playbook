; BX3D.PRG - player for the BX3D-style tile codec (docs/21).
; Shows pre-rendered frames stored as maps of 8x8 tiles from one shared
; library (file made by tools/bx3d_pack.py, included below).
; Idea: Benj Edwards' BX3D for the NES (bxfoundry.com/bx3d).
;
; Assembly: vasmm68k_mot -Ftos -tos-flags=1 -no-opt -nosym -I<dir of data.bx3> -o BX3D.PRG bx3d.s
; Machines: any ST/STE/Mega STE/TT/Falcon with a colour monitor, plain 68000 code,
; system calls for the screen (Setscreen), no hardware register touched.
;
; Keys (scancodes): Esc quit, Space pause, Left / Right turn direction,
; Up / Down faster / slower (frame every 1..9 VBL), 1-9 choose the sequence.

VERSION macro
        dc.b    "0.0.1"
        endm

; offsets in the packed file
H_COLS  equ     6
H_ROWS  equ     8
H_X0    equ     10
H_Y0    equ     12
H_NTIL  equ     14
H_NFRM  equ     16
H_NSEQ  equ     18
H_PAL   equ     20
H_SEQ   equ     52

        section text

start:  move.l  4(sp),a0                ; basepage: give back the memory we do not use
        move.l  #$100+stack_top-start,d0 ; (the stack is in our bss)
        lea     stack_top,sp
        move.l  d0,-(sp)
        move.l  a0,-(sp)
        clr.w   -(sp)
        move.w  #$4a,-(sp)              ; Mshrink
        trap    #1
        lea     12(sp),sp

        move.w  #4,-(sp)                ; Getrez
        trap    #14
        addq.l  #2,sp
        move.w  d0,old_rez
        cmp.w   #2,d0
        blo.s   .colour
        pea     msg_mono(pc)            ; monochrome or other mode: not supported
        bsr     print
        bsr     waitkey
        bra     quit
.colour:
        move.w  #2,-(sp)                ; Physbase
        trap    #14
        addq.l  #2,sp
        move.l  d0,old_phys
        move.l  d0,screens
        move.w  #3,-(sp)                ; Logbase
        trap    #14
        addq.l  #2,sp
        move.l  d0,old_log
        lea     old_pal,a3              ; save the 16 colours
        moveq   #0,d3
.getpal:
        move.w  #-1,-(sp)
        move.w  d3,-(sp)
        move.w  #7,-(sp)                ; Setcolor(n,-1) reads
        trap    #14
        addq.l  #6,sp
        move.w  d0,(a3)+
        addq.w  #1,d3
        cmp.w   #16,d3
        bne.s   .getpal

        clr.w   -(sp)                   ; low resolution, same screen
        pea     -1.w
        pea     -1.w
        move.w  #5,-(sp)                ; Setscreen
        trap    #14
        lea     12(sp),sp
        pea     bxdata+H_PAL
        move.w  #6,-(sp)                ; Setpalette (applied at the next VBL)
        trap    #14
        addq.l  #6,sp
        pea     msg_title(pc)
        bsr     print

        move.l  #screen2+255,d0         ; second screen, on a 256-byte boundary
        clr.b   d0
        move.l  d0,screens+4
        move.l  screens,a0              ; copy the text there too
        move.l  d0,a1
        move.w  #32000/4-1,d0
.cpy:   move.l  (a0)+,(a1)+
        dbra    d0,.cpy

        lea     bxdata,a6                ; a6 = packed file, for the whole program
        move.w  H_COLS(a6),d0
        mulu    H_ROWS(a6),d0           ; cells per frame
        move.w  d0,cells
        add.l   d0,d0
        move.l  d0,mapsize              ; bytes per map
        move.w  H_NSEQ(a6),d1
        lsl.w   #2,d1
        lea     H_SEQ(a6,d1.w),a0
        move.l  a0,maps
        move.l  d0,d2
        mulu    H_NFRM(a6),d2           ; maps are < 64 KB per frame, frames < 65536:
        move.w  H_NFRM(a6),d1           ; do the 32-bit product by hand
        swap    d0
        mulu    d1,d0
        swap    d0
        clr.w   d0
        add.l   d2,d0
        add.l   a0,d0
        move.l  d0,tiles
        move.w  H_Y0(a6),d0             ; screen offset of the first cell
        mulu    #8*160,d0
        move.w  H_X0(a6),d1
        lsr.w   #1,d1                   ; cells go by pairs (16 pixels = 8 bytes)
        lsl.w   #3,d1
        add.w   d1,d0
        move.l  d0,winoff

        lea     shown,a0                ; nothing drawn yet on either screen
        move.w  cells,d0
        add.w   d0,d0
        subq.w  #1,d0
.inv:   move.w  #$ffff,(a0)+
        dbra    d0,.inv

        moveq   #0,d0
        bsr     set_seq
        move.w  #1,step
        move.w  #1,period
        bsr     vbl_count
        move.l  d0,t_start
        move.l  d0,t_last

; ---- main loop -----------------------------------------------------------
loop:   move.w  back,d0                 ; draw the frame on the hidden screen
        lsl.w   #2,d0
        lea     screens,a0
        move.l  (a0,d0.w),a1
        add.l   winoff,a1
        lea     shown,a4
        move.w  back,d0
        mulu    cells,d0
        add.l   d0,d0
        add.l   d0,a4
        move.w  frame,d0
        add.w   seq_first,d0
        move.l  mapsize,d1              ; map address = maps + frame * mapsize
        move.l  d1,d2
        swap    d2
        mulu    d0,d2
        swap    d2
        clr.w   d2
        mulu    d0,d1
        add.l   d2,d1
        move.l  maps,a2
        add.l   d1,a2
        bsr     draw

        move.w  back,d0                 ; show it
        lsl.w   #2,d0
        lea     screens,a0
        move.w  #-1,-(sp)
        move.l  (a0,d0.w),-(sp)
        pea     -1.w
        move.w  #5,-(sp)                ; Setscreen(-1, phys, -1): taken at the next VBL
        trap    #14
        lea     12(sp),sp
.wait:  move.w  #37,-(sp)               ; Vsync: the new screen is now displayed
        trap    #14
        addq.l  #2,sp
        bsr     vbl_count               ; no faster than one frame per 'period' VBLs
        move.l  d0,d1
        sub.l   t_last,d1
        cmp.l   period-2,d1             ; (period is the low word of a long)
        blo.s   .wait
        move.l  d0,t_last
        eor.w   #1,back
        addq.l  #1,n_frames

        tst.w   paused
        bne.s   .keys
        move.w  frame,d0                ; next frame of the sequence, either way
        add.w   step,d0
        bpl.s   .pos
        add.w   seq_count,d0
.pos:   cmp.w   seq_count,d0
        blo.s   .ok
        sub.w   seq_count,d0
.ok:    move.w  d0,frame

.keys:  move.w  #2,-(sp)                ; Bconstat(CON)
        move.w  #1,-(sp)
        trap    #13
        addq.l  #4,sp
        tst.w   d0
        beq     loop
        move.w  #2,-(sp)                ; Bconin(CON): scancode in bits 16-23
        move.w  #2,-(sp)
        trap    #13
        addq.l  #4,sp
        swap    d0
        and.w   #$ff,d0
        cmp.w   #$01,d0                 ; Esc
        beq     exit
        cmp.w   #$39,d0                 ; Space
        bne.s   .k1
        eor.w   #1,paused
.k1:    cmp.w   #$4b,d0                 ; Left
        bne.s   .k2
        move.w  #-1,step
.k2:    cmp.w   #$4d,d0                 ; Right
        bne.s   .k3
        move.w  #1,step
.k3:    cmp.w   #$48,d0                 ; Up: faster
        bne.s   .k4
        cmp.w   #1,period
        beq.s   .k4
        subq.w  #1,period
.k4:    cmp.w   #$50,d0                 ; Down: slower
        bne.s   .k5
        cmp.w   #9,period
        beq.s   .k5
        addq.w  #1,period
.k5:    subq.w  #2,d0                   ; keys 1..9 = scancodes 2..10
        cmp.w   H_NSEQ(a6),d0
        bhs     loop
        cmp.w   #9,d0
        bhs     loop
        bsr     set_seq
        bra     loop

; ---- exit: restore, then report the measured speed ------------------------
exit:   bsr     vbl_count
        sub.l   t_start,d0
        move.l  d0,n_vbl
        move.w  old_rez,-(sp)
        move.l  old_phys,-(sp)
        move.l  old_log,-(sp)
        move.w  #5,-(sp)                ; Setscreen
        trap    #14
        lea     12(sp),sp
        pea     old_pal
        move.w  #6,-(sp)                ; Setpalette
        trap    #14
        addq.l  #6,sp
        move.w  #37,-(sp)               ; Vsync
        trap    #14
        addq.l  #2,sp
        pea     msg_end1(pc)
        bsr     print
        move.l  n_frames,d0
        bsr     decimal
        pea     msg_end2(pc)
        bsr     print
        move.l  n_vbl,d0
        bsr     decimal
        pea     msg_end3(pc)
        bsr     print
        bsr     waitkey
quit:   clr.w   -(sp)                   ; Pterm0
        trap    #1

; d0 = sequence number (0..)
set_seq:
        lsl.w   #2,d0
        move.w  H_SEQ(a6,d0.w),seq_first
        move.w  H_SEQ+2(a6,d0.w),seq_count
        clr.w   frame
        rts

; d0 = VBL counter of the system (_frclock, $466), read in supervisor mode
vbl_count:
        pea     .get(pc)
        move.w  #38,-(sp)               ; Supexec
        trap    #14
        addq.l  #6,sp
        move.l  vbl_tmp,d0
        rts
.get:   move.l  $466.w,vbl_tmp
        rts

print:  move.l  (sp)+,a0                ; pea string / bsr print
        move.l  (sp)+,d0
        move.l  a0,-(sp)
        move.l  d0,-(sp)
        move.w  #9,-(sp)                ; Cconws
        trap    #1
        addq.l  #6,sp
        rts

waitkey:
        move.w  #7,-(sp)                ; Crawcin
        trap    #1
        addq.l  #2,sp
        rts

; prints d0 (0..655359999) in decimal
decimal:
        lea     numbuf+12,a0
        clr.b   -(a0)
.dig:   move.l  d0,d1                   ; 32-bit / 10 in two 16-bit divisions
        clr.w   d1
        swap    d1
        divu    #10,d1
        move.w  d1,d2                   ; high quotient
        move.w  d0,d1
        divu    #10,d1
        move.w  d2,d0
        swap    d0
        move.w  d1,d0                   ; quotient
        swap    d1                      ; remainder
        add.b   #"0",d1
        move.b  d1,-(a0)
        tst.l   d0
        bne.s   .dig
        move.l  a0,-(sp)
        bsr     print
        rts

; ---- the codec: copy the tiles whose number changed -----------------------
; a2 = map of the frame, a4 = map of what this screen shows (updated),
; a1 = screen address of the first cell, a6 = file header.
; A tile is 8 rows of 4 bytes (bitplanes 0-3): movep.l puts one row on screen.
TILE    macro                           ; \1 = 0 (left half of the word) or 1
        moveq   #0,d7
        move.w  (a2)+,d7
        cmp.w   (a4)+,d7
        beq.s   .same\@
        move.w  d7,-2(a4)
        lsl.l   #5,d7
        lea     (a3,d7.l),a0
        movem.l (a0)+,d0-d3
        movep.l d0,\1(a1)
        movep.l d1,160+\1(a1)
        movep.l d2,320+\1(a1)
        movep.l d3,480+\1(a1)
        movem.l (a0)+,d0-d3
        movep.l d0,640+\1(a1)
        movep.l d1,800+\1(a1)
        movep.l d2,960+\1(a1)
        movep.l d3,1120+\1(a1)
.same\@:
        endm

draw:   move.l  tiles,a3
        move.w  H_COLS(a6),d6
        lsr.w   #1,d6                   ; pairs of cells per row
        move.w  d6,d4
        lsl.w   #3,d4
        neg.w   d4
        add.w   #8*160,d4               ; to the next row of cells
        move.w  H_ROWS(a6),d5
        subq.w  #1,d5
        subq.w  #1,d6
        move.w  d6,a5
.row:   move.w  a5,d6
.pair:  TILE    0
        TILE    1
        addq.l  #8,a1
        dbra    d6,.pair
        add.w   d4,a1
        dbra    d5,.row
        rts

msg_title:
        dc.b    27,"E",27,"f","BX3D-ST "
        VERSION
        dc.b    "  pre-rendered 3D in tiles",13,10
        dc.b    27,"Y",32+23,32,"Esc quit  Space pause  Arrows dir/speed"
        dc.b    27,"Y",32+24,32,"1-9 sequence  (idea: BX3D, B. Edwards)",0
msg_mono:
        dc.b    "BX3D-ST "
        VERSION
        dc.b    " needs a colour monitor.",13,10,0
msg_end1:
        dc.b    27,"E",27,"e","BX3D-ST "
        VERSION
        dc.b    13,10,"frames shown: ",0
msg_end2:
        dc.b    13,10,"VBLs elapsed: ",0
msg_end3:
        dc.b    13,10,"fps = frames * 50 (or 60) / VBLs",13,10
        dc.b    "Press a key...",0
        even

        section data
bxdata: incbin  "data.bx3"
        even

        section bss
old_phys:  ds.l 1
old_log:   ds.l 1
old_rez:   ds.w 1
old_pal:   ds.w 16
screens:   ds.l 2
maps:      ds.l 1
tiles:     ds.l 1
mapsize:   ds.l 1
winoff:    ds.l 1
t_start:   ds.l 1
t_last:    ds.l 1
n_frames:  ds.l 1
n_vbl:     ds.l 1
vbl_tmp:   ds.l 1
cells:     ds.w 1
back:      ds.w 1
frame:     ds.w 1
step:      ds.w 1
           ds.w 1                       ; high word of period, always 0
period:    ds.w 1
paused:    ds.w 1
seq_first: ds.w 1
seq_count: ds.w 1
numbuf:    ds.b 12
shown:     ds.w 2*40*25                 ; tile numbers on each of the two screens
screen2:   ds.b 32000+256
           ds.l 512
stack_top:
