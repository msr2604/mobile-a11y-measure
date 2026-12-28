#!/usr/bin/env bash
# Test cases, iOS side: check 15 controls with planted faults in three ways.
#   1. listen:     <run-folder>/ios-voiceover.tsv (VoiceOver, before and after the changing cases are tapped)
#   2. inspect:    <run-folder>/ios-exposed.jsonl (what each control exposes: at start, after each tap, after "increase")
#   3. automated:  <run-folder>/ios-audit.tsv (Apple's performAccessibilityAudit)
# The tap is made with VoiceOver off, because its automation can't double-tap.
# Usage: checks/cases/ios.sh <run-folder>     IOS_DEVICE=<Simulator name or UDID> (default: the booted one)
# Real iPhone: IOS_DEVICE=<iPhone name or UDID> TEAM=<Apple team ID>, plus a unique BUNDLE_PREFIX
#   (e.g. com.yourname.) with a free Personal Team. Needs Developer Mode and an unlocked phone.
#   Writes <run-folder>/iphone-*, so a phone run can sit beside a Simulator run.
# Needs: Xcode 27 or newer. The app is removed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
[ $# -eq 1 ] || usage "checks/cases/ios.sh <run-folder>"
RUN=$1
WANT=$(ios_device)
PHONE=$(phone_lookup "$WANT")
APP_ID="${BUNDLE_PREFIX:-}measure.cases"
if [ -n "$PHONE" ]; then
  [ -n "${TEAM:-}" ] || die "set TEAM=<Apple team ID> to sign for a real iPhone"
  read -r UDID TYPE RUNTIME <<< "$PHONE"
  KIND=iPhone PRE=iphone
  SIGN=(-allowProvisioningUpdates DEVELOPMENT_TEAM="$TEAM" BUNDLE_PREFIX="${BUNDLE_PREFIX:-}")
else
  read -r UDID TYPE RUNTIME < <(sim_lookup "$WANT")
  KIND=Simulator PRE=ios
  SIGN=(CODE_SIGNING_ALLOWED=NO)
  xcrun simctl bootstatus "$UDID" -b >/dev/null
fi
cleanup() { # remove the app and the UI test runner
  for id in "$APP_ID" "$APP_ID.uitests.xctrunner"; do
    if [ "$KIND" = iPhone ]; then xcrun devicectl device uninstall app --device "$UDID" "$id" >/dev/null 2>&1 || true
    else xcrun simctl uninstall "$UDID" "$id" >/dev/null 2>&1 || true; fi
  done
}
trap cleanup EXIT
cleanup # a leftover app would keep old lines in exposed.jsonl
LOG="$HERE/build/$PRE.log"
mkdir -p "$HERE/build" "$RUN"
: > "$LOG"
xcode_test "$HERE/ios-app" Cases "$UDID" "$HERE/build/ios" "$LOG" "${SIGN[@]}" || die "FAILED: iOS test cases (log: $LOG)"
{ printf 'device\t%s (%s), %s\n' "$TYPE" "$KIND" "$RUNTIME"; grep -aE '^CASES'$'\t''(before|after)' "$LOG" | cut -f2- | tr -d '\r'; } > "$RUN/$PRE-voiceover.tsv"
grep -a '^CASES'$'\t''audit' "$LOG" | cut -f3- | tr -d '\r' > "$RUN/$PRE-audit.tsv" # an iPhone's log ends lines with CR LF
grep -q '^done' "$RUN/$PRE-audit.tsv" || die "FAILED: the automated audit did not finish"
if [ "$KIND" = iPhone ]; then
  xcrun devicectl device copy from --device "$UDID" --domain-type appDataContainer --domain-identifier "$APP_ID" \
    --source Documents/exposed.jsonl --destination "$RUN/$PRE-exposed.jsonl" >/dev/null \
    || die "FAILED: could not copy exposed.jsonl from the iPhone"
else
  cp "$(xcrun simctl get_app_container "$UDID" "$APP_ID" data)/Documents/exposed.jsonl" "$RUN/$PRE-exposed.jsonl"
fi
save_ios_device "$RUN" "$TYPE" "$RUNTIME" "$KIND"
echo "saved $RUN/$PRE-*"
