#!/usr/bin/env bash
# Opens web/units.html in Safari on an iOS Simulator at several Dynamic Type
# sizes. The page POSTs its measurements to scripts/serve.py.
# Usage: scripts/ios-units.sh <simulator name or UDID> [port]   (serve.py must be running)
set -euo pipefail
DEV="$1"; PORT="${2:-8765}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/results"

xcrun simctl bootstatus "$DEV" -b >/dev/null
trap 'xcrun simctl ui "$DEV" content_size large' EXIT   # "large" is the iOS default

for size in extra-small large extra-extra-extra-large accessibility-extra-extra-extra-large; do
  xcrun simctl terminate "$DEV" com.apple.mobilesafari 2>/dev/null || true
  xcrun simctl ui "$DEV" content_size "$size"
  sleep 2
  xcrun simctl openurl "$DEV" "http://localhost:$PORT/units.html?label=ios-$size"
  sleep 14
  xcrun simctl io "$DEV" screenshot "$ROOT/results/ios-$size.png" >/dev/null 2>&1
  echo "done $size"
done
