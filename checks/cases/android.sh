#!/usr/bin/env bash
# Test cases, Android side: check 15 controls with planted faults in three ways.
#   1. listen:     <run-folder>/android-talkback.json (TalkBack, one swipe per stop)
#   2. inspect:    <run-folder>/android-nodes-before.jsonl, -after.jsonl, android-sliders.jsonl, android-click-events.txt
#   3. automated:  <run-folder>/android-scan.jsonl (Google's Accessibility Test Framework)
# Usage: checks/cases/android.sh <run-folder>
# On a real phone (ANDROID_SERIAL=<serial>) TalkBack is read without gestures, into android-talkback-focus.json.
#   It needs TalkBack's Log output level set to VERBOSE, and an unlocked phone.
# Needs: the same as checks/roles/android.sh. The app is removed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
[ $# -eq 1 ] || usage "checks/cases/android.sh <run-folder>"
RUN=$1
require_talkover
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
CHANGING="4 7 8 9 10 11 12"

(cd "$HERE/android-app" && ./gradlew --quiet assembleDebug)
wait_boot
trap 'adb uninstall measure.cases >/dev/null 2>&1 || true; nodes_remove' EXIT
adb install -r "$HERE/android-app/app/build/outputs/apk/debug/app-debug.apk" >/dev/null
nodes_install
mkdir -p "$RUN"
open_app() { adb shell am force-stop measure.cases; adb shell am start -W -n measure.cases/.MainActivity "$@" >/dev/null; sleep 3; }

adb logcat -c
open_app --ez scan true
for _ in $(seq 1 15); do
  adb logcat -d -s CASES:I | grep -o '{.*}' > "$RUN/android-scan.jsonl" || true
  grep -q '"done"' "$RUN/android-scan.jsonl" && break
  sleep 1
done
grep -q '"done"' "$RUN/android-scan.jsonl" || die "FAILED: the automated scan did not finish"

open_app
nodes > "$RUN/android-nodes-before.jsonl"
: > "$RUN/android-click-events.txt" # the events each changing control sends when it is activated
for n in $CHANGING; do
  clicked=$(nodes click "id:case$n" 2>&1 | tr -d '\r') || true
  grep -q "^click id:case$n: true" <<< "$clicked" || die "FAILED: could not click case $n"
  { echo "case$n"; grep '^event ' <<< "$clicked" || true; } >> "$RUN/android-click-events.txt"
done
nodes > "$RUN/android-nodes-after.jsonl"
# The same screen as Android's own command line tool shows it, for testers without source code.
adb shell 'uiautomator dump /data/local/tmp/ui.xml >/dev/null; cat /data/local/tmp/ui.xml; rm /data/local/tmp/ui.xml' > "$RUN/android-uiautomator.xml"
for n in 13 14 15; do nodes increase "case$n"; done > "$RUN/android-sliders.jsonl"

if is_emulator; then
  node "$HERE/walk.mjs" "$RUN/android-talkback.json" "${CHANGING// /,}"
  save_android_device "$RUN" talkback "$(talkback_version)" talkover "$(talkover_version)"
else
  # A real phone can't be sent gestures, so the focus is moved through the accessibility API instead.
  node "$HERE/walk-phone.mjs" "$RUN/android-talkback-focus.json" "${CHANGING// /,}"
  save_android_device "$RUN" talkback "$(talkback_version)" talkover "$(talkover_version)"
fi
echo "saved $RUN/android-*"
