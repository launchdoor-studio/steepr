#!/bin/sh
# Renders each device in devices.html onto a transparent background for the website.
cd "$(dirname "$0")" || exit 1
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
OUT="../../Website/public/assets"
render() {
  work="$(mktemp -d)"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files --user-data-dir="$work/profile" \
    --default-background-color=00000000 --force-device-scale-factor="$4" --window-size="$3" --virtual-time-budget=3000 \
    --screenshot="$OUT/$2.png" "file://$PWD/devices.html?shot=$1" >/dev/null 2>&1
  rm -rf "$work"
}
render timer   steepr-phone-timer   416,888  2 &
render lock    steepr-phone-lock    416,888  2 &
render taste   steepr-phone-taste   416,888  2 &
render library steepr-phone-library 416,888  2 &
render watch   steepr-watch         526,1040 1.5 &
wait
