#!/bin/bash
# Öykünücüde: yolculuk, bildirim izni, ekran kapalıyken bitiş, dönüş
set -x
O=android/out; P=io.github.osgiritli.kiyi; S(){ adb exec-out screencap -p > $O/$1.png; }
J(){ python3 android/cdp.py "$1"; }
N(){ adb shell dumpsys notification --noredact | grep -E "NotificationRecord.*kiyi|android.title=|android.text=|channel=" | head -${1:-8}; }
{
adb install -r $O/deneme.apk; adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 12; adb shell input tap 326 1361; sleep 2
J "document.querySelector('.plus').click();document.querySelector('#q').value='acil rapor yaz';document.querySelector('[data-a=save]').click()"; sleep 1
J "document.querySelector('.yol').click();setTimeout(()=>{document.querySelector('[data-a=pset]').click();document.querySelector('#p1').value='1';document.querySelector('[data-a=save]').click()},300)"; sleep 4; S 1
adb shell uiautomator dump /sdcard/u.xml; adb shell cat /sdcard/u.xml > $O/u.xml
XY=$(python3 -c "
import re
for n in re.findall(r'<node [^>]*>',open('$O/u.xml',encoding='utf8').read()):
    if 'permission_allow_button' in n:
        a=list(map(int,re.findall(r'\d+',re.search(r'bounds=\"([^\"]*)\"',n)[1])));print((a[0]+a[2])//2,(a[1]+a[3])//2);break
")
adb shell input tap $XY; sleep 2; echo "izin:"; adb shell dumpsys package $P | grep -m1 POST_NOTIFICATIONS:
echo "yolda bildirimi:"; N; S 2
J "document.querySelector('[data-a=pbirak]').click();setTimeout(()=>document.querySelector('.yol').click(),300)"; sleep 2; echo "yeni:"; J "document.querySelector('#pt').innerText"
adb shell dumpsys alarm | grep -A3 -m2 "$P" | head -8
adb shell input keyevent KEYCODE_SLEEP; sleep 2; adb shell dumpsys deviceidle force-idle; echo "ekran:"; adb shell dumpsys power | grep -m1 mWakefulness=
sleep 66
echo "bitince bildirim:"; N; echo "titresim:"; adb shell dumpsys vibrator_manager | grep -iE "kiyi" | tail -3
adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard; sleep 2; S 3; adb shell cmd statusbar expand-notifications; sleep 3; S 4; adb shell cmd statusbar collapse; sleep 1
adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 5; echo "donunce:"; J "document.querySelector('.pi').innerText+' '+document.querySelector('.pa p').innerText"; S 5
J "document.querySelector('[data-a=pset]').click();document.querySelector('#pe-1').click();document.querySelector('[data-a=save]').click();setTimeout(()=>document.querySelector('[data-a=pyol]').click(),500)"; sleep 4
echo "acik ekran:"; adb shell dumpsys window windows | grep -E "KEEP_SCREEN_ON|sbrt=" | head -3
J "document.querySelector('[data-a=pbirak]').click()"; sleep 2; echo "iptal sonrasi:"; N 3; adb shell dumpsys window windows | grep -cE "sbrt="; S 6
adb logcat -d | grep -E "AndroidRuntime: (FATAL|java)|CONSOLE" | tail -20
} > $O/gunluk.txt 2>&1
exit 0
