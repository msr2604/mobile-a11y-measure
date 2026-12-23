#!/usr/bin/env bash
# Test cases, iOS side: check 15 controls with planted faults in three ways.
#   1. listen:     <run-folder>/ios-voiceover.tsv (VoiceOver, before and after the changing cases are tapped)
#   2. inspect:    <run-folder>/ios-exposed.jsonl (what each control exposes: at start, after each tap, after "increase")
#   3. automated:  <run-folder>/ios-audit.tsv (Apple's performAccessibilityAudit)
# The tap is made with VoiceOver off, because its automation can't double-tap.
# Usage: checks/cases/ios.sh <run-folder>     IOS_DEVICE=<Simulator name or UDID> (default: the booted one)
# Needs: Xcode 27 or newer. The app is removed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
[ $# -eq 1 ] || usage "checks/cases/ios.sh <run-folder>"
RUN=$1
read -r UDID TYPE RUNTIME < <(sim_lookup "$(ios_device)")
xcrun simctl bootstatus "$UDID" -b >/dev/null
cleanup() { for id in measure.cases measure.cases.uitests.xctrunner; do xcrun simctl uninstall "$UDID" "$id" >/dev/null 2>&1 || true; done; }
trap cleanup EXIT
cleanup # a leftover app would keep old lines in exposed.jsonl
LOG="$HERE/build/ios.log"
mkdir -p "$RUN" "$HERE/build"
(cd "$HERE/ios-app" && xcodebuild test -project Cases.xcodeproj -scheme Cases -destination "id=$UDID" \
  -derivedDataPath "$HERE/build/ios" CODE_SIGNING_ALLOWED=NO) > "$LOG" 2>&1 || die "FAILED: iOS test cases (log: $LOG)"
{ printf 'device\t%s (Simulator), %s\n' "$TYPE" "$RUNTIME"; grep -aE '^CASES'$'\t''(before|after)' "$LOG" | cut -f2-; } > "$RUN/ios-voiceover.tsv"
grep -a '^CASES'$'\t''audit' "$LOG" | cut -f3- > "$RUN/ios-audit.tsv"
grep -q '^done' "$RUN/ios-audit.tsv" || die "FAILED: the automated audit did not finish"
cp "$(xcrun simctl get_app_container "$UDID" measure.cases data)/Documents/exposed.jsonl" "$RUN/ios-exposed.jsonl"
echo "saved $RUN/ios-*"
