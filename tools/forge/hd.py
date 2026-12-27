"""The large sheets of the effect films: assets/films_hd/<film>_1..4.png, 1024, four drawings of 512 each (painted with
FILM_K=2 films.py / ink.py, then cut, because Roblox makes a picture above 1024 smaller again). Sends them to the owner's
account and writes their ids into Icons.luau as hd = { ... }. What was sent already is not sent again.
hd.py list | send [films] | write"""
import os,re,sys,json,hashlib,time
from concurrent.futures import ThreadPoolExecutor
HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE+'/..');ROOT=os.path.abspath(HERE+'/../..');ICONS=ROOT+'/src/ReplicatedStorage/Shared/Icons.luau';D=ROOT+'/assets/films_hd/';B=HERE+'/hd.json'
A=sorted({f.rsplit('_',1)[0] for f in os.listdir(D)});ids=json.load(open(B)) if os.path.exists(B) else {}
def send(k):
    import page
    r=json.dumps(dict(assetType='Image',displayName='GR film '+k,description='Guardian Rising effect',creationContext=dict(creator=dict(userId=page.OWNER)),assetPrivacy='OpenUse'))
    for wait in (0,8,20,30):
        time.sleep(wait);c,j=page.call('POST','assets/v1/assets',form=['request='+r,f'fileContent=@{D}{k}.png;type=image/png'])
        if c!=429: break
    if c!=200: return k,None,(c,str(j)[:200])
    for _ in range(40):
        if j.get('done'): break
        time.sleep(2);c,j=page.call('GET','assets/v1/'+j['path'])
    a=j.get('response',{});return k,a.get('assetId'),a.get('moderationResult')
def write():
    s=open(ICONS).read()
    for n in A:
        if all(f'{n}_{q}' in ids for q in (1,2,3,4)):
            s,c=re.subn(r'(\n\t\t%s = \{ id = id\("\d+"\))(, hd = \{[^}]*\})?'%n,r'\1, hd = { %s }'%', '.join('id("%s")'%ids[f'{n}_{q}']['id'] for q in (1,2,3,4)),s);assert c==1,n;print('hd',n)
    open(ICONS,'w').write(s)
if sys.argv[1]=='list': print(len(A),A,'sent',len(ids))
elif sys.argv[1]=='write': write()
elif sys.argv[1]=='send':
    todo=[f'{n}_{q}' for n in sys.argv[2:] or A for q in (1,2,3,4)];h={k:hashlib.sha256(open(D+k+'.png','rb').read()).hexdigest()[:16] for k in todo};todo=[k for k in todo if ids.get(k,{}).get('hash')!=h[k]]
    with ThreadPoolExecutor(4) as p:
        for k,a,m in p.map(send,todo):
            print(k,a,m,flush=True)
            if a: ids[k]=dict(id=a,hash=h[k]);json.dump(ids,open(B,'w'),indent=1)
