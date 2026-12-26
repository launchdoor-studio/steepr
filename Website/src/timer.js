import teas from './teas.json'
import { mix, textOn } from './color.js'

const water = '#eef0e4'
const pageTitle = document.title

const timer = document.querySelector('.timer')
const select = timer.querySelector('#tea')
const clock = timer.querySelector('.timer-clock')
const temperature = timer.querySelector('.timer-temperature')
const taste = timer.querySelector('.timer-taste')
const status = timer.querySelector('.timer-status')
const startButton = timer.querySelector('.timer-start')
const resetButton = timer.querySelector('.timer-reset')
const adjustButtons = [...timer.querySelectorAll('[data-adjust]')]
const familyButtons = [...timer.querySelectorAll('[data-tea]')]

let tea
let total
let remaining
let endsAt
let ticker
let state = 'ready'
let audio
let chimes = []
let wakeLock

const format = (milliseconds) => {
  const seconds = Math.ceil(milliseconds / 1000)
  return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`
}

const render = () => {
  // At rest the page shows the finished cup. While steeping, it colors from water to tea.
  const steeped = state === 'ready' || state === 'done' ? 1 : 1 - remaining / total
  const color = mix(water, tea.color, steeped)
  timer.style.setProperty('--tea', color)
  timer.style.setProperty('--on-tea', textOn(color))
  clock.textContent = state === 'done' ? 'Ready' : format(remaining)
  startButton.textContent = { ready: 'Start', running: 'Pause', paused: 'Resume', done: 'Steep again' }[state]
  resetButton.hidden = state === 'ready'
  adjustButtons.forEach((button) => {
    button.hidden = state !== 'ready'
  })
  // A stray tap on another tea shouldn't end the brew in progress.
  const brewing = state === 'running' || state === 'paused'
  ;[select, ...familyButtons].forEach((control) => {
    control.disabled = brewing
  })
  document.title = {
    ready: pageTitle,
    running: `${format(remaining)} ${tea.name}`,
    paused: `Paused: ${tea.name}`,
    done: `${tea.name} is ready`
  }[state]
}

const cancelChime = () => {
  chimes.forEach((chime) => chime.stop())
  chimes = []
}

// The chime is scheduled on the audio clock, so it stays on time in a background tab.
const scheduleChime = () => {
  audio ??= new AudioContext()
  audio.resume()
  const start = audio.currentTime + remaining / 1000
  chimes = [0, 0.9, 1.8].map((delay, index) => {
    const tone = audio.createOscillator()
    const volume = audio.createGain()
    tone.frequency.value = [523.25, 659.25, 783.99][index]
    volume.gain.setValueAtTime(0, start + delay)
    volume.gain.linearRampToValueAtTime(0.3, start + delay + 0.02)
    volume.gain.exponentialRampToValueAtTime(0.001, start + delay + 1.6)
    tone.connect(volume).connect(audio.destination)
    tone.start(start + delay)
    tone.stop(start + delay + 1.7)
    return tone
  })
}

const keepScreenOn = async () => {
  try {
    wakeLock = await navigator.wakeLock?.request('screen')
    if (state !== 'running') wakeLock?.release()
  } catch {
    // The timer works without it, for example in low power mode.
  }
}

const stopTicking = () => {
  clearInterval(ticker)
  wakeLock?.release()
  wakeLock = undefined
}

const tick = () => {
  remaining = Math.max(0, endsAt - Date.now())
  if (remaining === 0) {
    state = 'done'
    stopTicking()
    status.textContent = `Your ${tea.name} is ready.`
  }
  render()
}

const start = () => {
  if (state === 'done') remaining = total
  state = 'running'
  endsAt = Date.now() + remaining
  scheduleChime()
  keepScreenOn()
  ticker = setInterval(tick, 200)
  status.textContent = `${tea.name} timer started.`
  render()
}

const pause = () => {
  remaining = Math.max(0, endsAt - Date.now())
  state = 'paused'
  stopTicking()
  cancelChime()
  status.textContent = `${tea.name} timer paused.`
  render()
}

const reset = () => {
  stopTicking()
  cancelChime()
  state = 'ready'
  total = tea.seconds * 1000
  remaining = total
  status.textContent = ''
  render()
}

const choose = (slug) => {
  tea = teas.find((item) => item.slug === slug) ?? teas[0]
  select.value = tea.slug
  temperature.textContent = `${tea.celsius}°C / ${Math.round((tea.celsius * 9) / 5 + 32)}°F`
  taste.textContent = tea.note
  familyButtons.forEach((button) => {
    button.setAttribute('aria-pressed', String(button.dataset.tea === tea.slug))
  })
  reset()
}

startButton.addEventListener('click', () => (state === 'running' ? pause() : start()))
resetButton.addEventListener('click', () => {
  reset()
  startButton.focus()
})
select.addEventListener('change', () => choose(select.value))
familyButtons.forEach((button) => button.addEventListener('click', () => choose(button.dataset.tea)))
adjustButtons.forEach((button) =>
  button.addEventListener('click', () => {
    total = Math.min(900000, Math.max(15000, total + Number(button.dataset.adjust) * 1000))
    remaining = total
    render()
  })
)
document.addEventListener('visibilitychange', () => {
  if (document.visibilityState === 'visible' && state === 'running') keepScreenOn()
})

choose(new URLSearchParams(window.location.search).get('tea') ?? 'green')
