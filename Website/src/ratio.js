import { textOn } from './color.js'

const millilitresPerOunce = 29.5735

const field = (name) => document.querySelector(`#ratio-${name}`)
const tool = document.querySelector('.tool')
const tea = field('tea')
const size = field('size')
const unit = field('unit')

const round = (value, step) => Number((Math.round(value / step) * step).toFixed(2))

const spoons = (grams, gramsPerSpoon) => {
  const teaspoons = Math.max(0.5, round(grams / gramsPerSpoon, 0.5))
  // Three teaspoons make a tablespoon.
  const [amount, name] = teaspoons < 4.5 ? [teaspoons, 'teaspoon'] : [round(teaspoons / 3, 0.5), 'tablespoon']
  const count = amount === 0.5 ? 'half a' : `${Math.floor(amount) || ''}${amount % 1 ? '½' : ''}`
  return `${count} level ${name}${amount > 1 ? 's' : ''}`
}

const update = () => {
  const { grams, water, spoon, color, path } = tea.selectedOptions[0].dataset
  const total = Number(size.value) * Number(field('cups').value)
  const valid = total > 0
  const millilitres = unit.value === 'oz' ? total * millilitresPerOunce : total
  const leaf = (millilitres / water) * grams * field('strength').value

  tool.style.setProperty('--tea', color)
  tool.style.setProperty('--on-tea', textOn(color))
  field('grams').textContent = valid ? `${leaf < 10 ? Math.max(0.1, round(leaf, 0.1)) : Math.round(leaf)}\u00a0g` : '–'
  field('detail').textContent = valid
    ? `About ${spoons(leaf, spoon)}, for ${round(total, 0.1)} ${unit.value} of water.`
    : 'Enter how much water you’re using.'
  field('link').href = path
  field('link').textContent = `How to brew ${tea.selectedOptions[0].text}`
}

// Matcha and gyokuro are made in much smaller cups than other tea.
const useRecipeSize = () => {
  const { water } = tea.selectedOptions[0].dataset
  size.value = unit.value === 'oz' ? round(water / millilitresPerOunce, 0.1) : water
}

let lastUnit = unit.value
unit.addEventListener('change', () => {
  if (unit.value !== lastUnit && size.value) {
    size.value = unit.value === 'oz' ? round(size.value / millilitresPerOunce, 0.1) : Math.round(size.value * millilitresPerOunce)
  }
  lastUnit = unit.value
})
tea.addEventListener('change', useRecipeSize)

const form = document.querySelector('#ratio')
form.addEventListener('input', update)
form.addEventListener('change', update)
form.addEventListener('submit', (event) => event.preventDefault())

const requested = new URLSearchParams(window.location.search).get('tea')
if ([...tea.options].some((option) => option.value === requested)) tea.value = requested
useRecipeSize()
update()
