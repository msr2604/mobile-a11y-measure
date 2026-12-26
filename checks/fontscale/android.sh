#!/usr/bin/env bash
# Font-scale check: open the test app at each Font size step and save what it logs.
#
# Usage: checks/fontscale/android.sh <run-folder>
#   Builds and installs android-app/, writes <run-folder>/android-fontscale.jsonl.
#   Font size is put back and the app removed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
[ $# -eq 1 ] || usage "checks/fontscale/android.sh <run-folder>"
OUT="$1/android-fontscale.jsonl"
mkdir -p "$1"

wait_boot
trap 'reset_display; adb uninstall measure.fontscale >/dev/null 2>&1 || true; rm -f "$OUT.tmp"' EXIT
install_app "$HERE" fontscale
: > "$OUT.tmp"
for s in 0.85 1.0 1.15 1.3 1.5 1.8 2.0; do
  dev settings put system font_scale "$s"
  sleep 2
  line=$(launch_and_read measure.fontscale FSCHECK) || die "FAILED: no report at font scale $s"
  # The app logs the font scale it really got; stop if it isn't the one just set.
  got=$(printf '%s' "$line" | sed -E 's/.*"fontScale":([0-9.]+).*/\1/')
  awk -v a="$got" -v b="$s" 'BEGIN{exit !(a+0==b+0)}' || die "FAILED: wanted font scale $s, app got $got"
  echo "$line" >> "$OUT.tmp"; echo "$s -> $line"
done
mv "$OUT.tmp" "$OUT"
save_android_device "$1"
