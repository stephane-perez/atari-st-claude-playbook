; BXWORLD.PRG, 1 MB version - a BX3D-style world for the Atari ST and STE (docs/21).
; An island pre-rendered from 32 camera angles is stored as maps of 8x8 tiles
; sharing one library. The screen is a window of 40 x 25 tiles on the current
; view; it follows the hero by steps of 16 pixels (8 lines): the picture already
; on screen is copied 16 pixels further into the other screen and only the new
; edge is drawn. The hero and the coins are real 3D points: projected by tables,
; scaled, hidden behind the scenery (one depth per cell).
; Idea: Benj Edwards' BX3D for the NES (bxfoundry.com/bx3d).
;
; Build: make (render.c -> pack_world.py --lite -> route.py -> this file), or
;   vasmm68k_mot -Ftos -tos-flags=1 -no-opt -nosym -I<dir of WORLD.BIN and demo.i> -o BXWORLD.PRG world.s
; Machine: ST, STE or Mega STE with 1 MB, colour monitor. Not for TT or Falcon.
; No hardware scrolling is used; the BLiTTER draws the sprites on an STE.
;
; Memory: the maps and depths of the 32 views and the hero's sprites are packed
; (LZ4); one view and one group of 4 sprites are unpacked at a time.
;
; Keys: arrows or joystick (port 1) walk, Space or fire jump,
;       F1 / F2 turn the camera, Esc quit. D on the title screen: the demo.
;
; Options (-D...): SCRIPT starts the demo at once and waits for no key, DUMP writes
; DUMP.BIN at the end (test_world.py); NOBLIT never uses the BLiTTER;
; NOHUD, NOCOIN, NOSPR, NOOCC, NOREST leave a part out, to measure what it costs.

VERSION macro
        dc.b    "0.1.0"
        endm

COLS    equ     96                      ; cells in a view (must match WORLD.BIN)
ROWS    equ     50
CELLS   equ     COLS*ROWS
WCOLS   equ     40                      ; cells on the screen
WROWS   equ     25
WCELLS  equ     WCOLS*WROWS
STRIDE  equ     160                     ; bytes per screen line
SCRSIZE equ     32000
SCRW    equ     320
SCRH    equ     200

SPEED   equ     3932                    ; walk: 3 units per second, 16.16 per VBL
GRAV    equ     524                     ; 20 units / s2
JUMPV   equ     9809                    ; jump: 1.4 units high
STEPUP  equ     26214                   ; highest step walked up: 0.4 unit
CAMWAIT equ     4                       ; steps between two camera angles - 1 (a full picture takes 4 to 5 VBLs)
MARGIN  equ     3                       ; scenery hides the hero when nearer by 0.6 unit

; header of WORLD.BIN
H_COLS  equ     4
H_ROWS  equ     6
H_HALFW equ     14
H_TOP   equ     16
H_CAMY  equ     18
H_X     equ     20
H_Z     equ     22
H_PAL   equ     24
H_SINCOS equ    56
H_SCALE equ     60
H_SIZE  equ     64
H_DEPTH equ     68
H_HEIGHT equ    72
H_MAPS  equ     76
H_COVER equ     80
H_TILES equ     84
H_SPR   equ     88
H_SHAD  equ     92
H_COIN  equ     96
H_HUD   equ     100
H_CLIST equ     104
MAXC    equ     14                      ; coins at most
S_REC   equ     0                       ; a slot: sprite record or 0,
S_X     equ     4                       ; top left pixel,
S_Y     equ     6
S_RECT  equ     8                       ; x0, y0, x1, y1 in cells
SLOT    equ     16
NSLOT   equ     MAXC+2
HS      equ     MAXC*SLOT               ; the hero's slot
US      equ     (MAXC+1)*SLOT           ; the counter's

        section text

; A tile is 8 rows of 4 bytes (bitplanes 0-3): movep.l puts one row in the bitmap.
; A tile number is 12 bits: a byte in one table (a2), half a byte in another (a5).
TILE    macro                           ; \1 = 0 (left half of the word) or 1
        moveq   #0,d7
        ifeq    \1
        move.b  (a5),d7
        lsr.b   #4,d7
        else
        move.b  (a5)+,d7
        and.b   #15,d7
        endc
        lsl.w   #8,d7
        move.b  (a2)+,d7
        cmp.w   (a4)+,d7
        beq.s   .same\@
        move.w  d7,-2(a4)
        lsl.l   #5,d7
        lea     (a3,d7.l),a0
        movem.l (a0)+,d0-d3
        movep.l d0,\1(a1)
        movep.l d1,STRIDE+\1(a1)
        movep.l d2,2*STRIDE+\1(a1)
        movep.l d3,3*STRIDE+\1(a1)
        movem.l (a0)+,d0-d3
        movep.l d0,4*STRIDE+\1(a1)
        movep.l d1,5*STRIDE+\1(a1)
        movep.l d2,6*STRIDE+\1(a1)
        movep.l d3,7*STRIDE+\1(a1)
.same\@:
        endm


start:  move.l  4(sp),a0
        move.l  #$100+bss_end-start,d0
        lea     stack_top,sp
        move.l  d0,-(sp)
        move.l  a0,-(sp)
        clr.w   -(sp)
        move.w  #$4a,-(sp)              ; Mshrink
        trap    #1
        lea     12(sp),sp

        clr.l   -(sp)
        move.w  #$20,-(sp)              ; Super
        trap    #1
        addq.l  #6,sp
        move.l  d0,old_ssp
        move.b  $484.w,old_conterm      ; no key click, no key repeat until the end: a key still
        and.b   #$fc,$484.w             ; held when the keyboard vector is taken would repeat for ever

        lea     world,a6                ; a6 = data, for the whole program
        sf      blit
        move.l  $5a0.w,d0               ; cookie jar: none, or _MCH 0 = ST; 1 = STE, Mega STE
        beq.s   .st
        move.l  d0,a0
.cookie:
        move.l  (a0)+,d0
        beq.s   .st
        move.l  (a0)+,d1
        cmp.l   #"_MCH",d0
        bne.s   .cookie
        swap    d1
        tst.w   d1
        beq.s   .st
        cmp.w   #1,d1
        bne     not_ste                 ; TT, Falcon
        ifnd    NOBLIT
        st      blit                    ; every STE has the BLiTTER
        endc
.st:
        move.w  #4,-(sp)                ; Getrez: colour monitor only
        trap    #14
        addq.l  #2,sp
        cmp.w   #2,d0
        bhs     not_ste
        cmp.l   #"BXW2",(a6)
        bne     not_ste
        cmp.w   #COLS,H_COLS(a6)
        bne     not_ste
        cmp.w   #ROWS,H_ROWS(a6)
        bne     not_ste

        pea     ikbd_off(pc)            ; mouse off: only keys and joystick packets come
        clr.w   -(sp)
        move.w  #25,-(sp)               ; Ikbdws
        trap    #14
        addq.l  #8,sp
        st      mouse_off
        pea     msg_title(pc)
        bsr     print
        ifnd    SCRIPT
        bsr     waitkey
        swap    d0
        cmp.b   #$20,d0                 ; D: the demo plays the recorded route
        seq     demo
        else
        st      demo
        endc

        lea     shown,a0                ; nothing drawn yet in either screen
        move.w  #2*WCELLS-1,d0
.inv:   move.w  #$ffff,(a0)+
        dbra    d0,.inv
        move.w  #-1,valid
        move.w  #-1,valid+6
        move.w  #-1,c_view
        move.w  #-1,vm_view
        move.w  #-1,spr_g
        move.w  #150,hud_t
        ifd     NOHUD
        clr.w   hud_t
        endc
        move.l  #scr0+255,d0            ; two screens 64 KB apart: one byte of the video
        clr.b   d0                      ; address tells them apart, so a flip is one write
        move.l  d0,bufp
        add.l   #$10000,d0
        move.l  d0,bufp+4

        move.w  H_X(a6),d0              ; hero at his starting point, on the ground
        ext.l   d0
        asl.l   #8,d0
        move.l  d0,hx
        move.w  H_Z(a6),d0
        ext.l   d0
        asl.l   #8,d0
        move.l  d0,hz
        move.l  hx,d0
        move.l  hz,d1
        bsr     ground
        move.l  d0,hy
        st      onground
        move.w  #16,heading

        move.l  H_CLIST(a6),a2          ; the coins: all there, 0.15 unit above the ground
        add.l   a6,a2
        move.w  (a2)+,d7
        move.w  d7,ncoins
        ifd     NOCOIN
        clr.w   ncoins
        endc
        subq.w  #1,d7
        lea     coin_on,a3
        lea     coin_y,a4
.coin:  st      (a3)+
        move.w  (a2)+,d0
        move.w  (a2)+,d1
        ext.l   d0
        ext.l   d1
        asl.l   #8,d0
        asl.l   #8,d1
        bsr     ground
        add.l   #9830,d0
        move.l  d0,(a4)+
        dbra    d7,.coin
        move.l  #script,script_p
        clr.w   script_n

        move.w  #$2700,sr               ; save the hardware state, take the two vectors
        lea     $ffff8240.w,a0
        lea     old_pal,a1
        moveq   #15,d0
.sp:    move.w  (a0)+,(a1)+
        dbra    d0,.sp
        move.b  $ffff8201.w,old_vid
        move.b  $ffff8203.w,old_vid+1
        move.b  $ffff8260.w,old_vid+2
        move.l  $70.w,old_vbl
        move.l  $118.w,old_ikbd
        move.l  #vbl,$70.w
        move.l  #ikbd,$118.w
        lea     $ffff8240.w,a0          ; black until the first picture is ready
        moveq   #15,d0
.bl:    clr.w   (a0)+
        dbra    d0,.bl
        move.w  #$2300,sr
        move.l  vblcount,d0             ; low resolution, set just after a VBL
.vs:    cmp.l   vblcount,d0
        beq.s   .vs
        clr.b   $ffff8260.w
        move.b  bufp+2,$ffff8203.w

        bsr     render                  ; first picture, then the colours
        lea     H_PAL(a6),a0
        lea     $ffff8240.w,a1
        moveq   #15,d0
.pal:   move.w  (a0)+,(a1)+
        dbra    d0,.pal
        move.l  vblcount,t_start
        move.l  vblcount,t_last

; ---- main loop -----------------------------------------------------------
loop:   move.l  vblcount,d0             ; one step of the game per VBL elapsed (4 at most)
        move.l  d0,d7
        sub.l   t_last,d7
        move.l  d0,t_last
        cmp.w   #4,d7
        bls.s   .n
        moveq   #4,d7
.n:     tst.w   d7
        bne.s   .step
        moveq   #1,d7
.step:  move.w  d7,-(sp)
        bsr     game
        bsr     collect
        move.w  (sp)+,d7
        subq.w  #1,d7
        bne.s   .step
        bsr     render
        addq.l  #1,n_frames
        tst.b   script_end              ; the demo is over
        bne.s   .out
        tst.b   keys+$01                ; Esc
        beq     loop
.out:

; ---- exit ------------------------------------------------------------------
        move.l  vblcount,d0
        sub.l   t_start,d0
        move.l  d0,n_vbl
        move.w  #$2700,sr
        move.b  #8,$ffff8800.w          ; silence
        clr.b   $ffff8802.w
        move.l  old_vbl,$70.w
        move.l  old_ikbd,$118.w
        move.b  old_vid,$ffff8201.w
        move.b  old_vid+1,$ffff8203.w
        move.b  old_vid+2,$ffff8260.w
        lea     old_pal,a0
        lea     $ffff8240.w,a1
        moveq   #15,d0
.rp:    move.w  (a0)+,(a1)+
        dbra    d0,.rp
        move.w  #$2300,sr
        pea     msg_end1(pc)
        bsr     print
        move.l  n_frames,d0
        bsr     decimal
        pea     msg_end2(pc)
        bsr     print
        move.l  n_vbl,d0
        bsr     decimal
        ifd     DUMP
        clr.w   -(sp)
        pea     dumpname(pc)
        move.w  #$3c,-(sp)              ; Fcreate
        trap    #1
        addq.l  #8,sp
        move.w  d0,d3
        pea     n_frames                ; pictures, VBLs, window, view, bitmap shown
        pea     20.w
        move.w  d3,-(sp)
        move.w  #$40,-(sp)
        trap    #1
        lea     12(sp),sp
        pea     hx                      ; hero x, y, z, vertical speed
        pea     16.w
        move.w  d3,-(sp)
        move.w  #$40,-(sp)
        trap    #1
        lea     12(sp),sp
        pea     coins_got
        pea     2.w
        move.w  d3,-(sp)
        move.w  #$40,-(sp)
        trap    #1
        lea     12(sp),sp
        move.l  bufp,-(sp)
        move.l  #SCRSIZE,-(sp)
        move.w  d3,-(sp)
        move.w  #$40,-(sp)              ; Fwrite
        trap    #1
        lea     12(sp),sp
        move.l  bufp+4,-(sp)
        move.l  #SCRSIZE,-(sp)
        move.w  d3,-(sp)
        move.w  #$40,-(sp)
        trap    #1
        lea     12(sp),sp
        move.w  d3,-(sp)
        move.w  #$3e,-(sp)              ; Fclose
        trap    #1
        addq.l  #4,sp
        endc
        pea     msg_end4(pc)
        bsr     print
        moveq   #0,d0
        move.w  coins_got,d0
        bsr     decimal
        move.l  t_done,d3
        beq.s   .notall
        pea     msg_end5(pc)
        bsr     print
        move.l  d3,d0
        divu    #50,d0
        ext.l   d0
        bsr     decimal
        pea     msg_end6(pc)
        bsr     print
.notall:
        pea     msg_end3(pc)
        bsr     print
.flush: move.w  #2,-(sp)                ; forget keys typed meanwhile
        move.w  #1,-(sp)
        trap    #13
        addq.l  #4,sp
        tst.w   d0
        beq.s   .wk
        move.w  #2,-(sp)
        move.w  #2,-(sp)
        trap    #13
        addq.l  #4,sp
        bra.s   .flush
.wk:
        ifnd    SCRIPT
        bsr     waitkey
        endc
quit:   tst.b   mouse_off
        beq.s   .nom
        pea     ikbd_on(pc)
        clr.w   -(sp)
        move.w  #25,-(sp)               ; Ikbdws: mouse back
        trap    #14
        addq.l  #8,sp
.nom:   move.b  old_conterm,$484.w      ; after the last key: TOS has seen it pressed and released
        move.l  old_ssp,-(sp)
        move.w  #$20,-(sp)              ; back to user mode
        trap    #1
        addq.l  #6,sp
        clr.w   -(sp)
        trap    #1

not_ste:
        pea     msg_ste(pc)
        bsr     print
        bsr     waitkey
        bra.s   quit

; ---- interrupts ------------------------------------------------------------
vbl:    addq.l  #1,vblcount
        move.l  old_vbl,-(sp)           ; then the system's handler
        rts

; Keyboard ACIA: key table (make / break) and joystick 1 state.
ikbd:   movem.l d0-d1/a0,-(sp)
.again: move.b  $fffffc00.w,d0
        btst    #0,d0
        beq.s   .midi
        moveq   #0,d0
        move.b  $fffffc02.w,d0
        tst.b   pkt_left
        beq.s   .head
        subq.b  #1,pkt_left             ; inside a packet: keep the joystick 1 byte
        tst.b   pkt_joy
        beq.s   .midi
        move.b  d0,joy1
        sf      pkt_joy
        bra.s   .midi
.head:  cmp.b   #$f6,d0
        blo.s   .key
        lea     pkt_len-$f6(pc),a0
        move.b  (a0,d0.w),pkt_left
        cmp.b   #$ff,d0
        seq     pkt_joy
        bra.s   .midi
.key:   lea     keys,a0
        bclr    #7,d0
        seq     d1                      ; d1 = $ff for a press, 0 for a release
        move.b  d1,(a0,d0.w)
.midi:  move.b  $fffffc04.w,d1          ; the MIDI ACIA shares the interrupt: empty it
        btst    #0,d1
        beq.s   .done
        move.b  $fffffc06.w,d1
.done:  btst    #4,$fffffa01.w          ; still asserted: another byte came
        beq.s   .again
        bclr    #6,$fffffa11.w
        movem.l (sp)+,d0-d1/a0
        rte
pkt_len: dc.b   7,5,2,2,2,2,6,2,1,1     ; bytes following $F6..$FF
        even

; ---- the game: one VBL of time ------------------------------------------------
game:   tst.b   demo                    ; demo: the keys come from the recorded route
        beq     .sc9
        subq.w  #1,script_n
        bpl     .sc9
        move.l  script_p,a0
        move.w  (a0)+,d0                ; steps, keys
        bne.s   .sc1
        st      script_end
        rts
.sc1:   subq.w  #1,d0
        move.w  d0,script_n
        move.w  (a0)+,d0
        move.l  a0,script_p
        lea     keys,a0
        lea     script_k,a1
        moveq   #6,d1
.sc2:   moveq   #0,d2
        move.b  (a1)+,d2
        lsr.w   #1,d0
        scs     (a0,d2.w)
        dbra    d1,.sc2
.sc9:
        tst.w   camcool                 ; camera
        beq.s   .cam
        subq.w  #1,camcool
        bra.s   .move
.cam:   tst.b   keys+$3b                ; F1
        beq.s   .f2
        subq.w  #1,view
        move.w  #CAMWAIT,camcool
.f2:    tst.b   keys+$3c                ; F2
        beq.s   .cw
        addq.w  #1,view
        move.w  #CAMWAIT,camcool
.cw:    and.w   #31,view

.move:  moveq   #4,d0                   ; stick: 3 * (dy + 1) + dx + 1
        move.b  joy1,d1
        tst.b   keys+$48
        bne.s   .up
        btst    #0,d1
        beq.s   .nup
.up:    subq.w  #3,d0
.nup:   tst.b   keys+$50
        bne.s   .dn
        btst    #1,d1
        beq.s   .ndn
.dn:    addq.w  #3,d0
.ndn:   tst.b   keys+$4b
        bne.s   .lf
        btst    #2,d1
        beq.s   .nlf
.lf:    subq.w  #1,d0
.nlf:   tst.b   keys+$4d
        bne.s   .rt
        btst    #3,d1
        beq.s   .nrt
.rt:    addq.w  #1,d0
.nrt:   move.b  stickdir(pc,d0.w),d0
        bmi     game_fall               ; centred
        ext.w   d0
        neg.w   d0
        add.w   view,d0
        add.w   #16,d0
        and.w   #31,d0
        move.w  d0,heading
        addq.w  #1,walktick
        move.l  H_SINCOS(a6),a0
        add.l   a6,a0
        lsl.w   #2,d0
        move.w  (a0,d0.w),d2            ; sin
        move.w  2(a0,d0.w),d3           ; cos
        muls    #SPEED,d2
        asl.l   #2,d2
        swap    d2
        ext.l   d2                      ; dx
        muls    #SPEED,d3
        asl.l   #2,d3
        swap    d3
        ext.l   d3                      ; dz
        move.l  d2,d4                   ; whole move, else along x, else along z
        move.l  d3,d5
        bsr.s   try
        beq.s   game_fall
        moveq   #0,d5
        bsr.s   try
        beq.s   game_fall
        move.l  d3,d5
        moveq   #0,d4
        bsr.s   try
        bra.s   game_fall

stickdir: dc.b  28,0,4,24,-1,8,20,16,12
        even

; d4,d5 = move: accepted (Z set) if the ground a little further is not a wall or a high step
try:    move.l  d4,d0
        asl.l   #2,d0
        add.l   d4,d0
        add.l   hx,d0
        move.l  d5,d1
        asl.l   #2,d1
        add.l   d5,d1
        add.l   hz,d1
        bsr     ground
        bmi.s   .no
        sub.l   hy,d0
        cmp.l   #STEPUP,d0
        bgt.s   .no
        add.l   d4,hx
        add.l   d5,hz
        moveq   #0,d0
        rts
.no:    moveq   #1,d0
        rts

game_fall:
        move.l  hx,d0
        move.l  hz,d1
        bsr     ground
        bpl.s   .g
        move.l  hy,d0                   ; (should not happen: standing in a wall)
.g:     tst.b   onground
        beq.s   .air
        tst.b   keys+$39                ; Space
        bne.s   .jump
        btst    #7,joy1
        bne.s   .jump
        move.l  hy,d1
        sub.l   d0,d1
        cmp.l   #6000,d1                ; the ground drops away: fall
        bgt.s   .drop
        move.l  d0,hy
        rts
.jump:  move.l  #JUMPV,hvy
.drop:  sf      onground
        rts
.air:   sub.l   #GRAV,hvy
        move.l  hy,d1
        add.l   hvy,d1
        cmp.l   d0,d1
        bgt.s   .up
        move.l  d0,d1                   ; landed
        clr.l   hvy
        st      onground
.up:    move.l  d1,hy
        rts

; d0,d1 = x,z (16.16) -> d0 = ground height (16.16), N set for a wall
ground: asr.l   #8,d0
        asr.l   #8,d1
        move.w  d0,d2
        add.w   d0,d0
        add.w   d2,d0
        asr.w   #6,d0
        add.w   #128,d0                 ; column 0..255
        move.w  d1,d2
        add.w   d1,d1
        add.w   d2,d1
        asr.w   #6,d1
        add.w   #128,d1
        lsl.w   #8,d1
        move.b  d0,d1
        move.l  H_HEIGHT(a6),a0
        add.l   a6,a0
        moveq   #0,d0
        move.w  d1,d0
        move.b  (a0,d0.l),d1
        cmp.b   #255,d1
        beq.s   .wall
        moveq   #0,d0
        move.b  d1,d0
        moveq   #11,d1
        lsl.l   d1,d0
        sub.l   #32768,d0
        moveq   #0,d1                   ; N clear
        rts
.wall:  moveq   #-1,d0
        rts

; ---- one picture -----------------------------------------------------------------
render: move.w  cur,d0                  ; draw in the screen that is not displayed
        eor.w   #1,d0
        move.w  d0,back
        lsl.w   #2,d0
        lea     bufp,a0
        move.l  (a0,d0.w),buf
        lea     shown,a0
        tst.w   back
        beq.s   .s0
        lea     2*WCELLS(a0),a0
.s0:    move.l  a0,shownp
        move.w  back,d0
        mulu    #6,d0
        add.l   #valid,d0
        move.l  d0,validp
        move.w  back,d0                 ; what the sprites left there
        mulu    #NSLOT*SLOT,d0
        add.l   #slots,d0
        move.l  d0,slotp
        bsr     getview                 ; map and depths of the view, unpacked

; the hero in this view: column, rows of his feet and of the ground below, depth
        move.l  hx,d0
        move.l  hz,d1
        bsr     proj
        move.w  d2,h_sx
        move.w  d0,h_vi
        move.w  d6,h_scale
        move.l  hy,d0
        bsr     projy
        move.w  d0,h_sy
        move.l  hx,d0
        move.l  hz,d1
        bsr     ground
        bpl.s   .gok
        move.l  hy,d0
.gok:   move.l  d0,h_gy
        bsr     projy
        move.w  d0,h_sg

; the window follows the hero by steps of 16 pixels and 8 lines (at once when far)
        move.w  h_sx,d0
        sub.w   #SCRW/2,d0
        bpl.s   .w0
        moveq   #0,d0
.w0:    cmp.w   #COLS*8-SCRW,d0
        ble.s   .w1
        move.w  #COLS*8-SCRW,d0
.w1:    move.w  d0,d1
        sub.w   wx,d1
        cmp.w   #48,d1
        bgt.s   .wsnap
        cmp.w   #-48,d1
        blt.s   .wsnap
        cmp.w   #24,d1
        blt.s   .wl
        add.w   #16,wx
        bra.s   .wv
.wl:    cmp.w   #-24,d1
        bgt.s   .wv
        sub.w   #16,wx
        bra.s   .wv
.wsnap: addq.w  #8,d0
        and.w   #$fff0,d0
        move.w  d0,wx
.wv:    move.w  h_sg,d0
        sub.w   #125,d0
        bpl.s   .w2
        moveq   #0,d0
.w2:    cmp.w   #ROWS*8-SCRH,d0
        ble.s   .w3
        move.w  #ROWS*8-SCRH,d0
.w3:    move.w  d0,d1
        sub.w   wy,d1
        cmp.w   #32,d1
        bgt.s   .vsnap
        cmp.w   #-32,d1
        blt.s   .vsnap
        cmp.w   #12,d1
        blt.s   .vl
        addq.w  #8,wy
        bra.s   .wdone
.vl:    cmp.w   #-12,d1
        bgt.s   .wdone
        subq.w  #8,wy
        bra.s   .wdone
.vsnap: addq.w  #4,d0
        and.w   #$fff8,d0
        move.w  d0,wy
.wdone:

; this screen: still the right view and window? Else the picture on display is
; copied, shifted; if that one shows another view, everything is drawn again
        move.l  validp,a0
        move.w  view,d0
        cmp.w   (a0),d0
        bne.s   .other
        move.l  wx,d0
        cmp.l   2(a0),d0
        beq.s   .same
.other: move.w  cur,d0
        mulu    #6,d0
        lea     valid,a1
        add.w   d0,a1
        move.w  view,d0
        cmp.w   (a1),d0
        bne.s   .fresh
        bsr     shiftcopy
        bra.s   .set
.fresh: bsr     invalidate
.set:   move.l  validp,a0
        move.w  view,(a0)+
        move.l  wx,(a0)
.same:

; what each object will be in this picture, which ones must be drawn again
        bsr     prep_coins
        bsr     prep_hero
        bsr     prep_hud
        bsr     mark_dirty
        ifnd    NOREST
        bsr     restore
        endc

; tiles: after a copy or a new view, every cell that does not hold its tile
        move.b  fullscan,d0
        beq     .scanned
        sf      fullscan
        subq.b  #1,d0
        bne.s   .strips
        moveq   #0,d0
        moveq   #0,d1
        moveq   #WCOLS/2,d2
        moveq   #WROWS,d3
        bsr     scan
        bra     .scanned
.strips:                                ; after a copy: only the edges that came in
        move.w  sdx,d2
        beq.s   .rows
        bmi.s   .sl
        moveq   #WCOLS,d0
        sub.w   d2,d0
        sub.w   d2,d0
        bra.s   .sc
.sl:    neg.w   d2
        moveq   #0,d0
.sc:    moveq   #0,d1
        moveq   #WROWS,d3
        bsr     scan
.rows:  move.w  sdy,d3
        beq.s   .scanned
        bmi.s   .su
        moveq   #WROWS,d1
        sub.w   d3,d1
        bra.s   .sr
.su:    neg.w   d3
        moveq   #0,d1
.sr:    moveq   #0,d0
        moveq   #WCOLS/2,d2
        bsr     scan
.scanned:

; the coins behind the hero, the hero, the coins in front, the counter
        moveq   #0,d0
        bsr     drawcoins
        bsr     drawhero
        moveq   #1,d0
        bsr     drawcoins
        bsr     drawhud

; show it: one byte of the video address, taken by the shifter at the next VBL
.flip:  move.b  buf+1,$ffff8201.w
        move.l  vblcount,d0
.fw:    addq.l  #1,idle
        cmp.l   vblcount,d0
        beq.s   .fw
        move.w  back,cur
        rts

; The screen on display, copied into the other one sdx words and sdy rows of
; cells further, with its cell map and its sprite slots. a1 = its view and window.
shiftcopy:
        move.w  wx,d0
        sub.w   2(a1),d0
        asr.w   #4,d0
        move.w  wy,d1
        sub.w   4(a1),d1
        asr.w   #3,d1
        cmp.w   #-18,d0
        blt     invalidate
        cmp.w   #18,d0
        bgt     invalidate
        cmp.w   #-22,d1
        blt     invalidate
        cmp.w   #22,d1
        bgt     invalidate
        movem.w d0-d1,sdx
        move.b  #2,fullscan
        move.w  d1,d2
        muls    #8*STRIDE,d2
        ext.l   d0
        lsl.l   #3,d0
        add.l   d0,d2                   ; bytes further in the source
        move.w  cur,d3
        lsl.w   #2,d3
        lea     bufp,a0
        move.l  (a0,d3.w),a0
        move.l  buf,a1
        move.l  #SCRSIZE,d3
        tst.l   d2
        bmi.s   .neg
        add.l   d2,a0
        sub.l   d2,d3
        bra.s   .go
.neg:   sub.l   d2,a1
        add.l   d2,d3
.go:    movem.l a5-a6,-(sp)             ; 48 bytes at a time through 12 registers
        divu    #192,d3
        move.l  d3,-(sp)
        move.w  d3,d7
        subq.w  #1,d7
        bmi.s   .tail
.blk:   rept    4
        movem.l (a0)+,d0-d6/a2-a6
        movem.l d0-d6/a2-a6,(a1)
        lea     48(a1),a1
        endr
        dbra    d7,.blk
.tail:  move.l  (sp)+,d3
        swap    d3                      ; what is left, a multiple of 8
        lsr.w   #2,d3
        beq.s   .tend
        subq.w  #1,d3
.t:     move.l  (a0)+,(a1)+
        dbra    d3,.t
.tend:  movem.l (sp)+,a5-a6
.cells: move.w  sdy,d2                  ; the cell map, the same way; $ffff where nothing came
        muls    #WCOLS,d2
        move.w  sdx,d3
        add.w   d3,d3
        add.w   d3,d2
        lea     shown,a0
        tst.w   cur
        beq.s   .f0
        lea     2*WCELLS(a0),a0
.f0:    move.l  shownp,a1
        move.w  #WCELLS,d3
        tst.w   d2
        bmi.s   .sneg
        move.w  d2,d4
        add.w   d4,d4
        add.w   d4,a0
        sub.w   d2,d3
        bsr     .cw
        move.w  d2,d3
        bsr     .fw
        bra.s   .cols
.sneg:  neg.w   d2
        sub.w   d2,d3
        exg     d2,d3
        bsr     .fw
        move.w  d2,d3
        bsr     .cw
.cols:  move.w  sdx,d0                  ; the columns that came from the line below or above
        beq.s   .slots
        bmi.s   .left
        add.w   d0,d0
        moveq   #WCOLS,d1
        sub.w   d0,d1
        bra.s   .fill
.left:  neg.w   d0
        add.w   d0,d0
        moveq   #0,d1
.fill:  move.l  shownp,a1
        add.w   d1,d1
        add.w   d1,a1
        subq.w  #1,d0
        moveq   #WROWS-1,d2
.fr:    move.l  a1,a0
        move.w  d0,d1
.fc:    move.w  #$ffff,(a0)+
        dbra    d1,.fc
        lea     WCOLS*2(a1),a1
        dbra    d2,.fr
.slots: lea     slots,a0
        tst.w   cur
        beq.s   .sl0
        lea     NSLOT*SLOT(a0),a0
.sl0:   move.l  slotp,a1
        moveq   #NSLOT*SLOT/4-1,d0
.sl:    move.l  (a0)+,(a1)+
        dbra    d0,.sl
        rts
.cw:    move.w  d3,d4                   ; d3 words from a0 to a1
        lsr.w   #4,d4
        beq.s   .cw1
        subq.w  #1,d4
.cw8:   rept    8
        move.l  (a0)+,(a1)+
        endr
        dbra    d4,.cw8
.cw1:   and.w   #15,d3
        subq.w  #1,d3
        bmi.s   .cwe
.cwl:   move.w  (a0)+,(a1)+
        dbra    d3,.cwl
.cwe:   rts
.fw:    subq.w  #1,d3                   ; d3 words $ffff at a1
        bmi.s   .fwe
.fwl:   move.w  #$ffff,(a1)+
        dbra    d3,.fwl
.fwe:   rts

; Nothing of this screen can be kept.
invalidate:
        move.b  #1,fullscan
        move.l  shownp,a0
        move.w  #WCELLS-1,d0
.i:     move.w  #$ffff,(a0)+
        dbra    d0,.i
        move.l  slotp,a0
        moveq   #NSLOT-1,d0
.s:     clr.l   (a0)
        lea     SLOT(a0),a0
        dbra    d0,.s
        rts

; The current view: where its map is (low bytes, then high halves) and where
; its depths are; those are unpacked row by row when a sprite needs them.
getview:
        move.w  view,d0
        cmp.w   vm_view,d0
        beq.s   .ok
        move.w  d0,vm_view
        mulu    #CELLS+CELLS/2,d0
        add.l   H_MAPS(a6),d0
        add.l   a6,d0
        move.l  d0,vlo
        add.l   #CELLS,d0
        move.l  d0,vhi
        move.w  view,d0                 ; its depths: no row unpacked yet
        lsl.w   #2,d0
        move.l  H_COVER(a6),a0
        add.l   a6,a0
        move.l  (a0,d0.w),d0
        add.l   a6,d0
        move.l  d0,vcov
        lea     vrows,a0
        moveq   #ROWS-1,d0
.clr:   clr.b   (a0)+
        dbra    d0,.clr
.ok:    rts

; LZ4 block: a0 = packed, a2 = its end, a1 = where to unpack. Uses d0-d2, a3.
lz4:    moveq   #0,d0
        move.b  (a0)+,d0                ; token: literals, match length - 4
        move.w  d0,d1
        lsr.w   #4,d1
        beq.s   .match
        cmp.w   #15,d1
        bne.s   .lit
.ll:    moveq   #0,d2
        move.b  (a0)+,d2
        add.w   d2,d1
        cmp.b   #255,d2
        beq.s   .ll
.lit:   move.w  d1,d2
        lsr.w   #3,d2
        and.w   #7,d1
        add.w   d1,d1
        neg.w   d1
        jmp     .lend(pc,d1.w)
.lblk:  rept    8
        move.b  (a0)+,(a1)+
        endr
.lend:  dbra    d2,.lblk
.match: cmp.l   a2,a0
        bhs.s   .end                    ; the last sequence has no match
        moveq   #0,d2
        move.b  1(a0),d2                ; distance, low byte first
        lsl.w   #8,d2
        move.b  (a0),d2
        addq.l  #2,a0
        move.l  a1,a3
        sub.l   d2,a3
        and.w   #15,d0
        cmp.w   #15,d0
        bne.s   .mc
.ml:    moveq   #0,d2
        move.b  (a0)+,d2
        add.w   d2,d0
        cmp.b   #255,d2
        beq.s   .ml
.mc:    addq.w  #4,d0
        move.w  d0,d2
        lsr.w   #3,d2
        and.w   #7,d0
        add.w   d0,d0
        neg.w   d0
        jmp     .mend(pc,d0.w)
.mblk:  rept    8
        move.b  (a3)+,(a1)+
        endr
.mend:  dbra    d2,.mblk
        bra     lz4
.end:   rts

; d0,d1 = x,z (16.16) -> d2 = column in the view, d0 = depth index 0..2047, d6 = scale
proj:   move.l  H_SINCOS(a6),a0
        add.l   a6,a0
        move.w  view,d2
        lsl.w   #2,d2
        move.w  (a0,d2.w),d4            ; sin
        move.w  2(a0,d2.w),d5           ; cos
        asr.l   #8,d0                   ; x * 256
        asr.l   #8,d1
        move.w  d0,d2
        muls    d5,d2
        move.w  d1,d3
        muls    d4,d3
        sub.l   d3,d2
        asl.l   #2,d2
        swap    d2                      ; u = x cos - z sin (across)
        muls    d4,d0
        muls    d5,d1
        add.l   d1,d0
        asl.l   #2,d0
        swap    d0                      ; v = x sin + z cos (towards the camera)
        asr.w   #2,d0
        add.w   #1024,d0
        bpl.s   .v0
        moveq   #0,d0
.v0:    cmp.w   #2047,d0
        bls.s   .v1
        move.w  #2047,d0
.v1:    move.l  H_SCALE(a6),a0
        add.l   a6,a0
        move.w  d0,d1
        add.w   d1,d1
        move.w  (a0,d1.w),d6            ; scale = 256 F / d
        muls    d6,d2
        swap    d2
        add.w   H_HALFW(a6),d2
        rts

; d0 = height (16.16), d6 = scale -> d0 = row in the view
projy:  asr.l   #8,d0
        neg.w   d0
        add.w   H_CAMY(a6),d0
        muls    d6,d0
        swap    d0
        sub.w   H_TOP(a6),d0
        rts

; The hero touches a coin: it is his.
collect:
        tst.w   hud_t
        beq.s   .t0
        subq.w  #1,hud_t
.t0:    move.l  H_CLIST(a6),a2
        add.l   a6,a2
        move.w  (a2)+,d7
        subq.w  #1,d7
        lea     coin_on,a3
        lea     coin_y,a4
.loop:  tst.b   (a3)
        beq     .next
        move.w  (a2),d0
        ext.l   d0
        asl.l   #8,d0
        sub.l   hx,d0
        bpl.s   .a
        neg.l   d0
.a:     cmp.l   #36000,d0               ; 0.55 unit
        bgt.s   .next
        move.w  2(a2),d0
        ext.l   d0
        asl.l   #8,d0
        sub.l   hz,d0
        bpl.s   .b
        neg.l   d0
.b:     cmp.l   #36000,d0
        bgt.s   .next
        move.l  (a4),d0
        sub.l   hy,d0                   ; coin above his feet by -0.7 .. 1.0
        cmp.l   #65536,d0
        bgt.s   .next
        cmp.l   #-45000,d0
        blt.s   .next
        sf      (a3)
        addq.w  #1,coins_got
        move.w  #150,hud_t              ; the counter shows for 3 seconds
        move.w  coins_got,d0
        move.w  #$60,d1                 ; a higher note for the last one
        move.l  H_CLIST(a6),a0
        add.l   a6,a0
        cmp.w   (a0),d0
        bne.s   .snd
        move.l  vblcount,d0
        sub.l   t_start,d0
        move.l  d0,t_done
        moveq   #$30,d1
.snd:   bsr.s   beep
.next:  addq.l  #1,a3
        addq.l  #4,a4
        addq.l  #4,a2
        dbra    d7,.loop
        rts

; A short note on PSG channel A (d1 = period), fading out with the envelope.
beep:   move.w  sr,-(sp)
        or.w    #$0700,sr
        lea     $ffff8800.w,a0
        move.b  #7,(a0)                 ; mixer: tone A on, noise A off, ports untouched
        move.b  (a0),d0
        and.b   #$fe,d0
        or.b    #$08,d0
        move.b  d0,2(a0)
        clr.b   (a0)
        move.b  d1,2(a0)
        move.b  #1,(a0)
        clr.b   2(a0)
        move.b  #8,(a0)
        move.b  #$10,2(a0)              ; volume by the envelope
        move.b  #11,(a0)
        clr.b   2(a0)
        move.b  #12,(a0)
        move.b  #$14,2(a0)
        move.b  #13,(a0)
        clr.b   2(a0)                   ; shape 0: one decay
        move.w  (sp)+,sr
        rts

; ---- objects -------------------------------------------------------------------
; For each object and each bitmap a slot says what is drawn there: sprite record
; (0 = nothing), top left pixel, block of cells covered. A coin that did not
; change and that nothing else touches is left alone: it is part of the bitmap,
; and the hardware scrolls it with the rest.

; Coins: where they are in this view (kept until the view changes), then what
; each one wants to be in this picture.
prep_coins:
        move.w  view,d0
        cmp.w   c_view,d0
        beq.s   .known
        move.w  d0,c_view
        clr.w   c_i
.proj:  move.w  c_i,d7
        cmp.w   ncoins,d7
        bhs.s   .known
        lsl.w   #2,d7
        move.l  H_CLIST(a6),a2
        add.l   a6,a2
        move.w  2(a2,d7.w),d0
        move.w  4(a2,d7.w),d1
        ext.l   d0
        ext.l   d1
        asl.l   #8,d0
        asl.l   #8,d1
        bsr     proj
        move.w  c_i,d7
        add.w   d7,d7
        lea     c_sxs,a0
        move.w  d2,(a0,d7.w)
        lea     c_vis,a0
        move.w  d0,(a0,d7.w)
        lea     c_scs,a0
        move.w  d6,(a0,d7.w)
        addq.w  #1,c_i
        bra.s   .proj
.known: lea     want,a5
        clr.w   c_i
.loop:  move.w  c_i,d7
        cmp.w   ncoins,d7
        bhs     .end
        clr.l   S_REC(a5)
        lea     coin_on,a0
        tst.b   (a0,d7.w)
        beq     .next
        add.w   d7,d7
        lea     c_sxs,a0
        move.w  (a0,d7.w),d2
        move.w  d2,d3
        sub.w   wx,d3
        cmp.w   #-24,d3
        blt     .next
        cmp.w   #SCRW+24,d3
        bgt     .next
        lea     c_scs,a0
        move.w  (a0,d7.w),d6
        add.w   d7,d7
        lea     coin_y,a0
        move.l  (a0,d7.w),d0
        move.w  c_i,d1                  ; it floats up and down and turns, one step every
        mulu    #5,d1                   ; 8 VBLs, each coin in its own time: they are not
        add.w   vblcount+2,d1           ; all drawn again in the same picture
        lsr.w   #3,d1
        lea     c_ts,a0
        move.w  c_i,d3
        add.w   d3,d3
        tst.b   fullscan                ; (not in a picture that already pays for a copy)
        beq.s   .tnew
        move.w  (a0,d3.w),d1
.tnew:  move.w  d1,(a0,d3.w)
        move.w  d1,c_t
        add.w   d7,d1
        and.w   #15,d1
        cmp.w   #7,d1
        bls.s   .bob
        eor.w   #15,d1
.bob:   mulu    #1000,d1
        add.l   d1,d0
        bsr     projy
        move.w  d0,d1
        sub.w   wy,d0
        cmp.w   #-8,d0
        blt     .next
        cmp.w   #SCRH+48,d0
        bgt     .next
        move.w  c_i,d7
        add.w   d7,d7
        lea     c_vis,a0
        move.w  (a0,d7.w),d0
        move.l  H_SIZE(a6),a0
        add.l   a6,a0
        moveq   #0,d3
        move.b  (a0,d0.w),d3
        lsl.w   #2,d3
        move.w  c_t,d4
        and.w   #3,d4
        add.w   d4,d3
        lsl.w   #2,d3
        move.l  H_COIN(a6),a0
        add.l   a6,a0
        move.l  (a0,d3.w),a0
        add.l   a6,a0
        move.l  a0,S_REC(a5)
        move.w  d2,d0
        sub.w   4(a0),d0
        sub.w   6(a0),d1
        move.w  d0,S_X(a5)
        move.w  d1,S_Y(a5)
        lea     S_RECT(a5),a1
        bsr     rect_init
        bsr     rect_add
.next:  lea     SLOT(a5),a5
        addq.w  #1,c_i
        bra     .loop
.end:   rts

; The hero: size and depth, shadow on dry ground, rows hidden by water, sprite.
prep_hero:
        lea     want+HS,a5
        move.w  h_vi,d0
        move.l  H_SIZE(a6),a0
        add.l   a6,a0
        moveq   #0,d1
        move.b  (a0,d0.w),d1
        move.w  d1,h_size
        move.l  H_DEPTH(a6),a0
        add.l   a6,a0
        move.b  (a0,d0.w),d1
        move.w  d1,h_depth
        lea     S_RECT(a5),a1
        bsr     rect_init
        clr.w   h_clip
        clr.l   h_shrec
        move.l  h_gy,d0
        bpl.s   .dry
        tst.b   onground
        beq     .noshad
        neg.l   d0                      ; standing in water: rows below the surface
        asr.l   #8,d0
        mulu    h_scale,d0
        swap    d0
        move.w  d0,h_clip
        bra     .noshad
.dry:
        move.l  H_SHAD(a6),a0
        add.l   a6,a0
        move.w  h_size,d0
        lsl.w   #3,d0
        move.w  h_sx,d1
        add.w   h_sg,d1
        and.w   #1,d1                   ; pattern locked to the picture, not to the sprite
        lsl.w   #2,d1
        add.w   d1,d0
        move.l  (a0,d0.w),a0
        add.l   a6,a0
        move.w  h_sx,d0
        sub.w   4(a0),d0
        move.w  h_sg,d1
        sub.w   6(a0),d1
        move.l  a0,h_shrec
        move.w  d0,h_shx
        move.w  d1,h_shy
        lea     want+HS+S_RECT,a1
        bsr     rect_add
.noshad:
        move.w  view,d0                 ; which side of the hero the camera sees
        sub.w   heading,d0
        and.w   #31,d0
        addq.w  #2,d0
        lsr.w   #2,d0
        and.w   #7,d0
        moveq   #3,d1                   ; pose: jump, walk 1 / 2, stand
        tst.b   onground
        beq.s   .pose
        moveq   #0,d1
        move.w  walktick,d2
        cmp.w   lasttick,d2
        beq.s   .pose
        move.w  d2,lasttick
        lsr.w   #3,d2
        and.w   #1,d2
        moveq   #1,d1
        add.w   d2,d1
.pose:  lsl.w   #2,d0
        add.w   d1,d0
        move.w  h_size,d1
        lsl.w   #5,d1
        add.w   d1,d0
        move.w  d0,d1                   ; the 4 poses of a size and side are packed together
        lsr.w   #2,d1
        and.w   #3,d0
        cmp.w   spr_g,d1
        beq.s   .have
        move.w  d1,spr_g
        movem.l d0/a5,-(sp)
        lsl.w   #2,d1
        move.l  H_SPR(a6),a0
        add.l   a6,a0
        move.l  4(a0,d1.w),a2
        move.l  (a0,d1.w),a0
        add.l   a6,a0
        add.l   a6,a2
        lea     sprbuf,a1
        bsr     lz4
        movem.l (sp)+,d0/a5
.have:  lsl.w   #2,d0
        lea     sprbuf,a0
        add.l   (a0,d0.w),a0
        move.w  h_sx,d0
        sub.w   4(a0),d0
        move.w  h_sy,d1
        sub.w   6(a0),d1
        move.l  a0,S_REC(a5)
        move.w  d0,S_X(a5)
        move.w  d1,S_Y(a5)
        lea     S_RECT(a5),a1
        bra     rect_add

; The counter, while it shows: top left corner of the window.
prep_hud:
        lea     want+US,a5
        clr.l   S_REC(a5)
        tst.w   hud_t
        beq.s   .none
        moveq   #1,d0
        add.w   coins_got,d0            ; (not an address: only says what is drawn)
        move.l  d0,S_REC(a5)
        move.l  wx,S_X(a5)              ; (window x and y)
        move.w  wx,d0
        lsr.w   #3,d0
        move.w  wx,d2
        add.w   #47,d2
        lsr.w   #3,d2
        cmp.w   #COLS-1,d2
        bls.s   .x
        move.w  #COLS-1,d2
.x:     move.w  wy,d1
        addq.w  #4,d1
        lsr.w   #3,d1
        move.w  wy,d3
        add.w   #20,d3
        lsr.w   #3,d3
        cmp.w   #ROWS-1,d3
        bls.s   .y
        move.w  #ROWS-1,d3
.y:     movem.w d0-d3,S_RECT(a5)
.none:  rts

; Which slots of this screen must be drawn again: the hero always, a coin or the
; counter when it changed or when something drawn again touches it.
mark_dirty:
        lea     dirty,a2
        move.l  slotp,a3
        lea     want,a4
        moveq   #NSLOT-1,d7
.c:     moveq   #0,d0
        move.l  S_REC(a3),d1
        cmp.l   S_REC(a4),d1
        bne.s   .d1
        tst.l   d1
        beq.s   .d0                     ; not there, not wanted
        move.l  S_X(a3),d1
        cmp.l   S_X(a4),d1
        bne.s   .d1
        move.l  S_RECT(a3),d1           ; same place, but more or less of it in the window
        cmp.l   S_RECT(a4),d1
        bne.s   .d1
        move.l  S_RECT+4(a3),d1
        cmp.l   S_RECT+4(a4),d1
        beq.s   .d0
.d1:    moveq   #1,d0
.d0:    move.b  d0,(a2)+
        lea     SLOT(a3),a3
        lea     SLOT(a4),a4
        dbra    d7,.c
        move.b  #1,dirty+MAXC
        move.l  slotp,a3
        lea     dirty,a2
        moveq   #NSLOT-1,d7
.k:     tst.b   (a2)
        bne.s   .kn
        tst.l   S_REC(a3)
        beq.s   .kn
        move.l  slotp,a0                ; against the old and new places of each changed one
        lea     want,a1
        lea     dirty,a4
        moveq   #NSLOT-1,d6
.j:     cmp.b   #1,(a4)+
        bne.s   .jn
        tst.l   S_REC(a0)
        beq.s   .jw
        lea     S_RECT(a0),a5
        bsr.s   isect
        bne.s   .hit
.jw:    tst.l   S_REC(a1)
        beq.s   .jn
        lea     S_RECT(a1),a5
        bsr.s   isect
        bne.s   .hit
.jn:    lea     SLOT(a0),a0
        lea     SLOT(a1),a1
        dbra    d6,.j
        bra.s   .kn
.hit:   move.b  #2,(a2)
.kn:    addq.l  #1,a2
        lea     SLOT(a3),a3
        dbra    d7,.k
        rts

; a5 = block of cells, a3 = slot: NE if they meet
isect:  moveq   #0,d0
        move.w  S_RECT+4(a3),d1
        cmp.w   (a5),d1
        blt.s   .no
        move.w  4(a5),d1
        cmp.w   S_RECT(a3),d1
        blt.s   .no
        move.w  S_RECT+6(a3),d1
        cmp.w   2(a5),d1
        blt.s   .no
        move.w  6(a5),d1
        cmp.w   S_RECT+2(a3),d1
        blt.s   .no
        moveq   #1,d0
.no:    tst.w   d0
        rts

; The scenery comes back where the slots to draw again were.
restore:
        move.l  slotp,a3
        lea     dirty,a2
        moveq   #NSLOT-1,d7
.l:     tst.b   (a2)+
        beq.s   .n
        tst.l   S_REC(a3)
        beq.s   .n
        clr.l   S_REC(a3)
        movem.w S_RECT(a3),d0-d3
        bsr     winclip
        bmi.s   .n
        movem.l d7/a2-a3,-(sp)
        move.w  d1,d4
        mulu    #WCOLS,d4
        add.w   d0,d4
        add.w   d4,d4
        move.l  shownp,a1
        add.w   d4,a1
        sub.w   d0,d2                   ; columns - 1
        sub.w   d1,d3                   ; rows - 1
        move.w  d3,d6
.sr:    move.l  a1,a2
        move.w  d2,d4
.sc:    move.w  #$ffff,(a2)+            ; "not the tile of the map": scan draws it
        dbra    d4,.sc
        lea     WCOLS*2(a1),a1
        dbra    d6,.sr
        add.w   d0,d2                   ; scan takes whole pairs of columns
        and.w   #$fffe,d0
        or.w    #1,d2
        sub.w   d0,d2
        addq.w  #1,d2
        lsr.w   #1,d2
        addq.w  #1,d3
        bsr     scan
        movem.l (sp)+,d7/a2-a3
.n:     lea     SLOT(a3),a3
        dbra    d7,.l
        rts

; d0-d3 = block of cells of the view -> of the screen; N set if none is on it. Uses d4.
winclip:
        move.w  wx,d4
        lsr.w   #3,d4
        sub.w   d4,d0
        sub.w   d4,d2
        move.w  wy,d4
        lsr.w   #3,d4
        sub.w   d4,d1
        sub.w   d4,d3
        tst.w   d0
        bpl.s   .a
        moveq   #0,d0
.a:     tst.w   d1
        bpl.s   .b
        moveq   #0,d1
.b:     cmp.w   #WCOLS-1,d2
        ble.s   .c
        moveq   #WCOLS-1,d2
.c:     cmp.w   #WROWS-1,d3
        ble.s   .d
        moveq   #WROWS-1,d3
.d:     cmp.w   d0,d2
        blt.s   .none
        cmp.w   d1,d3
        blt.s   .none
        moveq   #0,d4
        rts
.none:  moveq   #-1,d4
        rts

; a5 = wanted slot: copied to the bitmap's slot; a0 = record, d0,d1 = pixel
putslot:
        move.l  a5,d0
        sub.l   #want,d0
        move.l  slotp,a1
        add.l   d0,a1
        move.l  (a5),(a1)+
        move.l  4(a5),(a1)+
        move.l  a1,rectp
        move.l  8(a5),(a1)+
        move.l  12(a5),(a1)+
        move.l  S_REC(a5),a0
        move.w  S_X(a5),d0
        move.w  S_Y(a5),d1
        rts

; d0 = 0: the coins behind the hero, 1: those in front (only the ones to draw again)
drawcoins:
        move.w  d0,c_pass
        clr.w   c_i
.l:     move.w  c_i,d7
        cmp.w   ncoins,d7
        bhs     .e
        lea     dirty,a0
        tst.b   (a0,d7.w)
        beq     .n
        move.w  d7,d0
        lsl.w   #4,d0
        lea     want,a5
        add.w   d0,a5
        tst.l   S_REC(a5)
        beq     .n
        add.w   d7,d7
        lea     c_vis,a0
        move.w  (a0,d7.w),d0
        cmp.w   h_vi,d0
        sgt     d1
        and.w   #1,d1
        cmp.w   c_pass,d1
        bne     .n
        move.l  H_DEPTH(a6),a1
        add.l   a6,a1
        moveq   #0,d3
        move.b  (a1,d0.w),d3
        move.w  d3,o_depth
        bsr     putslot
        bsr     sprite
        bsr     occlude
.n:     addq.w  #1,c_i
        bra     .l
.e:     rts

drawhero:
        lea     want+HS,a5
        bsr     putslot
        move.l  h_shrec,d2
        beq.s   .nosh
        move.l  d2,a0
        move.w  h_shx,d0
        move.w  h_shy,d1
        bsr     shadow
        lea     want+HS,a5
        move.l  S_REC(a5),a0
        move.w  S_X(a5),d0
        move.w  S_Y(a5),d1
.nosh:  move.w  h_clip,cliprows
        ifnd    NOSPR
        bsr     sprite
        endc
        clr.w   cliprows
        move.w  h_depth,o_depth
        ifnd    NOOCC
        bra     occlude
        else
        rts
        endc

drawhud:
        lea     want+US,a5
        tst.l   S_REC(a5)
        beq.s   .e
        tst.b   dirty+MAXC+1
        beq.s   .e
        bsr     putslot
        moveq   #0,d0                   ; the coin, then "found / total": both at a multiple
        moveq   #0,d1                   ; of 16 pixels, drawn without any shift
        bsr.s   .one
        move.w  coins_got,d0
        addq.w  #1,d0
        moveq   #16,d1
.one:   lsl.w   #2,d0
        move.l  H_HUD(a6),a0
        add.l   a6,a0
        move.l  (a0,d0.w),a0
        add.l   a6,a0
        move.w  d1,d0
        add.w   wx,d0
        move.w  wy,d1
        addq.w  #4,d1
        sub.w   6(a0),d1
        bra     sprite
.e:     rts

; a1 = block of cells: empty
rect_init:
        move.w  #COLS,(a1)
        move.w  #ROWS,2(a1)
        move.w  #-1,4(a1)
        move.w  #-1,6(a1)
        rts
; a1 = block of cells, extended to hold the sprite a0 at pixel d0,d1 (all kept)
rect_add:
        movem.l d0-d4,-(sp)
        move.w  (a0),d2
        lsl.w   #4,d2
        add.w   d0,d2
        subq.w  #1,d2                   ; last pixel column
        move.w  2(a0),d3
        add.w   d1,d3
        subq.w  #1,d3                   ; last row
        asr.w   #3,d0
        asr.w   #3,d1
        asr.w   #3,d2
        asr.w   #3,d3
        move.w  wx,d4                   ; only what is in the window
        lsr.w   #3,d4
        cmp.w   d4,d0
        bge.s   .a
        move.w  d4,d0
.a:     add.w   #WCOLS-1,d4
        cmp.w   d4,d2
        ble.s   .b
        move.w  d4,d2
.b:     move.w  wy,d4
        lsr.w   #3,d4
        cmp.w   d4,d1
        bge.s   .c
        move.w  d4,d1
.c:     add.w   #WROWS-1,d4
        cmp.w   d4,d3
        ble.s   .d
        move.w  d4,d3
.d:     cmp.w   d0,d2
        blt.s   .h
        cmp.w   d1,d3
        blt.s   .h
        cmp.w   (a1),d0
        bge.s   .e
        move.w  d0,(a1)
.e:     cmp.w   2(a1),d1
        bge.s   .f
        move.w  d1,2(a1)
.f:     cmp.w   4(a1),d2
        ble.s   .g
        move.w  d2,4(a1)
.g:     cmp.w   6(a1),d3
        ble.s   .h
        move.w  d3,6(a1)
.h:     movem.l (sp)+,d0-d4
        rts

; Scenery nearer than the object just drawn: put those tiles back over it.
occlude:
        tst.w   o_depth
        beq     .oend
        move.l  H_TILES(a6),a3
        add.l   a6,a3
        move.l  rectp,a0
        move.w  (a0),d0
        move.w  2(a0),d1
        move.w  4(a0),d2
        move.w  6(a0),d3
        cmp.w   d0,d2
        blt     .oend
        bsr     needrows
        move.l  vlo,a2                  ; map of the view
        lea     vcover,a4               ; its depths
        move.w  d1,d4
        mulu    #COLS,d4
        add.w   d0,d4                   ; first cell
        sub.w   d0,d2                   ; columns - 1
        sub.w   d1,d3                   ; rows - 1
        move.w  d0,d5                   ; first column, on the screen
        move.w  wx,d6
        lsr.w   #3,d6
        sub.w   d6,d5
        move.w  wy,d6
        lsr.w   #3,d6
        sub.w   d6,d1
        move.l  buf,a5
        mulu    #8*STRIDE,d1
        add.l   d1,a5                   ; bitmap line of the row
        move.b  o_depth+1,d7
        subq.b  #MARGIN,d7
.orow:  move.w  d4,-(sp)
        move.w  d5,-(sp)
        move.w  d2,d6
.ocol:  cmp.b   (a4,d4.w),d7            ; hero depth - margin > cell depth: hidden
        bls.s   .onext
        move.w  d4,d0
        lsr.w   #1,d0
        move.l  vhi,a0
        moveq   #0,d1
        move.b  (a0,d0.w),d1
        btst    #0,d4
        bne.s   .odd
        lsr.b   #4,d1
.odd:   and.w   #15,d1
        lsl.w   #8,d1
        move.b  (a2,d4.w),d1
        lsl.l   #5,d1
        lea     (a3,d1.l),a0            ; tile
        move.w  d5,d0
        lsr.w   #1,d0
        lsl.w   #3,d0
        lea     (a5,d0.w),a1
        btst    #0,d5
        beq.s   .oeven
        addq.l  #1,a1
.oeven: movem.l d2-d3,-(sp)
        movem.l (a0)+,d0-d3
        movep.l d0,0(a1)
        movep.l d1,STRIDE(a1)
        movep.l d2,2*STRIDE(a1)
        movep.l d3,3*STRIDE(a1)
        movem.l (a0)+,d0-d3
        movep.l d0,4*STRIDE(a1)
        movep.l d1,5*STRIDE(a1)
        movep.l d2,6*STRIDE(a1)
        movep.l d3,7*STRIDE(a1)
        movem.l (sp)+,d2-d3
.onext: addq.w  #1,d4
        addq.w  #1,d5
        dbra    d6,.ocol
        move.w  (sp)+,d5
        move.w  (sp)+,d4
        add.w   #COLS,d4
        lea     8*STRIDE(a5),a5
        dbra    d3,.orow
.oend:  rts

; Rows d1 to d3 of the depths of the view: unpacked into vcover if not yet there.
; A row is packed as: n < 128: n + 1 bytes follow; else the next byte, n - 126 times.
needrows:
        movem.l d0-d5/a0-a2,-(sp)
        lea     vrows,a2
.row:   tst.b   (a2,d1.w)
        bne.s   .next
        st      (a2,d1.w)
        move.l  vcov,a0
        move.w  d1,d0
        add.w   d0,d0
        add.w   (a0,d0.w),a0            ; the row, packed
        move.w  d1,d0
        mulu    #COLS,d0
        lea     vcover,a1
        add.l   d0,a1
        moveq   #COLS,d0                ; bytes left
.u:     moveq   #0,d4
        move.b  (a0)+,d4
        bmi.s   .run
        sub.w   d4,d0
        subq.w  #1,d0
.lit:   move.b  (a0)+,(a1)+
        dbra    d4,.lit
        bra.s   .chk
.run:   sub.w   #127,d4
        sub.w   d4,d0
        subq.w  #1,d0
        move.b  (a0)+,d5
.rl:    move.b  d5,(a1)+
        dbra    d4,.rl
.chk:   tst.w   d0
        bgt.s   .u
.next:  addq.w  #1,d1
        cmp.w   d3,d1
        ble.s   .row
        movem.l (sp)+,d0-d5/a0-a2
        rts

; Tiles: draws the cells of a block of the screen whose tile number is not the one
; already there. d0 = first column (even), d1 = first row, d2 = pairs of columns, d3 = rows.
scan:   tst.w   d2
        ble     .none
        tst.w   d3
        ble     .none
        move.l  a6,-(sp)
        move.l  H_TILES(a6),a3
        add.l   a6,a3
        move.w  wy,d4
        lsr.w   #3,d4
        add.w   d1,d4
        mulu    #COLS,d4
        move.w  wx,d5
        lsr.w   #3,d5
        add.w   d0,d5
        add.w   d5,d4                   ; cell of the view (even)
        move.l  vlo,a2
        add.w   d4,a2
        lsr.w   #1,d4
        move.l  vhi,a5
        add.w   d4,a5
        move.w  d1,d4
        mulu    #WCOLS,d4
        add.w   d0,d4
        add.w   d4,d4
        move.l  shownp,a4
        add.w   d4,a4
        move.l  buf,a1
        mulu    #8*STRIDE,d1
        add.l   d1,a1
        add.w   d0,d0
        add.w   d0,d0
        add.w   d0,a1                   ; + column / 2 * 8
        move.w  d2,d6
        move.w  d2,d4
        lsl.w   #3,d4
        neg.w   d4
        add.w   #8*STRIDE,d4            ; screen: to the next row of cells
        move.w  #COLS/2,d0
        sub.w   d2,d0
        move.w  d0,-(sp)                ; map, high halves: to the next row
        add.w   d0,d0
        move.w  d0,-(sp)                ; map, low bytes
        moveq   #WCOLS,d0
        sub.w   d2,d0
        sub.w   d2,d0
        add.w   d0,d0
        move.w  d0,a6                   ; cells of the screen: to the next row
        move.w  d3,d5
        subq.w  #1,d5
        subq.w  #1,d6
        move.w  d6,-(sp)
.row:   move.w  (sp),d6
.pair:  TILE    0
        TILE    1
        addq.l  #8,a1
        dbra    d6,.pair
        add.w   d4,a1
        add.w   2(sp),a2
        add.w   4(sp),a5
        add.w   a6,a4
        dbra    d5,.row
        addq.l  #6,sp
        move.l  (sp)+,a6
.none:  rts

; a0 = record, d0,d1 = top left pixel in the view, d6 = bytes per 16-pixel column
; (10: mask and 4 bitplanes, 2: mask only). Cuts what is above and below the
; screen. -> d0 = 0 nothing to draw, 1 all of it is on the screen, 2 it sticks
; out left or right (d2 = first word of the line, may be negative);
; a0 = rows, a1 = screen, d7 = shift, d5 = rows - 1, d4 = words - 1, d3 = line skip.
sprset: sub.w   wx,d0
        sub.w   wy,d1
        move.w  d0,d7
        and.w   #15,d7
        asr.w   #4,d0
        move.w  (a0)+,d4
        move.w  (a0)+,d5
        addq.l  #4,a0
        sub.w   cliprows,d5             ; rows not drawn at the bottom (hero in water)
        ble.s   .out
        tst.w   d1
        bpl.s   .top
        add.w   d1,d5                   ; rows above the screen
        ble.s   .out
        neg.w   d1
        mulu    d4,d1
        mulu    d6,d1
        add.l   d1,a0
        moveq   #0,d1
.top:   move.w  #SCRH,d2
        sub.w   d1,d2
        ble.s   .out
        cmp.w   d2,d5
        ble.s   .bot
        move.w  d2,d5                   ; rows below the screen
.bot:   move.w  d0,d2
        add.w   d4,d2                   ; the word after its last one (touched when shifted)
        blt.s   .out
        cmp.w   #SCRW/16,d0
        bge.s   .out
        mulu    #STRIDE,d1
        move.l  buf,a1
        add.l   d1,a1
        move.w  d0,d1
        asl.w   #3,d1
        add.w   d1,a1
        move.w  d4,d3
        lsl.w   #3,d3
        neg.w   d3
        add.w   #STRIDE,d3
        subq.w  #1,d4
        subq.w  #1,d5
        tst.w   d0
        bmi.s   .clip
        cmp.w   #SCRW/16-1,d2
        bgt.s   .clip
        moveq   #1,d0
        rts
.clip:  move.w  d0,d2
        moveq   #2,d0
        rts
.out:   moveq   #0,d0
        rts

; Masked 16-colour sprite at any pixel. A record holds, per row and per 16-pixel
; column, a mask word and 4 bitplane words.
sprite: moveq   #10,d6
        bsr     sprset
        beq     sprend
        subq.w  #1,d0
        bne     sprclip
        tst.b   blit
        beq     cpuspr
; STE: with the BLiTTER. The source goes 10 bytes forward to stay in the same
; plane. Per bitplane, one job ANDs the mask into the screen and one ORs the
; picture; SKEW shifts, the ENDMASKs keep what is left and right of the sprite.
; HOG mode: the CPU waits (2 400 cycles at most).
        bsr     blitset
        lea     2(a0),a3                ; first bitplane
        moveq   #3,d2
.plane: move.l  a0,$ffff8a24.w          ; source: the mask
        move.l  a1,$ffff8a32.w
        move.w  d5,(a2)                 ; lines
        move.b  #1,$ffff8a3b.w          ; S AND D
        move.b  #$c0,$ffff8a3c.w        ; start, HOG
        move.l  a3,$ffff8a24.w          ; source: this bitplane
        move.l  a1,$ffff8a32.w
        move.w  d5,(a2)
        move.b  #7,$ffff8a3b.w          ; S OR D
        move.b  #$c0,$ffff8a3c.w
        addq.l  #2,a3
        addq.l  #2,a1
        dbra    d2,.plane
sprend: rts

; Shadow: mask only (a black checkerboard), ANDed into the 4 bitplanes
shadow: moveq   #2,d6
        bsr     sprset
        beq.s   sprend
        subq.w  #1,d0
        bne     sprclip
        tst.b   blit
        beq     cpushad
        bsr.s   blitset
        move.b  #1,$ffff8a3b.w          ; S AND D
        moveq   #3,d2
.plane: move.l  a0,$ffff8a24.w
        move.l  a1,$ffff8a32.w
        move.w  d5,(a2)
        move.b  #$c0,$ffff8a3c.w
        addq.l  #2,a1
        dbra    d2,.plane
        rts

; Everything that is the same for all the jobs of a sprite: after sprset, d6 =
; bytes from a source word to the next. Gives d5 = lines, a2 = Y count register.
blitset:
        lea     $ffff8a20.w,a2
        addq.w  #1,d5
        addq.w  #1,d4                   ; words per line
        move.w  d6,(a2)+                ; source X increment
        move.w  d6,(a2)+                ; source Y increment (the last word of a line is not read
        addq.l  #4,a2                   ;   again when shifted: NFSR)
        moveq   #-1,d0
        moveq   #-1,d1
        tst.w   d7
        beq.s   .whole
        lsr.w   d7,d0                   ; ENDMASK 1: right of the shift
        move.w  d0,d1
        not.w   d1                      ; ENDMASK 3: the bits pushed into one more word
        addq.w  #1,d4
        or.w    #$40,d7                 ; NFSR
.whole: move.w  d0,(a2)+
        move.w  #$ffff,(a2)+
        move.w  d1,(a2)+
        move.w  #8,(a2)+                ; destination X increment: next 16 pixels, same plane
        move.w  d4,d0
        subq.w  #1,d0
        lsl.w   #3,d0
        neg.w   d0
        add.w   #STRIDE,d0
        move.w  d0,(a2)+                ; destination Y increment
        addq.l  #4,a2
        move.w  d4,(a2)+                ; X count
        move.b  #2,$ffff8a3a.w          ; HOP: source
        move.b  d7,$ffff8a3d.w          ; SKEW, NFSR
        rts

; ST: with the 68000. Each mask and bitplane word is rotated into two screen words.
cpuspr: moveq   #-1,d6
        tst.w   d7
        beq     .row0
.row:   move.w  d4,d2
.col:   move.w  (a0)+,d0
        cmp.w   d6,d0                   ; nothing in this column: skip it
        bne.s   .draw
        addq.l  #8,a0
        addq.l  #8,a1
        dbra    d2,.col
        bra.s   .next
.draw:  swap    d0
        move.w  d6,d0
        ror.l   d7,d0                   ; mask over two words
        swap    d0
        and.w   d0,(a1)
        and.w   d0,2(a1)
        and.w   d0,4(a1)
        and.w   d0,6(a1)
        swap    d0
        and.w   d0,8(a1)
        and.w   d0,10(a1)
        and.w   d0,12(a1)
        and.w   d0,14(a1)
        rept    4
        moveq   #0,d1
        move.w  (a0)+,d1
        swap    d1
        lsr.l   d7,d1
        or.w    d1,8(a1)
        swap    d1
        or.w    d1,(a1)+
        endr
        dbra    d2,.col
.next:  add.w   d3,a1
        dbra    d5,.row
        rts
.row0:  move.w  d4,d2                   ; at a multiple of 16 pixels: nothing to rotate
.col0:  move.w  (a0)+,d0
        rept    4
        move.w  (a1),d1
        and.w   d0,d1
        or.w    (a0)+,d1
        move.w  d1,(a1)+
        endr
        dbra    d2,.col0
        add.w   d3,a1
        dbra    d5,.row0
        rts

cpushad:
        moveq   #-1,d6
.row:   move.w  d4,d2
.col:   move.w  (a0)+,d0
        swap    d0
        move.w  d6,d0
        ror.l   d7,d0
        swap    d0
        and.w   d0,(a1)+
        and.w   d0,(a1)+
        and.w   d0,(a1)+
        and.w   d0,(a1)+
        swap    d0
        and.w   d0,(a1)
        and.w   d0,2(a1)
        and.w   d0,4(a1)
        and.w   d0,6(a1)
        dbra    d2,.col
        add.w   d3,a1
        dbra    d5,.row
        rts

; A sprite or a shadow that sticks out of the screen, left or right: each of the
; two screen words of a column is written only if it is one of the 20 of the line.
; d2 = first word of the line (after sprset), d6 = 10 or 2.
CLIPPL  macro
        moveq   #0,d0
        move.w  (a0)+,d0
        swap    d0
        lsr.l   d7,d0
        move.w  a3,d1
        cmp.w   #SCRW/16,d1
        bhs.s   .l\@
        swap    d0
        or.w    d0,\1(a1)
        swap    d0
.l\@:   addq.w  #1,d1
        cmp.w   #SCRW/16,d1
        bhs.s   .r\@
        or.w    d0,8+\1(a1)
.r\@:
        endm

sprclip:
        move.w  d2,a2
.row:   move.w  d4,d2
        move.w  a2,a3                   ; word of the line
.col:   move.w  (a0)+,d0
        swap    d0
        move.w  #$ffff,d0
        ror.l   d7,d0                   ; mask over two words
        move.w  a3,d1
        cmp.w   #SCRW/16,d1
        bhs.s   .nol
        swap    d0
        and.w   d0,(a1)
        and.w   d0,2(a1)
        and.w   d0,4(a1)
        and.w   d0,6(a1)
        swap    d0
.nol:   addq.w  #1,d1
        cmp.w   #SCRW/16,d1
        bhs.s   .nor
        and.w   d0,8(a1)
        and.w   d0,10(a1)
        and.w   d0,12(a1)
        and.w   d0,14(a1)
.nor:   cmp.w   #2,d6
        beq     .mask
        CLIPPL  0
        CLIPPL  2
        CLIPPL  4
        CLIPPL  6
.mask:  addq.l  #8,a1
        addq.w  #1,a3
        dbra    d2,.col
        add.w   d3,a1
        dbra    d5,.row
        rts

; ---- text ------------------------------------------------------------------------
print:  move.l  (sp)+,a0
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

decimal:
        lea     numbuf+12,a0
        clr.b   -(a0)
.dig:   move.l  d0,d1
        clr.w   d1
        swap    d1
        divu    #10,d1
        move.w  d1,d2
        move.w  d0,d1
        divu    #10,d1
        move.w  d2,d0
        swap    d0
        move.w  d1,d0
        swap    d1
        add.b   #"0",d1
        move.b  d1,-(a0)
        tst.l   d0
        bne.s   .dig
        move.l  a0,-(sp)
        bsr     print
        rts

; The demo: pairs of words (game steps, keys: bit 0 up, 1 down, 2 left, 3 right,
; 4 jump, 5 F1, 6 F2), ended by 0. Written by route.py from the height map.
script_k: dc.b  $48,$50,$4b,$4d,$39,$3b,$3c,0
        include "demo.i"
ikbd_off: dc.b  $12
ikbd_on:  dc.b  $08
msg_title:
        dc.b    27,"E",27,"f","BXWORLD "
        VERSION
        dc.b    " - a BX3D-style world, 1 MB",13,10,10
        dc.b    "The island is pre-rendered from 32",13,10
        dc.b    "camera angles and stored as 8x8 tiles.",13,10,10
        dc.b    "Arrows / joystick   walk",13,10
        dc.b    "Space / fire        jump",13,10
        dc.b    "F1  F2              turn the camera",13,10
        dc.b    "Esc                 quit",13,10,10
        dc.b    "Find the 8 coins: some are on rocks.",13,10,10
        dc.b    "Idea: BX3D for the NES, Benj Edwards",13,10,10
        dc.b    "Press D for the demo (it plays alone),",13,10
        dc.b    "another key to play...",0
msg_ste:
        dc.b    "BXWORLD "
        VERSION
        dc.b    " needs an ST, STE or",13,10
        dc.b    "Mega STE with a colour monitor.",13,10,0
msg_end1:
        dc.b    27,"E","BXWORLD "
        VERSION
        dc.b    13,10,"pictures shown: ",0
msg_end2:
        dc.b    13,10,"VBLs elapsed:   ",0
dumpname: dc.b "DUMP.BIN",0
msg_end4:
        dc.b    13,10,"Coins found:    ",0
msg_end5:
        dc.b    13,10,"All of them in  ",0
msg_end6:
        dc.b    " s",0
msg_end3:
        dc.b    13,10,"Press a key...",0
        even

        section data
world:  incbin  "WORLD.BIN"
        even

        section bss
old_ssp:   ds.l 1
old_vbl:   ds.l 1
old_ikbd:  ds.l 1
old_pal:   ds.w 16
old_vid:   ds.b 4
old_conterm: ds.b 1
mouse_off: ds.b 1
vblcount:  ds.l 1
t_start:   ds.l 1
t_last:    ds.l 1
n_frames:  ds.l 1                       ; (down to idle: written by the debug dump)
n_vbl:     ds.l 1
wx:        ds.w 1
wy:        ds.w 1
view:      ds.w 1
cur:       ds.w 1
idle:      ds.l 1                       ; turns of the loop that waits for the VBL
flip_adr:  ds.l 1
bufp:      ds.l 2
buf:       ds.l 1
shownp:    ds.l 1
rectp:     ds.l 1
hx:        ds.l 1                       ; hero, 16.16 world units
hy:        ds.l 1
hz:        ds.l 1
hvy:       ds.l 1
slots:     ds.b 2*NSLOT*SLOT            ; what each bitmap holds
want:      ds.b NSLOT*SLOT              ; what this picture wants
slotp:     ds.l 1
h_shrec:   ds.l 1
h_shx:     ds.w 1
h_shy:     ds.w 1
h_clip:    ds.w 1
h_depth:   ds.w 1
ncoins:    ds.w 1
validp:    ds.l 1
valid:     ds.w 2*3                     ; per screen: view, window x and y
sdx:       ds.w 1                       ; shifted copy: words, rows of cells
sdy:       ds.w 1
vm_view:   ds.w 1                       ; view of vlo, vhi, vcov
vcov:      ds.l 1                       ; its depths, packed: 50 words (where each row is), the rows
vlo:       ds.l 1                       ; its map: low bytes of the tile numbers,
vhi:       ds.l 1                       ;   high halves (two cells per byte)
spr_g:     ds.w 1                       ; group of hero sprites unpacked in sprbuf
c_view:    ds.w 1
hud_t:     ds.w 1
c_sxs:     ds.w MAXC                    ; coins in the current view: column, depth index, scale
c_vis:     ds.w MAXC
c_scs:     ds.w MAXC
h_gy:      ds.l 1
t_done:    ds.l 1
coin_y:    ds.l MAXC
coins_got: ds.w 1
c_pass:    ds.w 1
c_i:       ds.w 1
c_t:       ds.w 1
c_ts:      ds.w MAXC
c_sx:      ds.w 1
c_vi:      ds.w 1
o_depth:   ds.w 1
cliprows:  ds.w 1
h_vi:      ds.w 1
h_scale:   ds.w 1
heading:   ds.w 1
camcool:   ds.w 1
walktick:  ds.w 1
lasttick:  ds.w 1
back:      ds.w 1
h_sx:      ds.w 1
h_sy:      ds.w 1
h_sg:      ds.w 1
h_size:    ds.w 1
script_p:  ds.l 1
script_n:  ds.w 1
script_end: ds.b 1
demo:      ds.b 1
flip_req:  ds.b 1
flip_hs:   ds.b 1
flip_off:  ds.b 1
onground:  ds.b 1
joy1:      ds.b 1
pkt_left:  ds.b 1
pkt_joy:   ds.b 1
           even
keys:      ds.b 128
coin_on:   ds.b MAXC
dirty:     ds.b NSLOT
fullscan:  ds.b 1
vrows:     ds.b ROWS                    ; rows of the depths unpacked in vcover
blit:      ds.b 1                       ; STE: the BLiTTER draws the sprites
           even
numbuf:    ds.b 12
; Two screens exactly 64 KB apart; what lies between them is used for the rest.
scr0:      ds.b SCRSIZE+256
vcover:    ds.b CELLS                   ; depths of the current view
sprbuf:    ds.b 8192                    ; the 4 poses of the hero for one size and side
shown:     ds.w 2*WCELLS                ; tile number drawn in each cell of each screen
           ds.b $10000-(SCRSIZE+256)-CELLS-8192-WCELLS*4   ; (the stack: 16 288 bytes)
stack_top:
scr1:      ds.b SCRSIZE+256
bss_end:
