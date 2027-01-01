#!/bin/bash
# Simge ve açılış denemesi
set -x
O=android/out; P=io.github.osgiritli.kiyi; S(){ adb exec-out screencap -p > $O/$1.png; }
J(){ python3 android/cdp.py "$1"; }
{
adb install -r kiyi.apk; adb shell dumpsys package $P | grep -E "versionName|versionCode"; adb uninstall $P
adb install -r $O/deneme.apk; adb shell dumpsys package $P | grep -E "versionName|versionCode"
adb shell am start -n $P/app.kiyi.MainActivity; sleep 1; S 1; sleep 12; S 2
J "document.querySelector('h1').innerText+' '+document.querySelectorAll('.rit').length"
adb shell input keyevent KEYCODE_HOME; sleep 2; adb shell input swipe 540 1900 540 500 300; sleep 3; S 3
adb shell input swipe 540 1800 540 700 300; sleep 2; S 4
adb shell am start -a android.settings.APPLICATION_DETAILS_SETTINGS -d package:$P; sleep 3; S 5
adb logcat -d | grep -E "AndroidRuntime: (FATAL|java)" | tail
} > $O/gunluk.txt 2>&1
exit 0
