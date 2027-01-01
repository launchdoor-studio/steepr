import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { defineConfig } from 'vite'
import { teaPage, teaRedirect } from './src/render-tea-page.js'
import { teaBlocks } from './src/render-teas.js'
import { guides } from './src/tea-data.js'

// Each page and the date its content last changed, for the sitemap.
const pages = {
  '': '2027-01-01',
  teas: '2026-12-27',
  'tea-ratio-calculator': '2026-12-27',
  'tea-water-temperature': '2026-12-27',
  app: '2026-12-27',
  android: '2026-12-27',
  blog: '2027-01-01',
  'blog/tea-steeping-times': '2027-01-01',
  'blog/apple-watch-tea-timer': '2027-01-01',
  'blog/how-many-times-can-you-steep-tea': '2027-01-01',
  'blog/best-tea-timer-apps': '2027-01-01',
  support: '2026-06-05',
  privacy: '2026-12-27'
}
const teaPagesUpdated = '2027-01-01'

for (const slug of Object.keys(guides)) pages[`tea/${slug}`] = teaPagesUpdated

// Vite needs real files as entries, so tea pages are written to tea/, which git ignores.
const writeTeaPages = () => {
  const write = (path, html) => {
    mkdirSync(resolve(__dirname, path), { recursive: true })
    writeFileSync(resolve(__dirname, path, 'index.html'), html)
  }
  rmSync(resolve(__dirname, 'tea'), { recursive: true, force: true })
  write('tea', teaRedirect)
  Object.keys(guides).forEach((slug) => write(`tea/${slug}`, teaPage(slug)))
}
writeTeaPages()

const sitemap = () => `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${Object.entries(pages)
  .map(([page, updated]) => `  <url><loc>https://steepr.launchdoor.studio/${page && `${page}/`}</loc><lastmod>${updated}</lastmod></url>`)
  .join('\n')}
</urlset>
`

// Every page is plain HTML, so it can be read without JavaScript.
// `<!-- include name -->` is replaced by a tea block or by partials/name.html.
const staticPages = () => ({
  name: 'static-pages',
  transformIndexHtml: {
    order: 'pre',
    handler: (html, { path }) => {
      const page = html.replace(/<!-- include ([\w-]+) -->/g, (_, name) =>
        teaBlocks[name] ? teaBlocks[name]() : readFileSync(resolve(__dirname, `partials/${name}.html`), 'utf8').trim()
      )
      const folder = path.split('/')[1]
      const section = `/${folder === 'tea' ? 'teas' : folder}/`
      return page.replace(/<nav class="site-nav"[\s\S]*?<\/nav>/, (nav) =>
        nav.replace(`href="${section}"`, `href="${section}" aria-current="page"`)
      )
    }
  },
  generateBundle() {
    this.emitFile({ type: 'asset', fileName: 'sitemap.xml', source: sitemap() })
  }
})

export default defineConfig({
  plugins: [staticPages()],
  build: {
    rollupOptions: {
      input: Object.fromEntries(
        [...Object.keys(pages), 'tea'].map((page) => [page || 'home', resolve(__dirname, page, 'index.html')])
      )
    }
  }
})
