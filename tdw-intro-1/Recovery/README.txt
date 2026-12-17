THE DREAM WARRIORS  /  TDW INTRO 1
TDW Sources 3 recovery, 17 December 2026

PLAY
Boot TDW-Intro-1.adf in DF0 on a PAL Amiga 500 with Kickstart 1.3.
Use 512 KiB Chip RAM and 512 KiB slow RAM. An FS-UAE configuration is
included. Select your own ROM and the ADF if the paths need adjusting.
Allow time for the floppy to load. Left-click to return to AmigaDOS.

The two gallery pictures 10-TDW-Intro-1 and 10-TDW-Intro-1-2 show
different moments in the same program. Both the surviving listing and
the disk executable use the repeated BLAH scroll with speed changes.

PRESERVATION
Programs/TDWINTRO1 is a byte-exact rebuild of the disk executable.
It plays with 512 KiB Chip RAM alone. With another 512 KiB of slow RAM
in UAE, the original could lose its logo, stars, scroll and music.

Programs/TDWINTRO1-Chip is the playback edition. At file offset $14,
$00 becomes $40 to set HUNKF_CHIP on the first segment. This keeps
display and sample data in memory accessible to Amiga DMA. The code
and media bytes are untouched. The new OFS boot disk contains this
edition as TDWINTRO1, plus S/startup-sequence. It is a new boot disk,
separate from the source floppy.

Source/TDW1.partial.S preserves 21,124 of the original 21,612 bytes.
The first 488 bytes were overwritten. The fragment starts partway
through Megatron's instructions. The missing text is unknown.

Source/TDW1-vasm.asm adapts the surviving source for vasm. Adjustments
include macro syntax, symbol names, branch and index sizes, immediate
opcodes and an empty sprite-table field interpreted as zero. Longword
placeholders and six padding bytes follow the disk executable. The 18
raw blocks in Source/assets were extracted from the original executable
and include the logo, font, song patterns and samples.

REBUILD
Use Python 3 and vasmm68k_mot on PATH (tested with vasm 2.0f).
For the optional ADF, also install xdftool from amitools 0.10.2.
From the directory containing this file run either command.

    python3 Source/rebuild.py
    python3 Source/rebuild.py --adf

The script restores relocation order and the second BSS hunk. It checks
the entire original executable against its SHA-256 before writing either
program. It does not require a copy of the executable as input. ADF
filesystem timestamps may differ on later builds. SHA256SUMS records
the files as distributed.

TEST
Booted the ADF in PUAE with the PAL A500 configuration above. Verified
the green animated logo, stars, copper bars, scroll, stereo audio and
left-click exit. No physical Amiga test was performed for this recovery.
