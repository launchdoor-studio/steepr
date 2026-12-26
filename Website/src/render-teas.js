import { readFileSync } from 'node:fs'
import { textOn } from './color.js'

const teas = JSON.parse(readFileSync(new URL('./teas.json', import.meta.url), 'utf8'))

const families = [
  { id: 'green', name: 'Green' },
  { id: 'white', name: 'White' },
  { id: 'oolong', name: 'Oolong' },
  { id: 'black', name: 'Black' },
  { id: 'chai', name: 'Chai' },
  { id: 'puerh', name: 'Pu-erh' },
  { id: 'herbal', name: 'Herbal' },
  { id: 'matcha', name: 'Matcha' }
].map((family) => {
  const members = teas.filter((tea) => tea.family === family.id)
  return { ...family, teas: members, main: members.find((tea) => tea.slug === family.id) ?? members[0] }
})

const clock = (seconds) => `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`
const fahrenheit = (celsius) => Math.round((celsius * 9) / 5 + 32)
const colors = (tea) => `--tea: ${tea.color}; --on-tea: ${textOn(tea.color)}`

const range = (values, format) => {
  const low = Math.min(...values)
  const high = Math.max(...values)
  return low === high ? format(low) : `${format(low)} to ${format(high)}`
}

const teaOptions = () =>
  families
    .map(
      (family) =>
        `<optgroup label="${family.name}">${family.teas
          .map((tea) => `<option value="${tea.slug}">${tea.name}</option>`)
          .join('')}</optgroup>`
    )
    .join('')

const familyButtons = () =>
  families
    .map(
      ({ name, main }) =>
        `<button type="button" data-tea="${main.slug}" aria-pressed="${main.slug === 'green'}" style="${colors(main)}">${name}</button>`
    )
    .join('')

const familyIndex = () =>
  families
    .map(
      (family) => `<li style="${colors(family.main)}">
            <h3><a href="/teas/#${family.id}-teas">${family.name}</a></h3>
            <p class="index-teas">${family.teas
              .filter((tea) => tea !== family.main)
              .map((tea) => `<a href="/teas/#${tea.slug}">${tea.name}</a>`)
              .join(', ') || family.main.note}</p>
            <p class="index-spec">${range(family.teas.map((tea) => tea.celsius), (value) => `${value}°C`)}<br />${range(family.teas.map((tea) => tea.seconds), clock)}</p>
          </li>`
    )
    .join('\n          ')

const teaLibrary = () =>
  families
    .map(
      (family) => `<section class="library-family" aria-labelledby="${family.id}-teas" style="${colors(family.main)}">
          <h2 id="${family.id}-teas">${family.name}</h2>
          <ul>
            ${family.teas
              .map(
                (tea) => `<li id="${tea.slug}" data-search="${`${tea.name} ${family.name} ${tea.taste} ${tea.note}`.toLowerCase().replaceAll('"', '')}" style="${colors(tea)}">
              <h3>${tea.name}</h3>
              <p class="library-note">${tea.note}</p>
              <p class="library-spec">${tea.celsius}°C / ${fahrenheit(tea.celsius)}°F</p>
              <a class="library-time" href="/?tea=${tea.slug}" aria-label="Time ${tea.name}, ${clock(tea.seconds)}">${clock(tea.seconds)}</a>
            </li>`
              )
              .join('\n            ')}
          </ul>
        </section>`
    )
    .join('\n        ')

export const teaBlocks = {
  'tea-options': teaOptions,
  'family-buttons': familyButtons,
  'family-index': familyIndex,
  'tea-library': teaLibrary
}
