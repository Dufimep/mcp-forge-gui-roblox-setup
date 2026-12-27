"""Saves the game's own pictures on the owner's Roblox account through Open Cloud (the key is added on the way, never seen here).
cloudpics.py <seconds> [floors|skies|title] [names]   |  cloudpics.py --list      Resumable: tools/cloudpics.json keeps name -> Image id."""
import sys,os,json,time,subprocess,glob
from concurrent.futures import ThreadPoolExecutor
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/';J=R+'tools/cloudpics.json';DONE=json.load(open(J)) if os.path.exists(J) else {};USER='7761771682'
def curl(*a): r=subprocess.run(['curl','-s','--max-time','60',*a],capture_output=True,text=True);return r.stdout
def pre(f): return 'floor_' if '/floors/' in f else 'title_' if '/title/' in f else 'sky_'
def send(f):
    n=os.path.basename(f).rsplit('.',1)[0];key=pre(f)+n
    if key in DONE: return key,DONE[key]
    req=json.dumps({'assetType':'Image','displayName':'GR_'+key,'description':'Guardian Rising picture','creationContext':{'creator':{'userId':USER}}});mime='image/png' if f.endswith('png') else 'image/jpeg'
    for t in range(4):
        o=curl('-X','POST','https://apis.roblox.com/assets/v1/assets','--form-string','request='+req,'-F',f'fileContent=@{f};type={mime}')
        try: d=json.loads(o)
        except Exception: d={}
        op=d.get('path') or d.get('operationId') and 'operations/'+d['operationId']
        if op: break
        if 'RESOURCE_EXHAUSTED' in o or 'Too many' in o or not o: time.sleep(6*(t+1));continue
        return key,'refused: '+o[:240]
    else: return key,'busy: '+o[:200]
    for i in range(20):
        time.sleep(1+i*.4)
        try: d=json.loads(curl(f'https://apis.roblox.com/assets/v1/{op}'))
        except Exception: continue
        if d.get('done'):
            r=d.get('response') or {}
            if r.get('assetId'): return key,int(r['assetId'])
            return key,'failed: '+json.dumps(d)[:240]
    return key,'no answer yet '+op
if __name__=='__main__':
    if sys.argv[1]=='--list': print(json.dumps(DONE,indent=0));sys.exit()
    t0=time.time();what=sys.argv[2:3] or ['floors','skies'];names=sys.argv[3].split(',') if len(sys.argv)>3 else None;L=[f for w in what for f in sorted(glob.glob(R+f'assets/{w}/*.*')) if not names or any(os.path.basename(f).startswith(n) for n in names)]
    L=[f for f in L if pre(f)+os.path.basename(f).rsplit('.',1)[0] not in DONE];bad=[]
    with ThreadPoolExecutor(3) as P:
        while L and time.time()-t0<float(sys.argv[1]) and len(bad)<3:
            b,L=L[:3],L[3:]
            for k,v in P.map(send,b):
                if isinstance(v,int): DONE[k]=v
                else: bad.append((k,v))
            json.dump(DONE,open(J,'w'))
    print('saved',len(DONE),'left',len(L),*bad,sep='\n')
