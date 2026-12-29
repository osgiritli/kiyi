"""Deneme derlemesinde sayfada komut çalıştırır: cdp.py "ifade" """
import json,re,subprocess,sys,urllib.request,websocket
sh=lambda c:subprocess.run(c,shell=True,capture_output=True,text=True).stdout
s='webview_devtools_remote_'+sh('adb shell pidof io.github.osgiritli.kiyi').strip()
sh('adb forward tcp:9333 localabstract:'+s)
L=json.load(urllib.request.urlopen('http://127.0.0.1:9333/json'))
if not [x for x in L if x['type']=='page']: sys.exit(s+' '+json.dumps(L))
t=[x for x in L if x['type']=='page'][0]
w=websocket.create_connection(t['webSocketDebuggerUrl'],suppress_origin=True)
w.send(json.dumps({'id':1,'method':'Runtime.evaluate','params':{'expression':sys.argv[1],'userGesture':True,'awaitPromise':True,'returnByValue':True}}))
print(json.loads(w.recv())['result'].get('result',{}).get('value'))
