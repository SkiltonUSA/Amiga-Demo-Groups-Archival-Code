# The Dream Warriors · Space Harrier II intro

[Watch the silent PAL recording](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/#space-harrier) · [Original Devpac source](original/TdwIntro.asm) · [Buildable 68000 source](src/TdwIntro.asm)

This is the standalone Amiga intro that announces **Space Harrier II**. The game is outside this archive. The intro displays the Dream Warriors title, a purple PRESENTS bitmap, stars and a reflected sine scroller. It has no music.

The source header credits **Robert Nagajek** in February 1990. The scroll spells the handle **ROJER RAMJET** and gives the completion date as **3 March 1990**. Both spellings and the text are preserved as found.

## Play

Boot `TDW-Space-Harrier-II.adf` in DF0 of a PAL Amiga 500 emulator with a 68000, OCS, 1 MiB Chip RAM, 512 KiB slow RAM and your own Kickstart 1.3 ROM. Left-click to return to AmigaDOS. The newly built OFS floppy contains only the intro and a startup sequence.

Alternatively run `TDW` from AmigaDOS. On macOS the FS-UAE launcher boots this folder read-only. Set `TDW_ROM` to your local Kickstart file if needed. No ROM, system tools or commercial game files are included.

## Rebuild and verify

Install Python 3 and Motorola-syntax vasm (tested with 2.0f). Put `vasmm68k_mot` on PATH or set `VASM` to its absolute path. From this directory run

```sh
python3 rebuild.py
```

To generate the optional ADF as well, install amitools for `xdftool` and run `python3 rebuild.py --adf`. This also reads the program back from the new disk and verifies it. OFS timestamps may differ. Run `shasum -a 256 -c SHA256SUMS` before rebuilding to verify the distributed files.

## Recovery notes

The **DevPac2 · TDW Intro Music** disk held an intact `intro/TdwIntro.asm`, its two include files, the logo, both fonts and the silent executable `tdw`. The separately supplied executable is identical. All seven disk files were verified against the recovery manifest. The distinct, truncated `intro/TDWII` and the music-enabled listing were not needed.

The original listing is unchanged. The vasm version resolves paths locally, aligns the second font, spells out immediate instructions and renames the label `Text` to `ScrollText` to avoid a directive conflict. The rebuild script restores the GenAm relocation order and Chip RAM flags. It assembles solely from source and assets, then checks the finished program against the historical SHA-256 before writing it.

**Verified executable** · 17,456 bytes · `3811caf1a1d90be4bbe5dcb6db1b7aa5ff6d979317620051788891ab1628cd10`

The 2026 recovery was tested in UAE. The three-minute recording shows the original executable on a PAL Amiga 500 configuration at 50 frames per second.
