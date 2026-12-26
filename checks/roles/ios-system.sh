#!/usr/bin/env bash
# Roles check on an app that is already on the Simulator, such as Apple's own apps:
# open it, tap a path of labels, then walk the screen it reaches with VoiceOver and save the speech.
#
# Usage: checks/roles/ios-system.sh <run-folder> <name> <bundle-id> ["Label|Label"]
#   e.g. checks/roles/ios-system.sh results/roles/2026-12-25 apple-settings com.apple.Preferences "General|Language & Region|Calendar"
#   IOS_DEVICE=<Simulator name or UDID> picks the Simulator (default: the booted one).
#   Each label taps the first element whose label starts with it. No setting is changed.
#   Writes <run-folder>/<name>-voiceover.json.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
[ $# -eq 3 ] || [ $# -eq 4 ] || usage 'checks/roles/ios-system.sh <run-folder> <name> <bundle-id> ["Label|Label"]'
RUN=$1 NAME=$2 TARGET=$3 TAPS=${4:-}
read -r UDID TYPE RUNTIME < <(sim_lookup "$(ios_device)")
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl terminate "$UDID" "$TARGET" >/dev/null 2>&1 || true
cleanup() { # remove the host app and the UI test runner; the walked app stays
  for id in measure.roles measure.roles.uitests.xctrunner; do
    xcrun simctl uninstall "$UDID" "$id" >/dev/null 2>&1 || true
  done
}
trap cleanup EXIT

LOG="$HERE/build/ios-path-$NAME.log"
mkdir -p "$HERE/build" "$RUN"
printf 'VOMETA\t%s (Simulator)\t%s\t%s\n' "$TYPE" "$RUNTIME" "$(xcodebuild -version | tr '\n' ' ' | sed 's/ *$//')" > "$LOG"
# xcodebuild hands TEST_RUNNER_* variables to the UI test (without the prefix).
(cd "$HERE/ios-app" && TEST_RUNNER_TARGET_APP="$TARGET" TEST_RUNNER_TAPS="$TAPS" xcodebuild test -project Roles.xcodeproj \
  -scheme Roles -only-testing:"RolesUITests/RolesUITests/testPath" \
  -destination "id=$UDID" -derivedDataPath "$HERE/build/ios-uikit" CODE_SIGNING_ALLOWED=NO) >> "$LOG" 2>&1 \
  || die "FAILED: VoiceOver walk of $NAME (log: $LOG)"
python3 -I "$HERE/parse-voiceover.py" "$LOG" "$RUN/$NAME-voiceover.json" "$NAME" "$TARGET, path: ${TAPS:-none}"
echo "saved $RUN/$NAME-voiceover.json"
