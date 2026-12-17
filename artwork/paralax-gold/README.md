# PARALAX Gold · Wolf of Paralax

[Watch the original intro](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/#paralax-gold) · [Download the MP4](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/paralax-gold.mp4)

![Wolf’s original gold PARALAX logo, signed and captioned “16 Colours intro picture”](PARALAX_16.png)

| Amiga file | Dimensions | Provenance |
| --- | --- | --- |
| [PARALAX_16](PARALAX_16) | 368 × 298 | Original 16-colour IFF ILBM artwork. The Portfolio disk contains a byte-identical copy named `PARALAX_16.Wolf`. |
| [PARALAX_16.data](PARALAX_16.data) | 272 × 113 | Original uncompressed ILBM. Its pixels match the rectangle starting at (22, 53) on the full canvas, including the caption. |
| [intro1-logo.iff](intro1-logo.iff) | 256 × 91 | A lossless export of the four logo bitplanes from the running intro, with Wolf’s small signature and without the caption. The IFF container was created during recovery. |

The two original files come from the PARALAX GFX Demo Disk. Both survived intact. The reconstructed file `PARALAX_16.data.1` was not used.

## How the logo was verified

The recording comes from the disk's `intro1` executable in PAL Amiga 500 emulation. It also runs with the standalone pictures removed. Two independent runs yielded the same logo data. For each scanline we extracted 32 bytes per plane from Chip RAM, with a 44-byte row stride and 12,760 bytes between planes. The export retains the original artwork palette. All 15 used colour registers match.

The top 91 rows of the smaller disk image align with the export after a three-pixel shift to the right. The colour indices differ at just 15 positions. This is why the archive preserves both the original artwork and the embedded version.

The scroll credits Roger Ramjet of Wildside for code, Orpheus of D-Mob for music and Pink Panther for the text. We have the native bitmap sources. The original assembly listing is still missing. The [2026 disassembly and build tools](../../paralax-gold/) reproduce the executable byte for byte. The related Mystix listing and the 2026 silver-logo restoration are separate archive items.

Recorded executable SHA-256 · `ffdebf13790df2398e88499ba8546d123ca1b19961b265d84fbe5ccc3f7caebe`
