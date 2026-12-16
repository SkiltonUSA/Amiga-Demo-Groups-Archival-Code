"""Reassemble the 1990 Amiga intro without reading the archived executable."""
from hashlib import sha256
from pathlib import Path
import os
import struct
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
IMAGE = 'aff545fdfc797fcf7ecc193257081338d823542bd9e3f1363076bfa7b9bf3a91'
ORIGINAL = 'cf1c9fda5270d601cc0ccef72a9c765b3c59e94cc703ea0911709f0a71b3acb7'


def pack(image):
    """Replay the original compressor's run lengths and match distances."""
    bits = []

    def put(value, width):
        if not 0 <= value < 1 << width:
            raise ValueError('Invalid packing map')
        bits.append(f'{value:0{width}b}')

    end = len(image)
    recipe = (ROOT / 'src/packing-map.bin').read_bytes()
    for size, offset in struct.iter_unpack('>HH', recipe):
        start = end - size
        if size == 0 or start < 0:
            raise ValueError('Invalid run length')
        if not offset:
            if size <= 8:
                put(0, 2)
                put(size - 1, 3)
            else:
                put(7, 3)
                put(size - 9, 8)
            for byte in reversed(image[start:end]):
                put(byte, 8)
        else:
            if image[start:end] != image[start+offset:end+offset]:
                raise ValueError(f'Mismatched back-reference at {start:#x}')
            if size == 2:
                put(1, 2)
                put(offset, 8)
            elif size in (3, 4):
                put(size + 1, 3)
                put(offset, size + 6)
            else:
                put(6, 3)
                put(size - 1, 8)
                put(offset, 12)
        end = start
    if end:
        raise ValueError('Incomplete packing map')

    # Loader reads words backwards, least significant bit first. The marker
    # in the final partial word triggers the first refill into the carry bit.
    stream = ''.join(bits)
    partial = len(stream) % 32
    words = [int(stream[i:i+32][::-1], 2)
             for i in range(len(stream)-32, partial-1, -32)]
    words.append(int('1' + stream[:partial][::-1], 2))
    checksum = 0
    for word in words:
        checksum ^= word
    return struct.pack(f'>III{len(words)}I', len(words)*4, len(image), checksum, *words)


def assemble(tmp, source, output, digest):
    vasm = os.environ.get('VASM', 'vasmm68k_mot')
    subprocess.run([vasm, '-quiet', '-m68000', '-spaces', '-no-opt', '-Fbin',
                    f'-I{tmp}', '-o', tmp / output, ROOT / 'src' / source],
                   cwd=ROOT, check=True)
    data = (tmp / output).read_bytes()
    if sha256(data).hexdigest() != digest:
        raise ValueError(f'{source} failed SHA-256 verification')
    print(f'{output}  {len(data):,} bytes  {digest}')
    return data


def main():
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        image = assemble(tmp, 'Warhammer.asm', 'image.bin', IMAGE)
        (tmp / 'packed.bin').write_bytes(pack(image))
        exe = assemble(tmp, 'Loader.asm', 'tdw-m2', ORIGINAL)
    (ROOT / 'tdw-m2.rebuilt').write_bytes(exe)


if __name__ == '__main__':
    main()
