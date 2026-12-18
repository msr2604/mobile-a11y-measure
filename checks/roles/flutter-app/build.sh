#!/usr/bin/env bash
# Build the Flutter roles app. Usage: build.sh apk|ios-sim   (FIXED=true builds the fixed variant)
# Generates the platform folders in build/ with `flutter create`, then adds our lib/ and pubspec.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
FLUTTER="${FLUTTER:-$(command -v flutter || echo "$HOME/development/flutter/bin/flutter")}"
OUT="$HERE/../build/flutter-app"
mkdir -p "$OUT"
[ -d "$OUT/android" ] || "$FLUTTER" create --org measure.roles --project-name rolesflutter --platforms android,ios "$OUT" >/dev/null
cp "$HERE/pubspec.yaml" "$OUT/" && rm -rf "$OUT/lib" "$OUT/test" && cp -R "$HERE/lib" "$OUT/"
cd "$OUT"
case "${1:-apk}" in
  apk) "$FLUTTER" build apk --debug --dart-define=FIXED="${FIXED:-false}" && echo "$OUT/build/app/outputs/flutter-apk/app-debug.apk" ;;
  ios-sim) "$FLUTTER" build ios --simulator --debug --dart-define=FIXED="${FIXED:-false}" && echo "$OUT/build/ios/iphonesimulator/Runner.app" ;;
  *) echo "usage: build.sh apk|ios-sim" >&2; exit 2 ;;
esac
