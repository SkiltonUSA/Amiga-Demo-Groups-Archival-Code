; The Dream Warriors Intro  -  Coded by Robert Nagajek - February 1990

			INCDIR		"DevPac2:Includes/"
            INCLUDE     "Registers.asm"
            INCLUDE		"AmigaLib.asm"

PauseLength	equ			4
ScrollSpeed	EQU			2					; speed of text
WaveSpeed	EQU			1					; speed of wave
WaveWidth	EQU			1					; width of wave
MaxTwist	EQU			$f					; maximum "twisting"
VertTwist	EQU			1 					; vertical twist count

sWidth      EQU         352
sHeight     EQU         290
sDepth      EQU         1
sMemory     EQU         sWidth*sHeight/8

Fwm			EQU			$ffff>>ScrollSpeed
Bshift		EQU			(16-ScrollSpeed)<<12
ScrCount	EQU			16/ScrollSpeed

ColThick	EQU			2

			section		TdwIntro1,code_c

; turn off interrupts, own blitter

            movea.l     4,a6
            lea         Glib,a1
            moveq       #0,d0
            jsr         _LVOOpenLibrary(a6) ; open graphics.library

            move.l      d0,GlibVal
            movea.l     GlibVal,a6
            jsr         _LVOWaitBlit(a6)

            movea.l     GlibVal,a6
            jsr         _LVOOwnBlitter(a6)  ; own blitter

            movea.l     4,a6                ; addr of exec.library
            jsr         _LVODisable(a6)     ; turn off interrupts

; point copper list to the screen

            move.l      #Picture,d0
            move.w      #sDepth-1,d2
            lea         CopList,a0

CopyPic:    move.l      d0,d1
            move.w      d1,6(a0)
            swap        d1
            move.w      d1,2(a0)
            addi.l      #sMemory,d0
            adda.l      #8,a0
            dbf         d2,CopyPic

			lea			Main,a0
			lea			CopColours,a1
			move.w		#$6301,d0			; verical scan position
			move.w		#ColThick,d1		; how many lines thick
			clr.w		d2					; horizontal scroll value
			moveq		#1,d3				; value to add to d2
			move.b		#VertTwist,d4		; vertical count for the twist
			move.w		#143,d7				; do 144 times

MainCop:	move.w		d0,(a0)+
			move.w		#$ff00,(a0)+
			move.w		#$0102,(a0)+
			move.w		d2,(a0)+
			subq.b		#1,d4
			bne			MainCop1
			move.b		#VertTwist,d4
			add.w		d3,d2
			cmp.w		#MaxTwist,d2
			bne			MainCop0
			move.w		#-1,d3
			bra			MainCop1
MainCop0:	tst.w		d2
			bne			MainCop1
			move.w		#1,d3
MainCop1:	move.w		#$0182,(a0)+
			move.w		(a1),(a0)+
			addi.w		#$0100,d0
			subq.w		#1,d1
			bne			MainCop2
			move.w		#ColThick,d1
			addq.l		#2,a1
MainCop2:	dbf			d7,MainCop

InitSpr:	lea			Sprites,a0			; sprite data structure
			lea			SpritePos,a1		; sprite positions
			move.w		#23,d0				; vertical position
			move.w		#95,d7				; do it 96 times

InitSpr1:	move.w		(a1)+,d1			; get sprite position
			add.w		#113,d1
			move.b		d0,(a0)+			; move lower 8 bits to (a0)
			move.w		d1,d2
			lsr.w		d2
			move.b		d2,(a0)+			; move upper 8 bits to (a0)
			move.w		d0,d2
			addq.w		#1,d2
			move.b		d2,(a0)+			; sprite is 1 line high
			swap		d2
			lsl.w		d2
			and.b		#$01,d1
			or.w		d2,d1
			move.w		d0,d2
			swap		d2
			lsl.b		#2,d2
			or.b		d2,d1
			move.b		d1,(a0)+
			move.l		#$ffffffff,(a0)+
			addq.w		#3,d0				; increment vertical count
			dbf			d7,InitSpr1

			lea			CopList+10,a0
			move.l		#Sprites,d0
			move.w		d0,4(a0)
			swap		d0
			move.w		d0,(a0)
			lea			8(a0),a0
			moveq		#6,d7
			move.l		#BlankSprite,d0

InitSpr2:	move.w		d0,4(a0)
			swap		d0
			move.w		d0,(a0)
			swap		d0
			lea			8(a0),a0
			dbf			d7,InitSpr2

			lea			Reflect+6,a0
			move.l		#Picture+44*220,d0
			move.w		#71,d2				; do 72 lines

Mirror:		move.l		d0,d1
			move.w		d1,4(a0)
			swap		d1
			move.w		d1,0(a0)
			subi.l		#88,d0
			adda.l		#16,a0
			dbf			d2,Mirror

            lea         _custom,a1
            move.l      #CopList,cop1lch(a1)    ; use copper list
            move.w      #0,copjmp1(a1)          ; start copper going

; initialize screen values

            move.w      #$0200!(sDepth<<12),bplcon0(a1)	; lo-res
            move.w      #$0000,bplcon1(a1)	; no horizontal scroll
            move.w		#$0000,bplcon2(a1)	; normal priority
            move.w      #$1771,diwstrt(a1)	; start of display
            move.w      #$39d1,diwstop(a1)	; end of display
            move.w      #$0030,ddfstrt(a1)	; write to DDFSTRT
            move.w      #$00d4,ddfstop(a1)	; write to DDFSTOP
            move.w      #$0000,bpl1mod(a1)	; set modulo to 0 for odd bpls
            move.w      #$0000,bpl2mod(a1)	; sed modulo to 0 for even bpls
			move.w		#%1000010111101111,dmacon(a1)
			move.w		#%0000000000010000,dmacon(a1)
			move.w		#$0fff,color17(a1)
			move.w		#$0fff,color18(a1)
			move.w		#$0fff,color19(a1)

            moveq       #(1<<sDepth)-1,d0	; do 2 times
            lea         Colours,a0          ; address of screen colours
            lea         color00(a1),a1      ; chip colour registers
CopyCol:    move.w      (a0)+,(a1)+         ; copy colours across
            dbf         d0,CopyCol

InitScroll:	move.l		#Text,TextPtr		; set pointer to begin of text
			move.w		#1,ScrollCount		; scroll counter
			move.l		#SineTable,SinePtr	; beginning of sine table
			clr.w		PauseValue

WaitScan:	move.l		_custom+vposr,d0
            and.l       #$0001ff00,d0
            cmp.l       #$00013000,d0
            bne         WaitScan

;			move.w		#$579,_custom+color00

			tst.w		PauseValue
			beq			TheScroll
			subq.w		#1,PauseValue
			bra			CopySin

TheScroll:	subq.w		#1,ScrollCount
			bne			Scroll
			move.w		#ScrCount,ScrollCount

; this bit gets the next letter

NoPause:	clr.l		d0
			movea.l		TextPtr,a0
			move.b		(a0)+,d0
			cmp.b		#255,d0
			bne			NotEnd
			movea.l		#Text,a0
			move.b		#32,d0

NotEnd:		cmp.b		#'@',d0
			bne			NotEnd0
			move.w		#PauseLength*50,PauseValue
			move.l		a0,TextPtr
			bra			CopySin

NotEnd0:	move.l		a0,TextPtr
			sub.b		#32,d0
			clr.l		d1
			divu		#20,d0
			move.b		d0,d1
			clr.w		d0
			swap		d0
			movea.l		#Font,a0
			mulu		#640,d1
			add.l		d0,d0
			add.l		d0,a0
			add.l		d1,a0

; a0 now points to the font graphic in memory

			moveq		#15,d0				; font is 16 lines high
			lea			Backup+44,a1		; destination

; copy the font to the backup screen

CopyFont:	move.w		(a0),(a1)
			adda.l		#40,a0
			adda.l		#48,a1
			dbf			d0,CopyFont

; now move the scroll to the left

Scroll:		lea			_custom,a0

WaitBlit:   btst		#6,dmaconr(a0)
			bne			WaitBlit

			move.l		#Backup,bltapth(a0)
			move.l		#Backup-2,bltdpth(a0)
			move.w		#0,bltamod(a0)
			move.w		#0,bltdmod(a0)
			move.w		#Fwm,bltafwm(a0)
			move.w		#$ffff,bltalwm(a0)
			move.w		#$09f0!Bshift,bltcon0(a0)
			move.w		#$0000,bltcon1(a0)
			move.w		#$0418,bltsize(a0)

CopySin:	lea			_custom,a0

WaitBlit2:	btst		#6,dmaconr(a0)
			bne			WaitBlit2

; first, clear the viewing screen

			move.l		#Picture+44*74,bltdpth(a0)
			move.w		#$0000,bltdmod(a0)
			move.w		#$0100,bltcon0(a0)
			move.w		#$0000,bltcon1(a0)
			move.w		#$2416,bltsize(a0)

WaitBlit3:	btst		#6,dmaconr(a0)
			bne			WaitBlit3

;			move.w		#$975,color00(a0)

			movea.l		SinePtr,a1			; current sine position
			movea.l		#Backup,a2			; source bitmap
			movea.l		#Picture+44*137,a3
			move.w		#87,d7				; do 88 times
			move.w		#%1111000000000000,d6	; mask value
			move.w		#46,bltamod(a0)
			move.w		#42,bltcmod(a0)
			move.w		#42,bltdmod(a0)
			move.w		#$0bfa,bltcon0(a0)
			move.w		#$0000,bltcon1(a0)
			move.w		#$ffff,bltalwm(a0)

DrawSin:	btst		#6,dmaconr(a0)
			bne			DrawSin
			clr.w		d0
			move.b		(a1),d0				; get sine value
			lea			WaveWidth(a1),a1	; go to next
			cmp.l		#EndOfSine,a1		; end of sine table?
			blt			NotEnd1				; no, keep going
			move.l		#SineTable,a1		; yes, reset pointer

NotEnd1:	ext.w		d0					; change d0 into word value
			muls		#44,d0				; get screen offset
			add.l		a3,d0				; d0 now has dest address

			move.l		a2,bltapth(a0)		; source to blitter a
			move.l		d0,bltcpth(a0)
			move.l		d0,bltdpth(a0)		; dest to blitter d
			move.w		d6,bltafwm(a0)		; mask bits
			move.w		#$0401,bltsize(a0)	; start blitter

			lsr.w		#4,d6				; rotate d6 4 bits to the right
			bne			NotRotated			; no, go forward
			move.w		#%1111000000000000,d6	; reset d6's value
			adda.l		#2,a2				; increment source address
			adda.l		#2,a3				; increment destination address

NotRotated:	dbf			d7,DrawSin

			move.l		SinePtr,d0
			add.l		#WaveSpeed,d0
			cmp.l		#EndOfSine,d0
			blt			NotEnd2
			move.l		#SineTable,d0
NotEnd2:	move.l		d0,SinePtr

;			move.w		#$000,_custom+color00

            btst        #6,$bfe001			; wait for user to press
            bne         WaitScan			; mouse button


; restore the system

            movea.l     4,a6
            jsr         _LVOEnable(a6)

            movea.l     GlibVal,a6
            move.l      $26(a6),_custom+cop1lch ; restore copper-list pointer

            jsr         _LVODisownBlitter(a6)
            move.w      #%1000000000110000,_custom+dmacon   ; sprite disk on

            move.b      $bfe001,d0          ; get the power led value
            and.b       #%11111101,d0       ; turn on the power led
            move.b      d0,$bfe001          ; place it back

            moveq       #0,d0               ; tell AmigaDOS everything's OK
            rts                             ; end of program

;***************************************************************************

Glib        DC.B        'graphics.library',0
GlibVal		DS.L		1

; the copper list

CopList:	DC.W		$00e0,$0000,$00e2,$0000
			dc.w		$0120,$0000,$0122,$0000,$0124,$0000,$0126,$0000
			dc.w		$0128,$0000,$012a,$0000,$012c,$0000,$012e,$0000
			dc.w		$0130,$0000,$0132,$0000,$0134,$0000,$0136,$0000
			dc.w		$0138,$0000,$013a,$0000,$013c,$0000,$013e,$0000

Main:		DS.W		144*6				; prog puts stuff here

Reflect:	DC.W		$f001,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0fff
			DC.W		$f101,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0fff
			DC.W		$f201,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0fff
			DC.W		$f301,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0001
			DC.W		$f401,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0001
			DC.W		$f501,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0002
			DC.W		$f601,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0002
			DC.W		$f701,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0003
			DC.W		$f801,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0003
			DC.W		$f901,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0004
			DC.W		$fa01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0004
			DC.W		$fb01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0005
			DC.W		$fc01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0005
			DC.W		$fd01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0006
			DC.W		$fe01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0006
			DC.W		$ff01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0007
			DC.W		$ffdf,$fffe,$00e0,$0000,$00e2,$0000,$0182,$0007
			DC.W		$0101,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0008
			DC.W		$0201,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0008
			DC.W		$0301,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0009
			DC.W		$0401,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0009
			DC.W		$0501,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000a
			DC.W		$0601,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000a
			DC.W		$0701,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000b
			DC.W		$0801,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000b
			DC.W		$0901,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000c
			DC.W		$0a01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000c
			DC.W		$0b01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000d
			DC.W		$0c01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000d
			DC.W		$0d01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000e
			DC.W		$0e01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000e
			DC.W		$0f01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1001,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1101,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1201,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1301,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1401,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1501,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1601,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1701,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1801,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000f
			DC.W		$1901,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000e
			DC.W		$1a01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000e
			DC.W		$1b01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000d
			DC.W		$1c01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000d
			DC.W		$1d01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000c
			DC.W		$1e01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000c
			DC.W		$1f01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000b
			DC.W		$2001,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000b
			DC.W		$2101,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000a
			DC.W		$2201,$ff00,$00e0,$0000,$00e2,$0000,$0182,$000a
			DC.W		$2301,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0009
			DC.W		$2401,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0009
			DC.W		$2501,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0008
			DC.W		$2601,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0008
			DC.W		$2701,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0007
			DC.W		$2801,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0007
			DC.W		$2901,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0006
			DC.W		$2a01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0006 
			DC.W		$2b01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0005
			DC.W		$2c01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0005
			DC.W		$2d01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0004
			DC.W		$2e01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0004
			DC.W		$2f01,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0003
			DC.W		$3001,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0003
			DC.W		$3101,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0002
			DC.W		$3201,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0002
			DC.W		$3301,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0001
			DC.W		$3401,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0001
			DC.W		$3501,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0000
			DC.W		$3601,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0000
			DC.W		$3701,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0000
			DC.W		$3801,$ff00,$00e0,$0000,$00e2,$0000,$0182,$0fb7

; end copper list by waiting for the impossible

            DC.W        $ffff,$fffe         ; wait for h=254, v=255

; the copper list colours for the main scroll

CopColours:
	dc.w	$100,$200,$300,$400,$500,$600,$700,$800,$900,$a00,$b00,$c00,$d00,$e00,$f00
	dc.w	$f10,$f20,$f30,$f40,$f50,$f60,$f70,$f80,$f90,$fa0,$fb0,$fc0,$fd0,$fe0,$ff0
	dc.w	$ff1,$ff2,$ff3,$ff4,$ff5,$ff6,$ff7,$ff8,$ff9,$ffa,$ffb,$ffc,$ffd,$ffe,$fff
	dc.w	$fee,$fdd,$fcc,$fbb,$faa,$f88,$f66,$f44,$f22,$f00,$e00,$d00,$c00,$b00,$a00
	dc.w	$900,$800,$700,$600,$500,$400,$300,$200,$100


; the character font

Font		INCBIN		"DevPac2:Data/IntroFont"


			EVEN

SinePtr		ds.l		1					; points to the sine table

SineTable:
    DC.B 0,2,4,6,8,11,13,15,17,19,22,24,26
    DC.B 28,30,32,34,35,37,39,41,42,44,46,47,49
    DC.B 50,51,52,54,55,56,57,58,59,59,60,61,61
    DC.B 61,62,62,62,62,63,62,62,62,62,61,61,61
    DC.B 60,59,59,58,57,56,55,54,52,51,50,49,47
    DC.B 46,44,42,41,39,37,35,34,32,30,28,26,24
    DC.B 22,19,17,15,13,11,8,6,4,2,-1,-3,-5
    DC.B -7,-9,-12,-14,-16,-18,-20,-23,-25,-27,-29,-31,-33
    DC.B -35,-36,-38,-40,-42,-43,-45,-47,-48,-50,-51,-52,-53
    DC.B -55,-56,-57,-58,-59,-60,-60,-61,-62,-62,-62,-63,-63
    DC.B -63,-63,-63,-63,-63,-63,-63,-62,-62,-62,-61,-60,-60
    DC.B -59,-58,-57,-56,-55,-53,-52,-51,-50,-48,-47,-45,-43
    DC.B -42,-40,-38,-36,-35,-33,-31,-29,-27,-25,-23,-20,-18
    DC.B -16,-14,-12,-9,-7,-5,-3

EndOfSine:	ds.b		1

PauseValue	ds.w		1

; the scrolly text goes here ...

Text		DC.B		'THE DREAM WARRIORS HAVE RISEN TO PRESE'
			DC.B		'NT ANOTHER NEW IMPORT........THE DREAM'
       		DC.B  		' WARRIORS ARE      WARHAMMER       @  '
       		DC.B		'  THE SHADOW MASTER    @     DEATH HO'
			DC.B 		'UND      @    DR FEELGOOD       @    H'
			DC.B		'EADBANGER       @  HERR WOLF        @ '
			DC.B		'   ROGER RAMJET      @    IMAGE          @'
			DC.B		'   THE POWERSLAVE     @   THIS VERY S'
			DC.B		'HORT PRE RELEASE INTRO WAS CODED BY RO'
			DC.B		'GER RAMJET   TO CONTACT THE BEST WRITE'
			DC.B		' TO      P.O. BOX 542      @    GOSNELLS'
			DC.B		' W.A.     @      6110          @......BYE '
			DC.B		'FOR NOW.....       '         		



; the 255 ends the text, so don't get rid of it!

			DC.B		255
			
; the colours

			EVEN

Colours		DC.W		$000,$c95

SpritePos:
	dc.w    42,229,305,256,281,25,172,159,37,334,247,187,341
    dc.w    112,336,328,188,198,236,247,260,234,159,117,55,259
    dc.w    191,149,19,270,180,198,260,232,81,163,45,170,19
    dc.w    127,201,348,102,231,330,133,313,280,333,113,145,149
    dc.w    257,77,77,268,240,252,328,92,181,166,48,170,214
	dc.w    62,115,86,200,285,43,3,25,59,250,184,328,215
	dc.w    195,253,153,36,120,293,321,159,68,289,201,298,40
	dc.w    345,204,216,244,299

SprSpeed:
	dc.w    1,2,3,2,3,2,1,1,2,3,2,2,3
    dc.w    1,3,3,2,2,2,2,2,2,1,1,3,2
    dc.w    2,1,2,3,2,2,2,2,3,1,3,1,2
    dc.w    1,2,3,1,2,3,1,3,3,3,1,1,1
    dc.w    2,3,1,3,2,2,3,1,2,1,2,1,2
    dc.w    3,1,3,2,3,1,1,2,1,2,2,3,2
    dc.w    2,2,1,3,1,3,3,1,2,3,2,3,1
    dc.w    3,2,2,2,3

BlankSprite:	dc.w	$0000,$0000

			section		TdwIntro2,bss_c

ScrollCount	DS.W		1
ScrSpd		DS.W		1
TextPtr		DS.L		1

Picture		DS.B		sMemory*sDepth

; this is the "backup" scroll, where the chars are first placed

Backup		DS.B		48*16

Sprites		ds.w		96*4+2

