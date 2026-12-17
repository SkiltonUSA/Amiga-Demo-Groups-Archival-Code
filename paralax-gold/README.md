# PARALAX Gold · GFX Demo Disk No. 1

[Watch the intro](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/#paralax-gold) · [Download the executable, source and assets](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/PARALAX-Gold.zip)

The PARALAX/Wildside scroll credits **Roger Ramjet of Wildside** for code, **Orpheus of D-Mob** for music and **Pink Panther** for the message. **Wolf** signed the gold logo.

The recovered disk contains the Amiga executable `intro1`. Its original development listing has not been found. [Gold.asm](src/Gold.asm) and [Loader.asm](src/Loader.asm) are 2026 disassemblies. Labels, comments, asset filenames and the Python repacker were added during recovery. The separate Mystix listing was not used in this build.

## Run in UAE

Extract the ZIP. Mount the `PARALAX-Gold` folder as a bootable, read-only hard drive on a PAL Amiga 500 with a 68000, OCS and your own Kickstart 1.3 ROM. The startup sequence runs `SYS:intro1`. The left mouse button exits the intro. On macOS, the included FS-UAE launcher accepts the ROM path in the `PARALAX_ROM` environment variable.

The single file [intro1](intro1) also runs on its own from an AmigaDOS Shell. It contains the music, font, logo and scroll. No emulator, ROM or disk image is distributed here.

## Rebuild

Use Python 3.9 or newer and Motorola-syntax vasm (tested with 2.0f). Put `vasmm68k_mot` on PATH or set `VASM` to its absolute path. From this folder run

```sh
python3 rebuild.py
cmp intro1.rebuilt intro1
```

The script writes two Amiga executables. **intro1.rebuilt** matches the disk file byte for byte. **Gold.unpacked** is a conventional single-hunk build that skips the overlay loader. The script never reads the archived executable.

For experiments, assemble an unpacked build directly. This bypasses the historical checksum checks.

```sh
vasmm68k_mot -m68000 -spaces -no-opt -nosym -kick1hunks -Fhunkexe -o Gold.test src/Gold.asm
```

## Inside the intro

Offsets refer to the expanded Chip RAM image before relocation.

| Offset | Contents |
| --- | --- |
| $0000 | Display setup, raster waits and shutdown |
| $015C | Multiplexed sprite for 96 moving stars |
| $01FE | Logo ripple using 96 Copper fine-scroll values |
| $033A | Blitter scroller with 88 four-pixel slices |
| $04F0 | Four-channel tracker replay and effects |
| $0C2E | Copper list with palette, scanline colours and negative modulos for the reflection |
| $1A9E | [Font](assets/font.bin), 320 × 48 pixels, one plane, 20 glyphs per row |
| $2222 | [Signed vertical offsets](assets/wave.bin) for the scroll |
| $22B0 | [Pink Panther’s 1,426-byte message](assets/scroll.txt), followed by the $FF terminator in source |
| $2BD4 | Four 352 × 290 planes containing [Wolf’s 256 × 91 logo](assets/logo.bin), 32 bytes per row in plane order |
| $F334 | [orpheus44.mod](assets/orpheus44.mod), 120,786 bytes, 20 patterns, four channels |

The loader starts at file offset $24. It reads the overlay at $2F4 in 5 KiB blocks, expands the program into Chip RAM, applies 113 longword relocations and jumps to the first instruction. The repacker searches for the longest previous non-overlapping match, favouring the nearest copy. Its search window starts anew at each 64 KiB boundary. This reproduces the compressed stream without storing a copy of it or a table of packing decisions.

## Verification

| SHA-256 target | Digest |
| --- | --- |
| Expanded image, 183,048 bytes | `2628976aa7e2c8d51c4d27a43c0822b89ec6b53516d42ad4683e2f41aa698560` |
| Disk executable and rebuild, 103,180 bytes | `ffdebf13790df2398e88499ba8546d123ca1b19961b265d84fbe5ccc3f7caebe` |

In separate PUAE runs using a PAL A500 and Kickstart 1.3, the disk executable and repacked build produced identical video and audio over 9,000 frames starting at emulator frame 1,000. The raw video was 360 × 287 BGRX at 50 Hz and audio was 44.1 kHz stereo PCM. The unpacked development build started 333 frames earlier in this test. Its video matched after alignment, with small differences in PCM samples. Use the packed executable for archival playback.
