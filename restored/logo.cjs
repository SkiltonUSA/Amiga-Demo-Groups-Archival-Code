// Compile the starfield PARALAX artwork into four OCS bitplanes.
// ImageMagick decodes the original RGB pixels. No PNG decoder runs on Amiga.
const {execFileSync} = require('node:child_process')
const {writeFileSync} = require('node:fs')
const rgb = execFileSync('magick', [process.argv[2], '-depth', '8', 'rgb:-'],
  {maxBuffer: 6 * 1024 * 1024})
if (rgb.length !== 2172 * 724 * 3) throw Error('Expected the 2172 x 724 PARALAX space artwork')

// Zero lets the reflection through. One is opaque black inside the letters.
const palette = [0x000,0x000,0x013,0x125,0x223,0x334,0x445,0x667,
                 0x889,0xaab,0xccd,0xfff,0x321,0x653,0x986,0xcba]
const width = 320, height = 68
const stride = 44, plane = stride * height
const out = Buffer.alloc(64 + 4 * plane)
const colors = palette.map((color,i) => {
  out.writeUInt16BE(0x180 + i * 2, i * 4)
  out.writeUInt16BE(color, i * 4 + 2)
  return [8,4,0].map(shift => ((color >> shift) & 15) * 17)
})

// Sample the centres of the enlarged pixel blocks to retain single-pixel
// stars and the thin chrome outlines of the original artwork.
const pixels = new Uint8Array(width * height)
for (let y = 0; y < height; y++) {
  for (let x = 0; x < width; x++) {
    const u = Math.floor((x + 0.5) * 2172 / width)
    const v = Math.floor(133 + (y + 0.5) * 6.8)
    const p = 3 * (v * 2172 + u)
    const [r,g,b] = rgb.subarray(p,p+3)
    let index = 1, best = Infinity
    for (let i = 1; i < colors.length; i++) {
      const [cr,cg,cb] = colors[i]
      const d = (r-cr)**2 + 2*(g-cg)**2 + (b-cb)**2
      if (d < best) { best = d; index = i }
    }
    pixels[y*width+x] = index
  }
}

// The PNG has no alpha channel. Trace the background and the enclosed
// spaces in the three As and the R. Keep the starfields opaque.
const seeds = [[0,0],[75,24],[164,24],[242,24],[110,22]]
for (const [x,y] of seeds) {
  const pending = [y*width+x]
  while (pending.length) {
    const i = pending.pop()
    if (pixels[i] !== 1) continue
    pixels[i] = 0
    if (i%width) pending.push(i-1)
    if (i%width < width-1) pending.push(i+1)
    pending.push(i-width,i+width)
  }
}

for (let y = 0; y < height; y++) {
  for (let x = 0; x < width; x++) {
    const index = pixels[y*width+x]
    const dx = x + (352-width)/2
    const offset = 64 + y * stride + (dx >> 3)
    for (let bit = 0; bit < 4; bit++) {
      if (index & (1 << bit)) out[offset + bit*plane] |= 128 >> (dx & 7)
    }
  }
}
writeFileSync('paralax.bin', out)
