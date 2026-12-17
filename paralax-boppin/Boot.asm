; Roger Ramjet, 1992 - PARALAX boot screen from the Boppin disk.
; Reconstructed from the first 1024 bytes of Capture.adf.
; Symbol names and comments added in 2026. Assemble with -no-opt -Fbin.
; Exec, Intuition and Graphics library offsets used here.
OldOpenLibrary  equ -$198
CloseLibrary    equ -$19e
FindResident    equ -$60
OpenScreen      equ -$c6
CloseScreen     equ -$42
LoadRGB4        equ -$c0
SetAPen         equ -$156
RectFill        equ -$132
SetDrMd         equ -$162
GfxMove         equ -$f0
GfxDraw         equ -$f6
GfxText         equ -$3c
BltBitMap       equ -$1e

        org     0
        dc.b    "DOS",0
        dc.l    $bae3a2a8      ; Boot checksum for this exact version
        dc.l    880            ; Root block

; Preserve caller registers. The stack frame stores graphics and intuition bases.
BootEntry:
        movem.l d2-d7/a2-a6, -(a7)
        link.w  a5, #-8
        movea.l $4.w, a6
        lea.l   GfxName(pc), a1
        jsr     OldOpenLibrary(a6)
        move.l  d0, -$4(a5)
        lea.l   IntuiName(pc), a1
        jsr     OldOpenLibrary(a6)
        move.l  d0, -$8(a5)

; Relocate the font and screen pointers in the loaded boot block.
        lea.l   FontAttr(pc), a4
        lea.l   FontName(pc), a3
        move.l  a3, (a4)
        lea.l   ScreenSpec(pc), a3
        move.l  a4, $10(a3)
        movea.l -$8(a5), a6
        lea.l   ScreenSpec(pc), a0
        jsr     OpenScreen(a6)
        movea.l d0, a4

; Load black first, then fill the lower half of the 320 x 200 screen.
        movea.l -$4(a5), a6
        lea.l   $2c(a4), a0
        lea.l   BlackPalette(pc), a1
        moveq   #$8, d0
        jsr     LoadRGB4(a6)
        lea.l   $54(a4), a1
        moveq   #$2, d0
        jsr     SetAPen(a6)
        lea.l   $54(a4), a1
        moveq   #$0, d0
        move.w  #$65, d1
        move.w  #$13f, d2
        move.w  #$c7, d3
        jsr     RectFill(a6)
        lea.l   $54(a4), a1
        moveq   #$0, d0
        jsr     SetDrMd(a6)

; Two passes for the title, followed by the address and Presents.
        lea.l   TitleText(pc), a2
        move.w  #$34, d0
        move.w  #$93, d1
        moveq   #$5, d2
        bsr.b   PrintLine
        subq.w  #$2, d0
        subq.w  #$1, d1
        moveq   #$6, d2
        bsr.b   PrintLine
        lea.l   Contact(pc), a2
        move.w  #$c, d0
        move.w  #$bc, d1
        moveq   #$7, d2
        bsr.b   PrintLine
        lea.l   Presents(pc), a2
        move.w  #$80, d0
        move.w  #$73, d1
        moveq   #$4, d2
        bsr.b   PrintLine
        bra.b   MirrorTitle

; A2 points at a word count and string. D0/D1 = position, D2 = pen.
PrintLine:
        movem.l d0-d1/a2/a6, -(a7)
        movea.l -$4(a5), a6
        lea.l   $54(a4), a1
        jsr     GfxMove(a6)
        lea.l   $54(a4), a1
        move.b  d2, d0
        jsr     SetAPen(a6)
        lea.l   $54(a4), a1
        move.w  (a2)+, d0
        movea.l a2, a0
        jsr     GfxText(a6)
        movem.l (a7)+, d0-d1/a2/a6
        rts

; Reflect the title by copying individual scanlines within the bitmap.
MirrorTitle:
        lea.l   $b8(a4), a0
        moveq   #$0, d0
        movea.l a0, a1
        move.w  d0, d2
        move.w  #$9e, d3
        move.w  #$140, d4
        moveq   #$1, d5
        move.b  #$c0, d6
        move.b  #$ff, d7
        suba.l  a2, a2
CopyRow:
        move.w  d3, d1
        addi.w  #$8b, d1
        lsr.w   #$1, d1
        movem.l d0-d1/a0-a1, -(a7)
        jsr     BltBitMap(a6)
        movem.l (a7)+, d0-d1/a0-a1
        subq.w  #$1, d3
        cmp.w   #$8b, d3
        bne.b   CopyRow

; Reuse the A shape three times. The second pass at x=98 adds the R leg.
DrawLogo:
        moveq   #$a, d7
        lea.l   GlyphP(pc), a2
        moveq   #$0, d6
        bsr.b   DrawGlyph
        move.w  #$62, d6
        bsr.b   DrawGlyph
        lea.l   GlyphA(pc), a2
        moveq   #$33, d6
        bsr.b   DrawGlyph
        move.w  #$95, d6
        bsr.b   DrawGlyph
        move.w  #$e5, d6
        bsr.b   DrawGlyph
        lea.l   GlyphR(pc), a2
        move.w  #$62, d6
        bsr.b   DrawGlyph
        lea.l   GlyphL(pc), a2
        move.w  #$c4, d6
        bsr.b   DrawGlyph
        lea.l   GlyphX(pc), a2
        move.w  #$114, d6
        bsr.b   DrawGlyph
        bra.b   ShowScreen

; $FE changes pen, $FF ends the glyph. Otherwise read a polyline.
DrawGlyph:
        movem.l d2/a2/a6, -(a7)
        movea.l -$4(a5), a6
NextCommand:
        moveq   #$0, d2
        move.b  (a2)+, d2
        cmp.b   #$ff, d2
        beq.b   GlyphDone
        cmp.b   #$fe, d2
        bne.b   StartStroke
        move.b  (a2)+, d0
        lea.l   $54(a4), a1
        jsr     SetAPen(a6)
        bra.b   NextCommand
StartStroke:
        bsr.b   GetPoint
        jsr     GfxMove(a6)
        subq.w  #$2, d2
NextPoint:
        bsr.b   GetPoint
        jsr     GfxDraw(a6)
        dbra    d2, NextPoint
        bra.b   NextCommand
GlyphDone:
        movem.l (a7)+, d2/a2/a6
        rts

; Add origin D6/D7 to the next unsigned byte pair.
GetPoint:
        lea.l   $54(a4), a1
        moveq   #$0, d0
        moveq   #$0, d1
        move.b  (a2)+, d0
        move.b  (a2)+, d1
        add.w   d6, d0
        add.w   d7, d1
        rts

; Reveal the drawing, wait for the left mouse button, release OS resources.
ShowScreen:
        movea.l -$4(a5), a6
        lea.l   $2c(a4), a0
        lea.l   Palette(pc), a1
        moveq   #$8, d0
        jsr     LoadRGB4(a6)
WaitButton:
        btst.b  #$6, $bfe001.l
        bne.b   WaitButton
        movea.l -$8(a5), a6
        movea.l a4, a0
        jsr     CloseScreen(a6)
        movea.l $4.w, a6
        movea.l -$8(a5), a1
        jsr     CloseLibrary(a6)
        movea.l -$4(a5), a1
        jsr     CloseLibrary(a6)
        unlk    a5
        movem.l (a7)+, d2-d7/a2-a6

; Return the dos.library resident initialisation pointer to the bootstrap.
BootDOS:
        lea.l   DOSName(pc), a1
        jsr     FindResident(a6)
        tst.l   d0
        beq.b   NoDOS
        movea.l d0, a0
        movea.l $16(a0), a0
        moveq   #$0, d0
        rts
NoDOS:
        moveq   #-1, d0
        rts

DOSName:    dc.b "dos.library",0
GfxName:    dc.b "graphics.library",0,0
IntuiName:  dc.b "intuition.library",0
FontAttr:   dc.l 0
            dc.w 8,0
FontName:   dc.b "topaz.font",0,0
ScreenSpec: dc.w 0,0,320,200,3
            dc.b 0,1
            dc.w 0,$010f
            dc.l 0,0,0,0
BlackPalette:
            dcb.w 8,0
Palette:    dc.w $002,$533,$136,$ddf,$ff0,$222,$d2f,$090

; Original vector paths. Each stroke starts with the number of vertices.
GlyphA:
        dc.b    $fe,$03
        dc.b    $04,$00,$3e,$00,$0d,$0d,$00,$1f,$00
        dc.b    $02,$1d,$35,$1d,$3e
        dc.b    $04,$0f,$29,$1d,$29,$1d,$14,$19,$10
        dc.b    $fe,$01
        dc.b    $04,$00,$3f,$0f,$3f,$0f,$34,$1d,$34
        dc.b    $04,$20,$01,$2c,$0d,$2c,$3f,$1d,$3f
        dc.b    $04,$0f,$28,$0f,$14,$14,$0f,$18,$0f
        dc.b    $ff
        even
GlyphL:
        dc.b    $fe,$03
        dc.b    $03,$00,$3e,$00,$00,$0f,$00
        dc.b    $02,$0f,$30,$1e,$30
        dc.b    $fe,$01
        dc.b    $03,$00,$3f,$1e,$3f,$1e,$31
        dc.b    $02,$0f,$01,$0f,$2f
        dc.b    $ff
        even
GlyphP:
        dc.b    $fe,$03
        dc.b    $03,$00,$3e,$00,$00,$25,$00
        dc.b    $04,$0f,$1d,$1f,$1d,$23,$19,$23,$11
        dc.b    $fe,$01
        dc.b    $07,$26,$01,$30,$0b,$30,$1f,$25,$2a,$0f,$2a,$0f,$3f,$00,$3f
        dc.b    $04,$0f,$1c,$0f,$0d,$1f,$0d,$22,$10
        dc.b    $ff
        even
GlyphR:         ; Added to the P outline to make R
        dc.b    $fe,$03
        dc.b    $03,$1c,$2b,$21,$30,$21,$3e
        dc.b    $fe,$01
        dc.b    $04,$21,$3f,$30,$3f,$30,$29,$2c,$25
        dc.b    $fe,$00
        dc.b    $03,$1c,$2a,$25,$2a,$2a,$25
        dc.b    $ff
GlyphX:
        dc.b    $fe,$03
        dc.b    $06,$0f,$00,$00,$00,$00,$14,$0c,$20,$00,$2c,$00,$3e
        dc.b    $04,$16,$19,$1b,$14,$1b,$00,$2a,$00
        dc.b    $03,$15,$27,$1b,$2d,$1b,$3e
        dc.b    $fe,$01
        dc.b    $03,$0f,$01,$0f,$14,$15,$1a
        dc.b    $06,$2a,$01,$2a,$14,$1e,$20,$2a,$2c,$2a,$3f,$1b,$3f
        dc.b    $04,$00,$3f,$0f,$3f,$0f,$2d,$14,$28
        dc.b    $ff

Credit:     dc.b "Coding by Roger Ramjet 1992"
Presents:   dc.w 8
            dc.b "Presents"
Contact:    dc.w 37
            dc.b "Write to P.O. Box 163 Cannington 6107",0
TitleText:  dc.w 27
            dc.b "## Boppin ## - 100% Cracked",0
Signature:  dc.b "R.Ramjet",0
            dcb.b 1024-*,0
