"""Recreate the TDW boot area and wrap it in a menu-only Amiga floppy image."""
from hashlib import sha256
from pathlib import Path
import os
import struct
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
DIGEST = '565b2f41fb9e1d154978509cb79ab9519db83dde4ba705268cdefacc697c4a46'


def assemble(folder, name):
    out = folder / name
    subprocess.run([os.environ.get('VASM', 'vasmm68k_mot'), '-quiet', '-no-opt',
                    '-m68000', '-spaces', '-Fbin', '-o', out, 'src/' + name + '.asm'],
                   cwd=ROOT, check=True)
    return out.read_bytes()


def build_track():
    with tempfile.TemporaryDirectory() as tmp:
        loader = assemble(Path(tmp), 'Boot')
        menu = assemble(Path(tmp), 'Menu')
    if len(loader) != 1024 or len(menu) != 0x4730:
        raise ValueError('Unexpected loader or menu length')
    total = 0
    for word in struct.unpack('>256I', loader):
        total += word
        total = (total & 0xffffffff) + (total >> 32)
    if total != 0xffffffff:
        raise ValueError('Invalid Amiga boot checksum')
    # The last sector contains a stray $D4 longword outside the loaded image.
    area = (loader + menu + struct.pack('>II', 0, 0xd4)).ljust(38 * 512, b'\0')
    if sha256(area).hexdigest() != DIGEST:
        raise ValueError('Rebuild differs from recovered disk sectors 0-37')
    return area


def ofs_block(words, checksum):
    words[checksum] = -sum(words) & 0xffffffff
    return struct.pack('>128I', *words)


def menu_disk(area):
    # Supply a fresh, empty OFS volume so the bootloader can hand control to DOS.
    # Keep sectors 2-37 out of the free list. Mount the disk write-protected.
    image = bytearray(1760 * 512)
    image[:len(area)] = area
    root = [0] * 128
    root[0], root[3], root[78], root[79], root[127] = 2, 72, 0xffffffff, 881, 1
    name = b'TDW Documentation'
    root[108:116] = struct.unpack('>8I', struct.pack('32p', name))
    image[880*512:881*512] = ofs_block(root, 5)
    bitmap = [0] * 128
    for sector in range(38, 1760):
        if sector not in (880, 881):
            word, bit = divmod(sector - 2, 32)
            bitmap[1 + word] |= 1 << bit
    image[881*512:882*512] = ofs_block(bitmap, 0)
    return image


if __name__ == '__main__':
    track = build_track()
    print('Boot area SHA-256', DIGEST)
    (ROOT / 'TDW-Boot.bin').write_bytes(track)
    (ROOT / 'TDW-Documentation.adf').write_bytes(menu_disk(track))
    print('Built TDW-Boot.bin and TDW-Documentation.adf')
