#!/usr/bin/env bash
# Test cases, Android side: check 15 controls with planted faults in three ways.
#   1. listen:     <run-folder>/android-talkback.json (TalkBack, one swipe per stop)
#   2. inspect:    <run-folder>/android-nodes-before.jsonl, -after.jsonl, android-sliders.jsonl
#   3. automated:  <run-folder>/android-scan.jsonl (Google's Accessibility Test Framework)
# Usage: checks/cases/android.sh <run-folder>
# Needs: the same as checks/roles/android.sh. The app is removed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
[ $# -eq 1 ] || usage "checks/cases/android.sh <run-folder>"
RUN=$1
export TALKOVER="${TALKOVER:-$ROOT/../mweb-talkover}"
[ -f "$TALKOVER/src/android/backend.js" ] || die "mweb-talkover not found at $TALKOVER (see checks/roles/README.md)"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
CHANGING="4 7 8 9 10 11 12"

(cd "$HERE/android-app" && ./gradlew --quiet assembleDebug)
wait_boot
trap 'adb uninstall measure.cases >/dev/null 2>&1 || true; adb shell rm -f /data/local/tmp/nodes.dex >/dev/null 2>&1 || true' EXIT
adb install -r "$HERE/android-app/app/build/outputs/apk/debug/app-debug.apk" >/dev/null
adb push "$("$ROOT/checks/roles/android-nodes/build.sh")" /data/local/tmp/nodes.dex >/dev/null
mkdir -p "$RUN"
nodes() { adb shell "CLASSPATH=/data/local/tmp/nodes.dex app_process / Nodes $*"; }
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
for n in $CHANGING; do nodes click "id:case$n" >/dev/null 2>&1; done
nodes > "$RUN/android-nodes-after.jsonl"
# The same screen as Android's own command line tool shows it, for testers without source code.
adb shell 'uiautomator dump /data/local/tmp/ui.xml >/dev/null; cat /data/local/tmp/ui.xml; rm /data/local/tmp/ui.xml' > "$RUN/android-uiautomator.xml"
for n in 13 14 15; do nodes increase "case$n"; done > "$RUN/android-sliders.jsonl"

node "$HERE/walk.mjs" "$RUN/android-talkback.json" "${CHANGING// /,}"
echo "saved $RUN/android-*"
