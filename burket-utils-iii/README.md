# The Dream Warriors · Burket Utils III

This is the musical intro recovered from the Wolf disk. The disk program is named `HERR`. Its scroll credits **ROJER RAMJET** and gives the completion date as **3 March 1990**. The kit contains the intro alone. The utilities collection is outside this recovery.

## Play

Boot `Burket-Utils-III.adf` in DF0 on a PAL A500 emulator with a 68000, OCS, 1 MiB Chip RAM, 512 KiB slow RAM and your own Kickstart 1.3. Left-click to exit to AmigaDOS. The new floppy contains the executable and a startup sequence. The original disk's boot track was lost.

You can also run `HERR` from AmigaDOS. The optional macOS launcher uses FS-UAE and the extracted directory as a read-only boot drive. Set TDW_ROM to your local Kickstart path if needed. No ROM is included.

## Source and provenance

The Wolf disk preserved the complete executable. Its original assembly listing has not been located. This 2026 reconstruction uses the [related GenAm 2.08 listing](https://github.com/SkiltonUSA/Amiga-Demo-Groups-Archival-Code/blob/main/tdw/TdwIntroMusic.LST) and its [vasm adaptation](https://github.com/SkiltonUSA/Amiga-Demo-Groups-Archival-Code/tree/main/tdw/src). The header of that source credits Robert Nagajek in February 1990.

Restoring the two captions in Text4 and Text5 to BURKET UTILS and III reproduces the HERR program after restoring GenAm's relocation order and Chip RAM flags. All 43,576 bytes match the uncompressed disk executable. This validates the resulting program, including all instructions and data. It cannot establish the exact labels or comments of the lost source.

[Burket.asm](src/Burket.asm) contains the display and scroll logic. The ScrollText label holds the original 717 bytes, including the 13 @ pause markers and 21 spaces before the loop. The 255 byte restarts the message. [Scroll.txt](Scroll.txt) preserves the exact text without the terminator. The logo, IntroFont, OmegaFont and the 24,042-byte riff.wt module all match data in HERR. The music replay and register definitions are in src/includes.

## Verify and rebuild

Use Python 3 and Motorola-syntax vasm (tested with 2.0f). Put vasmm68k_mot on PATH or set VASM to its absolute path. From the extracted directory run

    shasum -a 256 -c SHA256SUMS
    python3 rebuild.py

The script builds from source and assets alone. It verifies the whole program before writing HERR. For a boot disk use `python3 rebuild.py --adf` with xdftool from amitools on PATH. This also checks the executable read back from the new disk. Filesystem timestamps can change between builds.

For an edited version, assemble a separate executable from inside src with

    vasmm68k_mot -m68000 -devpac -kick1hunks -Fhunkexe -o ../Burket-edit Burket.asm

The historical digest applies to the unedited build only.

**HERR SHA-256** · `73fe8f68e2490513605e84eecd01b61168fbe07212fabd095c38b0c48076d948`
