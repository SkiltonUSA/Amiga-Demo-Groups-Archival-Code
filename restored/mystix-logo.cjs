// Build the gold sign and its reflection once. The 68000 only animates
// the horizontal scroll registers. Input is the original DPaint file.
const { readFileSync, writeFileSync } = require('node:fs')
const assert = require('node:assert/strict')

function decodeILBM(file) {
  assert.equal(file.toString('ascii', 0, 4), 'FORM')
  assert.equal(file.toString('ascii', 8, 12), 'ILBM')
  assert.equal(file.readUInt32BE(4) + 8, file.length)
  const chunks = {}
  for (let p = 12; p < file.length;) {
    const size = file.readUInt32BE(p + 4)
    chunks[file.toString('ascii', p, p + 4)] = file.subarray(p + 8, p + 8 + size)
    p += 8 + size + (size & 1)
  }
  const { BMHD, CMAP, BODY } = chunks
  assert.equal(BMHD.readUInt16BE(0), 320)
  assert.equal(BMHD.readUInt16BE(2), 256)
  assert.deepEqual([...BMHD.subarray(8, 11)], [5, 0, 1]) // 5 planes, no mask, ByteRun1
  assert.equal(CMAP.length, 96)
  const colors = Array.from({length: 32}, (_, i) =>
    (CMAP[3*i] & 240) << 4 | (CMAP[3*i+1] & 240) | CMAP[3*i+2] >> 4)
  const pixels = Buffer.alloc(320 * 256)
  const row = Buffer.alloc(40)
  let pos = 0
  for (let y = 0; y < 256; y++) {
    for (let b = 0; b < 5; b++) {
      for (let x = 0; x < 40;) {
        const n = BODY.readInt8(pos++)
        if (n === -128) continue
        const count = 1 + Math.abs(n)
        assert(x + count <= 40, 'ByteRun1 crosses a plane boundary')
        if (n < 0) row.fill(BODY.readUInt8(pos++), x, x + count)
        else {
          BODY.copy(row, x, pos, pos + count)
          pos += count
        }
        x += count
      }
      for (let x = 0; x < 320; x++)
        if (row[x >> 3] & (128 >> (x & 7))) pixels[y*320+x] |= 1 << b
    }
  }
  assert.equal(pos, BODY.length)
  return {colors, pixels}
}

const {colors, pixels} = decodeILBM(readFileSync(process.argv[2]))
// The upper sign is MYSTIX. The lower sign is a separate Punishers logo.
const width = 244, height = 67, gap = 3
const stride = 44, plane = stride * (2*height + gap)
const out = Buffer.alloc(64 + plane*4)
// Preserve the bevel and the light and dark ends of the gold gradient.
// Bitplane 1 belongs to the scroller, leaving 15 opaque pens plus zero.
const palette = [0,16,31,17,1,2,3,19,4,21,5,24,6,23,7,15].map(i => colors[i])
palette.forEach((color, i) => {
  out.writeUInt16BE(0x180 + i*2, i*4)
  out.writeUInt16BE(color, i*4+2)
})
const pens = colors.map(rgb => {
  const distance = c => [8,4,0].reduce((sum, s) =>
    sum + (((rgb >> s) & 15) - ((c >> s) & 15)) ** 2, 0)
  return palette.reduce((best, c, i) => distance(c) < distance(palette[best]) ? i : best, 0)
})
function plot(x,y,pen) {
  const offset = 64 + y*stride + (x >> 3)
  for (let b = 0; b < 4; b++)
    if (pen & (1 << b)) out[offset + b*plane] |= 128 >> (x & 7)
}
for (let y = 0; y < height; y++) {
  const depth = height-1-y
  for (let x = 0; x < width; x++) {
    const ink = pens[pixels[(89+y)*320 + 32+x]]
    const dx = (352-width)/2 + x
    plot(dx, y, ink)
    // Reserve a pixel for the average Copper delay. Fade to transparent.
    const fade = Math.round(ink * (1-depth/(height-1)) ** 1.08)
    plot(dx-1, height+gap+depth, fade)
  }
}
writeFileSync('mystix.bin', out)
