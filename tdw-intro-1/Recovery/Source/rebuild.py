"""Assemble the surviving TDW1 code and restore its two-hunk file layout."""
import argparse
import hashlib
import os
from pathlib import Path
import struct
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
ORIGINAL = "e7cc1cf484df1f2dddd2f7854607c072d45f384cf13d18d8612ae6e83233d65f"

def rebuild():
    with tempfile.TemporaryDirectory() as temp:
        path = Path(temp) / "vasm-output"
        subprocess.run([os.environ.get("VASM", "vasmm68k_mot"), "-quiet", "-Fhunkexe",
                        "-kick1hunks", "-nosym", "-m68000", "-no-opt", "-nocase",
                        "-o", str(path), "TDW1-vasm.asm"], cwd=ROOT, check=True)
        raw = path.read_bytes()
    words = struct.unpack(f">{len(raw)//4}I", raw)
    if words[:8] != (0x3f3,0,1,0,0,0x69c7,0x3e9,0x69c7):
        raise ValueError("Unexpected assembler HUNK header")
    end = 8 + words[7]
    if words[end:end+3] != (0x3ec,196,0) or words[end+199:] != (0,0x3f2):
        raise ValueError("Unexpected relocation or terminator layout")
    # Original toolchain wrote relocations in ascending order and reserved a
    # second hunk containing one longword of uninitialised storage.
    result = [0x3f3,0,2,0,1,words[5],1,*words[6:end+3],
              *sorted(words[end+3:end+199]),0,0x3f2,0x3eb,1,0x3f2]
    data = struct.pack(f">{len(result)}I", *result)
    digest = hashlib.sha256(data).hexdigest()
    if digest != ORIGINAL:
        raise ValueError(f"Mismatch against the recovered executable: {digest}")
    return data


def build_disk(playback, dest):
    # Use an empty OFS image. No files from the donor filesystem are copied.
    with tempfile.TemporaryDirectory() as temp:
        path = Path(temp)
        image = path / 'disk.adf'
        startup = path / 'startup-sequence'
        startup.write_bytes(b'SYS:TDWINTRO1\n')
        command = [os.environ.get('XDFTOOL', 'xdftool'), str(image)]
        subprocess.run(command + [
            'format', 'TDWIntro1', 'ofs', '+', 'boot', 'install', 'boot1x',
            '+', 'makedir', 'S', '+', 'write', str(startup), 'S/startup-sequence',
            '+', 'write', str(playback), 'TDWINTRO1'], check=True)
        check = path / 'readback'
        subprocess.run(command + ['read', 'TDWINTRO1', str(check)], check=True)
        if check.read_bytes() != playback.read_bytes():
            raise ValueError('Disk executable differs from the Chip RAM build')
        dest.write_bytes(image.read_bytes())


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--adf', action='store_true', help='Also build a bootable disk with xdftool')
    args = parser.parse_args()
    programs = ROOT.parent / 'Programs'
    programs.mkdir(exist_ok=True)
    data = rebuild()
    # HUNK_HEADER offset 20 is the allocation size of the first segment.
    # Its graphics, samples and sprite data must be visible to Amiga DMA.
    chip = bytearray(data)
    chip[20] |= 0x40
    for name, payload in [('TDWINTRO1', data), ('TDWINTRO1-Chip', chip)]:
        target = programs / name
        target.write_bytes(payload)
        print(name, len(payload), hashlib.sha256(payload).hexdigest())
    if args.adf:
        build_disk(programs / 'TDWINTRO1-Chip', ROOT.parent / 'TDW-Intro-1.adf')
