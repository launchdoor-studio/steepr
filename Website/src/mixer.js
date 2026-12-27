const field = (name) => document.querySelector(`#mix-${name}`)
const target = field('target')
const unit = field('unit')

const update = () => {
  const total = Number(field('amount').value)
  const cool = Number(field('cool').value)
  const hot = (total * (target.value - cool)) / (100 - cool)
  // Round to what a kitchen jug can show.
  const step = unit.value === 'oz' ? 0.5 : total < 100 ? 1 : 5
  const show = (value) => (total > 0 ? `${Math.round(value / step) * step}\u00a0${unit.value}` : '–')
  field('hot').textContent = show(hot)
  field('cold').textContent = show(total - Math.round(hot / step) * step)
}

let lastUnit = unit.value
unit.addEventListener('change', () => {
  const amount = field('amount')
  if (unit.value !== lastUnit && amount.value) {
    amount.value = unit.value === 'oz' ? Math.round((amount.value / 29.5735) * 10) / 10 : Math.round(amount.value * 29.5735)
  }
  lastUnit = unit.value
})

const form = document.querySelector('#mix')
form.addEventListener('input', update)
form.addEventListener('change', update)
form.addEventListener('submit', (event) => event.preventDefault())

const requested = new URLSearchParams(window.location.search).get('c')
if ([...target.options].some((option) => option.value === requested)) target.value = requested
update()
