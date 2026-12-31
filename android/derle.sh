#!/bin/bash
# İmzasız APK üretir: android/out/kiyi-imzasiz.apk
set -euo pipefail
cd "$(dirname "$0")"
BT=$(ls -d "$ANDROID_HOME"/build-tools/[0-9]* | grep -v rc | sort -V | tail -1)
PL=$(ls -d "$ANDROID_HOME"/platforms/android-[0-9]* | sort -V | tail -1)/android.jar
rm -rf out; mkdir -p out/assets out/cls
cp ../index.html ../manifest.webmanifest ../icon-192.png ../icon-512.png out/assets/
"$BT/aapt2" compile --dir res -o out/res.zip
link() { "$BT/aapt2" link "$@" -I "$PL" --manifest AndroidManifest.xml -A "$V" --min-sdk-version 26 --target-sdk-version 34 --version-code 4 --version-name 3.1 out/res.zip; }
V=out/assets; link -o out/a.apk
# Deneme derlemesi eski sürüm numarası taşır, güncelleme yolu sınansın
cp -r out/assets out/eski; sed -i "s/const SURUM='[0-9.]*'/const SURUM='2026.01.01.1'/" out/eski/index.html
V=out/eski; link --debug-mode -o out/b.apk
javac -encoding UTF-8 --release 11 -cp "$PL" -d out/cls $(find src -name '*.java')
"$BT/d8" --lib "$PL" --min-api 26 --output out $(find out/cls -name '*.class')
(cd out && zip -q a.apk classes.dex && zip -q b.apk classes.dex)
"$BT/zipalign" -p -f 4 out/a.apk out/kiyi-imzasiz.apk
"$BT/zipalign" -p -f 4 out/b.apk out/deneme-imzasiz.apk
cp "$BT/lib/apksigner.jar" out/
