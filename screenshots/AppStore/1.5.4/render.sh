#!/bin/sh
# Renders the localized screenshots into final/<locale>/, one locale's five at a time.
cd "$(dirname "$0")" || exit 1
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
render() {
  out="final/$1/$3.png"
  profile="$(mktemp -d)"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files --user-data-dir="$profile" \
    --force-device-scale-factor=1 --window-size=1284,2778 --virtual-time-budget=3000 \
    --screenshot="$PWD/$out" "file://$PWD/design/set.html?lang=$1&shot=$2" >/dev/null 2>&1 || echo "failed: $out"
  sips -s format png --deleteColorManagementProperties "$out" >/dev/null 2>&1
  rm -rf "$profile"
}
for locale in ja zh-Hans fr-FR; do
  mkdir -p "final/$locale"
  render "$locale" timer   01-timer &
  render "$locale" taste   02-taste &
  render "$locale" lock    03-lock-screen &
  render "$locale" watch   04-watch &
  render "$locale" library 05-library &
  wait
done
