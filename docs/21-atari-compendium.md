# 21 — The Atari Compendium: page index

*The Atari Compendium*, Scott D. Sanders (Software Development Systems), first revision, foreword
dated April 1994; 842-page PDF made in 2007. The reference for the **operating system calls**
(GEMDOS, BIOS, XBIOS, AES, VDI, Line-A, MiNT, XCONTROL), TOS 1.00 to Falcon TOS 4, with a C and an
assembly binding for each call, plus a memory map. **Use it first for any TOS call.**

Commercial book, page 1 marked "Not for Public Distribution": neither the PDF nor text from it
goes in this repository (rule 5). This page only says where to look.

## Opening it

The owner's private repository holds it: `atari-common-tools/documentation/atari-compendium.pdf`
(SHA-256 `9684dfab…`). It has real text, not scans. **All numbers below are PDF pages**, ready for:

```sh
pdftotext -layout -f 122 -l 124 atari-common-tools/documentation/atari-compendium.pdf -   # Pexec
```

- Tables and prose come out well. **Bit-field figures do not**: the text loses which box each label
  points to. For a register of appendix B, render the page and look at it:
  `pdftoppm -r 110 -f 743 -l 743 -png atari-compendium.pdf page`.
- The book's own index (PDF 831–842) gives printed pages ("3.8"). The offset to the PDF page
  changes inside chapters 2, 3, 4, 6, 7, 8 and 10, so search the page header instead.
- Appendix B sizes: `OB` / `EB` = odd / even byte of the word. `$FF820E` "OB" means `$FF820F`.
- By the author's own account (foreword), **not covered**: timings, pinouts, direct ACSI / SCSI /
  IDE programming, SCC, DSP programming, direct blitter use. See `docs/11`, `docs/16`, `docs/19`.

## Where to find what

| Subject | PDF pages |
|---|---|
| Machines, system software, conventions | 12–19 |
| **GEMDOS**: file system 25, memory 30, processes (basepage, program header) 30, vectors 35, MiNT 35–54 | 24–57 |
| GEMDOS calls, alphabetical | 58–153 |
| **BIOS**: system startup 155, OS header 156, **cookie jar 160–165**, devices 165, media change 166, vectors 169, **XBRA 171** | 154–174 |
| BIOS calls | 175–185 |
| **XBIOS**: video 187, Falcon sound 190, DSP 192, MetaDOS 196, keyboard / mouse 196, disk 197, serial 200, printer 201 | 186–203 |
| XBIOS calls | 204–294 |
| **Hardware**: 680x0 296, FPU 297, cartridges 299, STE / Falcon joypads, paddles, light gun 301–302, **IKBD commands 302–312**, **DMA sound 312–314**, Microwire 314–315, video 316–319 | 295–319 |
| **AES**: applications 322, accessories 325, events 327, resources / objects 331, dialogs 342, menus 343, windows 346, `GEM.CNF` 353 | 320–359 |
| AES calls, by library | 360–463 |
| **VDI**: workstations 465, colour 470, raster forms 471, vectors 472, GDOS variants 473–477, drivers 478 | 464–481 |
| VDI / GDOS calls | 482–625 |
| **Line-A**: variable table 627, font headers 631, calls 634–646 | 626–646 |
| Desktop files (`DESKTOP.INF`, `NEWDESK.INF`) | 647–650 |
| XCONTROL / CPX: structures 653, CPX format 660, calls 663–683 | 651–683 |
| GEM interface guidelines: dialogs 690, menus 697, keyboard equivalents 702 | 684–707 |
| A — call numbers: GEMDOS 709, BIOS 712, XBIOS 713, AES 716, VDI 718 | 708–721 |
| B — **memory map** (next table) | 722–766 |
| C — file formats: `.GEM` 768, `.IMG` 770, `.FNT` 772, `.RSC` 774 | 767–777 |
| D — error codes | 778–779 |
| E — Atari character set; F — IKBD scan codes | 780–787 |
| G — Speedo fonts; H — drag & drop protocol | 788–821 |
| I — YM2149 programming | 822–826 |
| Bibliography; index | 827–842 |

### Memory map (appendix B)

Each entry has one shaded column per machine (ST, Mega ST, STE, Mega STE, TT, Falcon): render the
page to see which machines have a register.

| Addresses | Content | PDF page |
|---|---|---|
| `$000`–`$3FF` | exception, TRAP, MFP vectors | 724–727 |
| `$400`–`$5FF` | system vectors and variables (`$420` on: 728) | 727–736 |
| `$F00000` | Falcon IDE | 737–738 |
| `$FF8000` | memory configuration, Falcon processor control | 739 |
| `$FF8200`–`$FF82C2` | video: sync, line width and palette 740, resolution, scroll, TT mode, SPSHIFT 741, VIDEL 742 | 739–742 |
| `$FF8600` | ACSI / floppy DMA | 743 |
| `$FF8700` | TT SCSI | 744 |
| `$FF8800` | YM2149 | 745 |
| `$FF8900` | DMA sound 746, Microwire 747, Falcon sound matrix and DSP 748–751 | 746–751 |
| `$FF8960` | TT real-time clock | 751 |
| `$FF8A00` | blitter | 752 |
| `$FF8C80` | SCC; System Control Unit | 753–754 |
| `$FF9200` / `$FF9800` | extended joysticks / Falcon palette | 754 / 755 |
| `$FFFA00` | ST MFP | 757–760 |
| `$FFFA40` / `$FFFA80` | 68881 as a peripheral / TT MFP | 761–762 |
| `$FFFC00` | keyboard and MIDI ACIAs; Mega ST clock `$FFFC20` | 763–766 |

## Calls: name, PDF page

Made by a script from the page headings, then compared with the book's own call-number lists
(appendix A), which filled the one gap (`Dsp_BlkHandShake`).

**GEMDOS**

Cauxin 59, Cauxis 59, Cauxos 60, Cauxout 61, Cconin 61, Cconis 62, Cconos 63, Cconout 63, Cconrs
64, Cconws 65, Cnecin 66, Cprnos 66, Cprnout 67, Crawcin 68, Crawio 69, Dclosedir 70, Dcntl 70,
Dcreate 73, Ddelete 74, Dfree 74, Dgetcwd 76, Dgetdrv 76, Dgetpath 77, Dlock 77, Dopendir 78,
Dpathconf 79, Dreaddir 81, Drewinddir 82, Dsetdrv 82, Dsetpath 83, Fattrib 84, Fchmod 85, Fchown
86, Fclose 86, Fcntl 87, Fcreate 93, Fdatime 95, Fdelete 96, Fdup 96, Fforce 97, Fgetchar 98,
Fgetdta 99, Finstat 100, Flink 101, Flock 101, Fmidipipe 102, Fopen 103, Foutstat 105, Fpipe 105,
Fputchar 106, Fread 107, Freadlink 108, Frename 108, Fseek 109, Fselect 110, Fsetdta 111, Fsfirst
111, Fsnext 113, Fsymlink 113, Fwrite 114, Fxattr 115, Maddalt 117, Malloc 118, Mfree 118, Mshrink
119, Mxalloc 120, Pause 121, Pdomain 121, Pexec 122, Pfork 124, Pgetegid 125, Pgeteuid 125,
Pgetgid 126, Pgetpgrp 126, Pgetpid 127, Pgetppid 127, Pgetuid 127, Pkill 128, Pmsg 129, Pnice 130,
Prenice 131, Prusage 131, Psemaphore 132, Psetgid 133, Psetlimit 134, Psetpgrp 135, Psetuid 135,
Psigaction 136, Psigblock 137, Psignal 138, Psigpause 139, Psigpending 139, Psigreturn 140,
Psigsetmask 140, Pterm 141, Pterm0 142, Ptermres 142, Pumask 143, Pusrval 143, Pvfork 144, Pwait
145, Pwait3 145, Pwaitpid 147, Salert 147, Super 148, Sversion 149, Syield 150, Sysconf 150,
Talarm 151, Tgetdate 151, Tgettime 152, Tsetdate 152, Tsettime 153

**BIOS**

Bconin 176, Bconout 177, Bconstat 177, Bcostat 178, Drvmap 179, Getbpb 179, Getmpb 180, Kbshift
181, Mediach 182, Rwabs 183, Setexc 184, Tickcal 185

**XBIOS**

Bconmap 205, Bioskeys 206, Blitmode 207, Buffoper 207, Buffptr 208, Cursconf 209, Dbmsg 210,
Devconnect 211, DMAread 213, DMAwrite 214, Dosound 215, Dsp_Available 216, Dsp_BlkBytes 216,
Dsp_BlkHandShake 217, Dsp_BlkUnpacked 218, Dsp_BlkWords 219, Dsp_DoBlock 220, Dsp_ExecBoot 221,
Dsp_ExecProg 221, Dsp_FlushSubroutines 222, Dsp_GetProgAbility 222, Dsp_GetWordSize 223, Dsp_Hf0
223, Dsp_Hf1 224, Dsp_Hf2 225, Dsp_Hf3 225, Dsp_HStat 226, Dsp_InqSubrAbility 226, Dsp_InStream
227, Dsp_IOStream 228, Dsp_LoadProg 229, Dsp_LoadSubroutine 230, Dsp_Lock 230, Dsp_LodToBinary
231, Dsp_MultBlocks 232, Dsp_OutStream 233, Dsp_RemoveInterrupts 233, Dsp_RequestUniqueAbility
234, Dsp_Reserve 235, Dsp_RunSubroutine 235, Dsp_SetVectors 236, Dsp_TriggerHC 237, Dsp_Unlock
237, Dsptristate 238, EgetPalette 238, EgetShift 239, EsetBank 240, EsetColor 241, EsetGray 242,
EsetPalette 242, EsetShift 243, EsetSmear 244, Flopfmt 245, Floprate 246, Floprd 247, Flopver 248,
Flopwr 249, Getrez 250, Gettime 251, Giaccess 252, Gpio 253, Ikbdws 254, Initmous 255, Iorec 256,
Jdisint 257, Jenabint 258, Kbdvbase 258, Kbrate 259, Keytbl 260, Locksnd 261, Logbase 261,
Metainit 262, Mfpint 262, Midiws 264, NVMaccess 264, Offgibit 265, Ongibit 266, Physbase 266,
Protobt 267, Prtblk 268, Puntaes 269, Random 270, Rsconf 270, Scrdmp 273, Setbuffer 273, Setcolor
274, Setinterrupt 275, Setmode 275, Setmontracks 276, Setpalette 277, Setprt 277, Setscreen 278,
Settime 279, Settracks 280, Sndstatus 281, Soundcmd 282, Ssbrk 284, Supexec 284, Unlocksnd 285,
VgetMonitor 285, VgetRGB 286, VgetSize 287, VsetMask 287, VsetMode 288, VsetRGB 289, VsetScreen
290, VsetSync 291, Vsync 291, WavePlay 292, Xbtimer 294

**AES**

appl_exit 362, appl_find 362, appl_getinfo 363, appl_init 368, appl_read 369, appl_search 370,
appl_tplay 371, appl_trecord 372, appl_write 373, evnt_button 375, evnt_dclick 376, evnt_keybd
377, evnt_mesag 378, evnt_mouse 384, evnt_multi 385, evnt_timer 387, form_alert 389, form_button
390, form_center 391, form_dial 392, form_do 393, form_error 394, form_keybd 395, fsel_exinput
398, fsel_input 399, graf_dragbox 401, graf_growbox 402, graf_handle 402, graf_mkstate 403,
graf_mouse 404, graf_movebox 406, graf_rubberbox 407, graf_shrinkbox 408, graf_slidebox 409,
graf_watchbox 410, menu_attach 412, menu_bar 414, menu_icheck 415, menu_ienable 415, menu_istart
416, menu_popup 417, menu_register 418, menu_settings 419, menu_text 420, menu_tnormal 420,
objc_add 423, objc_change 423, objc_delete 424, objc_draw 425, objc_edit 426, objc_find 427,
objc_offset 427, objc_order 428, objc_sysvar 429, rsrc_free 432, rsrc_gaddr 432, rsrc_load 433,
rsrc_obfix 434, rsrc_rcfix 435, rsrc_saddr 435, scrp_read 438, scrp_write 439, shel_envrn 441,
shel_find 441, shel_get 442, shel_put 443, shel_read 443, shel_write 444, wind_calc 449,
wind_close 450, wind_create 450, wind_delete 452, wind_find 452, wind_get 453, wind_new 457,
wind_open 458, wind_set 458, wind_update 461

**VDI / GDOS**

v_alpha_text 483, v_arc 484, v_bar 485, v_bez 486, v_bez_fill 487, v_bez_off 488, v_bez_on 489,
v_bez_qual 490, v_bit_image 491, v_cellarray 492, v_circle 493, v_clear_disp_list 494, v_clrwk
494, v_clsvwk 495, v_clswk 495, v_contourfill 496, v_curdown 497, v_curhome 497, v_curleft 498,
v_curright 498, v_curtext 499, v_curup 500, v_dspcur 500, v_eeol 501, v_eeos 502, v_ellarc 502,
v_ellipse 503, v_ellpie 504, v_enter_cur 505, v_exit_cur 506, v_fillarea 506, v_flushcache 507,
v_fontinit 508, v_form_adv 508, v_ftext 509, v_ftext16 510, v_ftext_offset 511, v_ftext_offset16
512, v_getbitmap_info 513, v_getoutline 514, v_get_pixel 515, v_gtext 516, v_hardcopy 517,
v_hide_c 517, v_justified 518, v_killoutline 519, v_loadcache 519, v_meta_extents 520, v_opnvwk
521, V_Opnvwk 525, v_opnwk 526, V_Opnwk 527, v_output_window 528, v_pgcount 529, v_pieslice 530,
v_pline 531, v_pmarker 532, v_rbox 532, v_rfbox 533, v_rmcur 534, v_rvoff 535, v_rvon 535,
v_savecache 536, v_set_app_buff 537, v_show_c 537, v_updwk 538, v_write_meta 539, vex_butv 540,
vex_curv 541, vex_motv 542, vex_timv 543, vm_coords 543, vm_filename 544, vm_pagesize 545,
vq_cellarray 546, vq_chcells 547, vq_color 548, vq_curaddress 549, vq_extnd 549, vq_gdos 552,
vq_key_s 553, vq_mouse 553, vq_scan 554, vq_tabstatus 555, vq_tdimensions 556, vqf_attributes 556,
vqin_mode 557, vql_attributes 558, vqm_attributes 559, vqp_error 560, vqp_films 561, vqp_state
561, vqt_advance 562, vqt_advance32 563, vqt_attributes 564, vqt_cachesize 565, vqt_devinfo 566,
vqt_extent 567, vqt_f_extent 568, vqt_f_extent16 569, vqt_fontheader 570, vqt_fontinfo 571,
vqt_get_table 572, vqt_name 573, vqt_pairkern 574, vqt_trackkern 575, vqt_width 575, vr_recfl 577,
vr_trnfm 577, vro_cpyfm 579, vrq_choice 581, vrq_locator 581, vrq_string 582, vrq_valuator 583,
vrt_cpyfm 584, vs_clip 585, vs_color 586, vs_curaddress 586, vs_palette 587, vsc_form 588,
vsf_color 588, vsf_interior 589, vsf_perimeter 590, vsf_style 590, vsf_udpat 592, vsin_mode 592,
vsl_color 593, vsl_ends 594, vsl_type 595, vsl_udsty 596, vsl_width 597, vsm_choice 597, vsm_color
598, vsm_height 599, vsm_locator 599, vsm_string 600, vsm_type 601, vsm_valuator 603, vsp_message
604, vsp_save 604, vsp_state 605, vst_alignment 606, vst_arbpt 607, vst_arbpt32 608, vst_charmap
609, vst_color 609, vst_effects 610, vst_error 611, vst_font 612, vst_height 613, vst_kern 613,
vst_load_fonts 614, vst_point 615, vst_rotation 616, vst_scratch 617, vst_setsize 618,
vst_setsize32 619, vst_skew 620, vst_unload_fonts 620, vswr_mode 621, vt_alignment 622, vt_axis
623, vt_origin 624, vt_resolution 624

**Line-A**

Initialize $A000 634, Plot Pixel $A001 634, Get Pixel $A002 635, Arbitrary Line $A003 635,
Horizontal Line $A004 636, Filled Rectangle $A005 636, Filled Polygon $A006 637, BitBlt $A007 638,
TextBlt $A008 639, Show Mouse $A009 641, Hide Mouse $A00A 642, Transform Mouse $A00B 642, Undraw
Sprite $A00C 642, Draw Sprite $A00D 643, Copy Raster $A00E 644, Seed Fill $A00F 645

**XCONTROL** (functions of the `XCPB` from `CPX_Save` on)

cpx_button 665, cpx_call 665, cpx_close 666, cpx_draw 666, cpx_hook 667, cpx_init 667, cpx_key
668, cpx_m1 669, cpx_m2 669, cpx_timer 670, cpx_wmove 670, CPX_Save 672, Get_Buffer 672, getcookie
673, GetFirstRect 673, GetNextRect 674, MFsave 674, Popup 675, rsh_fix 676, rsh_obfix 677,
Set_Evnt_Mask 677, Sl_arrow 678, Sl_dragx 679, Sl_dragy 679, Sl_size 680, Sl_x 680, Sl_y 681,
Xform_do 681, XGen_Alert 682

## Compared with this repository

Only the points below were compared; the rest of the book was indexed, not proofread.

**Agrees**

- `_VDO` and `_MCH` values, jar at `$5A0`, final entry holding the number of slots, system cookies
  from TOS 1.06 (PDF 160–163): same as `docs/05`. It adds the ST Book, `_MCH` = `$00010008`, and the
  duty of a program that creates a jar on an older TOS to remove it at a warm reset.
- Joypad masks and bits (PDF 301): same as `docs/05`. It does not mention the order of reads that a
  real STE needs (`$FF9200` before `$FF9202`), which `docs/05` established on the machine.

**Errors in the book: keep this repository's version**

| PDF page | The book says | Use instead |
|---|---|---|
| 740 | `$FF820A` bit 1: 1 = 60 Hz, 0 = 50 Hz | the reverse: **1 = 50 Hz, 0 = 60 Hz** (`docs/17`, `docs/18`, `docs/20`) |
| 740 | `$FF820F` (STE) = scanline width in words − 1 | number of **extra words to skip** at the end of each line, 0 for a normal screen (Alive, `docs/19`) |
| 743 | `$FF8606` figure: "select block count register" drawn on bit 6, bits 4–5 unused | **bit 4** (`docs/11`: mode `$098` works on a real Mega STE) |

So: trust it for the system calls, and cross-check a hardware register's bits before using them.
