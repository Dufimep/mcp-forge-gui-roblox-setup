"""The light films of 4.0, painted and finished the way a compositor does it: a hot heart, streaks that run along the motion, colour that
stays colour to the last wisp (never grey, never black), and a halo of its own light baked round everything.
glow.py [name ...]   writes <films>/<name>.png (same sheets as films.py: 16 drawings, grey = how hot, alpha = how much light)"""
import sys,numpy as np
from films import *
from films import J as _J
G={}
def art(f): G[f.__name__]=f;return f
def finish(l,a,halo=(.55,.34),low=.5,rim=.985):
    """l: heat 0..1, a: light 0..1. The halo takes the colour, the heart burns white"""
    a=np.clip(a,0,1);l=np.clip(l,0,1);h=gf(a*(.4+.6*l),4.)*halo[0]+gf(a*(.4+.6*l),13.)*halo[1];o=1-(1-a)*(1-np.clip(h,0,.8));heat=(l*a+low*.9*np.clip(o-a,0,1))/(o+1e-4)
    return np.clip(low+(1-low)*(heat-low*.6)/(1-low*.6),low*.92,1),o*edge(rim)
eo=lambda x,p=3.:1-(1-np.clip(x,0,1))**p
STK=lumps(71,5,2)
def streaks(seed,lines,run,shift=0.): # fine lines that follow the circle: u across, along the angle only slowly changing
    n=lumps(seed,16,3);return lambda r,s:mc(n,[(np.clip(r,0,2)*lines*8)%N,((s*run+shift)*N)%N],order=1,mode='wrap')
def blade(q,W0,seed,R0=.93,inner=5,comb_=1.1,near=1.7):
    """a cut that runs clockwise from the left (180 deg) over the top to the right (0 deg)"""
    s=1-(np.where(A<0,-A,np.pi*2-A)%(2*np.pi))/np.pi # the upper half: 0 at the left end .. 1 at the right
    ang=np.arctan2(-V,U);s=1-ang/np.pi;s=np.where(ang<-np.pi/2,s-2,s) # a little beyond both ends too
    head=-.04+1.1*eo(q/.34,2.4);tail=-.06+1.12*ss(.20,.93,q)
    l=np.zeros((N,N));a=np.zeros((N,N));n=streaks(seed,3.1,.10,-q*.10);n2=streaks(seed+3,6.5,.07,-q*.16)
    fil=.55*n(R,s)+.45*n2(R,s);fil=np.clip((fil-.2)/.6,0,1)
    u=np.clip((s-tail)/max(head-tail,.02),0,1);live=(s>tail)&(s<head)
    prof=np.clip(u,0,1)**.85*np.clip((1-u)/.16,0,1)**.55*(1-.42*ss(.45,1,q));w=W0*prof+1e-4;rho=(R0-R)/w
    # its body: solid at the outer edge, combed into threads towards the middle
    comb=ss(-.02,.05,rho)*np.clip(1.25*(1-rho)-(1-fil)*(.30+comb_*ss(.12,.75,rho)+.8*ss(.35,.95,q)),0,1);body=np.where(live,ss(0,.34,comb),0)
    hot=np.where(live,ss(.55,.0,rho)*(.55+.45*ss(.15,.8,u)),0);l=np.maximum(l,.42+.62*hot+.22*fil*ss(1,.3,rho));a=np.maximum(a,body)
    # single threads that run ahead and stay behind it
    g=np.random.default_rng(seed)
    for k in range(inner):
        lag=g.uniform(-.03,.16);r=R0-W0*g.uniform(.3,1.)*near;th=g.uniform(.008,.017)*(1 if near>1 else 1.7);x=q-lag
        if x<=.02: continue
        h2=-.02+g.uniform(.8,1.06)*eo(x/.36,2.2);t2=-.04+1.1*ss(.14,.85,x);v=np.clip((s-t2)/max(h2-t2,.02),0,1);p=np.sin(np.pi*v**1.4).clip(0)**.8*(1-.6*ss(.5,1,q));e=ss(1.25,.3,np.abs(R-r-.03*np.sin(s*3+k))/(th*p+1e-4))*((s>t2)&(s<h2))*(p>.02);a=np.maximum(a,e*.95);l=np.where(e>.3,np.maximum(l,.72),l)
    # sparks thrown off the point
    for k in range(16):
        t0=g.uniform(.05,.32);x=(q-t0)/g.uniform(.25,.5)
        if not 0<x<1: continue
        s0=eo(t0/.34,2.4);an0=np.pi*(1-s0)-.15*x;r=R0+g.uniform(-.25,.05)+g.uniform(-.1,.16)*eo(x);dx,dy=U-np.cos(an0)*r,-V-np.sin(an0)*r;tx,ty=np.sin(an0),-np.cos(an0);c=g.uniform(.008,.016)*(1-x);e=ss(1.2,.5,np.hypot((dx*tx+dy*ty)/(c*4.5),(dx*ty-dy*tx)/c));a=np.maximum(a,e);l=np.where(e>.2,1.,l)
    f=1-ss(.74,.93,q);return l,a*f
@art
def slash(): sheet('slash',[finish(*blade((i+.7)/F,.22,81,inner=6)) for i in range(F)])
@art
def crescent(): sheet('crescent',[finish(*blade((i+.7)/F,.40,91,inner=13,comb_=1.7,near=.62)) for i in range(F)])
def polar(seed,k,shift=0.,sw=0.,tile=3): # noise in polar coordinates, seamless round the circle: k times finer along the angle than along the radius
    n=lumps(seed,tile*k,3);th=np.arctan2(V,U)+sw*R;c,s_=np.cos(th),np.sin(th);return mc(n,[((c*.16*k+1.5+R*.22-shift)*N*.31)%N,((s_*.16*k+1.5+shift*.4)*N*.31)%N],order=1,mode='wrap')
def spikes(seed,n,p,sw,jit=.35): # n sharp tongues of different lengths round the circle -> 0..1
    g=np.random.default_rng(seed);th=np.arctan2(V,U)+sw*R;o=np.zeros((N,N))
    for k in range(n):
        a=(k+g.uniform(-jit,jit))/n*2*np.pi;d=np.abs(np.angle(np.exp(1j*(th-a))));w=np.pi/n*g.uniform(.75,1.5);o=np.maximum(o,g.uniform(.45,1.)*np.clip(1-d/w,0,1)**p)
    return o
@art
def boom():
    """an explosion: tongues of fire torn out of one point, all swept the same way, eaten away from the middle; needles of light through it"""
    g=np.random.default_rng(44);sp=[(a,g.uniform(.72,1.),g.uniform(.008,.02)) for a in np.linspace(-np.pi,np.pi,34,endpoint=False)+g.uniform(-.08,.08,34)];o=[];A1=spikes(5,13,1.15,1.1);A2=spikes(6,22,1.0,1.7);n1=polar(141,3,0,1.4)
    for i in range(F):
        q=(i+.55)/F;out=eo(q/.42,2.6);re=out*(.20+.70*np.maximum(A1,.72*A2))*(1-.10*ss(.6,1,q))+.02;rho=R/re;fl=polar(143,5,q*.9,1.4);fl=np.clip((fl-.25)/.5,0,1);n_=np.clip((n1-.25)/.5,0,1)
        hole=1.12*ss(.16,.98,q);bite=(1-fl)*(.10+.55*ss(.1,.8,q));f=np.minimum(1-rho,(rho-hole)*1.7+.35*(1-ss(.0,.3,q))+.18*n_)-bite*.62;a=ss(.0,.07,f)*(R<.99);dep=np.clip(f/.5,0,1)
        l=.44+.75*ss(.05,.55,dep)*(1-.55*ss(.25,.95,q))+.18*fl
        e=np.zeros((N,N))
        for a0,p,w in sp:
            r1=p*eo(q/.40,2.6);r0=p*eo((q-.07)/.55,1.6)
            if r1-r0<.012 or q>.7: continue
            dd=np.angle(np.exp(1j*(np.arctan2(V,U)-a0)))*R;v=np.clip((R-r0)/(r1-r0),0,1);pr=np.sin(np.pi*v**1.6).clip(0)*w*(1-q);e=np.maximum(e,ss(1.2,.4,np.abs(dd)/(pr+1e-4))*(v>0)*(v<1))
        core=np.exp(-(R/(.42*(1-q*2.6)+.01))**2) if q<.36 else 0*R
        l=np.where(e>a*.8,1.,l);a=np.maximum(np.maximum(a,e),core);l=np.maximum(l,core*1.1);o.append(finish(l,a*(1-ss(.86,1,q)),low=.5))
    sheet('boom',o)
import cv2
class Ink: # clean tapered strokes, drawn large and brought down: heat and light of all of them together
    K=4
    def __init__(s): s.a=np.zeros((N*s.K,N*s.K),np.float32);s.l=np.zeros_like(s.a)
    def put(s,P,W,heat=.6,heart=.45,hot=1.,light=1.):
        """P: n x 2 in -1..1 (y down), W: width at every point, heart: share of the width that is white-hot"""
        P=np.asarray(P,float);W=np.maximum(np.asarray(W,float),0)
        if len(P)<3 or W.max()<.002: return
        T=np.gradient(P,axis=0);T/=np.linalg.norm(T,axis=1,keepdims=True)+1e-9;B=np.stack([-T[:,1],T[:,0]],1)
        for k,h in ((1.,heat),(heart,hot)):
            if k<=0: continue
            c=np.concatenate([P+B*W[:,None]*k/2,(P-B*W[:,None]*k/2)[::-1]]);q=np.round(((c+1)/2*N*s.K)*16).astype(np.int32);m=np.zeros(s.a.shape,np.uint8);cv2.fillPoly(m,[q],255,cv2.LINE_AA,4);m=m.astype(np.float32)/255*light;s.l=np.where(m>.3,np.maximum(s.l,h),s.l);s.a=np.maximum(s.a,m)
    def out(s): return cv2.resize(s.l*s.a,(N,N),interpolation=cv2.INTER_AREA)/(cv2.resize(s.a,(N,N),interpolation=cv2.INTER_AREA)+1e-4),cv2.resize(s.a,(N,N),interpolation=cv2.INTER_AREA)
taper=lambda n,peak=.6,p=1.:np.where(np.linspace(0,1,n)<peak,(np.linspace(0,1,n)/peak)**p,((1-np.linspace(0,1,n))/(1-peak))**.8)
@art
def implode():
    """it swallows: blades of light spiral into one point, faster and faster; a flash; then needles spring out of it"""
    g=np.random.default_rng(18);A0=[(k/14*2*np.pi+g.uniform(-.2,.2),g.uniform(.75,1.),g.uniform(.11,.19) if k%2 else g.uniform(.03,.05),g.uniform(0,.12)) for k in range(14)];nd=[(a,g.uniform(.5,1.),g.uniform(.03,.10)) for a in np.linspace(0,2*np.pi,24,endpoint=False)+g.uniform(-.12,.12,24)];o=[]
    for i in range(F):
        q=(i+.5)/F;I=Ink()
        if q<.56:
            x=q/.56
            for a0,r0,w,lag in A0:
                y=np.clip(x-lag*.6,0,1);r1=r0*(1-.97*y**1.7);r2=r1+(.75*r0)*np.sin(np.clip(y*1.15+.12,0,1)*np.pi)**.8*(1-.55*y);r2=min(r2,1.0);r=np.linspace(r2,r1,26);an=a0+2.9*np.log(np.maximum(r,.03)/1.)*-.62+x*x*2.4;I.put(np.stack([np.cos(an)*r,np.sin(an)*r],1),w*taper(26,.62)*(.5+.7*y),.55,.5,1.,min(1,x*5))
        else:
            x=(q-.56)/.44
            for a0,p,w in nd:
                r1=p*eo(x/.5,2.4);r0=p*eo((x-.05)/.8,1.5);r=np.linspace(r0,max(r1,r0+.02),9);I.put(np.stack([np.cos(a0)*r,np.sin(a0)*r],1),w*taper(9,.4)*(1-x)**.8,.6,.55)
            for k in range(9): # hooked tongues between the needles, all torn off the same way
                an=np.linspace(0,.75,18)+k*.698+x*.5;r=(.12+.62*eo(x,2.2))*(1+.45*np.linspace(0,1,18)**1.5)*(.8+.2*(k%3));I.put(np.stack([np.cos(an)*r,np.sin(an)*r],1),.10*(1-x)**1.1*taper(18,.4),.55,.45)
        l,a=I.out();c=np.exp(-(R/(.10+.16*ss(.2,.52,q)))**2)*ss(.1,.5,q)*(q<.56)+np.exp(-(R/(.5*(1-(q-.56)*3.4)+.01))**2)*(q>=.56)*(q<.82);l=np.maximum(l,c*1.1);a=np.maximum(a,np.clip(c*1.3,0,1));o.append(finish(l,a*(1-ss(.9,1,q))))
    sheet('implode',o)
@art
def dust():
    """seen from above: the wall of air and dust that runs outwards, drawn as hooked streamers, all swept the same way, torn into threads"""
    g=np.random.default_rng(7);T=[(k/34*2*np.pi+g.uniform(-.12,.12),g.uniform(.55,1.2),g.uniform(.035,.12) if k%3==0 else g.uniform(.012,.04),g.uniform(0,.12),g.uniform(.82,1.04)) for k in range(34)];n1=lumps(151,14);o=[]
    for i in range(F):
        q=(i+.6)/F;I=Ink()
        for a0,sp,w,lag,far in T:
            x=np.clip(q-lag,0.02,1);R0=(.16+.62*eo(x,2.3))*far;L=np.linspace(0,1,24);t0=.75*ss(.4,1,x);u=t0+(max(eo(x/.4,2),t0+.05)-t0)*L;an=a0+sp*u+q*.4;r=R0+.05*u+.17*np.clip(u-.5,0,1)**2*4*(.4+x)*.45;I.put(np.stack([np.cos(an)*r,np.sin(an)*r],1),w*(1.2-.2*x)*taper(24,.55)*(1-.9*ss(.35,1,x)),.45,.5,.85)
        l,a=I.out();v=np.clip((n1-.3)/.4,0,1);a=a*ss(-.05,.2,1.15-1.25*ss(.3,1.,q)-(1-v)*.55*ss(.2,.7,q)+.1);o.append(finish(l,a*(1-ss(.85,1,q)),halo=(.35,.18),low=.62))
    sheet('dust',o)
@art
def pillar():
    """a column of light that goes on and on (its sixteen drawings follow each other round): a hot heart, threads that climb, a soft end"""
    g=np.random.default_rng(3);n=lumps(161,4,3);m=lumps(163,9,3);H=[(g.uniform(0,2*np.pi),g.choice([-1,1])*g.uniform(1.2,2.3),g.uniform(.20,.40),g.uniform(.022,.05),k/7) for k in range(7)];o=[];y=(1-V)/2 # 0 at the foot
    for i in range(F):
        t=i/F;wob=(mc(n,[((V*.5+t)*N)%N,np.full((N,N),40.)],order=1,mode='wrap')-.5);x=U-wob*.16*(1-y*.4);w=.17*(1+.5*np.exp(-y*9)+.35*(mc(m,[((V*.5+t)*N)%N,((U*.2+.5)*N)%N],order=1,mode='wrap')-.5));f1=mc(m,[((V*.32*.5+t)*N)%N,((U*1.6+.3)*N)%N],order=1,mode='wrap');f1=np.clip((f1-.3)/.4,0,1)
        rho=np.abs(x)/w;core=ss(1.,.45,rho);side=ss(2.15,1.0,rho)*ss(.30,.75,f1);a=np.maximum(core,side*.95);l=np.maximum(ss(1.05,.25,rho)*1.05,.45+.3*f1);I=Ink()
        for ph,k,r,wd,off in H:
            s0=((t+off)%1);yy=np.linspace(max(0,s0*1.5-.55),min(1,s0*1.5),30)
            if yy[-1]-yy[0]<.05: continue
            an=ph+k*yy*np.pi;xx=np.sin(an)*r*(1+.5*np.exp(-yy*6));front=np.cos(an);I.put(np.stack([xx,1-2*yy],1),wd*taper(30,.7)*(.45+.55*(front>0)+.1*front),.62,.5,1.)
        l2,a2=I.out();l=np.where(a2>a*.9,np.maximum(l2,l*.8),l);a=np.maximum(a,a2);fade=ss(1.,.62,y)*1.;o.append(finish(l,a*fade,halo=(.6,.45),rim=.999))
    sheet('pillar',o)
@art
def splash():
    """a crown of water (or blood, or light) from the side: thin sheets that whip up, arch over and break into drops"""
    g=np.random.default_rng(12);J=[(a,g.uniform(.6,1.1),g.uniform(.05,.12) if k%2==0 else g.uniform(.018,.035),g.uniform(0,.1)) for k,a in enumerate(np.linspace(-1.12,1.12,19)+g.uniform(-.06,.06,19))];D=[(g.uniform(-1.15,1.15),g.uniform(.6,1.3),g.uniform(.012,.028),g.uniform(0,.18)) for _ in range(46)];o=[]
    def at(a,p,t): return np.sin(a)*p*1.0*t,.90-(np.cos(a)*p*3.35*t-2.75*t*t)
    for i in range(F):
        q=(i+.8)/F;I=Ink()
        for a,p,w,lag in J:
            x=np.clip(q*1.02-lag,0,1)
            if x<=.02: continue
            tl=.86*ss(.24,1,x);t=tl+(min(1,x*1.35+.05)-tl)*np.linspace(0,1,24)
            if t[-1]-t[0]<.03: continue
            X,Y=at(a,p,t);I.put(np.stack([X,np.minimum(Y,.93)],1),w*taper(24,.5)*(1-.8*ss(.3,1,x)),.5,.48,.98)
        for a,p,c,lag in D:
            x=q-lag
            if x<=.05: continue
            X,Y=at(a,p,np.linspace(x*1.15-.045,x*1.15,5))
            if Y[-1]>.93: continue
            I.put(np.stack([X,Y],1),c*2*taper(5,.7)*(1-.55*x),.7,.6)
        for k in (-1,1): # what runs away over the ground
            z=np.linspace(.05,.2+.7*eo(q,2),16)*k;I.put(np.stack([z,.91+.02*np.sin(z*9)],1),.05*(1-ss(.3,.95,q))*taper(16,.6),.5,.4,.9)
        l,a=I.out();o.append(finish(l,a*(1-ss(.86,1,q)),rim=.995))
    sheet('splash',o)
@art
def wisp():
    """smoke like silk: strands that drift one way, curl at the end and thin out to nothing. Never a rag, never a ball, never a flower"""
    g=np.random.default_rng(31);J=[(g.uniform(-.75,.75),g.uniform(.7,1.25),g.uniform(.08,.20) if k%3==0 else g.uniform(.02,.06),g.choice([-1,1]),g.uniform(0,.22),g.uniform(1.6,4.6),g.uniform(-.42,.42),g.uniform(-.1,.25)) for k in range(13)];n=lumps(33,8);n2=lumps(35,16);o=[]
    for i in range(F):
        q=(i+1.2)/F;I=Ink()
        for a0,p,w,sd,lag,cu,x0,y0 in J:
            x=np.clip((q-lag)/(1-lag),.02,1);m=44;s=np.linspace(0,1,m);t0=.72*ss(.45,1,x);u=t0+(max(eo(x/.6,1.8),t0+.05)-t0)*s;th=-np.pi/2+a0*.7+sd*(.75*np.sin(u*3.6+x0*6)+cu*np.clip(u-.5,0,1)**1.4*1.9);st=np.stack([np.cos(th),np.sin(th)],1)*(u[-1]-u[0])/m*p*1.25;P=np.cumsum(st,0)+np.array([x0*(.5+.5*x),.42+y0-t0*p*.55-.12*x]);I.put(P,w*(.8+1.1*x)*taper(m,.45)*(1-.7*ss(.5,1,x)),.62,.35,.9)
        l,a=I.out();a0_=a;a=gf(a,1.6+3.2*q);l=gf(l*a0_,1.6)/(gf(a0_,1.6)+1e-3);v=np.clip((n*.6+n2*.4-.36)/.3,0,1);a=a*(.95-.35*ss(.3,1,q))*(1-(.25+.55*ss(.35,1,q))*(1-v));o.append((np.clip(l,.55,1),a*edge(.97)*(1-ss(.74,1,q))))
    sheet('wisp',o)
@art
def star():
    """the flash of a blow: needles of light out of one white point for four drawings, then splinters that fly on"""
    g=np.random.default_rng(91);o=[];sp=[(a,g.uniform(.55,1.),g.uniform(.010,.024),g.uniform(.0,.1)) for a in np.linspace(0,2*np.pi,30,endpoint=False)+g.uniform(-.1,.1,30)]
    for i in range(F):
        I=Ink();q=i/(F-1)
        if i<6:
            h=np.random.default_rng(300+i//2);k=22;fat=[1,1,.8,.55,.32,.14][i];far=[.62,.8,.92,.98,1,1][i]
            for j,a0 in enumerate(np.linspace(0,2*np.pi,k,endpoint=False)+h.uniform(-.1,.1,k)):
                L=far*(h.uniform(.7,1.) if j%3==0 else h.uniform(.3,.6));r=np.linspace([0,0,.06,.2,.36,.5][i]*L,L,12);w=(.17 if j%3==0 else .10)*fat*(1-np.linspace(0,1,12))**1.25;I.put(np.stack([np.cos(a0)*r,np.sin(a0)*r],1),w+.003*fat,.62,.62)
        x=np.clip((q-.10)/.9,0,1)
        for a0,p,w,lag in sp:
            y=np.clip(x-lag*.5,0,1);r1=p*eo(y/.75,2.4);r0=p*eo((y-.07)/.85,1.8)
            if y<=0 or r1-r0<.012: continue
            r=np.linspace(r0,r1,9);I.put(np.stack([np.cos(a0)*r,np.sin(a0)*r],1),w*taper(9,.7)*(1-y)**.7,.75,.6)
        l,a=I.out();c=np.exp(-(R/(.34*(1-i/6.)+.01))**2)*(i<6);l=np.maximum(l,c*1.15);a=np.maximum(a,np.clip(c*1.4,0,1));o.append(finish(l,a*(1-ss(.8,1,q)),halo=(.6,.45)))
    sheet('star',o)
@art
def wave():
    """a wall of water that rears up (loops): light standing in it, threads that climb, and a crest of hooked claws of foam"""
    n=lumps(251,5,3);m=lumps(252,11,3);g=np.random.default_rng(254);C=[(-1.05+k*.175+g.uniform(-.03,.03),g.uniform(.24,.42),g.uniform(.05,.10),g.uniform(0,1)) for k in range(13)];D=[(g.uniform(-.95,.95),g.uniform(0,1),g.uniform(.012,.03),g.uniform(.10,.30),g.uniform(.05,.3)) for _ in range(46)];o=[]
    at=lambda q,y,x: mc(q,[((y)%1)*N,((x)%1)*N],order=1,mode='wrap')
    for i in range(F):
        q=i/F;p2=q*2*np.pi;I=Ink();lip=-.36+.06*np.sin(U*4+p2)+.03*np.sin(U*9-p2);y=V-lip;st=at(m,V*.22+q,U*1.0+.05*np.sin(V*3+p2));s2=at(n,V*.18+q,U*.9);v=np.clip((st*.6+s2*.4-.34)/.32,0,1)
        body=ss(-.02,.06,y);a=body*(.60+.35*v)*ss(1.,.35,V);l=.44+.34*v**2+.34*np.exp(-np.clip(y,0,2)*4.)
        for x0,h,w,ph in C: # claws of the crest: they rise, lean over and fall back, one after the other
            t=(q+ph)%1;k=np.sin(np.pi*t);s=np.linspace(0,1,20);b=-.36+.06*np.sin(x0*4+p2)+.03*np.sin(x0*9-p2)+.12;X=x0+.05*np.sin(p2+x0*3)+h*(.15*s+.75*s**2.4)*(.6+.6*t);Y=b-(h*(.55+.6*k))*np.sin(np.clip(s*1.9,0,np.pi)*.92)*1.0;I.put(np.stack([X,Y],1),w*2.1*(1-s)**.75*(.5+.5*k)+.002,.72,.55)
            for j in range(3):
                z=.35+.2*j;I.put(np.stack([X[4:]+.02*j,Y[4:]+.05+.05*j],1),w*.35*taper(16,.4)*k,.7,.5)
        for x0,t0,c,h,dr in D:
            t=(q+t0)%1;X=x0+dr*np.array([t-.05,t,t+.05]);Y=-.42-h*4*np.array([t-.05,t,t+.05])*(1-np.array([t-.05,t,t+.05]))*1.2;I.put(np.stack([X,Y],1),c*2*np.array([.2,1,.3])*np.sin(np.pi*t),.85,.6)
        l2,a2=I.out();l=np.where(a2>.25,np.maximum(l2,l),l);a=np.maximum(a,a2);o.append(finish(l,a*ss(1.,.66,np.abs(U)),halo=(.35,.2),rim=.995))
    sheet('wave',o)
@art
def flame():
    """a fire that shoots up, licks and is torn off from below: long sharp tongues, white at the root, deep in colour at the tips"""
    n=lumps(171,6,2);m=lumps(172,13,2);o=[];y=(1-V)/2
    for i in range(F):
        q=(i+.6)/F;up=.86*eo(q/.35,2.2);cut=1.05*ss(.45,1.02,q);h=np.clip(y/(.98*up),0,1.5);t=q*1.6
        at=lambda k,fy,fx,sp:mc(k,[((V*fy+t*sp)%1)*N,((U*fx+.37)%1)*N],order=1,mode='wrap')
        sway=(at(n,.22,.25,.55)-.5)*1.0*h**1.2;x=U+sway;tong=np.clip((at(n,.13,.95,.6)*.55+at(m,.12,.9,.8)*.45-.28)/.42,0,1);w=(.50-.16*np.exp(-y*9))*np.clip(1-.93*h**1.15,.05,1)*(.75+.25*up);f=1-(np.abs(x)/w)**1.6-(1-tong)*1.5*h**.7-.05*h;f-=2.2*np.clip(cut-y-(tong-.5)*.35,0,1);a=ss(0,.10,f)*ss(.99,.86,y);heat=ss(.05,.75,f)*(1-.55*h);l=.42+.75*heat;o.append(finish(l,a*(1-ss(.93,1,q)),halo=(.5,.35),rim=.999))
    sheet('flame',o)
@art
def inkburst():
    """a blow that tears light out of the air: long bent blades of very different length, a white heart, splinters that fly on"""
    g=np.random.default_rng(58);T=[(k/30*2*np.pi+g.uniform(-.09,.09),g.uniform(.72,1.) if k%3==0 else g.uniform(.34,.7),g.uniform(.085,.14) if k%3==0 else g.uniform(.03,.06),g.uniform(.05,.22),g.uniform(0,.07)) for k in range(30)];o=[]
    for i in range(F):
        q=(i+.7)/F;I=Ink()
        for a0,p,w,bend,lag in T:
            x=np.clip(q-lag,.01,1);r1=p*eo(x/.34,2.6);r0=p*(.02+.96*ss(.16,.95,x))
            if r1-r0<.02: continue
            r=np.linspace(r0,r1,18);an=a0+bend*(r/p)**1.6+.10*q;I.put(np.stack([np.cos(an)*r,np.sin(an)*r],1),w*taper(18,.36)*(1-.75*ss(.3,1,x)),.52,.5)
            if x>.12: # the tip breaks off and flies on
                z=(x-.12)/.88;b=np.linspace(0,.09*(1-z),6)+min(.93,p*(.9+.25*eo(z,2)));I.put(np.stack([np.cos(a0+bend)*b,np.sin(a0+bend)*b],1),w*.42*taper(6,.5)*(1-z),.8,.6)
        l,a=I.out();c=np.exp(-(R/(.30*(1-q*2.4)+.01))**2)*(q<.4);l=np.maximum(l,c*1.12);a=np.maximum(a,np.clip(c*1.35,0,1));o.append(finish(l,a*(1-ss(.84,1,q))))
    sheet('inkburst',o)
@art
def talons():
    """claws of light that break out of the ground: they shoot up, stand and burn away from the root"""
    g=np.random.default_rng(66);T=[(x+g.uniform(-.03,.03),(1.62-.75*abs(x))*(g.uniform(.82,1.) if k%2==0 else g.uniform(.38,.62)),g.uniform(.13,.19) if k%2==0 else g.uniform(.06,.10),x*.42+g.uniform(-.08,.08),abs(x)*.10+g.uniform(0,.04)) for k,x in enumerate(np.linspace(-.74,.74,13))];o=[]
    for i in range(F):
        q=(i+.8)/F;I=Ink()
        for x0,h,w,lean,lag in T:
            x=np.clip(q-lag,.01,1);up=eo(x/.24,2.6);cut=ss(.52,1.02,x);s=np.linspace(cut,1,20)*up
            if s[-1]-s[0]<.03: continue
            y=.92-h*s*.98;X=x0*(.8+.2*up)+lean*s**2.2;W=w*(1.02-s/up)**.72*(1+.35*np.exp(-s*9))*(1-.35*cut);W=np.where(s-s[0]<.10*cut+.001,W*np.clip((s-s[0])/(.10*cut+.001),.0,1)**.7,W);I.put(np.stack([X,y],1),W+.002,.50,.46)
        for k in range(16): # sparks that climb
            h=np.random.default_rng(700+k);t=q-h.uniform(.03,.25);x0=h.uniform(-.8,.8)
            if not 0<t<.75: continue
            y=.85-h.uniform(.8,1.7)*eo(t/.75,1.8)*np.array([.94,.97,1.]);I.put(np.stack([np.full(3,x0)+.05*np.sin(t*9+k),y],1),h.uniform(.012,.026)*np.array([.3,1,.2])*(1-t/.75),.85,.6)
        l,a=I.out();c=np.exp(-((V-.90)/.09)**2)*np.exp(-(U/.62)**2)*ss(0,.12,q)*(1-ss(.4,.85,q));l=np.maximum(l,c);a=np.maximum(a,c*.9);o.append(finish(l,a*(1-ss(.88,1,q)),rim=.999))
    sheet('talons',o)
@art
def rend():
    """the air is cut open: one white line that gapes for a moment, its edges fraying into needles, and closes again"""
    g=np.random.default_rng(73);T=[(g.uniform(-.75,.75),g.choice([-1,1]),g.uniform(.10,.34),g.uniform(.02,.05),g.uniform(-.9,.9),g.uniform(0,.12)) for _ in range(38)];H=[(g.uniform(-.09,.09),g.uniform(.55,.95),g.uniform(-.2,.2),g.uniform(.014,.03)) for _ in range(9)];o=[]
    for i in range(F):
        q=(i+.6)/F;I=Ink();run=eo(q/.20,2.4);gape=eo(q/.26,2.)*(1-ss(.34,.95,q));z=np.linspace(-1,1,40);x=z*.97*run;I.put(np.stack([x,.018*np.sin(z*5+.6)],1),(.25*gape+.018*(1-ss(.8,1,q)))*np.clip(1-np.abs(z)**1.7,0,1)**1.15,.55,.52)
        for off,ln,mid,w in H: # hairs that run beside it
            m=np.linspace(-1,1,24);I.put(np.stack([(mid+m*ln)*run,off*(1.2+1.3*q)*np.cos(m*1.3)+.018*np.sin(m*5)],1),w*np.clip(1-m*m,0,1)*(1-ss(.35,.95,q)),.66,.5)
        for x0,sd,L,w,ln,lag in T:
            t=np.clip((q-lag-.06)/.7,0,1)
            if not 0<t<1: continue
            f=1-abs(x0)**1.7;b=(.05+.42*eo(t,2.2))*f*sd;k=np.linspace(0,1,8);d=L*f*(1-.4*t);I.put(np.stack([x0*(1+.12*t)+ln*.35*k*d,b+sd*k*d*.75],1),w*taper(8,.3)*(1-t)**.8,.72,.55)
        l,a=I.out();o.append(finish(l,a*(1-ss(.88,1,q)),halo=(.6,.42)))
    sheet('rend',o)
@art
def ribbon():
    """one sweep of a wide brush of light: a bundle of silk threads that swings across, twists once and thins out behind"""
    g=np.random.default_rng(83);T=[(o_,g.uniform(.055,.10) if k%3==1 else g.uniform(.016,.034),g.uniform(-.05,.05),g.uniform(0,6.3)) for k,o_ in enumerate(np.linspace(-1,1,15))];o=[]
    for i in range(F):
        q=(i+.7)/F;I=Ink();hd=1.04*eo(q/.40,2.2);tl=1.02*ss(.24,1.,q)
        for off,w,lag,ph in T:
            h=np.clip(hd-abs(off)*.07+lag,0,1);t=np.clip(tl+abs(off)*.05+lag*.5,0,1)
            if h-t<.03: continue
            s=np.linspace(t,h,40);th=np.pi*(1.02-1.02*s);x=np.cos(th)*.86;y=.36-np.sin(th)*.80;nx,ny=np.cos(th),-np.sin(th);wd=.20*np.sin(np.pi*np.clip(s,0,1))**.7*np.cos(s*4.4-1.3+.4*q)+.035*np.sin(s*7+ph);d=off*wd;I.put(np.stack([x+nx*d,y+ny*d],1),w*taper(40,.68)*(1-.45*ss(.4,1,q)),.50+.2*(abs(off)<.4),.48)
        l,a=I.out();o.append(finish(l,a*(1-ss(.86,1,q)),halo=(.5,.32)))
    sheet('ribbon',o)
@art
def blackhole():
    """light that falls into one point for ever (loops): a tilted disc of threads, a thin bright ring, a white star in the middle"""
    n=lumps(301,20,3);n2=lumps(303,9,3);o=[];ca,sa=np.cos(-.30),np.sin(-.30);x=U*ca-V*sa;y=U*sa+V*ca;ye=y*3.3;rd=np.hypot(x,ye);an=np.arctan2(ye,x);th=np.arctan2(V,U)
    for i in range(F):
        q=i/F;sw=an+1.5*np.log(rd+.05)+q*2*np.pi;c,s_=np.cos(sw),np.sin(sw);f=mc(n,[((c*.32+1.5)*N*.5+rd*N*.55)%N,((s_*.32+1.5)*N*.5)%N],order=1,mode='wrap');f2=mc(n2,[((c*.4+1.5)*N*.5+rd*N*.2)%N,((s_*.4+1.5)*N*.5)%N],order=1,mode='wrap');v=np.clip((f*.55+f2*.45-.33)/.34,0,1)
        disc=ss(.30,.44,rd)*ss(1.0,.55,rd)*(.30+.70*v);ring_=np.exp(-((R-.36)/.020)**2);r2=np.exp(-((R-.36)/.07)**2)*(.45+.35*np.sin(th*2-q*2*np.pi));core=np.exp(-(R/.13)**2)+.45*np.exp(-(R/.27)**2)
        g=np.zeros((N,N))
        for k in range(8):
            a0=k*np.pi/4+.35*np.sin(q*2*np.pi+k*1.7);dd=np.abs(np.angle(np.exp(1j*(th-a0))))*R;g=np.maximum(g,ss(.020,.004,dd)*np.exp(-R/(.16 if k%2 else .26)))
        a=np.clip(np.maximum.reduce([disc*.95,ring_,r2*.8,core,g]),0,1);l=np.clip(.40+.35*v*disc+.75*np.maximum.reduce([ring_,core*1.1,g])+.35*ss(.6,.32,rd)*disc,0,1.1);o.append(finish(l,a,halo=(.6,.45)))
    sheet('blackhole',o)
def lifted(name,low): # an older film whose shadows went to grey: its shadows are colour now
    im=np.asarray(Image.open(f'{OUT}/v33/{name}.png').convert('LA')).astype(np.float32)/255;l,a=im[...,0],im[...,1];l=low+(1-low)*l**.9;Image.fromarray((np.clip(np.stack([l,a],-1),0,1)*255+.5).astype(np.uint8),'LA').save(f'{OUT}/{name}.png',optimize=True);print(name,'lifted')
for _n,_l in dict(tornado=.5,vortex=.48,cut=.5,claw=.5,strike=.5,arcs=.5).items(): G[_n]=(lambda n,l:lambda:lifted(n,l))(_n,_l)
if __name__=='__main__':
    for n in sys.argv[1:] or G: G[n]()
