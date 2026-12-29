"""Deneme derlemesinde sayfada komut çalıştırır: cdp.py "ifade" """
import json,re,subprocess,sys,urllib.request,websocket
sh=lambda c:subprocess.run(c,shell=True,capture_output=True,text=True).stdout
s=re.findall(r'webview_devtools_remote_\d+',sh('adb shell cat /proc/net/unix'))[-1]
sh('adb forward tcp:9333 localabstract:'+s)
t=[x for x in json.load(urllib.request.urlopen('http://127.0.0.1:9333/json')) if 'kiyi' in x['url']][0]
w=websocket.create_connection(t['webSocketDebuggerUrl'],suppress_origin=True)
w.send(json.dumps({'id':1,'method':'Runtime.evaluate','params':{'expression':sys.argv[1],'userGesture':True,'awaitPromise':True,'returnByValue':True}}))
print(json.loads(w.recv())['result'].get('result',{}).get('value'))
