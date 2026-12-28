"""Uploads the two local meshes (grass, flowers) through the open Studio in edit mode, after the user's yes, and puts their ids into ModelData5. meshes.py"""
import sys,json,os
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/';sys.path.insert(0,R+'tools/forge');import send
D=R+'src/ServerStorage/Tools/ModelData5.luau';s=open(D).read();L=[]
for k in('localgrass','localbloom'):
    if '"'+k+'"' in s: d=json.load(open(R+f'assets/models/local/{k}.json'));L.append(dict(k=k,n='GR_Kit_'+k[5:],v=[x for q in d['v'] for x in q],f=d['f']))
if not L: sys.exit('nothing left')
o=send.raw('run_luau',{'code':send.LUA%json.dumps(L,separators=(',',':')),'timeout':50})
d=json.loads(json.loads(o)['returned'][0].split(' ',1)[1]);print(d)
for k,v in d.items():
    if v[0]: s=s.replace('"id":"'+k+'"','"id":"%s"'%v[0])
open(D,'w').write(s)
