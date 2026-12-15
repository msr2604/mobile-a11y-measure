#!/usr/bin/env bash
# At the default and largest Display size steps, log the space the app gets in portrait and landscape.
# Usage: checks/reflow/android.sh <run-folder> <largest-density-dpi>
set -euo pipefail
RUN=${1:?run folder}; DENSITY=${2:?largest density, e.g. 540}
APK="$(cd "$(dirname "$0")" && pwd)/build/reflow.apk"
PKG=measure.reflow
OUT="$RUN/android-reflow.jsonl"
mkdir -p "$RUN"; : > "$OUT"
# Emulator only: `adb emu rotate` turns the device 90 degrees per call.
# (settings user_rotation / wm user-rotation did not rotate the API 37 emulator.)
TURNS=0
turn() { adb emu rotate >/dev/null; TURNS=$(( (TURNS + 1) % 4 )); }
reset() {
  adb shell wm density reset >/dev/null 2>&1 || true
  while [ "$TURNS" -ne 0 ]; do turn; done
}
trap reset EXIT
adb wait-for-device
until [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 2; done
adb install -r "$APK" >/dev/null
for label in default largest; do
  if [ "$label" = largest ]; then adb shell wm density "$DENSITY"; else adb shell wm density reset; fi
  for orient in portrait landscape; do
    adb shell am force-stop "$PKG"
    if [ "$orient" = landscape ]; then turn; else while [ "$TURNS" -ne 0 ]; do turn; done; fi
    sleep 3
    adb logcat -c
    adb shell am start -W -n "$PKG/.MainActivity" >/dev/null
    line=""
    for _ in $(seq 1 15); do
      line=$(adb logcat -d -s RFCHECK:I | grep -o '{.*}' | tail -1 || true)
      [ -n "$line" ] && break; sleep 1
    done
    [ -n "$line" ] || { echo "no report for $label $orient" >&2; exit 1; }
    echo "{\"setting\":\"$label\",${line#\{}" >> "$OUT"; echo "$label $orient -> $line"
    sleep 2
    adb exec-out screencap -p > "$RUN/android-reflow-$label-$orient.png"
  done
done
adb shell am force-stop "$PKG"
