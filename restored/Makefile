VASM ?= vasmm68k_mot
VLINK ?= vlink
PNG ?= ../artwork/paralax-space.png

.PHONY: all check clean logo

all: Mystix1

check: Mystix1
	node check-music.cjs

Mystix1: Mystix1.o
	$(VLINK) -b amigahunk -kick1 -s -o $@ $<

Mystix1.o: Mystix1-recovered.asm compat.i medina.i medina.mod recovery-fonts.bin paralax.bin
	$(VASM) -m68000 -Fhunk -nosym -I. -o $@ Mystix1-recovered.asm

recovery-fonts.bin: fonts.cjs
	node fonts.cjs

logo:
	node logo.cjs "$(PNG)"

clean:
	rm -f Mystix1 Mystix1.o MystixGold MystixGold.o mystix.bin mystix-font.bin

.PHONY: mystix
mystix: MystixGold
	node check-music.cjs MystixGold
	node check-mystix.cjs

MystixGold: MystixGold.o
	$(VLINK) -b amigahunk -kick1 -s -o $@ $<

MystixGold.o: Mystix1-recovered.asm compat.i medina.i medina.mod mystix-font.bin mystix.bin
	$(VASM) -DMYSTIX_GOLD=1 -m68000 -Fhunk -nosym -I. -o $@ Mystix1-recovered.asm

mystix-font.bin: fonts.cjs
	node fonts.cjs mystix

mystix.bin: mystix-logo.cjs ../artwork/Mystix.pic1
	node mystix-logo.cjs ../artwork/Mystix.pic1
