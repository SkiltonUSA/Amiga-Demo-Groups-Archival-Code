"""Reproduce the Burket Utils III intro from 68000 assembly."""
import argparse
import hashlib
import os
from pathlib import Path
import struct
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
EXPECTED = '73fe8f68e2490513605e84eecd01b61168fbe07212fabd095c38b0c48076d948'


def genam_hunks(binary):
    """Restore GenAm's relocation order and memory flags after vasm assembly."""
    words = list(struct.unpack(f'>{len(binary)//4}I', binary))
    if words[:5] != [1011, 0, 3, 0, 2] or words[8] != 1001:
        raise ValueError('Unexpected HUNK_HEADER or code segment')
    i = 10 + words[9]
    if words[i] != 1004:
        raise ValueError('Expected HUNK_RELOC32 after code')
    i += 1
    while words[i]:
        n = words[i]
        words[i+2:i+2+n] = sorted(words[i+2:i+2+n])
        i += 2 + n
    # GenAm also records the allocation flags directly in DATA and BSS.
    if words[i+1:i+3] != [1010, 1002]:
        raise ValueError('Missing data segment')
    words[i+2] |= words[6] & 0xc0000000
    i += 4 + words[i+3]
    if words[i:i+2] != [1010, 1003] or words[i+3:] != [1010]:
        raise ValueError('Unexpected BSS layout')
    words[i+1] |= words[7] & 0xc0000000
    return struct.pack(f'>{len(words)}I', *words)


def build_disk(tmp, program):
    image = tmp / 'Burket-Utils-III.adf'
    command = [os.environ.get('XDFTOOL', 'xdftool'), str(image)]
    subprocess.run(command + [
        'format', 'BurketUtilsIII', 'ofs', '+', 'boot', 'install', 'boot1x',
        '+', 'makedir', 'S', '+', 'write', str(ROOT / 'S/startup-sequence'),
        'S/startup-sequence', '+', 'write', str(program), 'HERR'], check=True)
    check = tmp / 'readback'
    subprocess.run(command + ['read', 'HERR', str(check)], check=True)
    if check.read_bytes() != program.read_bytes():
        raise ValueError('ADF readback mismatch')
    (ROOT / image.name).write_bytes(image.read_bytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--adf', action='store_true', help='Also build a bootable disk using xdftool')
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as temp:
        tmp = Path(temp)
        obj = tmp / 'tdw.hunk'
        subprocess.run([os.environ.get('VASM', 'vasmm68k_mot'), '-m68000',
                        '-devpac', '-kick1hunks', '-Fhunkexe', '-o', str(obj),
                        'Burket.asm'], cwd=ROOT / 'src', check=True)
        data = genam_hunks(obj.read_bytes())
        digest = hashlib.sha256(data).hexdigest()
        if digest != EXPECTED:
            raise ValueError(f'Original HERR checksum mismatch: {digest}')
        program = ROOT / 'HERR'
        program.write_bytes(data)
        print('HERR', len(data), 'bytes, SHA-256', digest)
        if args.adf:
            build_disk(tmp, program)


if __name__ == '__main__':
    main()
