# Steepr 1.5.2 App Store assets

Screenshot redesign to match the 1.5.1 listing ("Steepr: Matcha & Tea Timer", "Steep Guide for Apple Watch").

## iPhone screenshots

Upload `final/01` through `final/09` in filename order. Every image is 1284 × 2778 pixels, RGB with no alpha.

| # | File | Content |
|---|------|---------|
| 01 | `01-matcha-to-chai.png` | Quick Picks capture in an iPhone 17 Pro frame |
| 02 | `02-brew-from-your-wrist.png` | Apple Watch, carried over from 1.5.0 (`design/watch.html?shot=watch`) |
| 03 | `03-clear-countdown.png` | Active timer capture in an iPhone frame |
| 04 | `04-stays-in-view.png` | Lock Screen Live Activity and Dynamic Island, drawn from `BrewLiveActivityView` |
| 05 | `05-widgets.png` | Quick Brew, Current Brew and Lock Screen accessory widgets, drawn from `SteeprWidgets.swift` |
| 06 | `06-tea-library.png` | Library capture in an iPhone frame |
| 07 | `07-learns-your-steep.png` | Too weak / Good / Too strong and the +15s suggestion, as cards |
| 08 | `08-make-the-next-cup-yours.png` | Journal entry and guided re-steeps (oolong: 3:30, +30s per infusion), as cards |
| 09 | `09-steepr-pro.png` | Pro card: features, $5.99 one-time, restore anytime (no Family Sharing) |

## Regenerate

Every screen except 02 comes from `design/set.html`. Run `./render.sh` to re-render them all with headless Chrome.

The phone frame uses the iPhone 17 Pro screen ratio (402 × 874 pt) so the raw 1206 × 2622 captures fit without cropping. If you change numbers in the cards (times, price), check them against the app: the timings come from `Tea.swift` and `BrewSession.swift`.

## Apple Watch screenshots

`watch/` is unchanged from 1.5.0 (416 × 496).

## Product page header

Unchanged; it lives in `../1.4.0/header/`.
