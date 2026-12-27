"""Ink: the pictures of the last halo's guardian and of the impact frames. Black that stays black with a burning rim: the
grey is 0 in the middle of a stroke and 1 along its edge, so the game's tint colours the edge alone.
ink.py [name ...]"""
from films import *
from films import J as _all
from scipy.ndimage import distance_transform_edt as edt
from PIL import ImageDraw
MINE={}
def ink(f): MINE[f.__name__]=f;return f
def rimmed(m,rim=3.2,glow=9.,inner=0.,heat=1.,thin=1.): # m: bool mask -> light, alpha
    m=m>.5;z=K if len(m)==N else 1;d=edt(m)/z;o=edt(~m)/z;l=1-ss(rim*.55,rim,d);l=np.maximum(l,inner*np.exp(-(d-rim).clip(0)/9));g=np.exp(-(o/glow)**1.3)*.62*heat;a=np.where(m,1.,g*thin);return np.where(m,l,1.),a
def polys(P,n=N*2): # filled shapes, smooth at the rim
    im=Image.new('L',(n,n));d=ImageDraw.Draw(im)
    for p in P: d.polygon([tuple((np.asarray(q)+1)/2*n) for q in p],fill=255)
    return half(np.asarray(im,np.float32)/255) if n==N*2 else np.asarray(im,np.float32)/255
def spike(base,ang,L,w,bend,k=1.,n=14,barb=0,g=None): # a curved thorn: outline from its foot to its tip; k = how much of it is out
    t=np.linspace(0,1,n+1)*k;a=ang+bend*t;dx=np.cumsum(np.cos(a))*L*k/n;dy=np.cumsum(np.sin(a))*L*k/n;c=np.stack([base[0]+dx,base[1]+dy],1);r=w*(1-np.linspace(0,1,n+1)**1.35)*(.35+.65*k)
    if barb and g is not None: r=r*(1+barb*g.uniform(-.5,1,n+1)*(np.linspace(0,1,n+1)<.9))
    q=np.stack([-np.sin(a),np.cos(a)],1)*r[:,None];return np.vstack([c+q,(c-q)[::-1]])
ease=lambda q,p=3.: 1-(1-np.clip(q,0,1))**p
@ink
def inkburst():
    # strokes of a dry brush thrown out from one point: they shoot out thin and sharp, and run dry along their own length
    g=np.random.default_rng(701);S=[(g.uniform(-np.pi,np.pi),g.uniform(.5,1.)**.8,.006+.038*g.random()**2.6,g.uniform(-.22,.22),g.uniform(0,.16)) for _ in range(150)]
    A=np.arctan2(V,U);dry=np.zeros_like(R);tot=0
    for k,(fa,fr) in enumerate([(26,1.1),(61,1.9),(127,3.1)]):
        h=g.uniform(0,1,(12,fa));x=(A/(2*np.pi)+.5)*fa;y=np.clip(R,0,1.2)*fr*3;i0=np.floor(x).astype(int);j0=np.floor(y).astype(int);fx=x-i0;fy=y-j0;fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy);w=(.5,.3,.2)[k]
        q=lambda j,i:h[np.minimum(j,11),i%fa];dry+=w*((q(j0,i0)*(1-fx)+q(j0,i0+1)*fx)*(1-fy)+(q(j0+1,i0)*(1-fx)+q(j0+1,i0+1)*fx)*fy);tot+=w
    o=[]
    for i in range(F):
        q=(i+.9)/F;P=[]
        for a,L,w,b,dl in S:
            h=ease((q-dl)/.34,3.6)*L*.98;t=h*ss(.12,1.0,q)**1.2*.97
            if h-t<.02: continue
            k=np.linspace(0,1,14);r=t+(h-t)*k;an=a+b*r*.5;m=1-.75*ss(.5,1,q);ww=w*(.35+1.1*r)*np.sin(np.pi*np.clip(k**.8,0,1))**.7*m
            c=np.stack([np.cos(an)*r,np.sin(an)*r],1);z=np.stack([-np.sin(an),np.cos(an)],1)*ww[:,None];P.append(np.vstack([c+z,(c-z)[::-1]]))
        m=polys(P)*(dry>.24+.34*ss(.3,1,q));l,a=rimmed(m,1.7,4.5,heat=1-ss(.2,.9,q)*.75);core=np.exp(-(R/(.40*(1-q)**1.7+.01))**2)*(1-ss(.08,.42,q));o.append((np.clip(l+core,0,1),np.clip(a+core,0,1)*edge(.99)))
    sheet('inkburst',o)
@ink
def talons():
    # black claws break out of the ground side by side, seen from the side; the foot is at the bottom edge
    g=np.random.default_rng(711);B=[]
    for i in range(19): x=-.78+1.56*i/18+g.uniform(-.05,.05);k=1-abs(x)**1.4*.55;B.append((x,-np.pi/2+x*1.05+g.uniform(-.12,.12),g.uniform(.85,1.5)*k,g.uniform(.04,.092),g.uniform(.25,1.0)*(1 if x>0 else -1)*(-1 if g.random()<.35 else 1),abs(x)*.16+g.uniform(0,.07)))
    n=noise(712,4,9);o=[]
    for i in range(F):
        q=(i+.7)/F;P=[]
        for x,a,L,w,b,dl in B:
            k=ease((q-dl)/.2,3)*(1+.06*np.sin(min(1,max(0,(q-dl)/.3))*np.pi));P.append(spike((x,.95),a,L*.92*min(1,k),w,b,min(1,k)))
        m=polys(P);out=ss(.6,1.02,q);m=m*(n>out*.95*(.62+.5*(V+1)/2+.02));l,a=rimmed(m,3.4,10,heat=1-out*.8,inner=.10);foot=np.exp(-((U/(.75))**2+((V-.93)/.12)**2))*(1-ss(.15,.7,q));o.append((np.clip(l+foot,0,1),np.clip(a+foot,0,1)*ss(1.0,.965,V)*edge(.995)*(1-ss(.94,1.02,q))))
    sheet('talons',o)
@ink
def rend():
    # the air is torn from left to right: a white thread, then a black mouth with a burning lip, then splinters
    g=np.random.default_rng(721);x=np.linspace(-1,1,90);j1=np.interp(x,np.linspace(-1,1,34),g.uniform(.45,1.25,34));j2=np.interp(x,np.linspace(-1,1,30),g.uniform(.45,1.25,30));mid=np.interp(x,np.linspace(-1,1,16),g.uniform(-.03,.03,16));X_=[(g.uniform(-.85,.85),g.choice([-1,1]),g.uniform(.15,.55),g.uniform(.012,.034),g.uniform(-.6,.6)) for _ in range(40)];n=noise(722,4,10);o=[]
    for i in range(F):
        q=(i+.6)/F;h=ease(q/.13,2)*2-1;wd=.155*ease((q-.06)/.16,3)*(1-ss(.5,1,q)**1.5*.9)+.012*(1-ss(.5,1,q));pr=np.clip(1-np.abs(x)**2.2,0,1)**.8;k=(x<=h+.02);X2=x[k];P=[]
        if len(X2)>2: P.append(np.vstack([np.stack([X2*.97,mid[k]-pr[k]*wd*j1[k]],1),np.stack([X2*.97,mid[k]+pr[k]*wd*j2[k]],1)[::-1]]))
        for u,s,L,w,b in X_: # splinters thrown up and down along the tear
            if u<h:
                e=ease((q-.08)/.4,2.4);y0=s*(wd*.6+e*L*.62);r=(1-ss(.35,.95,q));an=(np.pi/2*s+b);P.append(spike((u*.95,y0),an,.26*r*(.4+L),w*r+.001,0,1.,6))
        m=polys(P);m=m*(n>ss(.55,1.05,q)*.75);l,a=rimmed(m,3.6,11,heat=1-ss(.4,1,q)*.75);fl=np.exp(-(V/(.02+.12*(1-q)**3))**2)*(U<h)*ss(1,.7,np.abs(U))*(1-ss(.05,.36,q));tip=np.exp(-(((U-h)/.12)**2+(V/.07)**2))*(q<.16);o.append((np.clip(l+fl+tip,0,1),np.clip(a+fl+tip,0,1)*edge(.99)))
    sheet('rend',o)
@ink
def ribbon():
    # one sweep of a wide wet brush: a bow, sharp at both ends, black with a burning outer lip and long streaks of light that
    # run the way the brush went; it is drawn, then it thins out into threads
    g=np.random.default_rng(732);s=np.linspace(0,1,320);an=np.radians(208+132*s);P=np.stack([np.cos(an)*.98,np.sin(an)*.98+.80],1);T=np.gradient(P,axis=0);T/=np.linalg.norm(T,axis=1)[:,None]
    from scipy.spatial import cKDTree
    d,ix=cKDTree(P).query(np.stack([U.ravel(),V.ravel()],1));ix=ix.reshape(N,N);t=s[ix];nx,ny=-T[ix][...,1],T[ix][...,0];e=(U-P[ix][...,0])*nx+(V-P[ix][...,1])*ny;d=d.reshape(N,N);o=[]
    def streak(seed,across,along):
        h=np.random.default_rng(seed).random((across+3,along+3)).astype(np.float32)
        return lambda x,y: mc(h,[np.clip(x*.5+.5,0,1)*across+1,np.clip(y,0,1)*along+1],order=1)
    A,B=streak(733,8,2),streak(734,19,4)
    for i in range(F):
        q=(i+.9)/F;hd=ease(q/.38,2.4)*1.02;tl=ss(.34,1.04,q)**1.3*1.02;w=.215*np.sin(np.pi*np.clip(t,0,1))**.8*(1-.45*ss(.35,1,q));x=e/(w+1e-4);h=A(x,t)*.6+B(x,t)*.4
        inside=ss(1.,.94,np.abs(x))*(d<w*1.15+.004)*(t<hd-.16*h)*(t>tl-.10*(1-h))
        dry=.12+.62*ss(.3,1.,q)+.34*np.abs(x)**6;m=inside*ss(dry-.02,dry+.03,h+.12*(1-np.abs(x)));l,a=rimmed(m,1.8,4.,heat=.9-.6*ss(.2,.9,q))
        fire=np.clip(ss(.70,.76,B(x,t)*.6+A(x,t)*.4)+ss(.55,.95,x)*.9,0,1)*(1-.5*ss(.3,.9,q));o.append((np.clip(np.where(m>.5,np.maximum(l,fire),1),0,1),np.clip(a,0,1)*edge(.99)))
    sheet('ribbon',o)
@ink
def inkpillar():
    # a tower of light with ragged black sides that stream upwards; loops
    n=noise(741,4,4);m=noise(742,3,9);o=[]
    def at(q,y,x): return mc(q,[((y)%1)*N,((x)%1)*N],order=1,mode='wrap')
    for i in range(F):
        q=i/F;y=(1-V)/2;foot=.5*np.exp(-y*11);w=.27+foot+.10*(at(n,V*.45+q,U*.0+.3)-.5);x=np.abs(U)/w;t=at(n,V*.42+q,U*1.5)*.6+at(m,V*.55+q*2,U*2.2)*.4;s=at(m,V*.24+q,U*3.1)
        core=ss(.62,.18,x+(t-.5)*.7);body=ss(1.02,.86,x+(t-.5)*.6);black=ss(1.72+foot*.6,1.5,x+(t-.5)*1.9+(s-.5)*1.3)*(1-body);str_=(ss(.60,.68,s)*body*(1-core));l=body*(.44+.12*(t>.5))+core*.75;l=l*(1-str_*.92);lip=np.exp(-((x+(t-.5)*.6-.96)/.06)**2)*.8;l=np.clip(l+lip,0,1);a=np.clip(body+black*.95+.25*np.exp(-(x/2.2)**2),0,1);l=np.where((black>.3)&(body<.4),0.,l);o.append((np.clip(l,0,1),a*ss(-1.,-.72,V)*ss(1.,.93,V)*edge(.99)))
    sheet('inkpillar',o)
@ink
def blackhole():
    # a black sun behind its tilted wheel of light; loops
    n=noise(751,4,5);m=noise(752,3,9);o=[];r0=.30;tl=-.30;u=U*np.cos(tl)+V*np.sin(tl);v=-U*np.sin(tl)+V*np.cos(tl)
    for i in range(F):
        q=i/F;hole=ss(r0,r0-.012,R);ring=np.exp(-((R-r0*1.06)/.016)**2)*1.2+np.exp(-((R-r0*1.18)/.05)**2)*.5
        def disk(sq,sgn): # the wheel seen flat: rings of gas that run round
            rr=np.hypot(u,v/sq);an=np.arctan2(v/sq,u)/(2*np.pi);s=mc(n,[((rr*1.4)%1)*N,((an*2-q*2)%1)*N],order=1,mode='wrap')*.6+mc(m,[((rr*2.2)%1)*N,((an*3-q*3)%1)*N],order=1,mode='wrap')*.4;b=ss(.36,.44,rr)*ss(.97,.72,rr);k=b*(.25+1.5*ss(.42,.66,s))*(1.15-.55*rr+.25*np.cos(an*2*np.pi-.6));return k*((v*sgn)>0),b*((v*sgn)>0)
        f,fa=disk(.20,1);bk,ba=disk(.20,-1);up=np.exp(-((R-(.42+.02*np.sin(A*5+q*6.283)))/.055)**2)*ss(.1,-.5,v)*.75;g=np.exp(-(R/.62)**2)*.34;l=np.clip(g*1.6+ring+up+bk*.9,0,1);a=np.clip(g*.9+ring+up+ba*.75,0,1);l=l*(1-hole*(1-np.clip(ring*.25,0,1)));a=np.maximum(a,hole);l=l*(1-fa)+np.clip(f+.12,0,1)*fa;a=np.maximum(a,fa*np.clip(.55+f,0,1));o.append((l,np.clip(a,0,1)*ss(1.,.9,R)))
    sheet('blackhole',o)
# single pictures -------------------------------------------------------------------------------------------------------
H2=lambda q:q.reshape(1024,2,1024,2).mean((1,3))
def save(name,l,a):
    Image.fromarray((np.stack([np.clip(l,0,1),np.clip(a,0,1)],-1)*255+.5).astype(np.uint8),'LA').save(f'{OUT}/{name}.png',optimize=True);print(name,os.path.getsize(f'{OUT}/{name}.png')//1024,'KB',flush=True)
def black(name,P,rim=9,glow=26,cut=None,n=2048): # black shapes with a white lip and a halo of light, 1024
    m=polys(P,n)
    if cut is not None: m=m*(1-polys(cut,n))
    m=H2(m);l,a=rimmed(m,rim*.62,glow);a=np.where(m>.5,1,np.maximum(a,ss(0,1,m)));u=(np.arange(1024)+.5)/512-1;r=np.hypot(u[None,:],u[:,None]);save(name,gf(l,.6),gf(a,.6)*ss(1.,.95,r))
def hoop(r,w,g=None,j=0.,n=220): a=np.linspace(-np.pi,np.pi,n);k=np.ones(n)+(j*g.uniform(-1,1,n) if g is not None else 0);k[-1]=k[0];return np.vstack([np.stack([np.cos(a)*(r+w*k),np.sin(a)*(r+w*k)],1),np.stack([np.cos(a)*(r-w*k),np.sin(a)*(r-w*k)],1)[::-1]])
@ink
def thornring():
    # the seal of the halo: hoops with thorns that lean one way, like the hands of a cruel clock
    g=np.random.default_rng(761);P=[hoop(.60,.022,g,.5),hoop(.36,.012,g,.4),hoop(.80,.007)]
    for i in range(24): a=i*np.pi/12;P.append(spike((np.cos(a)*.6,np.sin(a)*.6),a+.35,(.34 if i%6==0 else .22 if i%2 else .13),.034 if i%6==0 else .022,.95))
    for i in range(12): a=i*np.pi/6+.13;P.append(spike((np.cos(a)*.6,np.sin(a)*.6),a+np.pi-.4,.2 if i%3 else .3,.026,-.8))
    for i in range(4): a=i*np.pi/2+np.pi/4;P.append(spike((np.cos(a)*.34,np.sin(a)*.34),a+np.pi,.31,.03,0));P.append(spike((np.cos(a)*.8,np.sin(a)*.8),a,.17,.022,0))
    black('thornring',P,8,20)
@ink
def starcrack():
    # the ground split along the lines of a star
    g=np.random.default_rng(771);P=[];K=[-np.pi/2+k*np.pi/4 for k in range(8)]
    for k,a in enumerate(K):
        L=.84 if k%2==0 else .56;p=fork(g,(0,0),(np.cos(a)*L,np.sin(a)*L),5,.05);r=np.linspace(1,0,len(p))**.8*(.052 if k%2==0 else .032)*g.uniform(.6,1.3,len(p));q=np.array([-np.sin(a),np.cos(a)]);P.append(np.vstack([p+q*r[:,None],(p-q*r[:,None])[::-1]]))
        for _ in range(4): j=g.integers(6,26);b=a+g.choice([-1,1])*g.uniform(.5,1.);w=g.uniform(.15,.34);p2=fork(g,p[j],p[j]+np.array([np.cos(b),np.sin(b)])*w,4,.12);r2=np.linspace(1,0,len(p2))*.017;q2=np.array([-np.sin(b),np.cos(b)]);P.append(np.vstack([p2+q2*r2[:,None],(p2-q2*r2[:,None])[::-1]]))
    c=[np.array([np.cos(t),np.sin(t)])*(.15 if i%2 else .07) for i,t in enumerate(np.linspace(-np.pi,np.pi,17)[:-1])];black('starcrack',P+[c],8,34)
@ink
def eyes():
    # a pair of white eyes in the dark
    u,v,r,_=big();a=np.zeros_like(u)
    for s in(-1,1):
        x=(u*s-.36)/.27;y=v+.10*x-.02;up=.17*(1-x*x)*(1-.35*x);lo=.085*(1-x*x)*(1+.25*x);m=(np.abs(x)<1)&(y>-up*.72)&(y<lo);a=np.maximum(a,m*1.)
    m=H2(a);g=gf(m,9)*.9+gf(m,34)*1.1;tail=np.exp(-((np.abs(u)-.62)/.3)**2-((v+.10*(np.abs(u)-.36)/.27+.03)/.012)**2)*.5*(np.abs(u)>.58);save('eyes',np.clip(.5+m,0,1),np.clip(m+g*.62+H2(tail),0,1)*H2(ss(1,.8,r)))
# impact frames: only a shape, white, that the game paints black or white ------------------------------------------------
def shape(name,m): m=np.clip(m,0,1);save(name,np.ones_like(m),m)
def brushed(m,seed,k=.5): n=np.kron(noise(seed,4,28,512),np.ones((4,4),np.float32));return m*(n>.30*k+.0)
@ink
def im_lines():
    # everything rushes to one point: hard wedges of ink from the border, none of them alike
    g=np.random.default_rng(781);P=[]
    for i in range(170):
        a=g.uniform(-np.pi,np.pi);w=g.uniform(.004,.03)*(2.6 if g.random()<.16 else 1);r=g.uniform(.34,.6) if g.random()<.7 else g.uniform(.6,.95);q=np.array([np.cos(a),np.sin(a)]);z=np.array([-q[1],q[0]]);P.append([q*r,q*1.6+z*w*1.6,q*1.6-z*w*1.6])
    shape('im_lines',H2(polys(P,2048)))
@ink
def im_ring():
    # a circle of ink slammed onto the paper: heavy where the brush came down, dry where it left
    g=np.random.default_rng(791);u,v,r,a=big();t=np.linspace(-np.pi,np.pi,361);k=np.interp(a,t,gf(g.uniform(-1,1,361),4,mode='wrap')*3);turn=((a+np.pi*1.25)%(2*np.pi))/(2*np.pi);c=.56+.03*turn+.012*k;w=.135*(1-turn)**.55+.035+.016*k;x=(r-c)/w
    h=gf(g.random(160),.8);h=(h-h.min())/np.ptp(h);hair=np.interp((x*.5+.5)*159,np.arange(160),h);fray=np.interp(a*40,np.linspace(-126,126,900),gf(g.random(900),1.5));e=(np.abs(x)<1)&(hair+.25*fray>ss(.30,.98,turn)*.95);P=[]
    for _ in range(150):
        b=g.uniform(-np.pi,np.pi);d=.70+abs(g.normal(0,.17));s=g.uniform(.003,.017);q=np.array([np.cos(b),np.sin(b)]);z=np.array([-q[1],q[0]]);P.append([q*(d-s),q*d+z*s,q*(d+s*g.uniform(2,9)),q*d-z*s])
    shape('im_ring',H2(np.maximum(e*1.,polys(P,2048))))
@ink
def im_crown():
    # the flash of a blow: a star of uneven spikes
    g=np.random.default_rng(801);n=46;p=[]
    for i in range(n*2): a=i/(2*n)*2*np.pi+g.uniform(-.03,.03);r=(g.uniform(.26,.34) if i%2 else (g.uniform(.85,1.35) if g.random()<.32 else g.uniform(.42,.7)));p.append((np.cos(a)*r,np.sin(a)*r))
    P=[p]
    for _ in range(40): a=g.uniform(-np.pi,np.pi);r=g.uniform(.6,1.1);P.append(spike((np.cos(a)*r,np.sin(a)*r),a,g.uniform(.1,.4),g.uniform(.004,.013),0))
    shape('im_crown',H2(polys(P,2048)))
@ink
def im_slash():
    # one cut right across the picture: a long blade of ink, drier towards its end, and all it throws off flies along it
    g=np.random.default_rng(811);u,v,_,_=big();x=u;bow=.05*(1-x*x);w=.125*np.clip(1-np.abs((x+.12)/1.12)**2.6,0,1)**.9;y=(v+bow)/(w+1e-5);h=gf(g.random(220),.9);h=(h-h.min())/np.ptp(h);hair=np.interp((y*.5+.5)*219,np.arange(220),h);e=(np.abs(y)<1)&(hair>ss(-.15,1.05,x)*.92-.04);thin=(np.abs(v+bow)<.012*np.clip(1-np.abs(x)**6,0,1));P=[]
    for _ in range(130): px=g.uniform(-.95,.9);y0=g.normal(0,.17);P.append(spike((px,y0-.05*(1-px*px)),g.normal(0,.10)+(0 if g.random()<.75 else np.pi),g.uniform(.05,.55),g.uniform(.0015,.011),0))
    for _ in range(34): px=g.uniform(-.7,.8);s=g.choice([-1,1]);P.append(spike((px,s*.09),s*g.uniform(.25,.8),g.uniform(.1,.42),g.uniform(.004,.016),0))
    shape('im_slash',H2(np.maximum(np.maximum(e,thin)*1.,polys(P,2048))))
@ink
def im_crack():
    # the picture itself breaks: panes of glass round the point of the blow
    g=np.random.default_rng(821);P=[];R_=[.1,.24,.44,.72,1.1];n=17;A0=np.sort(np.linspace(-np.pi,np.pi,n,endpoint=False)+g.uniform(-.12,.12,n));pt=np.array([[[np.cos(a+g.uniform(-.09,.09))*r*g.uniform(.86,1.14),np.sin(a+g.uniform(-.09,.09))*r*g.uniform(.86,1.14)] for r in R_] for a in A0])
    def bar(p,q,w0,w1): d=np.array(q)-p;d=d/(np.linalg.norm(d)+1e-6);z=np.array([-d[1],d[0]]);P.append([p+z*w0,q+z*w1,q-z*w1,p-z*w0])
    for i in range(n):
        bar(np.zeros(2),pt[i,0],.012,.009)
        for k in range(4): bar(pt[i,k],pt[i,k+1],.010-.0015*k,.0085-.0015*k)
        for k in range(1,5):
            if g.random()<.72: bar(pt[i,k],pt[(i+1)%n,k-(g.random()<.3)],.004+.001*k,.003)
            if g.random()<.16 and k<4: P.append([pt[i,k],pt[(i+1)%n,k],pt[(i+1)%n,k+1] if g.random()<.5 else pt[i,k+1]])
    shape('im_crack',H2(polys(P,2048)))
@ink
def im_rain():
    # long strokes of a dry brush, all one way: speed, or a sky that comes down
    g=np.random.default_rng(831);P=[]
    for _ in range(330):
        x=g.uniform(-1,1);y=g.uniform(-1.3,1.0);L=g.uniform(.2,1.5);w=g.uniform(.001,.007)*(4.5 if g.random()<.09 else 1);k=np.linspace(0,1,9);r=w*np.sin(np.pi*k**.6)**.7;P.append(np.vstack([np.stack([x-r,y+L*k],1),np.stack([x+r,y+L*k],1)[::-1]]))
    shape('im_rain',H2(polys(P,2048)))
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    for k in (sys.argv[1:] or MINE): MINE[k]()
