#!/usr/bin/env bash
# Font-scale check: open the app at each Settings font-size step and save what it logs.
# Usage: checks/fontscale/android.sh <run-folder>     (build first: checks/fontscale/build.sh)
# Writes <run-folder>/android-fontscale.jsonl. Font scale is put back to 1.0 at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
RUN="${1:?usage: android.sh <run-folder>}"
OUT="$RUN/android-fontscale.jsonl"
mkdir -p "$RUN"; : > "$OUT"
trap 'dev settings put system font_scale 1.0 >/dev/null 2>&1 || true' EXIT

wait_boot
adb install -r "$HERE/build/fontscale.apk" >/dev/null
for s in 0.85 1.0 1.15 1.3 1.5 1.8 2.0; do
  dev settings put system font_scale "$s"
  sleep 2
  line=$(launch_and_read measure.fontscale FSCHECK) || die "FAILED: no report at font scale $s"
  echo "$line" >> "$OUT"; echo "$s -> $line"
done
adb shell am force-stop measure.fontscale
