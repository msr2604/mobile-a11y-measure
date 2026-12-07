#!/usr/bin/env bash
# Install the font-scale check app, open it at each Settings font-size step,
# and save what it logs. Usage: checks/fontscale/android.sh <run-folder>
set -euo pipefail
RUN=${1:?run folder}
APK="$(cd "$(dirname "$0")" && pwd)/build/fontscale.apk"
PKG=measure.fontscale
OUT="$RUN/android-fontscale.jsonl"
mkdir -p "$RUN"; : > "$OUT"
reset() { adb shell settings put system font_scale 1.0 >/dev/null 2>&1 || true; }
trap reset EXIT
adb wait-for-device
until [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 2; done
adb install -r "$APK" >/dev/null
for s in 0.85 1.0 1.15 1.3 1.5 1.8 2.0; do
  adb shell am force-stop "$PKG"
  adb shell settings put system font_scale "$s"
  sleep 2
  adb logcat -c
  adb shell am start -W -n "$PKG/.MainActivity" >/dev/null
  line=""
  for _ in $(seq 1 15); do
    line=$(adb logcat -d -s FSCHECK:I | grep -o '{.*}' | tail -1 || true)
    [ -n "$line" ] && break; sleep 1
  done
  [ -n "$line" ] || { echo "no report at $s" >&2; exit 1; }
  echo "$line" >> "$OUT"; echo "$s -> $line"
done
adb shell am force-stop "$PKG"
