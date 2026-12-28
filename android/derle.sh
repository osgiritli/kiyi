#!/bin/bash
# İmzasız APK üretir: android/out/kiyi-imzasiz.apk
set -euo pipefail
cd "$(dirname "$0")"
BT=$(ls -d "$ANDROID_HOME"/build-tools/[0-9]* | grep -v rc | sort -V | tail -1)
PL=$(ls -d "$ANDROID_HOME"/platforms/android-[0-9]* | sort -V | tail -1)/android.jar
rm -rf out; mkdir -p out/assets out/cls
cp ../index.html ../manifest.webmanifest ../icon-192.png ../icon-512.png out/assets/
"$BT/aapt2" compile --dir res -o out/res.zip
"$BT/aapt2" link -I "$PL" --manifest AndroidManifest.xml -A out/assets --min-sdk-version 26 --target-sdk-version 34 --version-code 1 --version-name 1.0 -o out/a.apk out/res.zip
javac -encoding UTF-8 --release 11 -cp "$PL" -d out/cls $(find src -name '*.java')
"$BT/d8" --lib "$PL" --min-api 26 --output out $(find out/cls -name '*.class')
(cd out && zip -q a.apk classes.dex)
"$BT/zipalign" -p -f 4 out/a.apk out/kiyi-imzasiz.apk
cp "$BT/lib/apksigner.jar" out/
