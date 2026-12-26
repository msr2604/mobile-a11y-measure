#!/usr/bin/env bash
# Font-scale check, iOS side: print the size iOS gives each built-in text style at every text size setting.
# It asks iOS directly inside the Simulator, so no setting is changed.
#
# Usage: checks/fontscale/ios.sh <run-folder>
#   IOS_DEVICE=<Simulator name or UDID> picks the Simulator (default: the booted one).
#   Writes <run-folder>/ios-textsizes.jsonl.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
[ $# -eq 1 ] || usage "checks/fontscale/ios.sh <run-folder>"
RUN=$1
OUT="$RUN/ios-textsizes.jsonl"
read -r UDID TYPE RUNTIME < <(sim_lookup "$(ios_device)")
xcrun simctl bootstatus "$UDID" -b >/dev/null
mkdir -p "$HERE/build"
trap 'rm -f "$OUT.tmp"' EXIT
mkdir -p "$RUN"
xcrun --sdk iphonesimulator swiftc -target "$(uname -m)-apple-ios18.0-simulator" -o "$HERE/build/textsizes" "$HERE/textsizes.swift"
xcrun simctl spawn "$UDID" "$HERE/build/textsizes" > "$OUT.tmp"
[ "$(lines "$OUT.tmp")" -eq 12 ] || die "FAILED: expected 12 text size settings, got $(lines "$OUT.tmp")"
mv "$OUT.tmp" "$OUT"
save_ios_device "$RUN" "$TYPE" "$RUNTIME" Simulator
echo "saved $OUT"
