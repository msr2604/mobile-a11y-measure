#!/usr/bin/env bash
# Units check, Android side.
# Opens page.html in Chrome under several Display size and Font size settings.
# The page reports what it measures; this script saves the OS side (screen px,
# density) and a screenshot for each setting. All settings are put back at the end.
#
# Usage: checks/units/android.sh <run-folder>
#   Writes <run-folder>/web-reports.jsonl, android-native.jsonl and android-*.png.
#   Open Chrome once by hand first, so its welcome screen is out of the way.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
[ $# -eq 1 ] || usage "checks/units/android.sh <run-folder>"
RUN=$1
REPORTS="$RUN/web-reports.jsonl"
NATIVE="$RUN/android-native.jsonl"
mkdir -p "$RUN"

wait_boot
trap 'reset_display; stop_server; rm -f "$NATIVE.tmp"' EXIT
start_server "$REPORTS"
: > "$NATIVE.tmp"   # becomes android-native.jsonl only when every setting worked

# Physical values, before any override
SIZE=$(dev wm size | awk -F': ' '/Physical size/{print $2}')       # e.g. 1080x2400
WPX=${SIZE%x*}; HPX=${SIZE#*x}
DENS=$(dev wm density | awk -F': ' '/Physical density/{print $2}')  # e.g. 420
MAXDENS=$(max_density "$WPX" "$HPX" "$DENS")                        # largest Display size step
read -r MODEL SDK BUILD < <(device_info)
CHROME=$(dev dumpsys package com.android.chrome | awk -F= '/versionName/ && !v {v=$2} END {print v}')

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
    die "FAILED: $label (wanted density $dens font_scale $fs, got $got_dens $got_fs)"
  fi
  local seen; seen=$(lines "$REPORTS")
  local url="http://10.0.2.2:$PORT/units/page.html?label=$label"
  dev am start -a android.intent.action.VIEW -d "$url" com.android.chrome >/dev/null
  if ! wait_for_report "$REPORTS" "$label" "$seen"; then
    echo "no report for $label, retrying once" >&2
    dev am force-stop com.android.chrome
    dev am start -a android.intent.action.VIEW -d "$url" com.android.chrome >/dev/null
    wait_for_report "$REPORTS" "$label" "$seen" \
      || die "FAILED: $label sent no report (is Chrome showing its welcome screen?)"
  fi
  adb exec-out screencap -p > "$RUN/android-$label.png"
  json_row label "$label" model "$MODEL" sdk "$SDK" build "$BUILD" chrome "$CHROME" widthPx "$WPX" \
    heightPx "$HPX" physicalDensityDpi "$DENS" densityDpi "$dens" fontScale "$fs" >> "$NATIVE.tmp"
  echo "done $label"
}

measure default          "$DENS"    1.0
measure font130          "$DENS"    1.3
measure font200          "$DENS"    2.0
measure displaymax       "$MAXDENS" 1.0
measure displaymax-f200  "$MAXDENS" 2.0
dev am force-stop com.android.chrome
mv "$NATIVE.tmp" "$NATIVE"
