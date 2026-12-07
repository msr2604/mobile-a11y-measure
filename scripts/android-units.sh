#!/usr/bin/env bash
# Opens web/units.html in Chrome on a running Android emulator under several
# Display size (density) and font scale settings. The page POSTs its own
# measurements to scripts/serve.py; this script records the native side
# (screen px, density) in results/android-native.jsonl. Settings are reset at the end.
#
# Usage: scripts/android-units.sh [port]   (serve.py must be running)
set -euo pipefail
ADB="${ADB:-$HOME/Library/Android/sdk/platform-tools/adb}"
PORT="${1:-8765}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/results/android-native.jsonl"
mkdir -p "$ROOT/results"

sh() { "$ADB" shell "$@" | tr -d '\r'; }

# Physical values (before any override)
SIZE=$(sh wm size | awk -F': ' '/Physical size/{print $2}')     # e.g. 1080x2400
WPX=${SIZE%x*}; HPX=${SIZE#*x}
DENS=$(sh wm density | awk -F': ' '/Physical density/{print $2}') # e.g. 420
# Largest Display size Android allows keeps the smallest width >= 320 dp.
MAXDENS=$(( WPX * 160 / 320 ))

cleanup() { sh wm density reset >/dev/null; sh settings put system font_scale 1.0; }
trap cleanup EXIT

run() { # label density font_scale
  local label=$1 dens=$2 fs=$3
  # Stop Chrome before changing settings, so a config-change reload can't
  # report the new settings under the previous label.
  sh am force-stop com.android.chrome
  sh wm density "$dens" >/dev/null
  sh settings put system font_scale "$fs"
  sleep 3
  sh am start -a android.intent.action.VIEW \
    -d "http://10.0.2.2:$PORT/units.html?label=$label" com.android.chrome >/dev/null
  sleep 8
  "$ADB" exec-out screencap -p > "$ROOT/results/android-$label.png"
  local sdk model chrome
  sdk=$(sh getprop ro.build.version.sdk); model=$(sh getprop ro.product.model)
  chrome=$(sh dumpsys package com.android.chrome | awk -F= '/versionName/ && !v {v=$2} END {print v}')
  printf '{"label":"%s","model":"%s","sdk":%s,"chrome":"%s","widthPx":%s,"heightPx":%s,"physicalDensityDpi":%s,"densityDpi":%s,"density":%s,"widthDp":%s,"fontScale":%s}\n' \
    "$label" "$model" "$sdk" "$chrome" "$WPX" "$HPX" "$DENS" "$dens" \
    "$(echo "scale=4; $dens/160" | bc)" "$(echo "scale=2; $WPX*160/$dens" | bc)" "$fs" >> "$OUT"
  echo "done $label"
}

run default        "$DENS"    1.0
run font130        "$DENS"    1.3
run font200        "$DENS"    2.0
run displaymax     "$MAXDENS" 1.0
run displaymax-f200 "$MAXDENS" 2.0
