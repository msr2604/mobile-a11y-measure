#!/usr/bin/env bash
# Units check, iOS side.
# Opens page.html in Safari on an iOS Simulator at several Dynamic Type sizes.
# The page sends its own measurements to tools/serve.py; this script saves the
# native side (device type, screen px) and a screenshot for each setting.
# Dynamic Type is put back to the default ("large") at the end.
#
# Usage: checks/units/ios.sh <simulator name or UDID> <run-folder> [port]
#   tools/serve.py must already be running and writing to <run-folder>/web-reports.jsonl.
set -euo pipefail
# shellcheck source=../../lib/ios.sh
. "$(dirname "$0")/../../lib/ios.sh"
DEV="${1:?usage: ios.sh <simulator> <run-folder> [port]}"
RUN="${2:?usage: ios.sh <simulator> <run-folder> [port]}"
PORT="${3:-8791}"
REPORTS="$RUN/web-reports.jsonl"
NATIVE="$RUN/ios-native.jsonl"
mkdir -p "$RUN"
: > "$NATIVE"   # one row per setting per run; summarize.py reads this file

read -r DEV TYPE RUNTIME < <(sim_lookup "$DEV")    # name -> UDID, e.g. "iPhone-18-Pro" "iOS-27-2"
xcrun simctl bootstatus "$DEV" -b >/dev/null
trap 'xcrun simctl ui "$DEV" content_size large' EXIT

measure() { # dynamic-type-size
  local size=$1 label="ios-$1"
  local url="http://localhost:$PORT/units/page.html?label=$label"
  xcrun simctl terminate "$DEV" com.apple.mobilesafari 2>/dev/null || true
  xcrun simctl ui "$DEV" content_size "$size"
  sleep 3
  # Check Dynamic Type really changed before measuring.
  local got; got=$(xcrun simctl ui "$DEV" content_size)
  [ "$got" = "$size" ] || { echo "FAILED: $label (wanted $size, got $got)" >&2; return 1; }
  local seen; seen=$(lines "$REPORTS")
  xcrun simctl openurl "$DEV" "$url"
  if ! wait_for_report "$REPORTS" "$label" "$seen"; then
    echo "no report for $label, retrying once" >&2
    xcrun simctl openurl "$DEV" "$url"
    wait_for_report "$REPORTS" "$label" "$seen" || { echo "FAILED: $label" >&2; return 1; }
  fi
  sleep 1   # let Safari finish painting before the screenshot
  local png="$RUN/$label.png"
  xcrun simctl io "$DEV" screenshot "$png" >/dev/null 2>&1
  local w h
  w=$(sips -g pixelWidth "$png" | awk '/pixelWidth/{print $2}')
  h=$(sips -g pixelHeight "$png" | awk '/pixelHeight/{print $2}')
  json_row label "$label" deviceType "$TYPE" runtime "$RUNTIME" widthPx "$w" heightPx "$h" \
    dynamicType "$size" >> "$NATIVE"
  echo "done $label"
}

for size in extra-small large extra-extra-extra-large accessibility-extra-extra-extra-large; do
  measure "$size"
done
