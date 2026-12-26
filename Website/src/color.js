const channels = (hex) => [1, 3, 5].map((start) => parseInt(hex.slice(start, start + 2), 16))

const luminance = (rgb) => {
  const [r, g, b] = rgb.map((value) => {
    const channel = value / 255
    return channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4
  })
  return 0.2126 * r + 0.7152 * g + 0.0722 * b
}

export const mix = (from, to, amount) => {
  const start = channels(from)
  const end = channels(to)
  return `#${start
    .map((value, index) => Math.round(value + (end[index] - value) * amount).toString(16).padStart(2, '0'))
    .join('')}`
}

// Picks whichever text color reads better on a tea color.
export const textOn = (hex) => {
  const background = luminance(channels(hex))
  const onWhite = 1.05 / (background + 0.05)
  const onBlack = (background + 0.05) / 0.05
  return onWhite > onBlack ? '#ffffff' : '#000000'
}
