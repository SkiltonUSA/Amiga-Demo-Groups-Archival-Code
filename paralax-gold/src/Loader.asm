; PARALAX Gold - original overlay loader reconstructed from intro1.
; Flat output with explicit AmigaDOS hunk records and a file-relative origin.
        org     0
        dc.l    $3f3,0,2,0,1,$b0,0,$3e9
SegList:
        dc.l    $b0
LoaderStart:
        bra.w   OpenDos
        dc.l    $abcd
FileHandle:
        dcb.b   18,0
        dc.w    $5ba0
        dc.b    7,"Overlay"
DosName:
        dc.b    "dos.library",0
OverlayOffset:
        dc.l    Overlay
Banner:
        dc.b    0,"                    "
        dcb.b   29,0
ReadBuffer: dc.l 0
BufferEnd:  dc.l 0

; AmigaDOS supplies the overlay file handle. Open dos.library.
OpenDos:
        movem.l d0-d7/a0-a3/a5-a6, -(a7)
        lea.l   DosName(pc), a1
        moveq   #$0, d0
        movea.l $4.w, a6
        jsr     -$228(a6)
        movea.l d0, a5
        bne.b   PrintBanner
        movem.l (a7)+, d0-d7/a0-a3/a5-a6
        moveq   #$0, d0
        rts
PrintBanner:
        jsr     -$3c(a5)
        move.l  d0, d1
        lea.l   Banner(pc), a0
        move.l  a0, d2
L00BC:
        tst.b   (a0)+
        bne.b   L00BC
        move.b  #$a, -$1(a0)
        move.l  a0, d3
        sub.l   d2, d3
        jsr     -$30(a5)
        move.l  FileHandle(pc), d1
        move.l  OverlayOffset(pc), d2
        moveq   #-1, d3
        jsr     -$42(a5)
        move.l  #$1400, d0
        moveq   #$0, d1
        jsr     -$c6(a6)
        lea.l   LoaderStart(pc), a4
        move.l  d0, $66(a4)
        bne.b   L0100
        movea.l a5, a1
        jsr     -$19e(a6)
        movem.l (a7)+, d0-d7/a0-a3/a5-a6
        moveq   #$0, d0
        rts
L0100:
        addi.l  #$1400, d0
        move.l  d0, $6a(a4)
        bsr.w   ReadBlock
        move.l  (a0)+, d7
        move.l  d7, d6
        movea.l SegList(pc), a1
        adda.l  a1, a1
        adda.l  a1, a1
        move.l  a1, -(a7)

; Separate size and memory flags. Allocate cleared memory and link the BPTRs.
AllocHunk:
        move.l  (a0)+, d0
        cmpa.l  BufferEnd(pc), a0
        bne.b   L0128
        bsr.w   ReadBlock
L0128:
        move.l  d0, d1
        andi.l  #$ffffff, d0
        addq.l  #$8, d0
        move.l  d0, d5
        rol.l   #$8, d1
        andi.l  #$7, d1
        addi.l  #$10000, d1
        movem.l d5-d7/a0-a1, -(a7)
        jsr     -$c6(a6)
        movem.l (a7)+, d5-d7/a0-a1
        tst.l   d0
        beq.w   NoMemory
        addq.l  #$4, d0
        move.l  d0, d1
        lsr.l   #$2, d0
        move.l  d0, (a1)
        movea.l d1, a1
        move.l  d5, -$4(a1)
        dbra    d6, AllocHunk
        clr.l   (a1)
        movea.l (a7)+, a4
NextHunk:
        movea.l (a4), a4
        adda.l  a4, a4
        adda.l  a4, a4
        move.l  (a0)+, d0
        cmpa.l  BufferEnd(pc), a0
        bne.b   L017C
        bsr.w   ReadBlock
L017C:
        tst.l   d0
        bne.b   L0186
        dbra    d7, NextHunk
        bra.b   RunIntro
L0186:
        lea.l   $4(a4), a1
        move.l  -$8(a1), d0
        subq.l  #$8, d0
        tst.l   d0
        beq.b   Relocate
        bsr.w   Expand

; Read a group of offsets and add the loaded segment address to each long.
Relocate:
        move.l  (a0)+, d0
        cmpa.l  BufferEnd(pc), a0
        bne.b   L01A2
        bsr.b   ReadBlock
L01A2:
        tst.l   d0
        beq.b   L01DA
        movea.l SegList(pc), a3
        adda.l  a3, a3
        adda.l  a3, a3
        move.l  (a0)+, d1
        cmpa.l  BufferEnd(pc), a0
        bne.b   FollowLink
        bsr.b   ReadBlock
FollowLink:
        movea.l (a3), a3
        adda.l  a3, a3
        adda.l  a3, a3
        dbra    d1, FollowLink
        move.l  a3, d2
        addq.l  #$4, d2
FixPointer:
        move.l  (a0)+, d1
        cmpa.l  BufferEnd(pc), a0
        bne.b   L01D0
        bsr.b   ReadBlock
L01D0:
        add.l   d2, $4(a4, d1.l)
        subq.l  #$1, d0
        bne.b   FixPointer
        bra.b   Relocate
L01DA:
        dbra    d7, NextHunk

; Free the temporary buffer, close DOS and jump past the first link.
RunIntro:
        movea.l ReadBuffer(pc), a1
        move.l  #$1400, d0
        jsr     -$d2(a6)
        movea.l a5, a1
        jsr     -$19e(a6)
        movea.l SegList(pc), a0
        adda.l  a0, a0
        adda.l  a0, a0
        movea.l (a0), a4
        adda.l  a4, a4
        adda.l  a4, a4
        addq.l  #$4, a4
        movem.l (a7)+, d0-d7/a0-a3/a5-a6
        jmp     (a4)
NoMemory:
        addq.l  #$4, a7
        clr.l   (a1)
        movem.l (a7)+, d0-d7/a0-a3/a5-a6
        rts
ReadBlock:
        movem.l d0-d7/a1-a6, -(a7)
        move.l  FileHandle(pc), d1
        move.l  ReadBuffer(pc), d2
        move.l  #$1400, d3
        jsr     -$2a(a5)
        movem.l (a7)+, d0-d7/a1-a6
        movea.l ReadBuffer(pc), a0
        rts

; Forward LZ stream. D0 holds the bit reservoir and A2 marks the end.
Expand:
        lea.l   (a1, d0.l), a2
        moveq   #$0, d0
ReadToken:
        lsl.l   #$1, d0
        bne.b   L0240
        bsr.w   RefillBits
L0240:
        bcs.b   LongToken
        lsl.l   #$1, d0
        bne.b   L024A
        bsr.w   RefillBits
L024A:
        bcs.b   MatchTwo
        moveq   #$2, d1
        bsr.b   ReadBits
        move.w  d2, d3
CopyLiteral:
        moveq   #$7, d1
        bsr.b   ReadBits
        move.b  d2, (a1)+
        dbra    d3, CopyLiteral
        cmpa.l  a1, a2
        bgt.b   ReadToken
        rts
MatchTwo:
        moveq   #$7, d1
        bsr.b   ReadBits
        addq.w  #$2, d2
        neg.w   d2
        move.b  (a1, d2.w), (a1)+
        move.b  (a1, d2.w), (a1)+
        cmpa.l  a1, a2
        bgt.b   ReadToken
        rts
LongToken:
        moveq   #$1, d1
        bsr.b   ReadBits
        cmp.w   #$2, d2
        bgt.b   LongLiteral
        beq.b   ExtendedMatch
        moveq   #$8, d1
        add.w   d2, d1
        moveq   #$2, d3
        add.w   d2, d3
        bsr.b   ReadBits
        add.w   d3, d2
        addq.w  #$1, d2
        neg.w   d2
CopyMatch:
        move.b  (a1, d2.w), (a1)+
        dbra    d3, CopyMatch
        cmpa.l  a1, a2
        bgt.b   ReadToken
        rts
ExtendedMatch:
        moveq   #$7, d1
        bsr.b   ReadBits
        move.w  d2, d3
        addq.w  #$2, d3
        moveq   #$b, d1
        bsr.b   ReadBits
        addq.w  #$3, d2
        neg.w   d2
        bra.b   CopyMatch
LongLiteral:
        moveq   #$7, d1
        bsr.b   ReadBits
        move.w  d2, d3
        addq.w  #$8, d3
        bra.b   CopyLiteral
ReadBits:
        moveq   #$0, d2
L02C0:
        lsl.l   #$1, d0
        bne.b   L02C6
        bsr.b   RefillBits
L02C6:
        roxl.w  #$1, d2
        dbra    d1, L02C0
        rts

; ROXL introduces a sentinel at bit zero. The carry returns the next bit.
RefillBits:
        move.l  (a0)+, d0
        cmpa.l  BufferEnd(pc), a0
        bne.b   L02DA
        bsr.w   ReadBlock
L02DA:
        move    #$10, ccr
        roxl.l  #$1, d0
        rts
        dc.w    0
        dc.l    $3f2,$3f5,0,$3f6
Overlay:
        dc.l    0,$0202cb08,$ffffffff
        incbin  "stream.bin"
        incbin  "relocations.bin"
