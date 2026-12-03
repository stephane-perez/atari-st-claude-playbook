# terd/1989_1994/CODE/C_O_G : 179 fichiers, 197747 lignes


## C_O_G
- `520LOAD.S` (1064 l.) [scrolltext, overscan, sprites, 3D, chargeur/boot, packer, copier/compression] Loader Choice Of Gods pour 520 ST. / Assembler avec 15K.

## C_O_G/DHARMAQUATION
- `CALC_3D.S` (1321 l.) [3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `DAMIER.S` (486 l.) [rasters, packer] CLR.L	-(SP) / TRAP	#1
- `DAMIER2.S` (1050 l.) [scrolltext, rasters, packer] LARG_FONTE = 32 / HAUT_FONTE = 32
- `INTERLUD.S` (1829 l.) [3D, packer] SEG=(136+200)/4 / NB_PTS=4*SEG
- `MULTIPA2.S` (2014 l.) [rasters, 3D, packer] SEG=(136+200)/4 / NB_PTS=4*SEG
- `MULTIPAR.S` (2024 l.) [rasters, 3D, packer] SEG=(136+200)/4 / NB_PTS=4*SEG
- `REALCUB4.S` (2338 l.) [3D] SEG=(164*2)/4 / NB_PTS=4*SEG
- `RESET.S` (1941 l.) [3D, musique/digi] PT_DEPART = 0 / NB_STARS = 300
- `RESET2.S` (2078 l.) [scrolltext, 3D, musique/digi] PT_DEPART = 0 / NB_STARS = 300
- `SCROLL46.S` (790 l.) [scrolltext, rasters] LINK = 0	;1 POUR LINKER / DEBUG = 0	;1 POUR DEBUGGER SANS SE FAIRE CHIER, 0 POUR EXECUTER
- `SUICIDA2.S` (3062 l.) [scrolltext, rasters, 3D, musique/digi, packer] SEG=(136+200)/4 / NB_PTS=4*SEG
- `SUICIDAL.S` (3370 l.) [scrolltext, rasters, 3D, musique/digi, packer, copier/compression] SEG=(136+200)/4 / NB_PTS=4*SEG
- `TEST.S` (69 l.) [] NB_PASSES = 1 / CLR.L	-(SP)
- `WRITER.S` (321 l.) [musique/digi] LEA	NEW_PILE,A7 / CLR.L	-(SP)
- `ZIK.S` (32 l.) [] PEA	0.W / TRAP	#1

## C_O_G/FLEXI
- `CREDITS2.S` (684 l.) [rasters] TAILLE=51 / TAILLE2=96
- `FLEXI_2P.S` (1352 l.) [rasters, 3D] ptsin	equ 12		;.l / contrl	equ 4		;.l
- `FLEX_1.S` (2708 l.) [scrolltext, rasters, 3D, packer, copier/compression] 04/02/90 - Paradox Scroller - Dan Nato/Holocaust / Recoded Version: 10/12/91 - Zappy/Holocaust - Flexi Killer Scroller
- `FLEX_1B.S` (2347 l.) [scrolltext, rasters, 3D, packer, copier/compression] 04/02/90 - Paradox Scroller - Dan Nato/Holocaust / Recoded Version: 10/12/91 - Zappy/Holocaust - Flexi Killer Scroller
- `FLEX_2.S` (2420 l.) [scrolltext, rasters, 3D, packer, copier/compression] 04/02/90 - Paradox Scroller - Dan Nato/Holocaust / Recoded Version: 10/12/91 - Zappy/Holocaust - Flexi Killer Scroller
- `FLEX_2B.S` (2635 l.) [scrolltext, rasters, 3D, packer, copier/compression] 04/02/90 - Paradox Scroller - Dan Nato/Holocaust / Recoded Version: 10/12/91 - Zappy/Holocaust - Flexi Killer Scroller
- `FULLFLEX.S` (1388 l.) [rasters, overscan, 3D] ptsin	equ 12		;.l / contrl	equ 4		;.l
- `SOLID_FS.S` (1641 l.) [rasters, overscan, 3D] ptsin	equ 12		;.l / contrl	equ 4		;.l
- `WATER.S` (87 l.) [] CLR.L	-(SP) / TRAP	#1

## C_O_G/INTRO&JWOL
- `CANDY.S` (863 l.) [scrolltext, rasters, overscan, sprites, 3D, packer, copier/compression] LEA.L 	D_PILE,A7 / PEA	0.W
- `CANDY2.S` (583 l.) [rasters, overscan, copier/compression] LEA.L 	D_PILE,A7 / PEA	0.W
- `INTROCOG.S` (1804 l.) [rasters, 3D, musique/digi] speed	EQU 42	; timer d (pre-div 4) / PEA	0.W
- `JAP_MAP.S` (1771 l.) [scrolltext, 3D] X1	EQU	0 / Y1	EQU	2
- `SCROL_1.S` (264 l.) [scrolltext, packer] CLR.L	-(SP) / TRAP	#1

## C_O_G/INVERTED
- `3D_HCFU2.S` (1924 l.) [scrolltext, rasters, overscan, 3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `CUBEDAKO.S` (1514 l.) [rasters, overscan, 3D] NB_PTS=16+8+8 / NB_SEG=NB_PTS/2
- `DAMIER.S` (3754 l.) [rasters, 3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `DAMIER2.S` (3849 l.) [scrolltext, rasters, 3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `DAMIER3.S` (3839 l.) [scrolltext, rasters, 3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `DENTRO.S` (1 l.) [] ÿÀ?ÿÿÿÿÜçÿÇÿÿÿÿ?ü?ÿ?ÿÿÿþþÿÿÿÀÿÀÿÀ / T*
- `ESPE14SC.S` (1353 l.) [] OPT	O+,W- / clr.l	-(sp)	*superviseur
- `FINAL2.S` (1373 l.) [rasters, 3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `LANDSCAP.S` (3694 l.) [rasters, 3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `MAIN.S` (580 l.) [3D] add.w	a5,a0 / pointf1614
- `MUSIX.S` (2427 l.) [] L0000:DS.W    2 / DC.B   '~~ THE M'

## C_O_G/JOURNEY
- `FULLHARD.S` (637 l.) [scrolltext, rasters, overscan, copier/compression] KARL: 60 12 44 01 / FULSCREEN A TEMPS VARIABLE ET HARDSCROLLER
- `FULLSPR.S` (1221 l.) [rasters, sprites] OPTIMISATIONS A FAIRE SUR FIN_CRB ET TABLE_GEN / X	EQU	5	;(COLONNES DE 16 PIXELS)+1
- `JOURNEY.S` (1432 l.) [rasters, overscan, copier/compression] J.Journey - Part I ( full ) / LEA.L 	D_PILE,A7
- `JOURNEY2.S` (1477 l.) [rasters, overscan, copier/compression] J.Journey - Part I ( full ) / LEA.L 	D_PILE,A7

## C_O_G/LIGHTSEEDS
- `ANDNOW.S` (831 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `A_SEEDS.S` (6285 l.) [rasters, overscan, 3D, tunnel/zoom/plasma] NB_PTS=50 / NB_SEG=NB_PTS/2
- `CUBES23D.S` (1313 l.) [tunnel/zoom/plasma] OPT	O+,W- / clr.l	-(sp)
- `CUBES_3D.S` (1213 l.) [tunnel/zoom/plasma] OPT	O+,W- / clr.l	-(sp)
- `CUBE_3D.S` (1278 l.) [tunnel/zoom/plasma] OPT	O+,W- / clr.l	-(sp)
- `EXPLO2.S` (359 l.) [rasters, overscan] NB_ETOILES=200 / NB_POS=80
- `HCTRANS2.S` (1071 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `HCTRANSF.S` (1011 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `HCZOOM.S` (1240 l.) [3D] NB_PTS=4*SEG / NB_POS=360/PAS
- `HCZOOM3B.S` (1336 l.) [3D] NB_PTS=4*SEG / NB_POS=360/PAS
- `HCZOOM4.S` (1066 l.) [3D] NB_PTS=4*SEG / NB_POS=360/PAS
- `LDTRANS.S` (1585 l.) [rasters, overscan, 3D] NB_PTS=52 / NB_SEG=NB_PTS/2
- `LDTRANS2.S` (1617 l.) [rasters, overscan, 3D] NB_PTS=52 / NB_SEG=NB_PTS/2
- `LIGHTSE2.S` (3226 l.) [rasters, overscan, 3D, tunnel/zoom/plasma] NB_PTS=50 / NB_SEG=NB_PTS/2
- `LIGHTSEE.S` (1751 l.) [rasters, overscan, 3D] NB_PTS=50 / NB_SEG=NB_PTS/2
- `POLY.S` (941 l.) [3D] NB_PTS=4 / NB_SEG=NB_PTS/2
- `POLYTRAN.S` (1037 l.) [3D] PEA	0.W / trap	#1
- `SYNCZOO2.S` (1521 l.) [scrolltext, rasters, overscan, 3D] ptsin	equ 12		;.l / contrl	equ 4		;.l
- `SYNCZOOM.S` (397 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `TUFF.S` (1463 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7

## C_O_G/RASTERS
- `DIST1.S` (41 l.) [] DEC_DIST	LEA	LOGO+34,A0 / LEA	BUF1DEC,A1
- `DIST2.S` (76 l.) [] DEC_DIST	LEA	LOGO+34,A0 / LEA	BUF1DEC,A1
- `DIST3.S` (271 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `DIST4.S` (290 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `DIST5.S` (327 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `DIST6.S` (1731 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `DISTBUF1.S` (630 l.) [] DC.B 16 / DC.B 10
- `DISTBUF2.S` (630 l.) [] DC.B 16 / DC.B 10
- `DISTVAL1.S` (630 l.) [] DC.B 72 / DC.B 80
- `DISTVAL2.S` (630 l.) [] DC.B 48 / DC.B 56
- `DO_TIMER.S` (30 l.) [] ADD.L	#$14,PNT / LEA	BUFFER,A1
- `IMG.S` (40 l.) [musique/digi] CLR.L	-(SP) / TRAP	#1
- `J2.S` (111 l.) [] START 	CLR.L	-(SP)		*superviseur / TRAP	#1
- `J2B.S` (115 l.) [] START 	CLR.L	-(SP)		*superviseur / TRAP	#1
- `PARALAX.S` (852 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `PLAYFUL.S` (341 l.) [overscan, copier/compression] LEA.L 	D_PILE,A7 / PEA	0.W
- `RASTER6B.S` (643 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTERS.S` (813 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTERS2.S` (427 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTERS3.S` (439 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTERS4.S` (465 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTERS5.S` (517 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTERS6.S` (643 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTERS7.S` (587 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTOPT1.S` (698 l.) [rasters] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RASTOPT2.S` (712 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `RELOC.S` (87 l.) [] LEA	A+$0E,A0 / LEA	A+2,A1
- `R_V_H.S` (2054 l.) [rasters, overscan] DEBUT:	MOVE.L  A7,A5 / LEA.L 	D_PILE,A7
- `SAVER_V1.S` (280 l.) [] Saver V1: transforme BMP ==> ST / V1 = sauvegarde d'un seul plan, 320*200 ( 8000 octets )
- `Y.S` (161 l.) [] DC.B 95 / DC.B 99
- `Y2.S` (159 l.) [] DC.B 84 / DC.B 87
- `Y3.S` (181 l.) [] DC.B 106 / DC.B 109

## C_O_G/SPRITES0
- `SPR.S` (1488 l.) [rasters, packer] X	EQU	6	;(COLONNES DE 16 PIXELS)+1 / Y	EQU	81	;HAUTEUR
- `SPR_BLYZ.S` (1381 l.) [rasters] X	EQU	4	;(COLONNES DE 16 PIXELS)+1 / Y	EQU	48	;HAUTEUR

## C_O_G/SPRITES1
- `INTRO3.S` (554 l.) [overscan] CLR.L	-(SP) / TRAP	#1
- `INTRO4.S` (235 l.) [overscan] CLR.L	-(SP) / TRAP	#1
- `INTRO4B.S` (256 l.) [overscan] CLR.L	-(SP) / TRAP	#1
- `NEWTEK.S` (1336 l.) [rasters, sprites] DERNIERES ROUTINES DE SPRITES* / EN CODE GNR...       *
- `SPRITES.S` (3313 l.) [rasters, sprites, 3D, packer, copier/compression] X	EQU	6	;(COLONNES DE 16 PIXELS)+1 / Y	EQU	81	;HAUTEUR
- `SPRITES2.S` (3564 l.) [rasters, sprites, 3D, packer, copier/compression] NB_DECAL	EQU	8	;8 OU 16 / NB_DEC	EQU	1	;1 POUR 8 ET 0 POUR 16
- `SPRITES3.S` (1623 l.) [rasters] X	EQU	6	;(COLONNES DE 16 PIXELS)+1 / Y	EQU	81	;HAUTEUR
- `SPRITES4.S` (2913 l.) [rasters, sprites, 3D, packer, copier/compression] X	EQU	6	;(COLONNES DE 16 PIXELS)+1 / Y	EQU	81	;HAUTEUR
- `Z.S` (402 l.) [] dc 13120 / dc 13280
- `Z2.S` (402 l.) [] dc 15520 / dc 15680
- `ZERIOUL.S` (1359 l.) [rasters, sprites] DERNIERES ROUTINES DE SPRITES* / EN CODE GNR...       *
- `ZOOM.S` (671 l.) [rasters, overscan, tunnel/zoom/plasma, packer] TRAP	#1 / ADDQ.L	#6,SP
- `ZOOM2.S` (428 l.) [overscan, tunnel/zoom/plasma] TRAP	#1 / ADDQ.L	#6,SP
- `ZOOM3.S` (517 l.) [rasters, overscan, tunnel/zoom/plasma] TRAP	#1 / ADDQ.L	#6,SP
- `ZOOM4.S` (255 l.) [overscan, tunnel/zoom/plasma] TRAP	#1 / ADDQ.L	#6,SP
- `ZOOM5.S` (240 l.) [overscan, tunnel/zoom/plasma] TRAP	#1 / ADDQ.L	#6,SP

## C_O_G/SPRITES2
- `LINEA.S` (15 l.) [] AND.W	#$FFF,D2 / ADDQ.L	#2,A1
- `LIST.S` (59 l.) [] 4CDA00FF                     MOVEM.L (A2)+,D0-D7 / 4CDB00FF                     MOVEM.L (A3)+,D0-D7
- `OPT.S` (129 l.) [] CLR.L	-(SP) / TRAP	#1
- `PARADOX.S` (745 l.) [3D] trap #1 / addq #6,sp
- `ROUT.S` (13 l.) [] lea	ad_routines,a1 / lea	routines,a0
- `SPR_10.S` (1408 l.) [rasters, sprites] DERNIERES ROUTINES DE SPRITES* / EN CODE GNR...       *
- `SPR_11.S` (1360 l.) [rasters, sprites] DERNIERES ROUTINES DE SPRITES* / EN CODE GNR...       *
- `SPR_12.S` (1415 l.) [rasters, sprites] DERNIERES ROUTINES DE SPRITES* / EN CODE GNR...       *
- `SPR_7.S` (1290 l.) [rasters, sprites] DERNIERES ROUTINES DE SPRITES* / EN CODE GNR...       *
- `SPR_8.S` (1382 l.) [rasters, sprites] DERNIERES ROUTINES DE SPRITES* / EN CODE GNR...       *
- `SPR_9.S` (1356 l.) [rasters, sprites] DERNIERES ROUTINES DE SPRITES* / EN CODE GNR...       *
- `TRY.S` (59 l.) [] LEA	160(A0),A0 / LEA	160(A1),A1

## C_O_G/VARIOUS
- `ALT_MEN.S` (293 l.) [musique/digi] PEA	0.W / TRAP	#1
- `ALT_MEN2.S` (352 l.) [rasters, musique/digi] PEA	0.W / TRAP	#1
- `CUBE_HC3.S` (1658 l.) [3D] SEG=10*5+4*5 / NB_PTS=4*10+4*4
- `DAMPRECA.S` (551 l.) [rasters, musique/digi] NB_PTS_X=80 / NB_PTS_Y=25
- `DAM_HC.S` (1326 l.) [3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `DAM_HC2.S` (1551 l.) [3D, musique/digi] CONTRL	EQU	4 / PTSIN	EQU	12
- `DATA.S` (1752 l.) [blitter/STE] YM_PLAYE: BRA     INIT / L0011:    BRA     END
- `FEAR.S` (3331 l.) [rasters, 3D, musique/digi, packer, copier/compression] NB_PTS_X=80 / NB_PTS_Y=25
- `HOLO.S` (1292 l.) [3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `MULTI.S` (1294 l.) [3D, packer, copier/compression] TAILLE=5056 / NB_PTS=64
- `MULTI2.S` (2872 l.) [3D, packer, copier/compression] SEG=10*5+4*5 / NB_PTS_C=4*10+4*4
- `MULTI3.S` (2889 l.) [3D, packer, copier/compression] SEG=10*5+4*5 / NB_PTS_C=4*10+4*4
- `MUS.S` (26 l.) [] PEA     0.W / TRAP    #1
- `MUS2.S` (52 l.) [] PEA     0.W / TRAP    #1
- `RESET.S` (170 l.) [overscan] LEA	NEW_STAC(PC),A7 / ADD.L	20(A5),D0
- `RESET2.S` (208 l.) [overscan] LEA	NEW_STAC(PC),A7 / ADD.L	20(A5),D0
- `VIEW_STR.S` (2596 l.) [3D] NB_PTS=8424/4 / NB_POS=1

## C_O_G/VARIOUS2
- `3D_1.S` (80 l.) [] PEA	0.W / TRAP	#1
- `ANEXED.S` (343 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `A_SEEDS2.S` (4479 l.) [rasters, overscan, 3D, tunnel/zoom/plasma] np	equ	4 / ptsin	equ 12
- `COD_80.S` (190 l.) [] INIT  	move.l  #TEXT,a5 / SCRUT:	moveq	#0,d0
- `FADES.S` (228 l.) [copier/compression] CE SOURCE COMPREND : - UN SOURCE DE FADE-UP STE                        / - UN SOURCE DE FADE-DOWN STE                       *
- `FINAL3.S` (1371 l.) [rasters, 3D] ptsin	equ 12		;.l / contrl	equ 4		;.l
- `HARD2WAY.S` (817 l.) [rasters, overscan, copier/compression] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `HARD_WAY.S` (1282 l.) [rasters, overscan, copier/compression] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `HC.S` (1056 l.) [3D] NB_PTS=4*SEG / NB_POS=360/PAS
- `HCSPR.S` (1335 l.) [rasters] X	EQU	4	;(COLONNES DE 16 PIXELS)+1 / Y	EQU	48	;HAUTEUR
- `K_STARS.S` (257 l.) [3D] PROGRAMME DE FABRICATION DE TABLES D'ETOILES 3D PRECALCULES / (c)F.W 1992
- `PARAREEL.S` (1615 l.) [rasters, sprites, 3D] ptsin	equ 12		;.l / contrl	equ 4		;.l
- `SAVE.S` (15 l.) [] LEA	PIC+34,A0 / LEA	BUF,A1
- `SPR_1PB.S` (310 l.) [sprites] TEL:39-83-41-77 / ROUTINE DE DECALAGE DE SPRITES 1 PLAN TEMPS REELS
- `TESTWIN1.S` (39 l.) [] CLR.L	-(SP) / TRAP	#1
- `TESTWIN2.S` (57 l.) [] CLR.L	-(SP) / TRAP	#1
- `TESTWING.S` (39 l.) [] CLR.L	-(SP) / TRAP	#1
- `TEXTE.S` (311 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7

## C_O_G/VARIOUS3
- `ANDNOW.S` (825 l.) [rasters, overscan] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7
- `CUBOID.S` (2016 l.) [tunnel/zoom/plasma] OPT	O+,W- / clr.l	-(sp)
- `FINAL.S` (1379 l.) [rasters, 3D] FKS revu et corrig: / - pas de Line A
- `FINAL2.S` (1210 l.) [rasters, 3D] Flexi Killer Scroller revu et corrig par Zappy/Holocaust: / plus de Line A
- `FLAG.S` (476 l.) [3D] NB_PTS=121 / NB_POS=50
- `FULL.S` (295 l.) [rasters, overscan, copier/compression] Fullscreen total 460*274 - Zappy/Holocaust / Se reporter
- `RASTERS.S` (603 l.) [rasters] Big rasters - Zappy/Holocaust / Cette routine n'est pas une petite routine classique pour apprendre
- `TRUC.S` (313 l.) [rasters] Flexi Killer Scroller revu et corrig par Zappy/Holocaust: / plus de Line A

## C_O_G/VARIOUS4
- `COOLCOLS.S` (4 l.) [] DC	$002,$112,$223,$334,$445,$556,$667,$777 / DC	$767,$756,$645,$534,$423,$312,$201,$100
- `DAMIER.S` (64 l.) [copier/compression] TRAP	#1 / LEA	6(SP),SP
- `DEGRADE.S` (210 l.) [rasters, 3D] IERA	EQU	$FFFA07		* INTERUPTION ENABLE A / IERB	EQU	$FFFA09		* INTERUPTION ENABLE B
- `R_V_H.S` (2229 l.) [rasters, overscan] DEBUT:	MOVE.L  A7,A5 / LEA.L 	D_PILE,A7
- `WORLD.S` (208 l.) [rasters, copier/compression] DEBUT:	MOVEA.L  A7,A5 / LEA.L 	D_PILE,A7

## C_O_G/VARIOUS5
- `3DBIDON.S` (183 l.) [] PEA	0.W / trap	#1
- `EXAMPLE.S` (116 l.) [musique/digi] Example Of Module Replay / Used Registers: d7/a5/a6
- `_CUBE.S` (1786 l.) [3D] CONTRL	EQU	4 / PTSIN	EQU	12

## C_O_G/VISAGE1
- `PRG.S` (62 l.) [] CLR.L	-(SP) / TRAP	#1
