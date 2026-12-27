"""Parts the figures share: armour, limbs, masks, cloth, flames, weapons."""
from core import *
INK=rgb(26,22,40);GOLD=rgb(236,178,66);STEEL=rgb(178,190,210);WHITE=(1,1,1);BONE=rgb(236,226,200);WOOD=rgb(112,72,46);CLOTH=rgb(60,40,60)
def tube(fn,sides,rows,col=(.7,.7,.7),mat='solid',sharp=38): # closed tube: fn(angle, t) -> point; angle 0 is the front
    V=[fn(i/sides*2*pi,j/rows) for j in range(rows+1) for i in range(sides)]
    F=[(j*sides+i,j*sides+(i+1)%sides,(j+1)*sides+(i+1)%sides,(j+1)*sides+i) for j in range(rows) for i in range(sides)]
    F+=[tuple(range(sides)),tuple(rows*sides+i for i in range(sides))]
    return Piece(V,F,col,mat,sharp).fix()
def lerpk(k,x): # keyed smooth interpolation: [(x,value)...]
    xs=[a for a,_ in k];ys=[b for _,b in k];return float(np.interp(x,xs,ys))
def gauss(x,m,s): return math.exp(-((x-m)/s)**2)
def flame(pts,w,c,c2=None,flat=.32,mat='glow',per=4,up=(0,0,1),shape=(.35,1,.72,.32,.01),sides=6,twist=0,sharp=30):
    return loft(pts,[(w*k,w*k*flat) for k in shape],c,sides=sides,per=per,e=1.5,up=up,mat=mat,tip=c2,twist=twist,sharp=sharp)
def rope(c,rx,rz,r,col,n=20,strands=10,tilt=0): # a twisted rope ring
    pts=[(c[0]+math.sin(i/n*2*pi)*rx,c[1]+math.cos(i/n*2*pi)*tilt,c[2]-math.cos(i/n*2*pi)*rz) for i in range(n+1)]
    V=[];m=5;P=np.array(pts[:-1])
    for i,p in enumerate(P):
        o=np.array([p[0]-c[0],0,p[2]-c[2]]);o/=np.linalg.norm(o)
        for j in range(m):
            a=j/m*2*pi;k=r*(1+.22*math.sin(a*2+i/n*2*pi*strands));V.append(p+o*math.cos(a)*k+np.array([0,1,0])*math.sin(a)*k)
    F=[(i*m+j,i*m+(j+1)%m,((i+1)%n)*m+(j+1)%m,((i+1)%n)*m+j) for i in range(n) for j in range(m)]
    return Piece(V,F,col,sharp=50).fix()
def gem(c,r,col,mat='glow',flat=.55): # a cut stone looking forward
    o=[(math.cos(i/6*2*pi+pi/6)*r,math.sin(i/6*2*pi+pi/6)*r*1.15) for i in range(6)];return slab(o,r*.3,col,mat,ridge=r*flat).move(*c)

# the body ---------------------------------------------------------------------------------------------------
BODY_W=[(4.4,1.32),(5,1.3),(5.8,1.5),(6.8,2.05),(7.8,2.55),(8.8,2.7),(9.5,2.25),(10,1.25),(10.4,.82)]
BODY_D=[(4.4,1.1),(5,1.15),(5.8,1.25),(6.8,1.45),(7.8,1.62),(8.8,1.55),(9.5,1.25),(10,.95),(10.4,.8)]
def body_at(a,y,out=0,keel=0): # the surface of the chest at an angle (0 = front) and height
    w,d=lerpk(BODY_W,y)+out,lerpk(BODY_D,y)+out;s,c=math.sin(a),math.cos(a)
    x=math.copysign(abs(s)**.85,s)*w;z=-math.copysign(abs(c)**.8,c)*d
    f=max(0,c);pec=.42*f*gauss(abs(s),.42,.3)*gauss(y,8.45,.75);k=keel*gauss(s,0,.16)*f
    return (x*(1+pec*.12),y,z-pec-k)
def torso(col,skin): # what shows between the plates
    p=tube(lambda a,t:body_at(a,4.4+6*t,-.12),14,7,col);return p.paint(lambda v,c:skin if v[1]>9.75 else c)
def cuirass(col,trim,keel=.35,point=.7,top=9.45,low=6.9,back=True):
    out=[]
    def front(u,v):
        a=(u-.5)*2*1.42;y=low-point*gauss(a,0,.42)+(top-.55*(1-gauss(a,0,.9))-low)*v+.25*point*gauss(a,0,.42)*v;return body_at(a,y,.16+.05*math.sin(v*pi),keel*(1-.5*v))
    out.append(sheet(front,14,6,.16,col))
    if back: out.append(sheet(lambda u,v:body_at(pi+(u-.5)*2*1.35,low+(top+.1-low)*v,.16),8,3,.16,dark(col,.12)))
    pts=[front(i/14,0) for i in range(15)];out.append(loft([(x*1.02,y,z*1.03-.02) for x,y,z in pts],[.11]*3,trim,sides=4,per=1))
    pts=[front(i/14,1) for i in range(15)];out.append(loft([(x*1.01,y,z*1.02) for x,y,z in pts],[.1]*3,trim,sides=4,per=1))
    return out
def lames(col,trim,rows=3,y0=6.95,y1=4.95,out=.1,flare=.1): # belly bands
    r=[];h=(y0-y1)/rows
    for i in range(rows):
        t=y0-i*h
        r.append(tube_band(lambda a,v:body_at(a,t-h*1.25*v,out+flare*v+.02*i,.12),col if i%2==0 else dark(col,.18)))
    return r
def tube_band(fn,col,n=16): return sheet(lambda u,v:fn(u*2*pi*.9999+pi,v),n,1,.12,col)
def skirt(col,trim,n=7,y=4.75,length=2.2,rx=1.62,rz=1.28,flare=.42,rows=3,gap=.9,pointy=0,skip=()):
    """hanging plates round the waist"""
    r=[]
    for i in range(n):
        if i in skip: continue
        a0=i/n*2*pi+pi;half=pi/n*gap
        for k in range(rows):
            y0=y-k*length/rows*.86;h=length/rows*1.22
            def fn(u,v,k=k,y0=y0,h=h):
                a=a0+(u-.5)*2*half;d=(y-(y0-h*v))/length;o=1+flare*d+.05*(rows-k)*0+.03*k
                return (math.sin(a)*rx*o,y0-h*v-(pointy*(1-abs(u-.5)*2) if k==rows-1 and v>.9 else 0),-math.cos(a)*rz*o)
            r.append(sheet(fn,2,1,.1,mix(col,trim,.0) if k<rows-1 else mix(col,(0,0,0),.12)))
            if k==rows-1: r.append(loft([np.array(fn(j/2,1))*[1.02,1,1.02] for j in range(3)],[.07]*3,trim,sides=4,per=1))
    return r
def banner(c,top,length,w,z,col,trim,wave=.25,tail=.0,split=True): # the long cloth in front
    def fn(u,v):
        x=(u-.5)*w*(1+.25*v);s=math.sin(v*4.2+.6)*wave*v;y=top-length*v+(abs(u-.5)*2*.55*v**3 if split else 0);return (c+x+s*.3,y,z-s-.12*math.cos((u-.5)*pi)-v*.25)
    p=sheet(fn,6,9,.07,col);e=loft([np.array(fn(0,j/9))+[0,0,-.02] for j in range(10)],[.055]*2,trim,sides=4,per=1)
    f=loft([np.array(fn(1,j/9))+[0,0,-.02] for j in range(10)],[.055]*2,trim,sides=4,per=1);return [p.shade(1,.62,1.1),e,f]

# shoulders: each piece is for the right side, about the shoulder (2.75, 9.4) -----------------------------------
def pauldron(col,trim,rows=4,size=1.18,drop=.62,spread=1.32,lift=.3,spike=0,glow=None):
    r=[];cx,cy=2.45,9.3
    for k in range(rows):
        R=(1.2+.2*k)*size;a0=86-k*25;a1=a0-38
        def fn(u,v,R=R,a0=a0,a1=a1):
            b=(u-.5)*2*spread;e=math.radians(a0+(a1-a0)*v);q=R*(1+.10*v)
            return (cx+math.cos(e)*q*(.55+.45*math.cos(b*.9))+.1,cy+math.sin(e)*q*.95+lift*(1-abs(b)/spread)*(k==0)*.4,math.sin(b)*(1.28+.05*k)*size)
        r.append(sheet(fn,7,2,.13,col if k%2==0 else dark(col,.16)))
        r.append(loft([np.array(fn(i/7,1))+[.03,-.02,0] for i in range(8)],[.085]*3,trim,sides=4,per=1))
    r.append(lathe([(0,.28),(.2,.24),(.3,.08),(.3,-.1)],trim,8).rot(0,0,-28).move(cx+.75*size,cy+1.02*size,0))
    if spike:
        for i in range(3): r.append(horn([(cx+.8*size,cy+.95*size,(i-1)*.72*size),(cx+1.35*size,cy+1.5*size,(i-1)*.85*size),(cx+1.55*size,cy+(2.2+spike*(i==1))*size,(i-1)*.95*size)],.26*size,glow or trim,light(glow or trim,.5),mat='glow' if glow else 'solid'))
    return r
def upper_arm(col,skin,x=2.8,y=9.2,z=0): return [loft([(x-.15,y+.15,z),(x+.08,y-.8,z),(x+.02,y-1.8,z),(x,y-2.65,z)],[.62,.78,.6,.52],skin,sides=8,per=2),sheet(lambda u,v:(x+.06+math.sin((u-.5)*4.3)*(.86-.12*v),y-1.0-1.15*v,z-math.cos((u-.5)*4.3)*(.86-.12*v)),7,1,.1,col).rot(0,-90,0,at=(x,y,z))]
def gauntlet(col,trim,skin,x=2.8,y=9.2,z=0,fin=0,glow=None): # elbow at y-2.6, hand centre at y-5.6
    e=y-2.6;r=[tube(lambda a,t:(x+math.sin(a)*lerpk([(0,.62),(.18,.86),(.55,.8),(.85,.56),(1,.62)],t),e+.12-2.5*t,z-math.cos(a)*lerpk([(0,.62),(.18,.9),(.55,.8),(.85,.56),(1,.62)],t)-.12*gauss(math.sin(a),0,.2)*max(0,math.cos(a))),10,5,col,sharp=32)]
    r.append(lathe([(.74,.14),(.98,.02),(1.0,-.14),(.78,-.2)],trim,12).move(x,e,z));r.append(lathe([(.6,.1),(.74,.05),(.74,-.12),(.58,-.16)],trim,12).move(x,e-2.32,z))
    r.append(horn([(x+.1,e+.1,z+.6),(x+.25,e+.35,z+1.1),(x+.3,e+.95,z+1.5)],.34,trim))
    for i in range(int(fin)): r.append(flame([(x+.62,e-.5-.55*i,z+.2),(x+1.15,e-.3-.55*i,z+.5),(x+1.7-.12*i,e+.25-.55*i,z+.95)],.26,glow or trim,light(glow or trim),mat='glow' if glow else 'solid',up=(0,1,0)))
    return r
def fist(skin,plate,x=2.8,y=3.6,z=0,s=1.0): # closed round a grip along y
    r=[Clay().ball((0,.05,.12),(.5,.62,.42)).ball((.3,.45,.15),(.3,.3,.32)).limb((0,.7,.1),(0,.3,.1),.42,.48).mesh(90,26,skin)]
    for i in range(4):
        h=.36-.25*i;r.append(loft([(.42,h,.12),(.5,h,-.32),(.12,h-.02,-.62),(-.3,h-.03,-.42),(-.32,h-.03,-.1)],[.17,.165,.155,.14,.11],skin,sides=6,per=2))
        r.append(block(.2,.21,.4,plate,bev=0).rot(0,-18,0).move(.5,h,-.18))
    r.append(loft([(-.35,.35,.2),(-.5,.2,-.2),(-.3,.12,-.62),(.08,.15,-.78)],[.19,.18,.16,.12],skin,sides=6,per=2))
    r.append(sheet(lambda u,v:(.62-.12*v*v,.5-.95*u,.42-.75*v),3,2,.09,plate))
    return [p.scale(s).move(x,y,z) for p in r]
def spirit_tail(fig,c1,c2,n=6): # flames instead of legs
    fig.add('Tail',loft([(0,4.7,0),(0,3.4,.1),(.25,2.1,.45),(-.15,.8,.35),(.2,-.6,.9)],[(1.35,1.05),(1.3,1.0),(.95,.75),(.5,.4),(.02,.02)],c2,sides=9,e=1.7,twist=140,mat='spirit'),name='Spirit',t=.35,color=c2)
    for i in range(n):
        a=i/n*2*pi+.3;k=1+.25*(i%2);p=[(math.sin(a+s*1.5)*w,h,-math.cos(a+s*1.5)*w*.85+.25*s*s) for s,w,h in((0,1.2,4.7),(.35,1.75*k,3.5),(.75,1.55*k,2.1),(1.1,1.2*k,.9),(1.45,1.7,-.2-.5*(i%2)))]
        fig.add('Tail',flame(p,.62,c1 if i%2 else c2,flat=.3,mat='spirit',up=(math.sin(a),0,-math.cos(a)),shape=(.55,1,.85,.45,.01)),name='Spirit',t=.42,color=c1 if i%2 else c2)
def plumes(fig,c1,c2,n=2,w=.62): # energy off the back
    for s in(-1,1):
        for i in range(n):
            x=s*(1.0+.85*i);fig.add('Body',flame([(x,8.9-.5*i,1.35),(x*1.45,10.4-.4*i,2.4),(x*1.35,12-.5*i,2.6),(x*1.75,13.7-1.1*i,3.3)],w,c1 if (i+s)%2 else c2,flat=.35,mat='spirit',up=(0,0,1)),name='Spirit',t=.42,color=c1 if (i+s)%2 else c2)

# heads: centre (0, 11.6, 0), about 1.25 round -----------------------------------------------------------------------
Y=11.6
def face(col,brow=.16,cheek=.14,nose=.22,chin=.1,jaw=.8,y=Y,sx=1.05,sz=1.12,snarl=0,n=13): # a carved mask, front half
    def fn(u,v):
        x=(u-.5)*2;h=(v-.5)*2 # -1..1
        a=x*1.35;w=sx*(1-.12*h*h)*(1-(1-jaw)*max(0,-h)**1.4);r=max(.05,1-.10*abs(h)**2.6)
        px=math.sin(a)*w;pz=-math.cos(a)*sz*r;py=y-.05+h*1.12
        d=brow*gauss(h,.30+.10*abs(x),.13)*gauss(abs(x),.32,.36)          # brow ridge, rising outwards
        d-=.17*gauss(h,.08+.12*abs(x),.13)*gauss(abs(x),.36,.17)            # sockets
        d+=nose*gauss(x,0,.10)*lerpk([(-1,0),(-.42,0),(-.28,1),(.35,.35),(.6,0),(1,0)],h)
        d+=cheek*gauss(h,-.2-.25*(abs(x)-.4),.16)*gauss(abs(x),.5,.2)+chin*gauss(h,-.88,.18)*gauss(x,0,.22)
        d+=snarl*(gauss(h,-.42,.07)+.8*gauss(h,-.74,.07))*gauss(x,0,.42)-snarl*1.1*gauss(h,-.58,.07)*gauss(x,0,.34)
        return (px*(1+.1*d),py,pz-d)
    return sheet(fn,n,n,.14,col,sharp=30)
def skull_back(col,y=Y,r=1.12): return lathe([(0,y+1.15),(.6,y+1.05),(1.0,y+.6),(1.12,y),(1.0,y-.55),(.72,y-1.05),(.62,y-1.5)],col,14).scale(r/1.12,1,1.02,at=(0,y,0)).move(0,0,.12)
def eyes(fig,col,y=Y,x=.44,z=-1.06,w=.3,h=.13,slant=16,joint='Head',name=None): # burning slits
    o=[(-w,-.02),(-w*.3,h),(w*.55,h*.95),(w,h*1.5),(w*.5,-h*.6),(-w*.3,-h*.8)]
    fig.pair(joint,joint,slab(o,.12,col,'glow',ridge=.05).rot(0,-20,slant*.6).move(x,y+.12,z),color=col,name=name)
def dome(col,trim,y=Y,ridges=8,r=1.42,h=1.25,low=.42,ridge=.05): # helmet bowl
    p=lathe([(.0,h),(.42,h-.04),(.85,h*.82),(1.15,h*.52),(1.0*r/1.0*.98,.12),(r,-.05),(r*.98,-.18)],col,ridges*3,wave=lambda a,_:1+ridge*abs(math.cos(a*ridges/2))**6,sz=1.06,sharp=34).move(0,y+low,.1)
    b=lathe([(r*.97,.08),(r*1.07,.06),(r*1.1,-.1),(r*.98,-.14)],trim,18,sz=1.06).move(0,y+low-.02,.1).bevel(.03)
    return [p,b,lathe([(0,.3),(.14,.26),(.2,.06),(.34,0),(.34,-.1)],trim,10).move(0,y+low+h,.1)]
def neckguard(col,trim,y=Y,rows=3,r=1.45,flare=.34,open=62): # layered bands round the back of the neck
    o=[]
    for k in range(rows):
        def fn(u,v,k=k):
            a=math.radians(open)+u*math.radians(360-2*open);q=r+flare*(k+1.25*v)*.8;return (math.sin(a)*q,y+.3-.42*k-.56*v,-math.cos(a)*q*1.02+.12)
        o.append(sheet(fn,12,1,.1,col if k%2==0 else dark(col,.18)))
        if k==rows-1: o.append(loft([np.array(fn(i/16,1)) for i in range(15)],[.07]*3,trim,sides=4,per=1))
    for s in(-1,1): # turned-back wings at the temples
        o.append(sheet(lambda u,v:(s*(1.32+.75*v),y+.42-.75*u+.25*v,-.62-.35*v*v+.25*u),3,4,.1,trim))
    return o
def hornpair(pts,r,col,tip=None,mat='solid',flat=1,sides=7,**k):
    p=loft(pts,[(r*q,r*q*flat) for q in(1,.82,.52,.015)],col,sides=sides,tip=tip,mat=mat,**k);return [p,p.mirror()]
def crest(col,h=2.6,spread=2.1,w=.34,y=Y+1.0,z=-1.35,mat='solid',inner=.18): # the big blade horns of a war helmet
    o=[]
    for s in(-1,1):
        a=spline([(s*.12,0),(s*spread*.62,h*.22),(s*spread,h*.62),(s*spread*.86,h)],6);n=len(a);T=np.gradient(a,axis=0);N=np.stack([-T[:,1],T[:,0]],1)/np.linalg.norm(T,axis=1)[:,None]
        k=np.array([w*(1-(i/(n-1))**2.2) for i in range(n)]);out=np.vstack([a+N*k[:,None],(a-N*k[:,None]*.8)[::-1]]);n2=len(out)
        V=[(x,y_,-.07) for x,y_ in out]+[(x,y_,.07) for x,y_ in out]+[(x,y_,-.2) for x,y_ in a]
        F=[(i,(i+1)%n2,(i+1)%n2+n2,i+n2) for i in range(n2)]+[tuple(range(n2,2*n2))]
        m=2*n2
        for i in range(n-1): F+=[(i,i+1,m+i+1,m+i),(n2-1-i,m+i,m+i+1,n2-2-i)]
        o.append(Piece(V,F,col,mat,28).fix().move(0,y,z).rot(-10,0,0,at=(0,y,z)))
    return o
def lock(pts,w,col,tip=None,flat=.5,**k): return loft(pts,[(w*q,w*q*flat) for q in(.55,1,.85,.5,.01)],col,sides=6,e=1.4,tip=tip,sharp=34,**k) # a lock of hair

# cloth, hair, nature ------------------------------------------------------------------------------------------------
def sleeve(col,trim,x=2.8,y=9.2,z=0,wide=1.25,long=3.3,low=1.2): # a wide kimono sleeve hanging from the elbow, right side
    e=y-2.6
    def fn(u,v): a=u*2*pi*.9999;w=lerpk([(0,.72),(1,wide)],v);d=lerpk([(0,.72),(1,wide*.72)],v);return (x+math.sin(a)*w*.72,e+.5-long*.72*v-low*v*max(0,-math.cos(a))**1.5,z-math.cos(a)*d+.35*v)
    p=sheet(fn,14,3,.09,col).shade(1,.8,1.1);return [p,loft([np.array(fn(i/14,1)) for i in range(15)],[.09]*3,trim,sides=4,per=1,caps=False)]
def drape(a,b,c,d,n=6,m=6,sag=.3,col=CLOTH,thick=.08,fold=.08,folds=3): # cloth between four corners
    a,b,c,d=(np.array(q,float) for q in(a,b,c,d))
    return sheet(lambda u,v:tuple((a*(1-u)+b*u)*(1-v)+(d*(1-u)+c*u)*v+np.array([0,-sag*4*u*(1-u)*(1-v*.5),fold*math.sin(u*folds*2*pi)*(.3+v)])),n,m,thick,col)
def feather(L,w,col,tip=None,bend=.25,mat='solid'): # grows along +y, flat in z
    n=6;V=[];F=[];C=[]
    for i in range(n+1):
        t=i/n;k=w*(math.sin(min(1,t*1.5+.15)*pi/2))*(1-max(0,t-.62)/.38)**.8+.01;z=bend*t*t*L*.5
        for x,dz in((-k,.05),(0,-.07),(k,.05),(0,.09)): V.append((x+.12*w*math.sin(t*9),t*L-abs(x)*.55*(t>.2),z+dz));C.append(mix(col,tip or col,t**1.5) if dz!=-.07 else light(mix(col,tip or col,t),.15))
    F=[(i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j) for i in range(n) for j in range(4)]+[(3,2,1,0),(n*4,n*4+1,n*4+2,n*4+3)]
    p=Piece(V,F,mat=mat,sharp=28);p.C=np.array(C);return p.fix()
def leaf(L,w,col,mat='solid',bend=.3,point=1.0,ridge=.12): # a pointed leaf or petal along +y with a middle vein
    n=6;V=[];F=[]
    for i in range(n+1):
        t=i/n;k=w*math.sin(pi*min(1,t**.75))**.9*(1 if point else 1)+.012;z=bend*L*.35*math.sin(t*pi*.8)
        V+=[(-k,t*L,-z),(0,t*L,-z-ridge*(1-t)),(k,t*L,-z),(0,t*L,-z+.07)]
    F=[(i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j) for i in range(n) for j in range(4)]+[(3,2,1,0),(n*4,n*4+1,n*4+2,n*4+3)]
    return Piece(V,F,col,mat,26).fix().shade(1,.72,1.18)
def fan(make,n,a0,a1,at,axis='z',tiltx=0,**k): # copies turned round a point
    o=[]
    for i in range(n):
        t=i/(n-1) if n>1 else .5;p=make(i,t);a=a0+(a1-a0)*t;o.append(p.rot(tiltx,0,0).rot(**{axis:a}).move(*at))
    return o
def rock(r,col,seed=1,tris=60,sq=(1,1,1),jag=.28): # a broken stone with flat faces
    rnd=random.Random(seed);b=bmesh.new()
    for i in range(26):
        z=rnd.uniform(-1,1);a=rnd.uniform(0,2*pi);q=math.sqrt(1-z*z);k=1-jag*rnd.random();b.verts.new((math.cos(a)*q*r*k*sq[0],z*r*k*sq[1],math.sin(a)*q*r*k*sq[2]))
    h=bmesh.ops.convex_hull(b,input=b.verts);bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS');bmesh.ops.dissolve_limit(b,angle_limit=math.radians(16),verts=b.verts,edges=b.edges);b.verts.index_update()
    p=Piece([v.co[:] for v in b.verts],[tuple(v.index for v in f.verts) for f in b.faces],col,sharp=10);b.free();return p.bevel(r*.05,20,1.25)
def halo(at,r,col,rays=12,ray=.9,w=.16,mat='glow',tilt=0,inner=.12,alt=.6):
    o=[];n=36;V=[];F=[]
    for i in range(n):
        a=i/n*2*pi
        for q,z in((r-inner,0),(r,-.09),(r+inner,0),(r,.09)): V.append((math.sin(a)*q,math.cos(a)*q,z))
    F=[(i*4+j,i*4+(j+1)%4,((i+1)%n)*4+(j+1)%4,((i+1)%n)*4+j) for i in range(n) for j in range(4)];o.append(Piece(V,F,col,mat,30).fix())
    for i in range(rays): L=ray*(1 if i%2==0 else alt);o.append(slab([(-w,0),(0,-.1),(w,0),(0,L)],.08,col,mat,ridge=.07,hole=(0,L*.3)).move(0,r+inner*1.2,0).rot(0,0,360*i/rays))
    return [p.rot(tilt,0,0).move(*at) for p in o]
def beads(n,rx,rz,at,r,cols,front=0,drop=.35): return [lathe([(0,r),(r*.72,r*.7),(r,0),(r*.72,-r*.7),(0,-r)],cols[i%len(cols)],8,sharp=50).move(at[0]+math.sin(i/n*2*pi)*rx,at[1]-drop*(1+math.cos(i/n*2*pi)),at[2]-math.cos(i/n*2*pi)*rz) for i in range(n)]
def curl(c,r,w,col,turns=1.4,a0=0,s=1,mat='solid',flat=.6,tip=None): # a wave crest rolling up, in the xy plane
    pts=[(c[0]+s*math.cos(a0+t*turns*2*pi)*r*(1-.78*t),c[1]+math.sin(a0+t*turns*2*pi)*r*(1-.78*t),c[2]) for t in np.linspace(0,1,9)]
    return loft(pts,[(w*k,w*k*flat) for k in(1,.95,.8,.55,.2)],col,sides=6,per=2,up=(0,0,1),mat=mat,tip=tip)
def scales(fn,rows,cols,w,L,col,trim,tiltout=0): # overlapping scales on a surface fn(u,v)->(point, yaw)
    o=[]
    for r in range(rows):
        for c in range(cols):
            u=(c+.5*(r%2))/(cols-1+.5*1);p,yaw=fn(min(1,u),r/max(1,rows-1));o.append(slab([(-w,0),(w,0),(w*.95,-L*.55),(0,-L),(-w*.95,-L*.55)],.09,col if (r+c)%3 else mix(col,trim,.45),ridge=.07,hole=(0,-L*.35)).rot(tiltout,0,0).rot(0,yaw,0).move(*p))
    return o

# what each maker's pieces are, and where they are rooted: see soft.py
def _tag(fn,t,root=None):
    def g(*a,**k):
        o=fn(*a,**k)
        for p in (o if isinstance(o,list) else [o]): p.soft(t,root(p,*a,**k) if root else None)
        return o
    g.__name__=fn.__name__;return g
def _hip(p,col,trim,n=7,y=4.75,length=2.2,rx=1.62,rz=1.28,**k): m=(p.V.min(0)+p.V.max(0))/2;a=math.atan2(m[0]/rx,-m[2]/rz);return (math.sin(a)*rx,y,-math.cos(a)*rz)
flame=_tag(flame,'flame');lock=_tag(lock,'hair');feather=_tag(feather,'feather',lambda p,*a,**k:(0,0,0))
banner=_tag(banner,'cloth',lambda p,c,top,length,w,z,*a,**k:(c,top,z));drape=_tag(drape,'cloth',lambda p,a,b,*r,**k:(np.array(a,float)+np.array(b,float))/2)
skirt=_tag(skirt,'skirt',_hip);sleeve=_tag(sleeve,'sleeve',lambda p,col,trim,x=2.8,y=9.2,z=0,**k:(x,y-2.1,z))
def cloth(*ps): # sashes and scarves made by hand
    for p in ps: p.soft('cloth')
    return list(ps) if len(ps)>1 else ps[0]
