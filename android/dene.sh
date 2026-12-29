#!/bin/bash
# Öykünücüde: gerçek hava verisi, sonra uçak modunda yeniden aç
set -x
O=android/out; P=io.github.osgiritli.kiyi; S(){ adb exec-out screencap -p > $O/$1.png; }
ac(){ adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 12; }
J(){ python3 android/cdp.py "$1"; }
{
adb install -r $O/deneme.apk; ac; adb shell input tap 326 1361; sleep 2
J "document.querySelector('.hvp').click();document.querySelector('#sr').value='izmir';document.querySelector('[data-a=ara]').click()"; sleep 6
echo "arama:"; J "document.querySelector('#srs').innerText"; S 1
J "document.querySelector('[data-a=yer1]').click()"; sleep 8
echo "tahmin:"; J "document.querySelector('#sb').innerText"; S 2
J "document.querySelector('[data-a=close]').click()"; sleep 6
echo "ust:"; J "document.querySelector('.hvp').innerText"; S 3
J "document.querySelector('.sns [data-a=sans]').click();document.querySelector('#sn').value='Vapura yetiştim';document.querySelector('[data-a=save]').click()"; sleep 7
adb shell cmd connectivity airplane-mode enable; sleep 3; adb shell am force-stop $P; sleep 2; ac
echo "ucak modu:"; J "document.querySelector('.hvp').innerText+' | '+document.querySelector('.snb').innerText"; S 4
J "document.querySelector('.sns').scrollIntoView()"; sleep 1; S 5; J "document.querySelector('.slp').scrollIntoView({block:'center'})"; sleep 1; S 6
adb logcat -d | grep -E "AndroidRuntime: (FATAL|java)|CONSOLE" | tail -20
} > $O/gunluk.txt 2>&1
exit 0
