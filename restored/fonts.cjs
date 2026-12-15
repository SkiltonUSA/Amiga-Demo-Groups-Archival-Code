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
// Both font tables use 40 bytes per row and start at ASCII space.
const data = Buffer.alloc(3200 + 8960)
for (const [letter, hex] of Object.entries(letters)) {
  const n = letter.charCodeAt(0) - 32
  const rows = Buffer.from(hex, 'hex')
  for (const [base, cols, width, height, sx, sy] of [[0,20,16,16,3,2],[3200,13,24,28,4,4]]) {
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
require('node:fs').writeFileSync('recovery-fonts.bin', data)
