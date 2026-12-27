# torn.py <shots>: for every made-up plate, how far do the picture from before and the one from after disagree (share of badly wrong points)
import sys;NN=sys.argv[1:];sys.argv=['x'];exec(open('/tmp/claude-0/s/451803826324/scratchpad/tr/comp2.py').read().split("for n in sys.argv[1:]:")[0])
for n in NN:
    P={int(os.path.basename(p)[:4]) for p in glob.glob(T+'f/%s/*.exr'%n)};R=[]
    for i in range(min(P)+1,max(P)):
        if i in P or i-1 not in P or i+1 not in P: continue
        A,B=[np.sqrt(np.clip(load(T+'f/%s/%04d.exr'%(n,k))[...,:3],0,1)) for k in(i-1,i+1)];fa,fb=flow(A,B),flow(B,A);d=np.abs(warp(A,fa,-.5)-warp(B,fb,-.5)).max(2);R.append((i,round(float((d>.12).mean()*100),1)))
    print(n,R,flush=True)
