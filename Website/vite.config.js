import { readFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { defineConfig } from 'vite'
import { teaBlocks } from './src/render-teas.js'

const pages = ['', 'teas', 'app', 'blog', 'blog/tea-steeping-times', 'blog/apple-watch-tea-timer', 'support', 'privacy']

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
      const section = `/${path.split('/')[1]}/`
      return page.replace(/<nav class="site-nav"[\s\S]*?<\/nav>/, (nav) =>
        nav.replace(`href="${section}"`, `href="${section}" aria-current="page"`)
      )
    }
  }
})

export default defineConfig({
  plugins: [staticPages()],
  build: {
    rollupOptions: {
      input: Object.fromEntries(pages.map((page) => [page || 'home', resolve(__dirname, page, 'index.html')]))
    }
  }
})
