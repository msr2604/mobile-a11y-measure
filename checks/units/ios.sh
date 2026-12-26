#!/usr/bin/env bash
# Units check, iOS side.
# Opens page.html in Safari on an iOS Simulator at several Dynamic Type sizes.
# The page reports what it measures; this script saves the OS side (device type,
# screen px) and a screenshot for each size. Dynamic Type is put back to "large".
#
# Usage: checks/units/ios.sh <run-folder>
#   IOS_DEVICE=<Simulator name or UDID> picks the Simulator (default: the booted one).
#   Writes <run-folder>/web-reports.jsonl, ios-native.jsonl and ios-*.png.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
[ $# -eq 1 ] || usage "checks/units/ios.sh <run-folder>"
RUN=$1
REPORTS="$RUN/web-reports.jsonl"
NATIVE="$RUN/ios-native.jsonl"
mkdir -p "$RUN"

read -r DEV TYPE RUNTIME < <(sim_lookup "$(ios_device)")    # e.g. UDID "iPhone-17" "iOS-27-2"
xcrun simctl bootstatus "$DEV" -b >/dev/null
trap 'xcrun simctl ui "$DEV" content_size large || true; stop_server; rm -f "$NATIVE.tmp"' EXIT
start_server "$REPORTS"
: > "$NATIVE.tmp"   # becomes ios-native.jsonl only when every size worked

measure() { # dynamic-type-size
  local size=$1 label="ios-$1"
  local url="http://localhost:$PORT/units/page.html?label=$label"
  xcrun simctl terminate "$DEV" com.apple.mobilesafari 2>/dev/null || true
  xcrun simctl ui "$DEV" content_size "$size"
  sleep 3
  # Check Dynamic Type really changed before measuring.
  local got; got=$(xcrun simctl ui "$DEV" content_size | tr '[:upper:]' '[:lower:]')   # simctl prints "extra-Small"
  [ "$got" = "$size" ] || die "FAILED: $label (wanted $size, got $got)"
  local seen; seen=$(lines "$REPORTS")
  xcrun simctl openurl "$DEV" "$url"
  if ! wait_for_report "$REPORTS" "$label" "$seen"; then
    echo "no report for $label, retrying once" >&2
    xcrun simctl openurl "$DEV" "$url"
    wait_for_report "$REPORTS" "$label" "$seen" || die "FAILED: $label sent no report"
  fi
  sleep 1   # let Safari finish painting before the screenshot
  local png="$RUN/$label.png"
  xcrun simctl io "$DEV" screenshot "$png" >/dev/null 2>&1
  local w h
  w=$(sips -g pixelWidth "$png" | awk '/pixelWidth/{print $2}')
  h=$(sips -g pixelHeight "$png" | awk '/pixelHeight/{print $2}')
  json_row label "$label" deviceType "$TYPE" runtime "$RUNTIME" widthPx "$w" heightPx "$h" \
    dynamicType "$size" >> "$NATIVE.tmp"
  echo "done $label"
}

for size in extra-small large extra-extra-extra-large accessibility-extra-extra-extra-large; do
  measure "$size"
done
xcrun simctl terminate "$DEV" com.apple.mobilesafari 2>/dev/null || true
mv "$NATIVE.tmp" "$NATIVE"
save_ios_device "$RUN" "$TYPE" "$RUNTIME" Simulator
