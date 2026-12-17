#!/usr/bin/env bash
# Roles check, iOS side: builds ios-app, walks it with VoiceOver on a Simulator and saves the speech.
# Uses Apple's VoiceOver automation (Xcode 27+), which runs inside a UI test.
#
# Usage: checks/roles/ios-walk.sh <simulator name or UDID> <out.json>
#   Re-parse a log saved by an earlier run (no build, no simulator needed):
#   PARSE_ONLY=<log> checks/roles/ios-walk.sh - <out.json>
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
SIM="${1:?usage: ios-walk.sh <simulator> <out.json>}"
OUT="${2:?usage: ios-walk.sh <simulator> <out.json>}"

if [ -z "${PARSE_ONLY:-}" ]; then
  read -r UDID TYPE RUNTIME < <(sim_lookup "$SIM")
  LOG="$HERE/build/ios-walk.log"
  mkdir -p "$HERE/build"
  # The log carries its own metadata, so PARSE_ONLY later reports the run, not this machine.
  printf 'VOMETA\t%s\t%s\t%s\n' "$TYPE" "$RUNTIME" "$(xcodebuild -version | tr '\n' ' ' | sed 's/ *$//')" > "$LOG"
  xcrun simctl bootstatus "$UDID" -b >/dev/null
  (cd "$HERE/ios-app" && xcodebuild test -project Roles.xcodeproj -scheme Roles \
    -destination "id=$UDID" -derivedDataPath "$HERE/build/dd" CODE_SIGNING_ALLOWED=NO) >> "$LOG" 2>&1 \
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
    kind, *f = line.rstrip("\n").split("\t", 3)
    if kind == "VOMETA":
        meta.update(device=f[0] + " (simulator)", os=f[1], xcode=f[2])
    else:
        steps.append({"step": f[0], "said": f[1]})
if not steps:
    sys.exit("no VOROLE lines in the log")
json.dump({"meta": meta, "steps": steps}, open(out, "w"), indent=2, ensure_ascii=False)
print(len(steps), "steps ->", out)
' "$OUT"
