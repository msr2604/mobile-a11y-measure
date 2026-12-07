#!/usr/bin/env bash
# Build the font-scale check APK with plain SDK tools (no Gradle).
# Usage: checks/fontscale/build.sh   -> checks/fontscale/build/fontscale.apk
set -euo pipefail
SDK=${ANDROID_HOME:-$HOME/Library/Android/sdk}
TOOLS=("$SDK"/build-tools/*)
BT=${TOOLS[${#TOOLS[@]}-1]}
JAR="$SDK/platforms/android-36/android.jar"
HERE=$(cd "$(dirname "$0")" && pwd)
OUT="$HERE/build"
rm -rf "$OUT" && mkdir -p "$OUT/classes" "$OUT/dex"
"$BT/aapt2" link -o "$OUT/base.apk" -I "$JAR" --manifest "$HERE/android-app/AndroidManifest.xml"
javac --release 11 -classpath "$JAR" -d "$OUT/classes" "$HERE"/android-app/src/measure/fontscale/*.java
find "$OUT/classes" -name '*.class' -print0 | xargs -0 "$BT/d8" --lib "$JAR" --min-api 26 --output "$OUT/dex"
cp "$OUT/base.apk" "$OUT/unsigned.apk"
(cd "$OUT/dex" && zip -q -j "$OUT/unsigned.apk" classes.dex)
"$BT/zipalign" -f 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
KS="$OUT/debug.keystore"
keytool -genkeypair -keystore "$KS" -storepass android -keypass android -alias debug \
  -dname "CN=debug" -keyalg RSA -validity 365 -noprompt >/dev/null 2>&1
"$BT/apksigner" sign --ks "$KS" --ks-pass pass:android --out "$OUT/fontscale.apk" "$OUT/aligned.apk"
echo "$OUT/fontscale.apk"
