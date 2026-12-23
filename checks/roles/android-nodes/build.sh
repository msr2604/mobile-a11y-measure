#!/usr/bin/env bash
# Build Nodes.java into a dex file that app_process can run, and print its path.
# Env: ANDROID_HOME, ANDROID_PLATFORM (same defaults as lib/build-apk.sh).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
JAR="$SDK/platforms/${ANDROID_PLATFORM:-android-36}/android.jar"
[ -f "$JAR" ] || { echo "missing $JAR (set ANDROID_HOME or ANDROID_PLATFORM)" >&2; exit 2; }
BT=$(find "$SDK/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)
[ -n "$BT" ] || { echo "no build-tools in $SDK" >&2; exit 2; }
OUT="$HERE/../build/nodes"
rm -rf "$OUT" && mkdir -p "$OUT/classes"
javac --release 11 -classpath "$JAR" -d "$OUT/classes" "$HERE/Nodes.java"
find "$OUT/classes" -name '*.class' -print0 | xargs -0 "$BT/d8" --lib "$JAR" --min-api 26 --output "$OUT"
echo "$OUT/classes.dex"
