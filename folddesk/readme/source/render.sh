#!/bin/bash
# Re-make the readme's pictures from the files in this folder (needs Google Chrome).
#   ./render.sh
# Everything is written one folder up as PNG, at twice the size for sharp text. They are PNG and not SVG on
# purpose: an SVG's text is drawn with the reader's own font, and on Windows that font is wider, which cut off
# the end of the download button.
set -euo pipefail
cd "$(dirname "$0")"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
# shot <file in this folder> <width,height in CSS px>
shot() { "$CHROME" --headless=new --disable-gpu --hide-scrollbars --default-background-color=00000000 \
  --force-device-scale-factor=2 --window-size="$2" --screenshot="$PWD/../${1%.*}.png" "file://$PWD/$1" >/dev/null 2>&1; }
shot hero.html 900,420
shot layouts.html 900,400
shot steps.svg 900,150
shot features.svg 900,270
shot download.svg 460,72
