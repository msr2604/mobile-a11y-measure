#!/usr/bin/env bash
# Roles check, Android side: build one of the test apps, walk it with TalkBack, save the speech.
#
# Usage: checks/roles/android.sh <run-folder> <app> [state]
#   <app>: views | compose | flutter | flutter-linkurl | flutter-heading | rn
#   Writes <run-folder>/<app>-talkback.json. The app is removed at the end.
#   With "state" it ticks the checkbox instead, and writes what the app exposes before and after
#   (<app>-nodes-before.jsonl, <app>-nodes-after.jsonl), the events it sends (<app>-events.txt)
#   and what TalkBack says (<app>-state-talkback.json).
# Needs: a Google Play emulator image, TalkBack's log level set to Verbose (see README),
#   and mweb-talkover checked out next to this repo (or TALKOVER=<its folder>).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
USAGE="checks/roles/android.sh <run-folder> views|compose|flutter|flutter-linkurl|flutter-heading|rn [state]"
[ $# -eq 2 ] || { [ $# -eq 3 ] && [ "$3" = state ]; } || usage "$USAGE"
RUN=$1 APP=$2 MODE=${3:-walk}
export TALKOVER="${TALKOVER:-$ROOT/../mweb-talkover}"
[ -f "$TALKOVER/src/android/backend.js" ] \
  || die "mweb-talkover not found at $TALKOVER (git clone https://github.com/msr2604/mweb-talkover next to this repo, or set TALKOVER)"

case "$APP" in
  views)           PKG=measure.roles ;;
  compose)         PKG=measure.roles.compose;      BUILD="$HERE/compose-app/build.sh" ;;
  flutter)         PKG=measure.roles.rolesflutter; BUILD="$HERE/flutter-app/build.sh" ;;
  flutter-linkurl) PKG=measure.roles.rolesflutter; BUILD="$HERE/flutter-app/build.sh"; export LINK_URL=true ;;
  flutter-heading) PKG=measure.roles.rolesflutter; BUILD="$HERE/flutter-app/build.sh"; export FLUTTER_TARGET=lib/heading_probe.dart ;;
  rn)              PKG=measure.roles.rn;           BUILD="$HERE/rn-app/build.sh" ;;
  *) usage "$USAGE" ;;
esac

wait_boot
trap 'adb uninstall "$PKG" >/dev/null 2>&1 || true; adb shell rm -f /data/local/tmp/nodes.dex >/dev/null 2>&1 || true' EXIT
if [ "$APP" = views ]; then
  TOOLKIT="Android Views"
  install_app "$HERE" roles
else
  TOOLKIT=$("$BUILD" version)
  adb install -r "$("$BUILD" apk | tail -1)" >/dev/null
fi
mkdir -p "$RUN"

if [ "$MODE" = state ]; then
  NAME="Email updates"
  adb push "$("$HERE/android-nodes/build.sh")" /data/local/tmp/nodes.dex >/dev/null
  nodes() { adb shell "CLASSPATH=/data/local/tmp/nodes.dex app_process / Nodes $*"; }
  adb shell am force-stop "$PKG"
  adb shell am start -W -n "$PKG/.MainActivity" >/dev/null
  sleep 4
  nodes > "$RUN/$APP-nodes-before.jsonl"
  nodes click "'$NAME'" 2> "$RUN/$APP-events.txt" >/dev/null
  grep -q "^click $NAME: true" "$RUN/$APP-events.txt" || die "FAILED: could not tick $NAME in $APP"
  nodes > "$RUN/$APP-nodes-after.jsonl"  # a new process, because the clicking one can read old values
  for f in before after; do grep -q "$NAME" "$RUN/$APP-nodes-$f.jsonl" || die "FAILED: $NAME not on screen ($f)"; done
  OUT="$RUN/$APP-state-talkback.json"
  node "$HERE/state-walk.mjs" "$OUT.tmp" "$PKG" "$APP" "$NAME" || { rm -f "$OUT.tmp"; die "FAILED: TalkBack state walk of $APP"; }
  mv "$OUT.tmp" "$OUT"
  echo "saved $OUT"
  exit
fi

node "$HERE/talkback-walk.mjs" "$RUN/$APP-talkback.json.tmp" "$PKG" "$APP" "$TOOLKIT" \
  || { rm -f "$RUN/$APP-talkback.json.tmp"; die "FAILED: TalkBack walk of $APP"; }
mv "$RUN/$APP-talkback.json.tmp" "$RUN/$APP-talkback.json"
echo "saved $RUN/$APP-talkback.json"
