"""Build PARALAX Gold from recovered 68000 source and assets using vasm."""
from hashlib import sha256
from pathlib import Path
import os
import struct
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
IMAGE_SHA = '2628976aa7e2c8d51c4d27a43c0822b89ec6b53516d42ad4683e2f41aa698560'
EXE_SHA = 'ffdebf13790df2398e88499ba8546d123ca1b19961b265d84fbe5ccc3f7caebe'


def assemble(tmp, source, output, *flags):
    dest = tmp / output
    subprocess.run([os.environ.get('VASM', 'vasmm68k_mot'),
                    '-quiet', '-m68000', '-spaces', '-no-opt', *flags,
                    '-I' + str(tmp), '-o', dest, 'src/' + source],
                   cwd=ROOT, check=True)
    return dest.read_bytes()


def checked(name, data, expected):
    digest = sha256(data).hexdigest()
    if digest != expected:
        raise ValueError(f'{name} differs from the recovered version: {digest}')
    print(f'{name}  {len(data):,} bytes  {digest}')


def split_hunk(program):
    """Convert the one Chip RAM code hunk to the overlay loader's layout."""
    words = 183048 // 4
    header = struct.pack('>8I', 0x3f3, 0, 1, 0, 0, 0x40000000 | words, 0x3e9, words)
    if not program.startswith(header):
        raise ValueError('Expected a single 183048-byte Chip RAM code hunk')
    end = len(header) + words * 4
    image = program[len(header):end]
    checked('Chip RAM image', image, IMAGE_SHA)
    kind, count, target = struct.unpack_from('>3I', program, end)
    if (kind, count, target) != (0x3ec, 113, 0):
        raise ValueError('Expected 113 HUNK_RELOC32 entries targeting hunk zero')
    offsets = struct.unpack_from(f'>{count}I', program, end + 12)
    if program[end + 12 + 4 * count:] != struct.pack('>II', 0, 0x3f2):
        raise ValueError('Unexpected data after relocations')
    # vasm can emit destination before source for a two-address MOVE.
    return image, struct.pack(f'>{count + 3}I', count, target, *sorted(offsets), 0)


def longest_match(data, pos):
    """Reproduce the packer's non-overlapping search, nearest match first."""
    # The search window resets when the low 16 bits of the position wrap.
    base = pos & ~0xffff
    best = (0, 0)
    for length in range(2, min(258, len(data) - pos) + 1):
        window = 257 if length == 2 else 4098
        start = data.rfind(data[pos:pos + length], max(base, pos - window), pos)
        if start >= 0:
            best = length, pos - start
        elif length > 2:
            break
    return best


def pack(data):
    """Encode literal runs and backward references in loader bit order."""
    bits = []

    def literals(run):
        if run:
            size = len(run)
            bits.append(f'00{size-1:03b}' if size <= 8 else f'111{size-9:08b}')
            bits.extend(f'{byte:08b}' for byte in run)

    pos = first = 0
    while pos < len(data):
        length, distance = longest_match(data, pos)
        if not length:
            pos += 1
            if pos - first == 264:
                literals(data[first:pos])
                first = pos
            continue
        literals(data[first:pos])
        if length == 2:
            bits.append(f'01{distance-2:08b}')
        elif length == 3 and distance <= 514:
            bits.append(f'100{distance-3:09b}')
        elif length == 4 and distance <= 1027:
            bits.append(f'101{distance-4:010b}')
        else:
            bits.append(f'110{length-3:08b}{distance-3:012b}')
        pos += length
        first = pos
    literals(data[first:])
    stream = ''.join(bits)
    stream += '0' * (-len(stream) % 32)
    return int(stream, 2).to_bytes(len(stream) // 8, 'big')


def main():
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        program = assemble(tmp, 'Gold.asm', 'Gold', '-Fhunkexe', '-kick1hunks', '-nosym')
        image, relocations = split_hunk(program)
        (tmp / 'stream.bin').write_bytes(pack(image))
        (tmp / 'relocations.bin').write_bytes(relocations)
        exe = assemble(tmp, 'Loader.asm', 'intro1', '-Fbin')
        checked('intro1.rebuilt', exe, EXE_SHA)
    (ROOT / 'intro1.rebuilt').write_bytes(exe)
    (ROOT / 'Gold.unpacked').write_bytes(program)


if __name__ == '__main__':
    main()
