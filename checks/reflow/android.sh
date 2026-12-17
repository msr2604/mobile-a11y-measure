#!/usr/bin/env bash
# Reflow check: at the default and largest Display size, log the space the app gets
# in portrait and landscape, with a screenshot of each.
# Usage: checks/reflow/android.sh <run-folder>     (build first: checks/reflow/build.sh)
# Writes <run-folder>/android-reflow.jsonl + PNGs. Density and rotation are put back at the end.
# Emulator only: `adb emu rotate` turns it 90 degrees per call
# (settings user_rotation / wm user-rotation did not rotate the API 37 emulator).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
RUN="${1:?usage: android.sh <run-folder>}"
OUT="$RUN/android-reflow.jsonl"
mkdir -p "$RUN"; : > "$OUT"

TURNS=0
turn() { adb emu rotate >/dev/null; TURNS=$(( (TURNS + 1) % 4 )); }
upright() { while [ "$TURNS" -ne 0 ]; do turn; done; }
trap 'dev wm density reset >/dev/null 2>&1 || true; upright' EXIT

wait_boot
SIZE=$(dev wm size | awk -F': ' '/Physical size/{print $2}')
DENS=$(dev wm density | awk -F': ' '/Physical density/{print $2}')
MAXDENS=$(max_density "${SIZE%x*}" "${SIZE#*x}" "$DENS")
adb install -r "$HERE/build/reflow.apk" >/dev/null

for label in default largest; do
  if [ "$label" = largest ]; then dev wm density "$MAXDENS"; else dev wm density reset; fi
  for orient in portrait landscape; do
    adb shell am force-stop measure.reflow
    if [ "$orient" = landscape ]; then turn; else upright; fi
    sleep 3
    line=$(launch_and_read measure.reflow RFCHECK) || die "FAILED: no report for $label $orient"
    echo "{\"setting\":\"$label\",${line#\{}" >> "$OUT"; echo "$label $orient -> $line"
    sleep 2
    adb exec-out screencap -p > "$RUN/android-reflow-$label-$orient.png"
  done
done
adb shell am force-stop measure.reflow
