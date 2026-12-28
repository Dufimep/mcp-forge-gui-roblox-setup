# waits until RuStudio answers in edit mode, checks that nothing of the owner's is in the folders I replace, then installs the whole build. Never publishes.
import subprocess,sys,json,time,re
def sh(c,t):
    try: r=subprocess.run(c,shell=True,capture_output=True,text=True,timeout=t);o=r.stdout+r.stderr
    except subprocess.TimeoutExpired as e: o=(e.stdout or b'').decode() if isinstance(e.stdout,bytes) else (e.stdout or '');o+=' TIMEOUT'
    return re.sub(r'(Bearer )[A-Za-z0-9._-]+',r'\1***',o)
def say(*a): print(time.strftime('%T'),*a,flush=True)
INFO='''python3 -c "
from prof import tool
import json
s=tool('session_info',{}); k=json.loads(s[s.index('{'):]); r=k.get('roblox_place') or {}
print('INFO',json.dumps(dict(mode=k['mode'],loading=k.get('loading'),unsaved=k['unsaved_changes'],n=k['instances'],place=r.get('place_id'),v=r.get('version'),local=bool(r.get('local_copy')))))
print('FRONT' if k['mode']=='edit' and 'FRONT' in tool('run_luau',{'code':'task.wait(.15) return \\"FRONT\\"','target':'edit','timeout':4}) else 'BACK')"'''
rd=lambda f:dict((l.rsplit('\t',1)) for l in open(f).read().split('\n') if '\t' in l)
end=time.time()+6900;told=0;mine=False;tries=0
while time.time()<end:
    o=sh(INFO,20);m=re.search(r'INFO (\{.*\})',o);k=json.loads(m[1]) if m else None
    if not k or k['mode']!='edit' or k['loading'] or '\nFRONT' not in o:
        if time.time()-told>300: say('waiting',k or 'no answer');told=time.time()
        time.sleep(5);continue
    if k['place']!=99504201291197 or k['local']: say('another place or a local copy',k);sys.exit(1)
    c=sh('python3 check_live.py live',60)
    if ' same True' in c: say('INSTALLED',k);sys.exit(0)
    if k['unsaved'] and not mine: say('UNSAVED WORK THAT IS NOT MINE',k);sys.exit(2)
    if not mine:
        if 'TIMEOUT' in sh('python3 studio_paths.py',110): continue
        a,b=rd('base50f_paths.txt'),rd('studio_paths.txt');x=[q for q in b if (q not in a or int(b[q])>int(a[q])) and re.match(r'Workspace/Map|ServerStorage/(Kit|Tools|GR_)|ReplicatedStorage/(Assets|Shared|Remotes)|ServerScriptService|ReplicatedFirst|StarterPlayer|Lighting',q)]
        say('paths in Studio',len(b),'not from my build',x[:12])
        if [q for q in x if 'GR_Staging' not in q]: say('SOMETHING OF THE OWNER IS THERE');sys.exit(3)
        mine=True
    q=sh('python3 -u install.py',400);say(q.strip()[-900:]);tries+=1
    if 'CHANGED BY SOMEONE' in q or tries>8: say('STOPPED');sys.exit(1)
say('RuStudio never came');sys.exit(1)
