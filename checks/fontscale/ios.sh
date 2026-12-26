#!/usr/bin/env bash
# Prints the size iOS gives each built-in text style at every text size setting.
# Usage: IOS_DEVICE=<simulator UDID> checks/fontscale/ios.sh results/fontscale/<run>
# It asks iOS directly, so no setting is changed. The simulator must be booted.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
RUN="${1:?usage: IOS_DEVICE=<udid> $0 <run-folder>}"
: "${IOS_DEVICE:?set IOS_DEVICE to the UDID of a booted simulator}"
mkdir -p "$RUN" "$HERE/build"
xcrun --sdk iphonesimulator swiftc -target "$(uname -m)-apple-ios18.0-simulator" -o "$HERE/build/textsizes" "$HERE/textsizes.swift"
xcrun simctl spawn "$IOS_DEVICE" "$HERE/build/textsizes" > "$RUN/ios-textsizes.jsonl"
[ "$(wc -l < "$RUN/ios-textsizes.jsonl")" -eq 12 ] || { echo "FAILED: expected 12 settings" >&2; exit 1; }
echo "saved $RUN/ios-textsizes.jsonl"
