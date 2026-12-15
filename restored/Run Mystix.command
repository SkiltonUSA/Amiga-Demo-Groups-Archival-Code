#!/bin/zsh
set -eu
cd "${0:A:h}"
rom="${MYSTIX_ROM:-$HOME/Downloads/Kickstart v1.3 rev 34.5 (1987)(Commodore)(A500-A1000-A2000-CDTV).rom}"
[[ -r "$rom" ]] || { echo "Set MYSTIX_ROM to your Kickstart 1.3 ROM path."; exit 1; }
scratch="$PWD/../tmp/mystix-uae"
mkdir -p "$scratch"/{logs,states,captures}
exec /Applications/FS-UAE.app/Contents/MacOS/fs-uae "$PWD/Mystix.fs-uae" \
    --kickstart_file="$rom" --hard_drive_0="$PWD" \
    --logs_dir="$scratch/logs" --save_states_dir="$scratch/states" \
    --screenshots_output_dir="$scratch/captures"
