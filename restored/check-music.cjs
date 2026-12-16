// The replay routine is deliberately specific to the attached score.
const assert = require('node:assert/strict')
const {readFileSync} = require('node:fs')
const mod = readFileSync('medina.mod')
assert.equal(mod.toString('ascii', 1080, 1084), 'M.K.')
assert.equal(mod[950], 31)
const order = mod.subarray(952, 952 + mod[950])
assert.equal(Math.max(...order), 17)
const sampleStart = 1084 + 18 * 1024
let end = sampleStart
for (let i = 0; i < 31; i++) {
  const header = 20 + i * 30
  const words = mod.readUInt16BE(header + 22)
  if (i >= 6) {
    assert.equal(words, 0)
    continue
  }
  assert(words > 1)
  assert.equal(mod[header + 24], 0, 'nonzero finetune')
  assert(mod[header + 25] <= 64)
  assert(mod.readUInt16BE(header + 28) <= 1, 'looping instrument')
  end += 2 * words
}
assert.equal(end, mod.length)
const effects = new Set([0, 0x101, 0x201, 0xc00, 0xc40, 0xf03])
const instruments = new Set()
for (let offset = 1084; offset < sampleStart; offset += 4) {
  const period = mod.readUInt16BE(offset)
  const instrument = mod[offset + 2] >> 4
  assert(effects.has(mod.readUInt16BE(offset + 2) & 0xfff))
  assert.equal(Boolean(period), Boolean(instrument))
  if (!period) continue
  assert(period >= 113 && period <= 856)
  assert(instrument <= 6)
  instruments.add(instrument)
}
assert.equal(instruments.size, 6)
assert.equal(mod.readUInt16BE(1086) & 0xfff, 0xf03)
assert(readFileSync(process.argv[2] || 'Mystix1').includes(mod), 'embedded MOD mismatch')
console.log('Embedded four-channel MOD verified, 31 positions, 18 patterns, 6 instruments')
