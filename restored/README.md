# PARALAX 1990 Intro

This directory preserves and rebuilds the February 1990 Amiga intro source
supplied as `Mystix1.asm`. This edition replaces both lines of placeholder
text with the supplied PARALAX artwork featuring stars and planets.
The intro plays the complete supplied four-channel Funky Cold Medina MOD
as soon as the animation starts. Left click stops both and returns to AmigaDOS.

## Run

After building, run the following in this directory on macOS with FS-UAE
installed in Applications. Supply your own Kickstart 1.3 ROM. No Workbench
disk is needed.

```sh
MYSTIX_ROM="/path/to/kick13.rom" "./Run Mystix.command"
```

On another PAL UAE setup, run `Mystix1` from the CLI or mount the extracted
`restored` folder as a bootable hard drive. Use its own folder, since
it contains an S/startup-sequence.
Type `Mystix1` at the prompt to replay.

Verified in FS-UAE 3.1.66 on an emulated PAL A500 with Kickstart 34.5,
1 MiB Chip RAM and 512 KiB slow RAM. The animated starfield, sine scroller,
blue reflection and silver logo are visible together. The centred 320 × 68
bitmap uses separate palette entries for transparent space and the black
sky inside the lettering. The main wave passes in front, and its blue
reflection shows through the gaps between letters and below them.

The scroller uses bitplane 1. The Copper enables four more planes for the
logo and switches the palette halfway down the sign to put the reflection
behind the artwork. The reflection reads the same completed frame
in reverse row order at full height. The old horizontal raster wobble is
disabled because it would also distort the logo.

## MYSTIX Gold

Run `make mystix` in this directory to build and test `MystixGold` with
the same tools as the PARALAX version. Run `MystixGold` from AmigaDOS or
boot the separate MYSTIX.lha download in a PAL Amiga 500 emulator.
The standard `make check` target still builds the silver PARALAX version.

The new edition takes just the upper 244 × 67 MYSTIX sign from
[`Mystix.pic1`](../artwork/Mystix.pic1), a 320 × 256 Amiga ILBM.
The lower Punishers sign stays in the artwork. The converter unpacks
ByteRun1, maps the sign to 15 gold shades plus transparency, and adds a
vertically flipped copy with a fade to black. The Copper changes the
palette in the three blank lines below the sign. A 64-frame cycle shifts
the reflected rows by one pixel either side of centre. The sign stays
still while the red wave passes in front and the blue wave behind it.

The MYSTIX edition has a separate mixed-case font and message. Its
four-channel soundtrack is unchanged. The scroll reads

> Imported by Mystix, graphics by Tarquinn, code by Rojet Ramject and WarHammer.... greeting to all.  This is a place holder Text

[Download the MYSTIX source and assets](../docs/MYSTIX-Gold-Source.zip).

[Watch both captures](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/#mystix).

## Soundtrack

`medina.mod` is a byte-for-byte copy of the supplied `funky cold medina.mod`.
The executable embeds it in Chip RAM. The replacement player in `medina.i`
reads all six samples and follows the 31 song positions independently of the
text loop. At 50 PAL ticks per second, a pass takes about 119 seconds.
The module's restart byte is outside the order list, so playback returns to
the beginning. The final quiet pattern is part of the supplied arrangement.

This player handles the commands used here, including pitch slides, volume
changes and speed 3. It assumes these six one-shot instruments and 18 patterns.
Run `make check` to verify the embedded module and replay assumptions.

## What was recovered

- The [original source](../original/Mystix1.asm) is preserved byte for byte.
- Absolute floppy include paths were replaced by a small compatibility include.
- Where test sequences included a malformed `8.9` or extra values, the
  alternative tables in the comments supplied the missing positions and
  speeds for a total of 96 stars. This choice is a reconstruction.
- Five dotted end labels were translated to modern vasm syntax.
- The data section is explicitly realigned after the 17-byte library name.
  Without this, the 68000 raises an address error on the first longword store.
- Removed stray padding after the sine table that left PauseValue at an odd
  address and stalled the intro just after the first frame.
- Skipped a blit whose logo and source and destination pointers were commented
  out. Reserved the scroll buffer's leading word and restored the previous
  display, registers and graphics library ownership on exit.
- The scrolling message uses replacement bitmap letters scaled
  to 16 × 16. The replacement covers the characters used here.
  The original NoiseTracker routines and alanta.mod remain missing.

The seven missing referenced files are:

- `df0:includes/Registers.asm`
- `df0:includes/AmigaLib.asm`
- `df0:includes/NoiseTrackerCode.asm`
- `df0:includes/NoiseTrackerData.asm`
- `df0:Data/IntroFont`
- `df0:Data/OmegaFont`
- `df1:alanta.mod`

## Runtime cautions

- Use PAL. The frame swap waits for raster 284, beyond an NTSC frame.
- The program takes direct ownership of the classic Amiga custom chips and
  disables task switching while it runs. Test it in a PAL OCS/ECS emulator
  before trying it on modern or valuable hardware.
- Robert Nagajek, aka Roger Ramjet, wrote the original assembly.
  This edition uses PARALAX in both titles and the import
  line. The PARALAX scroll reads `INTRO CODED BY ROGER RAMJET 90.   GRAPHICS BY TARQUIN`.

## Build

With Node.js, vasmm68k_mot and vlink on PATH, run from this directory

```sh
make check
```

Override VASM and VLINK on the make command line for custom tool paths.
Node.js regenerates the supplied recovery-fonts.bin from fonts.cjs.
Use vasm `-Fhunk` to retain the Chip RAM flags for both data and BSS.
The previous VOBJ build let AmigaDOS load the Copper list into slow RAM,
giving a black screen. vlink `-kick1` produces a 68000 executable with
Kickstart 1.x-compatible relocations.

The archive includes the Amiga-ready `paralax.bin`. To regenerate it from
the [2172 × 724 logo](../artwork/paralax-space.png), install ImageMagick and Node.js, then run

```sh
make logo
make check
```

The executable embeds the logo, palette, font and music. No external
graphics or sound files are needed at runtime.

