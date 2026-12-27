# the game's page on Roblox, through Open Cloud: name, words, settings, icon, banners.
#   page.py show | words | world | settings | icon | banners
# The words live in assets/page/deskripsi.txt, the pictures in assets/page/. The key is added by the network, never here.
import json,subprocess,sys,time,os
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));P=ROOT+'/assets/page/';UNI,PLACE,OWNER='10793158529','99504201291197','7761771682';A='https://apis.roblox.com/'
NAME='Guardian Rising';SERVER=12
BANNERS=[ # in the order of the page: picture, words for people who cannot see it (none repeats the icon; made by tools/forge/page/post3.py)
 ('a1_guardians.jpg','22 Guardians: a line of guardians in armor of fire, blood, eclipse, storm and tide'),
 ('a2_beasts.jpg','Spirit Beasts: a storm wolf calls down lightning on the foes of an island'),
 ('a3_bosses.jpg','17 Bosses: a swordsman faces the towering Void King'),
 ('a4_grow.jpg','+1 Chi every second: a guardian growing from a ribcage to a skeleton to an armored giant'),
 ('a5_friends.jpg','Play with friends: three players with their guardians standing behind them'),
 ('a6_realms.jpg','15 Realms: seven of them side by side, bamboo, embers, frost, abyss, red moon, stars and void')]
def call(m,u,body=None,form=None):
    c=['curl','-sS','--max-time','60','-X',m,A+u,'-w','\n%{http_code}']
    if body is not None: c+=['-H','Content-Type: application/json','--data',json.dumps(body)]
    for f in form or []: c+=['--form',f]
    o=subprocess.run(c,capture_output=True,text=True);t,_,k=o.stdout.rpartition('\n')
    try: j=json.loads(t)
    except Exception: j={'raw':t[:400],'err':o.stderr[:200]}
    return int(k or 0),j
def show():
    for u in('cloud/v2/universes/'+UNI,'cloud/v2/universes/%s/places/%s'%(UNI,PLACE),'assets/v1/assets/%s?readMask=icon,previews,displayName,description'%PLACE): k,j=call('GET',u);print(k,json.dumps(j,ensure_ascii=False,indent=1))
def words(): print(*call('PATCH','cloud/v2/universes/%s/places/%s?updateMask=displayName,description'%(UNI,PLACE),dict(displayName=NAME,description=open(P+'deskripsi.txt').read().strip())))
def world(): print(*call('PATCH','cloud/v2/universes/%s?updateMask=vrEnabled,privateServerPriceRobux'%UNI,dict(vrEnabled=False,privateServerPriceRobux=0))) # no VR controls; private servers for friends are free
def settings(): print(*call('PATCH','cloud/v2/universes/%s/places/%s?updateMask=serverSize'%(UNI,PLACE),dict(serverSize=SERVER)))
def upload(f,name):
    'the same file is never sent twice: its id is kept in tools/page.json'
    import hashlib
    B=ROOT+'/tools/page.json';ids=json.load(open(B)) if os.path.exists(B) else {};h=hashlib.sha256(open(f,'rb').read()).hexdigest()[:16];k=os.path.basename(f)
    if ids.get(k,{}).get('hash')==h: return ids[k]['id']
    r=json.dumps(dict(assetType='Image',displayName=name[:50],description='Guardian Rising game page',creationContext=dict(creator=dict(userId=OWNER)),assetPrivacy='OpenUse'))
    c,j=call('POST','assets/v1/assets',form=['request='+r,'fileContent=@%s;type=image/%s'%(f,'png' if f.endswith('png') else 'jpeg')])
    if c!=200: print('upload refused',k,c,j);sys.exit(1)
    for _ in range(40):
        if j.get('done'): break
        time.sleep(2);c,j=call('GET','assets/v1/'+j['path'])
    a=j.get('response',{}).get('assetId')
    if not a: print('no id',k,j);sys.exit(1)
    ids[k]=dict(id=a,hash=h);json.dump(ids,open(B,'w'),indent=1);print(k,a,j['response'].get('moderationResult'));return a
def send(mask,d):
    'curl reads ; and , in a form value as its own signs, so the request goes through a file'
    q=P+'.req.json';open(q,'w').write(json.dumps(dict(assetId=PLACE,**d)));r=call('PATCH','assets/v1/assets/%s?updateMask=%s'%(PLACE,mask),form=['request=<%s;type=application/json'%q]);os.remove(q);print(mask,r[0],json.dumps(r[1])[:600]);return r
def icon(): send('icon',dict(icon='assets/'+upload(P+'ikon.png','Guardian Rising icon')))
def banners(): send('previews',dict(previews=[dict(asset='assets/'+upload(P+f,'Guardian Rising '+f[2:-4]),altText=t) for f,t in BANNERS if os.path.exists(P+f)]))
if __name__=='__main__': [globals()[a]() for a in sys.argv[1:] if a in('show','words','world','settings','icon','banners')]
