; The Dream Warriors Intro  -  Coded by Robert Nagajek - February 1990

; Original paths were:
; incdir ram:Includes/
; incdir "Nagajek1:Includes/"
; include "df0:includes/Registers.asm"
; include "df0:includes/AmigaLib.asm"
            include     "compat.i"

GlowSpeed	equ			4
GlowDepth	equ			3
PauseLength	equ			4
ScrollSpeed	equ			2					; speed of text
WaveSpeed	equ			1					; speed of wave
WaveWidth	equ			1					; width of wave

sWidth      equ         352
ScrollRows  equ         147             ; original source rows 74 through 220
WaveTop     equ         37              ; display source row 85 here
            ifd         MYSTIX_GOLD
LogoTop     equ         136             ; PAL capture rows 110 through 176
SignRows    equ         67
WaterTop    equ         LogoTop+SignRows+3
LogoRows    equ         SignRows*2+3
            else
LogoTop     equ         135             ; centred in the visible PAL area
LogoRows    equ         68
            endc
LogoBottom  equ         LogoTop+LogoRows
MirrorTop   equ         171
MirrorRows  equ         113
Ink         equ         $f12            ; contrast against the lettering
LogoPlane   equ         sWidth*LogoRows/8
sMemory     equ         sWidth*ScrollRows/8

Fwm			equ			$ffff>>ScrollSpeed
Bshift		equ			(16-ScrollSpeed)<<12
ScrCount	equ			16/ScrollSpeed

ColThick	equ			2

			section		TdwIntro1,code

; turn off interrupts, own blitter

            movem.l     d2-d7/a2-a6,-(sp)
            movea.l     4,a6
            lea         Glib,a1
            moveq       #0,d0
            jsr         _LVOOpenLibrary(a6) ; open graphics.library

            tst.l       d0
            bne.s       OpenOK
            moveq       #20,d0
            bra         ReturnDOS
OpenOK:     move.l      d0,GlibVal
            movea.l     GlibVal,a6
            move.l      34(a6),-(sp)        ; GfxBase.ActiView
            suba.l      a1,a1
            jsr         _LVOLoadView(a6)
            jsr         _LVOWaitTOF(a6)
            jsr         _LVOWaitTOF(a6)
            jsr         _LVOOwnBlitter(a6)  ; own blitter
            jsr         _LVOWaitBlit(a6)

            movea.l     4,a6                ; addr of exec.library
            jsr         _LVODisable(a6)     ; turn off interrupts
            move.w      _custom+dmaconr,d0
            and.w       #$07ff,d0
            or.w        #$8000,d0
            move.w      d0,-(sp)
            move.w      #$01e0,_custom+dmacon

; Point the Copper at the four consecutive Chip RAM planes of the selected artwork.
            lea         LogoPointers,a0
            move.l      #LogoPixels,d0
            moveq       #3,d7
SetPlane:   move.w      d0,6(a0)
            swap        d0
            move.w      d0,2(a0)
            swap        d0
            add.l       #LogoPlane,d0
            lea         8(a0),a0
            dbf         d7,SetPlane

; With the wave in bitplane 1, each logo colour has two palette slots.
; A set text bit selects red above the seam and the logo colour below.
            lea         LogoPalette+6,a0      ; skip transparent colour zero
            lea         LogoPens+2,a1
            lea         BehindPens+2,a2
            moveq       #14,d7
SetLogoPens:    move.w      (a0),(a1)
            move.w      (a0),(a2)
            addq.l      #4,a0
            addq.l      #8,a1
            addq.l      #4,a2
            dbf         d7,SetLogoPens

            move.l      #Picture,Front
            move.l      #Picture2,Back
            bsr         SetDisplay

InitSpr:	lea			Sprites,a0			; sprite data structure
			lea			SpritePos,a1		; sprite positions
			lea			SpriteCol,a2		; sprite colours
			lea			ColTab,a3			; table for colours
			move.w		#26,d0				; vertical position
			move.w		#95,d7				; do it 96 times

InitSpr1:	move.b		d0,(a0)+			; store vstart low 8 bits
			move.w		(a1)+,d1			; get sprite position
			add.w		#113,d1				; get correct screen position
			move.w		d1,d2
			lsr.w		d2					; store upper 8 bits
			move.b		d2,(a0)+
			move.w		d0,d2				; vert pos
			addq.w		#1,d2				; increment vert pos by 1
			move.b		d2,(a0)+
			lsr.w		#8,d2
			and.b		#$01,d2
			lsl.b		d2
			and.b		#$01,d1
			or.b		d2,d1
			move.w		d0,d2
			lsr.w		#8,d2
			and.b		#$01,d2
			lsl.b		#2,d2
			or.b		d2,d1
			move.b		d1,(a0)+
			move.w		(a2)+,d1			; get sprite colour
			lsl.w		#2,d1
			move.l		0(a3,d1),(a0)+		; store value
			addq.w		#3,d0				; increment vertical count
			dbf			d7,InitSpr1

			lea			CopSpr+2,a0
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

            bra         StartDisplay

; Both the wave and its reflection must read the same completed frame.
SetDisplay: move.l      Front,d0
            add.l       #44*(85-74),d0
            lea         ScrollPointer,a0
            move.w      d0,6(a0)
            swap        d0
            move.w      d0,2(a0)
            lea         Reflect+6,a0
            move.l      Front,d0
            add.l       #44*(218-74),d0
            ifd         MYSTIX_GOLD
; Advance one phase every two PAL frames. The doubled delay nibble
; shifts odd and even planes together, avoiding colour fringes.
            addq.w      #1,RippleClock
            move.w      RippleClock,d3
            lsr.w       #1,d3
            and.w       #31,d3
            lea         RippleDelay(pc),a2
            endc
            moveq       #MirrorRows-1,d2
; Point only the text plane backwards. A negative odd-plane modulo
; would reverse two of the four logo planes as well.
Mirror:     move.w      d0,4(a0)
            swap        d0
            move.w      d0,(a0)
            swap        d0
            sub.l       #44,d0
            ifd         MYSTIX_GOLD
            cmp.w       #MirrorTop+MirrorRows-1-WaterTop,d2
            bhi.s       DryRow
            cmp.w       #MirrorTop+MirrorRows-LogoBottom,d2
            blo.s       DryRow
            move.b      0(a2,d3.w),13(a0)  ; low byte of BPLCON1
            addq.w      #2,d3
            and.w       #31,d3
DryRow:     lea         20(a0),a0
            cmp.w       #MirrorTop+MirrorRows-1-(LogoTop+SignRows),d2
            bne.s       NoWaterPens
            lea         WaterPensEnd-WaterPens(a0),a0
NoWaterPens:
            else
            lea         16(a0),a0
            endc
            cmp.w       #MirrorRows-(LogoBottom-MirrorTop),d2
            bne.s       NoBandEnd
            lea         20(a0),a0      ; single plane and sprite colours
NoBandEnd:  cmp.w       #MirrorRows-(256-MirrorTop),d2
            bne.s       NoWrap
            addq.l      #4,a0          ; Copper wait at the PAL wrap
NoWrap:     dbf         d2,Mirror
            rts

            ifd         MYSTIX_GOLD
RippleClock: dc.w       0
RippleDelay: dc.b       $11,$11,$11,$22,$22,$22,$22,$22
             dc.b       $22,$22,$22,$22,$22,$11,$11,$11
             dc.b       $11,$11,$11,$00,$00,$00,$00,$00
             dc.b       $00,$00,$00,$00,$00,$11,$11,$11
            endc

StartDisplay:
            lea         _custom,a1
            move.l      #CopList,cop1lch(a1)    ; use copper list
            move.w      #0,copjmp1(a1)          ; start copper going

; initialize screen values

            move.w      #$1200,bplcon0(a1) ; one plane above the logo
            move.w      #$0000,bplcon1(a1)	; no horizontal scroll
            move.w		#$0000,bplcon2(a1)	; normal priority
            move.w      #WaveTop*256+$71,diwstrt(a1)	; start of display
            move.w      #$39d1,diwstop(a1)	; end of display
            move.w      #$0030,ddfstrt(a1)	; write to DDFSTRT
            move.w      #$00d4,ddfstop(a1)	; write to DDFSTOP
            move.w      #$0000,bpl1mod(a1)	; set modulo to 0 for odd bpls
            move.w      #$0000,bpl2mod(a1)	; sed modulo to 0 for even bpls
			move.w		#$83e0,dmacon(a1)   ; master, planes, Copper, blitter, sprites

InitScroll:	move.l		#ScrollText,TextPtr	; set pointer to begin of text
			move.w		#1,ScrollCount		; scroll counter
			move.l		#SineTable,SinePtr	; beginning of sine table
			clr.w		PauseValue
			move.w		#$111,GlowDir
			move.w		#GlowDepth,GlowCount
			move.w		#GlowSpeed,GlowCount2

			bsr			mt_init

WaitScan:	move.l		_custom+vposr,d0
			and.l		#$0001ff00,d0
			cmp.l		#(MirrorTop+MirrorRows)*256,d0 ; last mirror fetch complete
			bne			WaitScan

            bsr         mt_music            ; one tracker tick per PAL frame
            move.l      Front,d0
            move.l      Back,Front
            move.l      d0,Back
            bsr         SetDisplay

			subq.w		#1,GlowCount2
			bne			Glow1
			move.w		#GlowSpeed,GlowCount2
			lea			StarCols,a0
			move.w		GlowDir,d7
			add.w		d7,2(a0)
			add.w		d7,6(a0)
			add.w		d7,10(a0)
            move.w      2(a0),LowerStars+2
            move.w      6(a0),LowerStars+6
            move.w      10(a0),LowerStars+10
			subq.w		#1,GlowCount
			bne			Glow1
			move.w		#GlowDepth,GlowCount
			move.w		GlowDir,d6
			muls		#-1,d6
			move.w		d6,GlowDir
Glow1:

MoveSpr:	lea			SprSpeed,a0
			lea			SpritePos,a1
			lea			Sprites+1,a2
			move.w		#95,d7				; do 96 times

MoveSpr1:	move.w		(a1),d0				; get position
			sub.w		(a0)+,d0			; subtract x pos
			bge			MoveSpr2			; OK if x>=0
			add.w		#351,d0				; put back to right
MoveSpr2:	move.w		d0,(a1)+			; store new x pos
			add.w		#113,d0				; calc real position
			move.w		d0,d1
			lsr.w		d1
			move.b		d1,(a2)+
			addq.l		#1,a2
			and.b		#$01,d0
			and.b		#%11111110,(a2)
			or.b		d0,(a2)
			lea			6(a2),a2
			dbf			d7,MoveSpr1


;			move.w		#$f27,_custom+color00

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
			movea.l		#ScrollText,a0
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

			move.l		Back,bltdpth(a0)
			move.w		#$0000,bltdmod(a0)
			move.w		#$0100,bltcon0(a0)
			move.w		#$0000,bltcon1(a0)
			move.w		#ScrollRows*64+22,bltsize(a0)

WaitBlit3:	btst		#6,dmaconr(a0)
			bne			WaitBlit3

			movea.l		SinePtr,a1			; current sine position
			movea.l		#Backup,a2			; source bitmap
            movea.l     Back,a3
            lea         44*(154-74)(a3),a3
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
            ; Keep the 16-row letters between rows 107 and 217.
            move.w      d0,d1
            asr.w       #2,d1
            sub.w       d1,d0
            muls        #44,d0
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

WaitFrame:  btst        #6,dmaconr(a0)
            bne.s       WaitFrame

;			move.w		#$000,_custom+color00

            btst        #6,$bfe001			; wait for user to press
            bne         WaitScan			; mouse button


; restore the system

			bsr			mt_end

            movea.l     GlibVal,a6
            jsr         _LVOWaitBlit(a6)
            move.w      #$01e0,_custom+dmacon
            move.l      $26(a6),_custom+cop1lch ; restore copper-list pointer
            move.w      #0,_custom+copjmp1
            move.w      (sp)+,_custom+dmacon
            movea.l     4,a6
            jsr         _LVOEnable(a6)
            movea.l     GlibVal,a6
            jsr         _LVODisownBlitter(a6)
            movea.l     (sp)+,a1
            jsr         _LVOLoadView(a6)
            jsr         _LVOWaitTOF(a6)
            jsr         _LVOWaitTOF(a6)
            movea.l     GlibVal,a1
            movea.l     4,a6
            jsr         _LVOCloseLibrary(a6)

            moveq       #0,d0               ; tell AmigaDOS everything's OK
ReturnDOS:  movem.l     (sp)+,d2-d7/a2-a6
            rts                             ; end of program


; Replacement for the missing NoiseTrackerCode.asm.
            include     "medina.i"

;------------------------------------------------------------------

			section		TdwIntro2,data_c

Glib        dc.b        'graphics.library',0
            even
GlibVal		ds.l		1

; the copper list				

CopList
    dc.w $100,$1200,$102,0,$104,0,$180,0,$182,0
ScrollPointer:
    dc.w $e0,0,$e2,0

StarCols
	dc.w $1a2,$444,$1a4,$888,$1a6,$ccc

CopSpr
    dc.w $120,$0,$122,$0,$124,$0,$126,$0
    dc.w $128,$0,$12A,$0,$12C,$0,$12E,$0
    dc.w $130,$0,$132,$0,$134,$0,$136,$0
    dc.w $138,$0,$13A,$0,$13C,$0,$13E,$0

; Keep the logo still. Hardware fine scroll shifts all odd planes together,
; so the original per-line sideways wobble would shear two logo planes.
; The blitter still draws the sine wave in four-pixel strips.
LogoPointers:
    dc.w $e4,0,$e6,0,$e8,0,$ea,0
    dc.w $ec,0,$ee,0,$f0,0,$f2,0

; Red through yellow to white, then back to scarlet before the frame.
Line        set 55
Shade       set 0
    rept 15
    dc.w Line*256+1,$fffe,$182,$f00+Shade*16
Line        set Line+2
Shade       set Shade+1
    endr
Shade       set 0
    rept 16
    dc.w Line*256+1,$fffe,$182,$ff0+Shade
Line        set Line+1
Shade       set Shade+1
    endr
Shade       set 14
    rept 15
    dc.w Line*256+1,$fffe,$182,$f00+Shade*17
Line        set Line+1
Shade       set Shade-1
    endr
    dc.w (LogoTop-1)*256+1,$fffe,$182,Ink
LogoPens:
Pen         set $184
    rept 15
    dc.w Pen,0,Pen+2,Ink
Pen         set Pen+4
    endr
    dc.w LogoTop*256+1,$fffe,$100,$5200

; The blank scanline between the two waves is enough to change priority.
    dc.w (MirrorTop-1)*256+1,$fffe,$182,$00a
BehindPens:
Pen         set $186
    rept 15
    dc.w Pen,0
Pen         set Pen+4
    endr

Reflect:
Line        set MirrorTop
    rept MirrorRows
    ifeq Line-LogoBottom
    dc.w ((Line&255)*256)+1,$fffe,$100,$1200
LowerStars:
    dc.w $1a2,$444,$1a4,$888,$1a6,$ccc
    endc
    ifeq Line-256
    dc.w $ffdf,$fffe           ; wait past PAL raster 255 before wrapping
    endc
    dc.w ((Line&255)*256)+1,$fffe,$e0,0,$e2,0
    iflt Line-224
    dc.w $182,$00a+(Line-MirrorTop)/10
    else
    dc.w $182,$00f+((Line-224)/8)*$10
    endc
    ifd MYSTIX_GOLD
    dc.w $102,0              ; patched only on the surface of the water
    ifeq Line-LogoTop-SignRows
; Reuse the gold pens for a darker gradient during the gap. The blue
; scroller passes behind the solid sign and over the water.
WaterPens:
    dc.w $184,$100,$186,$13f,$188,$110,$18a,$13f,$18c,$210,$18e,$13f
    dc.w $190,$310,$192,$13f,$194,$320,$196,$13f,$198,$420,$19a,$13f
    dc.w $19c,$431,$19e,$13f,$1a0,$531,$1a2,$13f,$1a4,$541,$1a6,$13f
    dc.w $1a8,$642,$1aa,$13f,$1ac,$752,$1ae,$13f,$1b0,$863,$1b2,$13f
    dc.w $1b4,$974,$1b6,$13f,$1b8,$a85,$1ba,$13f,$1bc,$b96,$1be,$13f
WaterPensEnd:
    endc
    endc
Line        set Line+1
    endr
; Without a stop here, DMA walks forwards again from the final mirror
; row and shows an upright copy along the lower overscan edge.
    dc.w ((Line&255)*256)+1,$fffe,$100,$0200
    dc.w $ffff,$fffe

            ifd         MYSTIX_GOLD
LogoPalette: incbin     "mystix.bin",0,64
LogoPixels: incbin      "mystix.bin",64
            else
LogoPalette: incbin     "paralax.bin",0,64
LogoPixels: incbin      "paralax.bin",64
            endc
LogoEnd:
            ifne        LogoEnd-LogoPixels-LogoPlane*4
            fail        "Wrong size for logo bitplanes"
            endc

; The surviving sine scroller uses 16x16 replacement letters.
            ifd         MYSTIX_GOLD
Font        incbin      "mystix-font.bin"
            else
Font        incbin      "recovery-fonts.bin",0,3200
            endc

			even

SinePtr		ds.l		1					; points to the sine table

SineTable:
    dc.b 0,2,4,6,8,11,13,15,17,19,22,24,26
    dc.b 28,30,32,34,35,37,39,41,42,44,46,47,49
    dc.b 50,51,52,54,55,56,57,58,59,59,60,61,61
    dc.b 61,62,62,62,62,63,62,62,62,62,61,61,61
    dc.b 60,59,59,58,57,56,55,54,52,51,50,49,47
    dc.b 46,44,42,41,39,37,35,34,32,30,28,26,24
    dc.b 22,19,17,15,13,11,8,6,4,2,-1,-3,-5
    dc.b -7,-9,-12,-14,-16,-18,-20,-23,-25,-27,-29,-31,-33
    dc.b -35,-36,-38,-40,-42,-43,-45,-47,-48,-50,-51,-52,-53
    dc.b -55,-56,-57,-58,-59,-60,-60,-61,-62,-62,-62,-63,-63
    dc.b -63,-63,-63,-63,-63,-63,-63,-62,-62,-62,-61,-60,-60
    dc.b -59,-58,-57,-56,-55,-53,-52,-51,-50,-48,-47,-45,-43
    dc.b -42,-40,-38,-36,-35,-33,-31,-29,-27,-25,-23,-20,-18
    dc.b -16,-14,-12,-9,-7,-5,-3

EndOfSine:
            even                         ; PauseValue is a word on the 68000

PauseValue	ds.w		1

; the scrolly text goes here ...

            ifd         MYSTIX_GOLD
ScrollText  dc.b        'Imported by Mystix, graphics by Tarquinn, code by Rojet Ramject and WarHammer....'
            dc.b        ' greeting to all.  This is a place holder Text'
            dc.b        '                  '
            else
ScrollText	dc.b		' P A R A L A X      P A R A L A X '
			dc.b		' IMPORTED BY PARALAX  WESTERN  AUSTRALIA   GREETS'
			dc.b		' TO ALL OUR FANS AND CONTACTS HERE AND OVER SEAS'
			dc.b		' NO TIME FOR FULL GREETS SO WE WILL CATUL8R.... '
			dc.b		' INTRO CODED BY ROGER RAMJET 90.   GRAPHICS BY TARQUIN      '
			dc.b		' '
			dc.b		' '
			dc.b		' '
			dc.b		' '
			dc.b		' '
			dc.b		' '
			dc.b		' '
			dc.b		' '
			dc.b		' '
			dc.b		' '
			dc.b		'       '
			
			
			
            endc

; the 255 ends the text, so don't get rid of it!

			dc.b		255

            even
SpritePos:
; The supplied file had test sequences before semicolons and the original
; random positions after them. Restore the 96 production values.
	dc.w    123,64,0,9,69,312,137,211,173,67,56,180,125
    dc.w    16,177,344,250,350,309,159,260,279,22,143,208,112
    dc.w    174,122,115,246,297,23,43,251,298,58,257,148,136
    dc.w    291,62,20,283,288,249,65,176,270,5,21,261,236
    dc.w    31,106,266,236,279,267,17,17,40,232,349,183,20
    dc.w    4,225,255,90,79,286,2,86,5,153,149,143,190
    dc.w    32,7,63,277,308,115,183,79,161,53,205,239,146
    dc.w    200,245,169,286,71

SpriteCol:
	dc.w    2,1,2,1,2,2,1,1,1,2,1,1,1
    dc.w    1,1,1,0,1,2,1,0,2,1,1,2,0
    dc.w    1,0,2,1,0,2,2,2,2,0,0,1,2
    dc.w    2,0,1,1,2,1,2,0,2,1,0,1,1
    dc.w    1,0,1,1,0,2,0,1,2,0,1,0,2
    dc.w    2,0,1,2,0,1,2,0,2,1,1,1,0
    dc.w    0,2,0,0,2,2,1,1,1,1,0,0,1
    dc.w    0,2,2,2,0

ColTab:
	dc.l	$10000000,$00001000,$10001000

SprSpeed:
; As above, use the 96 production speeds retained in the comments.
	dc.w    1,2,3,2,3,2,1,1,2,3,2,2,3
    dc.w    7,6,3,2,2,2,2,2,2,1,1,3,2
    dc.w    2,1,2,3,2,2,2,2,3,1,3,1,2
    dc.w    1,2,3,1,2,3,1,3,3,3,1,1,1
    dc.w    2,3,1,3,2,2,3,1,2,1,2,1,2
    dc.w    3,1,3,2,3,1,1,2,1,2,2,3,2
    dc.w    2,2,1,3,1,3,3,1,2,3,2,3,1
    dc.w    3,2,2,2,3

BlankSprite	dc.w		$0000,$0000

; Paula reads the six samples directly from the original MOD in Chip RAM.
            even
mt_silence: dc.l        0
mt_data:    incbin      "medina.mod"
mt_dataEnd:
            ifne        mt_dataEnd-mt_data-234840
            fail        "Expected the supplied Funky Cold Medina MOD"
            endc

;------------------------------------------------------------------

			section		TdwIntro3,bss_c

ScrollCount	ds.w		1
ScrSpd		ds.w		1
TextPtr		ds.l		1
GlowDir		ds.w		1
GlowCount	ds.w		1
GlowCount2	ds.w		1

Front       ds.l        1
Back        ds.l        1
Picture     ds.b        sMemory
Picture2    ds.b        sMemory
; this is the "backup" scroll, where the chars are first placed

            ds.w        1                   ; scroll destination begins at Backup-2
Backup		ds.b		48*16

Sprites		ds.w		96*4+2


