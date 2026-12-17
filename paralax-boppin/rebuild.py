"""Assemble and check the 1992 boot screen, then create an empty bootable OFS disk."""
from hashlib import sha256
from pathlib import Path
import os
import struct
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
DIGEST = '7b162c87b79fce7cb0a1e27e0acc30423e015214a1075e51e34d7f18c7c8203a'


def build_boot():
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / 'Boot.bin'
        subprocess.run([os.environ.get('VASM', 'vasmm68k_mot'), '-quiet', '-no-opt',
                        '-m68000', '-spaces', '-Fbin', '-o', out, 'Boot.asm'],
                       cwd=ROOT, check=True)
        boot = out.read_bytes()
    if sha256(boot).hexdigest() != DIGEST:
        raise ValueError('Rebuild differs from the recovered boot block')
    total = 0
    for word in struct.unpack('>256I', boot):
        total += word
        total = (total & 0xffffffff) + (total >> 32)
    if total != 0xffffffff:
        raise ValueError('Invalid Amiga boot checksum')
    return boot


def ofs_block(words, checksum):
    words[checksum] = -sum(words) & 0xffffffff
    return struct.pack('>128I', *words)


def menu_disk(area):
    # Supply a fresh, empty OFS volume so the bootloader can hand control to DOS.
    image = bytearray(1760 * 512)
    image[:len(area)] = area
    root = [0] * 128
    root[0], root[3], root[78], root[79], root[127] = 2, 72, 0xffffffff, 881, 1
    name = b'Ramjet 1992'
    root[108:116] = struct.unpack('>8I', struct.pack('32p', name))
    image[880*512:881*512] = ofs_block(root, 5)
    bitmap = [0] * 128
    for sector in range(2, 1760):
        if sector not in (880, 881):
            word, bit = divmod(sector - 2, 32)
            bitmap[1 + word] |= 1 << bit
    image[881*512:882*512] = ofs_block(bitmap, 0)
    return image


if __name__ == '__main__':
    track = build_boot()
    print('Boot area SHA-256', DIGEST)
    (ROOT / 'Boot.bin').write_bytes(track)
    (ROOT / 'Ramjet92.adf').write_bytes(menu_disk(track))
    print('Built Boot.bin and Ramjet92.adf')
