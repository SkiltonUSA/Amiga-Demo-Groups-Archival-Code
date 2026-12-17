THE DREAM WARRIORS  /  TDW INTRO 1
Western Australia scroll edition, 17 December 2026

This playback edit of the recovered intro displays
THE DREAM WARRIORS WESTERN AUSTRALIA PRESENTS....

The font is uppercase. The message loops with a four-space gap at
the original starting speed of two pixels per frame. The first glyph
starts on a blank instead of A. Only the message and starting font
coordinates changed from the recovered Chip RAM playback program.
The original assets, including the logo, font and music, are unchanged.

Boot TDW-Intro-1.adf in DF0 on a PAL Amiga 500 with Kickstart 1.3.
Use 512 KiB Chip RAM and 512 KiB slow RAM. For FS-UAE, select your
own ROM and the ADF. Left-click inside the intro to exit.

Source/TDW1-vasm.asm contains the revised message at msg1.
Source/TDW1.partial.S is the untouched historical fragment. Its
first 488 bytes were lost on the source disk. The graphics, tracker
patterns and samples in Source/assets came from the disk executable.

Rebuild from this folder with Python 3 and vasmm68k_mot on PATH.
The optional disk image build also needs xdftool from amitools.

    python3 Source/rebuild.py
    python3 Source/rebuild.py --adf

Programs/TDWINTRO1 uses Chip RAM for the main segment. The new OFS
disk launches this program automatically. Filesystem timestamps can
vary between builds. SHA256SUMS covers the files as distributed.
