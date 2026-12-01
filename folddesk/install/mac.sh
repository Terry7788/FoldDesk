#!/bin/bash
# FoldDesk: get a Mac ready to be controlled from the phone.
#
#   curl -fsSL https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk/folddesk/install/mac.sh | bash
#
# What it does, in order, asking before each optional part:
#   1. Installs the official RustDesk app if it is missing (downloaded from RustDesk's own GitHub releases,
#      signature checked) and opens it.
#   2. Optional: installs the FoldDesk screen helper ("no black bars"). It is built on this Mac from the source in
#      this repository and protected by a key. Read folddesk/docs/SCREEN-HELPER.md and SECURITY.md first.
#
#   mac.sh --remove-helper     stop and delete the screen helper
#
# It never asks for your password, never uses sudo, and sends nothing anywhere.
set -euo pipefail

# Everything is inside main(), run on the last line: a download cut off half way then does nothing at all,
# and nothing the script starts can swallow part of the script when it is piped into bash.
main() {

REPO_RAW="https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk"
LABEL="io.github.terry7788.folddesk.vdisplay"
HELPER_DIR="$HOME/Library/Application Support/folddesk-vdisplay"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$HOME/Library/Logs/folddesk-vdisplay.log"
PORT=21120

step() { printf '\n\033[1m%s\033[0m\n' "$*"; }
# Questions are read from the terminal, so they work when the script is piped in.
# FOLDDESK_HELPER=yes or =no answers the helper question in advance (for set-ups with nobody at the keyboard).
ask() {
  local answer="${FOLDDESK_HELPER:-}"
  if [ -z "$answer" ] && [ -r /dev/tty ]; then read -r -p "$1 [y/N] " answer < /dev/tty || answer=n; fi
  [[ "$answer" =~ ^[Yy] ]]
}

[ "$(uname)" = Darwin ] || { echo "This script is for macOS."; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "Run this as your normal user, without sudo."; exit 1; }

remove_helper() {
  launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
  rm -f "$PLIST"
  rm -rf "$HELPER_DIR"
  echo "The screen helper is removed."
}
if [ "${1:-}" = "--remove-helper" ]; then remove_helper; exit 0; fi

# ── 1. RustDesk ──────────────────────────────────────────────────────────────
step "1. RustDesk"
if [ -d /Applications/RustDesk.app ]; then
  echo "RustDesk is already installed."
else
  case "$(uname -m)" in arm64) arch=aarch64 ;; *) arch=x86_64 ;; esac
  echo "Finding the latest RustDesk for this Mac ($arch)..."
  url=$(curl -fsSL https://api.github.com/repos/rustdesk/rustdesk/releases/latest \
        | grep -o "https://github.com/rustdesk/rustdesk/releases/download/[^\"]*-$arch\\.dmg" | head -1)
  [ -n "$url" ] || { echo "Could not find the download. Install RustDesk from https://rustdesk.com and run this again."; exit 1; }
  tmp=$(mktemp -d); mount="$tmp/mount"
  cleanup() { hdiutil detach "$mount" -quiet 2>/dev/null || true; rm -rf "$tmp"; }
  trap cleanup EXIT
  echo "Downloading $url"
  curl -fL --progress-bar -o "$tmp/rustdesk.dmg" "$url"
  mkdir "$mount"
  hdiutil attach "$tmp/rustdesk.dmg" -nobrowse -readonly -quiet -mountpoint "$mount"
  app=$(find "$mount" -maxdepth 1 -name '*.app' | head -1)
  [ -n "$app" ] || { echo "The download did not contain an app."; exit 1; }
  # Refuse an app whose signature is broken or was altered on the way.
  codesign --verify --deep --strict "$app" || { echo "RustDesk's signature did not verify. Nothing was installed."; exit 1; }
  cp -R "$app" /Applications/
  cleanup; trap - EXIT
  echo "RustDesk is installed in Applications."
fi
open -a RustDesk || true
cat <<'TXT'

RustDesk is open. In it, once:
  - Allow "Screen Recording" and "Accessibility" when it asks (System Settings opens for you).
    Without them the phone sees a black picture or cannot type.
  - Settings > Security: unlock, then set a permanent password. Use a long one nobody could guess.
  - Note the ID shown on RustDesk's main window. That ID and the password are what you type into FoldDesk.
TXT

# ── 2. Screen helper (optional) ──────────────────────────────────────────────
step "2. Optional: no black bars"
cat <<'TXT'
FoldDesk can ask this Mac to reshape its screen to fit the phone. That needs a small helper running here.
Only install it if ALL of these are true:
  - The phone and this Mac are on the same Wi-Fi, or joined by a private network such as Tailscale.
    (It cannot work over the open internet.)
  - You accept that the screen blinks and windows rearrange each time the size changes.
  - You have read folddesk/docs/SCREEN-HELPER.md and SECURITY.md in the FoldDesk repository.
The helper is protected by a key that this script makes and shows you.
TXT
if ! ask "Install the screen helper?"; then
  echo "Skipped. Run this script again any time to add it."
  exit 0
fi
if lsof -nP -iTCP:$PORT -sTCP:LISTEN >/dev/null 2>&1; then
  echo "Something is already listening on port $PORT (probably the helper). Nothing changed."
  exit 0
fi
if ! xcode-select -p >/dev/null 2>&1; then
  echo "Apple's command line tools are needed to build the helper. A window will offer to install them."
  echo "When that has finished, run this script again."
  xcode-select --install || true
  exit 0
fi
case "$HOME" in *[\&\<\>]*) echo "Your home folder's path has a character this script cannot handle."; exit 1 ;; esac
mkdir -p "$HELPER_DIR" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
echo "Getting the helper's source..."
curl -fsSL -o "$HELPER_DIR/vdisplay.m" "$REPO_RAW/folddesk/vdisplay/vdisplay.m"
echo "Building it..."
clang -fobjc-arc -Wall -O2 -framework Cocoa -framework CoreGraphics -o "$HELPER_DIR/vdisplay" "$HELPER_DIR/vdisplay.m"
# The key the phone must send. Kept from an earlier install, so the phone need not be told again.
KEY_FILE="$HELPER_DIR/key"
if [ ! -s "$KEY_FILE" ]; then
  # No look-alike characters (0/o, 1/l/i): it is typed on a phone.
  key=""
  while [ ${#key} -lt 8 ]; do
    # A fixed amount of random data, so that no command in the pipe is cut off early (which "pipefail" treats
    # as a failure).
    key=$(head -c 512 /dev/urandom | LC_ALL=C tr -dc 'abcdefghjkmnpqrstuvwxyz23456789' | cut -c1-8)
  done
  (umask 077; printf '%s' "$key" > "$KEY_FILE")
fi
chmod 600 "$KEY_FILE"
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array>
    <string>$HELPER_DIR/vdisplay</string><string>--key-file</string><string>$KEY_FILE</string>
  </array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>60</integer>
  <key>LimitLoadToSessionType</key><string>Aqua</string>
  <key>StandardOutPath</key><string>$LOG</string>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict></plist>
PLIST
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
# launchd needs a moment to let go of a job that was just stopped; starting it too soon is refused.
started=no
for _ in 1 2 3 4 5 6; do
  if launchctl bootstrap "gui/$(id -u)" "$PLIST" 2>/dev/null; then started=yes; break; fi
  sleep 2
done
[ "$started" = yes ] || { echo "macOS would not start the helper. Log out and in again, then run this script once more."; exit 1; }
sleep 3
if curl -fsS -m 3 "http://127.0.0.1:$PORT/?k=$(cat "$KEY_FILE")" >/dev/null; then
  step "The screen helper is running"
  for nic in en0 en1; do
    ip=$(ipconfig getifaddr "$nic" 2>/dev/null || true)
    [ -n "$ip" ] && echo "  Address (same Wi-Fi or network):  $ip"
  done
  ts=$( (command -v tailscale >/dev/null && tailscale ip -4 2>/dev/null | head -1) || true)
  [ -n "$ts" ] && echo "  Address (Tailscale):              $ts"
  echo "  Key:                              $(cat "$KEY_FILE")"
  echo
  echo "On the phone: connect in FoldDesk, tap ... > Fit computer screen to phone, type an address and the key."
  echo "To remove the helper later:"
  echo "  curl -fsSL $REPO_RAW/folddesk/install/mac.sh | bash -s -- --remove-helper"
else
  echo "The helper did not start. See $LOG"
  exit 1
fi
}

main "$@" < /dev/null
