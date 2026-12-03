# terd/1989_1994/CODE/JAPTRO : 101 fichiers, 100101 lignes


## JAPTRO/CIRCLES
- `CIRCLES4.S` (1280 l.) [overscan, 3D, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `VIEWER.S` (131 l.) [packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0

## JAPTRO/DBZ
- `BIGCUBE.S` (2365 l.) [3D] SEG=(4*2)/4 / NB_PTS=4*SEG
- `BIGCUBE2.S` (2205 l.) [3D] SEG=(4*2)/4 / NB_PTS=4*SEG
- `BIGCUBE3.S` (2289 l.) [3D] SEG=(4*2)/4 / NB_PTS=4*SEG
- `BIGCUBE4.S` (2294 l.) [3D] SEG=(4*2)/4 / NB_PTS=4*SEG
- `DBZ.S` (448 l.) [overscan, copier/compression] LEA.L 	D_PILE,A7 / PEA	0.W
- `DBZ2.S` (349 l.) [overscan, copier/compression] LEA.L 	D_PILE,A7 / PEA	0.W

## JAPTRO/DISK58
- `KEOPS2.S` (3367 l.) [rasters, sprites, 3D, tunnel/zoom/plasma, copier/compression] _15_KHZ = 38 / _7_5_KHZ = 38*2

## JAPTRO/INTRO/CATSEYE
- `INTRO_F2.S` (3671 l.) [scrolltext, rasters, overscan, 3D, tunnel/zoom/plasma, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `INTRO_F3.S` (3795 l.) [scrolltext, rasters, overscan, 3D, tunnel/zoom/plasma, packer, copier/compression] MODE:	EQU	0 / PIC_ALGO:	EQU	1

## JAPTRO/INTRO/CATSEYE/WIP
- `TEST3.S` (1289 l.) [overscan, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `TEST4.S` (1431 l.) [overscan, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0

## JAPTRO/INTRO/CATSEYE/WIP2
- `INTRO_F2.S` (3571 l.) [scrolltext, rasters, overscan, 3D, tunnel/zoom/plasma, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `TEST3.S` (856 l.) [overscan, copier/compression] PEA	0.W / TRAP 	#1
- `TEST4.S` (1431 l.) [overscan, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0

## JAPTRO/INTRO/TEST_PIC
- `TEST.S` (596 l.) [rasters, overscan, copier/compression] LEA.L 	D_PILE,A7 / PEA	0.W
- `TEST2.S` (634 l.) [rasters, overscan, copier/compression] LEA.L 	D_PILE,A7 / PEA	0.W
- `TEST3.S` (675 l.) [overscan, copier/compression] PEA	0.W / TRAP 	#1

## JAPTRO/INTRO/TEST_PIC2
- `TEST.S` (587 l.) [rasters, overscan, copier/compression] PEA	0.W / TRAP 	#1

## JAPTRO/INTRO/WIP_GOKU
- `3D3B.S` (1362 l.) [3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `AFTER.S` (21 l.) [] LEA	COD,A0 / LOOP	MOVE	(A0)+,D0
- `CRUNCH.S` (194 l.) [] A0 = buffer de 3D gnre / A1 = buffer donnes
- `CRUNCH2.S` (334 l.) [] !!! ATTENTION POUR LA 3D FULL CA NE MARCHE PAS ENCORE CAR LES OFFSETS / Y SONT  N E G A T I F S !!!!
- `DECRUNC2.S` (303 l.) [] Routine de dcompactage de 3D gnr - 20/03/93 / VERSION BETA - UTILISER LE CODE AUTOMODIFIE POUR GAGNER DE LA
- `DECRUNCH.S` (203 l.) [] Routine de dcompactage de 3D gnr - 20/03/93 / APPAREMMENT IL MANQUE --> UN <-- BIT NUL..
- `INTRO.S` (110 l.) [musique/digi] CLR.L	-(SP) / TRAP	#1
- `INTRO2.S` (431 l.) [rasters, overscan] DEBUT	LEA	D_PILE,A7 / PEA	0.W

## JAPTRO/KEOPS
- `ANX1.S` (107 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `ANX2.S` (56 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `BIG2SPRT.S` (232 l.) [sprites] CLR.L	-(SP) / TRAP	#1
- `BIG_SPRT.S` (132 l.) [sprites] CLR.L	-(SP) / TRAP	#1
- `DBZ.S` (740 l.) [overscan, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `INSTALL.S` (2 l.) [] incbin	laby.prg	59672 / incbin	dbz.prg	27302
- `KEOPS.S` (3245 l.) [rasters, sprites, 3D, tunnel/zoom/plasma, copier/compression] _15_KHZ = 38 / _7_5_KHZ = 38*2
- `KEOPS2.S` (3333 l.) [rasters, sprites, 3D, tunnel/zoom/plasma, copier/compression] _15_KHZ = 38 / _7_5_KHZ = 38*2
- `ROUTSAFF.S` (220 l.) [] ROUT_AFF_0	RTS / ROUT_AFF_1	MOVE.W	(A2)+,D0
- `RUBAN.S` (636 l.) [] X1	EQU	0 / Y1	EQU	2
- `SAVE_GFX.S` (10 l.) [] lea	img+34,a0 / lea	buf,a1
- `TRANSFO4.S` (347 l.) [] NB_PASSES = 10 / NB_SEG = 4
- `TST.S` (79 l.) [rasters] CLR.L	-(SP) / TRAP	#1

## JAPTRO/LOADER_GOKU
- `COOLZOOM.S` (370 l.) [tunnel/zoom/plasma] MAIN	CLR.L	-(SP) / TRAP	#1
- `DISPLBMP.S` (178 l.) [] 000 356 777 070 201 734 723 612 210 421 532 643 754 765 004 126 / xxxxxxxxxxxxxxxx
- `DREAM.S` (340 l.) [packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `EXE.S` (55 l.) [] CLR.L	-(SP) / TRAP	#1
- `EXE2.S` (55 l.) [] CLR.L	-(SP) / TRAP	#1
- `GOKU.S` (456 l.) [packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `LOAD.S` (1149 l.) [rasters, overscan, tunnel/zoom/plasma, chargeur/boot, packer, copier/compression] Loader principal - Japtro. / A sauver via Genst ( pas Monst ) sous le nom JAPLOAD.BLC et
- `LOAD2.S` (1257 l.) [rasters, overscan, 3D, tunnel/zoom/plasma, chargeur/boot, packer, copier/compression] Loader principal - Japtro. / A sauver via Genst ( pas Monst ) sous le nom JAPLOAD.BLC et
- `LOAD3.S` (1349 l.) [rasters, overscan, tunnel/zoom/plasma, chargeur/boot, packer, copier/compression] Loader principal - Japtro. / A sauver via Genst ( pas Monst ) sous le nom JAPLOAD.BLC et
- `LOAD_SPE.S` (1395 l.) [rasters, overscan, tunnel/zoom/plasma, chargeur/boot, packer, copier/compression] Loader principal - Japtro. / A sauver via Genst ( pas Monst ) sous le nom JAPLOAD.BLC et
- `MDEMO4.S` (492 l.) [chargeur/boot, packer, copier/compression] FACE_INIT	=	1	0 ou 1 / PIST_INIT	=	0	0=bootsecteur
- `PMC_END.S` (4782 l.) [3D, tunnel/zoom/plasma, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `XPLO.S` (114 l.) [] clr.l	-(sp) / trap	#1

## JAPTRO/LOST0
- `DISP2BMP.S` (683 l.) [overscan] NB_LIG = 480 / CLR.L	-(SP)
- `LOAD_D4.S` (2248 l.) [rasters, overscan, chargeur/boot, packer, copier/compression] Face1 - disk2 / INCBIN	MAP.DAT
- `SPECIAL2.S` (1893 l.) [overscan, 3D, musique/digi] TAB=16 !!! (TRES IMPORTANT POUR LES COMMENTAIRES !!) / REPRISE DE CETTE SOURCE: LE 9-3-94.
- `TXTS.S` (28 l.) [] dc.b	"Musical Greetings to...",0,0 / dc.b	"Elric: Joe Satriani, Steve",0
- `VIEWER.S` (501 l.) [overscan] CLR.L	-(SP) / TRAP	#1
- `VIEW_256.S` (871 l.) [overscan] NB_LIG = 480 / CLR.L	-(SP)
- `VIEW_PAK.S` (846 l.) [overscan, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0

## JAPTRO/LOST1
- `DISPLBMP.S` (186 l.) [] 000 356 777 070 201 734 723 612 210 421 532 643 754 765 004 126 / xxxxxxxxxxxxxxxx
- `FAD.S` (62 l.) [] clr.l	-(sp) / trap	#1
- `FAD2.S` (83 l.) [] clr.l	-(sp) / trap	#1
- `FAD3.S` (102 l.) [] clr.l	-(sp) / trap	#1
- `GROSCACA.S` (195 l.) [] 000 356 777 070 201 734 723 612 210 421 532 643 754 765 004 126 / xxxxxxxxxxxxxxxx
- `LAMEKEOP.S` (131 l.) [] clr.l	-(sp) / trap	#1
- `PRP4PLAN.S` (2091 l.) [tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2
- `TOTAL.S` (1638 l.) [overscan, 3D, tunnel/zoom/plasma] NB_1 = 150 / NB_2 = 230
- `XTUNNEL2.S` (750 l.) [tunnel/zoom/plasma] NB_CERCLES = 60 / PENSER A VIRER LA TABLE D'ADRESSE POUR LE CODE

## JAPTRO/MCUBE
- `CREE_GFX.S` (62 l.) [copier/compression] LEA	BUF_GFX+4*8,A0 / LEA	BL1+34,A1
- `DE_LI_R2.S` (1834 l.) [3D, tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2
- `DE_LI_RE.S` (1757 l.) [3D, tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2
- `GATOBOZ2.S` (2631 l.) [sprites, 3D, tunnel/zoom/plasma] SPEED = 7 / TEMPO_INTER_LET = 2
- `GATOBOZO.S` (2593 l.) [sprites, 3D, tunnel/zoom/plasma] SPEED = 7 / TEMPO_INTER_LET = 2
- `JAPTXT2.S` (122 l.) [scrolltext, packer] dc.b " Ta daaaaaaaa! Zappy est de retour chez vous, pour le deuxieme " / dc.b "volet de cette palpitante saga:  ...JAPANESE WAY OF LIFE !!!   "
- `PRP4PLAN.S` (1571 l.) [tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2
- `SRC_TIRS.SRC` (2 l.) [] ];)ÿö?ÿ´T / ÿàVÿçÿÿ³2ÿéSÿ«ÿ£ÿì;CÿõBJÿÖÿòÿÌÿ§ÿ¬%('ÿÅÿ÷ÿ¦ÿÖÿ¹

## JAPTRO/PMC
- `ANX_KEOP.S` (11 l.) [] LEA	IMG+34,A0 / LEA	BUF,A1
- `DBZ.S` (759 l.) [overscan, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `GOKU.S` (626 l.) [packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `KEOPS.S` (1090 l.) [rasters, sprites, 3D, tunnel/zoom/plasma] NB_PTS_SMILE = 8 / X_FIXE_KEOPS = 224
- `LOADER.S` (882 l.) [rasters, chargeur/boot, packer, copier/compression] OPT	O+,P+,A+ / Loader principal - Japtro
- `LOGO.S` (349 l.) [packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `PMC_END.S` (4877 l.) [3D, tunnel/zoom/plasma, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `ROUTSAFF.S` (220 l.) [] ROUT_AFF_0	RTS / ROUT_AFF_1	MOVE.W	(A2)+,D0
- `RUBAN.S` (659 l.) [] X1	EQU	0 / Y1	EQU	2
- `SAVE_GFX.S` (10 l.) [] LEA	IMG+34,A0 / LEA	BUF,A1
- `SERUBASE.S` (702 l.) [overscan, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `VAISSEAU.S` (983 l.) [] X1	EQU	0 / Y1	EQU	2

## JAPTRO/UNUSED
- `DEZIGN.S` (169 l.) [rasters, overscan] LEA	NEW_PILE,A7 / PEA	0.W
- `DEZIGN2.S` (179 l.) [rasters, overscan] LEA	NEW_PILE,A7 / PEA	0.W
- `FOLIE.S` (394 l.) [] CLR.L	-(SP) / TRAP	#1
- `FOLIE2.S` (479 l.) [] CLR.L	-(SP) / TRAP	#1
- `FOLIE3.S` (485 l.) [] CLR.L	-(SP) / TRAP	#1
- `GROSPIPI.S` (714 l.) [overscan] 000 356 777 070 201 734 723 612 210 421 532 643 754 765 004 126 / xxxxxxxxxxxxxxxx
- `PRP4PLAN.S` (1364 l.) [] X1	EQU	0 / Y1	EQU	2
- `PRP_ZOO2.S` (1425 l.) [3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `PRP_ZOOM.S` (1388 l.) [3D] CONTRL	EQU	4 / PTSIN	EQU	12

## JAPTRO/UNUSED/EVOCATIO.N
- `EVOCATI2.S` (1105 l.) [overscan, musique/digi, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `EVOCATIO.S` (998 l.) [overscan, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
