  even

mt_sin:
  dc.b $00,$18,$31,$4a,$61,$78,$8d,$a1,$b4,$c5,$d4,$e0,$eb,$f4,$fa,$fd
  dc.b $ff,$fd,$fa,$f4,$eb,$e0,$d4,$c5,$b4,$a1,$8d,$78,$61,$4a,$31,$18

  even

mt_periods:
  dc.w $0358,$0328,$02fa,$02d0,$02a6,$0280,$025c,$023a,$021a,$01fc,$01e0
  dc.w $01c5,$01ac,$0194,$017d,$0168,$0153,$0140,$012e,$011d,$010d,$00fe
  dc.w $00f0,$00e2,$00d6,$00ca,$00be,$00b4,$00aa,$00a0,$0097,$008f,$0087
  dc.w $007f,$0078,$0071,$0000,$0000

mt_speed:   dc.b    $6
mt_songpos: dc.b    $0
mt_pattpos: dc.w    $0
mt_counter: dc.b    $0

mt_break:   dc.b    $0
mt_dmacon:  dc.w    $0
mt_samplestarts:    ds.l    $1f
mt_voice1:  ds.w    10
            dc.w    $1
            ds.w    3
mt_voice2:  ds.w    10
            dc.w    $2
            ds.w    3
mt_voice3:  ds.w    10
            dc.w    $4
            ds.w    3
mt_voice4:  ds.w    10
            dc.w    $8
            ds.w    3
