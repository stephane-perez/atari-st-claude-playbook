# ggnkua/ASM/Mcoder/demos : 51 fichiers, 38902 lignes


## Mcoder/demos/BIGSPR
- `BIGSPR14.S` (1879 l.) [scrolltext, rasters, sprites] FINAL	EQU	0	;0=CODE EN ABSOLU / LOAD_TEXT = 0		;0=CHARGE SCROLLER.BIN
- `FINAL.S` (269 l.) [] OUTPUT	FINAL.TOS / START = $6000
- `HUF11.S` (488 l.) [] INVERSE=1	;1=inversion des 12 premiers octets / save=1		;1=sauvegarde
- `PACK17.S` (1418 l.) [packer] amliorations apportes le 02/04/90 / + affichage du temps mis pour la compression
- `SINUS.S` (93 l.) [] TABLEX: / DC.W	144,145,147,149,151,152,154,156,158,159,161,163,165,166,168,170
- `SPACE.S` (37 l.) [] LEA	$40000,A0 / CMP.B	#',',D0
- `TEXT.S` (53 l.) [] MOULINETTE DE SCROLLER-TEXTE / LOAD=$40000

## Mcoder/demos/CUBE
- `CUBE7.S` (5331 l.) [scrolltext, overscan, 3D, musique/digi, blitter/STE] CPU=1			;0=TPS CPU / XGAUCHE=40+16
- `MESS1.S` (393 l.) [3D] MESSAGE1 / DC.B	$EF,$0B		;OK
- `MOUL2.S` (84 l.) [] reformatte le source gnr par EASY-RIDER / source=$90000
- `STRIPPE.S` (28 l.) [] SOURCE=$80000 / DEST=$100000

## Mcoder/demos/FINAL
- `CALC.S` (459 l.) [3D] CALCUL DE LA MATRICE CONSTANTE DE PROJECTION / CHANGE L'ANGLE DE ROTATION ET CALCULE LES SINUS ET COSINUS ASSOCIES
- `DRAW17.S` (758 l.) [] nouvelle version 16/04/90 / affichage dans un bitplane en mmoire en option
- `FIL29.S` (2123 l.) [scrolltext, 3D, tunnel/zoom/plasma, musique/digi] OUTPUT	FIL.PRG / FINAL = 0	;0=CODE FINAL
- `MESSAGE.S` (28 l.) [] THIS IS THE CONTRIBUTION OF MCODER TO THIS DEMO-DISK. / CREDITS FOR THIS DEMO : CODE BY MCODER, MUZAK BY MAD MAX
- `OBJETS.S` (1650 l.) [3D] OPT	O+,OW- / DRAW	MACRO
- `TEXT.S` (55 l.) [] MOULINETTE DE SCROLLER-TEXTE / LOAD=$40000

## Mcoder/demos/FULLSCR
- `FINAL.S` (269 l.) [] OUTPUT	FINAL.TOS / START=$10000
- `HUF10.S` (440 l.) [] INVERSE=1	;1=inversion des 12 premiers octets / blk	macro
- `MESS.S` (108 l.) [] A6=FIN FONTE OPTIMISEE / A5=FIN MESSAGE OPTIMISE
- `NEW15.S` (2878 l.) [scrolltext, overscan, sprites, musique/digi, copier/compression] AMELIORER : / - COULEURS DU FOND
- `PACK14.S` (1116 l.) [] si TOPO8=1 -> gaintop=4 puis 3... / si TOPO8=0 -> gaintop=5 puis 4 puis 3...

## Mcoder/demos/LINE
- `DRAW10.S` (454 l.) [] nouvelle version 16/04/90 / affichage dans un bitplane en mmoire
- `DRAW12.S` (463 l.) [] nouvelle version 16/04/90 / affichage dans un bitplane en mmoire
- `DRAW14.S` (815 l.) [] nouvelle version 16/04/90 / affichage dans un bitplane en mmoire en option
- `DRAW15.S` (841 l.) [] nouvelle version 16/04/90 / affichage dans un bitplane en mmoire en option
- `DRAW16.S` (748 l.) [] nouvelle version 16/04/90 / affichage dans un bitplane en mmoire en option
- `DRAW4.S` (402 l.) [] 1er essai de fast-draw (pas terrible) / avantage : marche dans tous les cas !
- `DRAW41.S` (405 l.) [] 1er essai de fast-draw (pas terrible) / avantage : marche dans tous les cas !
- `DRAW42.S` (412 l.) [] COUNT	EQU	0	;0=COMPTE NB PIXELS / 1er essai de fast-draw (pas terrible)
- `DRAW5.S` (414 l.) [] initial	equ	127	;ou 0 ??? / 2eme essai de fast-draw (pas terrible)
- `DRAW51.S` (417 l.) [] initial	equ	127	;ou 0 ??? / 2eme essai de fast-draw (pas terrible)
- `DRAW52.S` (417 l.) [] initial	equ	127	;ou 0 ??? / 2eme essai de fast-draw (pas terrible)
- `DRAW6.S` (405 l.) [] 1er essai de fast-draw (pas terrible) / avantage : marche dans tous les cas !
- `DRAW7.S` (296 l.) [] 3me essai de fast-draw (pas terrible) / avantage : marche dans tous les cas !
- `DRAW8.S` (453 l.) [] opt	o+,OW-,T- / ORG	$800		;OPTIMISATION ULTIME ???
- `DRAW81.S` (468 l.) [] opt	o+,OW-,T- / ORG	$800		;OPTIMISATION ULTIME ???
- `DRAW9.S` (461 l.) [] 3me essai de fast-draw (SUPER) / avantage : marche dans tous les cas !
- `NEW.S` (136 l.) [] opt	o+,ow- / milieu		equ	160
- `NEW2.S` (137 l.) [] opt	o+,ow- / milieu		equ	160
- `NEW3.S` (148 l.) [] opt	o+,ow-,T- / ORG	$800		;OPTIMISATION ULTIME ???
- `NEWDRAW.S` (138 l.) [] opt	o+,ow-,m+ / DXSUPDY	MACRO
- `NEWDRAW2.S` (258 l.) [] opt	o+,ow-,m+ / DXSUPDY	MACRO

## Mcoder/demos/MAGNUM
- `DEMO55.S` (2873 l.) [scrolltext, rasters, sprites, 3D, chargeur/boot] opt	o+,t- / MUSIX	equ	0		;1=pas de musique
- `EXTRA.S` (1294 l.) [sprites, 3D] ifeq	SPRITES / add	#144,d0
- `MUSIX22.S` (2646 l.) [3D, musique/digi] NEWMUS	EQU	4*16 / PROGRAMME QUI S'AUTOMODIFIE (PLUS DE VARIABLES)

## Mcoder/demos/MINI3D
- `3D6.S` (876 l.) [3D, musique/digi, packer] 3D demo part / Please enjoy this little demo by moving the mouse.

## Mcoder/demos/NORTH
- `DRAW12.S` (463 l.) [] nouvelle version 16/04/90 / affichage dans un bitplane en mmoire
- `MESSAGE.S` (29 l.) [3D] SO, YOU FINALLY DECIDED TO QUIT US. / BEFORE EVERYTHING IS FINISHED, LET'S TAKE A LOOK AT THIS
- `NORTH26.S` (2000 l.) [scrolltext, 3D, musique/digi] OUTPUT	a:NORTH.PRG / FINAL = 1
- `TEXT.S` (76 l.) [] MOULINETTE DE SCROLLER-TEXTE / LOAD=$40000
