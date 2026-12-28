#!/bin/bash
# Öykünücüde (1080x2400): kur, aç, internetsiz kayıt ekle, kapat, yeniden aç
set -x
O=android/out; P=io.github.osgiritli.kiyi; S(){ adb exec-out screencap -p > $O/$1.png; }
ac(){ adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 12; }
adb install -r $O/deneme.apk
adb shell cmd connectivity airplane-mode enable; sleep 3
ac; adb shell input tap 326 1361; sleep 3
adb shell input tap 538 2253; sleep 5; adb shell input text "deneme%s90%stl"; sleep 2; S 1; adb shell input keyevent 66; sleep 4
adb shell input tap 538 2253; sleep 5; adb shell input text "sut%sal"; adb shell input keyevent 66; sleep 7; S 2
adb shell am force-stop $P; sleep 2; ac; adb shell input swipe 500 1900 500 700; sleep 2; S 3
adb shell input tap 748 2253; sleep 3; S 4; adb shell input keyevent 4; sleep 3; S 5
adb shell cmd uimode night yes; sleep 6; S 6
adb logcat -d | grep -E "AndroidRuntime: (FATAL|java)|CONSOLE" | tail -20 > $O/gunluk.txt
exit 0
