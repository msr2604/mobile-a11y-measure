#!/usr/bin/env bash
# Units check, Android side.
# Opens page.html in Chrome under several Display size and font scale settings.
# The page sends its own measurements to tools/serve.py; this script saves the
# native side (screen px, density) and a screenshot for each setting.
# All settings are put back at the end.
#
# Usage: checks/units/android.sh <run-folder> [port]
#   tools/serve.py must already be running and writing to <run-folder>/web-reports.jsonl.
#   With more than one device connected, set ANDROID_SERIAL (e.g. emulator-5554).
set -euo pipefail
RUN="${1:?usage: android.sh <run-folder> [port]}"
PORT="${2:-8791}"
ADB="${ADB:-$HOME/Library/Android/sdk/platform-tools/adb}"   # adb reads ANDROID_SERIAL itself
REPORTS="$RUN/web-reports.jsonl"
NATIVE="$RUN/android-native.jsonl"
mkdir -p "$RUN"

dev() { "$ADB" shell "$@" | tr -d '\r'; }

# Waits until the page has sent a report for this label (up to 30 s).
wait_for_report() {
  for _ in $(seq 1 30); do
    grep -q "\"label\": \"$1\"" "$REPORTS" 2>/dev/null && return 0
    sleep 1
  done
  return 1
}

# Physical values, before any override
SIZE=$(dev wm size | awk -F': ' '/Physical size/{print $2}')       # e.g. 1080x2400
WPX=${SIZE%x*}; HPX=${SIZE#*x}
DENS=$(dev wm density | awk -F': ' '/Physical density/{print $2}')  # e.g. 420
# Largest Display size Android offers keeps the smallest screen width at 320 dp
# (it is also capped at 1.5x the default density, which is never the limit on phones).
MAXDENS=$(( WPX * 160 / 320 ))
MAXDENS=$(( MAXDENS < DENS * 3 / 2 ? MAXDENS : DENS * 3 / 2 ))

SDK=$(dev getprop ro.build.version.sdk)
MODEL=$(dev getprop ro.product.model)
CHROME=$(dev dumpsys package com.android.chrome | awk -F= '/versionName/ && !v {v=$2} END {print v}')

reset() { dev wm density reset >/dev/null; dev settings put system font_scale 1.0; }
trap reset EXIT

measure() { # label density font_scale
  local label=$1 dens=$2 fs=$3
  # Stop Chrome first, so a reload caused by the setting change can't report under an old label.
  dev am force-stop com.android.chrome
  dev wm density "$dens" >/dev/null
  dev settings put system font_scale "$fs"
  sleep 3
  local url="http://10.0.2.2:$PORT/units/page.html?label=$label"
  dev am start -a android.intent.action.VIEW -d "$url" com.android.chrome >/dev/null
  if ! wait_for_report "$label"; then
    echo "no report for $label, retrying once"
    dev am force-stop com.android.chrome
    dev am start -a android.intent.action.VIEW -d "$url" com.android.chrome >/dev/null
    wait_for_report "$label" || { echo "FAILED: $label"; return 1; }
  fi
  "$ADB" exec-out screencap -p > "$RUN/android-$label.png"
  printf '{"label":"%s","model":"%s","sdk":%s,"chrome":"%s","widthPx":%s,"heightPx":%s,"physicalDensityDpi":%s,"densityDpi":%s,"fontScale":%s}\n' \
    "$label" "$MODEL" "$SDK" "$CHROME" "$WPX" "$HPX" "$DENS" "$dens" "$fs" >> "$NATIVE"
  echo "done $label"
}

measure default          "$DENS"    1.0
measure font130          "$DENS"    1.3
measure font200          "$DENS"    2.0
measure displaymax       "$MAXDENS" 1.0
measure displaymax-f200  "$MAXDENS" 2.0
