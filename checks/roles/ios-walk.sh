#!/usr/bin/env bash
# Roles check, iOS side: builds ios-app, walks it with VoiceOver on a Simulator or real iPhone and saves the speech.
# Uses Apple's VoiceOver automation (Xcode 27+), which runs inside a UI test.
#
# Usage: checks/roles/ios-walk.sh <simulator or iPhone, by name or UDID> <out.json>
#   Real iPhone: needs Developer Mode, and TEAM=<Apple team ID> to sign the build.
#   A free Personal Team also needs a unique BUNDLE_PREFIX (e.g. BUNDLE_PREFIX=com.yourname.).
#   Re-parse a log saved by an earlier run (no build, no simulator needed):
#   PARSE_ONLY=<log> checks/roles/ios-walk.sh - <out.json>
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
SIM="${1:?usage: ios-walk.sh <simulator> <out.json>}"
OUT="${2:?usage: ios-walk.sh <simulator> <out.json>}"

if [ -z "${PARSE_ONLY:-}" ]; then
  PHONE=$(phone_lookup "$SIM")
  if [ -n "$PHONE" ]; then
    read -r UDID TYPE RUNTIME <<< "$PHONE"
    KIND=device
    [ -n "${TEAM:-}" ] || die "set TEAM=<Apple team ID> to sign for a real iPhone"
    SIGN=(-allowProvisioningUpdates DEVELOPMENT_TEAM="$TEAM" BUNDLE_PREFIX="${BUNDLE_PREFIX:-}")
  else
    read -r UDID TYPE RUNTIME < <(sim_lookup "$SIM")
    KIND=simulator
    SIGN=(CODE_SIGNING_ALLOWED=NO)
    xcrun simctl bootstatus "$UDID" -b >/dev/null
  fi
  LOG="$HERE/build/ios-walk.log"
  mkdir -p "$HERE/build"
  # The log carries its own metadata, so PARSE_ONLY later reports the run, not this machine.
  printf 'VOMETA\t%s (%s)\t%s\t%s\n' "$TYPE" "$KIND" "$RUNTIME" "$(xcodebuild -version | tr '\n' ' ' | sed 's/ *$//')" > "$LOG"
  (cd "$HERE/ios-app" && xcodebuild test -project Roles.xcodeproj -scheme Roles \
    -destination "id=$UDID" -derivedDataPath "$HERE/build/dd" "${SIGN[@]}") >> "$LOG" 2>&1 \
    || die "xcodebuild failed, log: $LOG"
else
  LOG="$PARSE_ONLY"
fi

mkdir -p "$(dirname "$OUT")"
grep -E $'^VO(META|ROLE)\t' "$LOG" | python3 -I -c '
import json, sys
out = sys.argv[1]
meta = {"screenReader": "VoiceOver", "device": "unknown", "os": "unknown", "xcode": "unknown",
        "method": "XCUIDevice.voiceOverService moveForward(), one call per step"}
steps = []
for line in sys.stdin:
    kind, *f = line.rstrip("\r\n").split("\t", 3)
    if kind == "VOMETA":
        meta.update(device=f[0] if f[0].endswith(")") else f[0] + " (simulator)", os=f[1], xcode=f[2])
    else:
        steps.append({"step": f[0], "said": f[1].rstrip()})
if not steps:
    sys.exit("no VOROLE lines in the log")
json.dump({"meta": meta, "steps": steps}, open(out, "w"), indent=2, ensure_ascii=False)
print(len(steps), "steps ->", out)
' "$OUT"
