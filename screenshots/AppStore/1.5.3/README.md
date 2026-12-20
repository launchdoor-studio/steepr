# Steepr 1.5.3 App Store screenshots

Five iPhone screenshots, replacing the nine from 1.5.2. Upload `final/01` through `final/05` in filename order. Each is 1284 × 2778 pixels with no alpha.

| File | Shows | Source |
|------|-------|--------|
| `01-stop-over-steeping.png` | Timer mid-brew | App capture |
| `02-steep-it-longer.png` | Taste feedback and the suggested new time | App capture, Pro active |
| `03-without-unlocking.png` | Lock Screen Live Activity | Drawn from `BrewLiveActivityView` |
| `04-from-your-wrist.png` | Apple Watch timer | Redrawn from `../1.5.2/watch-raw/01-timer.png` |
| `05-all-your-teas.png` | Library with custom teas | App capture with sample teas |

Each background is the colour of a brewed tea: black, green, hibiscus, matcha, oolong. Keep them flat, with one plain headline and no price, so nothing goes out of date.

Screenshot 05 relies on unlimited free custom teas, so don't upload the set before the version that includes them.

Run `./render.sh` to rebuild `final/` from `design/set.html` and `raw/`.
