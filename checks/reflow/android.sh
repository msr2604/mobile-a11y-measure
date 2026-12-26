#!/usr/bin/env bash
# Reflow check: at the default and largest Display size, log the space an app gets
# in portrait and landscape, with a screenshot of each.
#
# Usage: checks/reflow/android.sh <run-folder>
#   Builds and installs android-app/, writes <run-folder>/android-reflow.jsonl and PNGs.
#   Display size and rotation are put back and the app removed at the end.
# Emulator only: `adb emu rotate` turns it 90 degrees per call
# (settings user_rotation / wm user-rotation did not rotate the API 37 emulator).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
[ $# -eq 1 ] || usage "checks/reflow/android.sh <run-folder>"
RUN=$1
OUT="$RUN/android-reflow.jsonl"
mkdir -p "$RUN"

TURNS=0
turn() { adb emu rotate >/dev/null; TURNS=$(( (TURNS + 1) % 4 )); }
upright() { while [ "$TURNS" -ne 0 ]; do turn; done; }
wait_boot
trap 'reset_display; upright; adb uninstall measure.reflow >/dev/null 2>&1 || true; rm -f "$OUT.tmp"' EXIT

SIZE=$(dev wm size | awk -F': ' '/Physical size/{print $2}')
DENS=$(dev wm density | awk -F': ' '/Physical density/{print $2}')
MAXDENS=$(max_density "${SIZE%x*}" "${SIZE#*x}" "$DENS")
NAV=$(dev settings get secure navigation_mode)   # 2 = gesture navigation, 0 = three buttons
install_app "$HERE" reflow
: > "$OUT.tmp"

for label in default largest; do
  if [ "$label" = largest ]; then dens=$MAXDENS; dev wm density "$dens"; else dens=$DENS; dev wm density reset; fi
  for orient in portrait landscape; do
    dev am force-stop measure.reflow
    if [ "$orient" = landscape ]; then turn; else upright; fi
    sleep 3
    line=$(launch_and_read measure.reflow RFCHECK) || die "FAILED: no report for $label $orient"
    # The app logs the orientation and density it really got; stop if they aren't the ones just set.
    case "$line" in
      *"\"orientation\":\"$orient\",\"densityDpi\":$dens,"*) ;;
      *) die "FAILED: wanted $orient at $dens dpi, app got $line" ;;
    esac
    echo "{\"setting\":\"$label\",\"navigationMode\":$NAV,${line#\{}" >> "$OUT.tmp"; echo "$label $orient -> $line"
    sleep 2
    adb exec-out screencap -p > "$RUN/android-reflow-$label-$orient.png"
  done
done
mv "$OUT.tmp" "$OUT"
save_android_device "$RUN"
