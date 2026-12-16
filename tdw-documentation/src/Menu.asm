; The Dream Warriors - Documentation Disk 1 boot menu
; Reconstructed in 2026 from the recovered disk. Names and comments are editorial.
; File offset $400 is loaded at $38000. Preserve the original eight-byte header.

        org     $38000
        dc.l    $40004730,0

; Two Chip RAM allocations hold the text planes and double-buffered starfield.
MenuStart:
        movea.l $4.w, a6
        move.l  #$17a60, d0
        lea.l   Display(pc), a0
        bsr.w   AllocChip
        beq.w   FreeBuffers
        move.l  (a0), d0
        addi.l  #$3834, d0
        move.l  d0, MenuPlanes.l
        addi.l  #$136ec, d0
        move.l  d0, Ticker.l
        move.l  #$c470, d0
        lea.l   StarMemory(pc), a0
        bsr.w   AllocChip
        beq.w   FreeBuffers
        move.l  (a0), d0
        move.l  d0, StarFront.l
        addi.l  #$311c, d0
        move.l  d0, StarFront2.l
        addi.l  #$311c, d0
        move.l  d0, StarBack.l
        addi.l  #$311c, d0
        move.l  d0, StarBack2.l

; Reserve 820 bytes for the 81 star records.
        move.l  #$334, d0
        move.l  #$10000, d1
        jsr     -$c6(a6)
        move.l  d0, Stars.l
        beq.w   FreeBuffers
InitMenu:
        bsr.w   TakeDisplay
        bsr.w   InitStars
        bsr.w   DrawLogo
        bsr.w   PrintMenu
        move.w  #$5, Settle.l
        bsr.w   StartCopper
        lea.l   $dff144.l, a0
        moveq   #$7, d0
L04B4:
        move.l  #$0, (a0)
        addq.l  #$8, a0
        dbra    d0, L04B4
        bsr.w   AddAnimation

; Left mouse or Space chooses a row. Right mouse or Return sets bit 31.
AwaitSelection:
        tst.b   ReturnKey.l
        bne.b   Alternate
        tst.b   SpaceKey.l
        bne.b   CaptureColours
        btst.b  #$6, $bfe001.l
        beq.b   CaptureColours
        move.w  $dff016.l, d0
        andi.w  #$400, d0
        bne.b   AwaitSelection
Alternate:
        move.l  #$80000000, AltFlag.l

; Snapshot the live Copper colour values before fading.
CaptureColours:
        lea.l   FadeList(pc), a0
L04F8:
        tst.l   (a0)
        beq.b   L0508
        movea.l (a0), a1
        move.w  (a1), $4(a0)
        lea.l   $6(a0), a0
        bra.b   L04F8
L0508:
        move.w  #$1, FadeLevel.l
        move.w  PageY.l, d2
        bsr.w   RoundRow

; The vertical blank callback advances the fade.
WaitFade:
        cmpi.w  #$10, FadeLevel.l
        bne.b   WaitFade
        bsr.w   RemoveAnimation
        bsr.w   ReleaseDisplay
FreeBuffers:
        movea.l $4.w, a6
        tst.l   Display.l
        beq.b   ReturnChoice
        movea.l Display(pc), a1
        move.l  #$17a60, d0
        jsr     -$d2(a6)
        tst.l   StarFront.l
        beq.b   ReturnChoice
        movea.l StarMemory(pc), a1
        move.l  #$c470, d0
        jsr     -$d2(a6)
        tst.l   Stars.l
        beq.b   ReturnChoice
        movea.l Stars.l, a1
        move.l  #$334, d0
        jsr     -$d2(a6)

; Pass row number and alternate flag to the next program via address $380.
ReturnChoice:
        moveq   #$0, d0
        move.w  PageY.l, d0
        divu.w  #$10, d0
        andi.l  #$ffff, d0
        or.l    AltFlag(pc), d0
        move.l  d0, $380.l
        moveq   #$0, d0
        rts
AddAnimation:
        movea.l #VBlankList, a0
        movea.l #AnimationNode, a1
        bsr.w   LinkHandler
        rts
RemoveAnimation:
        movea.l #VBlankList, a0
        movea.l #AnimationNode, a1
        bsr.w   UnlinkHandler
        rts

; Map the red, green and blue nibbles independently through the fade table.
FadeColour:
        move.w  d0, d3
        lea.l   FadeTable.l, a1
        moveq   #$0, d2
        andi.w  #$f, d0
        lsl.w   #$4, d0
        lea.l   (a1, d0.w), a2
        adda.w  d1, a2
        moveq   #$0, d0
        move.b  (a2), d0
        or.w    d0, d2
        move.w  d3, d0
        andi.w  #$f0, d0
        lea.l   (a1, d0.w), a2
        adda.w  d1, a2
        moveq   #$0, d0
        move.b  (a2), d0
        lsl.w   #$4, d0
        or.w    d0, d2
        move.w  d3, d0
        andi.w  #$f00, d0
        lsr.w   #$4, d0
        lea.l   (a1, d0.w), a2
        adda.w  d1, a2
        moveq   #$0, d0
        move.b  (a2), d0
        lsl.w   #$8, d0
        or.w    d0, d2
        move.w  d2, (a0)
        rts

FadeLevel:      dc.w    0
FadeTable:
        incbin  "assets/fade.bin"

; Update every third vertical blank. Stop at step 16.
FadeStep:
        subi.w  #$1, FadeTimer.l
        bne.b   L0738
        move.w  #$3, FadeTimer.l
        lea.l   FadeList(pc), a3
        move.w  FadeLevel(pc), d1
L071E:
        movea.l (a3), a0
        move.w  $4(a3), d0
        bsr.w   FadeColour
        lea.l   $6(a3), a3
        tst.l   (a3)
        bne.b   L071E
        addq.w  #$1, d1
        move.w  d1, FadeLevel.l
L0738:
        rts

FadeTimer:      dc.w    3
AnimationNode:  dc.l    0

; Vertical blank callback. Skip input while fading, then chain to the next node.
Animate:
        tst.w   FadeLevel.l
        beq.b   L074C
        bsr.b   FadeStep
        bra.b   ScrollPage
L074C:
        bsr.w   ReadMouse
        bsr.w   ReadArrows
ScrollPage:
        bsr.w   SnapDelay
        move.w  PageY.l, d0
        mulu.w  #$2c, d0
        add.l   MenuPlanes.l, d0
        lea.l   PagePointers(pc), a0
        move.w  #$2, d1
L0770:
        move.w  d0, $6(a0)
        swap    d0
        move.w  d0, $2(a0)
        swap    d0
        addi.l  #$67a4, d0
        addq.l  #$8, a0
        dbra    d1, L0770
        bsr.w   WaveScroll
        bsr.w   AdvanceTicker
        bsr.w   UpdateStars
        bsr.w   SwapStars
        movea.l AnimationNode.l, a0
        jmp     $4(a0)

; Own the blitter and switch to private interrupt chains.
TakeDisplay:
        movea.l $4.l, a6
        lea.l   GraphicsName(pc), a1
        moveq   #$0, d0
        jsr     -$228(a6)
        move.l  d0, GfxBase.l
        movea.l d0, a6
        jsr     -$1c8(a6)
        jsr     -$e4(a6)
        movea.l $4.l, a6
        jsr     -$78(a6)
        move.w  $dff002.l, d0
        bset.l  #$f, d0
        move.w  d0, SavedDMA.l
        move.w  $dff01c.l, d0
        bset.l  #$f, d0
        move.w  d0, SavedInts.l
        move.w  #$7fff, $dff09a.l
        move.w  #$7fff, $dff09c.l
        bsr.w   InstallInterrupts
        bsr.w   InstallKeys
        move.w  #$c028, $dff09a.l
        rts
StartCopper:
        lea.l   StarBack.l, a0
        lea.l   StarPointers.l, a1
        move.w  #$3, d0
        bsr.w   SetStarPointers
        lea.l   $dff000.l, a0
        move.l  #Copper, $80(a0)
        clr.w   $88(a0)
        move.l  Display.l, d0
        move.w  #$3, d1
        move.l  #$12bc, d2
        lea.l   Copper(pc), a0
        bsr.w   SetPlanes
        lea.l   LowerPointers(pc), a0
        bsr.w   SetPlanes
        lea.l   LastPointers(pc), a0
        bsr.w   SetPlanes
        move.l  MenuPlanes.l, d0
        move.l  #$67a4, d2
        lea.l   PagePointers(pc), a0
        bsr.w   SetPlanes
        rts
ReleaseDisplay:
        move.w  #$7fff, $dff09a.l
        move.w  #$7fff, $dff09c.l
        bsr.w   RemoveKeys
        bsr.w   RestoreInterrupts
        move.w  SavedInts.l, $dff09a.l
        movea.l $4.l, a6
        jsr     -$7e(a6)
        movea.l GfxBase(pc), a6
        jsr     -$1ce(a6)
        movea.l a6, a1
        movea.l $4.l, a6
        jsr     -$19e(a6)
        bclr.b  #$6, $bfee01.l
        bclr.b  #$1, $bfe001.l
        rts

; Write high and low address words into the Copper instructions.
SetPlanes:
        movem.l d0-d1, -(a7)
        subq.w  #$1, d1
L08CA:
        move.w  d0, $6(a0)
        swap    d0
        move.w  d0, $2(a0)
        swap    d0
        add.l   d2, d0
        lea.l   $8(a0), a0
        dbra    d1, L08CA
        movem.l (a7)+, d0-d1
        rts

; Blit three planes of the TDW logo, 13 words wide by 62 rows, then print the heading.
DrawLogo:
        lea.l   $dff000.l, a0
        move.l  Display.l, d0
        addi.l  #$168, d0
        move.l  #$2, d7
        move.l  #$ffffffff, $44(a0)
        clr.w   $64(a0)
        move.w  #$12, $66(a0)
        move.l  #Logo, $50(a0)
        move.w  #$89f0, $40(a0)
        clr.w   $42(a0)
L0922:
        move.l  d0, $54(a0)
        move.w  #$f8d, $58(a0)
        addi.l  #$12bc, d0
L0932:
        btst.b  #$6, $dff002.l
        bne.b   L0932
        dbra    d7, L0922
        move.w  #$9f0, $40(a0)
        move.l  Display.l, d0
        move.l  #$2, d7
L0952:
        move.l  d0, $54(a0)
        addi.l  #$12bc, d0
L095C:
        btst.b  #$6, $dff002.l
        bne.b   L095C
        dbra    d7, L0952
        move.w  #$2c, d0
        move.w  #$0, d1
        move.w  #$4c, d2
        move.b  #$1, d3
        move.l  #$12bc, d4
        move.b  #$3, d5
        lea.l   Font.l, a0
        movea.l Display.l, a1
        lea.l   Heading.l, a2
        bsr.b   PrintText
        rts
PrintMenu:
        move.w  #$2c, d0
        move.w  #$0, d1
        move.w  #$36, d2
        move.b  #$1, d3
        move.l  #$67a4, d4
        move.b  #$3, d5
        lea.l   Font.l, a0
        movea.l MenuPlanes.l, a1
        lea.l   MenuText.l, a2
        bsr.b   PrintText
        rts

; Each 16 x 16 character uses 32 bytes per plane. LF moves down one row.
PrintText:
        move.l  d4, PlaneSize.l
        movem.l d1/a2, -(a7)
        lea.l   $dff000.l, a6
        move.l  #$ffff0000, $44(a6)
        move.w  #$fffe, $64(a6)
        move.w  #$0, $42(a6)
        subq.w  #$4, d0
        move.w  d0, $60(a6)
        move.w  d0, $66(a6)
        addq.w  #$4, d0
NextChar:
        move.b  (a2)+, d4
        beq.b   L0A78
        cmp.b   #$a, d4
        bne.b   DrawGlyph
        move.w  #$0, d1
        addi.w  #$10, d2
        bra.b   NextChar
DrawGlyph:
        movem.l d0-d7/a0-a1, -(a7)
        mulu.w  d0, d2
        move.w  d1, d6
        lsr.w   #$3, d6
        andi.l  #$fffe, d6
        add.l   d6, d2
        andi.w  #$f, d1
        adda.l  d2, a1
        subi.b  #$20, d4
        andi.w  #$ff, d4
        mulu.w  #$60, d4
        adda.l  d4, a0
        lsl.w   #$8, d1
        lsl.w   #$4, d1
        ori.w   #$b00, d1
        moveq   #$0, d6
        move.l  a0, $50(a6)
L0A42:
        move.l  a1, $48(a6)
        move.l  a1, $54(a6)
        move.w  #$fa, d7
        or.w    d1, d7
        move.w  d7, $40(a6)
        move.w  #$402, $58(a6)
        adda.l  PlaneSize(pc), a1
        addq.b  #$1, d6
L0A60:
        btst.b  #$6, $dff002.l
        bne.b   L0A60
        cmp.b   d6, d5
        bgt.b   L0A42
        movem.l (a7)+, d0-d7/a0-a1
        addi.w  #$10, d1
        bra.b   NextChar
L0A78:
        movem.l (a7)+, d1/a2
        rts

; Interpret the signed mouse counter with wraparound. Clamp the page at 480 pixels.
ReadMouse:
        move.w  MouseY.l, d0
        move.b  $dff00a.l, d1
        ext.w   d1
        move.w  PageY.l, d2
        move.w  d1, MouseY.l
        sub.w   d0, d1
        cmp.w   #$80, d1
        bmi.b   L0AA4
        subi.w  #$ff, d1
L0AA4:
        cmp.w   #$ff7f, d1
        bpl.b   L0AAE
        addi.w  #$ff, d1
L0AAE:
        move.w  d1, DeltaY.l
        sub.w   d1, d2
        tst.w   d2
        bge.b   L0ABE
        clr.w   d2
        bra.b   L0AC8
L0ABE:
        cmp.w   #$1e0, d2
        ble.b   L0AC8
        move.w  #$1e0, d2
L0AC8:
        move.w  d2, PageY.l
        rts

; Cursor keys move the page three pixels per frame.
ReadArrows:
        move.w  PageY.l, d0
        lea.l   KeyState.l, a0
        tst.b   $4d(a0)
        beq.b   L0AF2
        move.w  #$fffd, DeltaY.l
        subq.w  #$3, d0
        bge.b   L0B0C
        moveq   #$0, d0
        bra.b   L0B0C
L0AF2:
        tst.b   $4c(a0)
        beq.b   L0B0C
        move.w  #$3, DeltaY.l
        addq.w  #$3, d0
        cmp.w   #$1e0, d0
        ble.b   L0B0C
        move.w  #$1e0, d0
L0B0C:
        move.w  d0, PageY.l
        rts
SnapDelay:
        move.w  DeltaY.l, d1
        move.w  PageY.l, d2
        tst.w   d1
        beq.b   L0B38
        move.w  #$5, d0
        move.w  #$b, d3
        sub.w   d1, d3
        tst.w   d3
        bge.b   L0B34
        clr.w   d3
L0B34:
        add.w   d3, d0
        bra.b   L0B5A
L0B38:
        move.w  Settle.l, d0
        subq.w  #$1, d0
        bne.b   L0B5A
        move.w  #$5, d0

; Snap to the nearest 16-pixel row after motion settles.
RoundRow:
        move.w  d2, d1
        andi.w  #$fff0, d2
        andi.b  #$f, d1
        cmp.b   #$8, d1
        blt.b   L0B5A
        addi.w  #$10, d2
L0B5A:
        move.w  d0, Settle.l
        move.w  d2, PageY.l
        rts

; Change the three bitplane pointers and fine scroll for 32 scanlines.
WaveScroll:
        movea.l Ticker(pc), a0
        movea.l WavePtr(pc), a1
        lea.l   Scanlines(pc), a2
        moveq   #$0, d5
        moveq   #$1f, d6
L0B78:
        moveq   #$0, d0
        move.b  (a1)+, d0
        move.l  d0, d1
        andi.b  #$f, d1
        moveq   #$f, d2
        sub.b   d1, d2
        move.w  d2, $1e(a2)
        lsr.b   #$3, d0
        bclr.l  #$0, d0
        add.l   a0, d0
        lea.l   $4(a2), a2
        moveq   #$2, d7
L0B98:
        move.w  d0, $6(a2)
        swap    d0
        move.w  d0, $2(a2)
        swap    d0
        addi.l  #$3c0, d0
        lea.l   $8(a2), a2
        dbra    d7, L0B98
        lea.l   $4(a2), a2
        not.b   d5
        tst.b   d5
        bne.w   L0BC2
        lea.l   $40(a0), a0
L0BC2:
        dbra    d6, L0B78
        rts

; Advance the lower ticker. This disk has no long scroll message.
AdvanceTicker:
        move.b  PauseCount(pc), d0
        tst.b   d0
        beq.w   CheckLetter
        subq.b  #$1, d0
        move.b  d0, PauseCount.l
        rts
CheckLetter:
        move.w  TickCount(pc), d0
        cmp.w   TickPeriod(pc), d0
        bne.w   L0C76
        lea.l   TitleText(pc), a0
        move.w  TitleIndex(pc), d0
ReadTickerChar:
        move.b  (a0, d0.w), d1
        addq.w  #$1, d0
        tst.b   d1
        bne.b   L0BFE
        moveq   #$1, d0
        move.b  (a0), d1
L0BFE:
        cmp.b   #$40, d1
        bne.b   L0C10
        move.b  (a0, d0.w), d1
        addq.w  #$1, d0
        bsr.w   TickerCommand
        bra.b   ReadTickerChar
L0C10:
        move.b  d1, Glyph.l
        move.w  d0, TitleIndex.l
        move.w  #$1, TickCount.l
        move.w  #$40, d0
        move.w  #$1f0, d1
        sub.w   TickOffset(pc), d1
        clr.w   d2
        move.l  #$3c0, d4
        move.b  #$3, d5
        lea.l   Font(pc), a0
        movea.l Ticker(pc), a1
        lea.l   Glyph(pc), a2
        bsr.w   PrintText
        move.l  #$10, d0
        sub.w   TickOffset(pc), d0
        divu.w  TickSpeed(pc), d0
        move.w  d0, TickPeriod.l
        move.w  #$10, d0
        move.w  TickPeriod(pc), d1
        mulu.w  TickSpeed(pc), d1
        sub.w   d1, d0
        move.w  d0, TickOffset.l
        bra.b   ShiftTicker
L0C76:
        addq.w  #$1, d0
        move.w  d0, TickCount.l
ShiftTicker:
        lea.l   $dff000.l, a0
        move.l  #$ffffffff, d0
        move.w  TickSpeed(pc), d1
        lsr.l   d1, d0
        move.l  d0, $44(a0)
        move.w  #$0, $64(a0)
        move.w  #$0, $66(a0)
        move.l  Ticker(pc), d0
        move.l  d0, $50(a0)
        subi.l  #$2, d0
        move.l  d0, $54(a0)
        moveq   #$10, d0
        sub.w   TickSpeed(pc), d0
        lsl.w   #$8, d0
        lsl.w   #$4, d0
        ori.w   #$9f0, d0
        move.w  d0, $40(a0)
        clr.w   $42(a0)
        moveq   #$2, d7
L0CCA:
        move.w  #$420, $58(a0)
L0CD0:
        btst.b  #$6, $dff002.l
        bne.b   L0CD0
        dbra    d7, L0CCA
        rts

; Decode @ commands for timing and wave selection.
TickerCommand:
        subi.b  #$30, d1
        tst.b   d1
        bne.b   L0CF6
        move.b  (a0, d0.w), d1
        addq.w  #$1, d0
        move.b  d1, PauseCount.l
        rts
L0CF6:
        cmp.b   #$4, d1
        bge.b   L0D12
        subq.b  #$1, d1
        moveq   #$1, d2
        tst.b   d1
        beq.b   L0D0A
        andi.w  #$ff, d1
        lsl.w   d1, d2
L0D0A:
        move.w  d2, TickSpeed.l
        rts
L0D12:
        subq.b  #$4, d1
        andi.w  #$ff, d1
        mulu.w  #$1e, d1
        addi.l  #WaveTable, d1
        move.l  d1, WavePtr.l
        rts

OldLevel1:      dc.l    0
OldLevel2:      dc.l    0
OldLevel3:      dc.l    0
OldLevel4:      dc.l    0
OldLevel5:      dc.l    0
OldLevel6:      dc.l    0

; Save the six autovectors and install the level dispatchers.
InstallInterrupts:
        move.l  $64.l, OldLevel1.l
        move.l  $68.l, OldLevel2.l
        move.l  $6c.l, OldLevel3.l
        move.l  $70.l, OldLevel4.l
        move.l  $74.l, OldLevel5.l
        move.l  $78.l, OldLevel6.l
        move.l  #Level1, $64.l
        move.l  #Level2, $68.l
        move.l  #Level3, $6c.l
        move.l  #Level4, $70.l
        move.l  #Level5, $74.l
        move.l  #Level6, $78.l
        rts
RestoreInterrupts:
        move.l  OldLevel1(pc), $64.l
        move.l  OldLevel2(pc), $68.l
        move.l  OldLevel3(pc), $6c.l
        move.l  OldLevel4(pc), $70.l
        move.l  OldLevel5(pc), $74.l
        move.l  OldLevel6(pc), $78.l
        rts

; Nodes begin with a next pointer. Code starts four bytes into a node.
LinkHandler:
        move.l  (a0), (a1)
        move.l  a1, (a0)
        rts
UnlinkHandler:
        movea.l (a0), a2
        cmpa.l  a2, a1
        beq.b   L0E04
        move.l  a2, d0
        tst.l   d0
        beq.b   L0E06
        movea.l a2, a0
        bra.b   UnlinkHandler
L0E04:
        move.l  (a2), (a0)
L0E06:
        rts

; Default interrupt chain heads and acknowledgement tails.
SerialOutList: dc.l    SerialOutTail
DiskBlockList: dc.l    DiskBlockTail
SoftIntList: dc.l    SoftIntTail
PortsList: dc.l    PortsTail
CopperIRQList: dc.l    CopperIRQTail
VBlankList: dc.l    VBlankTail
BlitterList: dc.l    BlitterTail
Audio0List: dc.l    Audio0Tail
Audio1List: dc.l    Audio1Tail
Audio2List: dc.l    Audio2Tail
Audio3List: dc.l    Audio3Tail
SerialInList: dc.l    SerialInTail
DiskSyncList: dc.l    DiskSyncTail
ExternalList: dc.l    ExternalTail
SerialOutTail: dc.l    0
        move.w  #$1, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
DiskBlockTail: dc.l    0
        move.w  #$2, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
SoftIntTail: dc.l    0
        move.w  #$4, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
PortsTail: dc.l    0
        move.w  #$8, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
CopperIRQTail: dc.l    0
        move.w  #$10, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
VBlankTail: dc.l    0
        move.w  #$20, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
BlitterTail: dc.l    0
        move.w  #$40, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
Audio0Tail: dc.l    0
        move.w  #$80, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
Audio1Tail: dc.l    0
        move.w  #$100, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
Audio2Tail: dc.l    0
        move.w  #$200, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
Audio3Tail: dc.l    0
        move.w  #$400, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
SerialInTail: dc.l    0
        move.w  #$800, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
DiskSyncTail: dc.l    0
        move.w  #$1000, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
ExternalTail: dc.l    0
        move.w  #$2000, $dff09c.l
        movem.l (a7)+, d0-d7/a0-a6
        rte
Level6:
        movem.l d0-d7/a0-a6, -(a7)
        btst.b  #$5, $dff01e.l
        beq.b   L0F54
        movea.l ExternalList.l, a0
        jmp     $4(a0)
L0F54:
        movem.l (a7)+, d0-d7/a0-a6
        rte
Level5:
        movem.l d0-d7/a0-a6, -(a7)
        btst.b  #$4, $dff01e.l
        beq.b   L0F72
        movea.l DiskSyncList.l, a0
        jmp     $4(a0)
L0F72:
        btst.b  #$3, $dff01e.l
        beq.b   L0F86
        movea.l SerialInList.l, a0
        jmp     $4(a0)
L0F86:
        movem.l (a7)+, d0-d7/a0-a6
        rte
Level4:
        movem.l d0-d7/a0-a6, -(a7)
        btst.b  #$2, $dff01e.l
        beq.b   L0FA4
        movea.l Audio3List.l, a0
        jmp     $4(a0)
L0FA4:
        btst.b  #$1, $dff01e.l
        beq.b   L0FB8
        movea.l Audio2List.l, a0
        jmp     $4(a0)
L0FB8:
        btst.b  #$0, $dff01e.l
        beq.b   L0FCC
        movea.l Audio1List.l, a0
        jmp     $4(a0)
L0FCC:
        btst.b  #$7, $dff01f.l
        beq.b   L0FE0
        movea.l Audio0List.l, a0
        jmp     $4(a0)
L0FE0:
        movem.l (a7)+, d0-d7/a0-a6
        rte
Level3:
        movem.l d0-d7/a0-a6, -(a7)
        btst.b  #$6, $dff01f.l
        beq.b   L0FFE
        movea.l BlitterList.l, a0
        jmp     $4(a0)
L0FFE:
        btst.b  #$5, $dff01f.l
        beq.b   L1012
        movea.l VBlankList.l, a0
        jmp     $4(a0)
L1012:
        btst.b  #$4, $dff01f.l
        beq.b   L1026
        movea.l CopperIRQList.l, a0
        jmp     $4(a0)
L1026:
        movem.l (a7)+, d0-d7/a0-a6
        rte
Level2:
        movem.l d0-d7/a0-a6, -(a7)
        btst.b  #$3, $dff01f.l
        beq.b   L1044
        movea.l PortsList.l, a0
        jmp     $4(a0)
L1044:
        movem.l (a7)+, d0-d7/a0-a6
        rte
Level1:
        movem.l d0-d7/a0-a6, -(a7)
        btst.b  #$2, $dff01f.l
        beq.b   L1062
        movea.l SoftIntList.l, a0
        jmp     $4(a0)
L1062:
        btst.b  #$1, $dff01f.l
        beq.b   L1076
        movea.l DiskBlockList.l, a0
        jmp     $4(a0)
L1076:
        btst.b  #$0, $dff01f.l
        beq.b   L108A
        movea.l SerialOutList.l, a0
        jmp     $4(a0)
L108A:
        movem.l (a7)+, d0-d7/a0-a6
        rte
InstallKeys:
        movea.l #VBlankList, a0
        movea.l #KeyTimerNode, a1
        bsr.w   LinkHandler
        movea.l #PortsList, a0
        movea.l #KeyboardNode, a1
        bsr.w   LinkHandler
        move.b  #$88, $bfed01.l
        rts
RemoveKeys:
        movea.l #PortsList, a0
        movea.l #KeyboardNode, a1
        bsr.w   UnlinkHandler
        movea.l #VBlankList, a0
        movea.l #KeyTimerNode, a1
        bsr.w   UnlinkHandler
        rts

KeyTimerNode:   dc.l    0
CountHeldKeys:
        movea.l #KeyState, a0
        move.w  #$7f, d0
L10EA:
        tst.b   (a0, d0.w)
        beq.b   L10FE
        addi.b  #$1, (a0, d0.w)
        bpl.b   L10FE
        move.b  #$7f, (a0, d0.w)
L10FE:
        dbra    d0, L10EA
        movea.l KeyTimerNode.l, a0
        jmp     $4(a0)

KeyboardNode:   dc.l    0

; Read and acknowledge the CIA serial keyboard byte.
KeyboardIRQ:
        move.b  $bfed01.l, d0
        btst.l  #$3, d0
        beq.b   L1164
        move.b  $bfec01.l, d0
        bset.b  #$6, $bfee01.l
        move.b  #$80, $bfec01.l
        move.w  #$100, d7
L1136:
        dbra    d7, L1136
        bclr.b  #$6, $bfee01.l
        moveq   #$0, d1
        not.b   d0
        btst.l  #$0, d0
        bne.b   L114E
        moveq   #$1, d1
L114E:
        ror.b   #$1, d0
        andi.w  #$7f, d0
        move.b  d0, LastKey.l
        movea.l #KeyState, a0
        move.b  d1, (a0, d0.w)
L1164:
        movea.l KeyboardNode.l, a0
        jmp     $4(a0)

LastKey:        dc.w    0

; MEMF_CLEAR | MEMF_CHIP. Return the allocation via the caller pointer.
AllocChip:
        movem.l d0-d1/a0-a1, -(a7)
        move.l  #$10002, d1
        jsr     -$c6(a6)
        movea.l $8(a7), a0
        move.l  d0, (a0)
        tst.l   d0
        movem.l (a7)+, d0-d1/a0-a1
        rts
SetStarPointers:
        moveq   #$0, d1
L118E:
        btst.l  d1, d0
        beq.b   L11A0
        move.l  (a0)+, d3
        move.w  d3, $6(a1)
        swap    d3
        move.w  d3, $2(a1)
        addq.l  #$8, a1
L11A0:
        addq.w  #$1, d1
        cmp.w   #$6, d1
        bne.b   L118E
        rts

; Seed 81 (X, Y, Z) records from the raster counter.
InitStars:
        movea.l Stars.l, a0
        move.w  #$50, d6
L11B4:
        move.l  #$c9, d2
        bsr.b   BeamRandom
        subi.w  #$64, d0
        move.w  d0, $0(a0)
        move.l  #$c9, d2
        bsr.b   BeamRandom
        subi.w  #$64, d0
        move.w  d0, $2(a0)
        move.l  #$c8, d2
        bsr.b   BeamRandom
        move.w  d0, $4(a0)
        adda.l  #$a, a0
        dbra    d6, L11B4
        rts
BeamRandom:
        move.w  $dff006.l, d0
L11F2:
        sub.w   d2, d0
        bcc.b   L11F2
        add.w   d2, d0
        rts
SwapStars:
        lea.l   StarBack.l, a0
        lea.l   StarPointers.l, a1
        move.w  #$3, d0
        bsr.b   SetStarPointers
        move.l  StarFront.l, d0
        move.l  StarBack.l, StarFront.l
        move.l  d0, StarBack.l
        move.l  StarFront2.l, d0
        move.l  StarBack2.l, StarFront2.l
        move.l  d0, StarBack2.l
        rts

; Clear old dots in the hidden buffer, then advance and project all stars.
UpdateStars:
        move.w  #$50, d6
        lea.l   StarBack(pc), a0
        movea.l (a0), a2
        movea.l $4(a0), a3
        movea.l Stars.l, a0
        moveq   #$0, d0
L1250:
        move.w  $8(a0), d1
        move.w  $6(a0), $8(a0)
        move.b  d0, (a2, d1.w)
        move.b  d0, (a3, d1.w)
        adda.l  #$a, a0
        dbra    d6, L1250
        move.w  #$50, d6
        move.l  Stars.l, StarPtr.l
L127A:
        movea.l StarPtr(pc), a0
        bsr.w   ProjectStar
        addi.l  #$a, StarPtr.l
        dbra    d6, L127A
        rts

StarPtr:        dc.l    0
ClipStar:
        moveq   #$0, d0
        moveq   #$0, d1
        moveq   #$0, d2
        bra.w   PlotStar

; Advance Z by three, wrap it at 200 and scale X and Y by 120 / Z.
ProjectStar:
        move.w  $4(a0), d1
        subi.w  #$3, d1
        tst.w   d1
        bpl.b   L12B0
        addi.w  #$c8, d1
L12B0:
        move.w  d1, $4(a0)
        move.w  $4(a0), d2
        move.w  $0(a0), d0
        move.w  $2(a0), d1
        muls.w  #$78, d0
        muls.w  #$78, d1
        tst.w   d2
        bne.b   L12CE
        moveq   #$1, d2
L12CE:
        divs.w  d2, d0
        divs.w  d2, d1
        addi.w  #$b0, d0
        addi.w  #$8d, d1
        cmp.w   #$160, d0
        bcc.b   ClipStar
        tst.w   d0
        bmi.b   ClipStar
        cmp.w   #$11b, d1
        bcc.b   ClipStar
        tst.w   d1
        bmi.b   ClipStar
        move.w  $4(a0), d2
        cmp.w   #$a0, d2
        blt.b   L12FC
        moveq   #$1, d2
        bra.b   PlotStar
L12FC:
        cmp.w   #$50, d2
        blt.b   L1306
        moveq   #$2, d2
        bra.b   PlotStar
L1306:
        moveq   #$3, d2

; Convert screen coordinates to a byte offset and mask in two planes.
PlotStar:
        moveq   #$0, d4
        move.w  d1, d4
        mulu.w  #$2c, d4
        moveq   #$0, d3
        move.w  d0, d3
        lsr.w   #$3, d3
        add.w   d3, d4
        cmp.w   #$30a4, d4
        bcs.b   L1322
        moveq   #$0, d4
        moveq   #$0, d2
L1322:
        move.w  d4, $6(a0)
        move.w  d0, d3
        andi.w  #$7, d3
        lea.l   PixelMask(pc), a0
        move.b  (a0, d3.w), d3
        lea.l   StarBack(pc), a0
        movea.l (a0), a2
        movea.l $4(a0), a3
        btst.l  #$0, d2
        beq.b   L1348
        or.b    d3, (a2, d4.w)
L1348:
        btst.l  #$1, d2
        beq.b   L1352
        or.b    d3, (a3, d4.w)
L1352:
        rts

PixelMask:      dc.b    $80,$40,$20,$10,8,4,2,1
StarFront:      dc.l    0
StarFront2:     dc.l    0
StarBack:       dc.l    0
StarBack2:      dc.l    0
Stars:          dc.l    0

; Five planes in dual-playfield mode. Copper waits colour the lines of the logo.
StarPointers    equ Copper+$18
PagePointers    equ Copper+$260
LowerPointers   equ Copper+$3f0
LastPointers    equ Copper+$82c
Copper:
        dc.w    $00e0,$0000,$00e2,$0000,$00e8,$0000,$00ea,$0000
        dc.w    $00f0,$0000,$00f2,$0000,$00e4,$0000,$00e6,$0000
        dc.w    $00ec,$0000,$00ee,$0000,$0100,$5400,$0102,$0000
        dc.w    $0104,$0000,$0096,$85c0,$0096,$0020,$0108,$0000
        dc.w    $010a,$0000,$008e,$1b71,$0090,$36d1,$0092,$0030
        dc.w    $0094,$00d8,$0180,$0000,$0192,$0555,$0194,$0999
        dc.w    $0196,$0fff,$0184,$0870,$0186,$0880,$0188,$0990
        dc.w    $018a,$0990,$018c,$0aa0,$018e,$0dc1,$2901,$ff00
        dc.w    $0182,$0b00,$2a01,$ff00,$0182,$0b00,$2b01,$ff00
        dc.w    $0182,$0b00,$2c01,$ff00,$0182,$0b00,$2d01,$ff00
        dc.w    $0182,$0c10,$2e01,$ff00,$0182,$0c10,$2f01,$ff00
        dc.w    $0182,$0c10,$3001,$ff00,$0182,$0d21,$3101,$ff00
        dc.w    $0182,$0d31,$3201,$ff00,$0182,$0d31,$3301,$ff00
        dc.w    $0182,$0d43,$3401,$ff00,$0182,$0d64,$3501,$ff00
        dc.w    $0182,$0d76,$3601,$ff00,$0182,$0d87,$3701,$ff00
        dc.w    $0182,$0ea9,$3801,$ff00,$0182,$0ea9,$3901,$ff00
        dc.w    $0182,$0eba,$3a01,$ff00,$0182,$0eba,$3b01,$ff00
        dc.w    $0182,$0ecc,$3c01,$ff00,$0182,$0ecc,$3d01,$ff00
        dc.w    $0182,$0ecc,$3e01,$ff00,$0182,$0ecc,$3f01,$ff00
        dc.w    $0182,$0eee,$4001,$ff00,$0182,$0eee,$4101,$ff00
        dc.w    $0182,$0eee,$4201,$ff00,$0182,$0eee,$4301,$ff00
        dc.w    $0182,$0eee,$4401,$ff00,$0182,$0eee,$4501,$ff00
        dc.w    $0182,$0eee,$4601,$ff00,$0182,$0ffb,$4701,$ff00
        dc.w    $0182,$0ffb,$4801,$ff00,$0182,$0ffb,$4901,$ff00
        dc.w    $0182,$0ffb,$4a01,$ff00,$0182,$0ffb,$4b01,$ff00
        dc.w    $0182,$0ff8,$4c01,$ff00,$0182,$0ff8,$4d01,$ff00
        dc.w    $0182,$0ff8,$4e01,$ff00,$0182,$0ff4,$4f01,$ff00
        dc.w    $0182,$0ff4,$5001,$ff00,$0182,$0ff0,$5101,$ff00
        dc.w    $0182,$0ff0,$5201,$ff00,$0182,$0ee0,$5301,$ff00
        dc.w    $0182,$0ee0,$5401,$ff00,$0182,$0ee0,$5501,$ff00
        dc.w    $0182,$0ee0,$5601,$ff00,$0182,$0ee0,$5701,$ff00
        dc.w    $0182,$0ee0,$5801,$ff00,$0182,$0dd0,$5901,$ff00
        dc.w    $0182,$0dd0,$5a01,$ff00,$0182,$0dd0,$5b01,$ff00
        dc.w    $0182,$0dd0,$5c01,$ff00,$0182,$0dd0,$6701,$ff00
        dc.w    $0182,$0fdf,$0184,$0f8f,$0186,$0a1a,$0188,$0000
        dc.w    $018a,$0000,$018c,$0000,$018e,$0000,$7901,$ff00
        dc.w    $0182,$0111,$0184,$0333,$0186,$0555,$0188,$0777
        dc.w    $018a,$0999,$018c,$0bbb,$018e,$0ddd,$8801,$ff00
        dc.w    $00e0,$0000,$00e2,$0000,$00e8,$0000,$00ea,$0000
        dc.w    $00f0,$0000,$00f2,$0000,$0182,$0fff,$0184,$048f
        dc.w    $0186,$024a,$0188,$0000,$018a,$0000,$018c,$0000
        dc.w    $018e,$0000,$be01,$ff00,$0102,$0001,$0180,$0669
        dc.w    $0192,$0335,$0194,$0779,$0196,$0aaf,$0182,$0fff
        dc.w    $0184,$048f,$0186,$024a,$0188,$0000,$018a,$0000
        dc.w    $018c,$0000,$018e,$0000,$bf01,$ff00,$0102,$0002
        dc.w    $0180,$0558,$c001,$ff00,$0108,$ffd4,$0102,$0003
        dc.w    $0180,$0336,$c101,$ff00,$0108,$0000,$c201,$ff00
        dc.w    $0108,$ffd5,$c301,$ff00,$0108,$0000,$c401,$ff00
        dc.w    $0108,$ffd5,$c501,$ff00,$0108,$0000,$c601,$ff00
        dc.w    $0108,$ffd5,$c701,$ff00,$0108,$0000,$c801,$ff00
        dc.w    $0108,$ffd5,$c901,$ff00,$0108,$0000,$ca01,$ff00
        dc.w    $0108,$ffd5,$cb01,$ff00,$0108,$0000,$cc01,$ff00
        dc.w    $0108,$ffd5,$cd01,$ff00,$0108,$0000,$ce01,$ff00
        dc.w    $0108,$ffd5,$cf01,$ff00,$0108,$0000,$d001,$ff00
        dc.w    $0108,$ffd5,$d101,$ff00,$0108,$0000,$d201,$ff00
        dc.w    $0108,$ffd5,$d301,$ff00,$0108,$0000,$d401,$ff00
        dc.w    $0108,$ffd5,$d501,$ff00,$0108,$0000,$d601,$ff00
        dc.w    $0108,$ffd5,$d701,$ff00,$0108,$0000,$d801,$ff00
        dc.w    $0102,$0002,$0180,$0225,$d901,$ff00,$0102,$0001
        dc.w    $0180,$0114,$da01,$ff00,$0102,$0000,$0180,$0000
        dc.w    $0182,$0fff,$0184,$048f,$0186,$024a,$0188,$0000
        dc.w    $018a,$0000,$018c,$0000,$018e,$0000,$0192,$0555
        dc.w    $0194,$0999,$0196,$0fff,$ffdf,$fffe,$0e01,$ff00
        dc.w    $00e0,$0000,$00e2,$0000,$00e8,$0000,$00ea,$0000
        dc.w    $00f0,$0000,$00f2,$0000,$1101,$ff00,$010a,$fffe
        dc.w    $1201,$ff00,$0092,$0028,$0182,$0fff,$0184,$04ff
        dc.w    $0186,$0287

; Two display rows per ticker glyph row. The interrupt rewrites these pointers.
Scanlines:
raster set $1301
        rept 32
        dc.w    raster,$ff00,$00e0,0,$00e2,0,$00e8,0
        dc.w    $00ea,0,$00f0,0,$00f2,0,$0102,0
raster set raster+$100
        endr
        dc.w    $010a,$0002,$3301,$ff00,$00e0,$0000,$00e2,$0000
        dc.w    $00e8,$0000,$00ea,$0000,$00f0,$0000,$00f2,$0000
        dc.w    $0102,$0000,$0092,$0030,$010a,$ffd4,$ffff,$fffe
Font:
        incbin  "assets/font.bin"

; A pointer into the Copper list and a saved colour word per entry.
FadeList:
        dc.l    Copper+$5a
        dc.w    0
        dc.l    Copper+$5e
        dc.w    0
        dc.l    Copper+$62
        dc.w    0
        dc.l    Copper+$66
        dc.w    0
        dc.l    Copper+$6a
        dc.w    0
        dc.l    Copper+$6e
        dc.w    0
        dc.l    Copper+$72
        dc.w    0
        dc.l    Copper+$76
        dc.w    0
        dc.l    Copper+$7a
        dc.w    0
        dc.l    Copper+$82
        dc.w    0
        dc.l    Copper+$8a
        dc.w    0
        dc.l    Copper+$92
        dc.w    0
        dc.l    Copper+$9a
        dc.w    0
        dc.l    Copper+$a2
        dc.w    0
        dc.l    Copper+$aa
        dc.w    0
        dc.l    Copper+$b2
        dc.w    0
        dc.l    Copper+$ba
        dc.w    0
        dc.l    Copper+$c2
        dc.w    0
        dc.l    Copper+$ca
        dc.w    0
        dc.l    Copper+$d2
        dc.w    0
        dc.l    Copper+$da
        dc.w    0
        dc.l    Copper+$e2
        dc.w    0
        dc.l    Copper+$ea
        dc.w    0
        dc.l    Copper+$f2
        dc.w    0
        dc.l    Copper+$fa
        dc.w    0
        dc.l    Copper+$102
        dc.w    0
        dc.l    Copper+$10a
        dc.w    0
        dc.l    Copper+$112
        dc.w    0
        dc.l    Copper+$11a
        dc.w    0
        dc.l    Copper+$122
        dc.w    0
        dc.l    Copper+$12a
        dc.w    0
        dc.l    Copper+$132
        dc.w    0
        dc.l    Copper+$13a
        dc.w    0
        dc.l    Copper+$142
        dc.w    0
        dc.l    Copper+$14a
        dc.w    0
        dc.l    Copper+$152
        dc.w    0
        dc.l    Copper+$15a
        dc.w    0
        dc.l    Copper+$162
        dc.w    0
        dc.l    Copper+$16a
        dc.w    0
        dc.l    Copper+$172
        dc.w    0
        dc.l    Copper+$17a
        dc.w    0
        dc.l    Copper+$182
        dc.w    0
        dc.l    Copper+$18a
        dc.w    0
        dc.l    Copper+$192
        dc.w    0
        dc.l    Copper+$19a
        dc.w    0
        dc.l    Copper+$1a2
        dc.w    0
        dc.l    Copper+$1aa
        dc.w    0
        dc.l    Copper+$1b2
        dc.w    0
        dc.l    Copper+$1ba
        dc.w    0
        dc.l    Copper+$1c2
        dc.w    0
        dc.l    Copper+$1ca
        dc.w    0
        dc.l    Copper+$1d2
        dc.w    0
        dc.l    Copper+$1da
        dc.w    0
        dc.l    Copper+$1e2
        dc.w    0
        dc.l    Copper+$1ea
        dc.w    0
        dc.l    Copper+$1f2
        dc.w    0
        dc.l    Copper+$1fa
        dc.w    0
        dc.l    Copper+$202
        dc.w    0
        dc.l    Copper+$20a
        dc.w    0
        dc.l    Copper+$212
        dc.w    0
        dc.l    Copper+$21a
        dc.w    0
        dc.l    Copper+$222
        dc.w    0
        dc.l    Copper+$226
        dc.w    0
        dc.l    Copper+$22a
        dc.w    0
        dc.l    Copper+$22e
        dc.w    0
        dc.l    Copper+$232
        dc.w    0
        dc.l    Copper+$236
        dc.w    0
        dc.l    Copper+$23a
        dc.w    0
        dc.l    Copper+$242
        dc.w    0
        dc.l    Copper+$246
        dc.w    0
        dc.l    Copper+$24a
        dc.w    0
        dc.l    Copper+$24e
        dc.w    0
        dc.l    Copper+$252
        dc.w    0
        dc.l    Copper+$256
        dc.w    0
        dc.l    Copper+$25a
        dc.w    0
        dc.l    Copper+$27a
        dc.w    0
        dc.l    Copper+$27e
        dc.w    0
        dc.l    Copper+$282
        dc.w    0
        dc.l    Copper+$286
        dc.w    0
        dc.l    Copper+$28a
        dc.w    0
        dc.l    Copper+$28e
        dc.w    0
        dc.l    Copper+$292
        dc.w    0
        dc.l    Copper+$29e
        dc.w    0
        dc.l    Copper+$2a2
        dc.w    0
        dc.l    Copper+$2a6
        dc.w    0
        dc.l    Copper+$2aa
        dc.w    0
        dc.l    Copper+$2d2
        dc.w    0
        dc.l    Copper+$2e2
        dc.w    0
        dc.l    Copper+$3a6
        dc.w    0
        dc.l    Copper+$3b2
        dc.w    0
        dc.l    Copper+$3c2
        dc.w    0
        dc.l    Copper+$3c6
        dc.w    0
        dc.l    Copper+$3ca
        dc.w    0
        dc.l    Copper+$3ce
        dc.w    0
        dc.l    Copper+$3d2
        dc.w    0
        dc.l    Copper+$3d6
        dc.w    0
        dc.l    Copper+$3da
        dc.w    0
        dc.l    Copper+$3de
        dc.w    0
        dc.l    Copper+$3e2
        dc.w    0
        dc.l    Copper+$3e6
        dc.w    0
        dc.l    Copper+$41a
        dc.w    0
        dc.l    Copper+$41e
        dc.w    0
        dc.l    Copper+$422
        dc.w    0

        dc.l    0
        dc.w    0
Display:        dc.l    0
MenuPlanes:           dc.l    0
Ticker:         dc.l    0
StarMemory:     dc.l    0
PlaneSize:      dc.l    0
AltFlag:        dc.l    0
SavedDMA:       dc.w    0
SavedInts:      dc.w    0
GfxBase:        dc.l    0
GraphicsName:   dc.b    "graphics.library",0,0
MouseY:         dc.w    0
PageY:          dc.w    0
DeltaY:         dc.w    0
Settle:         dc.w    0
TickSpeed:      dc.w    2
TickOffset:     dc.w    0
TickCount:      dc.w    1
TickPeriod:     dc.w    8
SpaceKey        equ KeyState+$40
ReturnKey       equ KeyState+$44
KeyState:       dcb.b   128,0

; Preserve all spaces and trailing blank lines in the disk text.
MenuText:
        incbin  "assets/menu.txt"
        dc.w    0
PauseCount:     dc.w    0
TitleIndex:     dc.w    0
TitleText:      dc.b    "    ",0,0
Heading:        dc.b    "  DOCUMENTION DISK 1",0,0
Glyph:          dc.w    0
WavePtr:        dc.l    WaveTable
WaveTable:
        incbin  "assets/wave.bin"
Logo:
        incbin  "assets/logo.bin"
