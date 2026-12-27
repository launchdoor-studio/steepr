import { clock, colors, fahrenheit, guidePath, guides, recipe, teas } from './tea-data.js'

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

// The calculator reads each recipe from its option, so it always matches the tea's page.
const ratioOptions = () =>
  families
    .map(
      (family) =>
        `<optgroup label="${family.name}">${family.teas
          .map((tea) => {
            const { grams, water, spoon } = recipe(tea)
            return `<option value="${tea.slug}" data-grams="${grams}" data-water="${water}" data-spoon="${spoon}" data-color="${tea.color}" data-path="${guidePath(tea)}">${tea.name}</option>`
          })
          .join('')}</optgroup>`
    )
    .join('')

const temperatures = [...new Set(teas.map((tea) => tea.celsius))].sort((a, b) => b - a)

const temperatureOptions = () =>
  temperatures
    .filter((celsius) => celsius < 100)
    .map((celsius) => `<option value="${celsius}"${celsius === 80 ? ' selected' : ''}>${celsius}°C / ${fahrenheit(celsius)}°F</option>`)
    .join('')

const temperatureTable = () =>
  temperatures
    .map((celsius) => {
      const names = teas
        .filter((tea) => tea.celsius === celsius)
        .map((tea) => `<a href="${guidePath(tea)}">${guides[tea.slug].title ?? tea.name}</a>`)
        .join(', ')
      return `<tr><th scope="row">${celsius}°C / ${fahrenheit(celsius)}°F</th><td>${names}</td></tr>`
    })
    .join('\n                ')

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
              .map((tea) => `<a href="${guidePath(tea)}">${tea.name}</a>`)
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
              <h3>${guides[tea.slug] ? `<a href="${guidePath(tea)}">${tea.name}</a>` : tea.name}</h3>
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
  'tea-library': teaLibrary,
  'ratio-options': ratioOptions,
  'temperature-options': temperatureOptions,
  'temperature-table': temperatureTable
}
