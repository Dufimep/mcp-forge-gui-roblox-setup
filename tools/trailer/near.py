import json,subprocess,sys,numpy as np
T='/tmp/claude-0/s/451803826324/scratchpad/tr/'
R=dict(g1=(0,36),g2=(0,36),g3=(0,36),g4=(12,72),g5=(4,40),g6=(2,38),g7=(32,56),g8=(32,80),b1=(0,36),b2=(0,36),b3=(4,28),s1=(0,36),p2=(12,36),p4=(12,36),p3=(12,36),k3=(8,40),k4=(0,16),d1=(0,60),k1=(0,60),k2=(10,154))
def arr(x): return x if isinstance(x,list) else list(x.values()) if isinstance(x,dict) else []
for n in (sys.argv[1:] or R):
    info=json.loads(subprocess.run(['python3',T+'cams.py',n],capture_output=True,text=True).stdout);F=json.load(open(T+'rec/'+info['rec']+'.json'))['frames'];o=[]
    for i in range(*R[n]):
        c=np.array(info['cams'][i][0][:3])
        for b in arr(F[i].get('beams')):
            a,e=np.array(b['a'],float),np.array(b['b'],float);v=e-a;L=v@v
            if L<1e-4: continue
            u=np.clip((c-a)@v/L,0,1);d=np.linalg.norm(a+v*u-c)
            if d<max(6,b['w']*.55) and 1-b['t']>.08: o.append('%d:%.1f/w%.0f/a%.2f'%(i,d,b['w'],1-b['t']))
    print(n,len(o),o[:14])
