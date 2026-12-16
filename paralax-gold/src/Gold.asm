; PARALAX / Wildside Gold intro1 - reconstructed Motorola 68000 source, 2026
; Code credited to Roger Ramjet. Graphics by Wolf. Text by Pink Panther.
; Music by Orpheus of D-Mob. Labels and comments added during recovery.
; Keep absolute long operands and instruction sizes for the archived loader.

        section Gold,code_c

; Open graphics.library. OwnBlitter, WaitTOF and disable interrupts.
IntroStart:
        movea.l $4.w, a6
        lea.l   GraphicsName.l, a1
        moveq   #$0, d0
        jsr     -$228(a6)
        move.l  d0, GraphicsBase.l
        movea.l d0, a6
        jsr     -$1c8(a6)
        jsr     -$e4(a6)
        movea.l $4.w, a6
        jsr     -$78(a6)

; Install our Copper list and set the PAL display window.
TakeDisplay:
        lea.l   $dff000.l, a0
        move.l  #Copper, $80(a0)
        clr.w   $88(a0)
        move.w  #$4000, $100(a0)
        move.w  #$0, $102(a0)
        move.w  #$0, $104(a0)
        move.w  #$1771, $8e(a0)
        move.w  #$39d1, $90(a0)
        move.w  #$30, $92(a0)
        move.w  #$d8, $94(a0)
        clr.w   $108(a0)
        clr.w   $10a(a0)
        move.w  #$85e0, $96(a0)

; Four planes, each 44 bytes per line and 290 lines high.
        move.l  #Screen, d0
        move.w  #$4, d1
        move.l  #$31d8, d2
        lea.l   Copper(pc), a0
        bsr.w   SetBitplanes
        bsr.w   BuildStarSprite
        bsr.w   InitScroll
        bsr.w   ResetRipple
        clr.w   ExitFlag.l
        bsr.w   InitMusic

; Synchronise tracker replay and animation with the raster beam.
WaitLine176:
        move.l  $dff004.l, d0
        andi.l  #$1ff00, d0
        cmp.l   #$b000, d0
        bne.b   WaitLine176
        bsr.w   MusicTick
WaitLine224:
        move.l  $dff004.l, d0
        andi.l  #$1ff00, d0
        cmp.l   #$e000, d0
        bne.b   WaitLine224
        bsr.b   CheckLeftMouse
        bsr.w   RippleLogo
        bsr.w   PulseStars
        bsr.w   MoveStars
        bsr.w   ScrollStep
        cmpi.w  #$ffff, ExitFlag.l
        bne.b   WaitLine176

; Mute Paula, enable interrupts, restore the system Copper and release the blitter.
ExitIntro:
        bsr.w   StopMusic
        movea.l $4.w, a6
        jsr     -$7e(a6)
        movea.l GraphicsBase.l, a6
        move.l  $26(a6), $dff080.l
        jsr     -$1ce(a6)
        move.w  #$8030, $dff096.l
        bclr.b  #$1, $bfe001.l
        moveq   #$0, d0
        rts
CheckLeftMouse:
        btst.b  #$6, $bfe001.l
        bne.b   L012C
        move.w  #$ffff, ExitFlag.l
L012C:
        rts
ResetRipple:
        move.l  #RippleTable, RipplePointer.l
        rts

; Split each Chip RAM address into the two Copper MOVE operands.
SetBitplanes:
        movem.l d0-d1, -(a7)
        subq.w  #$1, d1
L0140:
        move.w  d0, $6(a0)
        swap    d0
        move.w  d0, $2(a0)
        swap    d0
        add.l   d2, d0
        lea.l   $8(a0), a0
        dbra    d1, L0140
        movem.l (a7)+, d0-d1
        rts

; Reuse sprite zero for 96 stars. Each entry spans one line, three lines apart.
BuildStarSprite:
        lea.l   StarSprite(pc), a0
        lea.l   StarX(pc), a1
        lea.l   StarIntensity(pc), a2
        lea.l   StarPixels(pc), a3
        move.w  #$1a, d0
        move.w  #$5f, d7
WriteStar:
        move.b  d0, (a0)+
        move.w  (a1)+, d1
        addi.w  #$71, d1
        move.w  d1, d2
        lsr.w   #$1, d2
        move.b  d2, (a0)+
        move.w  d0, d2
        addq.w  #$1, d2
        move.b  d2, (a0)+
        lsr.w   #$8, d2
        andi.b  #$1, d2
        lsl.b   #$1, d2
        andi.b  #$1, d1
        or.b    d2, d1
        move.w  d0, d2
        lsr.w   #$8, d2
        andi.b  #$1, d2
        lsl.b   #$2, d2
        or.b    d2, d1
        move.b  d1, (a0)+
        move.w  (a2)+, d1
        lsl.w   #$2, d1
        move.l  (a3, d1.w), (a0)+
        addq.w  #$3, d0
        dbra    d7, WriteStar
        lea.l   SpritePointerHigh.l, a0
        move.l  #StarSprite, d0
        move.w  d0, $4(a0)
        swap    d0
        move.w  d0, (a0)
        lea.l   $8(a0), a0
        moveq   #$6, d7
        move.l  #EmptySprite, d0
L01D2:
        move.w  d0, $4(a0)
        swap    d0
        move.w  d0, (a0)
        swap    d0
        lea.l   $8(a0), a0
        dbra    d7, L01D2
        move.w  #$111, PulseDelta.l
        move.w  #$3, PulseCount.l
        move.w  #$4, PulseDelay.l
        rts

; Write equal BPLCON1 shifts for both playfields across 96 raster lines.
RippleLogo:
        movea.l RipplePointer.l, a0
        lea.l   FirstShift(pc), a1
        move.w  #$5f, d7
WriteFineScroll:
        move.w  (a0)+, d0
        cmpa.l  #RippleEnd, a0
        bne.b   L021C
        movea.l #RippleTable, a0
L021C:
        move.w  d0, d1
        lsl.w   #$4, d1
        or.w    d0, d1
        move.w  d1, (a1)
        lea.l   $8(a1), a1
        dbra    d7, WriteFineScroll
        move.l  RipplePointer.l, d0
        addq.l  #$2, d0
        cmp.l   #RippleEnd, d0
        bne.b   L0242
        move.l  #RippleTable, d0
L0242:
        move.l  d0, RipplePointer.l
        rts

; Reverse the brightness ramp every three colour steps.
PulseStars:
        subq.w  #$1, PulseDelay.l
        bne.b   L028E
        move.w  #$4, PulseDelay.l
        lea.l   StarColours(pc), a0
        move.w  PulseDelta(pc), d7
        add.w   d7, $2(a0)
        add.w   d7, $6(a0)
        add.w   d7, $a(a0)
        subq.w  #$1, PulseCount.l
        bne.b   L028E
        move.w  #$3, PulseCount.l
        move.w  PulseDelta.l, d6
        muls.w  #$ffff, d6
        move.w  d6, PulseDelta.l
L028E:
        rts

; The call at the end of the frame branches straight to MoveStars.
UnusedSetup:
        move.w  #$15f, d2
        moveq   #$71, d3
        move.b  #$fe, d4
MoveStars:
        lea.l   StarSpeed(pc), a0
        lea.l   StarX(pc), a1
        lea.l   StarXByte(pc), a2
        move.w  #$5f, d7
UpdateStar:
        move.w  (a1), d0
        sub.w   (a0)+, d0
        bge.b   L02B2
        add.w   d2, d0
L02B2:
        move.w  d0, (a1)+
        add.w   d3, d0
        move.w  d0, d1
        lsr.w   #$1, d1
        move.b  d1, (a2)+
        addq.l  #$1, a2
        andi.b  #$1, d0
        and.b   d4, (a2)
        or.b    d0, (a2)
        lea.l   $6(a2), a2
        dbra    d7, UpdateStar
        rts
InitScroll:
        move.l  #ScrollText, TextPointer.l
        move.w  #$1, LetterDelay.l
        move.l  #WaveTable, WavePointer.l
        clr.w   PauseDelay.l
        move.w  #$2, ScrollState.l
        move.w  #$1, ScrollState2.l
        clr.w   ScrollState3.l
        move.w  #$10, ScrollState4.l
        move.w  #$2, ShiftTarget.l
        move.w  #$1, ScrollState5.l
        move.w  #$111, PulseDelta.l
        move.w  #$3, PulseCount.l
        move.w  #$4, PulseDelay.l
        rts

; Scroll through the message. $ff wraps and @ pauses for 200 frames.
ScrollStep:
        tst.w   PauseDelay.l
        beq.b   L034C
        subq.w  #$1, PauseDelay.l
        bra.w   ClearScrollArea
L034C:
        subq.w  #$1, LetterDelay.l
        bne.b   ShiftScroll
        move.w  #$8, LetterDelay.l
ReadLetter:
        moveq   #$0, d0
        movea.l TextPointer.l, a0
        move.b  (a0)+, d0
        cmp.b   #$ff, d0
        bne.b   L0374
        lea.l   ScrollText.l, a0
        moveq   #$20, d0
L0374:
        move.l  a0, TextPointer.l
        cmp.b   #$40, d0
        bne.b   FindGlyph
        move.w  #$c8, PauseDelay.l
        bra.w   ClearScrollArea

; 20 glyphs across, 16 pixels square. DIVU returns the row and column.
FindGlyph:
        subi.b  #$20, d0
        moveq   #$0, d1
        divu.w  #$14, d0
        move.b  d0, d1
        clr.w   d0
        swap    d0
        lea.l   Font.l, a0
        mulu.w  #$280, d1
        add.l   d0, d0
        adda.l  d0, a0
        adda.l  d1, a0
        moveq   #$f, d0
        lea.l   NewLetter(pc), a1
        moveq   #$28, d1
        moveq   #$30, d2
CopyGlyph:
        move.w  (a0), (a1)
        adda.l  d1, a0
        adda.l  d2, a1
        dbra    d0, CopyGlyph

; Shift the 48-byte-wide staging strip two pixels to the left.
ShiftScroll:
        lea.l   $dff000.l, a0
L03C6:
        btst.b  #$6, $dff002.l
        bne.b   L03C6
        move.l  #StripBuffer, $50(a0)
        move.l  #ShiftTarget, $54(a0)
        move.w  #$0, $64(a0)
        move.w  #$0, $66(a0)
        move.w  #$3fff, $44(a0)
        move.w  #$ffff, $46(a0)
        move.w  #$e9f0, $40(a0)
        move.w  #$0, $42(a0)
        move.w  #$418, $58(a0)
ClearScrollArea:
        lea.l   $dff000.l, a0
L0410:
        btst.b  #$6, $dff002.l
        bne.b   L0410
        move.l  #ScrollSurface, $54(a0)
        move.w  #$0, $66(a0)
        move.w  #$100, $40(a0)
        move.w  #$0, $42(a0)
        move.w  #$1716, $58(a0)
L043A:
        btst.b  #$6, $dff002.l
        bne.b   L043A

; Blit 88 four-pixel slices. Signed wave values select the destination row.
DrawWave:
        movea.l WavePointer.l, a1
        lea.l   StripBuffer.l, a2
        lea.l   WaveCentre.l, a3
        moveq   #$57, d7
        move.w  #$f000, d6
        move.w  #$2e, $64(a0)
        move.w  #$2a, $60(a0)
        move.w  #$2a, $66(a0)
        move.w  #$bfa, $40(a0)
        move.w  #$0, $42(a0)
        move.w  #$ffff, $46(a0)
        moveq   #$2c, d1
        move.w  #$401, d2
        moveq   #$4, d3
        moveq   #$2, d4
DrawSlice:
        move.b  (a1), d0
        lea.l   $1(a1), a1
        cmpa.l  #WaveEnd, a1
        blt.b   L049E
        movea.l #WaveTable, a1
L049E:
        ext.w   d0
        muls.w  d1, d0
        add.l   a3, d0
L04A4:
        btst.b  #$6, $dff002.l
        bne.b   L04A4
        move.l  a2, $50(a0)
        move.l  d0, $48(a0)
        move.l  d0, $54(a0)
        move.w  d6, $44(a0)
        move.w  d2, $58(a0)
        lsr.w   d3, d6
        bne.b   L04CE
        move.w  #$f000, d6
        adda.l  d4, a2
        adda.l  d4, a3
L04CE:
        dbra    d7, DrawSlice
        move.l  WavePointer.l, d0
        addq.l  #$1, d0
        cmp.l   #WaveEnd, d0
        blt.b   L04E8
        move.l  #WaveTable, d0
L04E8:
        move.l  d0, WavePointer.l
        rts

; Replay the embedded four-channel module. Locate the samples after the patterns.
InitMusic:
        lea.l   Music.l, a0
        movea.l a0, a1
        adda.l  #$3b8, a1
        moveq   #$7f, d0
        moveq   #$0, d1
L0502:
        move.l  d1, d2
        subq.w  #$1, d0
L0506:
        move.b  (a1)+, d1
        cmp.b   d2, d1
        bgt.b   L0502
        dbra    d0, L0506
        addq.b  #$1, d2
        lea.l   SampleStarts.l, a1
        asl.l   #$8, d2
        asl.l   #$2, d2
        addi.l  #$43c, d2
        add.l   a0, d2
        movea.l d2, a2
        moveq   #$1e, d0
FindSamples:
        clr.l   (a2)
        move.l  a2, (a1)+
        moveq   #$0, d1
        move.w  $2a(a0), d1
        asl.l   #$1, d1
        adda.l  d1, a2
        adda.l  #$1e, a0
        dbra    d0, FindSamples
        ori.b   #$2, $bfe001.l
        move.b  #$6, Speed.l
        clr.w   $dff0a8.l
        clr.w   $dff0b8.l
        clr.w   $dff0c8.l
        clr.w   $dff0d8.l
        clr.b   SongPosition.l
        clr.b   Tick.l
        clr.w   PatternOffset.l
        rts
StopMusic:
        clr.w   $dff0a8.l
        clr.w   $dff0b8.l
        clr.w   $dff0c8.l
        clr.w   $dff0d8.l
        move.w  #$f, $dff096.l
        rts

; One call per frame. Either read a row or update effects on the four voices.
MusicTick:
        movem.l d0-d4/a0-a3/a5-a6, -(a7)
        lea.l   Music.l, a0
        addq.b  #$1, Tick.l
        move.b  Tick.l, d0
        cmp.b   Speed.l, d0
        blt.b   UpdateVoices
        clr.b   Tick.l
        bra.w   NextRow
UpdateVoices:
        lea.l   Voice1.l, a6
        lea.l   $dff0a0.l, a5
        bsr.w   VoiceEffect
        lea.l   Voice2.l, a6
        lea.l   $dff0b0.l, a5
        bsr.w   VoiceEffect
        lea.l   Voice3.l, a6
        lea.l   $dff0c0.l, a5
        bsr.w   VoiceEffect
        lea.l   Voice4.l, a6
        lea.l   $dff0d0.l, a5
        bsr.w   VoiceEffect
        bra.w   EndTick
Arpeggio:
        moveq   #$0, d0
        move.b  Tick.l, d0
        divs.w  #$3, d0
        swap    d0
        cmp.w   #$0, d0
        beq.b   L063A
        cmp.w   #$2, d0
        beq.b   L062E
        moveq   #$0, d0
        move.b  $3(a6), d0
        lsr.b   #$4, d0
        bra.b   L0640
L062E:
        moveq   #$0, d0
        move.b  $3(a6), d0
        andi.b  #$f, d0
        bra.b   L0640
L063A:
        move.w  $10(a6), d2
        bra.b   L0660
L0640:
        asl.w   #$1, d0
        moveq   #$0, d1
        move.w  $10(a6), d1
        lea.l   PeriodTable.l, a0
        moveq   #$24, d7
L0650:
        move.w  (a0, d0.w), d2
        cmp.w   (a0), d1
        bge.b   L0660
        addq.l  #$2, a0
        dbra    d7, L0650
        rts
L0660:
        move.w  d2, $6(a5)
        rts
NextRow:
        lea.l   Music.l, a0
        movea.l a0, a3
        movea.l a0, a2
        adda.l  #$c, a3
        adda.l  #$3b8, a2
        adda.l  #$43c, a0
        moveq   #$0, d0
        move.l  d0, d1
        move.b  SongPosition.l, d0
        move.b  (a2, d0.w), d1
        asl.l   #$8, d1
        asl.l   #$2, d1
        add.w   PatternOffset.l, d1
        clr.w   DmaMask.l
        lea.l   $dff0a0.l, a5
        lea.l   Voice1.l, a6
        bsr.b   PlayNote
        lea.l   $dff0b0.l, a5
        lea.l   Voice2.l, a6
        bsr.b   PlayNote
        lea.l   $dff0c0.l, a5
        lea.l   Voice3.l, a6
        bsr.b   PlayNote
        lea.l   $dff0d0.l, a5
        lea.l   Voice4.l, a6
        bsr.b   PlayNote
        bra.w   StartDMA
PlayNote:
        move.l  (a0, d1.l), (a6)
        addq.l  #$4, d1
        moveq   #$0, d2
        move.b  $2(a6), d2
        andi.b  #$f0, d2
        lsr.b   #$4, d2
        move.b  (a6), d0
        andi.b  #$f0, d0
        or.b    d0, d2
        tst.b   d2
        beq.b   L0762
        moveq   #$0, d3
        lea.l   SampleStarts.l, a1
        move.l  d2, d4
        subq.l  #$1, d2
        asl.l   #$2, d2
        mulu.w  #$1e, d4
        move.l  (a1, d2.l), $4(a6)
        move.w  (a3, d4.l), $8(a6)
        move.w  $2(a3, d4.l), $12(a6)
        move.w  $4(a3, d4.l), d3
        tst.w   d3
        beq.b   L074C
        move.l  $4(a6), d2
        asl.w   #$1, d3
        add.l   d3, d2
        move.l  d2, $a(a6)
        move.w  $4(a3, d4.l), d0
        add.w   $6(a3, d4.l), d0
        move.w  d0, $8(a6)
        move.w  $6(a3, d4.l), $e(a6)
        move.w  $12(a6), $8(a5)
        bra.b   L0762
L074C:
        move.l  $4(a6), d2
        add.l   d3, d2
        move.l  d2, $a(a6)
        move.w  $6(a3, d4.l), $e(a6)
        move.w  $12(a6), $8(a5)
L0762:
        move.w  (a6), d0
        andi.w  #$fff, d0
        beq.w   RowEffect
        move.b  $2(a6), d0
        andi.b  #$f, d0
        cmp.b   #$3, d0
        bne.b   L0782
        bsr.w   SetPortamento
        bra.w   RowEffect
L0782:
        move.w  (a6), $10(a6)
        andi.w  #$fff, $10(a6)
        move.w  $14(a6), d0
        move.w  d0, $dff096.l
        clr.b   $1b(a6)
        move.l  $4(a6), (a5)
        move.w  $8(a6), $4(a5)
        move.w  $10(a6), d0
        andi.w  #$fff, d0
        move.w  d0, $6(a5)
        move.w  $14(a6), d0
        or.w    d0, DmaMask.l
        bra.w   RowEffect

; Wait for Paula before enabling channels and again before setting their loops.
StartDMA:
        move.w  #$12c, d0
L07C2:
        dbra    d0, L07C2
        move.w  DmaMask.l, d0
        ori.w   #$8000, d0
        move.w  d0, $dff096.l
        move.w  #$12c, d0
L07DA:
        dbra    d0, L07DA
        lea.l   $dff000.l, a5
        lea.l   Voice4.l, a6
        move.l  $a(a6), $d0(a5)
        move.w  $e(a6), $d4(a5)
        lea.l   Voice3.l, a6
        move.l  $a(a6), $c0(a5)
        move.w  $e(a6), $c4(a5)
        lea.l   Voice2.l, a6
        move.l  $a(a6), $b0(a5)
        move.w  $e(a6), $b4(a5)
        lea.l   Voice1.l, a6
        move.l  $a(a6), $a0(a5)
        move.w  $e(a6), $a4(a5)
        addi.w  #$10, PatternOffset.l
        cmpi.w  #$400, PatternOffset.l
        bne.b   EndTick
NextPosition:
        clr.w   PatternOffset.l
        clr.b   BreakFlag.l
        addq.b  #$1, SongPosition.l
        andi.b  #$7f, SongPosition.l
        move.b  SongPosition.l, d1
        cmp.b   SongLength.l, d1
        bne.b   EndTick
        clr.b   SongPosition.l
EndTick:
        tst.b   BreakFlag.l
        bne.b   NextPosition
        movem.l (a7)+, d0-d4/a0-a3/a5-a6
        rts
SetPortamento:
        move.w  (a6), d2
        andi.w  #$fff, d2
        move.w  d2, $18(a6)
        move.w  $10(a6), d0
        clr.b   $16(a6)
        cmp.w   d0, d2
        beq.b   L089A
        bge.b   L089E
        move.b  #$1, $16(a6)
        rts
L089A:
        clr.w   $18(a6)
L089E:
        rts
TonePortamento:
        move.b  $3(a6), d0
        beq.b   L08AE
        move.b  d0, $17(a6)
        clr.b   $3(a6)
L08AE:
        tst.w   $18(a6)
        beq.b   L089E
        moveq   #$0, d0
        move.b  $17(a6), d0
        tst.b   $16(a6)
        bne.b   L08E0
        add.w   d0, $10(a6)
        move.w  $18(a6), d0
        cmp.w   $10(a6), d0
        bgt.b   L08D8
        move.w  $18(a6), $10(a6)
        clr.w   $18(a6)
L08D8:
        move.w  $10(a6), $6(a5)
        rts
L08E0:
        sub.w   d0, $10(a6)
        move.w  $18(a6), d0
        cmp.w   $10(a6), d0
        blt.b   L08D8
        move.w  $18(a6), $10(a6)
        clr.w   $18(a6)
        move.w  $10(a6), $6(a5)
        rts
Vibrato:
        move.b  $3(a6), d0
        beq.b   L090A
        move.b  d0, $1a(a6)
L090A:
        move.b  $1b(a6), d0
        lea.l   VibratoTable.l, a4
        lsr.w   #$2, d0
        andi.w  #$1f, d0
        moveq   #$0, d2
        move.b  (a4, d0.w), d2
        move.b  $1a(a6), d0
        andi.w  #$f, d0
        mulu.w  d0, d2
        lsr.w   #$6, d2
        move.w  $10(a6), d0
        tst.b   $1b(a6)
        bmi.b   L093A
        add.w   d2, d0
        bra.b   L093C
L093A:
        sub.w   d2, d0
L093C:
        move.w  d0, $6(a5)
        move.b  $1a(a6), d0
        lsr.w   #$2, d0
        andi.w  #$3c, d0
        add.b   d0, $1b(a6)
        rts
L0950:
        move.w  $10(a6), $6(a5)
        rts
VoiceEffect:
        move.w  $2(a6), d0
        andi.w  #$fff, d0
        beq.b   L0950
        move.b  $2(a6), d0
        andi.b  #$f, d0
        tst.b   d0
        beq.w   Arpeggio
        cmp.b   #$1, d0
        beq.b   SlideUp
        cmp.b   #$2, d0
        beq.w   SlideDown
        cmp.b   #$3, d0
        beq.w   TonePortamento
        cmp.b   #$4, d0
        beq.w   Vibrato
        move.w  $10(a6), $6(a5)
        cmp.b   #$a, d0
        beq.b   VolumeSlide
        rts
VolumeSlide:
        moveq   #$0, d0
        move.b  $3(a6), d0
        lsr.b   #$4, d0
        tst.b   d0
        beq.b   L09C2
        add.w   d0, $12(a6)
        cmpi.w  #$40, $12(a6)
        bmi.b   L09BA
        move.w  #$40, $12(a6)
L09BA:
        move.w  $12(a6), $8(a5)
        rts
L09C2:
        moveq   #$0, d0
        move.b  $3(a6), d0
        andi.b  #$f, d0
        sub.w   d0, $12(a6)
        bpl.b   L09D6
        clr.w   $12(a6)
L09D6:
        move.w  $12(a6), $8(a5)
        rts
SlideUp:
        moveq   #$0, d0
        move.b  $3(a6), d0
        sub.w   d0, $10(a6)
        move.w  $10(a6), d0
        andi.w  #$fff, d0
        cmp.w   #$71, d0
        bpl.b   L0A02
        andi.w  #$f000, $10(a6)
        ori.w   #$71, $10(a6)
L0A02:
        move.w  $10(a6), d0
        andi.w  #$fff, d0
        move.w  d0, $6(a5)
        rts
SlideDown:
        clr.w   d0
        move.b  $3(a6), d0
        add.w   d0, $10(a6)
        move.w  $10(a6), d0
        andi.w  #$fff, d0
        cmp.w   #$358, d0
        bmi.b   L0A34
        andi.w  #$f000, $10(a6)
        ori.w   #$358, $10(a6)
L0A34:
        move.w  $10(a6), d0
        andi.w  #$fff, d0
        move.w  d0, $6(a5)
        rts
RowEffect:
        move.b  $2(a6), d0
        andi.b  #$f, d0
        cmp.b   #$e, d0
        beq.b   Filter
        cmp.b   #$d, d0
        beq.b   PatternBreak
        cmp.b   #$b, d0
        beq.b   PositionJump
        cmp.b   #$c, d0
        beq.b   SetVolume
        cmp.b   #$f, d0
        beq.b   SetSpeed
        rts
Filter:
        move.b  $3(a6), d0
        andi.b  #$1, d0
        asl.b   #$1, d0
        andi.b  #$fd, $bfe001.l
        or.b    d0, $bfe001.l
        rts
PatternBreak:
        not.b   BreakFlag.l
        rts
PositionJump:
        move.b  $3(a6), d0
        subq.b  #$1, d0
        move.b  d0, SongPosition.l
        not.b   BreakFlag.l
        rts
SetVolume:
        cmpi.b  #$40, $3(a6)
        ble.b   L0AAE
        move.b  #$40, $3(a6)
L0AAE:
        move.b  $3(a6), $8(a5)
        rts
SetSpeed:
        move.b  $3(a6), d0
        andi.w  #$1f, d0
        beq.b   L0ACC
        clr.b   Tick.l
        move.b  d0, Speed.l
L0ACC:
        rts
VibratoTable:
        dc.w    $0018,$314a,$6178,$8da1,$b4c5,$d4e0,$ebf4,$fafd
        dc.w    $fffd,$faf4,$ebe0,$d4c5,$b4a1,$8d78,$614a,$3118
PeriodTable:
        dc.w    $0358,$0328,$02fa,$02d0,$02a6,$0280,$025c,$023a
        dc.w    $021a,$01fc,$01e0,$01c5,$01ac,$0194,$017d,$0168
        dc.w    $0153,$0140,$012e,$011d,$010d,$00fe,$00f0,$00e2
        dc.w    $00d6,$00ca,$00be,$00b4,$00aa,$00a0,$0097,$008f
        dc.w    $0087,$007f,$0078,$0071,$0000,$0000
Speed:          dc.b    6
SongPosition:   dc.b    0
PatternOffset:  dc.w    0
Tick:           dc.b    0
BreakFlag:      dc.b    0
DmaMask:        dc.w    0
SampleStarts:   dcb.l   31,0
Voice1:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0001,$0000,$0000,$0000
Voice2:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0002,$0000,$0000,$0000
Voice3:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0004,$0000,$0000,$0000
Voice4:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0008,$0000,$0000,$0000

; Copper list. The CPU patches bitplane pointers, sprite pointers and fine scroll.
SpritePointerHigh equ Copper+$76
FirstShift        equ Copper+$ba
Copper:
        dc.w    $00e0,$0000,$00e2,$0000,$00e4,$0000,$00e6,$0000
        dc.w    $00e8,$0000,$00ea,$0000,$00ec,$0000,$00ee,$0000
        dc.w    $0104,$0000,$0108,$0000,$010a,$0000,$0180,$0000
        dc.w    $0182,$0630,$0184,$0740,$0186,$0850,$0188,$0a72
        dc.w    $018a,$0c94,$018c,$0eb6,$018e,$0fd8,$0190,$0410
        dc.w    $0192,$0da5,$0194,$0520,$0196,$0961,$0198,$0fc7
        dc.w    $019a,$0300,$019c,$0b83
StarColours:
        dc.w    $01a2,$0444,$01a4,$0888,$01a6,$0ccc,$0120,$0000
        dc.w    $0122,$0000,$0124,$0000,$0126,$0000,$0128,$0000
        dc.w    $012a,$0000,$012c,$0000,$012e,$0000,$0130,$0000
        dc.w    $0132,$0000,$0134,$0000,$0136,$0000,$0138,$0000
        dc.w    $013a,$0000,$013c,$0000,$013e,$0000

; One WAIT and one BPLCON1 write per logo line.
line    set     $2b01
        rept    96
        dc.w    line,$ff00,$0102,0
line    set     line+$100
        endr

; Scroller colours, reverse bitplane modulos for the reflection, then Copper end.
L0FE2:
        dc.w    $0102,$0000,$9f01,$ff00,$0182,$0101,$a001,$ff00
        dc.w    $0182,$0101,$a101,$ff00,$0182,$0212,$a201,$ff00
        dc.w    $0182,$0212,$a301,$ff00,$0182,$0313,$a401,$ff00
        dc.w    $0182,$0313,$a501,$ff00,$0182,$0413,$a601,$ff00
        dc.w    $0182,$0413,$a701,$ff00,$0182,$0524,$a801,$ff00
        dc.w    $0182,$0524,$a901,$ff00,$0182,$0625,$aa01,$ff00
        dc.w    $0182,$0625,$ab01,$ff00,$0182,$0735,$ac01,$ff00
        dc.w    $0182,$0735,$ad01,$ff00,$0182,$0836,$ae01,$ff00
        dc.w    $0182,$0836,$af01,$ff00,$0182,$0937,$b001,$ff00
        dc.w    $0182,$0937,$b101,$ff00,$0182,$0a47,$b201,$ff00
        dc.w    $0182,$0a47,$b301,$ff00,$0182,$0b48,$b401,$ff00
        dc.w    $0182,$0b48,$b501,$ff00,$0182,$0c49,$b601,$ff00
        dc.w    $0182,$0c49,$b701,$ff00,$0182,$0d5a,$b801,$ff00
        dc.w    $0182,$0d5a,$b901,$ff00,$0182,$0e5a,$ba01,$ff00
        dc.w    $0182,$0e5a,$bb01,$ff00,$0182,$0f5b,$bc01,$ff00
        dc.w    $0182,$0f5b,$bd01,$ff00,$0182,$0f6b,$be01,$ff00
        dc.w    $0182,$0f6c,$bf01,$ff00,$0182,$0f7c,$c001,$ff00
        dc.w    $0182,$0f8c,$c101,$ff00,$0182,$0f9d,$c201,$ff00
        dc.w    $0182,$0fad,$c301,$ff00,$0182,$0fad,$c401,$ff00
        dc.w    $0182,$0fbd,$c501,$ff00,$0182,$0fbe,$c601,$ff00
        dc.w    $0182,$0fce,$c701,$ff00,$0182,$0fde,$c801,$ff00
        dc.w    $0182,$0fee,$c901,$ff00,$0182,$0fef,$ca01,$ff00
        dc.w    $0182,$0fff,$cb01,$ff00,$0182,$0fef,$cc01,$ff00
        dc.w    $0182,$0fee,$cd01,$ff00,$0182,$0fde,$ce01,$ff00
        dc.w    $0182,$0fce,$cf01,$ff00,$0182,$0fbe,$d001,$ff00
        dc.w    $0182,$0fbd,$d101,$ff00,$0182,$0fad,$d201,$ff00
        dc.w    $0182,$0fad,$d301,$ff00,$0182,$0f9d,$d401,$ff00
        dc.w    $0182,$0f8c,$d501,$ff00,$0182,$0f7c,$d601,$ff00
        dc.w    $0182,$0f6c,$d701,$ff00,$0182,$0f6b,$d801,$ff00
        dc.w    $0182,$0f5b,$d901,$ff00,$0182,$0f5b,$da01,$ff00
        dc.w    $0182,$0e5a,$db01,$ff00,$0182,$0e5a,$dc01,$ff00
        dc.w    $0182,$0d5a,$0180,$0001,$01a2,$0001,$01a4,$0001
        dc.w    $01a6,$0001,$dd01,$ff00,$0182,$0d5a,$0180,$0002
        dc.w    $01a2,$0002,$01a4,$0002,$01a6,$0002,$de01,$ff00
        dc.w    $0180,$0003,$0182,$0c49,$01a2,$0003,$01a4,$0003
        dc.w    $01a6,$0003,$df01,$ff00,$0180,$0004,$0182,$0c49
        dc.w    $01a2,$0004,$01a4,$0004,$01a6,$0004,$e001,$ff00
        dc.w    $0182,$0b48,$e101,$ff00,$0182,$0b48,$e201,$ff00
        dc.w    $0180,$0005,$0182,$0a47,$01a2,$0005,$01a4,$0005
        dc.w    $01a6,$0005,$e301,$ff00,$0182,$0a47,$e401,$ff00
        dc.w    $0182,$0937,$e501,$ff00,$0180,$0006,$0182,$0937
        dc.w    $01a2,$0006,$01a4,$0006,$01a6,$0006,$e601,$ff00
        dc.w    $0182,$0836,$e701,$ff00,$0182,$0836,$e801,$ff00
        dc.w    $0182,$0735,$e901,$ff00,$0180,$0007,$0182,$0735
        dc.w    $01a2,$0007,$01a4,$0007,$01a6,$0007,$ea01,$ff00
        dc.w    $0182,$0625,$eb01,$ff00,$0182,$0625,$ec01,$ff00
        dc.w    $0182,$0524,$ed01,$ff00,$0180,$0008,$0182,$0524
        dc.w    $01a2,$0008,$01a4,$0008,$01a6,$0008,$ee01,$ff00
        dc.w    $0182,$0413,$ef01,$ff00,$0182,$0413,$0108,$ff7c
        dc.w    $010a,$ff7c,$f001,$ff00,$0182,$0304,$f101,$ff00
        dc.w    $0182,$0304,$f201,$ff00,$0180,$0009,$0182,$0305
        dc.w    $01a2,$0009,$01a4,$0009,$01a6,$0009,$f301,$ff00
        dc.w    $0182,$0305,$f401,$ff00,$0182,$0406,$f501,$ff00
        dc.w    $0182,$0406,$f601,$ff00,$0182,$0406,$f701,$ff00
        dc.w    $0182,$0407,$f801,$ff00,$0180,$000a,$0182,$0407
        dc.w    $01a2,$000a,$01a4,$000a,$01a6,$000a,$f901,$ff00
        dc.w    $0182,$0407,$fa01,$ff00,$0182,$0408,$fb01,$ff00
        dc.w    $0182,$0408,$fc01,$ff00,$0182,$0408,$fd01,$ff00
        dc.w    $0182,$0408,$fe01,$ff00,$0180,$000b,$0182,$0509
        dc.w    $01a2,$000b,$01a4,$000b,$01a6,$000b,$ff01,$ff00
        dc.w    $0182,$0509,$ffdf,$fffe,$0001,$ff00,$0182,$0509
        dc.w    $0101,$ff00,$0182,$0509,$0201,$ff00,$0182,$050a
        dc.w    $0301,$ff00,$0182,$050a,$0401,$ff00,$0182,$050a
        dc.w    $0501,$ff00,$0180,$000c,$0182,$050a,$01a2,$000c
        dc.w    $01a4,$000c,$01a6,$000c,$0601,$ff00,$0180,$000c
        dc.w    $0182,$050a,$0701,$ff00,$0180,$000c,$0182,$050b
        dc.w    $0801,$ff00,$0180,$000c,$0182,$050b,$0901,$ff00
        dc.w    $0180,$000c,$0182,$050b,$0a01,$ff00,$0180,$000c
        dc.w    $0182,$050b,$0b01,$ff00,$0180,$000c,$0182,$050b
        dc.w    $0c01,$ff00,$0180,$000d,$0182,$060c,$01a2,$000d
        dc.w    $01a4,$000d,$01a6,$000d,$0d01,$ff00,$0180,$000d
        dc.w    $0182,$060c,$0e01,$ff00,$0180,$000d,$0182,$060c
        dc.w    $0f01,$ff00,$0180,$000d,$0182,$060c,$1001,$ff00
        dc.w    $0180,$000d,$0182,$060c,$1101,$ff00,$0180,$000d
        dc.w    $0182,$060c,$1201,$ff00,$0180,$000d,$0182,$060d
        dc.w    $1301,$ff00,$0180,$000e,$0182,$060d,$01a2,$000e
        dc.w    $01a4,$000e,$01a6,$000e,$1401,$ff00,$0180,$000e
        dc.w    $0182,$060d,$1501,$ff00,$0180,$000e,$0182,$060d
        dc.w    $1601,$ff00,$0180,$000e,$0182,$060d,$1701,$ff00
        dc.w    $0180,$000e,$0182,$060d,$1801,$ff00,$0180,$000e
        dc.w    $0182,$060e,$1901,$ff00,$0180,$000e,$0182,$060e
        dc.w    $1a01,$ff00,$0180,$000e,$0182,$060e,$1b01,$ff00
        dc.w    $0180,$000f,$0182,$060f,$01a2,$000f,$01a4,$000f
        dc.w    $01a6,$000f,$1f01,$ff00,$0108,$ffd4,$010a,$ffd4
        dc.w    $ffff,$fffe

GraphicsName:   dc.b    "graphics.library",0,0
GraphicsBase:   dc.l    0
ExitFlag:       dc.w    0
                dcb.b   6,0

StarX:
        dc.w    $007b,$0040,$0000,$0009,$0045,$0138,$0089,$00d3
        dc.w    $00ad,$0043,$0038,$00b4,$007d,$0010,$00b1,$0158
        dc.w    $00fa,$015e,$0135,$009f,$0104,$0117,$0016,$008f
        dc.w    $00d0,$0070,$00ae,$007a,$0073,$00f6,$0129,$0017
        dc.w    $002b,$00fb,$012a,$003a,$0101,$0094,$0088,$0123
        dc.w    $003e,$0014,$011b,$0120,$00f9,$0041,$00b0,$010e
        dc.w    $0005,$0015,$0105,$00ec,$00e7,$006a,$010a,$00ec
        dc.w    $0117,$010b,$0011,$0011,$0028,$00e8,$015d,$00b7
        dc.w    $0014,$0004,$00e1,$00ff,$005a,$004f,$011e,$0002
        dc.w    $0056,$0005,$0099,$0095,$008f,$00be,$0020,$0007
        dc.w    $003f,$0115,$0134,$0073,$00b7,$004f,$00a1,$0035
        dc.w    $00cd,$00ef,$0092,$00c8,$00f5,$00a9,$011e,$0047
StarIntensity:
        dc.w    $0002,$0001,$0002,$0001,$0002,$0002,$0001,$0001
        dc.w    $0001,$0002,$0001,$0001,$0001,$0001,$0001,$0001
        dc.w    $0000,$0001,$0002,$0001,$0000,$0002,$0001,$0001
        dc.w    $0002,$0000,$0001,$0000,$0002,$0001,$0000,$0002
        dc.w    $0002,$0002,$0002,$0000,$0000,$0001,$0002,$0002
        dc.w    $0000,$0001,$0001,$0002,$0001,$0002,$0000,$0002
        dc.w    $0001,$0000,$0001,$0001,$0001,$0000,$0001,$0001
        dc.w    $0000,$0002,$0000,$0001,$0002,$0000,$0001,$0000
        dc.w    $0002,$0002,$0000,$0001,$0002,$0000,$0001,$0002
        dc.w    $0000,$0002,$0001,$0001,$0001,$0000,$0000,$0002
        dc.w    $0000,$0000,$0002,$0002,$0001,$0001,$0001,$0001
        dc.w    $0000,$0000,$0001,$0000,$0002,$0002,$0002,$0000
StarPixels:
        dc.w    $1000,$0000,$0000,$1000,$1000,$1000
StarSpeed:
        dc.w    $0001,$0002,$0003,$0002,$0003,$0002,$0001,$0001
        dc.w    $0002,$0003,$0002,$0002,$0003,$0001,$0003,$0003
        dc.w    $0002,$0002,$0002,$0002,$0002,$0002,$0001,$0001
        dc.w    $0003,$0002,$0002,$0001,$0002,$0003,$0002,$0002
        dc.w    $0002,$0002,$0003,$0001,$0003,$0001,$0002,$0001
        dc.w    $0002,$0003,$0001,$0002,$0003,$0001,$0003,$0003
        dc.w    $0003,$0001,$0001,$0001,$0002,$0003,$0001,$0003
        dc.w    $0002,$0002,$0003,$0001,$0002,$0001,$0002,$0001
        dc.w    $0002,$0003,$0001,$0003,$0002,$0003,$0001,$0001
        dc.w    $0002,$0001,$0002,$0002,$0003,$0002,$0002,$0002
        dc.w    $0001,$0003,$0001,$0003,$0003,$0001,$0002,$0003
        dc.w    $0002,$0003,$0001,$0003,$0002,$0002,$0002,$0003

EmptySprite:    dc.l    0
PulseDelta:     dc.w    0
PulseCount:     dc.w    0
PulseDelay:     dc.w    0
StarXByte       equ StarSprite+1
StarSprite:
        dcb.b   772,0
Font:
        incbin  "assets/font.bin"
WavePointer:
        dcb.b   4,0
WaveTable:
        incbin  "assets/wave.bin"
WaveEnd:
        dc.w    $0000
PauseDelay:
        dc.w    $0000
ScrollText:
        incbin  "assets/scroll.txt"
        dc.b    $ff,0
LetterDelay:    dc.l    0
TextPointer:    dc.l    0
ScrollState:    dc.w    0
ScrollState2:   dc.w    0
ScrollState3:   dc.w    0
ScrollState4:   dc.w    0
ScrollState5:   dc.w    0
ShiftTarget:    dc.w    0
StripBuffer:    dcb.b   16*48,0
NewLetter       equ StripBuffer+44
RipplePointer:  dc.l    0
RippleTable:
        dc.w    $0007,$0008,$0009,$0009,$000a,$000a,$000b,$000b
        dc.w    $000c,$000c,$000d,$000d,$000d,$000d,$000e,$000d
        dc.w    $000d,$000d,$000d,$000d,$000c,$000c,$000b,$000a
        dc.w    $000a,$0009,$0009,$0008,$0007,$0007,$0006,$0005
        dc.w    $0004,$0003,$0003,$0002,$0002,$0001,$0001,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0001,$0001,$0002,$0002,$0003,$0003,$0004
        dc.w    $0005,$0006,$0006
RippleEnd:
        dc.w    $0000

; Each 256 x 91 logo plane starts 48 pixels in and 21 lines down.
ScrollSurface   equ Screen+134*44
WaveCentre      equ Screen+174*44
Screen:
rowOffset set 0
        rept    4
        dcb.b   21*44,0
        rept    91
        dcb.b   6,0
        incbin  "assets/logo.bin",rowOffset,32
rowOffset set rowOffset+32
        dcb.b   6,0
        endr
        dcb.b   (290-21-91)*44,0
        endr

SongLength equ Music+950
Music:
        incbin  "assets/orpheus44.mod"
        dc.w    0
