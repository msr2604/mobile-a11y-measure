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
# shellcheck source=../../lib/android.sh
. "$(dirname "$0")/../../lib/android.sh"
RUN="${1:?usage: android.sh <run-folder> [port]}"
PORT="${2:-8791}"
REPORTS="$RUN/web-reports.jsonl"
NATIVE="$RUN/android-native.jsonl"
mkdir -p "$RUN"
: > "$NATIVE"   # one row per setting per run; summarize.py reads this file


# Physical values, before any override
SIZE=$(dev wm size | awk -F': ' '/Physical size/{print $2}')       # e.g. 1080x2400
WPX=${SIZE%x*}; HPX=${SIZE#*x}
DENS=$(dev wm density | awk -F': ' '/Physical density/{print $2}')  # e.g. 420
MAXDENS=$(max_density "$WPX" "$HPX" "$DENS")                        # largest Display size step

SDK=$(dev getprop ro.build.version.sdk)
MODEL=$(dev getprop ro.product.model)
CHROME=$(dev dumpsys package com.android.chrome | awk -F= '/versionName/ && !v {v=$2} END {print v}')

trap 'dev wm density reset >/dev/null; dev settings put system font_scale 1.0' EXIT
wait_boot

measure() { # label density font_scale
  local label=$1 dens=$2 fs=$3
  # Stop Chrome first, so a reload caused by the setting change can't report under an old label.
  dev am force-stop com.android.chrome
  dev wm density "$dens" >/dev/null
  dev settings put system font_scale "$fs"
  sleep 3
  # Check the settings really applied before measuring.
  local got_fs got_dens
  got_fs=$(dev settings get system font_scale)
  got_dens=$(dev wm density | awk -F': ' '/Override density/{print $2}')
  got_dens=${got_dens:-$DENS}
  if [ "$got_dens" != "$dens" ] || ! awk -v a="$got_fs" -v b="$fs" 'BEGIN{exit !(a+0==b+0)}'; then
    echo "FAILED: $label (wanted density $dens font_scale $fs, got $got_dens $got_fs)" >&2; return 1
  fi
  local seen; seen=$(lines "$REPORTS")
  local url="http://10.0.2.2:$PORT/units/page.html?label=$label"
  dev am start -a android.intent.action.VIEW -d "$url" com.android.chrome >/dev/null
  if ! wait_for_report "$REPORTS" "$label" "$seen"; then
    echo "no report for $label, retrying once" >&2
    dev am force-stop com.android.chrome
    dev am start -a android.intent.action.VIEW -d "$url" com.android.chrome >/dev/null
    wait_for_report "$REPORTS" "$label" "$seen" || { echo "FAILED: $label" >&2; return 1; }
  fi
  "$ADB" exec-out screencap -p > "$RUN/android-$label.png"
  json_row label "$label" model "$MODEL" sdk "$SDK" chrome "$CHROME" widthPx "$WPX" heightPx "$HPX" \
    physicalDensityDpi "$DENS" densityDpi "$dens" fontScale "$fs" >> "$NATIVE"
  echo "done $label"
}

measure default          "$DENS"    1.0
measure font130          "$DENS"    1.3
measure font200          "$DENS"    2.0
measure displaymax       "$MAXDENS" 1.0
measure displaymax-f200  "$MAXDENS" 2.0
