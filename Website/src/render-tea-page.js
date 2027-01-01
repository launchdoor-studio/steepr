import { clock, colors, fahrenheit, guidePath, guides, teas } from './tea-data.js'

const site = 'https://steepr.launchdoor.studio'
const appStore = 'https://apps.apple.com/us/app/steepr/id6775478425'

// Matches guidedReSteepIncrementSeconds in the app.
const extraSeconds = { green: 15, white: 15, black: 20, chai: 20, oolong: 30, puerh: 30, herbal: 45 }

const duration = (seconds) => {
  const minutes = Math.floor(seconds / 60)
  const rest = seconds % 60
  return [minutes && `${minutes} ${minutes === 1 ? 'minute' : 'minutes'}`, rest && `${rest} seconds`]
    .filter(Boolean)
    .join(' ')
}

const paragraphs = (items) => items.map((text) => `<p>${text}</p>`).join('\n          ')

const resteepTimes = (tea, guide) => {
  const extra = extraSeconds[tea.family]
  if (!extra || !(guide.infusions > 1)) return ''
  const items = Array.from({ length: guide.infusions }, (_, index) => {
    const label = ['First', 'Second', 'Third', 'Fourth', 'Fifth'][index]
    return `<li><strong>${label} cup:</strong> ${clock(tea.seconds + Math.min(extra * index, 180))}</li>`
  })
  return `<ul>${items.join('')}</ul>`
}

export const teaPage = (slug) => {
  const tea = teas.find((item) => item.slug === slug)
  const guide = guides[slug]
  const name = guide.inline
  const title = guide.title ?? tea.name
  const url = `${site}/tea/${slug}/`
  const temperature = `${tea.celsius}°C (${fahrenheit(tea.celsius)}°F)`
  const grams = guide.grams ?? '2 to 3 g'
  const water = guide.water ?? '240 ml (8 oz)'
  const verb = guide.whisked ? 'make' : 'brew'
  const heading = `How to ${verb} ${name}`
  const summary = guide.summary ?? (guide.whisked
    ? `Whisk ${grams} of ${name} into ${water} of water at about ${temperature} for ${duration(tea.seconds)}.`
    : `Steep ${name} for ${duration(tea.seconds)} in ${tea.celsius === 100 ? `boiling water, ${temperature}` : `water at about ${temperature}`}, with ${grams} of tea per ${water} cup.`)
  const related = guide.related.map((item) => teas.find((other) => other.slug === item))
  const breadcrumbs = {
    '@context': 'https://schema.org',
    '@type': 'BreadcrumbList',
    itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'Teas', item: `${site}/teas/` },
      { '@type': 'ListItem', position: 2, name: tea.name, item: url }
    ]
  }

  return `<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>How to ${guide.whisked ? 'Make' : 'Brew'} ${title}: Temperature, Time, and Ratio - Steepr</title>
    <meta name="description" content="${summary}" />
    <link rel="canonical" href="${url}" />
    <meta property="og:type" content="article" />
    <meta property="og:title" content="${heading}" />
    <meta property="og:description" content="${summary}" />
    <meta property="og:url" content="${url}" />
    <!-- include head -->
    <script type="application/ld+json">${JSON.stringify(breadcrumbs)}</script>
  </head>
  <body>
    <!-- include header -->
    <main id="content">
      <header class="tea-head" style="${colors(tea)}">
        <div class="wrap">
          <p><a href="/teas/">All teas</a></p>
          <h1>${heading}</h1>
          <p class="tea-summary">${summary}</p>
          <dl class="tea-spec">
            <div><dt>Water</dt><dd>${tea.celsius}°C<span>${fahrenheit(tea.celsius)}°F</span></dd></div>
            <div><dt>${guide.whisked ? guide.action ?? 'Whisk' : 'Steep'}</dt><dd>${clock(tea.seconds)}<span>${duration(tea.seconds)}</span></dd></div>
            <div><dt>Tea to water</dt><dd>${grams}<span>per ${water}</span></dd></div>
          </dl>
          <div class="actions">
            <a class="button" href="/?tea=${slug}">Time this tea</a>
            <a href="/tea-ratio-calculator/?tea=${slug}">Work out the amount</a>
            ${tea.celsius < 95 ? `<a href="/tea-water-temperature/?c=${tea.celsius}#mixer">Get to ${tea.celsius}°C without a thermometer</a>` : ''}
          </div>
        </div>
      </header>
      <div class="wrap page">
        <div class="prose">
          ${guide.steps ? `<h2>Step by step</h2>\n          <ol>${guide.steps.map((step) => `<li>${step}</li>`).join('')}</ol>` : ''}
          <h2>What it tastes like</h2>
          ${paragraphs(guide.flavour)}
          <h2>${guide.whisked ? 'Can you use it twice?' : tea.family === 'herbal' ? 'Can you steep it again?' : 'Steeping the leaves again'}</h2>
          ${resteepTimes(tea, guide)}
          <p>${guide.resteep}</p>
          ${guide.whisked ? '' : '<p>Compare it with other teas in <a href="/blog/how-many-times-can-you-steep-tea/">how many times you can steep tea leaves</a>.</p>'}
          <h2>Common mistakes</h2>
          <dl class="mistakes">
            ${guide.mistakes.map(([mistake, fix]) => `<div><dt>${mistake}</dt><dd>${fix}</dd></div>`).join('\n            ')}
          </dl>
          <aside class="post-app">
            <h2>Time it from your wrist</h2>
            <p>Steepr is a free tea timer for iPhone and Apple Watch. ${title} is already in it, along with 51 other teas, and you get a gentle alert when your cup is ready.</p>
            <a class="button" href="${appStore}" target="_blank" rel="noopener">Download on the App Store</a>
            <p class="meta">On Android? <a href="/android/">Join the waitlist</a></p>
          </aside>
          <h2>Try next</h2>
          <ul class="related-teas">
            ${related.map((item) => `<li style="${colors(item)}"><a href="${guidePath(item)}">${item.name}</a><span>${item.taste}</span></li>`).join('\n            ')}
          </ul>
        </div>
      </div>
    </main>
    <!-- include footer -->
  </body>
</html>
`
}

export const teaRedirect = `<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <title>Teas - Steepr</title>
    <meta http-equiv="refresh" content="0; url=/teas/" />
    <link rel="canonical" href="${site}/teas/" />
  </head>
  <body><p><a href="/teas/">See all teas</a></p></body>
</html>
`
