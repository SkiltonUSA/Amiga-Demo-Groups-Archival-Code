"""Recreate the W.A. IMPORT intro from the supplied HiSoft listing with VASM.
Run python3 rebuild.py /path/to/vasmm68k_mot in a writable copy of the kit.
"""
from pathlib import Path
import hashlib
import re
import subprocess
import sys

root = Path(__file__).resolve().parent
listing = (root/'TdwIntroMusic.LST').read_bytes()
if hashlib.sha256(listing).hexdigest() != 'b31aa3c8ca51d499545d41d923b28e9d43bba329d78e0060061a66efe1a93d12':
    raise ValueError('Expected the recovered GenAm listing')
main = 'TdwIntroMusic.asm'
lengths = {'includes/Registers.asm':197, 'includes/AmigaLib.asm':14,
           'includes/NoiseTrackerCode.asm':435, 'includes/NoiseTrackerData.asm':34}
src = {main:[]}
records = []
inc = None
for line in listing.decode('ascii').splitlines():
    if not re.match(r'^ *[0-9]+ ',line):
        continue
    n, text = int(line[:5]), line[39:].rstrip()
    if n == 0:
        inc = text.split('df0:')[1].rstrip('"')
        if inc not in lengths:
            raise ValueError(inc)
        src[inc] = []
        src[main].append(text)
    else:
        if inc and len(src[inc]) == lengths[inc]:
            inc = None
        rows = src[inc or main]
        if n != len(rows)+1:
            raise ValueError('Skipped source row: '+line)
        rows.append(text)
    if line[18:38].strip() and line[8]=='.':
        records.append((int(line[6:8]), int(line[9:17],16), bytes.fromhex(line[18:38]),line))

if {p:len(v) for p,v in src.items()} != {main:1036, **lengths}:
    raise ValueError('Incomplete extraction')

# Match the listing's 68000 immediate opcodes. Keep spaces inside dc.b intact.
for name, rows in src.items():
    text = '\n'.join(rows)+'\n'
    text = re.sub(r'(?im)^[ \t]*incdir.*$', '; Paths resolved from src/', text)
    text = text.replace('df0:', '').replace('Data/', 'data/')
    text = re.sub(r'(?im)\b(add|sub|and|or|eor)(\.[bwl]\s+#[^,\n]+,d[0-7]\b)',r'\1i\2',text)
    # The 2559-byte font ends one byte before the next word boundary.
    text = re.sub(r'(?m)^Font2 +incbin', '            even\nFont2       incbin',text)
    text = re.sub(r'(?m)^Text +dc.b','ScrollText  dc.b',text).replace('#Text,','#ScrollText,')
    path = root/'src'/name
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(text,encoding='ascii')

asm = sys.argv[1] if len(sys.argv)>1 else 'vasmm68k_mot'
subprocess.run([asm,'-devpac','-m68000','-kick1hunks','-Fhunkexe','-o','../TDW-WA',main],
               cwd=root/'src',check=True)

# Compare all object bytes shown in the original listing. GenAm only prints
# the first ten bytes of long constants. The missing binaries are checked
# separately against the recovered data files.
binary = (root/'TDW-WA').read_bytes()
def u32(offset):
    return int.from_bytes(binary[offset:offset+4],'big')
if u32(32)!=1001 or u32(36)*4!=3520:
    raise ValueError('Unexpected CODE hunk')
code = binary[40:3560]
p = 3560
if u32(p)!=1004:
    raise ValueError('Expected relocation table')
p += 4
while u32(p):
    p += 8+4*u32(p)
if u32(p+4)!=1010 or (u32(p+8)&0x3fffffff)!=1002:
    raise ValueError('Expected DATA hunk')
data = binary[p+16:p+16+4*u32(p+12)]
# The failing second pass skipped 420 bytes of logo and 5,600 of OmegaFont.
# The first pass's code operands still point at the full layout.
checked = [set(),set()]
for sec,off,raw,line in records:
    if sec == 1 and off >= 0x1cba:
        off += 6020
    if (code,data)[sec][off:off+len(raw)] != raw:
        raise ValueError('GenAm bytes differ: '+line)
    checked[sec].update(range(off,off+len(raw)))
if list(map(len,checked)) != [3520,3320]:
    raise ValueError('Incomplete listing verification')
for name,off,size in [('logo',0x12ba,420),('IntroFont',0x145e,2559),
                      ('OmegaFont',0x1e5e,5600),('mod.riff.wt',0x3bb2,24042)]:
    asset = (root/'src'/'data'/name).read_bytes()
    if len(asset)!=size or data[off:off+size]!=asset:
        raise ValueError('Asset mismatch: '+name)
print('Verified 3520 code bytes, 3320 printed data bytes and all four assets.')
print('TDW-WA SHA256', hashlib.sha256(binary).hexdigest())
