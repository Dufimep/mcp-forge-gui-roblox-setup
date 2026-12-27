"""Mesh films for effects: sharp drawn shapes that move, as solid geometry.
Every shape has a few frames (its growth, its full swing, the way it thins out and breaks up) and every frame three layers:
  c  the white-hot heart          (an ordinary mesh)
  b  the colour round it          (a wider hull that shows only its inside, so the heart always stands in front of it)
  e  the dark drawn line outside  (a still wider hull, the same way)
(Drawn ten times as large as stated: a part may not be thinner than a twentieth of a stud.)
Seen from anywhere they read as one clean cel-drawn shape. No pictures, no see-through layers: cheap on a phone.
blades.py [names]  ->  out/Vfx.<name>.json (what pack.py and send.py read)      blades.py --see out.png names -> a contact sheet"""
import sys,json,hashlib,os
import numpy as np
from math import pi
OUT=os.environ.get('FORGE_OUT','/tmp/claude-0/s/451803826324/scratchpad/m3/out')
U=np.array([0.,1,0])
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
eo=lambda x,p=3:1-(1-np.clip(x,0,1))**p
unit=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
pol=lambda a,r=1.,y=0.:np.array([np.cos(a)*r,y,np.sin(a)*r])
def lens(s,peak=.3,a=1.,b=1.): # pointed at both ends, widest at peak
    s=np.clip(s,0,1);f=np.clip(s/peak,0,1);k=np.clip((s-peak)/(1-peak),0,1);round_=np.where(s<peak,np.sin(f*pi/2)**a,np.cos(k*pi/2)**b);cut=np.where(s<peak,f**(1.05*a),(1-k)**(1.5*b));return round_*.22+cut*.78
def horn(s,p=1.3): return np.clip(1-s,0,1)**(p*1.25) # broad foot, sharp tip
def torn(L,g,share=1.,long=.34,open_=.5,lim=.05,at=(.3,.86)): # splinters that stand off the edges of the big blades, all swept back the same way: nothing keeps a smooth outline
    A=[]
    for t in L:
        n=len(t.P);l=np.linalg.norm(np.diff(t.P,axis=0),axis=1).sum()
        if t.W.max()<lim or g.uniform()>share: continue
        Tn=unit(np.gradient(t.P,axis=0));N=unit(t.N-(t.N*Tn).sum(1,keepdims=True)*Tn);B=np.cross(Tn,N)
        for j in range(1 if t.W.max()<lim*2.2 else 2):
            f=g.uniform(*at)*(n-1);i=int(f);u=f-i;i1=min(i+1,n-1);side=1 if j%2 else -1;o=t.P[i]*(1-u)+t.P[i1]*u;w=t.W[i]*(1-u)+t.W[i1]*u;b=unit(B[i]*(1-u)+B[i1]*u)*side;d=unit(Tn[i]*(1-u)+Tn[i1]*u);m=l*long*g.uniform(.55,1.15)*(1.15-f/(n-1)*.6);q=np.linspace(0,1,5)
            m*=1.35;P=o+np.outer(np.ones(5)*w*.2,b)+np.outer(q*m,d)+np.outer(m*open_*.55*(q*.4+.6*q**2),b)+np.outer(m*.08*q,N[i])*side;A.append(Tongue(P,w*.42*horn(q,.95)+.001,N[i],t.T,.5,0,.8,False))
    return L+A

class Tongue:
    """P: n points of the spine, W: width at each, N: which way its flat side looks (3 or n x 3), T: thickness / width, heart: how wide the white is, hs/he: where on the spine the white starts and ends"""
    def __init__(s,P,W,N,T=.35,heart=.5,hs=0.,he=.86,ink=True): s.P=np.asarray(P,float);s.W=np.asarray(W,float);s.N=np.broadcast_to(np.asarray(N,float),s.P.shape).copy();s.T=T;s.heart=min(.72,heart*.98);s.ink=ink;s.hs=hs;s.he=min(.93,he*.94)
def tube(P,W,N,T,inside=False,closed=True):
    n=len(P);Tn=unit(np.gradient(P,axis=0));N=unit(N-(N*Tn).sum(1,keepdims=True)*Tn);B=np.cross(Tn,N);w=W[:,None]/2;t=np.maximum(W*T,1e-4)[:,None]/2
    ring=np.stack([P+B*w,P+N*t,P-B*w,P-N*t],1);V=ring.reshape(-1,3);F=[]
    for i in range(n-1):
        for k in range(4):
            a,b=i*4+k,i*4+(k+1)%4;c,d=a+4,b+4;F+=[(a,b,d),(a,d,c)]
    F+=[(0,2,1),(0,3,2)];q=(n-1)*4;F+=[(q,q+1,q+2),(q,q+2,q+3)]
    F=np.array(F)
    # outward or inward
    c=V[F].mean(1);nm=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);mid=np.array([P[min(n-1,f[0]//4)] for f in F]);flip=((c-mid)*nm).sum(1)<0
    flip[-4:-2]=(nm[-4:-2]@Tn[0])>0;flip[-2:]=(nm[-2:]@Tn[-1])<0
    if inside: flip=~flip
    F[flip]=F[flip][:,::-1];return V,F,np.repeat(np.linspace(0,1,n),4)
def layers(L,line):
    R={'c':[],'b':[],'e':[]};big=max(g.W.max() for g in L)
    for g in L:
        thin=g.W.max()<big*.42
        l=np.linalg.norm(np.diff(g.P,axis=0),axis=1);s=np.concatenate([[0],np.cumsum(l)]);tot=max(s[-1],1e-6);s/=tot
        # the heart: a slimmer blade inside
        if g.heart>0:
            q=np.linspace(g.hs,g.he,len(s));P=np.stack([np.interp(q,s,g.P[:,k]) for k in range(3)],1);N=np.stack([np.interp(q,s,g.N[:,k]) for k in range(3)],1)
            e=np.linspace(0,1,len(s));W=np.interp(q,s,g.W)*g.heart*np.minimum(1,(1-e)*3.2)*(1 if g.hs<=0 else np.minimum(1,e*3+.05));R['c'].append(tube(P,W+1e-4,N,g.T*1.1))
        def grow(d): # the same blade, d wider all round and d longer at both ends
            T0,T1=unit(g.P[0]-g.P[1]),unit(g.P[-1]-g.P[-2]);P=np.concatenate([[g.P[0]+T0*d*.6],g.P,[g.P[-1]+T1*d*2.2]]);W=np.concatenate([[g.W[0]*.98],g.W,[0]])+d*2*np.concatenate([[.6],np.ones(len(s)),[.02]]);N=np.concatenate([g.N[:1],g.N,g.N[-1:]]);return P,W,N
        P,W,N=grow(line*(.16 if thin else .30));R['b'].append(tube(P,W,N,np.maximum(g.T,.3),True))
        if not thin and g.ink: P,W,N=grow(line*1.5+g.W.max()*.10);R['e'].append(tube(P,W,N,np.maximum(g.T,.3)+.12,True)) # its glow
    out={}
    # the colour deepens towards the tip (it is multiplied with the colour of the part): a drawn gradient without a picture
    TIP={'c':np.array([.97,.86,1.]),'b':np.array([.95,.55,1.]),'e':np.array([.8,.4,.9])}
    for k,Q in R.items():
        if not Q: continue
        V=[];F=[];C=[];o=0
        for v,f,t in Q: V.append(v);F.append(f+o);o+=len(v);C.append(1-(1-TIP[k])*(ss(.15,.95,t)[:,None]))
        out[k]=(np.concatenate(V),np.concatenate(F),np.concatenate(C))
    return out
S=np.linspace(0,1,9);S7=np.linspace(0,1,7)
ALL={}
def film(n,line=.02,**k):
    def d(f): ALL[n]=(f,n,line,k);return f
    return d
rs=np.random.RandomState

# -- the shapes -------------------------------------------------------------------------------------------------------
@film('crown',frames=8)
def crown(i,n):
    """What leaps up round a heavy landing: two rows of hooked blades, all sweeping the same way, that curl over and tear off."""
    q=[.12,.27,.42,.56,.69,.81,.91,.98][i];L=[];g=rs(3)
    for row,(K,h,r0,w,le) in enumerate([(7,1.,.34,.40,.70),(9,.58,.46,.27,1.35)]):
        for k in range(K):
            a=(k+g.uniform(-.26,.26)+row*.5)/K*2*pi;H=h*g.uniform(.66,1.12)*(1.16 if k%3==0 else .84);lag=g.uniform(0,.12);x=np.clip(q-lag,0.03,1);up=eo(x/.5,2.6)
            er,et=pol(a),pol(a+pi/2);l=H*(.25+.75*up);cut=.66*ss(.48,1.,x);s=cut+(1-cut)*S
            r=r0*(.62+.5*eo(x,2));lean=le*(.55+.5*x);P=er*r+np.outer(s*l*(1-.18*s*x),U)+np.outer(s*l*lean*(.4+.6*s),er)+np.outer(l*(.75+.35*x)*s**1.55,et);P-=np.outer(l*.42*ss(.55,1,x)*s**2,U)
            W=w*(.75+.4*up)*np.where(cut>.02,lens(S,.35,.8,1.2)*(1-.5*cut/.66),horn(S,.95)+.01)*(1-.72*ss(.5,1,x));L.append(Tongue(P,W,er*.9+U*.25,.2,.54 if q<.8 else .44,0 if cut<.02 else .12,.86))
    for k in range(12): # a spray of fine needles through it
        a=(k+g.uniform(-.4,.4))/12*2*pi;x=np.clip(q-.04,0.03,1);d=unit(pol(a)*g.uniform(.5,1.2)+U);l=g.uniform(.8,1.5);s0=.25+l*.72*ss(.2,1,x);s1=max(s0+.04,.25+l*eo(x/.45,2.2));w=.032*(1-ss(.4,1,x))
        if w>.004: L.append(Tongue(np.outer(s0+(s1-s0)*S7,d),w*lens(S7,.4,1,1),pol(a+pi/2),.6,.6,.1,.9,False))
    return L
@film('burst',frames=7,line=.016)
def burst(i,n):
    """The star of a blow, in the round: long needles from one point; they leave it and thin out."""
    q=[.12,.28,.44,.6,.74,.87,.97][i];g=rs(8);L=[]
    for k in range(34):
        z=1-2*(k+.5)/34;a=k*2.39996+g.uniform(-.3,.3);d=np.array([np.cos(a)*np.sqrt(1-z*z),z,np.sin(a)*np.sqrt(1-z*z)]);long=(1.02 if k%4==0 else .68 if k%2 else .46)*g.uniform(.85,1.1)
        e=eo(q/.6,2.4);s0=.03+.62*ss(.3,1,q)*long;s1=max(s0+.05,long*(.35+.65*e));w=(.105 if k%4==0 else .07)*(1-ss(.42,1.02,q))*(1.15-.2*e)+.004;P=np.outer(s0+(s1-s0)*S7,d);N=np.cross(d,[.3,1,.2]);L.append(Tongue(P,w*(horn(S7,.95) if q<.3 else lens(S7,.22,.8,1.1)),N,.8,.52,.0 if q<.3 else .1,.8))
    return L
def arc(a0,a1,R,w,y=0.,tilt=0.,m=15,peak=.62,dr=0.,sharp=1.):
    s=np.linspace(0,1,m);a=a0+(a1-a0)*s;r=R+dr*s;P=np.stack([np.cos(a)*r,y+tilt*np.sin(s*pi)*R,np.sin(a)*r],1);W=w*lens(s,peak,1.25,sharp);return Tongue(P,W,U,.22,.5,.12,.94)
@film('slash',frames=9,line=.011)
def slash(i,n):
    """One cut: a crescent that runs round its circle, thin at the tail, broad behind the point, and tears into threads.  In front is -Z; from right to left."""
    q=[.05,.15,.26,.37,.48,.60,.72,.83,.93][i];L=[] # the very run of the painted cut (glow.py blade): from -X round through -Z to +X
    def run(R,w,lag=0.,y=0.,p=.72,ink=True,heart=.62):
        x=np.clip(q-lag,.01,1);h=min(1.03,-.04+1.1*eo(x/.34,2.4));t=max(0,-.06+1.12*ss(.20,.93,x));h=max(h,t+.03);k=arc(pi*(1-t),pi*(1-h),R,w*(1-.5*ss(.5,1,x))*min(1,(h-t)*2.4)+.002,y,0,27,p);k.ink=ink;k.heart=heart;L.append(k)
    run(.436,.074);run(.395,.018,.03,.015,.6,False,.5);run(.352,.013,.06,-.015,.55,False,.5);run(.478,.010,.02,.02,.7,False,.5)
    return L

@film('claw',frames=6,line=.014)
def claw(i,n):
    """Three gashes side by side, upright, facing +Z."""
    q=[.16,.34,.52,.69,.84,.96][i];L=[]
    for k in range(3):
        x=np.clip(q-k*.05,0,1);s=S;h=eo(x/.42,2);t=ss(.4,1.05,x)*.9;e=t+(max(h,t+.05)-t)*s;off=(k-1)*.3;l=1.05 if k==1 else .84
        P=np.stack([off+.22*np.sin(e*pi)*(1)-.42*(e-.5)*1.1,l*(.5-e),.10*np.sin(e*pi)],1);L.append(Tongue(P,(.13 if k==1 else .1)*lens(s,.45,.9,1)*(1-.75*ss(.45,1,x))+.003,[0,0,1],.35,.5,.12,.88))
        x2=np.clip(x*1.15-.12,0,1);h=eo(x2/.42,2);t=ss(.35,1,x2)*.92;e=t+(max(h,t+.04)-t)*s;o2=off+(.11 if k<2 else -.12);w=.035*(1-.7*ss(.4,1,x2))
        if x2>0: L.append(Tongue(np.stack([o2+.2*np.sin(e*pi)-.42*(e-.5)*1.1,l*.82*(.5-e),.02+.10*np.sin(e*pi)],1),w*lens(s,.5,1,1)+.002,[0,0,1],.4,.4,.12,.88))
    return L
@film('nose',frames=5,line=.02)
def nose(i,n):
    """The pressed air before something that rushes ahead: layered blades that sweep back from one point.  Flies towards -Z; its point is the pivot, it is 1 long."""
    fly=i<3;q=i/3 if fly else [0,0,0,.45,.85][i];g=rs(20+(i if fly else 2));L=[]
    for row,(K,Rr,ln,w) in enumerate([(9,.36,1.,.17),(8,.25,.8,.12),(6,.13,.95,.09)]):
        for k in range(K):
            a=(k+row*.5+g.uniform(-.2,.2))/K*2*pi+q*.5;l=ln*g.uniform(.72,1.1);c0=.02+q*.35*(not fly);s=c0+(1-c0)*S;rr=Rr*(1+.45*q*(not fly))*np.sqrt(s)*(1+.25*s);er=np.array([np.cos(a),np.sin(a)*.9,0]);tw=.55*s+q*.2
            e=np.stack([np.cos(a+tw),np.sin(a+tw)*.9,0*tw],1);P=e*rr[:,None]+np.outer(s*l,[0,0,1.]);P+=e*(np.maximum(0,s-.7)**1.5*.55)[:,None]*g.uniform(.4,1.5)
            W=w*lens(S,.55,.75,1.2)*(1-.75*q*(not fly))+.003;L.append(Tongue(P,W,e,.25,.5 if row else .4,.08,.8))
    return torn(L,g,.5,.3,.25,.08)
@film('pillar',frames=8,line=.022)
def pillar(i,n):
    """A bundle of upright blades: shoots out of the ground, stands, turns and frays from below.  1 high, about .34 wide."""
    q=[.1,.22,.36,.5,.64,.77,.89,.98][i];g=rs(11);L=[]
    for k in range(16):
        ring=0 if k<3 else 1 if k<8 else 2;R=[.03,.10,.17][ring]*(1+.3*q);a=k*2.39996+q*1.3*(1 if ring else -1);h=[1.,.78,.95][ring]*g.uniform(.74,1.06);x=np.clip(q-g.uniform(0,.1),.02,1);top=h*eo(x/.34,2.2);bot=h*.94*ss(.46,1.04,x)*g.uniform(.72,1.05);bot=min(bot,top-.03);s=S;y=bot+(top-bot)*s
        aa=a+y*.9*(1 if ring!=1 else -1)*.7;P=np.stack([np.cos(aa)*R*(1-.35*y),y,np.sin(aa)*R*(1-.35*y)],1);w=[.20,.12,.022][ring]*g.uniform(.8,1.2)*(1-.82*ss(.40,1,x));W=w*(horn(s,.8)+.01 if bot<.02 else lens(s,.3,.8,1.))+.002;L.append(Tongue(P,W,np.stack([np.cos(aa),0*aa,np.sin(aa)],1),.4,.6,.0 if bot<.02 else .1,.92,ring<2))
    for k in range(7): # skirts at its foot
        a=(k+g.uniform(-.2,.2))/7*2*pi;x=np.clip(q-.04,0,1);l=.30*eo(x/.4)*g.uniform(.7,1.2);er,et=pol(a),pol(a+pi/2);s=S7;P=er*(.10+.14*x)+np.outer(s*l*.9,er)+np.outer(s*l*(.5-.4*x)*(1-.5*s),U)+np.outer(l*.6*s**1.6,et);w=.10*(1-ss(.35,.9,x))
        if w>.006: L.append(Tongue(P,w*horn(s,1.),U*.8-er*.3,.3,.5,0,.85))
    return L
@film('wave',frames=8,line=.014)
def wave(i,n):
    """The shock that runs over the ground: a broken ring of flat hooked tongues.  Lies on the ground, radius .5."""
    q=[.1,.23,.36,.5,.63,.76,.88,.97][i];g=rs(7);L=[]
    for k in range(5): # the front itself: broad brush strokes, not a hoop
        a=(k+g.uniform(-.2,.2))/5*2*pi+q*.35;R=.14+.32*eo(q,1.8);sp=1.05*g.uniform(.8,1.2);s=np.linspace(0,1,13);aa=a+sp*s;w=.095*g.uniform(.75,1.2)*(1-.86*ss(.35,1,q));P=np.stack([np.cos(aa)*(R+.035*s),.015+.03*np.sin(s*pi)*(1-q),np.sin(aa)*(R+.035*s)],1);L.append(Tongue(P,w*lens(s,.66,1,.9)+.002,U,.25,.56,.1,.94))
    for k in range(15):
        a=(k+g.uniform(-.35,.35))/15*2*pi+q*.35;x=np.clip(q-g.uniform(0,.1),0.02,1);R=.16+.29*eo(x,1.8);l=.26*g.uniform(.45,1.3)*eo(x/.5)*(1-.35*ss(.6,1,x));er,et=pol(a),pol(a+pi/2);s=S7;P=er*R+np.outer(s*l,er)+np.outer(l*.8*s**1.5,et)+np.outer(.10*l*np.sin(s*pi)*(1-x)*3,U)+U*.012;w=.052*g.uniform(.6,1.3)*(1-.88*ss(.35,1,x))
        if w>.004: L.append(Tongue(P,w*horn(s,1.05),U,.3,.5,0,.85,k%3==0))
    return L
@film('orb',frames=3,line=.022)
def orb(i,n):
    """A ball of force: ribbons wound round a white core.  Diameter 1; the three frames follow each other for as long as it lives."""
    L=[];g=rs(4)
    for k in range(8):
        a=k*2.39996+i*.28;ax=unit(np.array([np.cos(a),g.uniform(-.7,.7),np.sin(a)]));u=unit(np.cross(ax,[.2,1,.1]));v=np.cross(ax,u);ph=k*1.7+i*.7;sp=[2.4,1.7,2.9][k%3];s=np.linspace(0,1,11);t=ph+sp*s;R=.5-.05*(k%3);off=g.uniform(-.55,.55)
        P=(np.outer(np.cos(t),u)+np.outer(np.sin(t),v))*np.sqrt(1-off*off)*R+ax*off*R;L.append(Tongue(P,(.13 if k%2 else .09)*lens(s,.6,1,1),P,.18,.42,.1,.92))
    for t in range(3): # the core, as three crossed fat lenses
        d=np.eye(3)[t];L.append(Tongue(np.outer(np.linspace(-.3,.3,7),d),.52*np.sin(np.linspace(.08,pi-.08,7)),np.eye(3)[(t+1)%3],1.,.9,.05,.95))
    return L
@film('bolt',frames=6,line=.02)
def bolt(i,n):
    """Lightning that stands on the ground, 1 high: four different strokes, then two that thin out.  Stretch it as you like."""
    k=min(i,3);thin=[1,1.1,.95,.8,.5,.24][i];L=[]
    def path(g,a,b,m,j): # crooked, never kinked back
        P=[a+(b-a)*t for t in np.linspace(0,1,m)];return np.array([p+(np.append(g.uniform(-j,j,1),[0])@np.array([[1,0,0],[0,0,0]])+np.array([0,g.uniform(-.02,.02),g.uniform(-j,j)]) if 0<x<m-1 else 0) for x,p in enumerate(P)])
    g=rs(40+k);M=path(g,np.array([g.uniform(-.1,.1),1.,g.uniform(-.1,.1)]),np.zeros(3),9,.075);W=.05*thin*np.linspace(.55,1.25,9);W[-1]*=.5;L.append(Tongue(M,W,[0,0,1.],.9,.55,0,1.))
    for b in range(5):
        x=g.randint(1,7);d=unit(np.array([g.choice([-1,1])*g.uniform(.5,1),-g.uniform(.5,1.1),g.uniform(-.8,.8)]));l=g.uniform(.14,.34);B=path(g,M[x],M[x]+d*l,5,.03);L.append(Tongue(B,.026*thin*horn(np.linspace(0,1,5),.7)+.002,[0,0,1.],.9,.5,0,.9))
    for b in range(7): # where it runs into the ground
        a=b/7*2*pi+g.uniform(-.3,.3);B=path(g,np.zeros(3)+U*.01,pol(a,g.uniform(.12,.26),.012),5,.02);B[:,1]=.012;L.append(Tongue(B,.026*thin*horn(np.linspace(0,1,5),.7)+.002,U,.9,.5,0,.9))
    return L
@film('spray',frames=7,line=.013)
def spray(i,n):
    """Long thin whips that fly out of a blow in arches and fall."""
    q=[.14,.28,.42,.57,.71,.85,.96][i];g=rs(15);L=[]
    for k in range(10):
        a=(k+g.uniform(-.35,.35))/10*2*pi;x=np.clip(q-g.uniform(0,.08),.02,1);R=g.uniform(.55,1.1);H=g.uniform(.45,1.05);h=eo(x/.62,2);t=ss(.22,1.05,x)*.92;e=t+(max(h,t+.06)-t)*np.linspace(0,1,14);er,et=pol(a),pol(a+pi/2);P=np.outer(e*R,er)+np.outer(H*4*e*(1-e*.88)*.62,U)+np.outer(.18*e*e,et);w=(.036 if k%3 else .10)*(1-.75*ss(.4,1,x));L.append(Tongue(P,w*lens(np.linspace(0,1,14),.7,1.1,.9)+.001,er*.3+U,.4,.56,.1,.96,k%3==0))
    return L
@film('flame',frames=8,line=.02)
def flame(i,n):
    """A standing fire, 1 high: tongues that climb, part and tear off.  Its frames follow each other round and round."""
    L=[];g=rs(9)
    for k in range(13):
        ph=((i/8)+k*.37)%1;a=k*2.39996;R=[.07,.2,.29][k%3];h=[1.,.72,.46][k%3];er,et=pol(a),pol(a+pi/2);y0=.0 if ph<.5 else (ph-.5)*.9*h;y1=h*(.45+.62*ph);s=S;y=y0+(y1-y0)*s;sw=.15*np.sin(y*6.5+ph*2*pi+k)*s**1.3
        P=np.outer(R*(1-.62*(y/h)**1.2),er)+np.outer(y,U)+np.outer(sw,et);w=[.30,.23,.16][k%3]*(1-.6*ss(.5,1,ph));L.append(Tongue(P,w*(np.where(s<.22,.62+.38*np.sin(s/.22*pi/2),np.clip((1-s)/.78,0,1)**1.35) if ph<.5 else lens(s,.26,.7,1.1))+.002,er,.4,.5 if k%3<2 else .35,0 if ph<.5 else .1,.72))
    return torn(L,g,.5,.36,.2,.12,(.25,.6))
@film('icecrown',frames=4,line=.016)
def icecrown(i,n):
    """Straight cut needles of ice that shoot out of the ground and lean outward; the last frame is their shards."""
    q=[.3,.75,1.,1.][i];g=rs(12);L=[]
    for k in range(17):
        ring=0 if k<4 else 1 if k<10 else 2;K=[4,6,7][ring];a=(k+g.uniform(-.25,.25))/K*2*pi+ring;le=[.18,.55,.95][ring];l=[1.05,.78,.5][ring]*g.uniform(.75,1.1)*q;d=unit(U+pol(a)*le);p=pol(a,[.08,.2,.36][ring]);w=[.21,.17,.12][ring];s=np.array([0,.32,.72,1.])
        if i<3: L.append(Tongue(p+np.outer(s*l,d),w*np.array([.72,1,.7,.02]),np.cross(d,pol(a+pi/2)),.8,.62,.03,.93))
        else:
            for j in range(2): o=p+d*l*(.35+.55*j)+pol(a,.16+.1*j);e=unit(d+pol(a+1.2*(j+1))*.8);z=.055*g.uniform(.7,1.3);L.append(Tongue(o+np.outer(np.array([-1.4,-.2,1.9])*z,e),z*np.array([.1,1.1,.05]),pol(a),.7,.5,.15,.8))
    return L
@film('swirl',frames=7,line=.014)
def swirl(i,n):
    """A flat whirl of long curved blades that run into the middle, a little like a bowl.  Radius .5."""
    q=[.13,.28,.43,.58,.72,.86,.97][i];g=rs(6);L=[]
    for k in range(10):
        a=k/10*2*pi+q*1.9+g.uniform(-.1,.1);r1=.5*g.uniform(.78,1.03);x=q;i0=.08+.36*ss(.5,1,x);s=np.linspace(0,1,14);out=eo(x/.45,2);r=i0+(max(r1*out,i0+.04)-i0)*s;aa=a-2.3*(r/.5)**.8;P=np.stack([np.cos(aa)*r,.13*(r/.5)**2,np.sin(aa)*r],1);w=(.10 if k%2 else .026)*(1-.8*ss(.45,1,x));L.append(Tongue(P,w*lens(s,.62,1,1)+.001,U,.25,.55,.08,.94,k%2==1))
    return L
@film('lance',frames=7,line=.012)
def lance(i,n):
    """A stab: one long spear of light towards -Z (1 long, the pivot at its back), with hooks of air that peel off it."""
    q=[.14,.28,.42,.56,.7,.84,.96][i];g=rs(3);L=[]
    h=eo(q/.3,2);t=.86*ss(.4,1.03,q);s=np.linspace(0,1,9);z=t+(max(h,t+.05)-t)*s;w=.074*(1-.72*ss(.35,1,q));L.append(Tongue(np.outer(-z,[0,0,1.]),w*lens(s,.7,1,.8)+.002,U,1.,.58,.1,.96))
    for k in range(10):
        a=k*2.39996;f=.18+.07*k;x=np.clip(q*1.25-f*.5,0,1)
        if x<=0: continue
        l=.24*eo(x)*g.uniform(.7,1.2);er=np.array([np.cos(a),np.sin(a),0]);et=np.array([-np.sin(a),np.cos(a),0]);w=.032*(1-ss(.3,.85,x))
        if w>.004: P=np.outer(-f+S7*l,[0,0,1.])+np.outer(.03+.13*x*S7**.8,er)+np.outer(.12*S7**1.6,et);L.append(Tongue(P,w*lens(S7,.25,.8,1.1),er,.35,.5,.08,.85))
    return L
@film('halo',frames=4,line=.012)
def halo(i,n):
    """A drawn ring: three brush strokes that chase each other, with hooks.  Lies flat, radius .5."""
    q=[.15,.45,.75,.95][i];L=[]
    for k in range(3):
        a=k*2*pi/3+q*1.2;sp=1.95*(1-.35*ss(.6,1,q));w=.052*(1-.8*ss(.45,1,q));s=np.linspace(0,1,15);aa=a+sp*s;r=.44+.03*s;L.append(Tongue(np.stack([np.cos(aa)*r,0*s,np.sin(aa)*r],1),w*lens(s,.85,1.6,.8)+.003,U,.4,.5,.2,.95))
        o=pol(a+sp*.86,.46);d=unit(pol(a+sp*.86)+pol(a+sp*.86+pi/2)*.7);L.append(Tongue(o+np.outer(S7*.13,d),w*.8*horn(S7,1.2)+.002,U,.4,.45,0,.8))
    return L
@film('gyre',frames=6,line=.018)
def gyre(i,n):
    """A standing whirl, 1 high: blades that climb round a funnel."""
    q=[.14,.32,.5,.68,.84,.96][i];g=rs(17);L=[]
    for k in range(13):
        x=np.clip(q-g.uniform(0,.08),.02,1);a=k*2.39996;y0=g.uniform(0,.5)*(k>2);sp=g.uniform(2.,3.1);h=g.uniform(.3,.5);t=.8*ss(.45,1.04,x);e=t+(max(eo(x/.4,2),t+.05)-t)*np.linspace(0,1,17);y=y0+h*e;r=.06+.34*y**1.15+.03*(k%3);aa=a+sp*e+q*1.4;P=np.stack([np.cos(aa)*r,y,np.sin(aa)*r],1);w=[.115,.03,.022][k%3]*(1-.8*ss(.42,1,x));L.append(Tongue(P,w*lens(np.linspace(0,1,17),.6,1,1)+.001,np.stack([np.cos(aa),0*aa+.3,np.sin(aa)],1),.22,.54,.08,.94,k%3==0))
    return L
@film('bloom',frames=7,line=.016)
def bloom(i,n):
    """A flower of light that opens: three rows of broad petals; at last they let go.  Radius about .8, .7 high."""
    q=[.12,.28,.44,.6,.75,.88,.97][i];g=rs(19);L=[]
    for row,(K,l0,w0,o0) in enumerate([(5,.62,.30,.35),(7,.72,.30,.85),(9,.74,.24,1.35)]):
        for k in range(K):
            a=(k+row*.5)/K*2*pi+q*.35*(1 if row%2 else -1);x=np.clip(q-g.uniform(0,.06),.02,1);op=o0*(.35+.75*eo(x/.6,2));l=l0*eo(x/.4,2)*g.uniform(.92,1.05);er=pol(a);s=S;th=op*(.45+.75*s);dr=np.cumsum(np.sin(th))/9*l;dy=np.cumsum(np.cos(th))/9*l;away=.45*ss(.62,1.05,x);P=np.outer(.05+dr+away*.7,er)+np.outer(dy*.9+away*.35,U);w=w0*(1-.8*ss(.6,1.02,x));N=np.stack([np.cos(a)*np.cos(th),np.sin(th),np.sin(a)*np.cos(th)],1);L.append(Tongue(P,w*lens(s,.58,.7,.75)+.003,N,.12,.42,.02,.78))
    return L
@film('comet',frames=4,line=.018)
def comet(i,n):
    """Something that flies towards -Z, 1 long: a hot head (the pivot) and a tail of licking blades.  The frames follow each other."""
    L=[];ph=i/4;g=rs(23);L.append(Tongue(np.outer(np.linspace(-.16,.2,7),[0,0,1.]),.26*np.sin(np.linspace(.12,pi-.1,7)),U,1.,.75,.04,.96))
    for k in range(11):
        a=k*2.39996+ph*1.57;f=(ph+k*.29)%1;l=[.95,.7,.5][k%3];er=np.array([np.cos(a),np.sin(a),0]);et=np.array([-np.sin(a),np.cos(a),0]);z0=-.08+.5*f*(k%3>0);s=S;P=np.outer(z0+s*l*(.7+.3*np.sin(f*pi)),[0,0,1.])+np.outer(.10*(1-s)**.6+.03*np.sin(s*7+ph*2*pi+k),er)+np.outer(.08*np.sin(s*5-ph*2*pi)*s,et);w=[.13,.09,.06][k%3]*(np.sin(f*pi)*.6+.4 if k%3 else 1);L.append(Tongue(P,w*lens(s,.22,.8,1.2)+.002,er,.35,.5,.05,.8))
    return L

@film('blast',frames=8,line=.02)
def blast(i,n):
    """An explosion as it is drawn: hooked tongues of fire that tear out of one point, all turning the same way, hollow out and break into splinters.  Faces +Z, radius about 1."""
    q=[.10,.22,.35,.48,.61,.74,.86,.96][i];g=rs(31);L=[]
    for k in range(11): # the big hooks
        a=(k+g.uniform(-.3,.3))/11*2*pi;l=g.uniform(.72,1.12)*(1.12 if k%3==0 else .86);x=np.clip(q-g.uniform(0,.08),.03,1);e=eo(x/.5,2.4);t=.74*ss(.4,1.04,x);dz=g.uniform(-.45,.6);r=l*(.16+.92*e);s=t+(1-t)*S;turn=a+(.75+.35*x)*s**1.4;P=np.stack([np.cos(turn)*r*s,np.sin(turn)*r*s,dz*r*s*(1-.3*s)],1);w=(.34 if k%3==0 else .25)*(1-.72*ss(.42,1.02,x));L.append(Tongue(P,w*(horn(S,.75) if t<.03 else lens(S,.36,.7,1.))+.003,[0,0,1.],.42,.56 if q<.7 else .4,.0 if t<.03 else .1,.78))
    for k in range(16): # needles between them
        a=(k+g.uniform(-.35,.35))/16*2*pi+.2;l=g.uniform(.7,1.35);x=np.clip(q-g.uniform(0,.05),.03,1);e=eo(x/.42,2.4);s0=l*(.1+.66*ss(.2,1,x));s1=max(s0+.05,l*(.3+.75*e));dz=g.uniform(-.7,.8);d=unit(np.array([np.cos(a),np.sin(a),dz]));w=.07*(1-.9*ss(.35,1,x))
        if w>.008: L.append(Tongue(np.outer(s0+(s1-s0)*S7,d),w*lens(S7,.25,.8,1.),np.cross(d,[.2,.3,1.]),.6,.5,.1,.75))
    return torn(L,g,.5,.36,.3,.16) if q<.9 else L
@film('spall',frames=8,line=.014)
def spall(i,n):
    """What a blow tears loose: long splinters that are thrown up and out, turn over and fall.  Radius about 1 on the ground."""
    q=[.08,.2,.33,.46,.6,.73,.86,.97][i];g=rs(37);L=[]
    for k in range(15):
        a=(k+g.uniform(-.4,.4))/15*2*pi;v=g.uniform(.45,1.05);h=g.uniform(.5,1.15);x=q;er,et=pol(a),pol(a+pi/2);c=er*(.08+v*eo(x,1.6))+U*(h*4*x*(1-x*.98)*.8+.03);spin=k*1.3+g.uniform(3,6)*x;d=unit(er*np.cos(spin)+U*np.sin(spin)*1.1+et*.5*np.sin(spin*.7));z=g.uniform(.10,.2)*(1.15 if k%4==0 else .8)*(1-.75*ss(.7,1,x));b=unit(np.cross(d,U+et*.3))
        P=c+np.outer(np.array([-1.,-.35,.25,1.3])*z,d)+np.outer(np.array([0,.16,-.08,.1])*z,b);L.append(Tongue(P,z*np.array([.04,.62,.40,.02]),np.cross(d,b),.55,.55,.08,.8))
    return L
@film('shard',frames=5,line=.05)
def shard(i,n):
    """Five splinters of stone or light, about 1 long: every frame is another one (they do not follow each other)."""
    g=rs(50+i);L=[];L.append(Tongue(np.array([[0,-.5,0],[.05,-.18,.02],[-.05,.16,-.02],[.04,.55,0]])+np.append(g.uniform(-.05,.05,(4,2)),np.zeros((4,1)),1),np.array([.03,.34,.24,.01])*g.uniform(.8,1.25),[0,.1,1.],.6,.5,.06,.8))
    for j in range(2): d=unit(np.array([g.choice([-1,1])*.55,g.uniform(.3,1),g.uniform(-.4,.4)]));o=np.array([0,g.uniform(-.2,.15),0]);L.append(Tongue(o+np.outer(np.array([0,.4,1])*g.uniform(.24,.4),d),np.array([.16,.10,.005]),[0,0,1.],.6,.45,0,.75))
    return L
@film('wisp',frames=9,line=.016)
def wisp(i,n):
    """Dust and smoke as they are drawn: low hooks that roll outwards, curl over at the tip and thin away.  On the ground, radius about 1, .5 high."""
    q=[.1,.22,.34,.46,.58,.7,.81,.91,.98][i];g=rs(41);L=[]
    for k in range(26):
        lay=k%3;a=(k+g.uniform(-.4,.4))/26*2*pi+q*.5;x=np.clip(q-g.uniform(0,.1),.03,1);R=[.24,.30,.2][lay]+[.62,.70,.5][lay]*eo(x,2.)*g.uniform(.82,1.12);sp=[.75,.5,.6][lay]*g.uniform(.7,1.25);h=[.03,.02,.16][lay]+[.10,.0,.26][lay]*x*g.uniform(.6,1.3);s=np.linspace(0,1,10);t=.7*ss(.45,1.04,x);e=t+(max(eo(x/.4,2),t+.05)-t)*s;aa=a+sp*e;hook=np.maximum(0,s-.55)/.45;rr=R+.10*e+.13*hook**2*(lay!=1);y=h*(.35+.65*np.sin(s*pi*.62))+.11*hook**1.8*(lay!=1)
        w=[.085,.055,.05][lay]*g.uniform(.7,1.25)*(1-.9*ss(.35,1.,x))
        if w>.004: L.append(Tongue(np.stack([np.cos(aa)*rr,y+.012,np.sin(aa)*rr],1),w*lens(s,.52,1,1)+.001,U+pol(a)*.35,.3,.45,.1,.85))
    return torn(L,g,.5,.3,.3,.045)
@film('crag',frames=6,line=.02)
def crag(i,n):
    """Teeth of rock (or of anything solid) that burst out of the ground round a blow, stand and sink.  Radius about 1."""
    q=[.35,.8,1.,1.,.7,.3][i];g=rs(61);L=[]
    for k in range(16):
        ring=0 if k<4 else 1 if k<10 else 2;K=[4,6,6][ring];a=(k+g.uniform(-.28,.28))/K*2*pi+ring*.9;le=[.3,.7,1.1][ring]*g.uniform(.8,1.25);l=[.95,.72,.45][ring]*g.uniform(.7,1.2)*q;er,et=pol(a),pol(a+pi/2);d=unit(U+er*le+et*g.uniform(-.2,.35));p=er*[.12,.42,.72][ring];w=[.30,.25,.19][ring]*g.uniform(.8,1.2);s=np.array([0,.3,.62,.8,1.]);k1=np.outer(np.array([0,.05,-.05,.05,0])*l,et);P=p-U*.05+np.outer(s*l,d)+k1;L.append(Tongue(P,w*np.array([1.,.82,.56,.3,.01])*(.55+.45*q),er,.7,.42,.02,.78))
    return L

def make(name):
    f,n,line,k=ALL[name];N=k['frames'];M=[]
    for i in range(N):
        for lay,(V,F,C) in layers(f(i,N),line).items():
            V=V*10;lo,hi=V.min(0),V.max(0);mid=(lo+hi)/2;size=np.maximum(hi-lo,.001);q=V-mid
            # flat normals are never seen (the shapes shine by themselves): one direction for all keeps the file small
            v=[[int(round(x*1000)) for x in p]+[0,100,0]+[int(round(x*100)) for x in c] for p,c in zip(q,C)]
            e=dict(j='Body',m='glow',name=f'{i+1}{lay}',t=0,col=[1,1,1],mid=mid.tolist(),size=size.tolist(),v=v,f=[int(x) for x in F.reshape(-1)]);e['key']=hashlib.md5(json.dumps([e['v'],e['f'],e['name'],name]).encode()).hexdigest()[:14];M.append(e)
    return dict(name=name,height=1,joints=[dict(n='Root',p=[0,0,0],u=None),dict(n='Body',p=[0,0,0],u='Root')],meshes=M,folder='Vfx',solidbox=None)
if __name__=='__main__':
    a=sys.argv[1:];see=None
    if a and a[0]=='--see': see=a[1];a=a[2:]
    for n in a or ALL:
        e=make(n);json.dump(e,open(f'{OUT}/Vfx.{n}.json','w'),separators=(',',':'))
        t=[sum(len(m['f'])//3 for m in e['meshes'] if m['name'][0]==str(i+1)) for i in range(ALL[n][3]['frames'])];print(n,'frames',len(t),'triangles',t)
