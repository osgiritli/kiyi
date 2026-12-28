#!/bin/bash
# Öykünücüde: kur, aç, internetsiz görev ekle, kapat, yeniden aç
set -x
O=android/out; P=io.github.osgiritli.kiyi; S(){ adb exec-out screencap -p > $O/$1.png; }
adb install -r $O/deneme.apk
adb shell cmd connectivity airplane-mode enable; sleep 3
adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 15; S 1
T(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null; adb shell cat /sdcard/u.xml > $O/u.xml; python3 - "$1" <<'PY' | xargs -r adb shell input tap
import re,sys
s=open('android/out/u.xml',encoding='utf8').read()
for n in re.findall(r'<node [^>]*>',s):
    if re.search(r'(text|content-desc|resource-id)="'+sys.argv[1]+'"',n):
        a=list(map(int,re.findall(r'\d+',re.search(r'bounds="([^"]*)"',n)[1])));print((a[0]+a[2])//2,(a[1]+a[3])//2);break
PY
}
T "Hızlı ekle"; sleep 3; adb shell input text "deneme%s90%stl"; sleep 2; S 2; adb shell input keyevent 66; sleep 3
T "Hızlı ekle"; sleep 3; adb shell input text "sut%sal"; adb shell input keyevent 66; sleep 6; S 3
adb shell am force-stop $P; sleep 2; adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 10; S 4
T "Para"; sleep 2; S 5; adb shell input keyevent 4; sleep 2; S 6
adb logcat -d | grep -E "chromium|AndroidRuntime|app.kiyi" | tail -40 > $O/gunluk.txt
exit 0
