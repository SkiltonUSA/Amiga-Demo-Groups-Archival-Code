const assert = require('node:assert/strict')
const { readFileSync } = require('node:fs')
const logo = readFileSync('mystix.bin')
const plane = 44*137
assert.equal(logo.length, 64 + 4*plane)
assert(readFileSync('MystixGold').includes(logo), 'embedded logo mismatch')
function pen(x,y) {
  let value = 0
  for (let b = 0; b < 4; b++) {
    const byte = logo[64 + b*plane + 44*y + (x>>3)]
    if (byte & (128 >> (x&7))) value |= 1 << b
  }
  return value
}

let opaque = 0
for (let y = 0; y < 67; y++) {
  for (let x = 0; x < 352; x++) {
    const ink = pen(x,y)
    if (ink) {
      opaque++
      assert(x >= 54 && x < 298, 'sign is off centre')
    }
    // The Copper adds one pixel on average. The mirrored copy is
    // encoded one pixel to the left so the two centres line up.
    const reflection = pen((x+351)%352,136-y)
    assert(reflection <= ink)
    if (y === 66) assert.equal(reflection, ink)
    if (y === 0) assert.equal(reflection, 0)
  }
}
assert.equal(opaque, 16340)
for (let y = 67; y < 70; y++)
  for (let x = 0; x < 352; x++) assert.equal(pen(x,y), 0)
console.log('Verified centred MYSTIX sign, clear gap and mirrored fade')

const message = 'Imported by Mystix, graphics by Tarquinn, code by Rojet Ramject and WarHammer.... greeting to all.  This is a place holder Text'
const program = readFileSync('MystixGold')
const font = readFileSync('mystix-font.bin')
assert(program.includes(font))
assert(program.includes(Buffer.from(message + ' '.repeat(18) + '\xff', 'latin1')))
assert(!program.includes('IMPORTED BY PARALAX'))
for (const char of new Set(message)) {
  const n = char.charCodeAt(0) - 32
  const offset = Math.floor(n / 20) * 640 + (n % 20) * 2
  const ink = Array.from({length: 16}, (_, y) => font.readUInt16BE(offset + y * 40))
  assert.equal(ink.some(Boolean), char !== ' ', 'Unexpected glyph for ' + char)
}
console.log('Verified the MYSTIX scroll, glyphs and loop marker')
