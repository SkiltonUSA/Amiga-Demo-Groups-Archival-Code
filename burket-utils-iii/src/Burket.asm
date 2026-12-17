; The Dream Warriors Intro  -  Coded by Robert Nagajek - February 1990

; Burket Utils III reconstruction from the related GenAm listing and HERR.
            include     "includes/Registers.asm"
            include     "includes/AmigaLib.asm"

GlowSpeed   equ         4
GlowDepth   equ         3
PauseLength equ         4
ScrollSpeed equ         2                   ; speed of text
WaveSpeed   equ         1                   ; speed of wave
WaveWidth   equ         1                   ; width of wave
MaxTwist    equ         $f                  ; maximum "twisting"
VertTwist   equ         1                   ; vertical twist count
Wave2Speed  equ         10                  ; how many vblanks to wait
Wave2Depth  equ         1                   ; depth of top wave
Wave3Speed  equ         1

sWidth      equ         352
sHeight     equ         290
sDepth      equ         1
sDepth2     equ         1                   ; second bitplane depth
sMemory     equ         sWidth*sHeight/8

Fwm         equ         $ffff>>ScrollSpeed
Bshift      equ         (16-ScrollSpeed)<<12
ScrCount    equ         16/ScrollSpeed

ColThick    equ         2

            section     TdwIntro1,code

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
            lea         CopList,a0
            move.w      d0,6(a0)
            swap        d0
            move.w      d0,2(a0)
            lea         8(a0),a0
            move.l      #Picture2,d0
            move.w      d0,6(a0)
            swap        d0
            move.w      d0,2(a0)

InitSpr:    lea         Sprites,a0          ; sprite data structure
            lea         SpritePos,a1        ; sprite positions
            lea         SpriteCol,a2        ; sprite colours
            lea         ColTab,a3           ; table for colours
            move.w      #26,d0              ; vertical position
            move.w      #95,d7              ; do it 96 times

InitSpr1:   move.b      d0,(a0)+            ; store vstart low 8 bits
            move.w      (a1)+,d1            ; get sprite position
            addi.w       #113,d1             ; get correct screen position
            move.w      d1,d2
            lsr.w       d2                  ; store upper 8 bits
            move.b      d2,(a0)+
            move.w      d0,d2               ; vert pos
            addq.w      #1,d2               ; increment vert pos by 1
            move.b      d2,(a0)+
            lsr.w       #8,d2
            andi.b       #$01,d2
            lsl.b       d2
            andi.b       #$01,d1
            or.b        d2,d1
            move.w      d0,d2
            lsr.w       #8,d2
            andi.b       #$01,d2
            lsl.b       #2,d2
            or.b        d2,d1
            move.b      d1,(a0)+
            move.w      (a2)+,d1            ; get sprite colour
            lsl.w       #2,d1
            move.l      0(a3,d1),(a0)+      ; store value
            addq.w      #3,d0               ; increment vertical count
            dbf         d7,InitSpr1

            lea         CopSpr+2,a0
            move.l      #Sprites,d0
            move.w      d0,4(a0)
            swap        d0
            move.w      d0,(a0)
            lea         8(a0),a0
            moveq       #6,d7
            move.l      #BlankSprite,d0

InitSpr2:   move.w      d0,4(a0)
            swap        d0
            move.w      d0,(a0)
            swap        d0
            lea         8(a0),a0
            dbf         d7,InitSpr2

            lea         Reflect+6,a0
            move.l      #Picture+44*220,d0
            move.l      #24,d3
            move.w      #71,d2              ; do 72 lines

Mirror:     move.l      d0,d1
            move.w      d1,4(a0)
            swap        d1
            move.w      d1,0(a0)
            subi.l      #88,d0
            adda.l      d3,a0
            cmp.l       #Reflect2,a0
            blt         Mirror2
            move.l      #16,d3
Mirror2:    dbf         d2,Mirror

; this sets up the large text on the background screen

            lea         Text1,a1
            lea         Picture2+44*34+Text1Pos,a2
            bsr         DrawFont

            lea         Text2,a1
            lea         Picture2+44*66+Text2Pos,a2
            bsr         DrawFont

            lea         Text3,a1
            lea         Picture2+44*130+Text3Pos,a2
            bsr         DrawFont

            lea         Text4,a1
            lea         Picture2+44*194+Text4Pos,a2
            bsr         DrawFont

            lea         Text5,a1
            lea         Picture2+44*224+Text5Pos,a2
            bsr         DrawFont

; point top text to correct screen position

            move.l      #Picture2+44*34,d0      ; addr of top text
            lea         Wave,a0                 ; addr of copper list
            lea         WaveAddr,a1             ; put screen addr here also
            move.l      #20,d1                  ; how much to add to a0
            move.w      #57,d7                  ; do 58 lines

WaveText:   move.w      d0,10(a0)               ; store addrs in copper list
            swap        d0
            move.w      d0,6(a0)
            swap        d0
            move.l      d0,(a1)+                ; store to WaveAddr
            addi.l       #44,d0
            add.l       d1,a0
            cmp.l       #Main,a0
            bne         WaveText1
            move.l      #24,d1
WaveText1:  dbf         d7,WaveText

            lea         _custom,a0
            move.l      #$ffffffff,bltafwm(a0)
            clr.w       bltamod(a0)
            move.w      #24,bltdmod(a0)
            move.l      #Logo,bltapth(a0)
            move.l      #Picture2+46*130+16,bltdpth(a0)
            move.w      #$09f0,bltcon0(a0)
            move.w      #$0000,bltcon1(a0)
            move.w      #$054a,bltsize(a0)

            lea         _custom,a1
            move.l      #CopList,cop1lch(a1)    ; use copper list
            move.w      #0,copjmp1(a1)          ; start copper going

; initialize screen values

            move.w      #$2600,bplcon0(a1)  ; lo-res
            move.w      #$0000,bplcon1(a1)  ; no horizontal scroll
            move.w      #$0000,bplcon2(a1)  ; normal priority
            move.w      #$1771,diwstrt(a1)  ; start of display
            move.w      #$39d1,diwstop(a1)  ; end of display
            move.w      #$0030,ddfstrt(a1)  ; write to DDFSTRT
            move.w      #$00d4,ddfstop(a1)  ; write to DDFSTOP
            move.w      #$0000,bpl1mod(a1)  ; set modulo to 0 for odd bpls
            move.w      #$0000,bpl2mod(a1)  ; sed modulo to 0 for even bpls
            move.w      #%1000010111100000,dmacon(a1)
            move.w      #$0847,color09(a1)
            move.w      #$0444,color17(a1)
            move.w      #$0888,color18(a1)
            move.w      #$0ccc,color19(a1)

            moveq       #(1<<sDepth)-1,d0   ; do 2 times
            lea         Colours,a0          ; address of screen colours
            lea         color00(a1),a1      ; chip colour registers
CopyCol:    move.w      (a0)+,(a1)+         ; copy colours across
            dbf         d0,CopyCol

InitScroll: move.l      #ScrollText,TextPtr       ; set pointer to begin of text
            move.w      #1,ScrollCount      ; scroll counter
            move.l      #SineTable,SinePtr  ; beginning of sine table
            clr.w       PauseValue
            move.w      #Wave2Speed,WaveSpeed2
            move.w      #1,WaveDepth
            clr.w       Wavy
            move.w      #$10,WavyDir
            move.w      #2,WavyDir2
            move.w      #Wave3Speed,WavyCount
            move.w      #$111,GlowDir
            move.w      #GlowDepth,GlowCount
            move.w      #GlowSpeed,GlowCount2

            bsr         mt_init

WaitScan:   move.l      _custom+vposr,d0
            andi.l       #$0001ff00,d0
            cmp.l       #$0000fa00,d0
            bne         WaitScan

            subq.w      #1,GlowCount2
            bne         Glow1
            move.w      #GlowSpeed,GlowCount2
            lea         StarCols,a0
            move.w      GlowDir,d7
            add.w       d7,2(a0)
            add.w       d7,6(a0)
            add.w       d7,10(a0)
            subq.w      #1,GlowCount
            bne         Glow1
            move.w      #GlowDepth,GlowCount
            move.w      GlowDir,d6
            muls        #-1,d6
            move.w      d6,GlowDir
Glow1:

;           move.w      #$df2,_custom+color00

            subq.w      #1,WaveSpeed2
            bge         NoWave
            move.w      #Wave2Speed,WaveSpeed2

            lea         WaveStatus,a0
            lea         WaveAddr,a1
            lea         Wave,a2
            move.l      #20,d2
            moveq       #6,d7               ; do 7 times

NewWave:    move.w      (a0),d0             ; get current wave status
            cmp.w       #7,d0               ; at normal position?
            bne         NewWave2            ; no, jump forward
            subq.w      #1,d0               ; yes, decrease by 1
            move.w      #7,d6               ; do 8 lines

NewWave0:   move.w      (a1)+,6(a2)
            move.w      (a1)+,10(a2)
            add.l       d2,a2
            cmp.l       #Main,a2
            blt         NewWave1
            move.l      #24,d2
NewWave1:   dbf         d6,NewWave0

            bra         NewWave8

NewWave2:   move.w      d0,d1               ; d1 = wave graphic offset
            move.w      d1,d3               ; d3 = WaveAddr offset
            add.w       WaveDepth,d3
            cmp.w       #6,d3
            ble         NewWave21
            move.w      #6,d3
NewWave21:  mulu        #4,d3
            tst.w       d1
            beq         NewWave5
            subq.w      #1,d1

NewWave3:   add.l       d2,a2
            cmp.l       #Main,a2
            blt         NewWave4
            move.l      #24,d2
NewWave4:   dbf         d1,NewWave3

NewWave5:   move.w      0(a1,d3.w),6(a2)
            move.w      2(a1,d3.w),10(a2)
            add.l       #32,a1
            move.w      #7,d4
            sub.w       d0,d4

NewWave6:   add.l       d2,a2
            cmp.l       #Main,a2
            blt         NewWave7
            move.l      #24,d2
NewWave7:   dbf         d4,NewWave6

            subq        #1,d0
            bge         NewWave8
            move.w      #7,d0

NewWave8:   move.w      d0,(a0)+
            dbf         d7,NewWave

            addq.w      #1,WaveDepth
            cmp.w       #Wave2Depth+1,WaveDepth
            bne         NoWave
            move.w      #1,WaveDepth

NoWave:     subq.w      #1,WavyCount
            bne         Wavy4
            move.w      #Wave3Speed,WavyCount

            lea         Wave,a0
            move.w      Wavy,d0
            move.w      #$ff0f,d1
            move.w      WavyDir,d3
            move.w      WavyDir2,d5
            move.l      #20,d6
            move.w      #55,d7              ; do 56 times

Wavy1:      move.w      14(a0),d2
            and.w       d1,d2
            or.w        d0,d2
            move.w      d2,14(a0)
            subq.w      #1,d5
            bne         Wavy12
            move.w      #2,d5
            add.w       d3,d0
            cmp.w       #$30,d0
            bne         Wavy11
            move.w      #$10,d0
            move.w      #-$10,d3
            bra         Wavy12
Wavy11:     tst.w       d0
            bge         Wavy12
            move.w      #$10,d0
            move.w      #$10,d3

Wavy12:     add.l       d6,a0
            cmp.l       #Main,a0
            blt         Wavy2
            move.l      #24,d6
Wavy2:      dbf         d7,Wavy1

            subq.w      #1,WavyDir2
            bne         Wavy4
            move.w      #2,WavyDir2

            move.w      WavyDir,d0
            add.w       d0,Wavy
            cmp.w       #$20,Wavy
            bne         Wavy3
            move.w      #-$10,WavyDir
            bra         Wavy4
Wavy3:      tst.w       Wavy
            bne         Wavy4
            move.w      #$10,WavyDir
Wavy4:

;           move.w      #$000,_custom+color00

WaitScan2:  move.l      _custom+vposr,d0
            andi.l       #$0001ff00,d0
            cmp.l       #$00011a00,d0
            bne         WaitScan2

;           move.w      #$a97,_custom+color00

MoveSpr:    lea         SprSpeed,a0
            lea         SpritePos,a1
            lea         Sprites+1,a2
            move.w      #95,d7              ; do 96 times

MoveSpr1:   move.w      (a1),d0             ; get position
            sub.w       (a0)+,d0            ; subtract x pos
            bge         MoveSpr2            ; OK if x>=0
            addi.w       #351,d0             ; put back to right
MoveSpr2:   move.w      d0,(a1)+            ; store new x pos
            addi.w       #113,d0             ; calc real position
            move.w      d0,d1
            lsr.w       d1
            move.b      d1,(a2)+
            addq.l      #1,a2
            andi.b       #$01,d0
            and.b       #%11111110,(a2)
            or.b        d0,(a2)
            lea         6(a2),a2
            dbf         d7,MoveSpr1


;           move.w      #$f27,_custom+color00

            tst.w       PauseValue
            beq         TheScroll
            subq.w      #1,PauseValue
            bra         CopySin

TheScroll:  subq.w      #1,ScrollCount
            bne         Scroll
            move.w      #ScrCount,ScrollCount

; this bit gets the next letter

NoPause:    clr.l       d0
            movea.l     TextPtr,a0
            move.b      (a0)+,d0
            cmp.b       #255,d0
            bne         NotEnd
            movea.l     #ScrollText,a0
            move.b      #32,d0

NotEnd:     cmp.b       #'@',d0
            bne         NotEnd0
            move.w      #PauseLength*50,PauseValue
            move.l      a0,TextPtr
            bra         CopySin

NotEnd0:    move.l      a0,TextPtr
            subi.b       #32,d0
            clr.l       d1
            divu        #20,d0
            move.b      d0,d1
            clr.w       d0
            swap        d0
            movea.l     #Font,a0
            mulu        #640,d1
            add.l       d0,d0
            add.l       d0,a0
            add.l       d1,a0

; a0 now points to the font graphic in memory

            moveq       #15,d0              ; font is 16 lines high
            lea         Backup+44,a1        ; destination

; copy the font to the backup screen

CopyFont:   move.w      (a0),(a1)
            adda.l      #40,a0
            adda.l      #48,a1
            dbf         d0,CopyFont

; now move the scroll to the left

Scroll:     lea         _custom,a0

WaitBlit:   btst        #6,dmaconr(a0)
            bne         WaitBlit

            move.l      #Backup,bltapth(a0)
            move.l      #Backup-2,bltdpth(a0)
            move.w      #0,bltamod(a0)
            move.w      #0,bltdmod(a0)
            move.w      #Fwm,bltafwm(a0)
            move.w      #$ffff,bltalwm(a0)
            move.w      #$09f0!Bshift,bltcon0(a0)
            move.w      #$0000,bltcon1(a0)
            move.w      #$0418,bltsize(a0)

CopySin:    lea         _custom,a0

WaitBlit2:  btst        #6,dmaconr(a0)
            bne         WaitBlit2

; first, clear the viewing screen

            move.l      #Picture+44*74,bltdpth(a0)
            move.w      #$0000,bltdmod(a0)
            move.w      #$0100,bltcon0(a0)
            move.w      #$0000,bltcon1(a0)
            move.w      #$2416,bltsize(a0)

WaitBlit3:  btst        #6,dmaconr(a0)
            bne         WaitBlit3

            movea.l     SinePtr,a1          ; current sine position
            movea.l     #Backup,a2          ; source bitmap
            movea.l     #Picture+44*137,a3
            move.w      #87,d7              ; do 88 times
            move.w      #%1111000000000000,d6   ; mask value
            move.w      #46,bltamod(a0)
            move.w      #42,bltcmod(a0)
            move.w      #42,bltdmod(a0)
            move.w      #$0bfa,bltcon0(a0)
            move.w      #$0000,bltcon1(a0)
            move.w      #$ffff,bltalwm(a0)

DrawSin:    btst        #6,dmaconr(a0)
            bne         DrawSin
            clr.w       d0
            move.b      (a1),d0             ; get sine value
            lea         WaveWidth(a1),a1    ; go to next
            cmp.l       #EndOfSine,a1       ; end of sine table?
            blt         NotEnd1             ; no, keep going
            move.l      #SineTable,a1       ; yes, reset pointer

NotEnd1:    ext.w       d0                  ; change d0 into word value
            muls        #44,d0              ; get screen offset
            add.l       a3,d0               ; d0 now has dest address

            move.l      a2,bltapth(a0)      ; source to blitter a
            move.l      d0,bltcpth(a0)
            move.l      d0,bltdpth(a0)      ; dest to blitter d
            move.w      d6,bltafwm(a0)      ; mask bits
            move.w      #$0401,bltsize(a0)  ; start blitter

            lsr.w       #4,d6               ; rotate d6 4 bits to the right
            bne         NotRotated          ; no, go forward
            move.w      #%1111000000000000,d6   ; reset d6's value
            adda.l      #2,a2               ; increment source address
            adda.l      #2,a3               ; increment destination address

NotRotated: dbf         d7,DrawSin

            move.l      SinePtr,d0
            addi.l       #WaveSpeed,d0
            cmp.l       #EndOfSine,d0
            blt         NotEnd2
            move.l      #SineTable,d0
NotEnd2:    move.l      d0,SinePtr

WaitScan3:  move.l      _custom+vposr,d0
            andi.l       #$0001ff00,d0
            cmp.l       #$00009000,d0
            bne         WaitScan3

            bsr         mt_music

;           move.w      #$000,_custom+color00

            btst        #6,$bfe001          ; wait for user to press
            bne         WaitScan            ; mouse button


; restore the system

            bsr         mt_end

            movea.l     4,a6
            jsr         _LVOEnable(a6)

            movea.l     GlibVal,a6
            move.l      $26(a6),_custom+cop1lch ; restore copper-list pointer

            jsr         _LVODisownBlitter(a6)
            move.w      #%1000000000110000,_custom+dmacon   ; sprite disk on

            move.b      $bfe001,d0          ; get the power led value
            andi.b       #%11111101,d0       ; turn on the power led
            move.b      d0,$bfe001          ; place it back

            moveq       #0,d0               ; tell AmigaDOS everything's OK
            rts                             ; end of program


; this subroutine some large text onto the screen

DrawFont:   move.l      a2,a3
            clr.l       d0
            move.b      (a1)+,d0
            beq         DrawFont2
CalcFont:   subi.b       #32,d0
            clr.l       d1
            divu        #13,d0
            move.b      d0,d1
            clr.w       d0
            swap        d0
            movea.l     #Font2,a0
            mulu        #1120,d1
            mulu        #3,d0
            add.l       d0,a0
            add.l       d1,a0
            move.w      #27,d7              ; do 28 times
DrawFont1:  move.b      (a0)+,(a3)+
            move.b      (a0)+,(a3)+
            move.b      (a0)+,(a3)+
            lea         37(a0),a0
            lea         41(a3),a3
            dbf         d7,DrawFont1
            addq.l      #3,a2
            bra         DrawFont
DrawFont2:  rts

            include     includes/NoiseTrackerCode.asm

;------------------------------------------------------------------

            section     TdwIntro2,data_c

Glib        dc.b        'graphics.library',0
GlibVal     ds.l        1

; the copper list

CopList
    dc.w $E0,$0,$E2,$0,$E4,$0,$E6,$0,$104,$0

StarCols
    dc.w $1a2,$444,$1a4,$888,$1a6,$ccc

CopSpr
    dc.w $120,$0,$122,$0,$124,$0,$126,$0
    dc.w $128,$0,$12A,$0,$12C,$0,$12E,$0
    dc.w $130,$0,$132,$0,$134,$0,$136,$0
    dc.w $138,$0,$13A,$0,$13C,$0,$13E,$0

Wave
    dc.w $3801,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$110
    dc.w $3901,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$221
    dc.w $3a01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$332
    dc.w $3b01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$443
    dc.w $3c01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$554
    dc.w $3d01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$665
    dc.w $3e01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$776
    dc.w $3f01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$886
    dc.w $4001,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$997
    dc.w $4101,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$aa8
    dc.w $4201,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$bb9
    dc.w $4301,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$cca
    dc.w $4401,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$ddb
    dc.w $4501,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$ffc
    dc.w $4601,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$ddb
    dc.w $4701,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$cca
    dc.w $4801,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$bb9
    dc.w $4901,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$aa8
    dc.w $4a01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$997
    dc.w $4b01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$886
    dc.w $4c01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$776
    dc.w $4d01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$665
    dc.w $4e01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$554
    dc.w $4f01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$443
    dc.w $5001,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$332
    dc.w $5101,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$221
    dc.w $5201,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$110
    dc.w $5301,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$847
    dc.w $5401,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$847
    dc.w $5501,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$847
    dc.w $5601,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$847
    dc.w $5701,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$847
    dc.w $5801,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$011
    dc.w $5901,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$011
    dc.w $5a01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$122
    dc.w $5b01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$233
    dc.w $5c01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$244
    dc.w $5d01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$20,$0192,$355
    dc.w $5e01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$467
    dc.w $5f01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$478
    dc.w $6001,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$589
    dc.w $6101,$ff00,$00e4,$0000,$00e6,$0000,$0102,$00,$0192,$69a
    dc.w $6201,$ff00,$00e4,$0000,$00e6,$0000,$0102,$10,$0192,$6ab

Main
    dc.w $6301,$ff00,$00e4,$0000,$00e6,$0000,$0102,$1d,$0182,$100,$0192,$7bc
    dc.w $6401,$ff00,$00e4,$0000,$00e6,$0000,$0102,$2e,$0182,$200,$0192,$8ce
    dc.w $6501,$ff00,$00e4,$0000,$00e6,$0000,$0102,$2f,$0182,$200,$0192,$bdf
    dc.w $6601,$ff00,$00e4,$0000,$00e6,$0000,$0102,$1e,$0182,$300,$0192,$8ce
    dc.w $6701,$ff00,$00e4,$0000,$00e6,$0000,$0102,$1d,$0182,$300,$0192,$7bc
    dc.w $6801,$ff00,$00e4,$0000,$00e6,$0000,$0102,$0c,$0182,$400,$0192,$6ab
    dc.w $6901,$ff00,$00e4,$0000,$00e6,$0000,$0102,$0b,$0182,$400,$0192,$69a
    dc.w $6A01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$1a,$0182,$500,$0192,$589
    dc.w $6B01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$19,$0182,$500,$0192,$478
    dc.w $6C01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$28,$0182,$600,$0192,$467
    dc.w $6D01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$27,$0182,$600,$0192,$355
    dc.w $6E01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$6,$0182,$700,$0192,$244
    dc.w $6F01,$ff00,$00e4,$0000,$00e6,$0000,$0102,$5,$0182,$700,$0192,$233
    dc.w $7001,$ff00,$00e4,$0000,$00e6,$0000,$0102,$4,$0182,$800,$0192,$122
    dc.w $7101,$ff00,$00e4,$0000,$00e6,$0000,$0102,$3,$0182,$800,$0192,$011
    dc.w $7201,$ff00,$0102,$2,$0182,$900,$0192,$011
    dc.w $7301,$ff00,$0102,$1,$0182,$900,$0192,$847
    dc.w $7401,$ff00,$0102,$0,$0182,$A00,$0192,$847
    dc.w $7501,$ff00,$0102,$1,$0182,$A00,$0192,$847
    dc.w $7601,$ff00,$0102,$2,$0182,$B00,$0192,$847
    dc.w $7701,$ff00,$0102,$3,$0182,$B00,$0192,$847
    dc.w $7801,$ff00,$0102,$4,$0182,$C00,$0192,$847
    dc.w $7901,$ff00,$0102,$5,$0182,$C00,$0192,$847
    dc.w $7A01,$ff00,$0102,$6,$0182,$D00,$0192,$847
    dc.w $7B01,$ff00,$0102,$7,$0182,$D00,$0192,$847
    dc.w $7C01,$ff00,$0102,$8,$0182,$E00,$0192,$847
    dc.w $7D01,$ff00,$0102,$9,$0182,$E00,$0192,$847
    dc.w $7E01,$ff00,$0102,$a,$0182,$F00,$0192,$847
    dc.w $7F01,$ff00,$0102,$b,$0182,$F00,$0192,$847
    dc.w $8001,$ff00,$0102,$c,$0182,$F10,$0192,$847
    dc.w $8101,$ff00,$0102,$d,$0182,$F10,$0192,$847
    dc.w $8201,$ff00,$0102,$e,$0182,$F20,$0192,$847
    dc.w $8301,$ff00,$0102,$f,$0182,$F20,$0192,$847
    dc.w $8401,$ff00,$0102,$e,$0182,$F30,$0192,$847
    dc.w $8501,$ff00,$0102,$d,$0182,$F30,$0192,$847
    dc.w $8601,$ff00,$0102,$c,$0182,$F40,$0192,$847
    dc.w $8701,$ff00,$0102,$b,$0182,$F40,$0192,$847
    dc.w $8801,$ff00,$0102,$a,$0182,$F50,$0192,$847
    dc.w $8901,$ff00,$0102,$9,$0182,$F50,$0192,$847
    dc.w $8A01,$ff00,$0102,$8,$0182,$F60,$0192,$847
    dc.w $8B01,$ff00,$0102,$7,$0182,$F60,$0192,$847
    dc.w $8C01,$ff00,$0102,$6,$0182,$F70,$0192,$847
    dc.w $8D01,$ff00,$0102,$5,$0182,$F70,$0192,$847
    dc.w $8E01,$ff00,$0102,$4,$0182,$F80,$0192,$847
    dc.w $8F01,$ff00,$0102,$3,$0182,$F80,$0192,$847
    dc.w $9001,$ff00,$0102,$2,$0182,$F90,$0192,$847
    dc.w $9101,$ff00,$0102,$1,$0182,$F90,$0192,$847
    dc.w $9201,$ff00,$0102,$0,$0182,$FA0,$0192,$847
    dc.w $9301,$ff00,$0102,$1,$0182,$FA0,$0192,$847
    dc.w $9401,$ff00,$0102,$2,$0182,$FB0,$0192,$847
    dc.w $9501,$ff00,$0102,$3,$0182,$FB0,$0192,$847
    dc.w $9601,$ff00,$0102,$4,$0182,$FC0,$0192,$847
    dc.w $9701,$ff00,$0102,$5,$0182,$FC0,$0192,$847
    dc.w $9801,$ff00,$0102,$6,$0182,$FD0,$0192,$847
    dc.w $9901,$ff00,$0102,$7,$0182,$FD0,$0192,$306
    dc.w $9A01,$ff00,$0102,$8,$0182,$FE0,$0192,$60c
    dc.w $9B01,$ff00,$0102,$9,$0182,$FE0,$0192,$72c
    dc.w $9C01,$ff00,$0102,$a,$0182,$FF0,$0192,$83c
    dc.w $9D01,$ff00,$0102,$b,$0182,$FF0,$0192,$94d
    dc.w $9E01,$ff00,$0102,$c,$0182,$FF1,$0192,$95d
    dc.w $9F01,$ff00,$0102,$d,$0182,$FF1,$0192,$a6d
    dc.w $A001,$ff00,$0102,$e,$0182,$FF2,$0192,$a7d
    dc.w $A101,$ff00,$0102,$f,$0182,$FF2,$0192,$b8e
    dc.w $A201,$ff00,$0102,$e,$0182,$FF3,$0192,$c9e
    dc.w $A301,$ff00,$0102,$d,$0182,$FF3,$0192,$cae
    dc.w $A401,$ff00,$0102,$c,$0182,$FF4,$0192,$dbe
    dc.w $A501,$ff00,$0102,$b,$0182,$FF4,$0192,$dbf
    dc.w $A601,$ff00,$0102,$a,$0182,$FF5,$0192,$dbe
    dc.w $A701,$ff00,$0102,$9,$0182,$FF5,$0192,$cae
    dc.w $A801,$ff00,$0102,$8,$0182,$FF6,$0192,$c9e
    dc.w $A901,$ff00,$0102,$7,$0182,$FF6,$0192,$b8e
    dc.w $AA01,$ff00,$0102,$6,$0182,$FF7,$0192,$a7d
    dc.w $AB01,$ff00,$0102,$5,$0182,$FF7,$0192,$a6d
    dc.w $AC01,$ff00,$0102,$4,$0182,$FF8,$0192,$95d
    dc.w $AD01,$ff00,$0102,$3,$0182,$FF8,$0192,$94d
    dc.w $AE01,$ff00,$0102,$2,$0182,$FF9,$0192,$83c
    dc.w $AF01,$ff00,$0102,$1,$0182,$FF9,$0192,$72c
    dc.w $B001,$ff00,$0102,$0,$0182,$FFA,$0192,$60c
    dc.w $B101,$ff00,$0102,$1,$0182,$FFA,$0192,$60c
    dc.w $B201,$ff00,$0102,$2,$0182,$FFB,$0192,$306
    dc.w $B301,$ff00,$0102,$3,$0182,$FFB,$0192,$847
    dc.w $B401,$ff00,$0102,$4,$0182,$FFC,$0192,$847
    dc.w $B501,$ff00,$0102,$5,$0182,$FFC,$0192,$847
    dc.w $B601,$ff00,$0102,$6,$0182,$FFD,$0192,$847
    dc.w $B701,$ff00,$0102,$7,$0182,$FFD,$0192,$847
    dc.w $B801,$ff00,$0102,$8,$0182,$FFE,$0192,$847
    dc.w $B901,$ff00,$0102,$9,$0182,$FFE,$0192,$847
    dc.w $BA01,$ff00,$0102,$a,$0182,$FFF,$0192,$847
    dc.w $BB01,$ff00,$0102,$b,$0182,$FFF,$0192,$847
    dc.w $BC01,$ff00,$0102,$c,$0182,$FEE,$0192,$847
    dc.w $BD01,$ff00,$0102,$d,$0182,$FEE,$0192,$847
    dc.w $BE01,$ff00,$0102,$e,$0182,$FDD,$0192,$847
    dc.w $BF01,$ff00,$0102,$f,$0182,$FDD,$0192,$847
    dc.w $C001,$ff00,$0102,$e,$0182,$FCC,$0192,$847
    dc.w $C101,$ff00,$0102,$d,$0182,$FCC,$0192,$847
    dc.w $C201,$ff00,$0102,$c,$0182,$FBB,$0192,$847
    dc.w $C301,$ff00,$0102,$b,$0182,$FBB,$0192,$847
    dc.w $C401,$ff00,$0102,$a,$0182,$FAA,$0192,$847
    dc.w $C501,$ff00,$0102,$9,$0182,$FAA,$0192,$847
    dc.w $C601,$ff00,$0102,$8,$0182,$F88,$0192,$847
    dc.w $C701,$ff00,$0102,$7,$0182,$F88,$0192,$847
    dc.w $C801,$ff00,$0102,$6,$0182,$F66,$0192,$847
    dc.w $C901,$ff00,$0102,$5,$0182,$F66,$0192,$847
    dc.w $CA01,$ff00,$0102,$4,$0182,$F44,$0192,$847
    dc.w $CB01,$ff00,$0102,$3,$0182,$F44,$0192,$847
    dc.w $CC01,$ff00,$0102,$2,$0182,$F22,$0192,$847
    dc.w $CD01,$ff00,$0102,$1,$0182,$F22,$0192,$847
    dc.w $CE01,$ff00,$0102,$0,$0182,$F00,$0192,$847
    dc.w $CF01,$ff00,$0102,$1,$0182,$F00,$0192,$847
    dc.w $D001,$ff00,$0102,$2,$0182,$E00,$0192,$847
    dc.w $D101,$ff00,$0102,$3,$0182,$E00,$0192,$847
    dc.w $D201,$ff00,$0102,$4,$0182,$D00,$0192,$847
    dc.w $D301,$ff00,$0102,$5,$0182,$D00,$0192,$847
    dc.w $D401,$ff00,$0102,$6,$0182,$C00,$0192,$847
    dc.w $D501,$ff00,$0102,$7,$0182,$C00,$0192,$847
    dc.w $D601,$ff00,$0102,$8,$0182,$B00,$0192,$847
    dc.w $D701,$ff00,$0102,$9,$0182,$B00,$0192,$847
    dc.w $D801,$ff00,$0102,$a,$0182,$A00,$0192,$847
    dc.w $D901,$ff00,$0102,$b,$0182,$A00,$0192,$111
    dc.w $DA01,$ff00,$0102,$c,$0182,$900,$0192,$222
    dc.w $DB01,$ff00,$0102,$d,$0182,$900,$0192,$333
    dc.w $DC01,$ff00,$0102,$e,$0182,$800,$0192,$444
    dc.w $DD01,$ff00,$0102,$f,$0182,$800,$0192,$555
    dc.w $DE01,$ff00,$0102,$e,$0182,$700,$0192,$666
    dc.w $DF01,$ff00,$0102,$d,$0182,$700,$0192,$777
    dc.w $E001,$ff00,$0102,$c,$0182,$600,$0192,$888
    dc.w $E101,$ff00,$0102,$b,$0182,$600,$0192,$999
    dc.w $E201,$ff00,$0102,$a,$0182,$500,$0192,$aaa
    dc.w $E301,$ff00,$0102,$9,$0182,$500,$0192,$bbb
    dc.w $E401,$ff00,$0102,$8,$0182,$400,$0192,$ddd
    dc.w $E501,$ff00,$0102,$7,$0182,$400,$0192,$eee
    dc.w $E601,$ff00,$0102,$6,$0182,$300,$0192,$fff
    dc.w $E701,$ff00,$0102,$5,$0182,$300,$0192,$eee
    dc.w $E801,$ff00,$0102,$4,$0182,$200,$0192,$ddd
    dc.w $E901,$ff00,$0102,$3,$0182,$200,$0192,$bbb
    dc.w $EA01,$ff00,$0102,$2,$0182,$100,$0192,$aaa
    dc.w $EB01,$ff00,$0102,$1,$0182,$100,$0192,$999
    dc.w $ec01,$ff00,$0102,$1,$0182,$000,$0192,$888
    dc.w $ed01,$ff00,$0102,$1,$0182,$000,$0192,$777
    dc.w $ee01,$ff00,$0102,$1,$0182,$000,$0192,$666
    dc.w $ef01,$ff00,$0102,$1,$0182,$000,$0192,$555,$104,$40

Reflect
    dc.w $F001,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$0,$0192,$0444
    dc.w $F101,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$0,$0192,$0333
    dc.w $F201,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$0,$0192,$0222
    dc.w $F301,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$1,$0192,$0111
    dc.w $F401,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$1,$0192,$0847
    dc.w $F501,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$2,$0192,$0847
    dc.w $F601,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$2,$0192,$0847
    dc.w $F701,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$3,$0192,$0111
    dc.w $F801,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$3,$0192,$0222
    dc.w $F901,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$4,$0192,$0333
    dc.w $FA01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$4,$0192,$0444
    dc.w $FB01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$5,$0192,$0555
    dc.w $FC01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$5,$0192,$0666
    dc.w $FD01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$6,$0192,$0777
    dc.w $FE01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$6,$0192,$0888
    dc.w $FF01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$7,$0192,$0999
    dc.w $FFDF,$FFFE,$E0,$0,$E2,$0,$0102,$00,$182,$7,$0192,$0aaa
    dc.w $0101,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$8,$0192,$0bbb
    dc.w $0201,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$8,$0192,$0ddd
    dc.w $0301,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$9,$0192,$0eee
    dc.w $0401,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$9,$0192,$0fff
    dc.w $0501,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$A,$0192,$0eee
    dc.w $0601,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$A,$0192,$0ddd
    dc.w $0701,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$B,$0192,$0bbb
    dc.w $0801,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$B,$0192,$0aaa
    dc.w $0901,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$C,$0192,$0999
    dc.w $0A01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$C,$0192,$0888
    dc.w $0B01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$D,$0192,$0777
    dc.w $0C01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$D,$0192,$0666
    dc.w $0D01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$E,$0192,$0555
    dc.w $0E01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$E,$0192,$0444
    dc.w $0F01,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$F,$0192,$0333
    dc.w $1001,$FF00,$E0,$0,$E2,$0,$0102,$00,$182,$F,$0192,$0222

Reflect2
    dc.w $1101,$FF00,$E0,$0,$E2,$0,$182,$F
    dc.w $1201,$FF00,$E0,$0,$E2,$0,$182,$F
    dc.w $1301,$FF00,$E0,$0,$E2,$0,$182,$F
    dc.w $1401,$FF00,$E0,$0,$E2,$0,$182,$F
    dc.w $1501,$FF00,$E0,$0,$E2,$0,$182,$F
    dc.w $1601,$FF00,$E0,$0,$E2,$0,$182,$F
    dc.w $1701,$FF00,$E0,$0,$E2,$0,$182,$F
    dc.w $1801,$FF00,$E0,$0,$E2,$0,$182,$F
    dc.w $1901,$FF00,$E0,$0,$E2,$0,$182,$E
    dc.w $1A01,$FF00,$E0,$0,$E2,$0,$182,$E
    dc.w $1B01,$FF00,$E0,$0,$E2,$0,$182,$D
    dc.w $1C01,$FF00,$E0,$0,$E2,$0,$182,$D
    dc.w $1D01,$FF00,$E0,$0,$E2,$0,$182,$C
    dc.w $1E01,$FF00,$E0,$0,$E2,$0,$182,$C
    dc.w $1F01,$FF00,$E0,$0,$E2,$0,$182,$B
    dc.w $2001,$FF00,$E0,$0,$E2,$0,$182,$B
    dc.w $2101,$FF00,$E0,$0,$E2,$0,$182,$A
    dc.w $2201,$FF00,$E0,$0,$E2,$0,$182,$A
    dc.w $2301,$FF00,$E0,$0,$E2,$0,$182,$9
    dc.w $2401,$FF00,$E0,$0,$E2,$0,$182,$9
    dc.w $2501,$FF00,$E0,$0,$E2,$0,$182,$8
    dc.w $2601,$FF00,$E0,$0,$E2,$0,$182,$8
    dc.w $2701,$FF00,$E0,$0,$E2,$0,$182,$7
    dc.w $2801,$FF00,$E0,$0,$E2,$0,$182,$7
    dc.w $2901,$FF00,$E0,$0,$E2,$0,$182,$6
    dc.w $2A01,$FF00,$E0,$0,$E2,$0,$182,$6
    dc.w $2B01,$FF00,$E0,$0,$E2,$0,$182,$5
    dc.w $2C01,$FF00,$E0,$0,$E2,$0,$182,$5
    dc.w $2D01,$FF00,$E0,$0,$E2,$0,$182,$4
    dc.w $2E01,$FF00,$E0,$0,$E2,$0,$182,$4
    dc.w $2F01,$FF00,$E0,$0,$E2,$0,$182,$3
    dc.w $3001,$FF00,$E0,$0,$E2,$0,$182,$3
    dc.w $3101,$FF00,$E0,$0,$E2,$0,$182,$2
    dc.w $3201,$FF00,$E0,$0,$E2,$0,$182,$2
    dc.w $3301,$FF00,$E0,$0,$E2,$0,$182,$1
    dc.w $3401,$FF00,$E0,$0,$E2,$0,$182,$1
    dc.w $3501,$FF00,$E0,$0,$E2,$0,$182,$0
    dc.w $3601,$FF00,$E0,$0,$E2,$0,$182,$0
    dc.w $3701,$FF00,$E0,$0,$E2,$0,$182,$0
    dc.w $3801,$FF00,$E0,$0,$E2,$0,$182,$FB7

    dc.w $fffe,$ffff


Logo        incbin      data/logo

; the scrolly and main font

Font        incbin      "data/IntroFont"
            even
Font2       incbin      "data/OmegaFont"

            even

SinePtr     ds.l        1                   ; points to the sine table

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

EndOfSine:  ds.b        1

PauseValue  ds.w        1

; the scrolly text goes here ...

ScrollText  dc.b        'THE DREAM WARRIORS PRESENTS ANOTHER IMPORT'
            dc.b        ' INTO W.A.    THE MEMBERS ARE        '
            dc.b        ' WARHAMMER       @    THE SHADOW MASTER   @'
            dc.b        '   DEATH HOUND      @     HEADBANGER       @'
            dc.b        '  CYBERPUNK       @     DR FEELGOOD      @   '
            dc.b        '    IMAGE 90        @     ROJER RAMJET      @'
            dc.b        '    THE POWERSLAVE     @       THIS SHORT'
            dc.b        ' INTRO WAS CODED BY ROJER RAMJET AND FINISHED'
            dc.b        ' ON  3 - 3 - 90     TO CONTACT THE BEST SEND DISKS'
            dc.b        '  (  5.25"  OR  3.5"  )  TO        P.O. BOX 542'
            dc.b        '      @     GOSNELLS        @      WESTERN AUSTRALIA'
            dc.b        '   @           6110          @   SPECIAL HALLOS GO TO'
            dc.b        '    MYSTIX    ABILITY   TERMINATOR 43'
            dc.b        '    AND    GINNIE/ACU   TO SWAP HOT VIDEOS'
            dc.b        ' SEND A LIST TO THE SAME ADDRESS          SEE YOU'
            dc.b        ' IN ANOTHER IMPORT......                     '



; the 255 ends the text, so don't get rid of it!

            dc.b        255

; this is the main text - maximum of 14 chars per line

Text1       dc.b        'THE',0
Text1.1
Text1Pos    equ         (44-3*(Text1.1-Text1-1))/2

Text2       dc.b        'DREAM WARRIORS',0
Text2.1
Text2Pos    equ         (44-3*(Text2.1-Text2-1))/2

Text3       dc.b        ' ',0
Text3.1
Text3Pos    equ         (44-3*(Text3.1-Text3-1))/2

Text4       dc.b        'BURKET UTILS',0
Text4.1
Text4Pos    equ         (44-3*(Text4.1-Text4-1))/2

Text5       dc.b        'III',0
Text5.1
Text5Pos    equ         (44-3*(Text5.1-Text5-1))/2

; the colours

            even

Colours     dc.w        $000,$c95

SpritePos:
    dc.w    123,64,0,9,69,312,137,211,173,67,56,180,125
    dc.w    16,177,344,250,350,309,159,260,279,22,143,208,112
    dc.w    174,122,115,246,297,23,43,251,298,58,257,148,136
    dc.w    291,62,20,283,288,249,65,176,270,5,21,261,236
    dc.w    231,106,266,236,279,267,17,17,40,232,349,183,20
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
    dc.l    $10000000,$00001000,$10001000

SprSpeed:
    dc.w    1,2,3,2,3,2,1,1,2,3,2,2,3
    dc.w    1,3,3,2,2,2,2,2,2,1,1,3,2
    dc.w    2,1,2,3,2,2,2,2,3,1,3,1,2
    dc.w    1,2,3,1,2,3,1,3,3,3,1,1,1
    dc.w    2,3,1,3,2,2,3,1,2,1,2,1,2
    dc.w    3,1,3,2,3,1,1,2,1,2,2,3,2
    dc.w    2,2,1,3,1,3,3,1,2,3,2,3,1
    dc.w    3,2,2,2,3

BlankSprite dc.w        $0000,$0000

; the wave status

WaveStatus  dc.w        6,5,4,3,2,1,0,7

    include     includes/NoiseTrackerData.asm
mt_data:    incbin      data/mod.riff.wt

;------------------------------------------------------------------

            section     TdwIntro3,bss_c

ScrollCount ds.w        1
ScrSpd      ds.w        1
TextPtr     ds.l        1
WaveSpeed2  ds.w        1
WaveDepth   ds.w        1
Wavy        ds.w        1
WavyDir     ds.w        1
WavyCount   ds.w        1
WavyDir2    ds.w        1
GlowDir     ds.w        1
GlowCount   ds.w        1
GlowCount2  ds.w        1

Picture     ds.b        sMemory*sDepth
Picture2    ds.b        sMemory*sDepth2

; this stores the wave addresses

WaveAddr    ds.l        58


; this is the "backup" scroll, where the chars are first placed

Backup      ds.b        48*16

Sprites     ds.w        96*4+2

