#!/usr/bin/env bash
# Test cases, Android side: check 15 controls with planted faults in three ways.
#   1. listen:     <run-folder>/android-talkback.json (TalkBack, one swipe per stop), or android-talkback-focus.json
#   2. inspect:    <run-folder>/android-nodes-before.jsonl, -after.jsonl, android-sliders.jsonl, android-click-events.txt
#   3. automated:  <run-folder>/android-scan.jsonl (Google's Accessibility Test Framework)
# Usage: checks/cases/android.sh <run-folder>
# WALK=gesture (the default on an emulator) or WALK=focus (the default on a phone, where gestures can't be sent):
#   focus moves TalkBack's focus through the accessibility API and writes android-talkback-focus.json.
#   Both need TalkBack's Log output level set to VERBOSE. A phone must be unlocked and stay awake.
# Needs: the same as checks/roles/android.sh. The app is removed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
[ $# -eq 1 ] || usage "checks/cases/android.sh <run-folder>"
RUN=$1
OUT=$(mktemp -d) # results wait here until the whole run has worked
require_talkover
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
CHANGING="4 7 8 9 10 11 12"

(cd "$HERE/android-app" && ./gradlew --quiet assembleDebug)
wait_boot
trap 'adb uninstall measure.cases >/dev/null 2>&1 || true; nodes_remove; rm -rf "$OUT"' EXIT
adb install -r "$HERE/android-app/app/build/outputs/apk/debug/app-debug.apk" >/dev/null
nodes_install
open_app() { wake; adb shell am force-stop measure.cases; adb shell am start -W -n measure.cases/.MainActivity "$@" >/dev/null; sleep 3; }

adb logcat -c
open_app --ez scan true
for _ in $(seq 1 15); do
  adb logcat -d -s CASES:I | grep -o '{.*}' > "$OUT/android-scan.jsonl" || true
  grep -q '"done"' "$OUT/android-scan.jsonl" && break
  sleep 1
done
grep -q '"done"' "$OUT/android-scan.jsonl" || die "FAILED: the automated scan did not finish"

open_app
nodes > "$OUT/android-nodes-before.jsonl"
[ "$(grep -Ec '/case[0-9]+"' "$OUT/android-nodes-before.jsonl")" -eq 15 ] || die "FAILED: the 15 controls are not all on screen (is the phone awake and unlocked?)"
: > "$OUT/android-click-events.txt" # the events each changing control sends when it is activated
for n in $CHANGING; do
  wake
  clicked=$(nodes click "id:case$n" 2>&1 | tr -d '\r') || true
  grep -q "^click id:case$n: true" <<< "$clicked" || die "FAILED: could not click case $n"
  { echo "case$n"; grep '^event ' <<< "$clicked" || true; } >> "$OUT/android-click-events.txt"
done
nodes > "$OUT/android-nodes-after.jsonl"
# The same screen as Android's own command line tool shows it, for testers without source code.
adb shell 'uiautomator dump /data/local/tmp/ui.xml >/dev/null; cat /data/local/tmp/ui.xml; rm /data/local/tmp/ui.xml' > "$OUT/android-uiautomator.xml"
grep -q '<hierarchy' "$OUT/android-uiautomator.xml" || die "FAILED: uiautomator gave no screen dump"
for n in 13 14 15; do nodes increase "case$n"; done > "$OUT/android-sliders.jsonl"

# gesture: TalkBack is used as a person uses it (emulator only). focus: no gestures, on any device.
WALK=${WALK:-$(if is_emulator; then echo gesture; else echo focus; fi)}
case "$WALK" in
  gesture) node "$HERE/walk.mjs" "$OUT/android-talkback.json" "${CHANGING// /,}" ;;
  focus)   node "$HERE/walk-focus.mjs" "$OUT/android-talkback-focus.json" "${CHANGING// /,}" ;;
  *) die "WALK must be gesture or focus" ;;
esac
mkdir -p "$RUN"
mv "$OUT"/* "$RUN"/ # only a run that got this far is saved
save_android_device "$RUN" talkback "$(talkback_version)" talkover "$(talkover_version)"
echo "saved $RUN/android-*"
