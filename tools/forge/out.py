"""Builds every figure, gives it its joints, and writes what the game and the uploader need: out/<Folder>.<name>.json"""
import sys,json,hashlib,traceback,os;sys.path.insert(0,'.')
import soft,guardians,beasts,folk,wild,rare,varekh,caldrith,gear,salv,salvwear
from core import *
OUT=os.environ.get('FORGE_OUT','/tmp/claude-0/s/451803826324/scratchpad/m3/out');os.makedirs(OUT,exist_ok=True)
def make(kind,i):
    f=guardians.build(i) if kind=='g' else {'b':beasts,'f':folk,'w':wild,'r':rare,'v':varekh,'c':caldrith,'x':salv}[kind].ALL[i]();f.bake();(caldrith.even(f) if kind in 'cx' else 0);soft.rig(f);return f
LIST=[('t',i) for i in gear.ALL]+[('w',i) for i in wild.ALL]+[('r',i) for i in rare.ALL]+[('v',i) for i in varekh.ALL]+[('c',i) for i in caldrith.ALL]+[('x',i) for i in salv.ALL]+[('g',i) for i in guardians.ALL]+[('b',i) for i in beasts.ALL]+[('f',i) for i in folk.ALL]
try:
    import land,farland,wishset,lobby,vibe,smith;LAND={**land.ALL,**farland.ALL,**wishset.ALL,**lobby.ALL,**vibe.ALL,**smith.ALL};import base,arms;LAND.update(base.ALL);LAND.update(varekh.PROPS);LAND.update(caldrith.PROPS);LAND.update(salvwear.PROPS);LIST+=[('l',i) for i in LAND]
except ImportError: land=None
def write(kind,i):
    if kind=='l': f=LAND[i]();f.bake();(caldrith.even(f) if i.startswith(('tidecape','salvcape')) else 0);soft.sway(f)
    elif kind=='t': f=({**gear.ALL,**arms.ALL}[i])();f.bake()
    else: f=make(kind,i)
    e=export(f);e['folder']=getattr(f,'folder','Guardians');e['solidbox']=getattr(f,'boxes',None);n=0
    for m in e['meshes']:
        m['v']=[[round(a*1000) for a in v[:3]]+[round(a*100) for a in v[3:9]] for v in m['v']];m['key']=hashlib.md5(json.dumps([m['v'],m['f']]).encode()).hexdigest()[:14];n+=1
    json.dump(e,open(f"{OUT}/{e['folder']}.{e['name']}.json",'w'),separators=(',',':'));return n,f.tris()
if __name__=='__main__':
    a,b=(int(x) for x in sys.argv[1].split('/'));only=sys.argv[2].split(',') if len(sys.argv)>2 else None
    for n,(k,i) in enumerate(LIST):
        if n%b!=a or only and i not in only: continue
        try: print(k,i,*write(k,i))
        except Exception: print('!!',i,traceback.format_exc()[-500:])
