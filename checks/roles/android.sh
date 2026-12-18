#!/usr/bin/env bash
# Roles check, Android side: build one of the test apps, walk it with TalkBack, save the speech.
#
# Usage: checks/roles/android.sh <run-folder> <app>
#   <app>: views | compose | flutter | flutter-linkurl | flutter-heading | rn
#   Writes <run-folder>/<app>-talkback.json. The app is removed at the end.
# Needs: a Google Play emulator image, TalkBack's log level set to Verbose (see README),
#   and mweb-talkover checked out next to this repo (or TALKOVER=<its folder>).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/android.sh
. "$HERE/../../lib/android.sh"
[ $# -eq 2 ] || usage "checks/roles/android.sh <run-folder> views|compose|flutter|flutter-linkurl|flutter-heading|rn"
RUN=$1 APP=$2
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
  *) usage "checks/roles/android.sh <run-folder> views|compose|flutter|flutter-linkurl|flutter-heading|rn" ;;
esac

wait_boot
trap 'adb uninstall "$PKG" >/dev/null 2>&1 || true' EXIT
if [ "$APP" = views ]; then
  TOOLKIT="Android Views"
  install_app "$HERE" roles
else
  TOOLKIT=$("$BUILD" version)
  adb install -r "$("$BUILD" apk | tail -1)" >/dev/null
fi
mkdir -p "$RUN"
node "$HERE/talkback-walk.mjs" "$RUN/$APP-talkback.json.tmp" "$PKG" "$APP" "$TOOLKIT" \
  || { rm -f "$RUN/$APP-talkback.json.tmp"; die "FAILED: TalkBack walk of $APP"; }
mv "$RUN/$APP-talkback.json.tmp" "$RUN/$APP-talkback.json"
echo "saved $RUN/$APP-talkback.json"
