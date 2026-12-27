"""Paints the effect films: small fluid simulations and drawn energy, 16 frames (4 x 4) on a 1024 sheet.
Grey tells how hot (the game tints it; its brightness burns the hottest parts to white), alpha tells how thick.
films.py [name ...]  writes <out>/<name>.png
FILM_K=2 paints the same films with drawings of 512 instead of 256 pixels (sheet 2048), finer grain and a crisp edge."""
import sys,os,numpy as np
from scipy.ndimage import map_coordinates as mc,gaussian_filter as _gf,zoom
from PIL import Image
OUT=os.environ.get('FILMS','/tmp/claude-0/s/451803826324/scratchpad/films')
K=int(os.environ.get("FILM_K","1"));N=256*K;F=16
def gf(a,s,**k): return _gf(a,s*K,**k) # every blur is meant for drawings of 256
Y,X=np.mgrid[0:N,0:N].astype(np.float32);U=(X+.5)/N*2-1;V=(Y+.5)/N*2-1 # V grows downwards
R=np.hypot(U,V);A=np.arctan2(V,U)
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def noise(seed,oct=4,base=4,n=N,tile=False):
    g=np.random.default_rng(seed);o=np.zeros((n,n),np.float32);amp=1;tot=0
    for k in range(oct):
        c=base*2**k;a=g.random((c,c),dtype=np.float32);a=np.pad(a,((1,2),(1,2)),mode='wrap')
        q=(np.mgrid[0:n,0:n].astype(np.float32)/n*c)+1;o+=amp*mc(a,q,order=3 if c<64 else 1,mode='wrap');tot+=amp;amp*=.5
    if K>1: # grain that only a large drawing can show; it leaves the shapes where they are
        c=base*2**oct;a=g.random((c,c),dtype=np.float32)-.5;a=np.pad(a,((1,2),(1,2)),mode='wrap');q=(np.mgrid[0:n,0:n].astype(np.float32)/n*c)+1;o+=amp*mc(a,q,order=1,mode='wrap')
    return o/tot
KX=np.fft.fftfreq(N*2)[None,:]*2*np.pi;KY=np.fft.fftfreq(N*2)[:,None]*2*np.pi;K2=KX**2+KY**2;K2[0,0]=1
def project(u,v,div=None):
    # keeps the flow free of divergence except where div asks for it (an explosion), in open air
    p=N//2;a=np.pad(u,p);b=np.pad(v,p);fu,fv=np.fft.fft2(a),np.fft.fft2(b);d=1j*KX*fu+1j*KY*fv
    if div is not None: d-=np.fft.fft2(np.pad(div,p))
    f=-d/K2;fu-=1j*KX*f;fv-=1j*KY*f
    s=slice(p,p+N);return np.fft.ifft2(fu).real[s,s].astype(np.float32),np.fft.ifft2(fv).real[s,s].astype(np.float32)
def adv(q,u,v,dt): return mc(q,[Y-v*dt,X-u*dt],order=1,mode='constant')
def swirl(u,v,eps):
    w=np.gradient(v,axis=1)-np.gradient(u,axis=0);m=np.abs(w);gx=np.gradient(m,axis=1);gy=np.gradient(m,axis=0);l=np.hypot(gx,gy)+1e-5
    return u+eps*gy/l*w,v-eps*gx/l*w
def fluid(step,sub=4,frames=F,eps=.35,buoy=0.,drag=.985,cool=.97,thin=.99,seed=1):
    """step(i, s) with s = dict(u,v,d,h,div): paints into the state before every step"""
    s=dict(u=np.zeros((N,N),np.float32),v=np.zeros((N,N),np.float32),d=np.zeros((N,N),np.float32),h=np.zeros((N,N),np.float32),div=None);out=[]
    for f in range(frames):
        for k in range(sub):
            s['div']=None;step(f+k/sub,s)
            u,v=swirl(s['u'],s['v'],eps);v=v-buoy*s['h'];u,v=project(u,v,s['div'])
            s['u'],s['v']=adv(u,u,v,1)*drag,adv(v,u,v,1)*drag
            s['d'],s['h']=adv(s['d'],u,v,1)*thin,adv(s['h'],u,v,1)*cool
        out.append((s['d'].copy(),s['h'].copy()))
    return out
def edge(k=.9): return 1-ss(k-.12,k,np.maximum(np.abs(U),np.abs(V)))
PAD=14 # empty rim of every picture: small versions of a sheet mix neighbours, and a picture that touches its rim looks cut off
def grown(l,a):
    # the grey goes on past the edge of the shape, or the small versions of the picture would get dark rims
    for q in (2.,7.,24.): w=gf(a,q);g=gf(l*a,q)/(w+1e-6);k=ss(.0,.06,a)*(1-0);l=np.where(w>1e-4,l*k+g*(1-k),l);a=np.maximum(a,ss(1e-4,.02,w)*.07)
    return l
def crisp(l,a):
    # the rims bite: what is soft only because it was drawn small gets its edge back
    d=a-gf(a,1.6);b=np.clip(a+np.where(d>0,1.1*d,.18*d)*ss(.02,.12,a),0,1);e=l-gf(l,1.4);return np.clip(l+np.where(e>0,.75,.6)*e,0,1),np.where(a>=.999,1,b)
def sheet(name,frames,px=1024*K):
    c=px//4;p=PAD*px//1024;b=c-2*p;o=np.zeros((px,px,2),np.float32)
    for i,(l,a) in enumerate(frames):
        l,a=np.clip(np.asarray(l,np.float32),0,1),np.clip(np.asarray(a,np.float32),0,1);k=l.shape[0];q=(np.mgrid[0:c,0:c].astype(np.float32)-p+.5)*k/b-.5
        l,a=crisp(l,a) if K>1 else (l,a);l=mc(_gf(l,.3),q,order=1,mode='nearest');a=mc(_gf(a,.3),q,order=1,mode='constant');y,x=divmod(i,4);o[y*c:y*c+c,x*c:x*c+c,0]=grown(l,a);o[y*c:y*c+c,x*c:x*c+c,1]=a
    o=(np.clip(o,0,1)*255+.5).astype(np.uint8);Image.fromarray(o,'LA').save(f'{OUT}/{name}.png',optimize=True);print(name,os.path.getsize(f'{OUT}/{name}.png')//1024,'KB',flush=True)
def light(d,k=1.4):
    # a little sun from above left, so that smoke is round and not flat
    g=gf(d,1.6);gx=np.gradient(g,axis=1);gy=np.gradient(g,axis=0);return np.clip(.5+(gx*.6+gy)*k*4*K,0,1)
def curl(seed,base,amp):
    # a divergence-free breeze: what makes smoke billow
    q=noise(seed,3,base)-.5;return np.gradient(q,axis=0)*amp*N/base,-np.gradient(q,axis=1)*amp*N/base
def lumps(seed,base,oct=3): q=noise(seed,oct,base);return np.clip((q-q.min())/(q.max()-q.min()),0,1)
def puffs(P,seed,rough=.3,vein=0.,sun=(-.5,-.7,.55)):
    """Round clouds, the way they are drawn by hand: every puff a lit ball with a knobbly rim, the later ones in front.
    P = [(x, y, radius, heat 0..1, holes 0..1), ...] -> light, alpha"""
    n1,n2=lumps(seed,9),lumps(seed+1,18);l=np.zeros((N,N),np.float32);al=np.zeros((N,N),np.float32);sx,sy,sz=np.array(sun)/np.linalg.norm(sun);g=np.random.default_rng(seed)
    for x,y,r,h,ho in P:
        ox,oy=g.integers(0,N,2)
        if r<.012: continue
        k1,k2=np.roll(n1,(oy,ox),(0,1)),np.roll(n2,(ox,oy),(0,1));dx,dy=(U-x)/r,(V-y)/r;q=np.hypot(dx,dy)+rough*(k1-.5)*1.1+rough*(k2-.5)*.7
        m=ss(1.,.86,q);m=m*ss(ho*1.25-.16,ho*1.25+.02,k1*.55+k2*.45) if ho>0 else m
        z=np.sqrt(np.clip(1-np.clip(q,0,1)**2,0,1));lit=np.clip(dx*sx+dy*sy+z*sz,0,1);c=.16+.5*lit+.16*(k2-.5);hot=np.clip(h*1.5-(q*.75+.25*(1-k1))*(1.45-h),0,1)
        c=c*(1-hot)+hot*1.15+ss(.55,1.,q)*h*.28+ss(.8,1.02,q)*vein;l=l*(1-m)+c*m;al=np.maximum(al,m)
    return l,al
J={}
def film(f): J[f.__name__]=f;return f
@film
def boom():
    g=np.random.default_rng(5);B=sorted([(g.uniform(-np.pi,np.pi),g.uniform(.0,.74)**.8,g.uniform(.17,.33),g.uniform(0,.22)) for _ in range(34)],key=lambda b:-b[1]);o=[]
    sp=[(a,g.uniform(.75,1.05),g.uniform(.012,.03)) for a in g.uniform(-np.pi,np.pi,26)]
    for i in range(F):
        q=(i+.5)/F;out=1-(1-min(1,q/.55))**3;P=[]
        for a,d,r,dl in B:
            t=max(0,q-dl*.35);P.append((np.cos(a)*d*(.22+.66*out),np.sin(a)*d*(.22+.66*out)-.08*q*q,r*(.58+.5*out)*(1-.45*ss(.55,1,q))*(1 if t>0 else 0),float(np.clip(1.16-t*(1.25+dl*2.2),0,1)),float(ss(.42+dl*.9,1.1,q))))
        l,a=puffs(P,41,.42,.3*(1-ss(.45,.95,q)));l=np.where(a>.02,.1+.92*l,l);a=a*(1-.3*ss(.35,.9,q));core=np.exp(-(R/(.62*(1-q*2.6)+.01))**2) if q<.36 else 0*R;s=np.zeros((N,N))
        for a0,p,w in sp:
            r0=p*(.35+.62*out);d=np.angle(np.exp(1j*(A-a0)))*R;s=np.maximum(s,ss(1.2,.5,np.hypot(d/(w*(1-q)+.001),(R-r0)/(.2*(1-q)+.001))))
        s=s*(q<.62);o.append((np.clip(np.maximum(l,s)+core,0,1),np.clip(np.maximum(a,s)+core,0,1)*edge(.985)*(1-ss(.85,1,q))))
    sheet('boom',o)
@film
def dust():
    # seen from above: a wall of round dust that runs outwards and thins
    g=np.random.default_rng(7);B=[(a+g.uniform(-.08,.08),g.uniform(.8,1.06),g.uniform(.1,.2)) for a in np.linspace(-np.pi,np.pi,60,endpoint=False)];g.shuffle(B);o=[];w=lumps(9,7)
    st=mc(lumps(10,26),[np.clip(R*.25*N,0,N-1),((A/(2*np.pi)+.5)*N*1.)%(N-1)],order=1)
    for i in range(F):
        q=(i+.6)/F;r0=.16+.66*(1-(1-q)**2.6);P=[(np.cos(a)*r0*p,np.sin(a)*r0*p,r*(.55+.75*q)*(1-.35*ss(.6,1,q)),float(np.clip(.78-q*1.7,0,1)),float(ss(.2,1.12,q))) for a,p,r in B]
        l,a=puffs(P,51,1.05);l=gf(l,1.1);a=gf(a,.9);tr=ss(r0+.05,r0-.06,R)*ss(r0*.15,r0*.95,R)*ss(.42,.72,st)*(1-q)*.85;l=.5+.55*l;o.append((np.where(a>.05,l,.6+.4*tr),np.clip(np.maximum(a,tr),0,1)*edge(.99)*(1-ss(.8,1,q))))
    sheet('dust',o)
@film
def flame():
    # a tongue of fire from the side: it stands on the lower edge, leaps up, tears off. Drawn, not smeared: three clear tones
    n=noise(21,3,6);g=np.random.default_rng(23);o=[];T=[(-.3,.62,.2,.1),(.31,.7,.19,.05),(-.13,1.02,.25,.02),(.12,1.2,.27,0.),(0,.82,.33,.0)]
    E=[(g.uniform(-.42,.42),g.uniform(.7,1.9),g.uniform(.01,.024),g.uniform(0,.45),g.uniform(0,6)) for _ in range(30)]
    for i in range(F):
        q=(i+.4)/F;v=np.full((N,N),-9.,np.float32);t0=q*3.2
        for x0,H,w,dl in T:
            gr=(1-(1-np.clip((q-dl)/.28,0,1))**2.4);h=H*gr*1.42*(1-.12*ss(.5,1,q))+.02;y=(.94-V)/h;yc=np.clip(y,0,1);lift=1.1*ss(.52,1.,q)
            sway=.15*yc*np.sin(yc*5.2-t0*4.2+x0*9)+(mc(n,[((V*.3+t0*.55)%1)*N,((U*.25+x0)%1)*N],order=1,mode='wrap')-.5)*.55*yc
            prof=w*1.18*np.sin(np.pi*np.clip(yc,0,1)**.55*.97+.09).clip(0)**.8*(1-yc)**.38;f=1-np.abs(U-x0*(1-.45*yc)+sway)/np.maximum(prof,.004);f=np.where((y<0)|(y>1),-9,f);f=f-1.7*np.clip(lift-y,0,1.2)*(lift>0);v=np.maximum(v,f)
        e=(mc(n,[((V*.75+t0*.9)%1)*N,((U*.7)%1)*N],order=1,mode='wrap')-.5)*.8;v=v+e*ss(-.5,.6,v);b=ss(.0,.09,v)
        l=.26+.3*ss(.34,.42,v)+.55*ss(.7,.84,v);s=np.zeros((N,N))
        for x0,b0,c,dl,ph in E:
            t=q-dl
            if t>0: s=np.maximum(s,ss(1.2,.7,np.hypot((U-x0*(1+t)-.05*np.sin(t*15+ph))/(c*(1-t)),(V-.7+b0*t*1.35)/(c*2*(1-t))))*(t<.8))
        o.append((np.clip(np.maximum(l*(b>.01),s*.95),0,1),np.clip(np.maximum(b,s),0,1)*edge(.985)*(1-ss(.9,1.,q))))
    sheet('flame',o)
@film
def smoke():
    g=np.random.default_rng(17);B=sorted([(g.uniform(-np.pi,np.pi),g.uniform(0,.62),g.uniform(.2,.34),g.uniform(0,.25)) for _ in range(26)],key=lambda b:-b[1]);o=[]
    for i in range(F):
        q=(i+.5)/F;out=1-(1-q)**2.4;l,a=puffs([(np.cos(a)*d*(.45+.6*out),np.sin(a)*d*(.45+.6*out)-.1*q,r*(.7+.5*out),0.,float(ss(.3+dl,1.3,q))) for a,d,r,dl in B],61,.5);o.append((.42+.68*l,a*edge(.985)*(1-ss(.75,1,q))*.92))
    sheet('smoke',o)
@film
def wisp():
    # smoke as it is drawn: a real little flow, cut into clear tones; it curls, stretches into threads and is eaten away. No round puffs
    g=np.random.default_rng(29);n1=lumps(31,9);n2=lumps(33,17);J=[(k*2.39996+g.uniform(-.35,.35),g.uniform(.7,1.25),g.uniform(.045,.08),g.choice([-1,1])) for k in range(8)];cu=curl(35,5,1.);cv=curl(36,9,1.)
    def step(t,s):
        s['u']+=cu[0]*.10+cv[0]*.10;s['v']+=cu[1]*.10+cv[1]*.10
        if t<3.2:
            for a,p,w,sd in J:
                r=.10+.05*t;x,y=np.cos(a)*r,np.sin(a)*r;dx,dy=U-x,V-y;m=np.exp(-(np.hypot(dx,dy)/(w*1.5))**2);al=a+sd*.55*t;s['u']+=m*np.cos(al)*p*4.6*(1-t/3.6);s['v']+=m*np.sin(al)*p*4.6*(1-t/3.6);s['d']=np.maximum(s['d'],m*(.55+.6*n2))
    o=[]
    for i,(d,h) in enumerate(fluid(step,sub=4,eps=1.5,drag=.955,thin=.9965,cool=.97)):
        q=(i+.5)/F;d=gf(d,.6);m=np.quantile(d[d>.02],.93) if (d>.02).any() else 1;f=d/(m+1e-6);th=.16+.30*ss(.25,1,q)+(n1-.5)*.5*ss(.2,.9,q);a=ss(th,th+.10,f);L=light(np.clip(f,0,1.2),2.2);l=.34+.24*ss(.42,.50,L)+.30*ss(.66,.72,L)+.12*ss(th+.2,th+.05,f);o.append((np.clip(l,0,1),a*edge(.97)*(1-ss(.88,1,q))))
    sheet('wisp',o)
@film
def splash():
    # a crown of water from the side: sheets that rise, tear into drops and fall
    g=np.random.default_rng(12);o=[];n=noise(13,4,9)
    jets=[(g.uniform(-.13,.13),a,g.uniform(.72,1.05),g.uniform(.05,.1)) for a in np.linspace(-1.05,1.05,11)+g.uniform(-.07,.07,11)]
    drops=[(g.uniform(-1.1,1.1),g.uniform(.6,1.25),g.uniform(.012,.034),g.uniform(0,.2)) for _ in range(90)]
    for i in range(F):
        t=(i+.7)/F;d=np.zeros((N,N),np.float32);h=np.zeros_like(d)
        for x0,a,p,w in jets:
            for k in np.linspace(0,1,34):
                tt=t*(.35+.65*k)*1.18;x=x0+np.sin(a)*p*1.15*tt;y=.82-(np.cos(a)*p*3.1*tt-3.3*tt*tt)
                if y>.9: continue
                w2=w*(1.15-.75*k)*(1-.55*t)*(1+.2*np.sin(k*13+x0*50));q=np.exp(-(((U-x)/w2)**2+((V-y)/w2)**2)*1.5);d=np.maximum(d,q);h=np.maximum(h,q*ss(.4,1,k))
        for a,p,w,dl in drops:
            tt=max(0,t*1.18-dl);x=np.sin(a)*p*1.2*tt;y=.8-(np.cos(a)*p*3.5*tt-3.3*tt*tt)
            if tt>0 and y<.88: q=np.exp(-(((U-x)/w)**2+((V-y)/(w*1.35))**2));d=np.maximum(d,q);h=np.maximum(h,q)
        d2=mc(d,[Y+(n-.5)*16*K,X+(np.roll(n,40*K,0)-.5)*16*K],order=1,mode='nearest');a=ss(.2,.42,d2);rim=a*(1-ss(.42,.75,d2))
        foam=np.exp(-((U/(.35+.45*t))**2+((V-.82)/.09)**2))*(.5+n);a=np.maximum(a,ss(.3,.6,foam)*.9*(1-t*.6));o.append((np.clip(.48+.62*rim+.3*h+.2*ss(.5,1,foam),0,1),a*edge(.97)*(1-ss(.72,1,t))))
    sheet('splash',o)
def fork(g,p,q,depth=6,rough=.24):
    pts=np.array([p,q],float)
    for k in range(depth):
        m=(pts[:-1]+pts[1:])/2;d=pts[1:]-pts[:-1];m+=np.stack([-d[:,1],d[:,0]],1)*g.normal(0,rough,(len(m),1));o=np.empty((len(pts)+len(m),2));o[0::2]=pts;o[1::2]=m;pts=o
    return pts
def draw(paths,n=N*2):
    from PIL import ImageDraw
    im=Image.new('F',(n,n));acc=np.zeros((n,n),np.float32)
    for pts,w,b in paths:
        im=Image.new('L',(n,n));ImageDraw.Draw(im).line([tuple((p+1)/2*n) for p in pts],fill=255,width=max(1,int(w*K)),joint='curve');acc=np.maximum(acc,np.asarray(im,np.float32)/255*b)
    return acc
def half(a): return a.reshape(N,2,N,2).mean((1,3))
@film
def arcs():
    # a ball of lightning that lashes out, a new shape every other frame
    o=[]
    for i in range(F):
        g=np.random.default_rng(100+i//2);q=i/(F-1);reach=.4+.5*ss(0,.25,q)-.12*ss(.6,1,q);P=[]
        for k in range(int(8-4*q)):
            a=g.uniform(-np.pi,np.pi);e=np.array([np.cos(a),np.sin(a)])*reach*g.uniform(.65,1.05);p=fork(g,(0,0),e);P.append((p,4.5*(1-q*.5),1))
            for _ in range(3):
                j=g.integers(12,50);b=a+g.uniform(-1.1,1.1);P.append((fork(g,p[j],p[j]+np.array([np.cos(b),np.sin(b)])*reach*g.uniform(.2,.42),5),2.2,.8))
        l=draw(P);gl=half(gf(l,3.2))*2.6+half(gf(l,11))*2.4;c=half(gf(l,.8));core=np.exp(-(R/(.16*(1-q*.6)))**2)*(1-q)
        o.append((np.clip(.5+c*1.2+core,0,1),np.clip(c*1.5+gl*.75+core*1.1+np.exp(-(R/.42)**2)*.35*(1-q),0,1)*edge(.98)*(1-ss(.72,1,q)*.8)*(1 if i%2==0 else .72)))
    sheet('arcs',o)
def arc(name,wide,sweep,seed,open_):
    # a crescent that is swept round, leaves torn streaks and dissolves from its tail. Its circle is the picture's
    lk=lumps(seed+5,7,4);st=noise(seed+1,3,3);a=np.arctan2(V,U)+np.pi/2;a=np.angle(np.exp(1j*a));o=[]
    lane=mc(noise(seed+2,4,22),[np.clip((R*N*.9)%N,0,N-1),np.clip((a+np.pi)/(2*np.pi)*N*.16,0,N-1)],order=1,mode='wrap')
    for i in range(F):
        q=(i+.6)/F;head=-sweep+2*sweep*(1-(1-min(1,q/open_))**2.4);tail=-sweep+2.05*sweep*ss(.3,1.05,q)
        k=(a-tail)/max(.15,head-tail);inside=ss(-.02,.04,k)*ss(1.02,.97,k);w=.03+wide*np.sin(np.clip((a+sweep+.05)/(2*sweep+.1),0,1)*np.pi).clip(0)**.8*(1-.35*q);w=.012+(w-.012)*np.clip(k/.55,0,1)**.75
        mid=.93-w*.12;outer=ss(mid+w*.12,mid+w*.04,R);inner=ss(mid-w*1.0,mid-w*.08,R+(lane-.5)*w*1.5);v=np.clip((mid+w*.1-R)/w,0,3);j=mc(lk,[np.clip(v*.16*N,0,N-1),(((a+v*(.9+.8*q))/(2*np.pi)*2.0-q*.35)%1)*(N-1)],order=1);j2=mc(lk,[np.clip(v*.3*N+70*K,0,N-1),(((a+v*1.6)/(2*np.pi)*4-q*.6)%1)*(N-1)],order=1);lick=ss(.0,.22,.1+1.35*j+.55*j2-.55-v*.82);core_=ss(.55,.2,v)
        body=inside*outer*np.maximum(lick,core_*.9);eat=ss(.5*q+.0,.5*q+.18,lane*.75+st*.35+k*.3-.16*ss(mid,mid-w,R));hot=ss(.6,.08,v-.45*(j-.5))*inside*outer
        tip=np.exp(-(((a-head)/.11)**2+((R-mid+w*.1)/.06)**2))*(1-ss(open_*.8,open_*1.4,q));al=np.clip(body*eat*(1-ss(.74,1,q))+tip+gf(body*eat,5)*.4*(1-q),0,1)
        o.append((np.clip(.26+.8*hot+.22*lane*body+tip,0,1),al*edge(.998)))
    sheet(name,o)
@film
def slash(): arc('slash',.47,1.66,51,.34)
@film
def crescent(): arc('crescent',.62,1.72,57,.12)
@film
def cut():
    # a straight stroke: a needle of light that opens, bursts along its length and falls apart
    n=noise(61,4,5);g=np.random.default_rng(6);o=[];sp=[(g.uniform(-.7,.7),g.choice([-1,1]),g.uniform(.1,.34),g.uniform(.006,.016),g.uniform(-.5,.9)) for _ in range(46)]
    for i in range(F):
        q=(i+.4)/F;L=.98*(1-(1-min(1,q/.2))**3);w=(.012+.085*np.sin(min(1,q/.5)*np.pi)**1.2*(1-q*.4))*np.clip(1-(U/max(L,.05))**2,0,1)**1.1
        thr=.75*ss(.3,1,q);c=ss(w+.004,w*.35,np.abs(V))*(np.abs(U)<L);frag=ss(thr-.08,thr+.1,n);c=c*frag
        s=np.zeros_like(c)
        for x,d,l,ww,sk in sp:
            t=ss(.08,.9,q)*l*1.5;x2=x+sk*t*.7;s=np.maximum(s,np.exp(-(((U-x2-(V)*sk*.4)/ww)**2+((V-d*t)/(l*.32*(1-q*.6)))**2))*(1-ss(.5,1,q))*(np.abs(x)<L))
        gl=np.exp(-(V/(.05+w*1.8))**2)*np.clip(1-(U/max(L,.05))**2,0,1)*(1-ss(.25,.9,q))
        o.append((np.clip(.4+c*.9+s*.35,0,1),np.clip(c+s*.8+gl*.5,0,1)*edge(.995)*(1-ss(.8,1,q))))
    sheet('cut',o)
@film
def vortex():
    # energy that turns: it loops, frame 16 meets frame 1
    n=noise(71,4,4);m=noise(72,3,6);o=[]
    for i in range(F):
        p=i/F*2*np.pi;tw=A*1+R*5.2;al=np.zeros((N,N));
        arm=np.zeros((N,N))
        for k,(c,s,sh) in enumerate(((3,1,0),(5,1,1.1),(2,2,2.3))):
            q=np.cos(c*A+R*(9-k)*1.35-s*p*c/ c*1.0*(1 if k<2 else 1)*c+sh);arm+=ss(.25,1,q)*(.62,.3,.42)[k]
        w=mc(n,[((R*1.1-i/F)%1)*N,((A/(2*np.pi)+R*.75)%1)*N],order=1,mode='wrap');b=arm*(.45+w)*ss(1.,.55,R);core=np.exp(-(R/.2)**2)
        o.append((np.clip(.28+.75*ss(.35,1.1,b)+core,0,1),np.clip(ss(.18,.62,b)+core*1.2+np.exp(-(R/.5)**2)*.35,0,1)*edge(.98)*ss(1,.82,R)))
    sheet('vortex',o)
@film
def implode():
    # first it swallows (0-6), then black silence (7), then it gives everything back (8-15)
    n=noise(81,5,5);o=[];g=np.random.default_rng(8);sp=[(a,g.uniform(.5,1),g.uniform(.02,.05)) for a in g.uniform(-np.pi,np.pi,40)]
    def rays(r0,ln,k):
        s=np.zeros((N,N))
        for a,p,w in sp: s=np.maximum(s,np.exp(-(np.angle(np.exp(1j*(A-a)))/w)**2-((R-r0*p)/ln)**2)*k)
        return s
    for i in range(F):
        if i<8:
            q=i/7;r=1-ss(0,1,q)*.86;tw=A+3.2*q*(1-R);w=mc(n,[(R*1.6+q*1.2)%1*N,((tw/(2*np.pi))*2%1)*N],order=1,mode='wrap')
            band=np.exp(-((R-r*.8)/(.16*r+.03))**2)*(.4+1.1*w);hole=ss(r*.62,r*.45,R)*ss(0,.3,q);l=np.clip(band*1.2,0,1)*(1-hole);a=np.clip(ss(.18,.6,band)+hole*.98+rays(r,.16*(1-q)+.03,.8*(1-q*.5)),0,1)
        else:
            q=(i-7)/8;r=ss(0,.75,q)*.86+.05;w=mc(n,[(R*1.3-q*.8)%1*N,((A/(2*np.pi))*3%1)*N],order=1,mode='wrap')
            band=np.exp(-((R-r)/(.1+.05*q))**2)*(.35+1.1*w);core=np.exp(-(R/(.3*(1-q)+.02))**2)*(1-q);l=np.clip(.2+band+core*1.3,0,1);a=np.clip(ss(.16+.3*q,.6+.3*q,band)+core*1.4+rays(r*.9,.22,1-q),0,1)*(1-ss(.65,1,q))
        o.append((l,a*edge(.98)))
    sheet('implode',o)
@film
def star():
    # the impact frame of a drawn film: ink, white, ink, then splinters
    g=np.random.default_rng(91);o=[]
    def spikes(seed,k,lo,hi,wi):
        g=np.random.default_rng(seed);s=np.zeros((N,N))
        for a in np.linspace(-np.pi,np.pi,k,endpoint=False)+g.uniform(-.12,.12,k):
            L=g.uniform(lo,hi);d=np.angle(np.exp(1j*(A-a)))*R;s=np.maximum(s,ss(.012,-.012,np.abs(d)-wi*np.clip(1-R/L,0,1)*(.35+R)))
        return s
    for i in range(F):
        q=i/(F-1)
        if i<5: s=spikes(200+i,20,.45+.1*i,.8+.05*i,.2-.022*i);inn=spikes(200+i,20,(.45+.1*i)*.7,(.8+.05*i)*.72,.13-.016*i);l=.35+.65*inn;a=np.maximum(s,np.exp(-(R/.35)**2))
        else:
            r=.3+.62*(1-(1-(i-4)/11)**2.2);s=np.zeros((N,N));g2=np.random.default_rng(77)
            for a0,p,w in zip(g2.uniform(-np.pi,np.pi,34),g2.uniform(.62,1.05,34),g2.uniform(.008,.03,34)):
                d=np.angle(np.exp(1j*(A-a0)))*R;s=np.maximum(s,ss(1.1,.5,np.hypot(d/(w*(1-q*.75)),(R-r*p)/(.17*(1-q*.6)))))
            l=.6+.4*s;a=s*(1-ss(.7,1,q))
        o.append((l,np.clip(a,0,1)*edge(.99)))
    sheet('star',o)
@film
def crystal():
    # ice that shoots out of a point in facets, stands, and splits: every needle has three faces, a white ridge and a lit tip
    g=np.random.default_rng(14);o=[];n=noise(15,3,12);C=[]
    for ring_,(k,lo,hi,wl,wh) in enumerate(((15,.72,.99,.03,.055),(11,.5,.8,.06,.1),(8,.3,.52,.09,.13))):
        C+=[(a+g.uniform(-.17,.17),g.uniform(lo,hi),g.uniform(wl,wh),g.uniform(0,.1)+ring_*.03,g.uniform(-.35,.35),g.uniform(.62,.82)) for a in np.linspace(-np.pi,np.pi,k,endpoint=False)+ring_*.3]
    M=2;UU,VV=[zoom(q,M,order=1) for q in (U,V)];nn=zoom(n,M,order=1)
    for i in range(F):
        q=i/(F-1);l=np.zeros_like(UU);a=np.zeros_like(UU)
        for a0,L,w,dl,ridge,sh in C:
            L2=L*(1-(1-np.clip((q-dl)/.2,0,1))**3)
            if L2<=.02: continue
            x=UU*np.cos(a0)+VV*np.sin(a0)-ss(.62,1,q)*.14;y=-UU*np.sin(a0)+VV*np.cos(a0);t=np.clip(x/L2,0,1);hw=w*np.minimum(.35+t/sh*.65,1)*np.minimum((1-t)/(1-sh),1);e=np.abs(y)-hw
            inside=ss(.004,-.004,e)*(x>0)*(x<L2);r_=y/np.maximum(hw,1e-3)-ridge;light_=np.where(r_>.32,.2,np.where(r_>-.25,.62,.4))*(1-.25*np.abs(np.sin(a0*3)))
            shade=light_*(.62+.55*t)+.75*np.exp(-(r_/.07)**2)*ss(.02,.2,t)+.8*ss(-.012,-.003,e)*.75+.55*ss(.82,1,t);l=np.where(inside>.5,shade,l);a=np.maximum(a,inside*.94)
        h=lambda k:k.reshape(N,M,N,M).mean((1,3));l,a=h(l),h(a);cr=ss(.6,1,q);a=a*ss(cr*1.05-.12,cr*1.05+.02,n);gl=gf(a,9)*.75+gf(a,3)*.35;core=np.exp(-(R/(.3-.12*q))**2)*(1-.75*q)
        al=np.maximum(a,gl*(1-ss(.6,1,q)));o.append((np.clip(np.where(a>.3,.13+.95*l,.6)+core,0,1),np.clip(al+core*.9,0,1)*edge(.99)))
    sheet('crystal',o)
@film
def aura():
    # flames round a body, seen from the front; loops
    n=noise(111,5,4);o=[]
    for i in range(F):
        q=i/F;w=mc(n,[((V*.5+q)%1)*N,((U*.5+.1*np.sin(V*5+q*2*np.pi))%1)*N],order=1,mode='wrap');w2=mc(n,[((V*.9+2*q)%1)*N,((U*.9+.35)%1)*N],order=1,mode='wrap')
        prof=1-np.clip(np.abs(U)/(.62-.36*ss(.3,-1,V)),0,1.4);f=prof*1.05+(w*.7+w2*.5-.72)*1.35-.1+.35*ss(.2,.95,V)*prof;f*=ss(-.98,-.55,V)*.6+.4
        hollow=1-.62*np.exp(-((U/.26)**2+((V-.25)/.5)**2));a=ss(.12,.42,f)*hollow;o.append((np.clip(.3+.9*ss(.3,.95,f),0,1),a*ss(1.,.9,V)*edge(.99)))
    sheet('aura',o)
@film
def pillar():
    # a column of power from the side; loops. It stands on the lower edge and fills the whole height
    n=noise(121,4,5);m=noise(122,3,9);o=[]
    for i in range(F):
        q=i/F;y=(1-V)/2;w1=mc(n,[((V*.5+q)%1)*N,((U*.8+.5)%1)*N],order=1,mode='wrap');w2=mc(m,[((V*.35+q*2)%1)*N,((U*1.4)%1)*N],order=1,mode='wrap')
        wd=.3+.3*np.exp(-y*7)+.03*np.sin(V*9+q*2*np.pi);f=1-np.abs(U+(w1-.5)*.16)/wd;v=f+(w1*.8+w2*.7-.75)*1.15;b=ss(.02,.2,v);l=.3+.32*ss(.3,.42,v)+.5*ss(.68,.85,v)
        s=np.zeros((N,N))
        for k,(c,ph) in enumerate(((1,0),(1,np.pi),(2,1.))):
            xx=.5*(1+.25*np.exp(-y*5))*np.sin(V*(4.2+k)+q*2*np.pi*c+ph);front=np.cos(V*(4.2+k)+q*2*np.pi*c+ph);s=np.maximum(s,np.exp(-((U-xx)/(.022+.018*front))**2)*(.55+.45*front)*(.55+.9*w2))
        fade=ss(-1.,-.72,V);o.append((np.clip(np.maximum(l*(b>.02),s*1.1),0,1),np.clip(np.maximum(b,ss(.25,.8,s))+np.exp(-(U/.42)**2)*.22,0,1)*fade*ss(1.,.9,np.abs(U))))
    sheet('pillar',o)
@film
def strike():
    # one stroke of lightning from the side, top to bottom, with branches; a fresh path every other frame
    o=[]
    for i in range(F):
        g=np.random.default_rng(300+i//2);q=i/(F-1);P=[];main=fork(g,(g.uniform(-.12,.12),-1.),(0,.93),7,.13);k=1-ss(.45,1,q)*.7;P.append((main,9*k,1))
        for _ in range(int(9*(1-q*.6))):
            j=g.integers(8,110);e=main[j]+np.array([g.choice([-1,1])*g.uniform(.2,.75),g.uniform(.1,.5)]);b=fork(g,main[j],e,5,.2);P.append((b,3.4*k,.85))
            if g.random()<.6: P.append((fork(g,b[16],b[16]+np.array([g.uniform(-.3,.3),g.uniform(.08,.3)]),4,.2),2,.7))
        l=draw(P);c=half(gf(l,.8));gl=half(gf(l,3.5))*2.6+half(gf(l,14))*2.8;f=np.exp(-((U/(.5*(1-q*.4)))**2+((V-.93)/.12)**2))*(1-q*.7)
        o.append((np.clip(.42+c*1.2+f*.8,0,1),np.clip(c*1.6+gl*.7+f,0,1)*edge(.99)*(1-ss(.6,1,q)*.85)*(1 if i%2==0 else .66)))
    sheet('strike',o)
@film
def tornado():
    n=noise(131,4,2);m=noise(132,3,3);o=[]
    for i in range(F):
        q=i/F;y=(1-V)/2;sway=.09*np.sin(V*3.4+q*2*np.pi)*(1.1-y);w=.1+.72*y**1.35;x=(U-sway)/w;th=np.arcsin(np.clip(x,-1,1));a=np.zeros((N,N));l=np.zeros((N,N))
        for side,k in ((-1,.55),(1,1)):
            an=(th if side>0 else np.pi-th)/(2*np.pi);t=mc(n,[((y*3+an*2)%1)*N,((an-q)%1)*N],order=1,mode='wrap');t2=mc(m,[((y*5+an*3)%1)*N,((an-q)%1)*N],order=1,mode='wrap')
            v=ss(.5,.6,t*.65+t2*.4)*(np.abs(x)<1)*ss(1.,.93,np.abs(x));b=v*(.72 if side>0 else .4);a=np.maximum(a,b);l=np.where(v*k>.25,.24+.7*k*ss(.55,.72,t*.65+t2*.4)+.3*np.abs(x)**3,l)
        d=np.exp(-((U/.42)**2+((V-.9)/.09)**2))*(.4+n);a=np.maximum(a,ss(.3,.7,d)*.8);o.append((np.clip(np.maximum(l,.4),0,1),a*edge(.985)*ss(-1,-.8,V)))
    sheet('tornado',o)
@film
def claw():
    # three torn cuts at once, wide in the middle, that bleed light and fall apart
    n=noise(141,4,7);o=[];rc=lambda x:.12-.2*x*x
    for i in range(F):
        q=(i+.5)/F;l=np.zeros((N,N));a=np.zeros((N,N));u=V;v=U
        for k,(off,ln,dl) in enumerate(((-.36,.86,.0),(0.,1.,.05),(.36,.84,.1))):
            t=np.clip((q-dl)/.24,0,1);h=-ln+2*ln*(1-(1-t)**3);w=.105*np.clip(1-(u/ln)**2,0,1)**.8*(1-ss(.35,1.,q)*.85);d=np.abs(v-off-rc(u)+.03*(n-.5));c=ss(w,w*.55,d)*(u<h)*(u>-ln);c=c*ss(ss(.4,1,q)*1.1-.14,ss(.4,1,q)*1.1+.04,n)
            g=np.exp(-(d/(w*1.7+.01))**2)*(u<h)*(u>-ln)*.4*(1-q);tip=np.exp(-(((u-h)/.09)**2+(d/.05)**2))*(t<1);l=np.maximum(l,c*(.45+.6*ss(w*.6,w*.1,d))+tip);a=np.maximum(a,np.clip(c+g+tip,0,1))
        o.append((np.clip(np.maximum(l,.35),0,1),a*edge(.985)*(1-ss(.8,1,q))))
    sheet('claw',o)
@film
def eclipse():
    # a black sun with a living crown; loops. The disc itself is black and solid
    n=noise(151,4,5);m=noise(152,3,8);o=[];r0=.42
    for i in range(F):
        q=i/F;an=A/(2*np.pi);w=mc(n,[((R*.9-q)%1)*N,((an*3)%1)*N],order=1,mode='wrap');w2=mc(m,[((R*1.3-2*q)%1)*N,((an*2+.3)%1)*N],order=1,mode='wrap')
        rays=(.5+.5*np.cos(A*8+np.sin(q*2*np.pi)*.35))**6*.55+(.5+.5*np.cos(A*13-np.cos(q*2*np.pi)*.4+1))**5*.4;k=np.clip((R-r0)/(.56),0,1);c=(1-k)**2.1*(.35+.9*w+.5*w2)+rays*(1-k)**1.4*.75
        rim=np.exp(-((R-r0)/.022)**2)*1.3+np.exp(-((R-r0)/.07)**2)*.5;dia=np.exp(-(((U-.3)**2+(V+.3)**2)/.012))*(.85+.15*np.cos(q*2*np.pi));disc=ss(r0,r0-.02,R);glow=c*(R>r0-.03)+rim+dia
        l=np.clip(.18+.72*ss(.15,1.,glow)+dia,0,1)*(1-disc*(1-np.clip(rim*.8+dia,0,1)));o.append((l,np.clip(np.maximum(ss(.12,.75,glow),disc),0,1)*ss(1.,.86,R)))
    sheet('eclipse',o)
@film
def petals():
    # a whirl of petals that is thrown open
    g=np.random.default_rng(161);B=[(g.uniform(-np.pi,np.pi),g.uniform(.25,1.),g.uniform(.05,.1),g.uniform(-9,9),g.uniform(0,6),g.uniform(1.5,3.4)) for _ in range(64)];o=[]
    for i in range(F):
        q=(i+.6)/F;l=np.zeros((N,N));a=np.zeros((N,N));out=1-(1-q)**2.3
        for a0,d,r,sp,ph,tw in B:
            an=a0+tw*out;x,y=np.cos(an)*d*out*.95,np.sin(an)*d*out*.95+.1*q*q;r2=r*(1-.35*ss(.6,1,q));t=ph+sp*q;f=.35+.65*abs(np.cos(ph*2+sp*q*.8));dx,dy=(U-x),(V-y);p=(dx*np.cos(t)+dy*np.sin(t))/r2;s=(-dx*np.sin(t)+dy*np.cos(t))/(r2*.62*f)
            m=ss(1.08,.92,np.hypot(p,s*(1+.45*p)))*(1-ss(.72,.85,p+.35*np.abs(s)*-1)*.0);m=m*(1-ss(.1,-.05,np.hypot((p-1)/.35,s/.4)-.75)*.9);c=.5+.32*(1-np.abs(s))+.2*p;l=l*(1-m)+c*m;a=np.maximum(a,m)
        core=np.exp(-(R/(.5*(1-q)+.02))**2)*(1-q);o.append((np.clip(l+core,0,1),np.clip(a+core,0,1)*edge(.99)*(1-ss(.75,1,q))))
    sheet('petals',o)
@film
def fissure():
    # the ground breaks: seen from above, cracks that run outwards, glow, then cool
    g=np.random.default_rng(171);P=[];o=[]
    for a in np.linspace(-np.pi,np.pi,11,endpoint=False)+g.uniform(-.2,.2,11):
        L=g.uniform(.62,.96);p=fork(g,(np.cos(a)*.03,np.sin(a)*.03),(np.cos(a)*L,np.sin(a)*L),5,.12);P.append(p)
        for _ in range(3): j=g.integers(6,26);b=a+g.choice([-1,1])*g.uniform(.5,1.1);P.append(fork(g,p[j],p[j]+np.array([np.cos(b),np.sin(b)])*g.uniform(.15,.34),4,.14))
    w=np.zeros((N*2,N*2),np.float32)
    from PIL import ImageDraw
    for p in P:
        im=Image.new('L',(N*2,N*2));dr=ImageDraw.Draw(im);k=len(p)
        for j in range(k-1):
            r=np.hypot(*p[j]);dr.line([tuple((p[j]+1)*N),tuple((p[j+1]+1)*N)],fill=255,width=max(1,int((15*(1-r)**1.1+1)*K)))
        w=np.maximum(w,np.asarray(im,np.float32)/255)
    c=half(gf(w,.9));near=half(gf(w,5));far=half(gf(w,16));n=noise(172,4,8)
    for i in range(F):
        q=(i+.7)/F;r=1.05*(1-(1-min(1,q/.28))**2.5);m=ss(r,r-.12,R);heat=(1-ss(.25,.9,q));b=c*m;gl=(near*1.6+far*1.3)*m*heat*(.75+.5*n)
        core=np.exp(-(R/(.35*(1-q)+.02))**2)*(1-ss(0,.5,q));o.append((np.clip(b*(.18+.95*heat)+gl*.5*(1-b)+core,0,1),np.clip(b*(1-.15*q)+gl*.75+core,0,1)*edge(.99)*(1-ss(.72,1,q))))
    sheet('fissure',o)
# single pictures, 1024 -------------------------------------------------------------------------------------------------
def big(): 
    n=1024;y,x=np.mgrid[0:n*2,0:n*2].astype(np.float32);u=(x+.5)/n-1;v=(y+.5)/n-1;return u,v,np.hypot(u,v),np.arctan2(v,u)
def pen(fn):
    # draws with straight strokes on a 2048 sheet; fn(line, circle, poly)
    from PIL import ImageDraw
    n=2048;im=Image.new('L',(n,n));d=ImageDraw.Draw(im);t=lambda p:((p[0]+1)*n/2,(p[1]+1)*n/2)
    line=lambda a,b,w=6:d.line([t(a),t(b)],fill=255,width=w)
    def circle(r,w=6,c=(0,0),fill=None): d.ellipse([*t((c[0]-r,c[1]-r)),*t((c[0]+r,c[1]+r))],outline=255,width=w,fill=fill)
    poly=lambda p,fill=255,w=6:d.polygon([t(q) for q in p],fill=fill,outline=255,width=w)
    fn(line,circle,poly);return np.asarray(im,np.float32)/255
def still(name,l,glow=1.):
    a=gf(l,1.2);g=gf(l,7)*1.5+gf(l,26)*1.6;n=len(l)//2;h=lambda q:q.reshape(n,2,n,2).mean((1,3));al=np.clip(h(a)*1.2+h(g)*.62*glow,0,1);lu=np.clip(.45+h(a)*.9,0,1)
    Image.fromarray((np.stack([lu,al],-1)*255+.5).astype(np.uint8),'LA').save(f'{OUT}/{name}.png',optimize=True);print(name,os.path.getsize(f'{OUT}/{name}.png')//1024,'KB',flush=True)
P2=lambda r,a:(r*np.cos(a),r*np.sin(a))
def rune(line,g,c,s,a,w=5):
    # a sign of its own: a few strokes on a 3 x 4 lattice
    pts=[(x,y) for x in (-1,0,1) for y in (-1.4,-.5,.5,1.4)];ca,sa=np.cos(a),np.sin(a);k=[pts[j] for j in g.permutation(12)[:5]]
    q=[(c[0]+s*(x*ca-y*sa),c[1]+s*(x*sa+y*ca)) for x,y in k]
    for i in range(4):
        if i!=2: line(q[i],q[i+1],w)
    line(q[0],q[4],w)
@film
def sigil():
    g=np.random.default_rng(181)
    def f(line,circle,poly):
        for r,w in ((.95,12),(.9,4),(.74,6),(.7,3),(.4,8),(.36,3)): circle(r,w)
        for k in range(24): rune(line,g,P2(.82,k*np.pi/12),.026,k*np.pi/12+np.pi/2,5)
        for t in (0,np.pi/6,np.pi/3):
            q=[P2(.7,t+j*np.pi/2) for j in range(4)]
            for j in range(4): line(q[j],q[(j+1)%4],6)
        for k in range(12):
            a=k*np.pi/6;line(P2(.4,a),P2(.7,a),3);circle(.022,4,P2(.55,a+np.pi/12))
        q=[P2(.36,-np.pi/2+j*2*np.pi/7) for j in range(7)]
        for j in range(7): line(q[j],q[(j+3)%7],6)
        circle(.12,6);circle(.05,4,fill=255)
        for k in range(8): a=k*np.pi/4;poly([P2(.95,a-.035),P2(1.0,a),P2(.95,a+.035)])
    still('sigil',pen(f))
@film
def clock():
    g=np.random.default_rng(191);num=['I','II','III','IV','V','VI','VII','VIII','IX','X','XI','XII']
    def f(line,circle,poly):
        for r,w in ((.94,14),(.88,4),(.64,8),(.6,3),(.3,5)): circle(r,w)
        for k in range(60): a=k*np.pi/30;line(P2(.88,a),P2(.845 if k%5 else .8,a),3 if k%5 else 10)
        for k,t in enumerate(num):
            a=(k+1)*np.pi/6-np.pi/2;x0,wid=0,{'I':.03,'V':.065,'X':.065}
            tot=sum(wid[c] for c in t);x=-tot/2;ca,sa=np.cos(a+np.pi/2),np.sin(a+np.pi/2);cx,cy=P2(.72,a);q=lambda u,v:(cx+u*ca-v*sa,cy+u*sa+v*ca)
            for c in t:
                w=wid[c];m=x+w/2;h=.05
                if c=='I': line(q(m,-h),q(m,h),9)
                elif c=='V': line(q(m-w*.36,-h),q(m,h),9);line(q(m+w*.36,-h),q(m,h),5)
                else: line(q(m-w*.36,-h),q(m+w*.36,h),9);line(q(m+w*.36,-h),q(m-w*.36,h),5)
                x+=w
        # wheels behind the face
        for (cx,cy),r,z in (((.0,.0),.44,24),((.36,.2),.13,12),((-.3,.28),.17,14),((-.12,-.42),.12,11)):
            circle(r,4,(cx,cy));circle(r*.72,3,(cx,cy))
            for k in range(z):
                a=k*2*np.pi/z;p=lambda rr,aa:(cx+rr*np.cos(aa),cy+rr*np.sin(aa));e=np.pi/z*.55;line(p(r,a-e),p(r*1.1,a-e*.6),3);line(p(r*1.1,a-e*.6),p(r*1.1,a+e*.6),3);line(p(r*1.1,a+e*.6),p(r,a+e),3)
            for k in range(6): a=k*np.pi/3;line((cx+r*.15*np.cos(a),cy+r*.15*np.sin(a)),(cx+r*.72*np.cos(a),cy+r*.72*np.sin(a)),3)
    still('clock',pen(f),.8)
@film
def crownseal():
    # the seal of the eclipse: crescents, a sun of blades, signs between them
    g=np.random.default_rng(201)
    def f(line,circle,poly):
        for r,w in ((.97,5),(.93,14),(.66,5),(.62,10),(.34,12),(.3,3)): circle(r,w)
        for k in range(16):
            a=k*np.pi/8;L=.6 if k%2 else .9;poly([P2(.36,a-.09),P2(L,a),P2(.36,a+.09)],None,6);line(P2(.36,a),P2(L,a),3)
        for k in range(16): rune(line,g,P2(.79,k*np.pi/8+np.pi/16),.036,k*np.pi/8+np.pi/16+np.pi/2,6)
        for k in range(4):
            a=k*np.pi/2+np.pi/4;c=P2(.5,a);circle(.085,6,c);circle(.07,3,(c[0]+.022*np.cos(a),c[1]+.022*np.sin(a)))
        for k in range(4): a=k*np.pi/2;c=P2(.93,a);circle(.06,8,c,0);circle(.03,4,c,255)
    still('crownseal',pen(f))
@film
def shock():
    # a clean ring of pressure: sharp outside, soft inside, with hairlines running out through it
    u,v,r,a=big();g=np.random.default_rng(211);w=.86+.012*np.sin(a*7)+.008*np.sin(a*17+1);ring=ss(w+.012,w-.004,r)*np.exp(-np.clip(w-r,0,2)*9);thin=np.exp(-((r-.95)/.006)**2)*.6;s=np.zeros_like(r)
    for _ in range(90):
        a0,L,wi,c=g.uniform(-np.pi,np.pi),g.uniform(.05,.24),g.uniform(.0016,.005),g.uniform(.6,.92);m=np.abs(np.angle(np.exp(1j*(a-a0))))
        s=np.maximum(s,np.exp(-(m*r/wi)**2-((r-c)/L)**2*2)*.8)
    al=np.clip(ring+thin+s*ss(1.,.93,r),0,1);l=np.clip(.35+.75*ss(.3,1,ring)+s*.5,0,1);h=lambda q:q.reshape(1024,2,1024,2).mean((1,3));Image.fromarray((np.stack([h(l),h(al)],-1)*255+.5).astype(np.uint8),'LA').save(f'{OUT}/shock.png',optimize=True);print('shock',flush=True)
def nebula(name,seed,cols,stars=700):
    # skies for the wishing gate
    n=1024;g=np.random.default_rng(seed);y,x=np.mgrid[0:n,0:n].astype(np.float32)/n;wx,wy=noise(seed,5,3,n),noise(seed+1,5,3,n);q=mc(noise(seed+2,6,3,n),[((y+wy*.55)%1)*(n-1),((x+wx*.55)%1)*(n-1)],order=1);p=mc(noise(seed+3,6,4,n),[((y+wx*.8)%1)*(n-1),((x+wy*.8)%1)*(n-1)],order=1)
    d,a,b,c=[np.array(k,np.float32)/255 for k in cols];I=d+(a-d)*ss(.38,.72,q)[...,None]+(b-d)*ss(.45,.75,p)[...,None]*.8+(c)*(ss(.52,.8,q)*ss(.45,.8,p))[...,None]*.9;S=np.zeros((n,n),np.float32)
    for _ in range(stars): S[g.integers(0,n),g.integers(0,n)]+=g.random()**4*3.5+.25
    G=gf(S,.7)*3+gf(np.where(S>1.8,S,0),3.2)*14;I=I+G[...,None]*np.array([.95,.95,1.]);im=Image.fromarray((np.clip(I,0,1)*255).astype(np.uint8));im.save(f'{OUT}/{name}.png',optimize=True);print(name,os.path.getsize(f'{OUT}/{name}.png')//1024,'KB',flush=True)
@film
def sky_moon(): nebula('sky_moon',221,((9,8,30),(66,44,150),(30,92,170),(180,150,255)))
@film
def sky_gold(): nebula('sky_gold',231,((14,6,16),(124,52,24),(120,20,70),(255,196,96)))

@film
def dome():
    # a grey sky with stars that fades out towards its rim: hung behind an ultimate, in the guardian's colour
    nebula('dome',241,((26,26,26),(96,96,96),(70,70,70),(210,210,210)),900);p=f'{OUT}/dome.png';n=1024;a=np.asarray(Image.open(p).convert('L'),np.float32)/255;y,x=np.mgrid[0:n,0:n].astype(np.float32)/n*2-1;r=np.hypot(x,y)+(noise(245,4,3,n)-.5)*.34
    al=ss(.98,.5,r)*np.clip(.62+a*.8,0,1);Image.fromarray((np.stack([a,al],-1)*255).astype(np.uint8),'LA').save(p,optimize=True);print('dome',os.path.getsize(p)//1024,'KB',flush=True)

def _ball(n):
    y,x=(np.mgrid[0:n,0:n].astype(np.float32)+.5)/n*2-1;return x,y
def _save(name,c,a):
    im=np.concatenate([np.clip(c,0,1),np.clip(a,0,1)[...,None]],-1);n=im.shape[0]//4
    p=im[...,:3]*im[...,3:];q=im[...,3].reshape(n,4,n,4).mean((1,3));p=p.reshape(n,4,n,4,3).mean((1,3))/np.maximum(q,1e-4)[...,None]
    Image.fromarray((np.concatenate([p,q[...,None]],-1)*255+.5).astype(np.uint8),'RGBA').save(f'{OUT}/{name}.png',optimize=True);print(name,flush=True)
def _over(c,a,k,m): return c*(1-m[...,None])+np.array(k,np.float32)*m[...,None],np.maximum(a,m)
@film
def pearl():
    # the coin of the Gate: a pearl with a crescent of light in it, held by a thin gold claw
    n=1024;x,y=_ball(n);r=np.hypot(x,y+.02);R=.74;z=np.sqrt(np.clip(1-(r/R)**2,0,1));nx,ny=x/R,y/R
    lum=np.clip(.30+.75*np.clip(-nx*.45-ny*.62+z*.62,0,1),0,1);t=(nx*.7+ny*.9+1)/2
    A,B,D=[np.array(k,np.float32) for k in((.86,.93,1.),(.66,.74,1.),(.90,.66,.98))];col=A+(B-A)*ss(.2,.62,t)[...,None]+(D-B)*ss(.55,1.,t)[...,None]
    c=col*(lum[...,None]*.85+.22);c+=ss(.62,1.,1-z)[...,None]*np.array([.25,.30,.55])*(r<R)[...,None]*.8
    m=np.clip((np.hypot(nx+.02,ny+.02)<.66).astype(np.float32),0,1);cr=gf(((np.hypot(nx,ny)<.62)&(np.hypot(nx-.26,ny+.16)>.56)).astype(np.float32),5);c+=cr[...,None]*np.array([.55,.6,.75])*.85
    c+=(np.exp(-((nx+.36)**2+(ny+.5)**2)/.018)*1.1)[...,None]+(np.exp(-((nx-.46)**2+(ny-.5)**2)/.03)*.25)[...,None]
    a=gf((r<R).astype(np.float32),1.5);ink=gf((r<R+.055).astype(np.float32),1.5);base=np.ones((n,n,3),np.float32)*np.array([.08,.08,.24]);c=base*(1-a[...,None])+c*a[...,None];al=ink
    # four gold points
    g=np.zeros((n,n),np.float32);th=np.arctan2(y,x)
    for k in range(4):
        d=np.abs((th-(k*np.pi/2+np.pi/4)+np.pi)%(2*np.pi)-np.pi);w=np.clip(.30*(1-(np.hypot(x,y)-.66)/.34),0,.3);g=np.maximum(g,((d<w)&(np.hypot(x,y)>.66)&(np.hypot(x,y)<.99)).astype(np.float32))
    o=gf(g,9)>.12;c,al=_over(c,al,(.10,.06,.16),gf(o.astype(np.float32),1.2)*1.);sh=(.65+.45*np.clip(-x*.5-y*.7,-1,1));gg=gf(g,1.2);c=c*(1-gg[...,None])+np.stack([sh*1.,sh*.78,sh*.32],-1)*gg[...,None]
    _save('pearl',c,np.clip(al,0,1))
@film
def token():
    # a Spirit Seal: a paper charm in violet and gold with the eye of the Gate on it
    n=1024;x,y=_ball(n);c0,s0=np.cos(.16),np.sin(.16);u,v=x*c0+y*s0,-x*s0+y*c0
    body=((np.abs(u)<.50)&(np.abs(v)<.80)&(np.abs(u)+np.abs(v)*.0<.50)&((np.abs(u)-.5)+(np.abs(v)-.8)>-9)).astype(np.float32)*((np.abs(u)*.9+np.abs(v))<1.12)
    ink=gf((gf(body,16)>.1).astype(np.float32),1.5);b=gf(body,1.5);sh=.72+.4*np.clip(-u*.6-v*.55,-1,1);k=ss(-.8,.8,v)[...,None]
    c=np.array([.62,.34,1.])*(1-k)+np.array([.32,.10,.72])*k;c=c*sh[...,None];rim=b*(1-gf((gf(body,22)>.86).astype(np.float32),2));gold=np.stack([sh*1.1,sh*.84,sh*.36],-1)
    c=c*(1-rim[...,None])+gold*rim[...,None];r=np.hypot(u,v*1.0);mk=np.zeros((n,n),np.float32)
    mk=np.maximum(mk,(np.abs(r-.31)<.022));mk=np.maximum(mk,(np.hypot(u,v)<.085));e=(np.abs(v)<.15*(1-(u/.31)**2))&(np.abs(u)<.31);e2=(np.abs(v)<.115*(1-(u/.27)**2))&(np.abs(u)<.27);mk=np.maximum(mk,e&~e2)
    for q in range(8):
        a=q*np.pi/4;d=u*np.cos(a)+v*np.sin(a);p=-u*np.sin(a)+v*np.cos(a);mk=np.maximum(mk,(d>.35)&(d<(.47 if q%2 else .60))&(np.abs(p)<.022*(1-(d-.35)/.3)))
    mk=np.maximum(mk,(np.abs(np.abs(v)-.68)<.012)&(np.abs(u)<.3));mk=gf(mk.astype(np.float32),1.4);gl=gf(mk,18)*1.1;c=c+gl[...,None]*np.array([.9,.6,.4])*.7*b[...,None];c=c*(1-mk[...,None])+np.array([1.,.93,.68])*mk[...,None]
    base=np.ones((n,n,3),np.float32)*np.array([.09,.05,.2]);c=base*(1-b[...,None])+c*b[...,None];_save('token',c,ink)

@film
def star5():
    # a plump star in greys, for ranks: the game gives it its colour
    n=1024;x,y=_ball(n);y=y+.04;r=np.hypot(x,y);th=np.arctan2(x,-y);d=np.abs((th+np.pi/5)%(2*np.pi/5)-np.pi/5);edge=.80*np.cos(np.pi/5*1.62)/np.cos(np.pi/5*1.62-d);m=gf(((r<edge)).astype(np.float32),13)>.5;b=gf(m.astype(np.float32),2)
    lum=.80+.28*np.clip(-y*.9-x*.35,-1,1);rim=b*(1-ss(.55,.95,gf(m.astype(np.float32),16)));l=np.clip(lum+rim*.25+np.exp(-((x+.12)**2+(y+.26)**2)/.03)*.25,0,1);ink=gf((gf(m.astype(np.float32),15)>.12).astype(np.float32),2)
    _save('star5',np.repeat((l*b+.12*(1-b))[...,None],3,2),ink)

@film
def wave():
    # a wall of water that rears up, seen from behind or in front; loops. Streams climb it, the crest breaks into foam
    n=noise(251,4,4);m=noise(252,3,9);k=noise(253,3,6);o=[];g=np.random.default_rng(254);D=[(g.uniform(-.95,.95),g.uniform(0,1),g.uniform(.01,.03),g.uniform(.1,.34),g.uniform(-.2,.2)) for _ in range(70)]
    def at(q,y,x): return mc(q,[((y)%1)*N,((x)%1)*N],order=1,mode='wrap')
    for i in range(F):
        q=i/F;p2=q*2*np.pi;lip=-.42+.07*np.sin(U*4+p2)+.05*np.sin(U*9.3-p2*2)+(at(n,np.full_like(U,.3)+q,U*.5)-.5)*.3;y=V-lip # y>0: below the crest
        body=ss(-.0,.05,y)*ss(1.02,.8,V+.12*np.abs(U)**3);st=at(n,V*.45+q,U*1.6+.1*np.sin(V*3+p2));s2=at(m,V*.5+q*2,U*2.1);v=st*.65+s2*.35
        l=.2+.22*ss(.44,.5,v)+.3*ss(.56,.64,v)+.25*np.exp(-np.clip(y,0,2)*3.2);foam=at(k,V*1.1-q,U*1.3)*.6+at(m,V*1.6-q*2,U*1.9)*.4;f=ss(.34,.5,foam+.5*np.exp(-(y/.2)**2)-.24-1.1*np.clip(y-.16,0,1)-1.6*np.clip(-y-.1,0,1))
        curl_=ss(.05,.0,np.abs(y-.15-.03*np.sin(U*7+p2)))*.35;f2=ss(.5,.72,at(k,V*.9-q,U*1.2)+.5*ss(.7,.98,V));a=np.maximum(body*(.86+.14*ss(.5,.6,v)),f);l=np.where(f>.02,l*(1-f)+(.78+.3*foam)*f,l)+curl_*body*(1-f);l=l*(1-f2*.6*body)+.85*f2*.6*body
        for x0,t0,c,h,dr in D:
            t=(q+t0)%1;e=ss(1.25,.7,np.hypot((U-x0-dr*t)/c,(V-(-.45-h*4*t*(1-t)*1.4+.1*t))/(c*1.25)));a=np.maximum(a,e);l=np.maximum(l,e*.95)
        o.append((np.clip(l,0,1),np.clip(a,0,1)*ss(1.,.72,np.abs(U))*edge(.985)))
    sheet('wave',o)
@film
def stream():
    # a length of rushing water (or any living current), running upwards; loops; soft at both ends so that lengths join
    n=noise(261,4,4);m=noise(262,3,8);o=[]
    def at(q,y,x): return mc(q,[((y)%1)*N,((x)%1)*N],order=1,mode='wrap')
    for i in range(F):
        q=i/F;p2=q*2*np.pi;sw=.06*np.sin(V*4.6+p2);w=.5+.05*np.sin(V*7+p2)+(at(n,V*.4+q,U*0+.2)-.5)*.35;x=(U-sw)/w;b=ss(1.,.9,np.abs(x)+(at(m,V*.8+q*2,U*.9)-.5)*.34)
        th=np.arcsin(np.clip(x,-1,1))/np.pi;t=at(n,V*.42+q+th*.5,th*1.4);t2=at(m,V*.55+q*2+th*.9,th*1.7);v=t*.6+t2*.4
        l=.3+.26*ss(.46,.52,v)+.42*ss(.58,.66,v)+.5*ss(.7,.98,np.abs(x))*ss(.35,.6,t2);e=np.maximum(at(m,V*1.1+q*2,U*1.3)-.6,0)*5*ss(1.7,1.,np.abs(x))
        o.append((np.clip(l,0,1),np.clip(np.maximum(b*.94,e*(b<.5)),0,1)*ss(1.,.55,np.abs(V))*edge(.985)))
    sheet('stream',o)
@film
def bubble():
    # a prison of water: a wobbling globe, clear in the middle, caustics running over it; loops
    n=noise(271,4,3);m=noise(272,3,6);o=[]
    def at(q,y,x): return mc(q,[((y)%1)*N,((x)%1)*N],order=1,mode='wrap')
    for i in range(F):
        q=i/F;p2=q*2*np.pi;r=R/(.84+.022*np.sin(A*3+p2)+.014*np.sin(A*5-p2*2));z=np.sqrt(np.clip(1-r*r,0,1));k=1/(.45+z);x,y=U*k*.42,V*k*.42
        c=np.abs(at(n,y+q,x+.3)-.5)*2;c2=np.abs(at(m,y*1.2-q,x*1.2)-.5)*2;web=np.exp(-c*13)*.7+np.exp(-c2*12)*.45;b=ss(1.01,.97,r);rim=np.exp(-((r-.955)/.035)**2)+.55*np.exp(-np.clip(1-r,0,1)*7)*b
        s1=np.exp(-(((U+.36)/.15)**2+((V+.42)/.085)**2)*1.6-((U+.36)*(V+.42))*28);s2=np.exp(-(((U-.42)/.05)**2+((V-.46)/.05)**2));band=np.exp(-((np.hypot(U-.02,V+.02)-.68)/.022)**2)*ss(.5,1.1,A)*ss(2.1,1.5,A)
        l=.24+.75*rim+.75*web*ss(.2,.75,r)+1.1*s1+.8*s2+.7*band;a=b*(.12+.24*r*r)+rim*.85+web*b*(.2+.6*r*r)+s1+s2*.9+band*.6;o.append((np.clip(l,0,1),np.clip(a,0,1)*b.clip(0,1)+np.clip(rim,0,1)*(b<1)*.4*ss(1.15,1,r)))
    sheet('bubble',o)

if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    for k in (sys.argv[1:] or J): J[k]()
