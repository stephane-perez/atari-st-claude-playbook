# terd/1989_1994/CODE/RISING : 84 fichiers, 69073 lignes


## RISING/FALL
- `CACA.S` (30 l.) [] A0=ECRAN / AND	D4,D6
- `CALC2.S` (65 l.) [] CLR.L	-(SP) / TRAP	#1
- `CALCORD.S` (49 l.) [] LEA	calc,a4 / lea	TAB,A3
- `CODE.S` (47 l.) [] OR	D0,(A0)	8150 / N	SET	8
- `CUB.S` (1048 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / Version 7D=MOVEs+Effacage dj
- `CUB2.S` (1088 l.) [] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / Version 7D=MOVEs+Effacage dj
- `CUB3.S` (1092 l.) [] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / Version 7D=MOVEs+Effacage dj
- `CUBE_3D.S` (1288 l.) [tunnel/zoom/plasma] (A2,D6.W),A0	5 / LEA	160(A6),A6	2
- `CUBE_ZAP.S` (548 l.) [] clr.l	-(sp) / trap	#1
- `CYCLES.S` (87 l.) [] CLR.L   -(A7) 	* SUPERVISEUR / TRAP    #1
- `DELTA.S` (38 l.) [] A0=IMG1 / A1=IMG2
- `ESSAI.S` (970 l.) [] clr.l	-(sp) / trap	#1
- `ESSAI2.S` (1181 l.) [3D] X1	EQU	0 / Y1	EQU	2
- `ESSAI3.S` (1192 l.) [] X1	EQU	0 / Y1	EQU	2
- `FALL.S` (2486 l.) [overscan, 3D] X1	EQU	0 / Y1	EQU	2
- `FALL2.S` (2490 l.) [overscan, 3D] enlever le 2700 / X1	EQU	0
- `FILL.S` (223 l.) [musique/digi] X1 = 10 / X2 = 300
- `FILL2.S` (182 l.) [] FILL - ORs/temps rel/1 plan / OR	D0,(A0)	8150
- `FILL3.S` (245 l.) [] FILL - ORs/temps rel/2 plans (1/4) / OR	D0,(A0)	8150
- `FILL4.S` (234 l.) [] OR	D0,(A0)	8150 / N	SET	8
- `FILL4B.S` (244 l.) [] OR	D0,(A0)	8150 / N	SET	8
- `FILL5.S` (54 l.) [] LEA	CODE,A0 / CMPI	#$FFFF,D1
- `FILL5B.S` (84 l.) [] LEA	CODE,A0 / LEA	TABLO,A6
- `FILL6.S` (272 l.) [musique/digi] CLR.L	-(SP) / TRAP	#1
- `FILL6B.S` (288 l.) [musique/digi] FILL - Version 6: ORs/une routine par Dx et par dcalage. / CLR.L	-(SP)
- `FILL7.S` (299 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / 98 nops/ligne pleine => 408 lignes/VBL.
- `FILL7B.S` (307 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / 94 nops/ligne pleine => 426 lignes/VBL.
- `FILL7B2.S` (335 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / 88+3 nops/ligne pleine => 440 lignes/VBL.
- `FILL7B3.S` (335 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / 88+3 nops/ligne pleine => 440 lignes/VBL.
- `FILL7C.S` (308 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / 92 nops/ligne pleine. 89 sans le DBF. ( sans augmenter la mmoire
- `FILL7D.S` (352 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / Version 7D=MOVEs+Effacage dj
- `FILL7E.S` (473 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / Version 7D=MOVEs+Effacage dj
- `FILL8.S` (309 l.) [musique/digi] FILL - Version 7: MOVEs/une routine par Dx et par dcalage. / 94 nops/ligne pleine => 426 lignes/VBL.
- `GESTION.S` (107 l.) [] D0=Y1	D4=X1 / D1=Y2	D5=X2
- `GESTION2.S` (110 l.) [] ptchang1	move.l	#tpoly1+2,chbobj / chbobj	equ	*+2
- `GESTION3.S` (127 l.) [] X1	EQU	0 / Y1	EQU	2
- `HC_L6B.S` (1852 l.) [3D, packer, copier/compression] version precalc / MODE:	EQU	0
- `HC_L6C.S` (1928 l.) [scrolltext, rasters, 3D] version precalc / X1	EQU	0
- `JOUE.S` (27 l.) [] CLR.L	-(SP) / TRAP	#1
- `MATRIX.S` (645 l.) [] clr.l	-(sp) / trap	#1
- `MUSIK.S` (1 l.) [] B§?< NA?</<0(?<=NAßü6/<<,/<??<?NAßü / ??<>NAßüN¹<,?</<'B?<1NAA:TEXMUS.BIN
- `PASSAGE.S` (905 l.) [3D] LARG = 160 / NB_BALLS = 1
- `POLYZAP2.S` (200 l.) [] CLR.L	-(SP) / TRAP	#1
- `POLYZAP3.S` (177 l.) [] CLR.L	-(SP) / TRAP	#1
- `POLYZAP4.S` (317 l.) [] NB_PASSES = 200 / CLR.L	-(SP)
- `POLYZAP5.S` (368 l.) [] OPT: VIRER LES NOT => CHANGER DE TABLE. MAIS MANQUE 2 REGISTRES / NB_PASSES = 200
- `POLYZAP6.S` (419 l.) [] OPT: VIRER LES NOT => CHANGER DE TABLE. MAIS MANQUE 2 REGISTRES / NB_PASSES = 200
- `POLY_ZAP.S` (82 l.) [] 2,D5.W),A0 / SUBQ	#1,D4
- `TRI.S` (201 l.) [] CLR.L	-(SP) / TRAP	#1
- `TRI2.S` (243 l.) [] CLR.L	-(SP) / TRAP	#1
- `TRI2B.S` (375 l.) [] CLR.L	-(SP) / TRAP	#1
- `TRI2C.S` (469 l.) [] CLR.L	-(SP) / TRAP	#1
- `TRI2D.S` (730 l.) [] CLR.L	-(SP) / TRAP	#1
- `TUNNELF5.S` (2310 l.) [overscan, tunnel/zoom/plasma] NB_PTS_CER = 42	;NB DE POINTS CONSTITUANT UN CERCLE / NB_1 = 10

## RISING/HCLAND_FLAG_RUBLENK
- `GOGOL.S` (562 l.) [musique/digi] LEA	NEW_PILE,A7 / CLR.L	-(SP)
- `HC_L6B.S` (1893 l.) [scrolltext, rasters, 3D] version precalc / X1	EQU	0
- `HC_LAND7.S` (1895 l.) [scrolltext, rasters, 3D] version precalc / X1	EQU	0
- `MADOKA.S` (269 l.) [scrolltext] CLR.L	-(SP) / TRAP	#1
- `RUBLENK4.S` (4333 l.) [scrolltext, 3D, tunnel/zoom/plasma, musique/digi] X1	EQU	0 / Y1	EQU	2
- `RUBLENK5.S` (4378 l.) [scrolltext, 3D, tunnel/zoom/plasma, musique/digi] X1	EQU	0 / Y1	EQU	2
- `TST.S` (61 l.) [] LEA.L 	NEW_PILE,A7 / CLR.L	-(SP)

## RISING/RUBLENK
- `CREE_GFX.S` (73 l.) [copier/compression] LEA	BUF_GFX+4*8,A0 / LEA	BL1+34,A1
- `RUBLENK2.S` (3439 l.) [tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2
- `RUBLENK3.S` (3448 l.) [tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2
- `RUBLENK4.S` (3448 l.) [tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2
- `RUBLENKM.S` (2135 l.) [tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2
- `TRY_BIG.S` (2133 l.) [tunnel/zoom/plasma] X1	EQU	0 / Y1	EQU	2

## RISING/STARS
- `EFF.S` (294 l.) [] DCB     88,$4E71 / DCB     13,$4E71
- `GREETS.S` (2216 l.) [overscan] X	EQU	5	;(COLONNES DE 16 PIXELS)+1 / Y	EQU	63	;HAUTEUR
- `HC_L6B.S` (1844 l.) [3D, packer, copier/compression] version precalc / MODE:	EQU	0
- `SAVEGFX.S` (23 l.) [copier/compression] LEA	BUF,A0 / LEA	IMG1+34,A1
- `SPHERES.S` (63 l.) [] CLR.L	-(SP) / TRAP	#1
- `SPHERES2.S` (165 l.) [] CLR.L	-(SP) / TRAP	#1
- `SPHERES3.S` (482 l.) [] CLR.L	-(SP) / TRAP	#1
- `SPHERES4.S` (721 l.) [] NB=6	;(20-NB COLONNES...) / CLR.L	-(SP)
- `SPHERES5.S` (788 l.) [] NB=6-2	;(20-NB COLONNES...) / CLR.L	-(SP)
- `SPHERES6.S` (900 l.) [] NB=6-2	;(20-NB COLONNES...) / CLR.L	-(SP)

## RISING/STARS/2048.STR
- `2048_1.S` (569 l.) [3D, musique/digi] LARG = 230 / LIM_1 = 100
- `2048_2.S` (832 l.) [3D, musique/digi] LARG = 230 / LIM_1 = 100
- `2048_2B.S` (1198 l.) [3D, musique/digi, packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `AFFICH_1.S` (918 l.) [] LIGNE FULL TYPE / DCB	88,$4E71
- `EFFAC_1.S` (121 l.) [] LIGNE FULL TYPE / DCB	88,$4E71
- `OPTI.S` (18 l.) [] ADDA.W	(A0)+,A2	;3 / OR.B	D0,(A2,D4.W)	;5
- `PASS_1.S` (18 l.) [] MAIN	LEA	FIC,A0 / LEA	BUF,A1
