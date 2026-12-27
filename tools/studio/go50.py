# reset buttons at the top of Admin > Give: only after the user's yes
import subprocess,sys,json,time,re,urllib.request
def sh(cmd,t):
    try: r=subprocess.run(cmd,shell=True,capture_output=True,text=True,timeout=t); o=r.stdout+r.stderr
    except subprocess.TimeoutExpired as e: o=(e.stdout or b'').decode() if isinstance(e.stdout,bytes) else (e.stdout or ''); o+=' TIMEOUT'
    return re.sub(r'(Bearer )[A-Za-z0-9._-]+',r'\1***',o)
def say(*a): print(time.strftime('%T'),*a,flush=True)
def live():
    o=sh('curl -s -m 20 "https://apis.roblox.com/assets/v1/assets/99504201291197/versions?maxPageSize=3"',30)
    try: return max([int(v['path'].split('/')[-1]) for v in json.loads(o)['assetVersions'] if v.get('published')] or [0])
    except Exception: return 0
INFO='''python3 -c "
from prof import tool
import json
s=tool('session_info',{}); k=json.loads(s[s.index('{'):]); r=k.get('roblox_place') or {}
print('INFO',json.dumps(dict(mode=k['mode'],loading=k.get('loading'),unsaved=k['unsaved_changes'],n=k['instances'],place=r.get('place_id'),v=r.get('version'),local=bool(r.get('local_copy')))))
print('FRONT' if k['mode']=='edit' and 'FRONT' in tool('run_luau',{'code':'task.wait(.15) return \\"FRONT\\"','target':'edit','timeout':4}) else 'BACK')"'''
OPEN='''python3 -c "
from prof import tool
print(tool('open_roblox_place',{'place_id':99504201291197,'local_copy':False,'discard_changes':True})[:300])"'''
start=live(); say('live version',start); end=time.time()+6600; told=0; opened=0; tries=0; mine=False
while time.time()<end:
    if start and live()>start: say('LIVE NOW',live()); sys.exit(0)
    o=sh(INFO,20); m=re.search(r'INFO (\{.*\})',o); k=json.loads(m[1]) if m else None
    if not k or k['mode']!='edit' or k['loading'] or '\nFRONT' not in o:
        if time.time()-told>120: say('waiting',k or 'RuStudio does not answer'); told=time.time()
        time.sleep(6); continue
    if k['place']!=99504201291197 and k['place'] is not None: say('another place is open',k); sys.exit(1)
    if k['unsaved'] and not mine and ' same True' in sh('python3 check_live.py live',60): mine=True # what is unsaved is exactly my build
    if k['unsaved'] and not mine: say('UNSAVED WORK THAT IS NOT MINE, look first',k); sys.exit(2)
    if k['local'] or k['place'] is None:
        if opened>=8: say('STAYS A LOCAL COPY',k); sys.exit(1)
        opened+=1; say('opening the real place',k,sh(OPEN,110)[:300].replace('\n',' ')); time.sleep(5); continue
    c=sh('python3 check_live.py live',60)
    if ' same True' not in c:
        mine=True
        q=sh('bash quick.sh base_48f.txt Admin',110); say('install',q.strip().splitlines()[-1:][0][:200] if q.strip() else ''); 
        if ' same True' not in q: tries+=1; 
        if tries>4: say('INSTALL FAILED'); sys.exit(1)
        if ' same True' not in q: time.sleep(5); continue
    say('publish',k); p=sh('python3 pub50.py 40',110); say(p.strip()[-700:]); time.sleep(8)
    v=live()
    for _ in range(12):
        if v>start: break
        time.sleep(8); v=live()
    if v>start: say('LIVE NOW',v); sys.exit(0)
    tries+=1
    if tries>25: say('NOT PUBLISHED'); sys.exit(1)
say('RuStudio never came back'); sys.exit(1)
