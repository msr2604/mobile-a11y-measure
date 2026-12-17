#!/usr/bin/env bash
# Roles check, iOS side: builds ios-app, walks it with VoiceOver on a Simulator and saves the speech.
# Uses Apple's VoiceOver automation (Xcode 27+), which runs inside a UI test.
#
# Usage: checks/roles/ios-walk.sh <simulator UDID> <out.json>
#   Or, to turn an existing xcodebuild log into JSON: PARSE_ONLY=<log> checks/roles/ios-walk.sh <UDID> <out.json>
set -euo pipefail
UDID="${1:?usage: ios-walk.sh <simulator UDID> <out.json>}"
OUT="${2:?usage: ios-walk.sh <simulator UDID> <out.json>}"
HERE="$(cd "$(dirname "$0")" && pwd)"
LOG="${PARSE_ONLY:-$(mktemp)}"

read -r TYPE RUNTIME < <(xcrun simctl list devices -j | python3 -I -c '
import json, sys
for rt, ds in json.load(sys.stdin)["devices"].items():
    for d in ds:
        if d["udid"] == sys.argv[1]:
            print(d["deviceTypeIdentifier"].rsplit(".", 1)[-1], rt.rsplit(".", 1)[-1])
' "$UDID")

if [ -z "${PARSE_ONLY:-}" ]; then
  xcrun simctl bootstatus "$UDID" -b >/dev/null
  (cd "$HERE/ios-app" && xcodebuild test -project Roles.xcodeproj -scheme Roles \
    -destination "id=$UDID" -derivedDataPath dd CODE_SIGNING_ALLOWED=NO) > "$LOG" 2>&1 \
    || { echo "xcodebuild failed, log: $LOG"; exit 1; }
fi

XCODE=$(xcodebuild -version | tr '\n' ' ' | sed 's/ *$//')
mkdir -p "$(dirname "$OUT")"
grep $'^VOROLE\t' "$LOG" | python3 -I -c '
import json, sys
device, runtime, xcode, out = sys.argv[1:5]
steps = []
for line in sys.stdin:
    _, step, speech = line.rstrip("\n").split("\t", 2)
    steps.append({"step": step, "said": speech})
if not steps:
    sys.exit("no VOROLE lines in the log")
meta = {"screenReader": "VoiceOver", "device": device + " (simulator)", "os": runtime, "xcode": xcode,
        "method": "XCUIDevice.voiceOverService moveForward(), one call per step"}
json.dump({"meta": meta, "steps": steps}, open(out, "w"), indent=2, ensure_ascii=False)
print(len(steps), "steps ->", out)
' "$TYPE" "$RUNTIME" "$XCODE" "$OUT"
