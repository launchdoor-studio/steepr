import '@fontsource-variable/archivo/wdth.css'
import './styles.css'

const root = document.documentElement

document.querySelector('.theme-toggle').addEventListener('click', () => {
  const theme = root.dataset.theme === 'dark' ? 'light' : 'dark'
  root.dataset.theme = theme
  try {
    localStorage.setItem('steepr-theme', theme)
  } catch {
    // The theme still applies to the current page view.
  }
})
