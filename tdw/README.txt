THE DREAM WARRIORS PRESENTS ANOTHER W.A. IMPORT
Recovered 68000 intro with music | February 1990 source header

The original source header credits Robert Nagajek. The scroll credits
ROJER RAMJET and gives 3 March 1990 as the completion date.

PLAY
The ZIP on the video page includes the executable. For a source checkout,
follow REBUILD first to generate TDW-WA in this folder.
Run TDW-WA in a PAL A500 emulator with Kickstart 1.3. Tested under PUAE
with a 68000, OCS, 1 MiB Chip RAM and 512 KiB slow RAM. The file contains
the graphics, music and player. No compiler or external data is needed.
Alternatively mount the extracted folder as a read-only bootable hard
drive at priority 10 and boot it. Left mouse button requests exit.
The supplied Run in FS-UAE.command uses an existing local FS-UAE install
and Kickstart ROM on macOS. Set TDW_ROM to specify a different ROM.
No ROM is distributed here. Use a disposable emulator session. This is
historical hardware-takeover code and has not been tested on a real Amiga.

PROVENANCE
This edition was reconstructed from the joined HiSoft GenAm 2.08 listing
TdwIntroMusic.LST, not from a surviving executable. The text copy replaces
the 31 page breaks with newlines. The original LST is unchanged. Its first
35 blocks came from the TDW Intro Music disk and the remaining blocks from
the companion DevPac2 recovery, according to the disk recovery notes.

The assembler reported a missing file at line 880 followed by 38 phasing
errors. The logo is the 420-byte PRESENTS bitmap. The original IntroFont,
OmegaFont and mod.riff.wt came from the recovered TDW disk. This listing
explicitly calls for mod.riff.wt. No placeholder song or art was added.

The listing supplied 1,036 main source lines and four expanded includes.
The reconstructed source resolves drive names locally, makes immediate
opcodes explicit, aligns the second font to a word boundary and renames
the Text symbol to ScrollText for VASM. The scroller retains the original
spelling and spacing. There are no changes to animation or replay logic.

REBUILD
Use a fresh writable copy of the folder. Python 3 and vasmm68k_mot
(VASM 2.0f tested) are required. From the extracted directory run

    python3 rebuild.py /absolute/path/to/vasmm68k_mot

This regenerates the assembly in src and overwrites TDW-WA. To assemble
local edits without regenerating source, change into src and run

    vasmm68k_mot -devpac -m68000 -kick1hunks -Fhunkexe -o ../TDW-WA TdwIntroMusic.asm

VERIFICATION
All 3,520 code bytes and 3,320 printed data bytes matched the listing.
The failed data pass was offset by 6,020 bytes after the missing logo
and second font. The script accounts for that offset and checks all four
binary assets separately. GenAm abbreviates long data lines. A complete
1990 executable for this edition has not been located for comparison.
The recording contains 9,000 PAL frames and the emulated stereo audio.
