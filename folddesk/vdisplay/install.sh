#!/bin/bash
# Build the virtual screen helper and (re)start it as a background job for your user.
# The Mac's screen blinks once when the job starts or stops.
#   ./install.sh          build and start
#   ./install.sh remove   stop and remove everything
# Needs Apple's command line tools (xcode-select --install).
set -euo pipefail
cd "$(dirname "$0")"
LABEL=io.github.terry7788.folddesk.vdisplay
DIR="$HOME/Library/Application Support/folddesk-vdisplay"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
if [ "${1:-}" = remove ]; then rm -f "$PLIST"; rm -rf "$DIR"; echo removed; exit 0; fi
mkdir -p "$DIR" "$HOME/Library/Logs"
clang -fobjc-arc -Wall -O2 -framework Cocoa -framework CoreGraphics -o "$DIR/vdisplay" vdisplay.m
cat > "$PLIST" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$DIR/vdisplay</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>60</integer>
  <key>LimitLoadToSessionType</key><string>Aqua</string>
  <key>StandardOutPath</key><string>$HOME/Library/Logs/folddesk-vdisplay.log</string>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/folddesk-vdisplay.log</string>
</dict></plist>
P
sleep 1
launchctl bootstrap "gui/$(id -u)" "$PLIST"
sleep 3
curl -s -m 3 http://127.0.0.1:21120/ && echo "vdisplay is running"
