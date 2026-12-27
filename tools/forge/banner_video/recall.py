import sys,subprocess,os
from concurrent.futures import ThreadPoolExecutor as X
S='/tmp/claude-0/s/451803826324/scratchpad/';sys.path.insert(0,S+'tr');import shots
def one(n):
    s=shots.S[n]
    if s['kind']=='merge': return
    f=24;T=','.join('%.4f'%(s['t0']+i/f) for i in range(int(round((s['t1']-s['t0'])*f))));ui='cine'+(',mob='+s['mob'] if s.get('mob') else '')+(',with='+s['with_'] if s.get('with_') else '')
    r=subprocess.run(['tools/sim/off.sh','vfx',s['kind'],s['id'],S+'tb/rec/%s.json'%n,T,'',ui],cwd='/home/user/guardian-rising',env=dict(os.environ,T='110',VP='844x354'),capture_output=True,text=True)
    if s['kind']=='boss': subprocess.run(['python3',S+'tr/clean.py',S+'tb/rec/%s.json'%n])
    print(n,(r.stdout.strip().split('\n') or [''])[-1][:160],flush=True)
with X(4) as x: list(x.map(one,sys.argv[1:]))
