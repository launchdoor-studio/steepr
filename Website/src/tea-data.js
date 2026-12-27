import { readFileSync } from 'node:fs'
import { textOn } from './color.js'

const read = (name) => JSON.parse(readFileSync(new URL(name, import.meta.url), 'utf8'))

export const teas = read('./teas.json')
export const guides = read('./tea-guides.json')

export const clock = (seconds) => `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`
export const fahrenheit = (celsius) => Math.round((celsius * 9) / 5 + 32)
export const colors = (tea) => `--tea: ${tea.color}; --on-tea: ${textOn(tea.color)}`
export const guidePath = (tea) => (guides[tea.slug] ? `/tea/${tea.slug}/` : `/teas/#${tea.slug}`)

// Rough grams in a level teaspoon. Rolled leaves are dense, and large or fluffy ones are mostly air.
const spoonGrams = {
  gunpowder: 3, oolong: 3, tieguanyin: 3, 'milk-oolong': 3, 'dong-ding': 3, 'ali-shan': 3, 'gaba-oolong': 3,
  matcha: 2, koicha: 2,
  hojicha: 0.85, bancha: 1.2, white: 0.9, 'silver-needle': 0.9, 'white-peony': 0.9, 'shou-mei': 0.9, 'moonlight-white': 0.9,
  chamomile: 0.45, peppermint: 0.7, 'lemon-verbena': 0.5, lemongrass: 1, tulsi: 0.8, rose: 0.6
}

// The recipe on a tea's page as numbers, using 2.5 g for "2 to 3 g".
export const recipe = (tea) => ({
  grams: parseFloat(guides[tea.slug]?.grams ?? '2.5'),
  water: parseFloat(guides[tea.slug]?.water ?? '240'),
  spoon: spoonGrams[tea.slug] ?? 2.3
})
