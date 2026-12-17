// Replacement lettering for the surviving text. Each byte is a five-bit row.
const letters = {
  A:'0e11111f111111', B:'1e11111e11111e', C:'0f10101010100f',
  D:'1e11111111111e', E:'1f10101e10101f', F:'1f10101e101010',
  G:'0f10101711110f', H:'1111111f111111', I:'0e04040404040e',
  J:'0702020202120c', K:'11121418141211', L:'1010101010101f',
  M:'111b1515111111', N:'11191915131311', O:'0e11111111110e',
  P:'1e11111e101010', Q:'0e11111115120d', R:'1e11111e141211',
  S:'0f10100e01011e', T:'1f040404040404', U:'1111111111110e',
  V:'111111110a0a04', W:'1111111515150a', X:'11110a040a1111',
  Y:'11110a04040404', Z:'1f01020408101f', '.':'00000000000606',
  0:'0e11131519110e', 8:'0e11110e11110e', 9:'0e11110f01010e'
}
// MYSTIX uses the empty ASCII slots of the 16x16 font. Leave PARALAX intact.
const mystix = process.argv[2] === 'mystix'
if (mystix) Object.assign(letters, {
  ',':'00000000000604',
  a:'00000e010f110f', b:'10101e1111111e', c:'00000f1010100f',
  d:'01010f1111110f', e:'00000e111f100e', f:'0609081c080808',
  g:'00000f110f010e', h:'10101e11111111', i:'04000c0404040e',
  j:'0200060202120c', k:'10101214181412', l:'0c04040404040e',
  m:'00001a15151515', n:'00001e11111111', o:'00000e1111110e',
  p:'00001e111e1010', q:'00000f110f0101', r:'00001619101010',
  s:'00000f100e011e', t:'00081c08080906', u:'0000111111110f',
  v:'00001111110a04', w:'0000111115150a', x:'0000110a040a11',
  y:'000011110f010e', z:'00001f0204081f'
})
// Both font tables use 40 bytes per row and start at ASCII space.
const data = Buffer.alloc(mystix ? 3200 : 3200 + 8960)
for (const [letter, hex] of Object.entries(letters)) {
  const n = letter.charCodeAt(0) - 32
  const rows = Buffer.from(hex, 'hex')
  for (const [base, cols, width, height, sx, sy] of [[0,20,16,16,3,2],[3200,13,24,28,4,4]]) {
    if (base >= data.length) continue
    const start = base + Math.floor(n / cols) * height * 40 + (n % cols) * width / 8
    for (let y = 0; y < height; y++) {
      const row = rows[Math.floor((y - (height - 7 * sy) / 2) / sy)] || 0
      for (let x = 0; x < 5 * sx; x++) {
        if (!(row & (16 >> Math.floor(x / sx)))) continue
        const px = x + (width === 24 ? 2 : 0)
        data[start + 40 * y + (px >> 3)] |= 128 >> (px & 7)
      }
    }
  }
}
require('node:fs').writeFileSync(mystix ? 'mystix-font.bin' : 'recovery-fonts.bin', data)
