; Original tdw-m2 AmigaDOS load file, including the two-hunk wrapper.
ScrollFont equ $34000
IntroStart equ $58000
; Assemble with -Fbin. The packed header begins at file offset $10c.
        org     0
        dc.l    $3f3,0,2,0,1,$589c,1
        dc.l    $3e9,$589c

; The AmigaDOS code hunk expands the stream backwards to $34000.
Unpack:
        lea.l   PackedHeader(pc), a0
        lea.l   ScrollFont.l, a1
        move.l  (a0)+, d0
        move.l  (a0)+, d1
        move.l  (a0)+, d5
        movea.l a1, a2
        adda.l  d0, a0
        adda.l  d1, a2
        move.l  -(a0), d0
        eor.l   d0, d5
NextToken:
        lsr.l   #$1, d0
        bne.b   L00046
        bsr.w   NextWord
L00046:
        bcs.b   ExtendedToken
        moveq   #$8, d1
        moveq   #$1, d3
        lsr.l   #$1, d0
        bne.b   L00054
        bsr.w   NextWord
L00054:
        bcs.b   ReadOffset
        moveq   #$3, d1
        clr.w   d4
L0005A:
        bsr.w   ReadBits
        move.w  d2, d3
        add.w   d4, d3
LiteralByte:
        moveq   #$7, d1
L00064:
        lsr.l   #$1, d0
        bne.b   L0006C
        bsr.w   NextWord
L0006C:
        roxl.l  #$1, d2
        dbra    d1, L00064
        move.b  d2, -(a2)
        dbra    d3, LiteralByte
        bra.w   CheckOutput
LongLiteral:
        moveq   #$8, d1
        moveq   #$8, d4
        bra.w   L0005A
ExtendedToken:
        moveq   #$2, d1
        bsr.w   ReadBits
        cmpi.b  #$2, d2
        blt.b   L000A6
        cmpi.b  #$3, d2
        beq.b   LongLiteral
        moveq   #$8, d1
        bsr.w   ReadBits
        move.w  d2, d3
        move.w  #$c, d1
        bra.w   ReadOffset
L000A6:
        move.w  #$9, d1
        add.w   d2, d1
        addq.w  #$2, d2
        move.w  d2, d3
ReadOffset:
        bsr.w   ReadBits
L000B4:
        subq.w  #$1, a2
        move.b  (a2, d2.w), (a2)
        dbra    d3, L000B4

; Show progress in COLOR00. Only jump to the intro when the XOR check passes.
CheckOutput:
        move.l  a0, $dff180.l
        cmpa.l  a2, a1
        blt.w   NextToken
        tst.l   d5
        bne.b   ChecksumFailed
        jmp     IntroStart.l
ChecksumFailed:
        move.w  #$ffff, d0
L000D8:
        move.w  d0, $dff180.l
        dbra    d0, L000D8
        moveq   #-1,d0
        rts
NextWord:
        move.l  -(a0), d0
        eor.l   d0, d5
        move    #$10, ccr
        roxr.l  #$1, d0
        rts
ReadBits:
        subq.w  #$1, d1
        clr.w   d2
L000F6:
        lsr.l   #$1, d0
        bne.b   L00104
        move.l  -(a0), d0
        eor.l   d0, d5
        move    #$10, ccr
        roxr.l  #$1, d0
L00104:
        roxl.l  #$1, d2
        dbra    d1, L000F6
        rts
PackedHeader:
        incbin  "packed.bin"
        dc.l    $3ec,0,$3f2,$3eb,1,$3f2
