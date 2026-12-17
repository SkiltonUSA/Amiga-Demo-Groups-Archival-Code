# PARALAX · Boppin boot screen · 1992

The original floppy carries the text “Coding by Roger Ramjet 1992” and the signature “R.Ramjet”. This archive preserves only the 1,024-byte boot screen. The game and Kickstart ROM are excluded.

[![Recovered boot screen running on PUAE](PARALAX-Boppin.png)](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/#paralax-boppin)

[Watch the one-minute recording](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/#paralax-boppin) · [Download the MP4](https://skiltonusa.github.io/Amiga-Demo-Groups-Archival-Code/paralax-boppin.mp4)

## View it

Insert Ramjet92.adf read-only in DF0 on an emulated PAL Amiga 500 with your own Kickstart 1.3 ROM. Reset to boot. The screen waits for the left mouse button. This disk has an empty OFS volume, so there is no game to launch after leaving the screen.

## Source and build

Boot.asm is a reconstructed 68000 disassembly. Labels and comments are modern. No handwritten source for this screen was located. The code draws the PARALAX logo from compact vector paths. It reuses the P outline to draw the R and stores only one copy of the A.

Run `python3 rebuild.py` here with Motorola syntax vasm on PATH as `vasmm68k_mot` or set VASM to its path. The script assembles Boot.asm without input binaries, verifies the original SHA-256 and Amiga checksum, then writes Boot.bin and Ramjet92.adf.

## Verification

- Source reference — Boppin / Capture.adf, offsets $000–$3FF. Boot code starts at $00C. The recovered credit begins at $37F.
- Boot block SHA-256 — `7b162c87b79fce7cb0a1e27e0acc30423e015214a1075e51e34d7f18c7c8203a`. All 1,024 assembled bytes match the original.
- Static check — Ghidra and Capstone, Motorola 68000. REA procedure inventory `ev_5479cebea673002410f26c8c5610aafd9c7d95c45c6c4678577418faa5bf3872` covers the raw payload mapped at $00C. The procedure names in the source were assigned during reconstruction.
- Emulator check — the rebuilt boot screen displayed in PUAE in PAL Amiga 500 mode. The screenshot shows the original lettering. The recording shows the left click at 0:56.6 and the return to AmigaDOS on the empty disk. The boot screen is silent.
