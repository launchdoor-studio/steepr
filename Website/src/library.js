const input = document.querySelector('#tea-search')
const families = [...document.querySelectorAll('.library-family')]
const empty = document.querySelector('.library-empty')

const filter = () => {
  const words = input.value.trim().toLowerCase().split(/\s+/)
  let found = false

  families.forEach((family) => {
    let familyFound = false
    family.querySelectorAll('li').forEach((tea) => {
      const matches = words.every((word) => tea.dataset.search.includes(word))
      tea.hidden = !matches
      familyFound ||= matches
    })
    family.hidden = !familyFound
    found ||= familyFound
  })

  empty.hidden = found
}

input.addEventListener('input', filter)
filter()
