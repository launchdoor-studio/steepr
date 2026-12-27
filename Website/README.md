# Steepr Website

Website for Steepr: an online tea timer, a library of 52 teas, a blog, and the app's page. It is plain HTML, CSS, and a little JavaScript, built with Vite.

## Commands

```sh
npm install
npm run dev
npm run build
```

The build outputs static files to `dist/`.

## Structure

Each page is an `index.html` in its own folder. `<!-- include name -->` pulls in shared markup from `partials/`, or a tea list from `src/render-teas.js`.

`src/teas.json` mirrors the presets in `Sources/Steepr/Models/Tea.swift`, plus a color for each brewed tea. Update both together.

`src/tea-guides.json` holds the copy for each tea's page. Every tea with an entry there gets a page at `/tea/<slug>/`, written to `tea/` when Vite starts, so restart the dev server after editing it. `tea/` is generated and not tracked.

`/tea-ratio-calculator/` and `/tea-water-temperature/` read their recipes and temperatures from the same tea data.

The form on `/android/` posts to the Worker in `../Waitlist`.

The sitemap is generated from `pages` in `vite.config.js`.

## Add a blog post

1. Copy `blog/tea-steeping-times/` to `blog/<slug>/` and edit it.
2. Add the page and its date to `pages` in `vite.config.js`.
3. Link it from `blog/index.html`, and from the homepage if it should be featured.
