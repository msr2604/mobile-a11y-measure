#!/usr/bin/env bash
# Boxes check, Android side, on a real phone.
# Draws 24, 44 and 48 dp boxes natively and 24, 44 and 48 CSS px boxes in a WebView (same app)
# and in Chrome, then saves what each one measured and a screenshot of each.
# The app is uninstalled at the end. No phone settings are changed.
#
# Usage: checks/boxes/android.sh <run-folder>
#   ANDROID_SERIAL=<serial>   the phone (see: adb devices)
#   SETTING=<name>            tags the files (default: default)
#   Writes <run-folder>/<setting>-{native,webview,chrome,device}.json and <setting>-{app,chrome}.png.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
[ $# -eq 1 ] || usage "checks/boxes/android.sh <run-folder>"
RUN=$1 SETTING=${SETTING:-default}
[ -n "${ANDROID_SERIAL:-}" ] || die "set ANDROID_SERIAL to the phone's serial (see: adb devices)"
wait_boot
mkdir -p "$RUN"
TMP=$(mktemp -d)
REPORTS="$TMP/web.jsonl"

cleanup() {
  adb uninstall measure.boxes >/dev/null 2>&1 || true
  adb reverse --remove "tcp:$PORT" >/dev/null 2>&1 || true
  stop_server
  rm -rf "$TMP"
}
trap cleanup EXIT

install_app "$HERE" boxes
start_server "$REPORTS"
adb reverse "tcp:$PORT" "tcp:$PORT" >/dev/null   # the phone reaches this Mac at http://localhost

shot() { sleep 2; adb exec-out screencap -p > "$RUN/$SETTING-$1.png"; }

# 1. The app: native boxes on top, WebView boxes below.
adb logcat -c
dev am force-stop measure.boxes
dev am start -W -n measure.boxes/.MainActivity --es port "$PORT" >/dev/null
line=""
for _ in $(seq 1 15); do
  line=$(adb logcat -d -s "Boxes:I" | grep -o '{.*}' | tail -1 || true)
  [ -n "$line" ] && break
  sleep 1
done
[ -n "$line" ] || die "FAILED: the app logged no measurements"
wait_for_report "$REPORTS" webview 0 || die "FAILED: the WebView sent no report"
shot app
echo "$line" > "$RUN/$SETTING-native.json"
grep '"label": "webview"' "$REPORTS" | tail -1 > "$RUN/$SETTING-webview.json"
echo "done app"

# 2. Chrome, loading the same page.
seen=$(lines "$REPORTS")
dev am start -a android.intent.action.VIEW -d "http://localhost:$PORT/boxes/page.html?label=chrome" \
  com.android.chrome >/dev/null
wait_for_report "$REPORTS" chrome "$seen" || die "FAILED: Chrome sent no report"
shot chrome
grep '"label": "chrome"' "$REPORTS" | tail -1 > "$RUN/$SETTING-chrome.json"
echo "done chrome"

# The panel's own resolution: the widest display mode (the screen may render smaller and scale up).
PANEL=$(dev dumpsys display | grep -o 'width=[0-9]*' | cut -d= -f2 | sort -n | tail -1)
read -r MODEL SDK BUILD <<< "$(device_info)"
version() { dev dumpsys package "$1" | awk -F= '/versionName/ && !v {v=$2} END {print v}'; }
json_row model "$MODEL" sdk "$SDK" build "$BUILD" panelPx "$PANEL" setting "$SETTING" \
  chrome "$(version com.android.chrome)" webview "$(version com.google.android.webview)" \
  date "$(date -u +%FT%TZ)" > "$RUN/$SETTING-device.json"
echo "saved $RUN/$SETTING-*"
