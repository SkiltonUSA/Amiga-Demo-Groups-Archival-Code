; Minimal compatibility definitions for the original 1990 source.
; Offsets follow the Amiga custom-chip register map and Kickstart LVOs.

_custom             equ     $dff000

dmaconr             equ     $002
vposr               equ     $004
bltcon0             equ     $040
bltcon1             equ     $042
bltafwm             equ     $044
bltalwm             equ     $046
bltcpth             equ     $048
bltapth             equ     $050
bltdpth             equ     $054
bltsize             equ     $058
bltcmod             equ     $060
bltamod             equ     $064
bltdmod             equ     $066
cop1lch             equ     $080
copjmp1             equ     $088
diwstrt             equ     $08e
diwstop             equ     $090
ddfstrt             equ     $092
ddfstop             equ     $094
dmacon              equ     $096
bplcon0             equ     $100
bplcon1             equ     $102
bplcon2             equ     $104
bpl1mod             equ     $108
bpl2mod             equ     $10a
color00             equ     $180
color09             equ     $192
color17             equ     $1a2
color18             equ     $1a4
color19             equ     $1a6

_LVODisable         equ     -120
_LVOEnable          equ     -126
_LVOWaitBlit        equ     -228
_LVOOwnBlitter      equ     -456
_LVODisownBlitter   equ     -462
_LVOOpenLibrary     equ     -552
_LVOCloseLibrary    equ     -414
_LVOLoadView        equ     -222
_LVOWaitTOF         equ     -270

