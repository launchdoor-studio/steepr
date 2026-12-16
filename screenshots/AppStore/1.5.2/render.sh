#!/bin/sh
# Renders every composed screenshot in design/set.html into final/.
cd "$(dirname "$0")"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
render() {
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
    --force-device-scale-factor=1 --window-size=1284,2778 --virtual-time-budget=3000 \
    --screenshot="$PWD/final/$2.png" "file://$PWD/design/set.html?shot=$1" >/dev/null 2>&1
  sips -s format png --deleteColorManagementProperties "final/$2.png" >/dev/null 2>&1
}
render quick   01-matcha-to-chai
render timer   03-clear-countdown
render live    04-stays-in-view
render widgets 05-widgets
render library 06-tea-library
render learn   07-learns-your-steep
render journal 08-make-the-next-cup-yours
render pro     09-steepr-pro
