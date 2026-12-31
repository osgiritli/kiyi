#!/bin/bash
# 1) Yayındaki eski APK zorla durdurunca güncelleniyor mu  2) Yeni APK kapatmadan güncelleniyor mu
set -x
O=android/out; P=io.github.osgiritli.kiyi; S(){ adb exec-out screencap -p > $O/$1.png; }
J(){ python3 android/cdp.py "$1"; }
ac(){ adb shell am start -W -n $P/app.kiyi.MainActivity >/dev/null; }
{
adb install -r kiyi.apk; ac; sleep 25; adb shell am force-stop $P; sleep 2; ac; sleep 12; S 1
adb uninstall $P; adb install -r $O/deneme.apk; ac; sleep 6
echo "ilk surum:"; J "document.querySelector('#hello [data-a=set]').click();[...document.querySelectorAll('#sb .soft')].pop().innerText"; J "document.querySelector('[data-a=close]').click()"
sleep 24; echo "serit:"; J "document.querySelector('.yns')?.innerText"; S 2
J "document.querySelector('[data-a=sug]').click()"; sleep 8; J "document.querySelector('[data-a=tazele]').click()"; sleep 6
echo "yenileyince:"; J "document.querySelector('#hello [data-a=set]').click();[...document.querySelectorAll('#sb .soft')].pop().innerText+' aliskanlik '+document.querySelectorAll('.hab').length"; S 3
J "document.querySelector('[data-a=close]').click()"; sleep 1; S 4
adb shell input keyevent KEYCODE_HOME; sleep 62; ac; sleep 10; echo "one gelince:"; J "document.querySelectorAll('.yns').length+' '+document.querySelectorAll('.hab').length"
adb shell am force-stop $P; sleep 1; adb shell cmd connectivity airplane-mode enable; sleep 2; ac; sleep 10; echo "ucak modu:"; J "document.querySelectorAll('.hab').length"; S 5
adb logcat -d | grep -E "AndroidRuntime: (FATAL|java)" | tail
} > $O/gunluk.txt 2>&1
exit 0
