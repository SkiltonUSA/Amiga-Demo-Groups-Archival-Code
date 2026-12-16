#!/bin/zsh
set -eu
cd "${0:A:h}"
rom="${TDW_ROM:-$HOME/Downloads/Kickstart v1.3 rev 34.5 (1987)(Commodore)(A500-A1000-A2000-CDTV).rom}"
[[ -r "$rom" ]] || { echo 'Set TDW_ROM to the location of your Kickstart 1.3 ROM.'; exit 1; }
open -n -a /Applications/FS-UAE.app --args "$PWD/TDW.fs-uae" --kickstart_file="$rom" --floppy_drive_0="$PWD/TDW-Documentation.adf"
