# Website device images

`./render.sh` draws the iPhones and Apple Watch in `devices.html` and saves them, with transparent backgrounds, to `Website/public/assets/`.

It also renders `share.html`, the preview image shown when someone shares a link to the site. That needs `npm install` in `Website/` first, for the typeface.

The app captures come from `../AppStore/1.5.3/raw/`. The Lock Screen and watch are redrawn from the app, as in the App Store set. When the app's design changes, update the captures and run it again.
