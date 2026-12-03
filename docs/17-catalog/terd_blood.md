# terd/1989_1994/CODE/BLOOD : 141 fichiers, 118302 lignes


## BLOOD/3D_STUFF
- `3D_OBJ1.S` (1464 l.) [3D] DONNEE_INIT = -370 / NB_PTS_=8+6
- `3D_UTIL.S` (1558 l.) [3D] NB_PTS_=8 / X1	EQU	0
- `BLASTER3.S` (2982 l.) [scrolltext, overscan, copier/compression] NB_PTS_=8 / X1	EQU	0
- `DPACKDAT.S` (325 l.) [packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `PACK_DAT.S` (66 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `RAZTER_W.S` (1028 l.) [3D] NB_PTS_=30 / MAIN	CLR.L	-(SP)
- `TEST_OBJ.S` (1284 l.) [3D] DONNEE_INIT = 256 / NB_PTS_=8
- `USE_IT.S` (1728 l.) [3D, packer, copier/compression] FLAG_INIT = 2 / TIME1 = 250+5	;Vbls pendant lesquelles le zoom est actif
- `UTILIT_R.S` (1694 l.) [3D] FLAG_INIT = 2 / TIME1 = 250+5	;Vbls pendant lesquelles le zoom est actif

## BLOOD/DOTS_ETC
- `ANNEX1.S` (25 l.) [] lea	img+34,a0 / lea	buf,a1
- `ANNEX1B.S` (55 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `ANNEX2.S` (14 l.) [] LEA	IMG+34,A0 / LEA	BUF,A1
- `ANNEX2B.S` (46 l.) [] CLR.L	-(SP) / TRAP	#1
- `ANNEX3.S` (14 l.) [] LEA	IMG+34,A0 / LEA	BUF,A1
- `CADRES2.S` (266 l.) [] NB_PASSES	=	25 / MAIN	CLR.L	-(SP)
- `DÉBUT.S` (1119 l.) [packer] DONNEE_INIT	= 220 / TIME_F	= 252+2
- `PRG1.S` (3209 l.) [3D, tunnel/zoom/plasma, packer] BLOOD - Prog2: / - Montagnes fractales
- `PRG2.S` (3354 l.) [3D, tunnel/zoom/plasma, packer] BLOOD - Prog2: / - Montagnes fractales

## BLOOD/DOTS_ETC2
- `ANNEX1.S` (25 l.) [] lea	img+34,a0 / lea	buf,a1
- `ANNEX1B.S` (55 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `ANNEX2.S` (14 l.) [] LEA	IMG+34,A0 / LEA	BUF,A1
- `ANNEX2B.S` (46 l.) [] CLR.L	-(SP) / TRAP	#1
- `ANNEX3.S` (14 l.) [] LEA	IMG+34,A0 / LEA	BUF,A1
- `ANNEX3B.S` (103 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `CADRES2.S` (266 l.) [] NB_PASSES	=	25 / MAIN	CLR.L	-(SP)
- `DÉBUT.S` (1119 l.) [packer] DONNEE_INIT	= 220 / TIME_F	= 252+2
- `PRG2.S` (3437 l.) [3D, tunnel/zoom/plasma, packer] BLOOD - Prog2: / - Montagnes fractales
- `PRG2B.S` (3470 l.) [3D, packer] DONNEE_INIT	= 220 / DONNEE_INIT2	= 150
- `ULT_DEZ.S` (352 l.) [musique/digi] MAIN	CLR.L	-(SP) / TRAP	#1

## BLOOD/FLAG
- `DRAPO2.S` (408 l.) [] PAS_X = 3 / PAS_Y = 3
- `DRAPO3.S` (534 l.) [chargeur/boot] PAS_X = 3 / PAS_Y = 3

## BLOOD/INVERTED/BLASTER
- `BLASTER.S` (1278 l.) [scrolltext, overscan, copier/compression] il faut 52 lignes pour le vaisseau / 0000	Fond	|	40
- `BLASTER2.S` (1935 l.) [scrolltext, overscan, copier/compression] il faut 52 lignes pour le vaisseau / PENSER A LE FAIRE SLALOMER ENTRE LES LETTRES!!
- `BLASTER3.S` (2073 l.) [scrolltext, overscan, copier/compression] il faut 52 lignes pour le vaisseau / PENSER A LE FAIRE SLALOMER ENTRE LES LETTRES!!
- `CYCLES.S` (75 l.) [] CLR.L	-(SP) / TRAP	#1
- `DELTAPK2.S` (1988 l.) [overscan, 3D] Version 12*(A0)+ ... / CONTRL	EQU	4
- `DELTA_PK.S` (1971 l.) [overscan, 3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `INTÉGRÉ.S` (585 l.) [] LIGNE 1 / N	SET	0
- `LOG_EXP2.S` (353 l.) [3D] MAIN	CLR.L	-(SP) / TRAP	#1
- `MEGASCR2.S` (839 l.) [scrolltext, overscan, copier/compression] 0000	Fond	| / 0001	Damier	|
- `RAZTERS.S` (238 l.) [rasters, overscan] LEA	NEW_PILE,A7 / PEA	0.W
- `RT_POLY.S` (665 l.) [] FAIT : PRISE DES COORDONNEES POUR N POINTS / FABRIC. DES TABLEAUX DE REMPLISSAGE GAUCHE ET DROIT SUR 200 LIGNES
- `RT_ZAP.S` (20 l.) [] INIT	MOVE	#160,D7 / SUB	#160,D6
- `RT_ZAP2.S` (42 l.) [] INIT	MOVE	#160,D7 / SUB	#160,D6
- `RT_ZAP3.S` (46 l.) [] INIT	MOVE	#160,D7 / SUB	#160,D6
- `RT_ZAP4.S` (113 l.) [] TBL4:	LEA	TABLE_A4,A0 / .DEBT	CLR.L	(A0)+
- `Z2SCREEN.S` (1059 l.) [rasters, overscan] LEA	NEW_PILE,A7 / PEA	0.W
- `Z_SCREEN.S` (603 l.) [rasters, overscan] LEA	NEW_PILE,A7 / PEA	0.W

## BLOOD/INVERTED/WIP
- `CUBES3.S` (1880 l.) [overscan, 3D] X1	EQU	0 / Y1	EQU	2
- `DELTA_1.S` (742 l.) [] X1	EQU	0 / Y1	EQU	2
- `DISPLAY.S` (49 l.) [] CLR.L	-(SP) / TRAP	#1
- `DISPLAY2.S` (218 l.) [rasters, overscan] CLR.L	-(SP) / TRAP	#1
- `DO_OMBRE.S` (1093 l.) [] X1	EQU	0 / Y1	EQU	2
- `HC_FULL.S` (1720 l.) [rasters, overscan, 3D] CONTRL	EQU	4 / PTSIN	EQU	12
- `SHORTCUT.S` (1373 l.) [rasters, overscan] LEA	NEW_PILE,A7 / PEA	0.W
- `TEST_1.S` (221 l.) [overscan] clr.l	-(sp) / trap	#1
- `VAISSEAU.S` (736 l.) [] X1	EQU	0 / Y1	EQU	2

## BLOOD/LOGO_KEYBOARD
- `BLOOD.S` (521 l.) [overscan] PROGRAM: / CLR.L	-(SP)
- `FULLHARD.S` (436 l.) [overscan] Fullscreen + Hardscroll. (Zappy/Holocaust) / PROGRAM:
- `HC_LOGO.S` (586 l.) [overscan, copier/compression] PROGRAM: / CLR.L	-(SP)
- `KEYBOARD.S` (190 l.) [] Gestion du clavier. / Explications: cette routine est directement tire d'un mini-jeu inclus

## BLOOD/MISC
- `3D_UTIL.S` (1558 l.) [3D] NB_PTS_=8 / X1	EQU	0
- `BLASTER3.S` (2982 l.) [scrolltext, overscan, copier/compression] NB_PTS_=8 / X1	EQU	0
- `CODE_GEN.S` (307 l.) [] ON PREPARE LE CODE GENERE DES SPRITES / LEA	BUF_COD_GEN,A6
- `DPACKDAT.S` (325 l.) [packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `EXEMPLE.S` (74 l.) [sprites] EXEMPLE DE PROGRAMME DE LECTURE D'UN *.BNK / STRUCTURE D'UN .BNK :
- `KEOPS_1.S` (250 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `LOAD_IT.S` (247 l.) [chargeur/boot] MAIN	CLR.L	-(SP) / TRAP	#1
- `MAD1.S` (37 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `P.S` (129 l.) [] CLR.L	-(SP) / TRAP	#1
- `PACK_DAT.S` (66 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `RAZTER_W.S` (1028 l.) [3D] NB_PTS_=30 / MAIN	CLR.L	-(SP)
- `SYNTAX.S` (80 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `TEST_COL.S` (18 l.) [] d0-->d3:x1,y1,x2,y2 du premier carr / d4-->d7:x1,y1,x2,y2 du second carr
- `TEST_OBJ.S` (1284 l.) [3D] DONNEE_INIT = 256 / NB_PTS_=8
- `ULTIME.S` (2072 l.) [3D, packer, copier/compression] MODE:	EQU	0 / PIC_ALGO:	EQU	0
- `UNPACK3.S` (290 l.) [packer] UNPACK source for SPACKERv3	(C)THE FIREHAWKS'92 / in	a0: even address start packed block
- `USE_IT.S` (1728 l.) [3D, packer, copier/compression] FLAG_INIT = 2 / TIME1 = 250+5	;Vbls pendant lesquelles le zoom est actif
- `UTILIT_R.S` (1694 l.) [3D] FLAG_INIT = 2 / TIME1 = 250+5	;Vbls pendant lesquelles le zoom est actif

## BLOOD/MISC2
- `3D_UTIL.S` (1558 l.) [3D] NB_PTS_=8 / X1	EQU	0
- `BLASTER3.S` (2982 l.) [scrolltext, overscan, copier/compression] NB_PTS_=8 / X1	EQU	0
- `DPACKDAT.S` (325 l.) [packer, copier/compression] MODE=1 depack data from a0 to a0 / MODE=0 depack data from a0 to a1 (RESTORE SPACE a 1 inutile! si MODE=0
- `EXEMPLE.S` (74 l.) [sprites] EXEMPLE DE PROGRAMME DE LECTURE D'UN *.BNK / STRUCTURE D'UN .BNK :
- `P.S` (129 l.) [] CLR.L	-(SP) / TRAP	#1
- `PACK_DAT.S` (66 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `RAZTER_W.S` (1028 l.) [3D] NB_PTS_=30 / MAIN	CLR.L	-(SP)
- `TEST_COL.S` (18 l.) [] d0-->d3:x1,y1,x2,y2 du premier carr / d4-->d7:x1,y1,x2,y2 du second carr
- `TEST_OBJ.S` (1284 l.) [3D] DONNEE_INIT = 256 / NB_PTS_=8
- `ULTIME.S` (2072 l.) [3D, packer, copier/compression] MODE:	EQU	0 / PIC_ALGO:	EQU	0
- `USE_IT.S` (1728 l.) [3D, packer, copier/compression] FLAG_INIT = 2 / TIME1 = 250+5	;Vbls pendant lesquelles le zoom est actif
- `UTILIT_R.S` (1694 l.) [3D] FLAG_INIT = 2 / TIME1 = 250+5	;Vbls pendant lesquelles le zoom est actif

## BLOOD/MISC3
- `HEARTBAL.S` (2817 l.) [3D] Cheater 320*200= 513.6 lignes/VBL! / + le coeff multiplicatif
- `OBJET2.S` (2888 l.) [3D] Cheater 320*200= 513.6 lignes/VBL! / + le coeff multiplicatif
- `OBJ_FULL.S` (2967 l.) [rasters, overscan, 3D] Cheater V5 	= 513.6 lignes/VBL! / + le coeff multiplicatif
- `TRY.S` (21 l.) [] LEA	PRG,A0 / LEA	BUF,A1

## BLOOD/MISC3/SPV3_S
- `UNPACK3.S` (290 l.) [packer] UNPACK source for SPACKERv3	(C)THE FIREHAWKS'92 / in	a0: even address start packed block

## BLOOD/MISC4
- `3D_ROUTY.S` (1085 l.) [3D] NB_PTS_=8 / X1	EQU	0
- `DEC_PC1.S` (249 l.) [copier/compression] JUSTE POUR RIRE. / 138 OCTETS DE CODE POUR DECOMPACTER UNE PC1,
- `LOG_EXP.S` (67 l.) [] Formules de rotation 3 axes: / X'=X[SIN(T)SIN(U)SIN(V)+COS(T)COS(V)]+Y[COS(T)SIN(U)SIN(V)-SIN(T)COS(V
- `LOG_EXP2.S` (388 l.) [3D] MAIN	CLR.L	-(SP) / TRAP	#1
- `RT_POLY.S` (630 l.) [] FAIT : PRISE DES COORDONNEES POUR N POINTS / FABRIC. DES TABLEAUX DE REMPLISSAGE GAUCHE ET DROIT SUR 200 LIGNES
- `STARS.S` (433 l.) [3D] ROTATIONS V.2: A PEU PRES 400 ETOILES EN TEMPS REEL PAR VBL! / MAIN	CLR.L	-(SP)
- `STARS2.S` (466 l.) [3D] ROTATIONS V.2: A PEU PRES 400 ETOILES EN TEMPS REEL PAR VBL! / MAIN	CLR.L	-(SP)
- `ZIK_72.S` (18 l.) [] SWITCHBLADE (0,1) / PREPA	LEA	ZIK,A0

## BLOOD/MISC5
- `SAV_GFX.S` (16 l.) [] LEA	IMG+34,A0 / LEA	BUF,A1
- `TST.S` (424 l.) [chargeur/boot, packer] MAIN	CLR.L	-(SP) / TRAP	#1

## BLOOD/MORPH
- `HOLOMORF.S` (91 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `MORPH_1.S` (271 l.) [] CLR.L	-(SP) / TRAP	#1
- `TRY.S` (470 l.) [] cette source comporte la routine de remplissage convexe... / MAIN	CLR.L	-(SP)
- `ZIK_1.S` (23 l.) [] ZIKO.ZIK FAIT 25000.B / MAIN	CLR.L	-(SP)

## BLOOD/ROTO_WAVE
- `AFF_BMP3.S` (399 l.) [overscan] VIEWER FULL DE BMP EN COULEUR STE (POUR LE STF C'EST TOUT BETE!) / BORD_GAUCHE	MACRO
- `ROTO_1.S` (428 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `ROTO_2.S` (392 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `SMALLCUB.S` (3013 l.) [rasters, overscan, 3D] Cheater V4 	= 513.6 lignes/VBL! / + le coeff multiplicatif
- `SOV_GFX.S` (21 l.) [] LEA	PIC+2,A0 / LEA	BUF,A1
- `TUN_PRE.S` (976 l.) [3D, tunnel/zoom/plasma] NB_PTS_PER_CERCLE = 60 / NB_CERCLE = 80
- `VAGUE_1.S` (187 l.) [] 5476 POINTS / MAIN	CLR.L	-(SP)
- `VAGUE_2.S` (190 l.) [] 5476 POINTS / MAIN	CLR.L	-(SP)
- `VAGUE_3.S` (218 l.) [] 7396 POINTS / MAIN	CLR.L	-(SP)

## BLOOD/SHADOW
- `ANX1.S` (174 l.) [] MAIN	CLR.L	-(SP) / TRAP	#1
- `FADE.S` (89 l.) [] NEXT_IMG / LEA	2(A0),A0
- `INTRO.S` (1078 l.) [] X1	EQU	0 / X2	EQU	4
- `INTRO2P4.S` (1271 l.) [] X1	EQU	0 / X2	EQU	4
- `INTRO_P2.S` (821 l.) [] X1	EQU	0 / X2	EQU	4
- `INTRO_P3.S` (199 l.) [copier/compression] CLR.L	-(SP) / TRAP	#1
- `INTRO_P4.S` (1009 l.) [] X1	EQU	0 / X2	EQU	4
- `INTRO_P5.S` (824 l.) [] X1	EQU	0 / X2	EQU	4
- `INT_P4_5.S` (1279 l.) [] X1	EQU	0 / X2	EQU	4
- `SAMPLE.S` (135 l.) [] CLR.L	-(SP) / TRAP 	#1
- `SAVE_LOG.S` (16 l.) [] lea	img+34,a0 / lea	buf,a1
- `SHADOW.S` (2150 l.) [tunnel/zoom/plasma, packer] X1	EQU	0 / X2	EQU	4
- `SHADOW2.S` (2441 l.) [tunnel/zoom/plasma, packer] X1	EQU	0 / X2	EQU	4

## BLOOD/SHADOW2
- `FADE.S` (89 l.) [] NEXT_IMG / LEA	2(A0),A0
- `INTRO.S` (1063 l.) [] X1	EQU	0 / X2	EQU	4
- `INTRO2P4.S` (1271 l.) [] X1	EQU	0 / X2	EQU	4
- `INTRO_P2.S` (817 l.) [] X1	EQU	0 / X2	EQU	4
- `INTRO_P3.S` (199 l.) [copier/compression] CLR.L	-(SP) / TRAP	#1
- `INTRO_P4.S` (1009 l.) [] X1	EQU	0 / X2	EQU	4
- `INTRO_P5.S` (824 l.) [] X1	EQU	0 / X2	EQU	4
- `INT_P4_5.S` (1241 l.) [] X1	EQU	0 / X2	EQU	4
- `SAVE_LOG.S` (16 l.) [] lea	img+34,a0 / lea	buf,a1
