"""Everything of the interface that is painted with a brush, white, to be coloured in the game: one sheet of 1024.
A stroke is drawn hair by hair: every hair has its own ink, runs dry, lifts off and comes down again."""
import numpy as np,cv2,json
S='/tmp/claude-0/s/451803826324/scratchpad';R=np.random.default_rng(11);K=2
def smooth(n,s): x=cv2.GaussianBlur(R.normal(size=(1,n+8*int(s)+8)).astype(np.float32),(0,0),s)[0][4*int(s)+4:][:n];return (x-x.mean())/(x.std()+1e-6)
def stroke(w,h,path,width,dry=.55,hairs=260,bleed=.75,press=None):
    """path(t)->x,y in 0..1 of the box; width in px; dry: where along it the ink starts to give out"""
    W,H=w*K,h*K;A=np.zeros((H,W),np.float32);n=900;t=np.linspace(0,1,n);X,Y=path(t);X=X*W;Y=Y*H;dx,dy=np.gradient(X),np.gradient(Y);L=np.hypot(dx,dy);nx,ny=-dy/L,dx/L
    pr=press(t) if press else (.9+.1*np.clip(t/.05,0,1))*(1-.12*np.clip((t-.8)/.2,0,1))
    wob=smooth(n,60)*.018
    for i in range(hairs):
        u=(i+R.uniform(0,1))/hairs*2-1;u=np.sign(u)*abs(u)**.92;off=(u*.5+smooth(n,90)*.012+wob)*width*K*pr
        a0=R.beta(1.1,5)*.055+.012*abs(u)**4;a1=1-R.beta(1.2,5)*(.42 if abs(u)>.4 else .3)
        ink=1-np.clip((t-dry-R.uniform(-.12,.22))/(1-dry),0,1)**.8*(1.25+.25*abs(u));gap=smooth(n,R.uniform(9,40))
        al=np.clip(ink*2.6+gap*.42*np.clip((t-dry*.62)/.4,0,1.3)-.10,0,1)*(t>a0)*(t<a1)
        px,py=X+nx*off,Y+ny*off;r=width*K/hairs*R.uniform(1.0,2.5)
        for j in range(0,n-3,3):
            v=float(al[j])
            if v>.04: cv2.line(A,(int(px[j]*8),int(py[j]*8)),(int(px[j+3]*8),int(py[j+3]*8)),max(v,float(A[min(H-1,max(0,int(py[j]))),min(W-1,max(0,int(px[j])))])*0+v),max(1,int(round(r))),cv2.LINE_AA,3)
    A=cv2.GaussianBlur(A,(0,0),bleed);return cv2.resize(np.clip(A*1.12,0,1),(w,h),interpolation=cv2.INTER_AREA)
def drops(A,cx,cy,r0,r1,n,big):
    h,w=A.shape
    for _ in range(n):
        a=R.uniform(0,2*np.pi);r=r0+(r1-r0)*R.beta(1.3,2.4);s=big*(1-(r-r0)/(r1-r0)*.8)*R.uniform(.25,1);x,y=cx+np.cos(a)*r,cy+np.sin(a)*r
        cv2.ellipse(A,((float(x),float(y)),(float(s*R.uniform(1.0,2.6)),float(s)),float(np.degrees(a))),1.,-1,cv2.LINE_AA)
def blot(n,seed,flat=1.):
    r=np.random.default_rng(seed);N=n*3;yy,xx=np.mgrid[0:N,0:N];x,y=(xx-N/2)/(N/2),(yy-N/2)/(N/2)/flat;a=np.arctan2(y,x);d=np.hypot(x,y);e=.70+sum(r.uniform(.008,.045)/k**.55*np.cos(k*a+r.uniform(0,6.3)) for k in(2,3,4,5,7,9));A=np.clip((e-d)*N*.12,0,1).astype(np.float32)
    A2=np.zeros((N,N),np.float32)
    for _ in range(7):
        q=r.uniform(0,6.28);l=r.uniform(.74,.93);s=r.uniform(.006,.035)*N;cv2.circle(A2,(int(N/2+np.cos(q)*l*N/2),int(N/2+np.sin(q)*l*N/2*flat)),int(s),1.,-1,cv2.LINE_AA)
    g=cv2.GaussianBlur(r.normal(size=(N//3,N//3)).astype(np.float32),(0,0),9);g=cv2.resize((g-g.mean())/g.std(),(N,N));return cv2.resize(np.maximum(A*(.93+.05*g),A2),(n,n),interpolation=cv2.INTER_AREA)
O=np.zeros((1024,1024),np.float32);RECT={}
def put(name,x,y,A): h,w=A.shape;O[y:y+h,x:x+w]=np.clip(A,0,1);RECT[name]=[x,y,w,h]
put('band',0,0,stroke(1024,190,lambda t:(.03+.94*t,.52-.05*np.sin(t*3.0)),142,dry=.62,hairs=300))
put('line',0,194,stroke(1024,118,lambda t:(.02+.95*t,.5+.06*np.sin(t*4+.6)),74,dry=.34,hairs=170))
put('ring',0,316,stroke(370,370,lambda t:(.5+.405*np.cos(-1.95+t*6.15),.5+.405*np.sin(-1.95+t*6.15)),46,dry=.45,hairs=110,press=lambda t:(.8+.2*np.clip(t/.05,0,1))*(1.05-.5*t)))
A=blot(360,3)*0;c=np.zeros((720,720),np.float32);drops(c,360,360,60,345,120,34)
for i in range(26):
    a=i/26*2*np.pi+R.uniform(-.1,.1);l=R.uniform(150,320);q=np.array([[np.cos(a+.13)*60,np.sin(a+.13)*60],[np.cos(a)*l,np.sin(a)*l],[np.cos(a-.13)*60,np.sin(a-.13)*60]])+360;cv2.fillPoly(c,[np.int32(q*8)],1.,cv2.LINE_AA,3)
cv2.circle(c,(360,360),120,1.,-1,cv2.LINE_AA);put('splash',374,316,cv2.resize(cv2.GaussianBlur(c,(0,0),1.2),(360,360),interpolation=cv2.INTER_AREA))
N=560;yy,xx=np.mgrid[0:N,0:N];x,y=(xx-N/2)/(N/2),(yy-N/2)/(N/2);a=np.arctan2(y,x);d=np.hypot(x,y);w=sum(np.random.default_rng(i).uniform(.4,1)*np.cos(k*a+i) for i,k in enumerate((9,14,23,31)));put('rays',738,316,cv2.resize((np.clip(w*.55,0,1)*np.clip(d*3.4-.5,0,1)*np.clip(1-d,0,1)**.7).astype(np.float32),(280,280),interpolation=cv2.INTER_AREA))
put('blot1',0,690,blot(240,21));put('blot2',244,690,blot(240,34))
put('swish',488,690,stroke(330,150,lambda t:(.06+.86*t,.80-.62*np.sin(t*2.5)*.9),44,dry=.4,hairs=100,press=lambda t:np.sin(np.clip(t*1.05,0,1)*np.pi)**.6))
g=np.clip(1-np.hypot(*np.mgrid[-1:1:128j,-1:1:128j]),0,1).astype(np.float32);put('glow',488,844,g**2.2)
m=np.mgrid[-1:1:360j,-1:1:360j];q=np.clip(1.0-(np.abs(m[0])**.46+np.abs(m[1])**.46),0,1);put('glint',620,844,cv2.resize(np.clip(q*9,0,1).astype(np.float32),(120,120),interpolation=cv2.INTER_AREA))
N=240;c=np.zeros((N,N),np.float32);t=np.linspace(0,1,60);p=np.concatenate([np.c_[t*N*.86+N*.07,N*.5-np.sin(t**.8*np.pi)*N*.30],np.c_[(1-t)*N*.86+N*.07,N*.5+np.sin((1-t)**1.3*np.pi)*N*.2]]);cv2.fillPoly(c,[np.int32(p*8)],1.,cv2.LINE_AA,3);cv2.line(c,(30,118),(170,112),.72,5,cv2.LINE_AA);put('petal',744,844,cv2.resize(c,(80,80),interpolation=cv2.INTER_AREA))
# a sweep of light for what is chosen: a slanted soft streak
yy,xx=np.mgrid[0:128,0:128]/127.;v=xx+yy*.45-.72;put('sheen',828,844,(np.exp(-(v/.10)**2)*.9+np.exp(-((v-.2)/.035)**2)*.5).astype(np.float32)*(np.clip(xx*8,0,1)*np.clip((1-xx)*8,0,1)).astype(np.float32))
# shapes cut out by hand: a button, a card, a round
def cutout(w,h,rad,seed,amp=2.2,lean=0,bite=0):
    r=np.random.default_rng(seed);k=4;W,H=w*k,h*k;m=5*k;q=[];c=[(m+rad*k,m+rad*k,np.pi),(W-m-rad*k,m+rad*k,1.5*np.pi),(W-m-rad*k,H-m-rad*k,0),(m+rad*k,H-m-rad*k,.5*np.pi)]
    for x,y,a in c: q+=[(x+np.cos(b)*rad*k,y+np.sin(b)*rad*k) for b in np.linspace(a,a+np.pi/2,14)]
    q=np.array(q);z=[]
    for a,b in zip(q,np.roll(q,-1,0)): n=max(1,int(np.hypot(*(b-a))/(5*k)));z+=[a+(b-a)*i/n for i in range(n)]
    z=np.array(z);n=len(z);w1=np.stack([cv2.GaussianBlur(np.tile(r.normal(size=n),3).astype(np.float32)[None],(0,0),5)[0][n:2*n] for _ in(0,1)],1);w1/=np.abs(w1).max();z=z+w1*amp*k;z[:,0]+=(z[:,1]/H-.5)*lean*k
    A=np.zeros((H,W),np.float32);cv2.fillPoly(A,[np.int32(z*8)],1.,cv2.LINE_AA,3);return cv2.resize(A,(w,h),interpolation=cv2.INTER_AREA)
put('pill',0,936,cutout(330,86,36,4,2.4,-7))
T=np.zeros((1024,1024),np.float32) # the second sheet
def put2(name,x,y,A): h,w=A.shape;T[y:y+h,x:x+w]=np.clip(A,0,1);RECT['2'+name]=[x,y,w,h]
put2('card',0,0,cutout(300,348,30,9,3.0,3));put2('disc',304,0,cutout(300,300,144,6,4.0));put2('tag',608,0,cutout(410,120,14,12,3.2,-16));put2('sheet',0,352,cutout(660,420,26,3,3.6,0))
put2('row',0,776,np.maximum(cutout(1024,120,20,15,3.4,0)*np.clip((1000-np.mgrid[0:120,0:1024][1])/40.,0,1)*0,stroke(1024,120,lambda t:(.012+.97*t,.5+.012*np.sin(t*5)),104,dry=.80,hairs=260)))
put2('dash',0,900,stroke(660,60,lambda t:(.02+.95*t,.5+.05*np.sin(t*4)),34,dry=.5,hairs=90))
# the marks of the round buttons, each a few strokes: a cut, a guard, a dash, a spirit, a paw
tip=lambda p=.55:(lambda t:np.clip(np.sin(np.clip(t,0,1)**.8*np.pi),0,1)**p)
def many(*L): return np.max(L,0)
def arc(cx,cy,r,a0,a1,ry=None): return lambda t:(cx+r*np.cos(a0+(a1-a0)*t),cy+(ry or r)*np.sin(a0+(a1-a0)*t))
def bez(*P):
    P=np.array(P,float);n=len(P)-1;from_=[1,n,n*(n-1)//2,1] if n==3 else [1,2,1]
    return lambda t:tuple(sum(c*(1-t)**(n-i)*t**i*P[i][k] for i,c in enumerate(from_)) for k in(0,1))
def dab(n,parts,seed):
    r=np.random.default_rng(seed);A=np.zeros((n*4,n*4),np.float32)
    for x,y,rx,ry,g in parts:
        b=np.linspace(0,2*np.pi,72,endpoint=False);e=1+sum(.035/k**.5*np.cos(k*b+r.uniform(0,6.3)) for k in(2,3,5,7));q=np.c_[np.cos(b)*rx*e,np.sin(b)*ry*e];g=np.radians(g);q=q@np.array([[np.cos(g),np.sin(g)],[-np.sin(g),np.cos(g)]])+[x,y];cv2.fillPoly(A,[np.int32(q*n*4*8)],1.,cv2.LINE_AA,3)
    return cv2.resize(A,(n,n),interpolation=cv2.INTER_AREA)
M=176
sp=np.zeros((M,M),np.float32)
for x,y,r_ in((38,130,5),(24,112,3.4),(52,150,3.6),(150,60,4),(160,78,2.6)): cv2.circle(sp,(x,y),int(r_),1.,-1,cv2.LINE_AA)
put2('cut',612,126,many(stroke(M,M,bez((.93,.07),(.86,.62),(.52,.90),(.06,.93)),50,dry=.62,hairs=120,press=tip(.75)),stroke(M,M,bez((.10,.16),(.42,.22),(.72,.44),(.92,.86)),17,dry=.6,hairs=50,press=tip()),sp))
sh=np.array([[.50,.08],[.70,.17],[.88,.18],[.87,.50],[.74,.76],[.50,.94],[.26,.76],[.13,.50],[.12,.18],[.30,.17],[.47,.09]]);u=np.linspace(0,1,len(sh))
from scipy.interpolate import PchipInterpolator as PI
sx,sy=PI(u,sh[:,0]),PI(u,sh[:,1])
put2('guard',792,126,many(stroke(M,M,lambda t:(sx(t),sy(t)),21,dry=.72,hairs=60),stroke(M,M,bez((.70,.30),(.60,.52),(.44,.64),(.30,.70)),24,dry=.6,hairs=60,press=tip(.7))))
put2('dash3',668,352,many(*[stroke(M,M,bez((x0,y),(x0+.28,y-.10),(x1-.2,y-.05),(x1,y+.05)),w_,dry=.42,hairs=60,press=lambda t:(1.05-.85*t)*np.clip(t/.05,.4,1)) for x0,x1,y,w_ in((.16,.96,.28,24),(.04,.84,.52,34),(.22,.93,.76,22))]))
put2('spirit',848,352,many(stroke(M,M,lambda t:(.47+(.07+.34*t**.9)*np.cos(5.2-t*7.6),.58+(.07+.31*t**.9)*np.sin(5.2-t*7.6)),32,dry=.75,hairs=90,press=lambda t:.55+.5*np.sin(np.clip(t,0,1)*np.pi)),stroke(M,M,bez((.72,.40),(.88,.30),(.86,.14),(.68,.05)),26,dry=.5,hairs=60,press=lambda t:1.05-.95*t)))
put2('paw',668,532,dab(M,[(.50,.68,.225,.19,0),(.36,.76,.10,.11,20),(.64,.76,.10,.11,-20),(.17,.47,.085,.125,-24),(.375,.24,.092,.14,-8),(.625,.24,.092,.14,8),(.83,.47,.085,.125,24)],5))
put2('burst5',848,532,many(*[stroke(M,M,(lambda b:lambda t:(.5+(.10+.40*t)*np.cos(b),.5+(.10+.40*t)*np.sin(b)))(-np.pi/2+k*2*np.pi/8),24 if k%2==0 else 13,dry=.5,hairs=44,press=lambda t:1.05-.95*t) for k in range(8)]))
# the edge of a sheet of paper cut by hand
N=840;e=np.cumsum(np.random.default_rng(8).normal(size=N));e=cv2.GaussianBlur(e.astype(np.float32)[None],(0,0),5)[0];e=(e-np.linspace(e[0],e[-1],N));e=e/np.abs(e).max()*22+38;X=np.arange(86);put('edge',830,690,cv2.resize(np.clip(e[:,None]-X[None],0,1).astype(np.float32),(86,150),interpolation=cv2.INTER_AREA))
out=np.dstack([np.full((1024,1024,3),255,np.uint8),(O*255+.5).astype(np.uint8)])
for p in(S+'/view/spr/vfx_brushes.png','/home/user/guardian-rising/assets/sprites/vfx_brushes.png'): cv2.imwrite(p,out)
json.dump(RECT,open(S+'/lean/brush.json','w'));m=json.load(open(S+'/view/spr/ids.json'));m['999000112']='brushes';m['999000115']='cuts';m['999000113']='cel';m['999000114']='clouds';json.dump(m,open(S+'/view/spr/ids.json','w'))
out2=np.dstack([np.full((1024,1024,3),255,np.uint8),(T*255+.5).astype(np.uint8)])
for p in(S+'/view/spr/vfx_cuts.png','/home/user/guardian-rising/assets/sprites/vfx_cuts.png'): cv2.imwrite(p,out2)
O=np.hstack([O,T]);b=np.array([200,110,40],np.float32);cv2.imwrite(S+'/r4.png',(b*(1-O[...,None])+255*O[...,None]).astype(np.uint8));print(RECT)
