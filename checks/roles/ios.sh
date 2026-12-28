#!/usr/bin/env bash
# Roles check, iOS side: build one of the test apps, walk it with VoiceOver, save the speech.
# Uses Apple's VoiceOver automation (Xcode 27+), which runs inside the UI test in ios-app/.
#
# Usage: checks/roles/ios.sh <run-folder> <app> [state]
#   <app>: uikit | swiftui | flutter | flutter-linkurl | flutter-heading | rn
#   IOS_DEVICE=<Simulator name or UDID> picks the Simulator (default: the booted one).
#   Writes <run-folder>/<app>-voiceover.json. The app is removed at the end.
#   With "state" it ticks the checkbox instead, and writes what the app exposes and what VoiceOver
#   says after each tick to <run-folder>/<app>-state-voiceover.tsv (Simulator only).
# Real iPhone (uikit only): IOS_DEVICE=<iPhone name or UDID> TEAM=<Apple team ID>, plus a unique
#   BUNDLE_PREFIX (e.g. com.yourname.) with a free Personal Team. Needs Developer Mode.
#   Writes <run-folder>/uikit-voiceover-iphone.json.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
USAGE="checks/roles/ios.sh <run-folder> uikit|swiftui|flutter|flutter-linkurl|flutter-heading|rn [state]"
[ $# -eq 2 ] || { [ $# -eq 3 ] && [ "$3" = state ]; } || usage "$USAGE"
RUN=$1 APP=$2 MODE=${3:-walk}
OUT="$RUN/$APP-voiceover.json" TEST=testWalk
[ "$MODE" = walk ] || { OUT="$RUN/$APP-state-voiceover.tsv"; TEST=testState; }

case "$APP" in
  uikit)           BUILD="" ;;
  swiftui)         BUILD="$HERE/swiftui-app/build.sh" ;;
  flutter)         BUILD="$HERE/flutter-app/build.sh" ;;
  flutter-linkurl) BUILD="$HERE/flutter-app/build.sh"; export LINK_URL=true ;;
  flutter-heading) BUILD="$HERE/flutter-app/build.sh"; export FLUTTER_TARGET=lib/heading_probe.dart ;;
  rn)              BUILD="$HERE/rn-app/build.sh" ;;
  *) usage "$USAGE" ;;
esac

WANT=$(ios_device)
PHONE=$(phone_lookup "$WANT")
if [ -n "$PHONE" ]; then
  [ "$MODE" = walk ] || die "the state check runs on a Simulator only"
  [ "$APP" = uikit ] || die "a real iPhone can only walk the uikit app"
  [ -n "${TEAM:-}" ] || die "set TEAM=<Apple team ID> to sign for a real iPhone"
  read -r UDID TYPE RUNTIME <<< "$PHONE"
  KIND=iPhone OUT="$RUN/uikit-voiceover-iphone.json"
  SIGN=(-allowProvisioningUpdates DEVELOPMENT_TEAM="$TEAM" BUNDLE_PREFIX="${BUNDLE_PREFIX:-}")
else
  read -r UDID TYPE RUNTIME < <(sim_lookup "$WANT")
  KIND=Simulator
  SIGN=(CODE_SIGNING_ALLOWED=NO)
  xcrun simctl bootstatus "$UDID" -b >/dev/null
fi

# The UI test walks its own host app (uikit) unless TARGET names another installed app.
TARGET="" TOOLKIT="UIKit"
if [ -n "$BUILD" ]; then
  TOOLKIT=$("$BUILD" version)
  BUNDLE=$("$BUILD" ios-sim | tail -1)
  TARGET=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$BUNDLE/Info.plist")
  xcrun simctl install "$UDID" "$BUNDLE"
fi
# Remove the walked app, the host app and the UI test runner. Only an iPhone build carries the bundle prefix.
HOST_ID=measure.roles
[ "$KIND" = Simulator ] || HOST_ID="${BUNDLE_PREFIX:-}measure.roles"
cleanup() { ios_uninstall "$KIND" "$UDID" "$TARGET" "$HOST_ID" "$HOST_ID.uitests.xctrunner"; }
trap cleanup EXIT

LOG="$HERE/build/ios-$MODE-$APP.log"
mkdir -p "$HERE/build" "$RUN"
printf 'VOMETA\t%s (%s)\t%s\t%s\n' "$TYPE" "$KIND" "$RUNTIME" "$(xcodebuild -version | tr '\n' ' ' | sed 's/ *$//')" > "$LOG"
# xcodebuild hands TEST_RUNNER_* variables to the UI test (without the prefix).
TEST_RUNNER_TARGET_APP="$TARGET" xcode_test "$HERE/ios-app" Roles "$UDID" "$HERE/build/ios-uikit" "$LOG" \
  -only-testing:"RolesUITests/RolesUITests/$TEST" "${SIGN[@]}" || die "FAILED: VoiceOver walk of $APP (log: $LOG)"
if [ "$MODE" = state ]; then
  grep -a '^VOROLE' "$LOG" > "$OUT" || die "FAILED: no state lines in $LOG"
  save_ios_device "$RUN" "$TYPE" "$RUNTIME" "$KIND"
  echo "saved $OUT"
  exit
fi
python3 -I "$HERE/parse-voiceover.py" "$LOG" "$OUT" "$APP" "$TOOLKIT"
save_ios_device "$RUN" "$TYPE" "$RUNTIME" "$KIND"
echo "saved $OUT"
