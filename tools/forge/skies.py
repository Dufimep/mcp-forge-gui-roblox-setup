"""The painted sky of every realm: six faces a realm, worked out per direction so the seams meet.
skies.py <realm,realm...|all> [size]   -> assets/skies/<realm>_<ft|bk|lf|rt|up|dn>.jpg ;  skies.py look <out.png> <realm,...>  quick panorama
Directions: x right, y up, -z the way the islands lead (azimuth 0). Colours are what the screen shows, 0..1."""
import numpy as np,os,sys,math,random
from PIL import Image,ImageDraw,ImageFilter
from scipy.ndimage import map_coordinates,gaussian_filter
H='/home/user/guardian-rising/';CA='/tmp/claude-0/s/451803826324/scratchpad/sky/';os.makedirs(CA,exist_ok=True)
F=np.float32;pi=math.pi;c=lambda h:np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],F);W=c('ffffff')
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1));mix=lambda a,b,t:a+(b-a)*(t[...,None] if isinstance(t,np.ndarray) and t.ndim and not(isinstance(a,np.ndarray) and a.ndim==t.ndim and a.shape==t.shape) else t)
VOL=np.random.default_rng(11).random((64,64,64)).astype(F)
def noise(p): # value noise, -1..1
    q=np.floor(p);f=p-q;f=f*f*(3-2*f);s=p.shape[1:];return map_coordinates(VOL,(q+f).reshape(3,-1),order=1,mode='grid-wrap').reshape(s)*2-1
def fbm(p,o=5,g=.5,l=2.03):
    v=0;a=1;t=0
    for i in range(o): v=v+a*noise(p);t+=a;a*=g;p=p*l+17.3
    return v/t
def billow(p,o=5):
    v=0;a=1;t=0
    for i in range(o): v=v+a*(1-np.abs(noise(p))*2);t+=a;a*=.5;p=p*2.03+9.1
    return v/t
# ---- strips: pictures laid round the horizon, azimuth across, elevation up
SW,SH,E0,E1=8192,1536,-14.,46. # degrees
PX=SW/360
def strip(S,az,el,fill=0.): # sample a strip at directions (degrees)
    x=(az%360)*PX;y=(E1-el)*SH/(E1-E0);m=(el>E0+.1)&(el<E1-.1);o=np.full(az.shape+S.shape[2:],fill,F)
    if S.ndim==2: o[m]=map_coordinates(S,[y[m],x[m]],order=1,mode='grid-wrap')
    else:
        for k in range(S.shape[2]): o[m,k]=map_coordinates(S[...,k],[y[m],x[m]],order=1,mode='grid-wrap')
    return o
def puffs(seed,clouds): # heaps of ball upon ball upon ball, broken up by noise: height of the surface towards the eye, and how solid it is
    f=CA+f'puff_{seed}.npz'
    if os.path.exists(f): z=np.load(f);return z['h'],z['a']
    r=random.Random(seed);sy=SH/(E1-E0);hh=np.zeros((SH,SW),F);G=np.mgrid[-1:1:65j,-1:1:65j]
    def ball(x,y,R,z): # px
        R=max(R,2);n=int(R)+1;Y,X=np.mgrid[-n:n+1,-n:n+1].astype(F);d=1-(X*X+Y*Y)/(R*R);v=np.sqrt(np.maximum(d,0))*R+z;v[d<=0]=0;y=int(y);ys=np.arange(y-n,y+n+1);ok=(ys>=0)&(ys<SH);xs=np.arange(int(x)-n,int(x)+n+1)%SW
        if ok.any(): ix=np.ix_(ys[ok],xs);hh[ix]=np.maximum(hh[ix],v[ok])
    for az,base,w,h,k in clouds: # degrees
        n=int(6+w*h/18);cx=az*PX;by=(E1-base)*sy
        for i in range(n):
            t=r.uniform(-1,1);top=(1-abs(t)**1.7)*r.uniform(.45,1)*h;R=(.16+.2*(1-abs(t)))*min(w,h*1.5)*r.uniform(.7,1.15)*k;x=cx+t*w*.5*PX;y=by-max(top-R*.7,R*.35)*sy;Rp=R*sy;ball(x,y,Rp,0)
            for j in range(int(13)):
                a=r.uniform(-.35,pi+.35);q=r.uniform(.55,1.02);R2=Rp*r.uniform(.22,.46);x2=x+cosd(a)*Rp*q;y2=y-math.sin(a)*Rp*q;ball(x2,y2,R2,Rp*math.sqrt(max(0,1-q*q*.94))*.9)
                for u in range(6): a2=r.uniform(-.5,pi+.5);q2=r.uniform(.5,1.05);ball(x2+cosd(a2)*R2*q2,y2-math.sin(a2)*R2*q2,R2*r.uniform(.2,.42),Rp*math.sqrt(max(0,1-q*q*.94))*.9+R2*math.sqrt(max(0,1-q2*q2*.9))*.8)
    # ragged edges: the picture is pushed about by fine noise that wraps round
    a=np.arange(SW)/SW*2*pi;Y=np.arange(SH)/PX/57.3;P=lambda q:np.stack([np.broadcast_to(np.sin(a)*q,(SH,SW)),np.broadcast_to(Y[:,None]*q,(SH,SW)),np.broadcast_to(np.cos(a)*q,(SH,SW))]).astype(F)
    n1=fbm(P(38),5,.6);n2=fbm(P(38)+31.7,5,.6);yy,xx=np.mgrid[:SH,:SW].astype(F);hh=map_coordinates(hh,[yy+n1*17,xx+n2*17],order=1,mode='grid-wrap').astype(F);d=billow(P(60),4);al=sm(1,9,hh+d*5-1.5);hh=gaussian_filter(hh,1.6,mode=('nearest','wrap'))+d*3.2+fbm(P(130),3)*1.4
    np.savez(f,h=hh.astype('f2'),a=al.astype('f2'));return hh,al
cosd=math.cos
HC={}
def heap(name,sa,se):
    k=(name,sa,se)
    if k not in HC: hh,al=puffs(*HEAPS[name]);HC[k]=(al.astype(F),)+lit(hh,al,(sa,se))
    return HC[k]
def lit(hh,al,sun,soft=1.): # light on the heap from the sun: 0 deep shade .. 1 full light, and the thin bright rim where the sun is behind
    s=sun[0];e=math.radians(sun[1]);hh=hh.astype(F);gy,gx=np.gradient(hh);b=gaussian_filter(hh,9,mode=('nearest','wrap'));by,bx=np.gradient(b);gx=gx*.55+bx*.9;gy=gy*.55+by*.9;n=1/np.sqrt(gx*gx+gy*gy+1);a=np.arange(SW)/SW*360;d=np.radians(s-a)
    lx=np.sin(d)*math.cos(e);lz=-np.cos(d)*math.cos(e)*.8+.32;ly=math.sin(e)+.35;l=np.sqrt(lx**2+ly**2+lz**2);v=((-gx)*lx+gy*ly+lz)*n/l
    far=gaussian_filter(hh,26,mode=('nearest','wrap'));occ=np.clip((far-hh)/45,0,1);back=np.clip(np.cos(d),0,1)**3;rim=back*(1-sm(.0,1,al.astype(F)*sm(0,34,hh)))*al
    return sm(-.35,.95,v*soft-occ*.5).astype(F),rim.astype(F)
HEAPS={ # az, base, width, height, puff size
 'day':(3,[(-34,1,34,17,1),(20,-1,30,10,1),(62,2,44,24,1),(118,-1,36,11,1),(160,1,50,19,1),(212,0,34,12,1),(250,2,46,22,1),(296,-1,30,9,1),(-8,-1,20,6,1),(86,-2,30,7,1),(190,-2,26,7,1),(322,-2,26,8,1)]),
 'tower':(5,[(-42,-2,40,36,1),(-14,-3,26,12,1),(34,-2,46,42,1),(70,-3,34,18,1),(104,-2,40,32,1),(150,-3,44,22,1),(188,-2,42,38,1),(232,-3,38,20,1),(268,-2,46,34,1),(302,-3,30,16,1),(8,-3,26,7,1)]),
 'low':(7,[(a,-4,34,r,1) for a,r in((-40,9),(-12,6),(16,8),(44,12),(76,7),(104,10),(136,8),(166,13),(200,7),(228,10),(262,9),(294,12))])}
# ---- far land, drawn as flat shapes in layers
class Sil:
    def __init__(s,seed): s.m=Image.new('L',(SW,SH),0);s.d=ImageDraw.Draw(s.m);s.l=Image.new('RGB',(SW,SH));s.g=ImageDraw.Draw(s.l);s.r=random.Random(seed);s.top=None
    X=lambda s,a:(a%360)*PX;Y=lambda s,e:(E1-e)*SH/(E1-E0)
    def poly(s,az,base,pts,k=1.,light=None): # points in degrees round (az,base)
        x=s.X(az);y=s.Y(base)
        for o in(-SW,0,SW):
            p=[(x+o+a*k*PX,y-b*k*SH/(E1-E0)) for a,b in pts]
            if max(q[0] for q in p)>=0 and min(q[0] for q in p)<SW: (s.g if light else s.d).polygon(p,fill=light or 255)
    def dot(s,az,el,r,col): s.poly(az,el,[(r*math.cos(i*pi/6),r*math.sin(i*pi/6)) for i in range(12)],1,col)
    def ridge(s,h): e=np.asarray(h,F);y=(E1-e)*SH/(E1-E0);M=np.arange(SH)[:,None]>=y[None,:];a=np.asarray(s.m)|(M*255).astype('uint8');s.m=Image.fromarray(a);s.d=ImageDraw.Draw(s.m);s.top=e if s.top is None else np.maximum(s.top,e)
    def out(s):
        if not hasattr(s,'o'): s.o=s.out_()
        return s.o
    def out_(s): return gaussian_filter(np.asarray(s.m,F)/255,.8,mode=('nearest','wrap')),np.asarray(s.l,F)/255
A1=np.arange(SW)/SW*2*pi
def line(seed,f,o=6,g=.5): return fbm(np.stack([np.sin(A1)*f+seed*3.1,np.full(SW,seed*7.7),np.cos(A1)*f+seed]).astype(F),o,g)
def peaks(seed,base,high,f,sharp=1.4): n=line(seed,f,7,.52);return base+high*np.clip(1-np.abs(n)*1.9,0,1)**sharp+line(seed+4,f*9,4)*high*.05
def karst(seed,base,high,n=26): # steep round-headed towers of rock
    r=random.Random(seed);y=np.full(SW,-9.,F);a=A1*180/pi
    for i in range(n): m=r.uniform(0,360);w=r.uniform(3,8);h=high*r.uniform(.35,1);d=np.abs((a-m+180)%360-180)/w;y=np.maximum(y,base+h*np.clip(1-d**r.uniform(2.6,4.2),-1,1)*(1+line(seed+i,20,4)*.06))
    return y+line(seed,30,4)*high*.03
def hills(seed,base,high,f): return base+high*(.5+.5*line(seed,f,3))
def tower(k,w,roofs): # a pagoda in half widths
    L=[];y=0
    for i in range(roofs): q=w*(1-.15*i);L+=[(q*.62,y),(q*.62,y+.55*w),(q*1.15,y+.5*w),(q*.6,y+.95*w)];y+=.95*w
    L+=[(w*.06,y+.1*w),(w*.03,y+.9*w)];return [(a,b) for a,b in L]+[(-a,b) for a,b in L[::-1]]
def mush(w,h): cap=[(w*math.cos(t),h+w*.62*math.sin(t)) for t in np.linspace(0,pi,16)];return [(w*.16,0),(w*.1,h*.6),(w*.16,h),(w*.6,h-.1*w)]+cap+[(-w*.6,h-.1*w),(-w*.16,h),(-w*.1,h*.6),(-w*.16,0)]
def spire(w,h): return [(w,0),(w*.86,h*.55),(w*1.12,h*.56),(0,h),(-w*1.12,h*.56),(-w*.86,h*.55),(-w,0)]
def shard(w,h,l=0): return [(w*.7,0),(w+l*.5,h*.72),(l,h),(-w*.7+l*.5,h*.8),(-w*.6,0)]
def isle(w): return [(w,0),(w*.75,.12*w),(-w*.7,.14*w),(-w,0),(-w*.62,-.3*w),(-w*.3,-.42*w),(-w*.08,-.95*w),(w*.12,-.6*w),(w*.5,-.35*w)]
# ---- putting a sky together
class Sky:
    def __init__(s,D,face=None):
        s.D=D;s.face=face;x,y,z=D;s.el=np.degrees(np.arcsin(np.clip(y,-1,1)));s.az=np.degrees(np.arctan2(x,-z));s.c=np.zeros(x.shape+(3,),F)
    def grad(s,*st): e=[a for a,_ in st];s.c=np.stack([np.interp(s.el,e,[k[1][i] for k in st]) for i in range(3)],-1).astype(F)
    def to(s,az,el): a,e=math.radians(az),math.radians(el);v=(math.sin(a)*math.cos(e),math.sin(e),-math.cos(a)*math.cos(e));return s.D[0]*v[0]+s.D[1]*v[1]+s.D[2]*v[2]
    def add(s,col,k): s.c=s.c+col*np.asarray(k,F)[...,None]
    def screen(s,col,k): q=np.clip(col*np.asarray(k,F)[...,None],0,1);s.c=1-(1-np.clip(s.c,0,1))*(1-q)
    def over(s,col,a): a=np.clip(a,0,1)[...,None];s.c=s.c*(1-a)+col*a
    def glow(s,at,col,deg,k): d=np.degrees(np.arccos(np.clip(s.to(*at),-1,1)));s.screen(col,k*np.exp(-(d/deg)**1.3))
    def sun(s,at,r,col,halo,k=.8): s.glow(at,halo,34,k*.55);s.glow(at,halo,13,k*.7);d=np.degrees(np.arccos(np.clip(s.to(*at),-1,1)));s.over(col,1-sm(r-.25,r+.12,d));s.screen(col,.8*np.exp(-np.maximum(d-r,0)/1.8))
    def frame_at(s,at): # local plane of something hanging in the sky, in degrees
        a,e=math.radians(at[0]),math.radians(at[1]);f=np.array([math.sin(a)*math.cos(e),math.sin(e),-math.cos(a)*math.cos(e)]);r=np.array([math.cos(a),0,math.sin(a)]);u=np.cross(r,f);z=sum(s.D[i]*f[i] for i in range(3));z=np.where(z>.05,z,np.nan);return np.degrees(sum(s.D[i]*r[i] for i in range(3))/z),np.degrees(sum(s.D[i]*u[i] for i in range(3))/z)
    def moon(s,at,r,col,dark,halo,phase=None,k=.7): # a great moon with seas and craters
        s.glow(at,halo,r*3.2,k*.55);s.glow(at,halo,r*1.5,k*.6);x,y=s.frame_at(at);x,y=x/r,y/r;d=np.sqrt(x*x+y*y);z=np.sqrt(np.maximum(0,1-np.nan_to_num(d,nan=9)**2));p=np.stack([np.nan_to_num(x)*1.6+at[0],np.nan_to_num(y)*1.6,z*1.6]).astype(F);n=fbm(p,6,.55);b=.5+.5*sm(-.35,.3,n)+fbm(p*5,4)*.12
        rn=random.Random(int(at[0])+5)
        for i in range(26):
            a,q=rn.uniform(0,6.28),rn.uniform(0,.92)**.6;cr=rn.uniform(.03,.13);e=np.sqrt((x-q*math.cos(a))**2+(y-q*math.sin(a))**2)/cr;b=b-np.nan_to_num(.16*(1-sm(.6,.95,e))-.16*np.exp(-((e-1.05)/.16)**2))
        l=np.clip(b,0,1.15)*(.72+.28*z);m=mix(dark,col,np.clip(l,0,1))
        a=1-sm(.985,1.01,np.nan_to_num(d,nan=9))
        if phase is not None: t=np.clip((x*phase[0]+y*phase[1]+z*phase[2])*2.2+.2,0,1);t=np.nan_to_num(t);m=mix(dark*.32,m,t)
        s.over(m,a)
    def planet(s,at,r,cols,ring=None,tilt=.4,light=(-.6,.5,.62)):
        x,y=s.frame_at(at);ct,st=math.cos(tilt),math.sin(tilt);u,v=(x*ct+y*st)/r,(-x*st+y*ct)/r;d=np.nan_to_num(np.sqrt(u*u+v*v),nan=99);z=np.sqrt(np.maximum(0,1-d*d));s.glow(at,cols[1],r*2,.35);inn=1-sm(.985,1.01,d);un,vn=np.nan_to_num(u),np.nan_to_num(v)
        t=.5+.5*fbm(np.stack([un*.4+z*.3,vn*5+fbm(np.stack([un*2,vn*4,z*2]).astype(F),4)*.5,z*.2+at[0]]).astype(F),4);L=np.clip((x/r*light[0]+y/r*light[1]+z*light[2])*1.25+.12,.06,1);b=mix(mix(cols[0],cols[1],sm(.25,.55,t)),cols[2],sm(.55,.8,t))*np.nan_to_num(L)[...,None]+cols[1]*(inn*(1-z)**3*.5)[...,None]
        s.over(b,inn)
        if ring is not None:
            q=np.nan_to_num(np.sqrt(u*u+(v/.26)**2),nan=99);k=sm(1.35,1.42,q)*(1-sm(2.2,2.28,q))*(.45+.4*np.sin(q*34)*np.sin(q*13+1)+.15);k=k*np.where((v>0)&(d<1),0,1);s.over(ring,np.clip(k,0,.9))
    def stars(s,n,seed=1,low=-90,k=1.,big=.02,cols=('ffffff','dce8ff','fff0d4','ffdcea')): # drawn on the face, so that every star is round and crisp
        if s.face is None: return
        r=np.random.default_rng(seed);v=r.normal(size=(3,n));v/=np.linalg.norm(v,axis=0);m=r.random(n)**5;hue=r.integers(0,len(cols),n);R,U,Fd=s.face[:3];N=s.c.shape[0];z=Fd@v;ok=(z>.4)&(np.degrees(np.arcsin(v[1]))>low);X=(R@v/np.where(z>.1,z,1)*.5+.5)*N;Y=(.5-U@v/np.where(z>.1,z,1)*.5)*N;K=N/1024;Ls=np.zeros_like(s.c)
        for i in np.where(ok)[0]:
            b=r.random()<big;q=(.7+m[i]*1.0+(1.5 if b else 0))*K;w=int(q*(9 if b else 3))+2;x0,y0=int(X[i]),int(Y[i]);ys=slice(max(0,y0-w),min(N,y0+w+1));xs=slice(max(0,x0-w),min(N,x0+w+1))
            if ys.start>=ys.stop or xs.start>=xs.stop: continue
            yy,xx=np.mgrid[ys,xs];dx,dy=xx-X[i],yy-Y[i];g=np.exp(-(dx*dx+dy*dy)/(q*q))*(.35+.65*m[i]+(.4 if b else 0))
            if b: g=g+.55*(np.exp(-np.abs(dx)/(q*2.6)-np.abs(dy)/(q*.35))+np.exp(-np.abs(dy)/(q*2.6)-np.abs(dx)/(q*.35)))
            Ls[ys,xs]+=(g*k)[...,None]*c(cols[hue[i]])
        s.c=1-(1-np.clip(s.c,0,1))*(1-np.clip(Ls,0,1))
    def nebula(s,axis,wide,cols,seed=0,k=1.,dust=.6): # a band of light with folds and dark lanes
        a=np.array(axis,F);a/=np.linalg.norm(a);b=a[0]*s.D[0]+a[1]*s.D[1]+a[2]*s.D[2];w=fbm(s.D*2.2+seed,4);n=fbm(s.D*3.1+seed+np.stack([w,w*.6,-w])*1.3,7,.56);n2=fbm(s.D*1.7+seed+40,5);band=np.exp(-((b+w*.16)/wide)**2);v=band*sm(-.45,.75,n+.15)
        s.screen(mix(cols[0],cols[1],sm(-.3,.4,n2)),np.clip(v*k,0,1));s.screen(cols[2],np.clip(band**2*sm(.05,.75,n+n2*.4)*k*.9,0,1));l=np.exp(-((b+w*.2+.02)/(wide*.32))**2)*sm(-.1,.45,-n+.1);s.c=s.c*(1-dust*l[...,None])
    def cirrus(s,col,k,scale=1.4,seed=0,turn=.6,low=4,cover=.1,stretch=4.5): # thin high cloud on a plane overhead
        y=np.maximum(s.D[1],.03);x,z=s.D[0]/y,s.D[2]/y;ca,sa=math.cos(turn),math.sin(turn);u,v=(x*ca+z*sa)*scale/stretch,(-x*sa+z*ca)*scale;w=fbm(np.stack([u*1.3,v*.5,u*0+seed]).astype(F),4);n=fbm(np.stack([u+w*.35,v+w*1.1,u*0+seed+5]).astype(F),6,.58);s.over(col,k*sm(cover-.25,cover+.5,n)*sm(low,low+16,s.el))
    def deck(s,lo,hi,rim,k=1.,scale=.8,seed=0,cover=0.,sun=(0,10),low=1): # broken dark cloud overhead, lit along its edges
        y=np.maximum(s.D[1],.02);x,z=s.D[0]/y*scale,s.D[2]/y*scale;q=np.stack([x,z,x*0+seed]).astype(F);w=fbm(q*.7+9,3);q=q+np.stack([w,-w,w*0]);n=fbm(q,7,.55);a=math.radians(sun[0]);m=fbm(q+np.array([math.sin(a)*.22,-math.cos(a)*.22,0],F)[:,None,None],5,.55)
        d=sm(cover-.18,cover+.28,n);l=np.clip((n-m)*1.7+.42,0,1);col=mix(lo,hi,l);ed=np.clip(d*(1-d)*4,0,1)*(.35+.65*np.clip(s.to(*sun),0,1)**2);f=sm(low,low+11,s.el);s.over(col,d*k*f);s.screen(rim,ed*k*f*.7)
    def heaps(s,name,sun,dark,mid,light,rim,turn=0,k=1.,haze=None,lift=0.,flip=False,scale=1.): # cumulus round the horizon; haze: (colour, up to which height)
        sa=(sun[0]-turn)*(-1 if flip else 1);al,L,R=heap(name,round(sa%360,1),sun[1]);az=(s.az-turn)*(-1 if flip else 1);el=(s.el-lift)/scale;l=strip(L,az,el);a=strip(al,az,el)*sm(E0,E0+6,el);r=strip(R,az,el);col=mix(mix(dark,mid,sm(.05,.5,l)),light,sm(.45,.95,l))
        if haze: col=mix(haze[0],col,sm(-3,haze[1],s.el))
        s.over(col,a*k);s.screen(rim,r*k)
    def land(s,sil,top,foot,mist,light=None,lit_k=0.,sun=20.,seed=0,snow=None,glow=1.): # one layer of far land: colour above, colour where the mist lies, height of the mist
        M,L=sil.out();m=strip(M,s.az,s.el);t=sm(mist[0],mist[1],s.el);col=mix(foot,top,t)
        if light is not None and sil.top is not None: # faces of rock turned to the light
            h=strip(np.repeat(sil.top[None],SH,0),s.az,np.clip(s.el,E0+1,E1-1));dep=h-s.el;az=np.radians(s.az);sg=1 if sun>0 else -1;p=np.stack([np.sin(az)*26+dep*.32*sg+seed,dep*.55,np.cos(az)*26]).astype(F);n=fbm(p,5,.55);n2=fbm(p+np.array([.22*sg,.1,0],F)[:,None,None],5,.55);l=sm(-.06,.2,n-n2)*t;col=mix(col,light,l*lit_k)
            if snow is not None: col=mix(col,mix(snow[1],snow[0],sm(-.08,.16,n-n2)),sm(-.3,.3,snow[2]-dep/np.maximum(h-snow[3],.5)*2.2+n*1.2)*t*sm(snow[3],snow[3]+2,h))
        s.over(col,m)
        if np.any(L): s.c=np.where((q:=strip(L,s.az,s.el)).max(-1,keepdims=True)>.02,1-(1-np.clip(s.c,0,1))*(1-np.clip(q*glow,0,1)),s.c)
    def sea(s,dark,mid,light,far,sun,seed=0,scale=1.,deep=None,fade=(-1.5,-12),swell=1.): # the cloud floor far below, running out to the horizon
        s.over(far,np.exp(-(np.abs(s.el)/2.1)**1.5)*.88) # haze where the land stands in the cloud
        m=s.el<0
        if not m.any(): return
        D=s.D[:,m];y=np.maximum(-D[1],.012);x,z=D[0]/y*scale*2.3,D[2]/y*scale*2.3;far_k=np.clip((1/y-5)/22,0,1);q=np.stack([x,z,x*0+seed]).astype(F);w=fbm(q*.5,3);q=q+np.stack([w,-w,w*0])*.35;a=math.radians(sun[0]);d=np.array([math.sin(a)*.2,-math.cos(a)*.2,0],F)[:,None]
        def top(q):
            v=0;k=1
            for i in range(5): C_,S_=math.cos(i*1.1+.5),math.sin(i*1.1+.5);f=(1,1.9,3.7,7.1,13.7)[i];v=v+k*np.abs(noise(np.stack([(q[0]*C_-q[1]*S_)*f,(q[0]*S_+q[1]*C_)*f,q[2]+i*.37])))**.8*(1-far_k*(i>2));k*=.52
            return v/1.9
        h=fbm(q*.3+20,3);n=top(q);n2=top(q+d);l=np.clip((n-n2)*1.15*swell+.3+h*.22+n*.62,0,1);l=l*(1-far_k)+.55*far_k
        col=mix(mix(dark,mid,sm(.12,.5,l)),light,sm(.52,.98,l))
        if deep is not None: col=mix(col,deep,sm(.05,.4,-h-n*.5+.12)*(1-far_k))
        col=mix(far,col,sm(-fade[0],-fade[1],-s.el[m]));s.c[m]=col
    def aurora(s,cols,at=0,wide=150,base=16,high=26,seed=0,k=.9,waves=3):
        for i in range(waves):
            d=(s.az-at+180)%360-180;b=base+i*9+8*np.sin(np.radians(d*(1.4+.3*i))+i*2)+5*noise(np.stack([s.D[0]*3+i*9+seed,s.D[2]*3,s.D[0]*0]).astype(F));fold=fbm(np.stack([s.D[0]*9+i*7+seed,s.D[2]*9,s.D[0]*0+i]).astype(F),4);ray=.55+.45*noise(np.stack([s.D[0]*60+fold*3,s.D[2]*60,s.D[0]*0+i]).astype(F));h=high*(.7+.5*fold)*(1-.2*i);t=(s.el-b)/h;v=np.where(t>0,np.exp(-t*2.6),np.exp(t*26))*(1-sm(wide*.55,wide,np.abs(d)))*ray*(.7+.3*fold);s.screen(mix(cols[0],cols[1],sm(.0,.55,t)),np.clip(v*k*(1-.22*i),0,1));s.screen(cols[2],np.clip(v*k*.35*sm(.4,1.2,t),0,1))
    def rays(s,at,col,k,n=18,seed=0,wide=60): # shafts fanning out from the light
        x,y=s.frame_at(at);a=np.nan_to_num(np.arctan2(y,x));d=np.degrees(np.arccos(np.clip(s.to(*at),-1,1)));v=.5+.5*noise(np.stack([np.cos(a)*n*.35+seed,np.sin(a)*n*.35,a*0]).astype(F));v=sm(.42,.95,v);s.screen(col,k*v*np.exp(-d/wide)*sm(1,9,d)*sm(90,60,d))
    def bolt(s,az,top,low,col,seed): # a stroke of lightning from the clouds
        if s.face is None: return
        r=random.Random(seed);pts=[(az,top)]
        while pts[-1][1]>low: pts.append((pts[-1][0]+r.uniform(-1.7,1.7),pts[-1][1]-r.uniform(.8,2)))
        seg=[(pts,1.)]
        for i in range(4): j=r.randrange(1,max(2,len(pts)-3));q=[pts[j]];sg=r.choice((-1,1));[q.append((q[-1][0]+sg*r.uniform(.4,1.8),q[-1][1]-r.uniform(.4,1.4))) for _ in range(r.randint(3,7))];seg.append((q,.5))
        S=Image.new('F',(SW,SH));d=ImageDraw.Draw(S)
        for p,w in seg: d.line([((a%360)*PX,(E1-e)*SH/(E1-E0)) for a,e in p],fill=float(w),width=int(1+2.2*w))
        A=np.asarray(S,F);g=gaussian_filter(A,1)*1.8+gaussian_filter(A,7)*4+gaussian_filter(A,28)*7;s.screen(col,np.clip(strip(np.clip(g,0,1),s.az,s.el),0,1));s.glow((az,top),col,16,.5)
    def fin(s,seed=0): r=np.random.default_rng(seed+int(abs(float(s.D[0].flat[0]))*999));return np.clip(s.c*255+r.uniform(-.7,.7,s.c.shape),0,255).astype('uint8')
exec(open(H+'tools/forge/skyset.py').read())
def dirs(face,n):
    t=(np.arange(n)+.5)/n*2-1;u,v=np.meshgrid(t,-t);R,U,D=[np.array(a,F) for a in face];d=R[:,None,None]*u+U[:,None,None]*v+D[:,None,None];return (d/np.sqrt((d*d).sum(0))).astype(F)
# seen from inside: right, up, forward
FACES=dict(ft=((1,0,0),(0,1,0),(0,0,-1)),rt=((0,0,1),(0,1,0),(1,0,0)),bk=((-1,0,0),(0,1,0),(0,0,1)),lf=((0,0,-1),(0,1,0),(-1,0,0)),up=((1,0,0),(0,0,1),(0,1,0)),dn=((1,0,0),(0,0,-1),(0,-1,0)))
def face(name,f,n): s=Sky(dirs(FACES[f],n),[np.array(a,F) for a in FACES[f]]);SKIES[name](s);return s.fin()
if __name__=='__main__':
    if sys.argv[1]=='look': # four sides in a row, squeezed onto one picture each
        ids=list(SKIES) if sys.argv[3]=='all' else sys.argv[3].split(',');n=int(sys.argv[4]) if len(sys.argv)>4 else 256;R=[]
        for i in ids: R.append(np.hstack([face(i,f,n) for f in('lf','ft','rt','bk')]+[face(i,'up',n)]))
        Image.fromarray(np.vstack(R)).save(sys.argv[2],quality=93)
    else:
        if sys.argv[1]=='one': [Image.fromarray(face(i,f,512)).save(sys.argv[2]+f'{i}_{f}.png') for i,f in(q.split('_') for q in sys.argv[3].split(','))];sys.exit()
        ids=list(SKIES) if sys.argv[1]=='all' else sys.argv[1].split(',');n=int(sys.argv[2]) if len(sys.argv)>2 else 1024
        for i in ids:
            t=0
            for f in (sys.argv[3].split(',') if len(sys.argv)>3 else FACES): m=n if f not in('up','dn') else n//2;im=face(i,f,n);o=H+f'assets/skies/{i}_{f}.jpg';im=Image.fromarray(np.rot90(im,dict(up=1,dn=3).get(f,0)).copy());im=im if m==n else im.resize((m,m),Image.LANCZOS);im.save(o,quality=90,subsampling=0);t+=os.path.getsize(o)
            print(i,t//1024,'KB',flush=True)
