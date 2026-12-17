# The Dream Warriors · DevPac2 early intros

The two recovered source headers credit **Robert Nagajek** and date the code to **February 1990**. The scrolls credit **Roger Ramjet**. These silent Amiga intros use Copper colours and a sine-wave text scroller.

| Intro | 68000 assembly | Provenance |
| --- | --- | --- |
| Test message | [TdwIntro.asm](Intro/TdwIntro.asm) | Original DevPac2 listing, unchanged. |
| Another New Import | [TdwIntro2.asm](Intro/TdwIntro2.asm) | Original prerelease listing, including the group roster as it appeared on disk. |
| Into the Wolf’s Lair | [BU-reconstructed.asm](Intro/BU-reconstructed.asm) | Reconstructed in 2026 for the Burket Utilities Compilation. |

No separate BU listing was found. The reconstruction uses the test listing with the 214-byte message extracted from BU. It preserves the spaces and pause markers. The replacement ends immediately before the original 255 terminator.

Both original include files are preserved in [Includes](Includes/). The listings refer to `DevPac2:Data/IntroFont`. An [identical copy of the font](../tdw/src/data/IntroFont) is already in the archive.

The [repository checksums](../SHA256SUMS) cover all five ASM files. This collection contains source and notes only.
