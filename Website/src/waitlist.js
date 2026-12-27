const endpoint = import.meta.env.DEV ? 'http://127.0.0.1:8787/' : 'https://steepr-waitlist.launchdoor.studio/'

const form = document.querySelector('#waitlist')
const email = form.querySelector('#waitlist-email')
const button = form.querySelector('button')
const status = document.querySelector('#waitlist-status')

const problems = {
  email: 'That email doesn’t look right. Check it and try again.',
  busy: 'Too many tries from your connection. Wait a minute, then try again.'
}

// The page on this site that led here, to see which ones Android visitors read.
const source = () => {
  try {
    const { origin, pathname } = new URL(document.referrer)
    return origin === window.location.origin ? pathname : ''
  } catch {
    return ''
  }
}

const showProblem = (code) => {
  status.textContent = problems[code] ?? 'That didn’t go through. Try again in a moment, or email hello@launchdoor.studio.'
  email.setAttribute('aria-invalid', String(code === 'email'))
}

form.addEventListener('submit', async (event) => {
  event.preventDefault()
  button.disabled = true
  status.textContent = 'Adding you to the list…'
  email.removeAttribute('aria-invalid')
  const body = new URLSearchParams(new FormData(form))
  body.set('source', source())
  try {
    const response = await fetch(endpoint, { method: 'POST', body })
    const result = await response.json()
    if (result.ok) {
      form.hidden = true
      status.textContent = 'You’re on the list. You’ll get one email if Steepr comes to Android.'
      return
    }
    showProblem(result.error)
  } catch {
    showProblem()
  }
  button.disabled = false
})
