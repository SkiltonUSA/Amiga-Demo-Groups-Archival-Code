# The Dream Warriors · Intro 1

[Watch the Western Australia scroll in UAE (0:30)](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/#tdw-intro-1)

![The green Dream Warriors logo above the Western Australia scroller](../docs/tdw-intro-1.png)

The **TDW Sources 3** disk yielded a working executable and 21,124 of the original 21,612 bytes of assembly. The first 488 bytes are missing. The fragment begins partway through Megatron’s instructions. The logo, font, song patterns and samples came from the executable.

| Edition | Scroll | Download |
| --- | --- | --- |
| [Recovery](Recovery/README.txt) | The surviving listing and executable both repeat “BLAH” with speed changes. | [Source, programs and ADF](../docs/TDW-Intro-1-Recovery.zip) |
| [Western Australia](Western-Australia/README.txt) | The 2026 edit reads “THE DREAM WARRIORS WESTERN AUSTRALIA PRESENTS....” at two pixels per frame. | [Source, program and ADF](../docs/TDW-Intro-1-Western-Australia.zip) |

## Playback

Extract one ZIP. Boot its ADF in DF0 on a PAL Amiga 500 with Kickstart 1.3, 512 KiB Chip RAM and 512 KiB slow RAM. Left-click to exit. Both editions include an FS-UAE configuration. Supply your own ROM.

## What changed

The [surviving listing](Recovery/Source/TDW1.partial.S) is preserved verbatim. The [vasm adaptation](Recovery/Source/TDW1-vasm.asm) rebuilds the 109,168-byte disk executable exactly. Its SHA-256 is `e7cc1cf484df1f2dddd2f7854607c072d45f384cf13d18d8612ae6e83233d65f`.

The archival program plays on a 512 KiB Amiga. With expansion RAM, graphics and samples could load outside the memory accessible to the custom chips. Both bootable disks set the Chip RAM flag at file offset `$14`. The [Western Australia edit](Western-Australia/Source/TDW1-vasm.asm) also replaces the message and starts the scroller on a blank glyph. The assets are identical.

## Rebuild

In either edition directory, run `python3 Source/rebuild.py --adf` with `vasmm68k_mot` and `xdftool` on your path. Omit `--adf` to rebuild just the programs. The disk filesystem timestamps may change on rebuild. Verify the downloaded files before rebuilding with `shasum -a 256 -c SHA256SUMS`.
