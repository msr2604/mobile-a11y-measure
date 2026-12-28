#!/usr/bin/env bash
# Test cases, iOS side: check 15 controls with planted faults in three ways.
#   1. listen:     <run-folder>/ios-voiceover.tsv (VoiceOver, before and after the changing cases are tapped)
#   2. inspect:    <run-folder>/ios-exposed.jsonl (what each control exposes: at start, after each tap, after "increase")
#   3. automated:  <run-folder>/ios-audit.tsv (Apple's performAccessibilityAudit)
# The tap is made with VoiceOver off, because its automation can't double-tap.
# Usage: checks/cases/ios.sh <run-folder>     IOS_DEVICE=<Simulator name or UDID> (default: the booted one)
# Real iPhone: IOS_DEVICE=<iPhone name or UDID> TEAM=<Apple team ID>, plus a unique BUNDLE_PREFIX
#   (e.g. com.yourname.) with a free Personal Team, which also needs room for two apps on the phone
#   (it allows three at a time). Needs Developer Mode and an unlocked phone.
#   Writes <run-folder>/iphone-*, so a phone run can sit beside a Simulator run.
# Needs: Xcode 27 or newer. The app is removed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
[ $# -eq 1 ] || usage "checks/cases/ios.sh <run-folder>"
RUN=$1
OUT=$(mktemp -d) # results wait here until the whole run has worked
WANT=$(ios_device)
PHONE=$(phone_lookup "$WANT")
APP_ID=measure.cases
if [ -n "$PHONE" ]; then
  APP_ID="${BUNDLE_PREFIX:-}measure.cases" # only an iPhone build carries the bundle prefix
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
cleanup() { ios_uninstall "$KIND" "$UDID" "$APP_ID" "$APP_ID.uitests.xctrunner"; }
trap 'cleanup; rm -rf "$OUT"' EXIT
cleanup # a leftover app would keep old lines in exposed.jsonl
LOG="$HERE/build/$PRE.log"
mkdir -p "$HERE/build"
: > "$LOG"
xcode_test "$HERE/ios-app" Cases "$UDID" "$HERE/build/ios" "$LOG" "${SIGN[@]}" || die "FAILED: iOS test cases (log: $LOG)"
{ printf 'device\t%s (%s), %s\n' "$TYPE" "$KIND" "$RUNTIME"; grep -aE '^CASES'$'\t''(before|after)' "$LOG" | cut -f2- | tr -d '\r' || true; } > "$OUT/$PRE-voiceover.tsv"
grep -a '^CASES'$'\t''audit' "$LOG" | cut -f3- | tr -d '\r' > "$OUT/$PRE-audit.tsv" || true # an iPhone's log ends lines with CR LF
grep -q '^done' "$OUT/$PRE-audit.tsv" || die "FAILED: the automated audit did not finish"
for when in before after; do
  grep -q "^$when"$'\t''.*End of list' "$OUT/$PRE-voiceover.tsv" || die "FAILED: the VoiceOver walk ($when) stopped before the end of the list"
done
if [ "$KIND" = iPhone ]; then
  xcrun devicectl device copy from --device "$UDID" --domain-type appDataContainer --domain-identifier "$APP_ID" \
    --source Documents/exposed.jsonl --destination "$OUT/$PRE-exposed.jsonl" >/dev/null \
    || die "FAILED: could not copy exposed.jsonl from the iPhone"
else
  cp "$(xcrun simctl get_app_container "$UDID" "$APP_ID" data)/Documents/exposed.jsonl" "$OUT/$PRE-exposed.jsonl"
fi
mkdir -p "$RUN"
mv "$OUT"/* "$RUN"/ # only a run that got this far is saved
save_ios_device "$RUN" "$TYPE" "$RUNTIME" "$KIND"
echo "saved $RUN/$PRE-*"
