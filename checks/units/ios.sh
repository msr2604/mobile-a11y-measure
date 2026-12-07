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
DEV="${1:?usage: ios.sh <simulator> <run-folder> [port]}"
RUN="${2:?usage: ios.sh <simulator> <run-folder> [port]}"
PORT="${3:-8791}"
REPORTS="$RUN/web-reports.jsonl"
NATIVE="$RUN/ios-native.jsonl"
mkdir -p "$RUN"

xcrun simctl bootstatus "$DEV" -b >/dev/null
trap 'xcrun simctl ui "$DEV" content_size large' EXIT

# Device type and OS of the simulator, e.g. "iPhone-18-Pro" "iOS-27-2"
read -r TYPE RUNTIME < <(xcrun simctl list devices -j | python3 -I -c '
import json, sys
dev = sys.argv[1]
for rt, ds in json.load(sys.stdin)["devices"].items():
    for d in ds:
        if dev in (d["name"], d["udid"]):
            print(d["deviceTypeIdentifier"].rsplit(".", 1)[-1], rt.rsplit(".", 1)[-1])
' "$DEV")

# Waits until the page has sent a report for this label (up to 30 s).
wait_for_report() {
  for _ in $(seq 1 30); do
    grep -q "\"label\": \"$1\"" "$REPORTS" 2>/dev/null && return 0
    sleep 1
  done
  return 1
}

measure() { # dynamic-type-size
  local size=$1 label="ios-$1"
  local url="http://localhost:$PORT/units/page.html?label=$label"
  xcrun simctl terminate "$DEV" com.apple.mobilesafari 2>/dev/null || true
  xcrun simctl ui "$DEV" content_size "$size"
  sleep 3
  xcrun simctl openurl "$DEV" "$url"
  if ! wait_for_report "$label"; then
    echo "no report for $label, retrying once"
    xcrun simctl openurl "$DEV" "$url"
    wait_for_report "$label" || { echo "FAILED: $label"; return 1; }
  fi
  sleep 1   # let Safari finish painting before the screenshot
  local png="$RUN/$label.png"
  xcrun simctl io "$DEV" screenshot "$png" >/dev/null 2>&1
  local w h
  w=$(sips -g pixelWidth "$png" | awk '/pixelWidth/{print $2}')
  h=$(sips -g pixelHeight "$png" | awk '/pixelHeight/{print $2}')
  printf '{"label":"%s","deviceType":"%s","runtime":"%s","widthPx":%s,"heightPx":%s,"dynamicType":"%s"}\n' \
    "$label" "$TYPE" "$RUNTIME" "$w" "$h" "$size" >> "$NATIVE"
  echo "done $label"
}

for size in extra-small large extra-extra-extra-large accessibility-extra-extra-extra-large; do
  measure "$size"
done
