#!/usr/bin/env bash
# Boxes check, iOS side, on a real iPhone.
# Draws 24, 44 and 48 pt boxes natively and 24, 44 and 48 CSS px boxes in a WKWebView
# (same app) and in Safari, then saves what each one measured and a screenshot of each.
# The app is uninstalled at the end.
#
# Usage: checks/boxes/ios.sh <run-folder>
#   IOS_DEVICE=<iPhone name or UDID>   the paired iPhone (see: xcrun devicectl list devices)
#   TEAM=<Apple team ID>               signs the app; BUNDLE_PREFIX=<e.g. com.you.> if the ID is taken
#   SETTING=<name>                     tags the files, e.g. zoomed after turning on Display Zoom
#                                      (default: default)
#   The phone and this Mac must be on the same Wi-Fi (Safari loads the page from the Mac).
#   Writes <run-folder>/<setting>-{native,wkwebview,safari}.json and <setting>-{app,safari}.png.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/ios.sh
. "$HERE/../../lib/ios.sh"
[ $# -eq 1 ] || usage "checks/boxes/ios.sh <run-folder>"
RUN=$1 SETTING=${SETTING:-default}
[ -n "${IOS_DEVICE:-}" ] || die "set IOS_DEVICE to the iPhone's name or UDID"
[ -n "${TEAM:-}" ] || die "set TEAM=<Apple team ID> to sign the app"
PHONE=$(phone_lookup "$IOS_DEVICE")
[ -n "$PHONE" ] || die "no paired iPhone named or with UDID '$IOS_DEVICE'"
read -r UDID MODEL RUNTIME <<< "$PHONE"
BUNDLE_ID="${BUNDLE_PREFIX:-}measure.boxes"
BUILD="$HERE/build"
IP=$(ipconfig getifaddr en0 || ipconfig getifaddr en1) || die "no Wi-Fi address on this Mac"
mkdir -p "$RUN"
TMP=$(mktemp -d)

cleanup() {
  xcrun devicectl device uninstall app --device "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
  stop_server
  rm -rf "$TMP"
}
trap cleanup EXIT

echo "building the app for $MODEL"
(cd "$HERE/ios-app" && xcodebuild build -project Boxes.xcodeproj -scheme Boxes -destination "id=$UDID" \
  -derivedDataPath "$BUILD" -allowProvisioningUpdates DEVELOPMENT_TEAM="$TEAM" \
  BUNDLE_PREFIX="${BUNDLE_PREFIX:-}") > "$TMP/build.log" 2>&1 \
  || { tail -20 "$TMP/build.log" >&2; die "FAILED: build"; }
APP=$(find "$BUILD/Build/Products" -maxdepth 2 -name Boxes.app -type d | head -1)
xcrun devicectl device install app --device "$UDID" "$APP" >/dev/null

shot() { # name
  sleep 2
  xcrun devicectl device capture screenshot --device "$UDID" --destination "$RUN/$SETTING-$1.png" >/dev/null
}

# 1. The app: native boxes on top, WKWebView boxes below. Wait for both reports.
xcrun devicectl device process launch --device "$UDID" --terminate-existing "$BUNDLE_ID" >/dev/null
for name in native web; do
  for _ in $(seq 1 20); do
    xcrun devicectl device copy from --device "$UDID" --domain-type appDataContainer \
      --domain-identifier "$BUNDLE_ID" --source "Documents/$name.json" --destination "$TMP/$name.json" \
      >/dev/null 2>&1 && break
    sleep 1
  done
  [ -s "$TMP/$name.json" ] || die "FAILED: the app wrote no $name.json"
done
shot app
mv "$TMP/native.json" "$RUN/$SETTING-native.json"
mv "$TMP/web.json" "$RUN/$SETTING-wkwebview.json"
echo "done app"

# 2. Safari, loading the same page from this Mac.
REPORTS="$TMP/safari.jsonl"
BIND="$IP" start_server "$REPORTS"
xcrun devicectl device process launch --device "$UDID" --terminate-existing \
  --payload-url "http://$IP:$PORT/boxes/page.html?label=safari" com.apple.mobilesafari >/dev/null
wait_for_report "$REPORTS" safari 0 || die "FAILED: Safari sent no report (same Wi-Fi?)"
shot safari
tail -1 "$REPORTS" > "$RUN/$SETTING-safari.json"
echo "done safari"

json_row model "$MODEL" runtime "$RUNTIME" setting "$SETTING" \
  xcode "$(xcodebuild -version | head -1)" date "$(date -u +%FT%TZ)" > "$RUN/$SETTING-device.json"
save_ios_device "$RUN" "$MODEL" "$RUNTIME" iPhone
echo "saved $RUN/$SETTING-*"
