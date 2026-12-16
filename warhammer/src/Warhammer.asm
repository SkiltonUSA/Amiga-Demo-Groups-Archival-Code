; The Dream Warriors / Warhammer, 1990  |  tdw-m2
; Reconstructed Motorola 68000 disassembly. Labels and notes added in 2026.
; The scroll credits Warhammer for arrangement and thanks TST for the code.
; Assemble from the Warhammer directory with rebuild.py. Keep fixed addresses.

        org     $34000
ScrollFont:
        incbin  "assets/scroll-font.bin"
        dcb.b   $27a2,0
L41BA2:
        incbin  "assets/screen-residue.bin"
TdwGraphic:
        incbin  "assets/tdw-planes.bin"
L45370:
        incbin  "assets/buffer-residue.bin"
        dcb.b   $94e0,0

; The loader enters here. These first eight bytes also hold scroll state.
IntroStart:
        ori.b   #$0, d0
        movep.w $300(a7), d0

; Save the trap vector into the restore instruction, then enter supervisor mode.
InstallTrap:
        move.l  $80.w, $58144.l
        move.l  #$5801a, $80.w
        trap    #$0
TakeDisplay:
        move.w  #$2700, sr
        move.l  #$5957e, $dff080.l
        clr.w   $dff088.l
        move.w  #$0, $dff096.l
        move.w  #$8210, $dff096.l
        clr.l   $3f0.l
        move.l  #$5935e, d0
        move.w  d0, $59584.l
        swap    d0
        move.w  d0, $59580.l
        move.l  #$593a6, d0
        move.w  d0, $5958c.l
        swap    d0
        move.w  d0, $59588.l
        move.l  #$593ee, d0
        move.w  d0, $59594.l
        swap    d0
        move.w  d0, $59590.l
        move.l  #$59436, d0
        move.w  d0, $5959c.l
        swap    d0
        move.w  d0, $59598.l

; Clear the bitplanes before the first frame.
        lea.l   $40000.l, a0
        move.w  #$4ebf, d0
L5809E:
        clr.b   (a0)+
        dbra    d0, L5809E
        lea.l   $45fa0.l, a0
        move.w  #$8400, d0
L580AE:
        clr.w   (a0)+
        dbra    d0, L580AE
        lea.l   RasterSpace.l, a0
        lea.l   Background.l, a1
        move.w  #$21df, d0
        move.w  #$ffcc, d1
        moveq   #$4, d2
        clr.l   d3
        move.w  #$103, d3

; Write Copper waits, background colours and bitplane modulos for 260 lines.
BuildRaster:
        move.w  d0, (a0)+
        move.w  #$fffe, (a0)+
        move.w  #$180, (a0)+
        move.w  (a1)+, (a0)+
        move.w  #$108, (a0)+
        subi.b  #$1, d2
        tst.b   d2
        bne.w   L580F4
        moveq   #$4, d2
        move.w  #$34, (a0)+
        bra.w   L580F8
L580F4:
        move.w  #$ffd4, (a0)+
L580F8:
        addi.w  #$100, d0
        dbra    d3, BuildRaster
        suba.w  #$2, a0
        move.w  #$34, (a0)
        bsr.w   InitMusic

; Wait for raster line 255, then update the scroll, the TDW wave, sound and sprites.
FrameLoop:
        cmpi.b  #$ff, $dff006.l
        bne.b   FrameLoop
        bsr.w   ScrollStep
        bsr.w   WaveStep
        bsr.w   PlayTick
        bsr.w   MoveSprites

; Left mouse button requests exit.
        btst.b  #$6, $bfe001.l
        bne.w   FrameLoop
WaitForBlitter:
        btst.b  #$e, $dff002.l
        bne.w   WaitForBlitter
        bsr.w   L58FE0

; The saved trap vector overwrites this immediate at runtime.
        move.l  #$0, $80.w
        move.w  #$0, sr
        movea.l $4.w, a6
        lea.l   GraphicsName(pc), a1
        jsr     -$198(a6)
        movea.l d0, a1
        move.l  $26(a1), $5816a.l
        jsr     -$19e(a6)
        move.l  #$0, $dff080.l
        clr.w   $dff088.l
        clr.l   d0
        rts
GraphicsName:
        dc.b    "graphics.library",0,0
ScrollStep:
        subi.b  #$2, $58005.l
        move.b  $5960d.l, d0
        andi.b  #$f0, d0
        or.b    $58005.l, d0
        move.b  d0, $5960d.l
        andi.b  #$f, $5960d.l
        dc.w    $0c39,$ffff        ; cmpi.b #$ff with original high byte
        dc.l    $58005
        beq.b   L581CA
        rts
L581C0:
        addi.b  #$1, $58004.l
        rts
L581CA:
        move.b  #$f, $58005.l
        addi.w  #$2, $595f8.l
        addi.w  #$2, $59600.l
        addi.w  #$2, $59608.l
        tst.b   $58004.l
        beq.b   L581C0
        cmpi.b  #$1, $58004.l
        beq.b   L58250
        clr.b   $58004.l
        move.w  IntroStart.l, d3
        lea.l   $40000.l, a0
        adda.w  $58002.l, a0
        addi.w  #$6, $58002.l
        cmpi.w  #$30, $58002.l
        bne.b   L5824C
        move.w  #$0, d0
        move.w  d0, $595f8.l
        addi.w  #$1a40, d0
        move.w  d0, $59600.l
        addi.w  #$1a40, d0
        move.w  d0, $59608.l
        move.w  #$0, $58002.l
L5824C:
        bra.w   L582EE
L58250:
        addi.b  #$1, $58004.l
        clr.l   d0
L5825A:
        lea.l   MessagePtr.l, a0
        movea.l (a0), a0
        move.b  (a0), d0
        tst.b   d0
        bne.b   L58278
        move.l  #$5835a, MessagePtr.l
        move.b  Message.l, d0
L58278:
        addi.l  #$1, MessagePtr.l
        cmpi.b  #$2d, d0
        beq.b   L5825A
        lea.l   Alphabet.l, a0
        clr.l   d1
L58290:
        cmp.b   (a0)+, d0
        beq.b   SelectGlyph
        addq.b  #$1, d1
        bra.b   L58290
Alphabet:
        dc.b    "abcdefghijklmnopqrstuvwxyz1234567890!?. "

; Ten glyphs per row. Each is 48 pixels wide and 64 lines tall.
SelectGlyph:
        clr.w   d2
        clr.l   d3
        divu.w  #$a, d1
        move.w  d1, d3
        mulu.w  #$f00, d3
        swap    d1
        move.w  d1, d2
        asl.w   #$1, d2
        add.b   d1, d2
        asl.b   #$1, d2
        add.w   d2, d3
        move.w  d3, IntroStart.l
        move.w  $58002.l, d2
        lea.l   $40030.l, a0
        adda.w  d2, a0
L582EE:
        lea.l   ScrollFont.l, a1
        adda.w  d3, a1
        moveq   #$2, d0
CopyGlyphPlane:
        btst.b  #$e, $dff002.l
        bne.b   CopyGlyphPlane
        move.l  a1, $dff050.l
        move.l  a0, $dff054.l
        move.w  #$9f0, $dff040.l
        move.w  #$0, $dff042.l
        move.l  #$ffffffff, $dff044.l
        move.l  #$0, $dff060.l
        move.l  #$36005a, $dff064.l
        move.w  #$1003, $dff058.l
        adda.l  #$3c00, a1
        adda.l  #$1a40, a0
        dbra    d0, CopyGlyphPlane
        rts
MessagePtr:
        dc.l    Message
Message:
        incbin  "assets/scroll.txt"
        dcb.b   $50b,0

; Clear, update and draw the moving TDW strips in the alternate buffer.
WaveStep:
        bsr.b   ClearStrips
        bsr.w   ComputeWave
        bsr.w   FlipAndDraw
        rts
ClearStrips:
        clr.l   d0
        tst.b   BufferFlag.l
        beq.b   L58A1A
        clr.w   d3
        bra.w   L58A1E
L58A1A:
        move.w  #$8400, d3
L58A1E:
        clr.l   d0
        lea.l   StripOffsets.l, a0
        move.b  #$9, d0
        lea.l   $45fae.l, a2
        adda.l  d3, a2
L58A32:
        move.w  (a0)+, d1
        move.w  (a0)+, d2
        andi.w  #$ff, d1
        andi.w  #$ff, d2
        cmp.w   d1, d2
        bcc.b   L58A44
        exg.l   d1, d2
L58A44:
        move.w  (a0)+, d3
        move.w  (a0)+, d4
        andi.w  #$ff, d3
        andi.w  #$ff, d4
        cmp.w   d3, d4
        bcc.w   L58A58
        exg.l   d3, d4
L58A58:
        cmp.w   d1, d3
        bcc.w   L58A60
        exg.l   d3, d1
L58A60:
        cmp.w   d2, d4
        bcs.w   L58A68
        exg.l   d2, d4
L58A68:
        sub.w   d1, d2
        addi.w  #$23, d2
        moveq   #$1, d3
        movea.l a2, a1
        mulu.w  #$2c, d1
        adda.l  d1, a1
        lsl.w   #$6, d2
        addi.w  #$1, d2
L58A7E:
        btst.b  #$e, $dff002.l
        bne.b   L58A7E
        move.l  a1, $dff054.l
        move.l  #$2a, $dff064.l
        move.l  #$1000000, $dff040.l
        move.w  d2, $dff058.l
        adda.l  #$2c00, a1
        dbra    d3, L58A7E
        adda.l  #$2, a2
        dbra    d0, L58A32
        rts
StripOffsets:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0005,$8b1e,$0005,$8b22,$0005,$a2ae,$0000,$0000
        dc.w    $02fd,$5050,$ff02,$5050
ComputeWave:
        clr.l   d0
        clr.l   d1
        clr.l   d2
        clr.l   d3
        clr.l   d4
        clr.l   d6
        lea.l   StripOffsets.l, a0
        lea.l   $58b16.l, a2
        move.b  #$27, d6
        move.b  $58b1a.l, d0
        move.b  $58b1b.l, d1
L58B4E:
        movea.l (a2), a1
        adda.l  d0, a1
        move.b  (a1), d4
        lsr.b   #$2, d4
        movea.l (a2), a1
        adda.l  d1, a1
        move.b  (a1), d5
        lsr.b   #$2, d5
        add.w   d4, d5
        move.w  d5, (a0)+
        lea.l   $58b12.l, a6
        movea.l (a6), a6
        add.b   (a6), d0
        add.b   $1(a6), d1
        dbra    d6, L58B4E
        lea.l   $58b1a.l, a0
        lea.l   $58b0e.l, a1
        movea.l (a1), a1
        moveq   #$3, d0
L58B84:
        move.b  (a0), d1
        move.b  (a1)+, d2
        add.b   d2, d1
        move.b  d1, (a0)+
        dbra    d0, L58B84
        rts
BufferFlag:
        dc.w    $0000
FlipAndDraw:
        clr.l   d0
        tst.b   BufferFlag.l
        beq.b   L58BD2
        clr.b   BufferFlag.l
        move.w  #$e3a0, $5963c.l
        move.w  #$5, $59640.l
        move.w  #$fa0, $59644.l
        move.w  #$5, $59648.l
        move.w  #$3ba0, $5964c.l
        clr.w   d0
        bra.w   L58C06
L58BD2:
        addi.b  #$1, BufferFlag.l
        move.w  #$5fa0, $5963c.l
        move.w  #$4, $59640.l
        move.w  #$8ba0, $59644.l
        move.w  #$4, $59648.l
        move.w  #$b7a0, $5964c.l
        move.w  #$8400, d0
L58C06:
        lea.l   $45fae.l, a3
        adda.l  d0, a3
        lea.l   TdwGraphic.l, a4
        lea.l   StripOffsets.l, a2
        moveq   #$9, d3
        moveq   #$0, d1
L58C1E:
        move.w  #$f000, d2
        moveq   #$3, d0
L58C24:
        movea.l a3, a1
        move.w  (a2)+, d1
        addi.b  #$3, d1
        mulu.w  #$2c, d1
        adda.l  d1, a1
        movea.l a4, a0
        moveq   #$1, d4
L58C36:
        btst.b  #$e, $dff002.l
        bne.b   L58C36
        move.l  a0, $dff050.l
        move.l  a0, $dff04c.l
        move.l  a1, $dff048.l
        move.l  a1, $dff054.l
        move.l  #$12002a, $dff064.l
        move.l  #$2a0012, $dff060.l
        move.l  #$fca0000, $dff040.l
        move.w  d2, $dff044.l
        move.w  d2, $dff046.l
        move.w  #$681, $dff058.l
        adda.l  #$2c00, a1
        adda.l  #$258, a0
        dbra    d4, L58C36
        lsr.w   #$4, d2
        dbra    d0, L58C24
        adda.l  #$2, a3
        adda.l  #$2, a4
        dbra    d3, L58C1E
        rts

; Find the last pattern and calculate sample addresses from the 15 headers.
InitMusic:
        lea.l   Soundtrack(pc), a0
        adda.l  #$1d8, a0
        move.l  #$80, d0
        moveq   #$0, d1
L58CC4:
        move.l  d1, d2
        subq.w  #$1, d0
L58CC8:
        move.b  (a0)+, d1
        cmp.b   d2, d1
        bgt.b   L58CC4
        dbra    d0, L58CC8
        addq.b  #$1, d2
        lea.l   Soundtrack(pc), a0
        lea.l   SampleStarts(pc), a1
        asl.l   #$8, d2
        asl.l   #$2, d2
        addi.l  #$258, d2
        add.l   a0, d2
        moveq   #$e, d0
L58CEA:
        move.l  d2, (a1)+
        moveq   #$0, d1
        move.w  $2a(a0), d1
        asl.l   #$1, d1
        add.l   d1, d2
        adda.l  #$1e, a0
        dbra    d0, L58CEA
        lea.l   SampleStarts(pc), a0
        moveq   #$0, d0
L58D06:
        movea.l (a0, d0.l), a1
        clr.l   (a1)
        addq.l  #$4, d0
        cmpi.l  #$3c, d0
        bne.b   L58D06
        clr.w   $dff0a8.l
        clr.w   $dff0b8.l
        clr.w   $dff0c8.l
        clr.w   $dff0d8.l
        clr.l   $59186.l
        clr.l   $59182.l
        clr.l   $5918e.l
        move.b  $5c1d6.l, $591d3.l
        rts
StopMusic:
        clr.w   $dff0a8.l
        clr.w   $dff0b8.l
        clr.w   $dff0c8.l
        clr.w   $dff0d8.l
        move.w  #$f, $dff096.l
        rts

; Advance one tracker tick per PAL frame. Process the four Paula channels.
PlayTick:
        addq.l  #$1, $5918a.l
        cmpi.l  #$6, $5918a.l
        bne.b   L58D8A
        clr.l   $5918a.l
        bra.w   PlayRow
L58D8A:
        lea.l   VoiceOne(pc), a6
        tst.b   $3(a6)
        beq.b   L58D9C
        lea.l   $dff0a0.l, a5
        bsr.b   ChannelEffect
L58D9C:
        lea.l   VoiceTwo(pc), a6
        tst.b   $3(a6)
        beq.b   L58DAE
        lea.l   $dff0b0.l, a5
        bsr.b   ChannelEffect
L58DAE:
        lea.l   VoiceThree(pc), a6
        tst.b   $3(a6)
        beq.b   L58DC0
        lea.l   $dff0c0.l, a5
        bsr.b   ChannelEffect
L58DC0:
        lea.l   VoiceFour(pc), a6
        tst.b   $3(a6)
        beq.b   L58DD2
        lea.l   $dff0d0.l, a5
        bra.b   ChannelEffect
L58DD2:
        rts
ChannelEffect:
        move.b  $2(a6), d0
        andi.b  #$f, d0
        tst.b   d0
        beq.b   L58E2E
        cmpi.b  #$1, d0
        beq.b   L58DEE
        cmpi.b  #$2, d0
        beq.b   L58E0E
        rts
L58DEE:
        moveq   #$0, d0
        move.b  $3(a6), d0
        sub.w   d0, $16(a6)
        cmpi.w  #$71, $16(a6)
        bpl.b   L58E06
        move.w  #$71, $16(a6)
L58E06:
        move.w  $16(a6), $6(a5)
        rts
L58E0E:
        moveq   #$0, d0
        move.b  $3(a6), d0
        add.w   d0, $16(a6)
        cmpi.w  #$358, $16(a6)
        bmi.b   L58E26
        move.w  #$358, $16(a6)
L58E26:
        move.w  $16(a6), $6(a5)
        rts
L58E2E:
        cmpi.l  #$1, $5918a.l
        beq.b   L58E6C
        cmpi.l  #$2, $5918a.l
        beq.b   L58E76
        cmpi.l  #$3, $5918a.l
        beq.b   L58E82
        cmpi.l  #$4, $5918a.l
        beq.b   L58E6C
        cmpi.l  #$5, $5918a.l
        beq.b   L58E76
        rts
L58E6C:
        moveq   #$0, d0
        move.b  $3(a6), d0
        lsr.b   #$4, d0
        bra.b   L58E88
L58E76:
        moveq   #$0, d0
        move.b  $3(a6), d0
        andi.b  #$f, d0
        bra.b   L58E88
L58E82:
        move.w  $10(a6), d2
        bra.b   L58EA0
L58E88:
        asl.w   #$1, d0
        moveq   #$0, d1
        move.w  $10(a6), d1
        lea.l   Periods(pc), a0
L58E94:
        move.w  (a0, d0.l), d2
        cmp.w   (a0), d1
        beq.b   L58EA0
        addq.l  #$2, a0
        bra.b   L58E94
L58EA0:
        move.w  d2, $6(a5)
        rts
PlayRow:
        lea.l   Soundtrack(pc), a0
        movea.l a0, a3
        adda.l  #$c, a3
        movea.l a0, a2
        adda.l  #$1d8, a2
        adda.l  #$258, a0
        move.l  $59186.l, d0
        moveq   #$0, d1
        move.b  (a2, d0.l), d1
        asl.l   #$8, d1
        asl.l   #$2, d1
        add.l   $59182.l, d1
        move.l  d1, $5918e.l
        clr.w   $591d4.l
        lea.l   $dff0a0.l, a5
        lea.l   VoiceOne(pc), a6
        bsr.w   PlayNote
        lea.l   $dff0b0.l, a5
        lea.l   VoiceTwo(pc), a6
        bsr.w   PlayNote
        lea.l   $dff0c0.l, a5
        lea.l   VoiceThree(pc), a6
        bsr.w   PlayNote
        lea.l   $dff0d0.l, a5
        lea.l   VoiceFour(pc), a6
        bsr.w   PlayNote
        move.w  #$1f4, d0
L58F1E:
        dbra    d0, L58F1E
        move.w  #$8000, d0
        or.w    $591d4.l, d0
        move.w  d0, $dff096.l
        lea.l   VoiceFour(pc), a6
        cmpi.w  #$1, $e(a6)
        bne.b   L58F4E
        move.l  $a(a6), $dff0d0.l
        move.w  #$1, $dff0d4.l
L58F4E:
        lea.l   VoiceThree(pc), a6
        cmpi.w  #$1, $e(a6)
        bne.b   L58F6A
        move.l  $a(a6), $dff0c0.l
        move.w  #$1, $dff0c4.l
L58F6A:
        lea.l   VoiceTwo(pc), a6
        cmpi.w  #$1, $e(a6)
        bne.b   L58F86
        move.l  $a(a6), $dff0b0.l
        move.w  #$1, $dff0b4.l
L58F86:
        lea.l   VoiceOne(pc), a6
        cmpi.w  #$1, $e(a6)
        bne.b   L58FA2
        move.l  $a(a6), $dff0a0.l
        move.w  #$1, $dff0a4.l
L58FA2:
        move.l  $59182.l, d0
        addi.l  #$10, d0
        move.l  d0, $59182.l
        cmpi.l  #$400, d0
        bne.b   L58FE0
L58FBC:
        clr.l   $59182.l
        addq.l  #$1, $59186.l
        moveq   #$0, d0
        move.w  $591d2.l, d0
        move.l  $59186.l, d1
        cmp.l   d0, d1
        bne.b   L58FE0
        clr.l   $59186.l
L58FE0:
        tst.w   $591d6.l
        beq.b   L58FF0
        clr.w   $591d6.l
        bra.b   L58FBC
L58FF0:
        rts
PlayNote:
        move.l  (a0, d1.l), (a6)
        addq.l  #$4, d1
        moveq   #$0, d2
        move.b  $2(a6), d2
        andi.b  #$f0, d2
        lsr.b   #$4, d2
        tst.b   d2
        beq.b   L59068
        moveq   #$0, d3
        lea.l   $59192(pc), a1
        move.l  d2, d4
        asl.l   #$2, d2
        mulu.w  #$1e, d4
        move.l  (a1, d2.l), $4(a6)
        move.w  (a3, d4.l), $8(a6)
        move.w  $2(a3, d4.l), $12(a6)
        move.w  $4(a3, d4.l), d3
        tst.w   d3
        beq.b   L59052
        move.l  $4(a6), d2
        add.l   d3, d2
        move.l  d2, $4(a6)
        move.l  d2, $a(a6)
        move.w  $6(a3, d4.l), $8(a6)
        move.w  $6(a3, d4.l), $e(a6)
        move.w  $12(a6), $8(a5)
        bra.b   L59068
L59052:
        move.l  $4(a6), d2
        add.l   d3, d2
        move.l  d2, $a(a6)
        move.w  $6(a3, d4.l), $e(a6)
        move.w  $12(a6), $8(a5)
L59068:
        tst.w   (a6)
        beq.b   L59090
        move.w  (a6), $10(a6)
        move.w  $14(a6), $dff096.l
        move.l  $4(a6), (a5)
        move.w  $8(a6), $4(a5)
        move.w  (a6), $6(a5)
        move.w  $14(a6), d0
        or.w    d0, $591d4.l
L59090:
        tst.w   (a6)
        beq.b   L59098
        move.w  (a6), $16(a6)
L59098:
        move.b  $2(a6), d0
        andi.b  #$f, d0
        cmpi.b  #$b, d0
        beq.b   L590C0
        cmpi.b  #$c, d0
        beq.b   L590D6
        cmpi.b  #$d, d0
        beq.b   L590DE
        cmpi.b  #$e, d0
        beq.b   L590E6
        cmpi.b  #$f, d0
        beq.b   L59102
        rts
L590C0:
        not.w   $591d6.l
        moveq   #$0, d0
        move.b  $3(a6), d0
        subq.b  #$1, d0
        move.l  d0, $59186.l
        rts
L590D6:
        move.b  $3(a6), $8(a5)
        rts
L590DE:
        not.w   $591d6.l
        rts
L590E6:
        moveq   #$0, d0
        move.b  $3(a6), d0
        andi.b  #$1, d0
        rol.b   #$1, d0
        andi.b  #$fd, $bfe001.l
        or.b    d0, $bfe001.l
        rts
L59102:
        move.b  $3(a6), d0
        andi.b  #$f, d0
        beq.b   L59118
        clr.l   $5918a.l
        move.b  d0, $58d79.l
L59118:
        rts
VoiceOne:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0001,$0000,$0000
VoiceTwo:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0002,$0000,$0000
VoiceThree:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0004,$0000,$0000
VoiceFour:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0008,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000
SampleStarts:
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000
Periods:
        dc.w    $0358,$0328,$02fa,$02d0,$02a6,$0280,$025c,$023a
        dc.w    $021a,$01fc,$01e0,$01c5,$01ac,$0194,$017d,$0168
        dc.w    $0153,$0140,$012e,$011d,$010d,$00fe,$00f0,$00e2
        dc.w    $00d6,$00ca,$00be,$00b4,$00aa,$00a0,$0097,$008f
        dc.w    $0087,$007f,$0078,$0071,$0000,$0000,$0000

; Update the position words of the four year digits.
MoveSprites:
        moveq   #$0, d0
        moveq   #$0, d1
        moveq   #$0, d2
        moveq   #$0, d3
        moveq   #$0, d4
        moveq   #$0, d5
        lea.l   $59338.l, a0
        lea.l   SpriteWavePtr.l, a2
        moveq   #$3, d6
        move.b  $59348.l, d0
        move.b  $59349.l, d1
        move.b  $5934a.l, d2
        move.b  $5934b.l, d3
L59258:
        movea.l (a2), a1
        adda.l  d0, a1
        move.b  (a1), d4
        lsr.b   #$1, d4
        movea.l (a2), a1
        adda.l  d1, a1
        move.b  (a1), d7
        lsr.b   #$2, d7
        add.b   d7, d4
        lsr.b   #$1, d4
        addi.b  #$5a, d4
        move.w  d4, (a0)+
        movea.l (a2), a1
        adda.l  d2, a1
        move.b  (a1), d5
        lsr.b   #$1, d5
        movea.l (a2), a1
        adda.l  d3, a1
        move.b  (a1), d7
        lsr.b   #$1, d7
        add.b   d7, d5
        lsr.b   #$1, d5
        addi.b  #$50, d5
        move.w  d5, (a0)+
        lea.l   $5935a.l, a6
        movea.l (a6), a6
        add.b   $1(a6), d0
        add.b   $2(a6), d1
        sub.b   $3(a6), d2
        sub.b   $4(a6), d3
        dbra    d6, L59258
        lea.l   $59348.l, a0
        lea.l   $59356.l, a1
        movea.l (a1), a1
        moveq   #$4, d0
L592B8:
        move.b  (a0), d1
        move.b  (a1)+, d2
        add.b   d2, d1
        move.b  d1, (a0)+
        dbra    d0, L592B8
        lea.l   $59338.l, a0
        move.w  (a0)+, d0
        move.b  d0, $5935f.l
        move.w  (a0)+, d0
        move.b  d0, YearSprites.l
        addi.b  #$10, d0
        move.b  d0, $59360.l
        move.w  (a0)+, d0
        move.b  d0, $593a7.l
        move.w  (a0)+, d0
        move.b  d0, $593a6.l
        addi.b  #$10, d0
        move.b  d0, $593a8.l
        move.w  (a0)+, d0
        move.b  d0, $593ef.l
        move.w  (a0)+, d0
        move.b  d0, $593ee.l
        addi.b  #$10, d0
        move.b  d0, $593f0.l
        move.w  (a0)+, d0
        move.b  d0, $59437.l
        move.w  (a0)+, d0
        move.b  d0, $59436.l
        addi.b  #$10, d0
        move.b  d0, $59438.l
        rts
SpriteWavePtr:
        dc.w    $0005,$947e,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w    $0000,$0000,$0000,$0000,$0204,$0603,$0005,$1407
        dc.w    $0800,$0005,$934c,$0005,$9350
YearSprites:
        incbin  "assets/year-sprites.bin"
SpriteWave:
        incbin  "assets/sprite-wave.bin"
Copper:
        dc.w    $0120,$0000,$0122,$0000,$0124,$0000,$0126,$0000
        dc.w    $0128,$0000,$012a,$03f0,$012c,$0000,$012e,$03f0
        dc.w    $0130,$0000,$0132,$03f0,$0134,$0000,$0136,$03f0
        dc.w    $01a0,$0000,$01a2,$0aa0,$01a4,$0dd0,$01a6,$0cc0
        dc.w    $01a8,$0000,$01aa,$0aa0,$01ac,$0dd0,$01ae,$0cc0
        dc.w    $0138,$0000,$013a,$03f0,$013c,$0000,$013e,$03f0
        dc.w    $008e,$2973,$0090,$29c1,$0092,$0028,$0094,$00d0
        dc.w    $1809,$fffe,$00e0,$0004,$00e2,$0002,$00e8,$0004
        dc.w    $00ea,$1a42,$00f0,$0004,$00f2,$3482,$0102,$0000
        dc.w    $0108,$0034,$0100,$6400,$0182,$0222,$0182,$0222
        dc.w    $0184,$069f,$0186,$058f,$0188,$046f,$018a,$024f
        dc.w    $018c,$012f,$018e,$000f,$00e4,$0004,$00e6,$5fa0
        dc.w    $00ec,$0004,$00ee,$8ba0,$00f4,$0004,$00f6,$b7a0
        dc.w    $010a,$0000,$0190,$0000,$0192,$0454,$0194,$0555
        dc.w    $0196,$0084,$0198,$046f,$019a,$024f,$019c,$012f
        dc.w    $019e,$000f
RasterSpace:
        dcb.b   $c30,0
L5A2A2:
        dc.w    $ffff,$fffe,$0000,$0000,$0000,$0000
StripWave:
        incbin  "assets/strip-wave.bin"
Background:
        incbin  "assets/raster-colours.bin"
        dcb.b   $19f2,0
Soundtrack:
        incbin  "assets/warhammer.mod"
        dcb.b   $68,0
