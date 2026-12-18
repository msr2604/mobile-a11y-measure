#!/usr/bin/env bash
# Build the Jetpack Compose roles app. Usage: build.sh  -> prints the APK path
# Uses `gradle` from PATH, else Gradle 9.9.3 from the local wrapper cache.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
GRADLE="$(command -v gradle || ls -d "$HOME"/.gradle/wrapper/dists/gradle-9.9.3-bin/*/gradle-9.9.3/bin/gradle | head -1)"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
cd "$HERE"
"$GRADLE" --quiet --project-cache-dir "$HERE/../build/compose-gradle" assembleDebug
echo "$HERE/app/build/outputs/apk/debug/app-debug.apk"
