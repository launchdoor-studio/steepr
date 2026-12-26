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

## Add a blog post

1. Copy `blog/tea-steeping-times/` to `blog/<slug>/` and edit it.
2. Add the page to `pages` in `vite.config.js` and to `public/sitemap.xml`.
3. Link it from `blog/index.html`, and from the homepage if it should be featured.
