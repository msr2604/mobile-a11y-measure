#!/usr/bin/env bash
# Build the Jetpack Compose roles app.
# Usage: build.sh apk      -> prints the APK path
#        build.sh version  -> prints the toolkit version, for the result file
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
case "${1:-}" in
  version) echo "Jetpack Compose BOM $(sed -n 's/.*compose-bom:\([0-9.]*\).*/\1/p' "$HERE/app/build.gradle.kts")" ;;
  apk) (cd "$HERE" && ./gradlew --quiet assembleDebug) && echo "$HERE/app/build/outputs/apk/debug/app-debug.apk" ;;
  *) echo "usage: build.sh apk|version" >&2; exit 2 ;;
esac
