# The Dream Warriors · Documentation Disk 1

This is the animated menu from the first 38 sectors of the recovered Dream Warriors floppy. It retains the original on-screen spelling “DOCUMENTION DISK 1”. The boot block identifies Dark Helmet of TDW as the loader author. The surviving menu does not name its own programmer.

The two Motorola 68000 files are 2026 disassemblies. Labels, comments, filenames and the build script are editorial. The original handwritten listing has not been found. The assembled code and data reproduce all 19,456 bytes of the recovered boot area, including the unused end of the final sector.

## Boot the menu

Mount TDW-Documentation.adf read-only in DF0 of a PAL Amiga 500 emulator with a 68000, OCS, 512 KiB Chip RAM, 512 KiB slow RAM and your own Kickstart 1.3 ROM. Boot from the floppy. On macOS the optional FS-UAE launcher accepts a ROM path in the TDW_ROM environment variable.

Move the mouse vertically or use the cursor keys. Moving up brings later titles into the selection bar. Let the highlight settle. Left mouse or Space selects a row. Right mouse or Return sets the alternate flag. Reset the emulator to browse again after the fade.

The disk image is a standalone menu with a new empty OFS filesystem. The original game documents and a matching program to open them were not recovered with this menu. The surviving floppy contained unrelated utilities, which are excluded. The 27 game titles are menu labels. The intro has no music.

## Rebuild from source

Use Python 3 and Motorola-syntax vasm (tested with 2.0f). Put vasmm68k_mot on PATH or set VASM to its absolute path. Run from this folder.

```sh
python3 rebuild.py
```

This writes TDW-Boot.bin and TDW-Documentation.adf. Neither output is read during assembly. The build checks the original boot checksum and the SHA-256 of all 38 sectors before writing. Preserve LF line endings and all spaces in assets/menu.txt. The archived build checks for an exact reproduction.

| File | Contents |
| --- | --- |
| src/Boot.asm | 1,024-byte loader, segment tables, original loader message and DOS handoff |
| src/Menu.asm | Display, input, Copper list, interrupt chains, projecting 81 stars, text, selection, fade and title |
| assets/logo.bin | TDW artwork, 208 × 62, three planes, 26 bytes per row |
| assets/font.bin | 60 glyphs starting at ASCII space, 16 × 16, three planes per glyph |
| assets/menu.txt | 31 visible rows, including four header rows, plus the original trailing blank lines |
| assets/fade.bin | 16 × 16 colour component lookup table |
| assets/wave.bin | 64 bytes of fine-scroll offsets |

The loader copies $4730 bytes from disk offset $400 to Chip RAM at $38000 and calls $38008. The menu returns the zero-based selection in the longword at $380, with bit 31 indicating the alternate button. The code and artwork end at disk offset $4B30 (exclusive). The final 208 bytes of sector 37 are preserved as disk padding by rebuild.py.

## Verification

The original disk and the rebuilt menu each ran in PUAE for 9,000 captured PAL frames with the same mouse movements. Both displayed the titles from Cabal through Zombie and scrolled back to the top. The star positions vary with raster timing. A separate test checked that choosing Cabal returned 4 at $380. With emulator drive sound muted, all captured audio samples were zero.

Original ADF SHA-256 (for identification only)
`67b03a79ab6eb01aef3f1c65ff677af0805218631efc134f252906857fafe3b3`

Original and rebuilt boot area SHA-256
`565b2f41fb9e1d154978509cb79ab9519db83dde4ba705268cdefacc697c4a46`

Menu-only ADF SHA-256
`a34af1797c4319fc6f8d063736a23acc982d08655e182a2f2c71d328a05b3300`
