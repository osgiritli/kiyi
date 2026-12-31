#!/bin/bash
# Yayındaki imzalı APK güncellemeyi alıyor mu?
set -x
O=android/out; P=io.github.osgiritli.kiyi; S(){ adb exec-out screencap -p > $O/$1.png; }
{
date; curl -sI https://osgiritli.github.io/kiyi/index.html | grep -iE "last-mod|age|cache"; curl -s https://osgiritli.github.io/kiyi/index.html | grep -oE "SURUM='[^']*'|pipt" | sort | uniq -c
adb install -r kiyi.apk; adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 25; S 1
adb shell input keyevent KEYCODE_APP_SWITCH; sleep 3; S 2; adb shell input swipe 540 1200 540 100 200; sleep 3; echo "surec:"; adb shell pidof $P
adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 15; S 3
adb shell input keyevent KEYCODE_BACK; sleep 2; echo "geri tusundan sonra surec:"; adb shell pidof $P
adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 12; S 4
} > $O/gunluk.txt 2>&1
exit 0
