#!/usr/bin/env bash
# Contrast check: read the iOS system colors in Safari in four modes
# (light, dark, each with and without Increase Contrast).
#
# Usage: checks/contrast/ios.sh <run-folder>
#   IOS_DEVICE=<Simulator name or UDID> picks the Simulator (default: the booted one).
#   Writes <run-folder>/web-reports.jsonl and one PNG per mode.
#   Appearance and Increase Contrast are put back at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
[ $# -eq 1 ] || usage "checks/contrast/ios.sh <run-folder>"
RUN=$1
REPORTS="$RUN/web-reports.jsonl"
mkdir -p "$RUN"

read -r DEV TYPE RUNTIME < <(sim_lookup "$(ios_device)")
xcrun simctl bootstatus "$DEV" -b >/dev/null
trap 'xcrun simctl ui "$DEV" appearance light || true; xcrun simctl ui "$DEV" increase_contrast disabled || true; stop_server' EXIT
start_server "$REPORTS"

for mode in light dark; do
  for contrast in disabled enabled; do
    label="ios-$mode"; [ "$contrast" = disabled ] || label="$label-ic"
    xcrun simctl terminate "$DEV" com.apple.mobilesafari 2>/dev/null || true
    xcrun simctl ui "$DEV" appearance "$mode"
    xcrun simctl ui "$DEV" increase_contrast "$contrast"
    sleep 2
    # Check both settings really changed before measuring.
    [ "$(xcrun simctl ui "$DEV" appearance)" = "$mode" ] || die "FAILED: $label (appearance did not change)"
    [ "$(xcrun simctl ui "$DEV" increase_contrast)" = "$contrast" ] || die "FAILED: $label (Increase Contrast did not change)"
    seen=$(lines "$REPORTS")
    xcrun simctl openurl "$DEV" "http://localhost:$PORT/contrast/page.html?label=$label"
    wait_for_report "$REPORTS" "$label" "$seen" || die "FAILED: $label sent no report"
    sleep 1
    xcrun simctl io "$DEV" screenshot "$RUN/$label.png" >/dev/null 2>&1
    echo "done $label"
  done
done
xcrun simctl terminate "$DEV" com.apple.mobilesafari 2>/dev/null || true
save_ios_device "$RUN" "$TYPE" "$RUNTIME" Simulator
