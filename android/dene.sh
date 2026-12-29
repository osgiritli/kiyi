#!/bin/bash
# Öykünücüde: kur, internetsiz kayıt ekle, kapat aç, takvim, fotoğraf seçici, yedek dosyası
set -x
O=android/out; P=io.github.osgiritli.kiyi; S(){ adb exec-out screencap -p > $O/$1.png; }
ac(){ adb shell am start -W -n $P/app.kiyi.MainActivity; sleep 12; }
J(){ python3 android/cdp.py "$1"; }
K(){ J "(async()=>{const b=ms=>new Promise(r=>setTimeout(r,ms));document.querySelector('.plus').click();await b(300);document.querySelector('#q').value='$1';document.querySelector('[data-a=save]').click();await b(500);return document.querySelector('#toast').innerText})()"; }
{
python3 - <<'PY'
import struct,zlib
w,h=300,200;d=b''.join(b'\0'+bytes([200,80+y//2,60])*w for y in range(h))
c=lambda t,b:struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
open('/tmp/foto.png','wb').write(b'\x89PNG\r\n\x1a\n'+c(b'IHDR',struct.pack('>2I5B',w,h,8,2,0,0,0))+c(b'IDAT',zlib.compress(d))+c(b'IEND',b''))
PY
adb push /tmp/foto.png /sdcard/Pictures/foto.png; adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/foto.png
adb install -r $O/deneme.apk
adb shell cmd connectivity airplane-mode enable; sleep 3
ac; adb shell input tap 326 1361; sleep 3
K "bugün 21:00-22:30 Film"; K "acil rapor"; K "90 tl kahve"; K "hedef: Kaş gezisi"
J "document.querySelector('[data-a=sug]').click()"
adb shell am force-stop $P; sleep 2; ac; S 1
J "document.querySelector('nav [data-id=gorev]').click();document.querySelector('[data-id=hafta]').click()"; sleep 2; S 2
echo "surukle once:"; J "document.querySelector('.blk.ev').scrollIntoView({block:'center'});JSON.stringify(document.querySelector('.blk.ev').getBoundingClientRect().toJSON())+devicePixelRatio+' '+document.querySelector('.blk.ev').innerText"
XY=$(J "(()=>{const r=document.querySelector('.blk.ev').getBoundingClientRect(),d=devicePixelRatio;return Math.round((r.x+r.width/2)*d)+' '+Math.round((r.y+r.height/2)*d+$(adb shell dumpsys window | grep -oE 'statusBars[^]]*\]\[[0-9]+,[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo 128))})()")
set -- $XY; adb shell input draganddrop $1 $2 $1 $(( $2 - 250 )) 2500; sleep 2
echo "surukle sonra:"; J "document.querySelector('.blk.ev').innerText+' '+document.querySelector('#toast').innerText"
J "document.querySelector('[data-a=tab][data-id=bugun]').click();document.querySelector('[data-a=set]').click();setTimeout(()=>document.querySelector('#ff').click(),300)"; sleep 6; S 3
adb shell uiautomator dump /sdcard/u.xml; adb shell cat /sdcard/u.xml > $O/u.xml
XY=$(python3 - <<'PY'
import re
s=open('android/out/u.xml',encoding='utf8').read()
for n in re.findall(r'<node [^>]*>',s):
    if re.search(r'(text|content-desc)="[^"]*(foto\.png|Photo taken)',n) or 'icon_thumb' in n:
        a=list(map(int,re.findall(r'\d+',re.search(r'bounds="([^"]*)"',n)[1])));print((a[0]+a[2])//2,(a[1]+a[3])//2);break
PY
)
[ -n "$XY" ] && adb shell input tap $XY; sleep 5
echo "onizleme:"; J "!!document.querySelector('#fp img')"
J "document.querySelector('[data-a=save]').click()"; sleep 3; S 4
sleep 35; echo "yedek:"; adb shell ls -la /sdcard/Download/Kiyi; adb shell cat "/sdcard/Download/Kiyi/*.json" | head -c 300
echo; J "KiyiApk.kaydet('deneme.csv','text/csv','bir')&&KiyiApk.kaydet('deneme.csv','text/csv','iki')"; adb shell ls /sdcard/Download/Kiyi; adb shell cat /sdcard/Download/Kiyi/deneme.csv
adb shell am force-stop $P; sleep 2; ac; S 5
J "document.querySelector('nav [data-id=defter]').click();document.querySelector('.scr [data-id=gelisim]').click()"; sleep 2; S 6
adb logcat -d | grep -E "AndroidRuntime: (FATAL|java)|CONSOLE" | tail -20
} > $O/gunluk.txt 2>&1
exit 0
