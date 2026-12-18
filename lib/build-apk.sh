#!/usr/bin/env bash
# Build one check's Android app with plain SDK tools (no Gradle).
#
# Usage: lib/build-apk.sh <check-folder> <name>
#   Reads <check-folder>/android-app/{AndroidManifest.xml,src/**/*.java}
#   Writes <check-folder>/build/<name>.apk and prints its path.
# Env: ANDROID_HOME (default ~/Library/Android/sdk), ANDROID_PLATFORM (default android-36).
# Signs with ~/.android/debug.keystore (made once if missing), so rebuilt apps
# install over older ones without INSTALL_FAILED_UPDATE_INCOMPATIBLE.
set -euo pipefail
DIR="$(cd "${1:?usage: build-apk.sh <check-folder> <name>}" && pwd)"
NAME="${2:?usage: build-apk.sh <check-folder> <name>}"
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
JAR="$SDK/platforms/${ANDROID_PLATFORM:-android-36}/android.jar"
[ -f "$JAR" ] || { echo "missing $JAR (set ANDROID_HOME or ANDROID_PLATFORM)" >&2; exit 2; }
BT=$(find "$SDK/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)
[ -n "$BT" ] || { echo "no build-tools in $SDK" >&2; exit 2; }

OUT="$DIR/build"
rm -rf "$OUT/classes" "$OUT/dex" && mkdir -p "$OUT/classes" "$OUT/dex"  # keep other builds in the folder
"$BT/aapt2" link -o "$OUT/unsigned.apk" -I "$JAR" --manifest "$DIR/android-app/AndroidManifest.xml"
find "$DIR/android-app/src" -name '*.java' -print0 | xargs -0 javac --release 11 -classpath "$JAR" -d "$OUT/classes"
find "$OUT/classes" -name '*.class' -print0 | xargs -0 "$BT/d8" --lib "$JAR" --min-api 26 --output "$OUT/dex"
(cd "$OUT/dex" && zip -q -j "$OUT/unsigned.apk" classes.dex)
"$BT/zipalign" -f 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"

KS="$HOME/.android/debug.keystore"
if [ ! -f "$KS" ]; then
  mkdir -p "$(dirname "$KS")"
  keytool -genkeypair -keystore "$KS" -storepass android -keypass android -alias androiddebugkey \
    -dname "CN=Android Debug,O=Android,C=US" -keyalg RSA -validity 10000 -noprompt >/dev/null 2>&1
fi
"$BT/apksigner" sign --ks "$KS" --ks-pass pass:android --out "$OUT/$NAME.apk" "$OUT/aligned.apk"
echo "$OUT/$NAME.apk"
