# The Dream Warriors · Demo 1990

[Watch three minutes of the original demo](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/#warhammer) · [Download the executable, assembly and assets](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/TDW-Warhammer-1990.zip)

The scrolling message credits **Warhammer** for putting the demo together and rearranging it, and thanks **TST** for the code. Four yellow sprites spell 1990 above a waving TDW logo and a large blue scroll. The recording captures the recovered **tdw-m2** executable in PAL Amiga 500 emulation. It starts just before the music, with no added soundtrack or repeated footage.

## Play

Extract the ZIP and mount the TDW-Warhammer-1990 folder as a read-only bootable drive in UAE. Use your own Kickstart 1.3 ROM, a PAL 68000 A500 with OCS, 1 MiB Chip RAM and 512 KiB slow RAM. The startup sequence runs the original executable. On a Mac with FS-UAE installed, the included command also accepts a ROM path in the TDW_ROM environment variable.

Use a dedicated emulator session. The 1990 program writes to fixed memory addresses and takes over the display. The left mouse button requests exit. No ROM, disk image or unrelated disk utility is included.

## What survived

The intact [tdw-m2](tdw-m2) file came from Older files / Complete chains on the recovered Dream Warriors disk. Its original development listing was not found. The surviving NEW WARES source fragments belong to another intro.

[Warhammer.asm](src/Warhammer.asm) and [Loader.asm](src/Loader.asm) are reconstructed 68000 disassemblies from December 2026. Labels, comments and filenames are editorial. The original loader expands a 255,232-byte image at $34000 and jumps to $58000. Its compressed stream passes the loader's XOR check.

| Address | Recovered content |
| --- | --- |
| $34000 | Three font bitplanes, each 480 × 256, with 40 glyph slots |
| $44ec0 | Two TDW logo planes with a 20-byte stride |
| $58000 | Display, blitter scroll, wave animation, tracker replay and sprite routines |
| $5835a | [Original message](assets/scroll.txt) including its spaces and spelling |
| $5935e | Four 72-byte year sprites |
| $5947e, $5a2ae | Sprite and strip wave tables |
| $5957e, $5a3ae | Copper list and raster colours |
| $5c000 | [Four-channel tracker data](assets/warhammer.mod), a 600-byte header, 11 patterns and 79,424 bytes of samples |

The music uses an early 15-instrument layout with 12 non-empty samples. The extracted file keeps the original header bytes. Modern players expecting a 31-instrument signature may reject it. Use the intro to hear the original replay routine. The two residue files preserve nonzero bytes in the screen buffer regions for an exact rebuild.

## Reproduce the executable

Use Python 3 and the Motorola syntax version of vasm (tested with 2.0f). Run from this folder with vasmm68k_mot on PATH, or set VASM to its absolute path.

```sh
python3 rebuild.py
cmp tdw-m2.rebuilt tdw-m2
```

The script assembles the image from source and assets, repacks it, then assembles the Amiga HUNK wrapper and loader. It does not read the archived executable. The packing map preserves only the original compressor’s decisions, as big-endian unsigned 16-bit (length, distance) pairs in reverse decode order. A zero distance requests literal bytes from the newly assembled image. The map and hash checks are specific to this recovery. Modified code would need a new compression pass.

| SHA-256 target | Digest |
| --- | --- |
| Unpacked image | `aff545fdfc797fcf7ecc193257081338d823542bd9e3f1363076bfa7b9bf3a91` |
| Original and rebuilt executable | `cf1c9fda5270d601cc0ccef72a9c765b3c59e94cc703ea0911709f0a71b3acb7` |
