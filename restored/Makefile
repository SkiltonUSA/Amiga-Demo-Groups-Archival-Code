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
	rm -f Mystix1 Mystix1.o

