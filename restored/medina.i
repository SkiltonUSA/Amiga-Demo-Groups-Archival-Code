; Four-channel PAL replay for the supplied M.K. module.
; All six samples are one-shots with zero finetune. The only commands in
; the score are 101, 201, C00, C40 and F03. No CIA interrupt is required.

mt_init:
            lea         _custom,a6
            move.w      $010(a6),d0         ; save audio modulation bits
            and.w       #$ff,d0
            or.w        #$8000,d0
            move.w      d0,mt_adk
            move.w      #$ff,$09e(a6)
            bsr         mt_quiet

; Build a table of sample address, word length and volume from the MOD.
            lea         mt_data+1084+18*1024,a0
            lea         mt_data+20+22,a1
            lea         mt_samples,a2
            moveq       #5,d7
.sample:    move.l      a0,(a2)+
            moveq       #0,d0
            move.w      (a1),d0
            move.w      d0,(a2)+
            move.w      2(a1),(a2)+         ; finetune byte is zero
            add.l       d0,d0               ; sample 1 exceeds 64 KiB
            adda.l      d0,a0
            lea         30(a1),a1
            dbf         d7,.sample
            clr.w       mt_order
            clr.w       mt_row
            clr.w       mt_tick
            move.w      #6,mt_speed
            rts

mt_music:
            lea         _custom,a6
            lea         $0a0(a6),a1         ; AUD0LC, then 16 bytes per voice
            lea         mt_periods,a2
            moveq       #0,d0
            move.w      mt_order,d0
            lea         mt_data+952,a0
            move.b      (a0,d0.w),d0
            lsl.w       #8,d0
            lsl.w       #2,d0
            add.w       mt_row,d0
            lea         mt_data+1084,a0
            adda.w      d0,a0
            moveq       #0,d6               ; DMA mask for retriggered samples
            moveq       #0,d7
.channel:   move.w      (a0)+,d0            ; period
            move.w      (a0)+,d1            ; instrument, command, parameter
            move.w      d1,d2
            and.w       #$0fff,d2
            tst.w       mt_tick
            bne.s       .slide
            tst.w       d0
            beq.s       .command
            bset        d7,d6
            move.w      d6,d3
            move.w      d3,dmacon(a6)       ; stop before changing AUDxLC
            lsr.w       #8,d1
            lsr.w       #4,d1
            lsl.w       #3,d1
            lea         mt_samples-8,a3
            adda.w      d1,a3
            move.l      (a3)+,(a1)
            move.w      (a3)+,4(a1)
            move.w      d0,(a2)
            move.w      d0,6(a1)
            move.w      (a3),8(a1)
.command:   cmp.w       #$f03,d2
            bne.s       .volume
            move.w      #3,mt_speed
            bra.s       .next
.volume:    cmp.w       #$c00,d2
            blo.s       .next
            and.w       #$ff,d2
            move.w      d2,8(a1)
            bra.s       .next
.slide:     cmp.w       #$101,d2
            bne.s       .down
            subq.w      #1,(a2)
            bra.s       .pitch
.down:      cmp.w       #$201,d2
            bne.s       .next
            addq.w      #1,(a2)
.pitch:     move.w      (a2),6(a1)
.next:      lea         16(a1),a1
            addq.l      #2,a2
            addq.w      #1,d7
            cmp.w       #4,d7
            bne         .channel

; Launch the notes together, then give Paula time to latch their lengths
; before pointing the next DMA reload at a silent word.
            tst.w       d6
            beq.s       .advance
            bsr         mt_delay
            or.w        #$8000,d6
            move.w      d6,dmacon(a6)
            bsr         mt_delay
            lea         $0a0(a6),a1
            moveq       #0,d7
.reload:    btst        d7,d6
            beq.s       .skip
            move.l      #mt_silence,(a1)
            move.w      #1,4(a1)
.skip:      lea         16(a1),a1
            addq.w      #1,d7
            cmp.w       #4,d7
            bne.s       .reload

.advance:   addq.w      #1,mt_tick
            move.w      mt_tick,d0
            cmp.w       mt_speed,d0
            blo.s       .done
            clr.w       mt_tick
            add.w       #16,mt_row
            cmp.w       #1024,mt_row
            blo.s       .done
            clr.w       mt_row
            addq.w      #1,mt_order
            move.w      mt_order,d0
            cmp.b       mt_data+950,d0
            blo.s       .done
            clr.w       mt_order
.done:      rts

mt_delay:   moveq       #5,d0
.line:      move.b      $006(a6),d1         ; VHPOSR vertical byte
.wait:      cmp.b       $006(a6),d1
            beq.s       .wait
            dbf         d0,.line
            rts

mt_end:     lea         _custom,a6
            move.w      mt_adk,$09e(a6)
mt_quiet:   move.w      #$000f,dmacon(a6)
            move.w      #0,$0a8(a6)
            move.w      #0,$0b8(a6)
            move.w      #0,$0c8(a6)
            move.w      #0,$0d8(a6)
            move.w      #$0780,$09c(a6)    ; acknowledge audio requests
            rts

mt_adk:     dc.w        0
mt_order:   dc.w        0
mt_row:     dc.w        0
mt_tick:    dc.w        0
mt_speed:   dc.w        0
mt_periods: ds.w        4
mt_samples: ds.b        6*8
