#!/bin/bash
# Re-make the readme's two picture boards from these HTML files (needs Google Chrome).
#   ./render.sh
# hero.png and layouts.png are written one folder up, at twice the size for sharp text.
set -euo pipefail
cd "$(dirname "$0")"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
shot() { "$CHROME" --headless=new --disable-gpu --hide-scrollbars --default-background-color=00000000 \
  --force-device-scale-factor=2 --window-size="$2" --screenshot="$PWD/../$1.png" "file://$PWD/$1.html" >/dev/null 2>&1; }
shot hero 900,420
shot layouts 900,400
