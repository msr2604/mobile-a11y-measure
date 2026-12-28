#!/usr/bin/env bash
# Build the Flutter roles app.
# Usage: build.sh apk|ios-sim  -> prints the APK or .app path
#        build.sh version      -> prints the toolkit version, for the result file
#   LINK_URL=true gives the custom link a linkUrl (see lib/main.dart).
#   FLUTTER_TARGET=lib/heading_probe.dart builds the heading probe screen instead of the 16 controls.
#   FLUTTER=<path to the flutter tool> if it isn't on PATH.
# Generates the platform folders in build/ with `flutter create`, then adds our lib/ and pubspec.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
FLUTTER="${FLUTTER:-$(command -v flutter || echo "$HOME/development/flutter/bin/flutter")}"
[ -x "$FLUTTER" ] || { echo "flutter not found: put it on PATH or set FLUTTER=" >&2; exit 1; }
OUT="$HERE/../build/flutter-app"
DEFINE="--dart-define=LINK_URL=${LINK_URL:-false}"
FLUTTER_TARGET="${FLUTTER_TARGET:-lib/main.dart}"
prepare() {
  mkdir -p "$OUT"
  [ -d "$OUT/android" ] || "$FLUTTER" create --org measure.roles --project-name rolesflutter --platforms android,ios "$OUT" >/dev/null
  cp "$HERE/pubspec.yaml" "$OUT/" && rm -rf "${OUT:?}/lib" "${OUT:?}/test" && cp -R "$HERE/lib" "$OUT/"
  cd "$OUT"
}
case "${1:-}" in
  version) "$FLUTTER" --version | awk '/^Flutter /  && !seen++ {print $1, $2}' ;;
  apk) prepare; "$FLUTTER" build apk --debug -t "$FLUTTER_TARGET" "$DEFINE" >&2 && echo "$OUT/build/app/outputs/flutter-apk/app-debug.apk" ;;
  ios-sim) prepare; "$FLUTTER" build ios --simulator --debug -t "$FLUTTER_TARGET" "$DEFINE" >&2 && echo "$OUT/build/ios/iphonesimulator/Runner.app" ;;
  *) echo "usage: build.sh apk|ios-sim|version" >&2; exit 2 ;;
esac
