; The Dream Warriors / Documentation Disk 1
; Dark Helmet's 68000 loader, reconstructed from the original boot sectors.
; The ROM calls the instruction at byte 12. This block is position independent.

        org     0
        dc.b    "DOS",0
        dc.l    $73708415,880

; Exec passes the trackdisk request in A1. Save it for DoIO.
Boot:
        movea.l $4.w, a6
        movem.l d0-d7/a0-a6, -(a7)
        lea.l   DiskRequest(pc), a0
        move.l  a1, (a0)
        lea.l   Addresses(pc), a4
        lea.l   Sizes(pc), a5

; Allocate a scratch buffer in Chip RAM.
        move.l  #$400, d0
        moveq   #$2, d1
        jsr     -$c6(a6)
        lea.l   BlockBuffer(pc), a0
        move.l  d0, (a0)

; AllocAbs the segment at the requested address. The table ends in zero.
LoadSegment:
        movea.l (a4), a1
        move.l  (a5), d0
        jsr     -$cc(a6)
        bsr.b   CopySegment
        tst.l   (a4)
        bne.b   LoadSegment

; Enable display DMA and call the menu at $38008.
Launch:
        move.w  #$83f0, $dff096.l
        movea.l StartAddress(pc), a0
        jsr     (a0)
        lea.l   Addresses(pc), a4
        lea.l   Sizes(pc), a5
FreeSegment:
        movea.l (a4)+, a1
        move.l  (a5)+, d0
        beq.b   ResumeDOS
        jsr     -$d2(a6)
        bra.b   FreeSegment

; Return the dos.library resident init vector to the ROM.
ResumeDOS:
        movem.l (a7)+, d0-d7/a0-a6
        lea.l   DosName(pc), a1
        jsr     -$60(a6)
        movea.l d0, a0
        movea.l $16(a0), a0
        moveq   #$0, d0
        rts
CopySegment:
        lea.l   ReadCursor(pc), a3
        movea.l (a3), a0
        lea.l   BytesLeft(pc), a2
        move.w  (a2), d6
        movea.l (a4)+, a1
        move.l  (a5)+, d5

; Read the next sector only after consuming the previous 512 bytes.
NextByte:
        tst.w   d6
        bne.b   CopyByte
        movea.l BlockBuffer(pc), a0
        move.w  #$200, d6
        movem.l d0-d7/a0-a6, -(a7)
        lea.l   DiskOffset(pc), a0
        move.l  (a0), d0
        addi.l  #$200, d0
        move.l  d0, (a0)
        movea.l DiskRequest(pc), a1
        move.l  d0, $2c(a1)
        move.l  BlockBuffer(pc), $28(a1)
        move.w  #$2, $1c(a1)
        move.l  #$200, $24(a1)
        jsr     -$1c8(a6)
        movem.l (a7)+, d0-d7/a0-a6
CopyByte:
        move.b  (a0)+, (a1)+
        subq.w  #$1, d6
        subq.l  #$1, d5
        bne.b   NextByte
        move.l  a0, (a3)
        move.w  d6, (a2)
        rts

; Unused colour loop in the recovered block.
DiagnosticLoop:
        move.w  #$f0f, $dff180.l
        bra.b   DiagnosticLoop

DiskRequest:    dc.l    0
ReadCursor:     dc.l    0
BytesLeft:      dc.w    0
BlockBuffer:    dc.l    $400
DiskOffset:     dc.l    $200
DosName:        dc.b    "dos.library",0
StartAddress:   dc.l    $38008
Sizes:          dc.l    $4730
                dcb.l   63,0
Addresses:      dc.l    $38000
                dcb.l   63,0
        dc.b    "This is a bootblock from Dark Helmet of TDW! It is a code LOADER, not a virus!"
        dcb.b   $400-*,0
