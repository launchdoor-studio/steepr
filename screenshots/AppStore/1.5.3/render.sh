#!/bin/sh
# Renders every screenshot in design/set.html into final/.
cd "$(dirname "$0")" || exit 1
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
render() {
  profile="$(mktemp -d)"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files --user-data-dir="$profile" \
    --force-device-scale-factor=1 --window-size=1284,2778 --virtual-time-budget=3000 \
    --screenshot="$PWD/final/$2.png" "file://$PWD/design/set.html?shot=$1" >/dev/null 2>&1 || return 1
  sips -s format png --deleteColorManagementProperties "final/$2.png" >/dev/null 2>&1
  rm -rf "$profile"
}
render timer   01-stop-over-steeping
render taste   02-steep-it-longer
render lock    03-without-unlocking
render watch   04-from-your-wrist
render library 05-all-your-teas
