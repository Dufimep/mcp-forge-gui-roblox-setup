# comp2.py <shot...>: every frame of a shot as a finished 1920x804 picture at 24 a second -> c/<shot>/NNNN.jpg
import sys,os,glob,json;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from post import *
from comp import fxload,merge
import shots
cv2.setNumThreads(2)
T='/tmp/claude-0/s/451803826324/scratchpad/tr/';SEC=dict(w1=3.5,w2=2.5,w3=2.5,w4=2,w5=2.5,w6=2.5,w7=2,w8=2,w9=2.5,m1=4,m2=3,m3=3.5,m4=2,m5=1.5,gods=2.5,astro=5,evo=3)
GR=dict(m1=dict(vig=.4),m2=dict(vig=.4),m3=dict(vig=.36),m4=dict(vig=.36),m5=dict(vig=.36),astro=dict(bloom=.5,vig=.42),evo=dict(bloom=.42,vig=.4),gods=dict(bloom=.45),w9=dict(bloom=.4))
def out(n,i,x): cv2.imwrite(T+'c/%s/%04d.jpg'%(n,i),(np.clip(x,0,1)[...,::-1]*255+.5).astype(np.uint8),[1,97])
DI=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
def flow(a,b): # on the finished pictures at half size
    A,B=[cv2.cvtColor(cv2.resize((x*255).astype(np.uint8),(960,402),interpolation=cv2.INTER_AREA),cv2.COLOR_RGB2GRAY) for x in(a,b)];f=DI.calc(A,B,None);return cv2.resize(f,(a.shape[1],a.shape[0]))*(a.shape[1]/960)
def warp(x,f,k): h,w=x.shape[:2];yy,xx=np.mgrid[0:h,0:w].astype(np.float32);return cv2.remap(x,xx+f[...,0]*k,yy+f[...,1]*k,cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
for n in sys.argv[1:]:
    os.makedirs(T+'c/'+n,exist_ok=True);g=GR.get(n,{})
    if n in SEC: # slow camera shots: the pictures in between are made from the movement
        F=sorted(glob.glob(T+'f/%s/*.exr'%n));tot=int(round(SEC[n]*24));memo={}
        def pic(i):
            if i not in memo:
                for k in[k for k in memo if k<i-1]: del memo[k]
                memo[i]=finish(load(F[i]),**g)
            return memo[i]
        for i in range(tot):
            if os.path.exists(T+'c/%s/%04d.jpg'%(n,i)): continue
            p=min(i/(tot-1)*(len(F)-1),len(F)-1-1e-6);a=int(p);u=p-a
            if u<.02 or 0<=len(F)-tot<=1: x=pic(i if 0<=len(F)-tot<=1 else a)
            else: A,B=pic(a),pic(a+1);fa,fb=flow(A,B),flow(B,A);x=np.clip(warp(A,fa,-u)*(1-u)+warp(B,fb,-(1-u))*u,0,1)
            out(n,i,x)
        print(n,len(F),'->',tot,flush=True);continue
    SH=shots.S[n];X=sorted(glob.glob(T+'fx/%s/*.bin'%n));P=sorted(glob.glob(T+'f/%s/*.exr'%n));g=dict(con=1.15,sat=1.14,vig=.42,bloom=.32);g.update(SH.get('grade',{}));GN=1.5 if n in('k1','k2','k3','k4') else 1.22;w,h=1200,502;c=0
    ONLY=[int(q) for q in os.environ['ONLY'].split(',')] if 'ONLY' in os.environ else None
    for i in range(len(X)):
        if ONLY and i not in ONLY: continue
        PI=T+'f/%s/%04d.exr'%(n,i)
        if os.path.exists(T+'c/%s/%04d.jpg'%(n,i)): continue
        if SH.get('noplate'): a=np.zeros((h,w,3),np.float32)
        elif os.path.exists(PI) and os.path.getsize(PI)>1000: a=load(PI)
        elif os.path.exists(T+'f/%s/%04d.exr'%(n,i-1)): # the bodies of this moment are made from the moments before and after; the effects are its own
            A=load(T+'f/%s/%04d.exr'%(n,i-1))[...,:3];q=T+'f/%s/%04d.exr'%(n,i+1)
            if os.path.exists(q) and os.path.getsize(q)>1000:
                B=load(q)[...,:3];ca,cb=np.sqrt(np.clip(A,0,1)),np.sqrt(np.clip(B,0,1));fa,fb=flow(ca,cb),flow(cb,ca);a=np.maximum(warp(A,fa,-.5)*.5+warp(B,fb,-.5)*.5,0)
            elif i==max(0,len(X)-1) or os.path.exists(T+'f/%s/.last'%n): a=A
            else: continue
        else: continue
        out(n,i,finish(merge(a,fxload(X[i],w,h),GN),**g));c+=1
    print(n,'plates',len(P),'effects',len(X),'made',c,flush=True)
