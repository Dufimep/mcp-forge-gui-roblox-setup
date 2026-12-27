"""The weapons of the Forge, second make: real blades (flat, hollow, bevel, burning edge), wrapped grips, set stones, chased
guards, cut runes. Same space as gear.py: the fist at the origin, pointing up, edge to the front (-z), flat sides to +-x."""
from kit import *
from wild import star
O=(0,0,0);A=np.array
IRON=rgb(74,78,96);SILVER=rgb(206,216,232);GOLD2=rgb(246,196,86);DGOLD=rgb(176,116,44);LEATH=rgb(92,58,44);INK2=rgb(30,28,46);PEARL=rgb(250,246,255)
METAL='Metal'
def make(name,*ps):
    f=Figure(name,None);f.folder='Gear';f.joint('Body',(0,0,0));S=[];M=[]
    def flat(q):
        for x in q:
            if isinstance(x,(list,tuple)): flat(x)
            elif x is not None: (M if getattr(x,'metal',False) else S).append(x)
    flat(ps);f.add('Body',*S);f.add('Body',*M,name=METAL) if M else None;return f
def me(x): # these pieces are polished metal: they get a mesh of their own, with a little reflection in the game
    for p in (x if isinstance(x,(list,tuple)) else [x]):
        if isinstance(p,(list,tuple)): me(p)
        elif p.mat=='solid': p.metal=True
    return x
# blades ---------------------------------------------------------------------------------------------------------------
SINGLE=([(-1,.0),(-.97,.72),(-.80,1),(-.62,1),(-.55,.50),(-.22,.50),(-.15,1),(.22,.96),(.93,.12)],['back','flat','flat','lip','hollow','lip','flat','bevel'])
DOUBLE=([(-.93,.12),(-.52,.92),(-.26,1),(-.19,.52),(.19,.52),(.26,1),(.52,.92),(.93,.12)],['bevel','flat','lip','hollow','lip','flat','bevel'])
RIDGE=([(-.93,.12),(-.45,.70),(-.40,.78),(0,1.25),(.40,.78),(.45,.70),(.93,.12)],['bevel','lip','flat2','flat','lip','bevel'])
def frame(L,y0,curve,n):
    c=A([(y0+L*t,curve(t)) for t in np.linspace(0,1,n+1)]);T=np.gradient(c,axis=0);T/=np.linalg.norm(T,axis=1)[:,None];return c,np.stack([T[:,1],-T[:,0]],1) # points (y,z), direction to the edge
def blade(L,y0,front,back,curve=lambda t:0,th=.16,sec=SINGLE,cols=None,n=30,edge=None,ew=.16,wave=None,seed=1,rough=.05,both=False,thin=None,xo=0):
    """front/back: width before and behind the middle line at t. cols: colour of every zone. edge: colour of the burning edge"""
    c,N=frame(L,y0,curve,n);S,Z=sec;g=random.Random(seed);ts=np.linspace(0,1,n+1);w0=max(front(.4)+back(.4),.05);cols=dict(cols);cols.setdefault('back',dark(cols['flat'],.35));cols.setdefault('lip',light(cols['flat'],.35));cols.setdefault('hollow',dark(cols['flat'],.5));cols.setdefault('bevel',light(cols['flat'],.45));cols.setdefault('flat2',dark(cols['flat'],.16))
    br=[1+rough*(g.random()*2-1) for _ in ts];P=np.zeros((n+1,len(S),3))
    for i,t in enumerate(ts):
        f,b=front(t),back(t);k=min(1,(f+b)/w0*1.5)*(thin(t) if thin else 1)
        for j,(s,h) in enumerate(S):
            q=s
            if wave and 0<s<.6: q=s+wave(t)
            d=q*(f if q>0 else b);P[i,j]=(h*th*k,*(c[i]+N[i]*d))
    out=[]
    for z in range(len(S)-1):
        col=A(cols[Z[z]],float)
        for sg in(1,-1):
            V=P[:,z:z+2].reshape(-1,3)*[sg,1,1]+[xo,0,0];F=[(i*2,i*2+1,i*2+3,i*2+2) for i in range(n)]
            a=V[F[n//3][1]]-V[F[n//3][0]];b_=V[F[n//3][2]]-V[F[n//3][0]]
            if np.cross(a,b_)[0]*sg<0: F=[f[::-1] for f in F]
            p=Piece(V,F,tuple(col),sharp=24);p.C=A([np.clip(col*(.80+.30*ts[k//2])*br[k//2],0,1) for k in range(len(V))]);out.append(p)
    # the back of the blade is closed where the section does not run out to nothing
    me(out)
    if edge is not None:
        for sd in((1,-1) if both else (1,)):
            V=[];w=front if sd>0 else back
            for i,t in enumerate(ts):
                f=w(t);k=min(1,(front(t)+back(t))/w0*1.5);e=ew*min(1,f/max(1e-3,w(.4))*1.6)
                for d,x in((f+e*.55,0),(f-e,th*.52*k),(f-e,-th*.52*k)): V.append((x+xo,*(c[i]+N[i]*d*sd)))
            F=[(i*3+j,i*3+(j+1)%3,(i+1)*3+(j+1)%3,(i+1)*3+j) for i in range(n) for j in range(3)]+[(0,1,2),(n*3,n*3+1,n*3+2)];out.append(Piece(V,F,edge,'glow').fix())
    return out
def wtip(w,at=.84,p=.72,root=1,belly=0,flare=0): # a width that runs out to a point
    return lambda t:w*(root+(1-root)*min(1,t*7))*(1+belly*math.sin(t*pi)+flare*t*t)*(1 if t<at else max(.012,1-(t-at)/(1-at))**p)
def at(L,y0,curve,t,s=0): # a place on the middle line: (y, z), s towards the edge
    e=.01;d=A((L*2*e,curve(min(1,t+e))-curve(max(0,t-e))));d/=np.linalg.norm(d);return (y0+L*t+d[1]*s,curve(t)-d[0]*s)
# cut runes, drawn right through so that both flats show them -------------------------------------------------------------
GLYPH=[[[(-.5,-1),(-.5,1)],[(-.5,.2),(.5,.9)],[(-.5,-.2),(.4,-.6)]],[[(0,-1),(0,1)],[(-.6,.3),(0,-.2),(.6,.3)]],[[(-.5,-1),(.5,0),(-.5,1)],[(.45,-.9),(.45,-.4)]],[[(-.55,-.7),(-.55,.7),(.55,-.7),(.55,.7)]],[[(0,-1),(.55,-.3),(0,.4),(-.55,-.3),(0,-1)],[(0,.4),(0,1)]],[[(-.5,1),(0,.2),(.5,1)],[(0,.2),(0,-1)],[(-.4,-.6),(.4,-.6)]]]
def stroke(pts,w,d,col,mat='glow'): # a flat line of width w in the yz plane, thick d in x; pts (z, y)
    o=[];P=A(pts,float)
    for a,b in zip(P[:-1],P[1:]):
        t=b-a;l=np.linalg.norm(t);t/=l;m=A((-t[1],t[0]))*w/2;a=a-t*w*.3;b=b+t*w*.3
        V=[(x,q[1],q[0]) for x in(-d/2,d/2) for q in(a-m,b-m,b+m,a+m)];o.append(Piece(V,[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],col,mat).fix())
    return o
def rune(k,y,z,s,d,col,w=.055): return [p for l in GLYPH[k%len(GLYPH)] for p in stroke([(z+a*s*.62,y+b*s) for a,b in l],w,d,col)]
def crackline(pts,w,d,col): # a crack that narrows to both ends
    o=[];n=len(pts)
    for i in range(n-1): k=1-abs((i+.5)/(n-1)-.4)*1.3;o+=stroke(pts[i:i+2],max(.02,w*k),d,col)
    return o
# grips -----------------------------------------------------------------------------------------------------------------
def helix(r,rz,lo,hi,turns,w,h,col,a0=0,s=1,n=None,at_=(0,0)):
    n=n or int(abs(turns)*12);V=[]
    for i in range(n+1):
        t=i/n;a=a0+s*t*turns*2*pi;y=lo+(hi-lo)*t;pitch=(hi-lo)/turns/(2*pi*r);q=1/math.hypot(1,pitch)
        for dw,dr in((-w/2,0),(-w/2*.7,h),(w/2*.7,h),(w/2,0)): aa=a-s*dw*pitch*q/r;V.append((at_[0]+math.sin(aa)*(r+dr),y+dw*q,at_[1]-math.cos(aa)*(rz+dr)))
    F=[(i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j) for i in range(n) for j in range(4)]+[(0,1,2,3),(n*4,n*4+1,n*4+2,n*4+3)];return Piece(V,F,col,sharp=50).fix()
def wrap(lo,hi,core,band,r=.2,rz=.27,turns=None,swell=.02): # a grip wound crosswise: diamonds of the skin below show through
    t=turns or (hi-lo)*1.25;o=[tube(lambda a,q:(math.sin(a)*(r+swell*math.sin(q*pi)),lo+(hi-lo)*q,-math.cos(a)*(rz+swell*math.sin(q*pi))),10,4,core,sharp=60)]
    return o+[helix(r+.012,rz+.012,lo+.05,hi-.05,t,.2,.055,band,a0,s) for s in(1,-1) for a0 in(0,)]
def cord(lo,hi,col,r=.2,rz=.2,n=None): # wound round and round
    n=n or int((hi-lo)/.13);return tube(lambda a,q:(math.sin(a)*(r+.03*abs(math.sin(q*n*pi))),lo+(hi-lo)*q,-math.cos(a)*(rz+.03*abs(math.sin(q*n*pi)))),9,n*2,col,sharp=70)
def rings(ys,r,col,h=.13,rz=None,k=1.32,n=12): return me([lathe([(r,h),(r*k*.94,h*.8),(r*k,h*.3),(r*k,-h*.3),(r*k*.94,-h*.8),(r,-h)],col,n,sz=(rz or r)/r,sharp=26).move(0,y,0) for y in ys])
def pommel(y,r,col,stone=None,n=10): # a turned cap, a stone under it
    o=me([lathe([(r*.8,.22),(r*1.25,.14),(r*1.32,.02),(r*.92,-.06),(r*1.1,-.16),(r*1.42,-.30),(r*1.1,-.50),(r*.45,-.62),(0,-.62)],col,n,sharp=26).move(0,y,0)])
    return o+([lathe([(0,.1),(r*.62,.06),(r*.5,-.18),(0,-.40)],stone,6,mat='glow',sharp=8).move(0,y-.60,0)] if stone else [])
def shaft(lo,hi,r,col,trim,wrapc=None,n=9,spike=1.0,grain=None):
    """a pole: the wood, metal rings with a groove, leather where the hands go, a finned foot"""
    g=random.Random(5);p=tube(lambda a,q:(math.sin(a)*r*(1+.05*math.sin(q*31+a*2)*(1 if grain else 0)),lo+(hi-lo)*q,-math.cos(a)*r*(1+.05*math.cos(q*27+a*3)*(1 if grain else 0))),n,12,col,sharp=60);p.paint(lambda v,c:mix(c,dark(c,.4),.5*(math.sin(v[1]*2.1+v[0]*20)*.5+.5)))
    o=[p]
    if wrapc: o+=[cord(-1.15,1.1,wrapc,r*1.12,r*1.12)]+rings((-1.22,1.17),r*1.12,trim,.09)
    o+=rings((lo+.1,lo+.42,hi-.12,hi-.46),r,trim,.12)+me([tube(lambda a,q:(math.sin(a)*r*(1.13+.09*abs(math.sin(q*pi*2))),hi-1.35+.75*q,-math.cos(a)*r*(1.13+.09*abs(math.sin(q*pi*2)))),n,6,trim,sharp=30)])
    f=me([lathe([(r*1.1,.1),(r*1.9,-.12),(r*1.7,-.28),(r*1.15,-.36),(r*1.35,-.6),(r*.7,-1.15*spike),(0,-1.7*spike)],trim,6,sharp=14).move(0,lo,0)])
    return o+f+me([slab([(r*.8,-.2),(r*2.5,-.55),(r*.7,-1.15)],.07,light(trim,.2)).rot(0,90*k+45,0).move(0,lo,0) for k in range(4)])
# stones and settings ------------------------------------------------------------------------------------------------------
def stone(c,r,col,sides=8,depth=.55): # a cut stone that looks to +x
    return lathe([(0,r*depth),(r*.55,r*depth*.92),(r,r*.12),(r*.86,-r*.25),(0,-r*.3)],col,sides,mat='glow',sharp=8).rot(0,0,-90).move(*c)
def setting(y,z,r,col,trim,x=.18,sides=8,claws=4,both=True): # a stone in a collar with claws, on both flats
    o=[]
    for s in((1,-1) if both else (1,)):
        q=[me(lathe([(r*1.06,-.12),(r*1.42,-.06),(r*1.46,.06),(r*1.2,.15),(r*.98,.10),(r*.98,-.10)],trim,16,sharp=26).rot(0,0,-90)),stone((.02,0,0),r,col,sides)]
        for k in range(claws): a=(k+.5)/claws*2*pi;q.append(me(horn([(.02,math.cos(a)*r*1.3,math.sin(a)*r*1.3),(.20,math.cos(a)*r*1.12,math.sin(a)*r*1.12),(.26,math.cos(a)*r*.78,math.sin(a)*r*.78)],[r*.17,r*.15,r*.05],light(trim,.25),sides=5,per=2)))
        o+=[p.scale(s,1,1).move(s*x,y,z) for p in q]
    return o
def scrolls(y,z,r,col,x,w=.05,s=1,up=1): # a chased curl on the flats
    o=[]
    for sx in(1,-1): pts=[(sx*x,y+up*math.sin(a)*q,z+s*math.cos(a)*q) for a,q in((k*.62,r*(1-.085*k)) for k in range(11))];o.append(me(loft(pts,[(w*k,w*k) for k in(.3,1,1,.9,.6)],col,sides=5,per=1)))
    return o
def quillon(pts,r,col,tip=None,flat=.72,sides=7,**k): # one arm of a guard, mirrored to the back; pts (y, z) with z forward negative
    P=[(0,a,b) for a,b in pts];return me(loft(P,[(q*flat,q) for q in r],col,sides=sides,e=1.7,up=(0,1,0),tip=tip,sharp=30,**k))
def plate(outline,d,col,bev=.05,hi=1.35,hole=None,ridge=0): # a shape in the (z, y) plane, thick in x, chamfered
    p=slab([(-a,b) for a,b in outline],d,col,ridge=ridge,hole=None if hole is None else (-hole[0],hole[1]))
    if bev: p.bevel(bev,24,hi)
    return p.rot(0,90,0)
def ring_(R,w,d,col,n=28,mat='solid',notch=None): # a flat ring that looks to +-x
    V=[];F=[];m=8
    for i in range(n):
        a=i/n*2*pi;k=1+(notch(a) if notch else 0)
        for q,x in((R-w,d*.6),(R-w*.55,d),(R+w*.55,d),(R+w*k,d*.55),(R+w*k,-d*.55),(R+w*.55,-d),(R-w*.55,-d),(R-w,-d*.6)): V.append((x/2,math.cos(a)*q,math.sin(a)*q))
    F=[(i*m+j,i*m+(j+1)%m,((i+1)%n)*m+(j+1)%m,((i+1)%n)*m+j) for i in range(n) for j in range(m)];return Piece(V,F,col,mat,26).fix()
def tassel(at_,c1,c2,trim,s=1,L=2.0,w=.2): # cord, knot, a bead, and threads that end apart
    x,y,z=at_;a=A((x,y,z));k=A((x+s*.26,y-L*.34,z+.34));o=[loft([a,(x+s*.16,y-L*.14,z+.24),k],[.05]*3,c1,sides=5,per=4),lathe([(0,.16),(.13,.09),(.15,0),(.13,-.09),(0,-.16)],trim,8).move(*k),lathe([(0,.1),(.15,.02),(.2,-.12),(.17,-.24)],c2,8).move(k[0],k[1]-.2,k[2])]
    for i in range(5): q=(i-2)*.09;o.append(loft([(k[0]+q*.6,k[1]-.38,k[2]+.02*i),(k[0]+q*1.4+s*.05,k[1]-.38-L*.24,k[2]+.08),(k[0]+q*2.2+s*.16,k[1]-.38-L*(.44+.05*(i%2)),k[2]+.2)],[(w*.34,.045),(w*.38,.045),(.02,.02)],mix(c1,c2,i/4),sides=5,per=3))
    return o
def sash(at_,c,s=1,L=2.4,w=.24,edge=None,n=9): # a strip of cloth with a coloured hem
    x,y,z=at_;f=lambda v:A((x+s*(.55*math.sin(v*2.4)*.8+.2*v),y-L*v,z+.34*math.sin(v*2.0)+.42*v*v));o=[]
    def q(u,v): p=f(v);k=w*(1-.25*v)*(1 if v<.86 else 1);return tuple(p+A(((u-.5)*2*k*.35,-(abs(u-.5)*2-1)*-.22*(v>.93)*1.0,(u-.5)*2*k)))
    o.append(sheet(q,3,n,.05,c,sharp=60).shade(1,.7,1.12))
    if edge: o+=[loft([A(q(e,i/n))+[0,0,(.012 if e else -.012)] for i in range(n+1)],[.035]*2,edge,sides=4,per=1) for e in(0,1)]
    return o
def rivets(pts,col,r=.07): return me([lathe([(0,r),(r*.75,r*.62),(r,0)],col,6,sharp=60).rot(0,0,-90 if x>0 else 90).move(x,y,z) for x,y,z in pts])
def crystal(L,r,col,at_=(0,0,0),rot=(0,0,0),sides=6,foot=.35): return lathe([(0,L),(r*.72,L*.70),(r,L*.12),(r*.5,-foot*L*.4),(0,-foot*L*.6)],col,sides,mat='glow',sharp=6).rot(*rot).move(*at_)
def chain(pts,r,col,w=.045): # links along a line, every other one turned
    c=spline(pts,6);l=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(c,axis=0),axis=1))]);n=max(2,int(l[-1]/(r*1.45)));o=[]
    for i in range(n+1):
        q=l[-1]*i/n;p=A([np.interp(q,l,c[:,k]) for k in range(3)]);p2=A([np.interp(min(l[-1],q+.05),l,c[:,k]) for k in range(3)])-A([np.interp(max(0,q-.05),l,c[:,k]) for k in range(3)]);T=p2/np.linalg.norm(p2);U=np.cross(T,(1,0,0) if i%2 else (0,0,1));U/=np.linalg.norm(U)+1e-9
        o.append(me(loft([p+T*math.cos(a)*r+U*math.sin(a)*r*.62 for a in np.linspace(0,2*pi,9)],[w,w],col,sides=4,per=1,caps=False)))
    return o
def facet(out,c,d0,d1,cols,seed=1,mid=.58): # a plate of broken ice: an outline, a jagged ring inside it, a ridge in the middle; (z forward positive, y)
    g=random.Random(seed);n=len(out);O_=A(out,float);c=A(c,float)
    if sum(O_[i][0]*O_[(i+1)%n][1]-O_[(i+1)%n][0]*O_[i][1] for i in range(n))<0: O_=O_[::-1]
    M=A([c+(p-c)*(mid*(.78+.44*g.random())) for p in O_]);V=[];F=[];K=[];C=[]
    for sg in(1,-1):
        o=len(V);V+=[(sg*.05,p[1],-p[0]) for p in O_]+[(sg*(d0*(.75+.5*g.random())),p[1],-p[0]) for p in M]+[(sg*d1,c[1],-c[0])]
        for i in range(n):
            j=(i+1)%n
            for f in((i,j,n+i),(j,n+j,n+i),(n+i,n+j,2*n)): F.append(tuple(o+q for q in (f if sg>0 else f[::-1])));K.append(.82+.36*g.random())
        C+=[cols[0]]*n+[mix(cols[1],cols[0],.35*g.random()) for _ in M]+[cols[2]]
    for i in range(n): j=(i+1)%n;F.append((i,2*n+1+i,2*n+1+j,j));K.append(1)
    P=Piece(V,F,(1,1,1),sharp=4);P.C=A(C,float);P.K=A(K);b=P.V[list(P.F[0])];return P
def shell(R,w,d,col,a0,a1,mat='solid',n=22): # part of a flat ring that looks to +-x
    return loft([(0,math.cos(a)*R,math.sin(a)*R) for a in np.linspace(a0,a1,n)],[(d,w)]*3,col,sides=6,e=1.6,per=1,up=(1,0,0),mat=mat)
def ball(r,col,at_=(0,0,0),mat='solid',n=11): return lathe([(0,r),(r*.5,r*.87),(r*.87,r*.5),(r,0),(r*.87,-r*.5),(r*.5,-r*.87),(0,-r)],col,n,mat=mat,sharp=70).move(*at_)
# the weapons --------------------------------------------------------------------------------------------------------------
def w1(): # Greenwood Spear: living bamboo, a leaf of jade steel, a vine that will not let go
    G,D,B=rgb(150,246,120),rgb(46,104,58),rgb(132,172,78);y1=5.4;o=[]
    p=tube(lambda a,q:(lambda y,n:(math.sin(a)*n,y,-math.cos(a)*n))(-4.3+(y1+4.3)*q,.165*(1+.32*gauss((-4.3+(y1+4.3)*q)%1.62,.81,.09))),10,48,B,sharp=60);p.paint(lambda v,c:mix(c,rgb(214,226,140) if abs(v[1]%1.62-.81)<.1 else rgb(74,124,60),.75 if abs(v[1]%1.62-.81)<.1 else .55*(.5+.5*math.sin(v[1]*1.3+1))));o.append(p)
    o+=[cord(-1.0,1.0,rgb(70,46,40),.205,.205)]+rings((-1.06,1.06),.2,GOLD2,.09)+rings((y1-.1,y1-.42),.19,GOLD2,.13)+me([lathe([(.2,.1),(.34,-.1),(.3,-.3),(.2,-.38),(.24,-.6),(.0,-1.35)],GOLD2,6,sharp=14).move(0,-4.25,0)])
    f=wtip(.62,.30,.80,.34,.0);o+=blade(4.4,y1+.2,f,f,th=.15,sec=RIDGE,cols=dict(flat=rgb(196,224,206),flat2=rgb(120,170,140),bevel=rgb(232,250,236),lip=rgb(96,150,118)),edge=G,ew=.10,both=True,n=26)
    o+=[loft([(0,y1+.9,0),(0,y1+2.4,0),(0,y1+3.7,0)],[(.05,.25),(.045,.22),(.01,.1)],G,sides=6,per=3,mat='glow',up=(0,0,1))]+[q for i in range(4) for s in(-1,1) for q in stroke([(0,y1+1.25+.55*i),(s*(.36-.05*i),y1+1.62+.55*i)],.05,.34,G)]
    for s in(-1,1): # two leaves of gold that hold the blade, and a pair of hooks
        o+=[quillon([(y1-.05,s*.12),(y1+.30,s*.72),(y1+.95,s*1.02),(y1+1.75,s*.86)],(.2,.2,.14,.02),GOLD2,light(GOLD2,.5)),quillon([(y1+.1,s*.12),(y1-.2,s*.62),(y1-.05,s*1.08),(y1+.28,s*1.16)],(.13,.13,.09,.02),DGOLD,GOLD2)]
        o+=scrolls(y1+.12,s*.34,.17,GOLD2,.17,.045,s)
    o+=setting(y1+.42,0,.24,G,GOLD2,.10)
    v=[(math.sin(t*9+1)*(.25+.05*math.sin(t*5)),-3.4+t*8.2,-math.cos(t*9+1)*(.25+.05*math.sin(t*5))) for t in np.linspace(.42,1,20)];o+=[loft(v,[.07,.06,.055,.02],D,sides=5,per=1)]
    for k,i in enumerate(range(1,19,2)): x,y,z=v[i];a=math.degrees(math.atan2(x,-z));o.append(leaf(.72-.02*k,.21,mix(D,G,.2+.07*k),bend=.6).rot(28,0,0).rot(0,0,0).rot(-55,-a+180,0).move(x,y,z))
    return make('w1',o,tassel((.12,y1-.3,.12),rgb(226,60,60),rgb(255,214,120),GOLD2,1,2.3))
def w2(): # Cinderfang Odachi: cooled lava that is still burning inside
    R,Y_=rgb(255,92,34),rgb(255,196,84);K=rgb(54,44,54);L,y0=9.2,1.5;cv=lambda t:-1.7*t*t;g=random.Random(4)
    fr=wtip(.62,.84,.62,.8,.12);bk=lambda t:wtip(.52,.86,.8,.9,.1)(t)*(1+.62*max(0,(1-((t*5.2)%1))**2-.1)*(.12<t<.86))
    o=blade(L,y0,fr,bk,cv,.19,cols=dict(flat=K,hollow=rgb(112,28,20),lip=rgb(130,84,72),bevel=rgb(150,120,122),back=rgb(36,30,40)),edge=R,ew=.17,n=52,rough=.16)
    for k,(t0,s0) in enumerate(((.10,.10),(.24,-.10),(.40,.12),(.55,-.06),(.70,.06))): # fire in the hollow, and cracks that run to the edge
        P=[];
        for i in range(6): y,z=at(L,y0,cv,t0+.022*i+.012*g.random(),s0+.16*(g.random()*2-1)-.13);P.append((z*1,y))
        P=[(z,y) for z,y in P];o+=crackline(P,.15,.42,Y_ if k==2 else R);a=P[2+k%2];o+=crackline([a,(a[0]-.22,a[1]+.24),(a[0]-.30,a[1]+.52),(a[0]-.5,a[1]+.66)],.09,.42,R)
    o+=wrap(-2.5,.95,rgb(60,22,24),rgb(196,52,36),.21,.28)+pommel(-2.55,.22,rgb(96,82,92),Y_)+rings((.98,),.24,rgb(150,110,96),.1,.31)
    o+=[me(lathe([(.30,.62),(.38,.5),(.34,.0),(.42,-.14),(.3,-.2)],rgb(150,96,70),8,sx=.72,sz=1.5,sharp=20).move(0,1.32,-.02))]
    for s in(-1,1): o+=[quillon([(1.18,s*.2),(1.12,s*.85),(1.5,s*1.42),(2.35,s*1.62)],(.30,.27,.2,.015),rgb(70,58,70),Y_),quillon([(1.1,s*.3),(.78,s*.8),(.36,s*1.05)],(.2,.15,.012),rgb(70,58,70),R),*rings((),.1,K)]
    o+=setting(1.3,0,.28,R,GOLD2,.24,6);return make('w2',o,chain([(0,-3.0,.05),(.2,-3.5,.3),(.42,-4.1,.42)],.12,rgb(120,100,104)),crystal(.62,.17,R,(.44,-4.35,.44),(180,0,0),5),sash((-.05,-2.7,.12),rgb(140,30,26),-1,2.2,.2,Y_))
def w3(): # Squall Katana: a cloud line along the edge and a storm in the guard
    C,Y_=rgb(116,228,255),rgb(255,240,140);S=rgb(150,176,214);L,y0=8.7,1.45;cv=lambda t:-1.25*t**1.8
    fr=lambda t:.30*(1 if t<.90 else (1-(t-.90)/.10)**.75+.012);bk=lambda t:.24*(1 if t<.87 else max(.02,1-(t-.87)/.13)**.6)
    sec=([(-1,.55),(-.72,1),(-.3,1),(-.2,.72),(.02,.72),(.10,1),(.38,.86),(.93,.1)],['back','flat','lip','hollow','lip','flat','bevel'])
    o=blade(L,y0,fr,bk,cv,.105,sec,dict(flat=S,hollow=rgb(66,92,150),lip=rgb(214,230,250),bevel=rgb(236,246,255),back=rgb(96,116,160)),edge=C,ew=.055,n=44,wave=lambda t:.09*math.sin(t*46)+.05*math.sin(t*81+1),rough=.03)
    for i in range(3): y,z=at(L,y0,cv,.14+.17*i,.02);o+=[p for q in [[(.10,.62),(-.06,.14),(.07,.10),(-.10,-.55)]] for p in stroke([(z+a*1.0,y+b) for a,b in q],.075,.25,Y_ if i%2==0 else C)]
    o+=me([lathe([(.17,.55),(.21,.48),(.2,.0),(.25,-.06)],GOLD2,8,sx=.62,sz=1.7,sharp=20).move(0,1.28,.02)])
    # a round guard, cut through like clouds, with a rim of small beads
    o+=[p.rot(0,0,90).move(0,1.16,0) for p in me([ring_(.80,.10,.20,GOLD2,30),ring_(.34,.12,.17,rgb(58,72,118),16)])]+me([loft([(math.sin(b)*.40,1.16,math.cos(b)*.40),(math.sin(b+.42)*.60,1.16,math.cos(b+.42)*.60),(math.sin(b+.25)*.78,1.16,math.cos(b+.25)*.78)],[(.05,.07)]*3,rgb(170,196,236),sides=5,per=3) for b in np.linspace(0,2*pi,9)[:-1]])
    o+=wrap(-2.25,1.0,rgb(226,232,246),rgb(36,56,118),.17,.24,4.4)+rings((-2.25,1.0),.19,GOLD2,.09,.26)+me([lathe([(.19,.1),(.25,0),(.24,-.28),(.12,-.42),(0,-.44)],GOLD2,10,sz=1.35,sharp=26).move(0,-2.3,0)])
    for s in(1,-1): o+=[feather(1.5-.24*i,.24,rgb(236,246,255),C,bend=.3).rot(0,90,0).rot(s*(152-24*i),0,0).move(s*.10,1.05,.42) for i in range(3)]
    return make('w3',o,tassel((.02,-2.6,.12),C,rgb(240,248,255),GOLD2,1,2.1,.17))
def w4(): # Moonpetal Bow: moonwood, a crescent for a sight, a branch that still blooms
    P,L,D=rgb(255,182,222),rgb(150,118,226),rgb(74,52,140);M=rgb(255,244,206);o=[]
    for s in(-1,1):
        p=[(0,s*.55,-.30),(0,s*1.5,-1.05),(0,s*3.0,-1.55),(0,s*4.5,-1.05),(0,s*5.5,.02),(0,s*6.1,-.05),(0,s*6.55,-.75)]
        o+=[loft(p,[(.32,.20),(.36,.22),(.34,.19),(.27,.15),(.19,.12),(.14,.10),(.02,.02)],L,sides=8,e=2.6,up=(1,0,0),per=4,tip=rgb(236,220,255)),me(loft([A(q)+[0,0,-.24*k] for q,k in zip(p,(1.0,1.1,1.1,.95,.7,.5,.2))],[(.05,.09)]*6+[(.01,.01)],GOLD2,sides=5,up=(1,0,0),per=4)),loft([A(q)+[0,-s*.05,.21*k] for q,k in zip(p[:-1],(1.0,1.1,1.1,.95,.7,.5))],[(.045,.12)]*6,D,sides=5,up=(1,0,0),per=4)]
        for t,(y,z) in enumerate(((1.25,-.92),(3.0,-1.55),(4.7,-.93))): a=(-38,0,42)[t]*s;o+=[me(lathe([(.30,.12),(.37,.08),(.37,-.08),(.30,-.12)],GOLD2,12,sx=.78,sz=1.18,sharp=26).rot(-a,0,0).move(0,s*y,z))]
        for i,(y,z,k,r) in enumerate(((1.9,-1.55,1.0,-60),(2.45,-1.75,.8,-30),(3.6,-1.72,.9,-55),(4.1,-1.55,.65,-20))): # petals and blossoms
            for sd in(-1,1): o.append(leaf(.85*k,.27*k,P,bend=.7).rot(r,0,0).rot(0,sd*48,0).scale(1,s,1).move(sd*.05,s*y,z))
        for (y,z) in((1.55,-1.33),(3.3,-1.84)): o+=[leaf(.34,.17,light(P,.35),bend=.8).rot(-64,0,0).rot(0,0,0).rot(0,72*k,0).rot(-90,0,0).move(0,s*y,z) for k in range(5)]+[lathe([(0,.09),(.08,0),(0,-.09)],Y2,7,mat='glow').move(0,s*y,z-.12)] if (Y2:=rgb(255,236,150)) else []
        o.append(loft([(0,s*5.72,.06),(0,0,.34)],[.028,.028],rgb(240,226,255),sides=4,mat='glow',per=2));o+=[helix(.13,.13,-.22,.22,3,.09,.04,P).move(0,s*5.75,.04)]
    o+=[cord(-.75,.75,D,.25,.30).move(0,0,-.18)]+[q.move(0,0,-.18) for q in rings((-.8,.8),.26,GOLD2,.1,.31)]
    c=[(math.cos(a)*1.15,math.sin(a)*1.15) for a in np.linspace(-2.25,2.25,21)]+[(math.cos(a)*.95-.36,math.sin(a)*.93) for a in np.linspace(1.86,-1.86,19)]
    o+=[slab(c,.18,M,'glow',ridge=0).rot(0,90,0).move(0,0,-1.32),me(loft([(0,math.sin(a)*1.19,-1.32-math.cos(a)*1.19) for a in np.linspace(-2.2,2.2,21)],[(.05,.13)]*3,GOLD2,sides=5,per=1,up=(1,0,0)))]+setting(0,-.92,.20,P,GOLD2,.08)+me([loft([(0,s*.55,-.45),(0,s*.62,-.85),(0,s*.34,-1.05)],[.09,.08,.05],GOLD2,sides=6) for s in(-1,1)])
    return make('w4',o,sash((.05,-.95,-.05),P,1,2.6,.17,rgb(255,236,246)),tassel((-.05,-.95,0),L,P,GOLD2,-1,1.7,.16))
def w5(): # Gatekeeper's Glaive: the key of the cloud gate, sharpened
    C,V=rgb(136,244,228),rgb(255,226,150);W_=rgb(236,240,248);y1=4.4;L=5.4;cv=lambda t:-1.35*t*t+.25*t;o=shaft(-3.9,y1,.17,rgb(222,228,240),GOLD2,rgb(40,86,110))
    fr=lambda t:(.62+.62*math.sin(min(1,t/.62)*pi/2)**1.4)*(1 if t<.62 else max(.012,1-(t-.62)/.38)**.62);bk=lambda t:.42*(1 if t<.8 else max(.02,1-(t-.8)/.2))*(1-.3*t)
    o+=blade(L,y1+.55,fr,bk,cv,.16,sec=([(-1,.55),(-.72,1),(-.35,1),(-.28,.70),(.34,.70),(.40,1),(.52,.94),(.93,.1)],['back','flat','lip','hollow','lip','flat','bevel']),cols=dict(flat=rgb(176,204,216),hollow=rgb(40,98,120),lip=GOLD2,bevel=rgb(214,236,242),back=GOLD2),edge=C,ew=.13,n=34)
    for i in range(4): y,z=at(L,y1+.55,cv,.16+.145*i,-.02);o+=rune(i+1,y,z,.25-.015*i,.27,C,.07)
    # a hook of cloud on the back and a collar like a gate
    o+=[me(loft([(0,y1+1.6,.42),(0,y1+2.1,1.1),(0,y1+2.9,1.35),(0,y1+3.35,.95),(0,y1+3.05,.62),(0,y1+2.75,.82)],[(.09,.26),(.09,.24),(.08,.2),(.07,.15),(.05,.1),(.01,.02)],W_,sides=7,up=(1,0,0),tip=GOLD2)),me(loft([(0,y1+.9,.4),(0,y1+1.05,1.0),(0,y1+.7,1.35),(0,y1+.42,1.1)],[(.08,.2),(.08,.17),(.06,.12),(.01,.02)],W_,sides=7,up=(1,0,0),tip=GOLD2))]
    o+=me([plate([(-.62,-.32),(.62,-.32),(.80,.05),(.55,.42),(.2,.32),(0,.52),(-.2,.32),(-.55,.42),(-.80,.05)],.44,GOLD2,.05).move(0,y1+.35,0),plate([(-.36,-.62),(.36,-.62),(.5,-.3),(-.5,-.3)],.36,DGOLD,.04).move(0,y1+.33,0)])
    o+=[p for s in(1,-1) for p in scrolls(y1+.32,s*.50,.17,light(GOLD2,.35),.24,.04,s)]+setting(y1+.38,0,.27,C,GOLD2,.22,8)
    for k,(z,q) in enumerate(((.95,.34),)): o+=me([ring_(q,.055,.10,GOLD2,20).move(0,y1+.05,z)])
    return make('w5',o,sash((.05,y1-.2,.15),V,1,2.8,.2,C),tassel((-.05,y1-.25,1.0),C,W_,GOLD2,-1,2.0))
def w6(): # Winterback Axe: old ice, fur, and iron that never warms
    C=rgb(136,222,255);I=rgb(170,216,250);F_=rgb(236,236,242);y1=6.2;o=shaft(-4.0,y1,.21,rgb(70,60,78),SILVER,rgb(46,76,130));yc=4.7;g=random.Random(3)
    for s,k in((-1,1.0),(1,.58)): # a blade of layered ice on both sides; the front one bigger
        out=[(.25,1.05),(1.1,1.75),(2.15,2.55),(3.05,2.85),(2.86,2.1),(3.16,1.35),(3.0,.55),(3.3,-.15),(3.0,-.85),(3.12,-1.7),(2.72,-2.35),(1.9,-1.85),(1.0,-1.25),(.25,-.95)]
        q=[(s*a*k,b*k) for a,b in out];e=[(s*a*k*1.035,b*k*1.01) for a,b in out[3:11]]+[(s*(a-.42)*k,b*k*.93) for a,b in out[10:2:-1]]
        body=facet([(-a,b) for a,b in q],(-s*1.1*k,.25),.26,.36,(rgb(214,238,252),rgb(126,178,232),rgb(70,116,200)),5 if s<0 else 8);o+=[me(body.move(0,yc,0)),slab([(-a,b) for a,b in e],.36,C,'glow').rot(0,90,0).move(0,yc,0)]
        for i,(a,b,l,r,t) in enumerate(((.75,.55,1.5,.2,62),(1.0,-.35,1.25,.17,100),(.6,1.05,.95,.15,30))): # crystals grown through the flat
            for sx in(1,-1): o.append(crystal(l*k,r*(.6+.4*k),light(C,.25 if i%2 else 0),(sx*.14,yc+b*k,s*a*k*.55),(s*t,0,-sx*12)))
        o+=[p for j in range(3) for p in stroke([(s*(.9+.15*j)*k,yc+(1.0-.75*j)*k),(s*(1.9+.2*j)*k,yc+(1.35-1.05*j)*k)],.045,.72,rgb(236,250,255))]
    o+=me([plate([(-.62,-1.15),(.62,-1.15),(.78,-.6),(.52,0),(.78,.6),(.62,1.15),(-.62,1.15),(-.78,.6),(-.52,0),(-.78,-.6)],.72,rgb(110,124,160),.07).move(0,yc,0)])+rivets([(sx*.37,yc+b,a) for sx in(1,-1) for a in(-.5,.5) for b in(-.92,.92)],SILVER,.09)+setting(yc,0,.34,C,SILVER,.36,6)
    o+=[p for sx in(1,-1) for b in(-.62,.62) for p in rune(int(b>0)*2+1,yc+b,0,.17,.80,rgb(214,246,255))][:6]
    for r in range(3): # fur under the head
        for i in range(11): a=i/11*2*pi+r*.3;o.append(flame([(math.sin(a)*.2,3.55-.28*r,-math.cos(a)*.2),(math.sin(a)*.46,3.4-.28*r,-math.cos(a)*.46),(math.sin(a+.15)*.5,2.95-.28*r-.12*g.random(),-math.cos(a+.15)*.5)],.17,mix(F_,rgb(170,180,206),.25*r),F_,mat='solid',per=2,sides=5))
    o+=[helix(.24,.24,2.95,3.6,3,.12,.05,LEATH)]+[crystal(1.7,.30,C,(0,y1+.1,0)),*[crystal(.9,.17,light(C,.4),(math.sin(a)*.2,y1,-math.cos(a)*.2),(-26*math.cos(a),0,-26*math.sin(a))) for a in(.6,2.7,4.8)]]
    return make('w6',o,sash((.1,2.6,.2),rgb(58,100,190),1,2.0,.2,F_))
def w7(): # Trench Trident: brought up from the deep, and the deep came with it
    T,C,N=rgb(64,240,226),rgb(255,122,112),rgb(30,70,112);S=rgb(120,170,200);y1=5.0;o=shaft(-4.0,y1,.18,N,GOLD2,rgb(150,60,64),grain=1);g=random.Random(9)
    for s in(-1,0,1): # the tines, each with a barb and a hollow of light
        top=4.9 if s==0 else 3.9;z0=s*1.12;p=[(0,y1+.1,s*.12),(0,y1+.45,s*.95),(0,y1+1.4,s*1.32),(0,y1+top-1.3,s*1.12)] if s else [(0,y1,0),(0,y1+1.6,0),(0,y1+top-1.3,0)]
        o.append(me(loft(p,[(.15,.26),(.15,.25),(.13,.2),(.11,.16)] if s else [(.17,.27),(.15,.22),(.12,.17)],S,sides=8,e=1.6,up=(1,0,0),per=5).shade(1,.7,1.15)))
        f=wtip(.40,.28,.85,.45);o+=[q.move(0,0,z0) for q in blade(1.75,y1+top-1.45,f,f,th=.13,sec=RIDGE,cols=dict(flat=rgb(186,226,236),flat2=rgb(104,156,186),bevel=rgb(232,250,252),lip=rgb(80,130,160)),edge=T,ew=.075,both=True,n=14)]
        o+=[me(horn([(0,y1+top-1.25,z0+q*.25),(0,y1+top-1.5,z0+q*.52),(0,y1+top-2.0,z0+q*.62)],[(.07,.15),(.06,.12),(.01,.015)],S,GOLD2)) for q in(-1,1)]+[loft([(0,y1+(1.3 if s else .9),s*1.32 if s else 0),(0,y1+top-1.7,z0*1.0)],[(.17,.045)]*2,T,sides=4,mat='glow',up=(1,0,0),per=3)]
    # the crown of the shaft: waves, a shell, and the pearl in it
    o+=me([lathe([(.2,.6),(.42,.42),(.52,.14),(.40,-.06),(.50,-.2),(.34,-.42),(.2,-.5)],GOLD2,12,sharp=26,wave=lambda a,y:1+.08*math.cos(a*6)).move(0,y1+.05,0)])+[me(p) for s in(-1,1) for p in(curl((0,y1+1.0,s*.52),.42,.10,GOLD2,1.25,-1.3,1),)][:0]
    for s in(-1,1): o+=[p for p in scrolls(y1+.72,s*.50,.28,GOLD2,.0,.085,s)][:1]
    for sx in(1,-1): # a fan shell on both flats
        o+=[me(slab([(math.sin(a+d)*r,math.cos(a+d)*r) for d,r in((0,.05),(-.17,.50),(0,.60),(.17,.50))],.10,mix(C,rgb(255,226,206),.35+.3*(i%2)),ridge=.05).rot(0,90,0).move(sx*.40,y1+.02,0)) for i,a in enumerate(np.linspace(-1.35,1.35,7))]+[ball(.19,PEARL,(sx*.55,y1+.06,0))]
    for i in range(7): # coral
        t=i/6;y=y1-.7-2.4*t;a=t*8;x,z=math.sin(a)*.17,-math.cos(a)*.17;L=.95-.4*t;d=A((math.sin(a),0,-math.cos(a)));o+=[horn([A((x,y,z)),A((x,y+.18,z))+d*L*.45,A((x,y+.62,z))+d*L*.62],[.12,.09,.03],C,rgb(255,214,190),sides=6),horn([A((x,y+.16,z))+d*L*.4,A((x,y+.2,z))+d*L*.8,A((x,y+.5,z))+d*L*.95],[.075,.055,.02],C,rgb(255,214,190),sides=5)]
    o+=[ball(.12,PEARL,(math.sin(k*2.1)*.24,y1-1.1-.9*k,-math.cos(k*2.1)*.24)) for k in range(3)]
    return make('w7',o,sash((.1,y1-.45,.2),rgb(40,150,170),1,2.6,.2,T),sash((-.1,y1-.45,.2),rgb(40,150,170),-1,2.0,.17,T))
def w8(): # Sunscar Blade: hammered gold, blue enamel, noon in the guard
    A_,E=rgb(255,168,40),rgb(44,150,196);L,y0=8.6,1.75;cv=lambda t:-.25*t;f=lambda t:(.86-.30*math.sin(min(1,t/.7)*pi)*.9+.34*gauss(t,.80,.16))*(1 if t<.84 else max(.012,1-(t-.84)/.16)**.8)
    o=blade(L,y0,f,f,cv,.20,DOUBLE,dict(flat=rgb(246,200,96),hollow=E,lip=rgb(255,238,176),bevel=rgb(255,228,150)),edge=A_,ew=.13,n=36,both=True,rough=.07)
    for i in range(6): y,z=at(L,y0,cv,.12+.115*i);o+=[stone((sx*.13,y,z),.12,rgb(255,236,150),6,.7) for sx in(1,-1)] if i%2 else rune(i,y,z,.24,.30,rgb(255,232,140),.07)
    for t in(.03,.68): # bands across the blade
        y,z=at(L,y0,cv,t);w=f(t)*.86;o+=me([plate([(-w,-.10),(w,-.10),(w,.10),(-w,.10)],.50,GOLD2,.03).move(0,y,z)])+rivets([(sx*.25,y,z+a*w*.75) for sx in(1,-1) for a in(-1,1)],DGOLD,.07)
    y=1.45;o+=me([ring_(.80,.13,.34,GOLD2,28),ring_(.50,.05,.42,DGOLD,24)]) and [p.move(0,y,0) for p in me([ring_(.80,.13,.34,GOLD2,28),ring_(.52,.05,.44,DGOLD,24)])]+[lathe([(0,.20),(.36,.16),(.47,0),(.36,-.16),(0,-.20)],E,16).rot(0,0,90).move(0,y,0)]
    for i in range(14): # rays: long and short, bent like flames
        a=(i+.5)/14*2*pi;l=1.0 if i%2 else .60
        if abs(math.sin(a))<.30 : continue
        o.append(me(horn([(0,y+math.cos(a)*.86,math.sin(a)*.86),(0,y+math.cos(a+.05)*(.86+l*.5),math.sin(a+.05)*(.86+l*.5)),(0,y+math.cos(a+.16)*(.86+l),math.sin(a+.16)*(.86+l))],[(.09,.17),(.07,.13),(.01,.015)],GOLD2,light(GOLD2,.5),sides=6)))
    o+=setting(y,0,.27,A_,GOLD2,.20,8)
    for sx in(1,-1): o+=[slab([(-.05,0),(.05,0),(.09,.30),(0,.42),(-.09,.30)],.05,rgb(255,236,170)).rot(0,90,0).rot(k*45,0,0).move(sx*.23,y,0) for k in range(8)][:0]
    o+=wrap(-2.2,.62,E,rgb(126,58,34),.22,.29)+rings((-2.2,.64),.24,GOLD2,.1,.31)+pommel(-2.3,.23,GOLD2,E)
    return make('w8',o,sash((.03,-2.4,.15),rgb(38,130,176),1,2.4,.22,GOLD2),tassel((-.03,-2.4,.1),A_,rgb(255,232,160),GOLD2,-1,1.8))
def w9(): # Sporebloom Scythe: a root that grew round a blade
    G,M=rgb(116,255,184),rgb(206,112,236);W_=rgb(110,82,66);g=random.Random(12);o=[]
    for k in range(3): # three strands of root twisted into one
        pts=[(math.sin(t*9+k*2.094)*(.13+.06*math.sin(t*4)),-4.6+11.6*t,-math.cos(t*9+k*2.094)*(.13+.06*math.sin(t*4))) for t in np.linspace(0,1,19)];o.append(loft(pts,[.10,.13,.14,.13,.12,.15,.17],mix(W_,rgb(160,126,92),.22*k),sides=6,per=2,sharp=70))
    o+=[cord(-1.05,1.05,rgb(86,48,96),.25,.25)]+rings((-1.12,1.12),.25,rgb(214,190,140),.09)+[horn([(0,-4.4,0),(.1,-5.0,-.1),(-.05,-5.7,.05)],.22,W_,rgb(214,190,140))]
    n=26;y1=6.7
    def arc(t): a=.10+t*1.72;return A([0,1.35-5.9*(1-math.cos(a))*.62+1.1*math.sin(a*1.6),-6.0*math.sin(a*.92)])+[0,y1,0]
    def blade_(lay,col,x): # (inner, outer) shares of the width
        V=[];C=[]
        for i in range(n+1):
            t=i/n;p=arc(t);d=arc(min(1,t+.02))-arc(max(0,t-.02));d/=np.linalg.norm(d);inn=A([0,d[2],-d[1]]);inn=inn if inn[1]<0 or t>.6 and inn[2]>0 else -inn;w=(1.65*(1-t)**.72+.03)*(.62+.38*min(1,t*4))
            for q in lay: V.append(p+inn*w*q[0]+A([x*q[1]*(1-.55*t),0,0]))
        m=len(lay);F=[(i*m+j,i*m+j+1,(i+1)*m+j+1,(i+1)*m+j) for i in range(n) for j in range(m-1)];a=np.cross(V[F[4][1]]-V[F[4][0]],V[F[4][2]]-V[F[4][0]])[0]
        if a*x<0: F=[f[::-1] for f in F]
        p=Piece(V,F,col,sharp=20);p.C=A([np.clip(A(col)*(1.12-.4*(i//m)/n),0,1) for i in range(len(V))]);return p
    for x in(1,-1): o+=me([blade_([(-.10,.0),(.0,.15)],rgb(96,84,130),x),blade_([(.0,.15),(.26,.17)],rgb(150,140,186),x),blade_([(.26,.17),(.31,.10),(.56,.10),(.61,.16)],rgb(74,58,104),x),blade_([(.61,.16),(1.0,.015)],rgb(206,214,236),x)])
    E_=[];[E_.extend(blade_([(.88,.075),(1.10,.0)],G,x).V.tolist()) for x in(1,-1)];k=(n+1)*2
    o.append(Piece([v for v in E_],[(i*2,i*2+1,i*2+3,i*2+2) for i in range(n)]+[(k+i*2+2,k+i*2+3,k+i*2+1,k+i*2) for i in range(n)]+[(i*2+2,k+i*2+2,k+i*2,i*2) for i in range(n)],G,'glow').fix())
    for i in range(5): # veins of light in the hollow
        t=.10+.13*i;p=arc(t);q=arc(t+.05);o+=[loft([(sx*.115,p[1]-.50*(1-t),p[2]-.1),(sx*.12,(p[1]+q[1])/2-.62*(1-t),(p[2]+q[2])/2),(sx*.10,q[1]-.62*(1-t),q[2]-.1)],[.05,.045,.02],G,sides=5,mat='glow',per=2) for sx in(1,-1)]
    def cap(r,at_,rot,sp=0): # a mushroom: cap, spots, gills, stem, ring
        c=lathe([(0,.80),(.30,.75),(.62,.55),(.90,.18),(1.02,-.10),(.94,-.20),(.80,-.12)],M,16,wave=lambda a,y:1+.03*math.cos(a*5+sp),sharp=60).paint(lambda v,c:mix(rgb(140,60,190),rgb(255,190,250),max(0,min(1,(v[1]+.1)*1.15))))
        q=[c,lathe([(.80,-.12),(.30,-.02),(.2,-.02)],rgb(255,232,214),16,wave=lambda a,y:1+(.05 if round(a/2/pi*16)%2 else -.05),sharp=10),lathe([(.24,.0),(.18,-.5),(.24,-1.0),(.10,-1.15)],rgb(250,236,216),9,sharp=60),lathe([(.2,-.42),(.40,-.52),(.36,-.60),(.18,-.52)],rgb(240,214,230),10)]
        for i in range(9): a=i*2.4+sp;e=.25+.62*((i*.618)%1);rr=math.sin(e*1.45)*1.0;y=.80*math.cos(e*1.5)**.8;q.append(lathe([(0,.07),(.10,.045),(.14,0)],G,7,mat='glow',sharp=60).rot(math.degrees(e*1.15),0,0).rot(0,180-math.degrees(a),0).move(math.sin(a)*rr*.97,y*.98-.02,-math.cos(a)*rr*.97))
        return [p.scale(r).rot(*rot).move(*at_) for p in q]
    o+=cap(1.12,(0,7.35,.25),(14,0,0))+cap(.62,(.32,5.75,.62),(38,0,-20),1)+cap(.46,(-.36,5.15,.42),(28,0,34),2)+cap(.38,(.10,4.45,-.42),(-34,0,-8),3)+cap(.26,(-.25,2.2,.24),(30,0,40),4)
    for i in range(4): a=i*1.7;o.append(horn([(math.sin(a)*.2,3.2+.75*i,-math.cos(a)*.2),(math.sin(a+.3)*.55,3.5+.75*i,-math.cos(a+.3)*.55),(math.sin(a+.8)*.6,4.0+.75*i,-math.cos(a+.8)*.6)],[.08,.05,.015],W_,G,sides=5))
    return make('w9',o)
def w10(): # Marshal's Hammer: a furnace with a handle
    A_=rgb(255,124,44);K=rgb(72,74,92);H=rgb(108,112,134);y1=6.3;o=shaft(-3.8,5.0,.24,rgb(92,58,44),GOLD2,rgb(120,34,34));yc=y1+.1
    def octo(w,h,c): return [(-w+c,-h),(w-c,-h),(w,-h+c),(w,h-c),(w-c,h),(-w+c,h),(-w,h-c),(-w,-h+c)]
    core=slab(octo(1.12,1.12,.38),2.7,K).bevel(.09);o.append(me(core.move(0,yc,0)))
    for s in(-1,1): # the striking faces: stepped plates, a rim of gold, a window with a grate
        z=s*1.62;q=[slab(octo(1.42,1.42,.48),.62,H).bevel(.11),slab(octo(1.56,1.56,.54),.20,GOLD2).bevel(.05).move(0,0,-s*.30),slab(octo(1.22,1.22,.42),.22,GOLD2).bevel(.05).move(0,0,s*.38)]
        o+=[me(p.move(0,yc,z)) for p in q];o.append(slab(octo(.98,.98,.36),.12,A_,'glow').move(0,yc,z+s*.46))
        o+=me([block(.13,1.95,.16,K,bev=.03).move(x,yc,z+s*.50) for x in(-.55,0,.55)]+[block(1.95,.13,.14,K,bev=.03).move(0,yc+y,z+s*.50) for y in(-.42,.42)])
        o+=me([lathe([(0,.12),(.10,.09),(.13,0)],GOLD2,7,sharp=60).rot(90*s,0,0).move(a*1.13,yc+b*1.13,z+s*.44) for a,b in((1,.45),(1,-.45),(-1,.45),(-1,-.45),(.45,1),(-.45,1),(.45,-1),(-.45,-1))])
    for sx in(1,-1): # the sides: a furnace door, pipes, bolts
        o+=[slab([(-.62,-.50),(.62,-.50),(.62,.30),(.36,.58),(-.36,.58),(-.62,.30)],.10,A_,'glow').rot(0,90,0).move(sx*1.13,yc,0)]+me([loft([(sx*1.19,yc+b,z) for z,b in q],[(.09,.07)]*2,GOLD2,sides=4,per=1,caps=True,sharp=20) for q in [[c[i],c[(i+1)%6]] for c in [[(-.70,-.58),(.70,-.58),(.70,.35),(.41,.67),(-.41,.67),(-.70,.35)]] for i in range(6)]])
        o+=me([block(.14,1.1,.09,K,bev=.02).move(sx*1.22,yc,z) for z in(-.36,-.12,.12,.36)]);o+=rivets([(sx*1.24,yc+b,a) for a in(-.98,.98) for b in(-.70,.70)],GOLD2,.09)
        o+=me([loft([(sx*1.05,yc+.95,s*1.15),(sx*1.45,yc+1.0,s*1.05),(sx*1.50,yc+.95,0),(sx*1.45,yc+1.0,-s*1.05),(sx*1.05,yc+.95,-s*1.15)],[.10]*3,rgb(168,96,66),sides=7,per=3) for s in(1,)])
    for z in(-.62,.62): # two short chimneys that breathe fire
        o+=me([lathe([(.24,0),(.24,.55),(.34,.60),(.34,.80),(.22,.82),(.20,.62)],K,10,sharp=26).move(0,yc+1.1,z)]);o+=[flame([(0,yc+1.75,z),(.05,yc+2.15,z+.05),(-.03,yc+2.7,z+.12)],.24,A_,rgb(255,226,130),flat=.8)]
    o+=me([block(1.0,.34,1.0,GOLD2,bev=.06).move(0,yc-1.28,0),plate([(-.55,-.9),(.55,-.9),(.38,0),(-.38,0)],.60,K,.06).move(0,yc-1.42,0).rot(0,0,0)])+me([horn([(0,yc-1.5,s*.4),(0,yc-1.9,s*.75),(0,yc-2.5,s*.62)],[.15,.12,.02],GOLD2,sides=6) for s in(-1,1)])
    return make('w10',o,chain([(.0,yc-1.5,1.0),(.05,yc-2.4,1.25),(.0,yc-3.0,.75),(.0,yc-2.9,.25)],.15,rgb(130,132,150),.05),sash((.12,4.4,.24),rgb(176,40,36),1,2.4,.26,GOLD2))
def w11(): # Vesper's Rapier: a rose, thorns, and two wings folded over the hand
    R,D=rgb(255,64,100),rgb(120,14,44);S=rgb(150,140,166);L,y0=9.6,1.6;f=lambda t:(.27-.10*t)*(1 if t<.9 else max(.012,1-(t-.9)/.1))
    o=blade(L,y0,f,f,lambda t:0,.12,DOUBLE,dict(flat=rgb(206,196,216),hollow=R,lip=rgb(120,104,130),bevel=rgb(240,232,244)),edge=R,ew=.05,both=True,n=30)
    o+=[me(lathe([(.16,1.35),(.20,1.25),(.18,.55),(.27,.45),(.24,.10),(.34,0)],rgb(74,62,84),8,sx=.8,sz=1.35,sharp=20).move(0,1.45,0))]+[p for i in range(3) for p in rune(i*2,2.0+.36*i,0,.13,.46,R,.045)]
    # the swept guard: bars from the cross to the pommel, with thorns
    y=1.25;bars=[[(0,y,-.25),(.35,y+.15,-.95),(.42,y-.6,-1.35),(.25,y-2.0,-1.15),(0,y-3.0,-.35)],[(0,y,-.25),(-.35,y+.15,-.95),(-.42,y-.6,-1.35),(-.25,y-2.0,-1.15),(0,y-3.0,-.35)],[(0,y+.1,-.2),(0,y+.55,-1.0),(0,y-.1,-1.75),(0,y-1.7,-1.55),(0,y-3.0,-.4)],[(0,y,.25),(.45,y+.2,.55),(.62,y-.35,.0),(.40,y-.2,-.9)],[(0,y,.25),(-.45,y+.2,.55),(-.62,y-.35,.0),(-.40,y-.2,-.9)]]
    o+=me([loft(b,[.07,.09,.08,.07,.05],S,sides=6,per=5,tip=light(S,.4)) for b in bars]);o+=me([horn([A(q),A(q)+[0,.12,-.28],A(q)+[0,.36,-.36]],[.07,.05,.01],S,sides=5) for q in((0,1.35,-1.45),(0,.6,-1.78),(0,-.2,-1.70))])
    o+=[quillon([(y,.15),(y+.12,.9),(y-.05,1.5),(y+.35,1.9)],(.11,.10,.09,.02),S,R),me(ball(.15,S,(0,y-.02,1.45)))]
    for s in(-1,1): # wings: three fingers of bone with skin between
        tips=[A((s*.55,3.55,-.10)),A((s*1.15,3.1,.25)),A((s*1.55,2.45,.55)),A((s*1.55,1.75,.70))];b0=A((s*.18,1.45,.05));o+=me([loft([b0,(b0+t)/2+[s*.10,.14,0],t],[.075,.06,.012],S,sides=5,per=3) for t in tips])
        for a,b in zip(tips[:-1],tips[1:]): m=(a+b)/2*.80+b0*.20;V=[b0,(b0+a)/2+[s*.1,.14,0],a,m,b,(b0+b)/2+[s*.1,.14,0]];V+=[v+[0,0,.045] for v in V];o.append(Piece(V,[(0,1,2,3,4,5),(11,10,9,8,7,6)]+[(i,i+6,(i+1)%6+6,(i+1)%6) for i in range(6)],D,sharp=30).fix().paint(lambda v,c:mix(D,rgb(214,36,72),min(1,max(0,(v[1]-1.5)/1.8)))))
    def rose(c,r,sx): # petals in three turns
        q=[]
        for k,(m,rr,t) in enumerate(((3,.35,70),(5,.62,48),(6,.95,22))):
            for i in range(m): q.append(leaf(r*rr*1.15,r*.42*(1+.35*k),mix(rgb(255,70,104),rgb(150,10,40),.25*k),bend=.9,ridge=.03).rot(t,0,0).rot(0,360*i/m+25*k,0))
        q.append(lathe([(0,r*.42),(r*.16,r*.30),(r*.13,0)],rgb(255,120,140),7));return [p.rot(0,0,-90*sx).move(*c) for p in q]
    o+=rose((.24,1.42,0),.62,1)+rose((-.24,1.42,0),.62,-1)+[leaf(.55,.17,rgb(60,120,70),bend=.5).rot(0,0,-90*sx).rot(a,0,0).move(sx*.2,1.42,0) for sx in(1,-1) for a in(40,160,280)]
    return make('w11',o,wrap(-1.55,.95,rgb(44,20,34),rgb(150,24,56),.18,.24,3.4),rings((-1.58,.98),.2,S,.09,.26),pommel(-1.7,.21,S,R),tassel((0,-2.3,.1),R,D,S,1,1.9,.17))
def w12(): # Sevenlight Lance: one white light, and the seven it is made of
    P=[rgb(255,110,130),rgb(255,176,90),rgb(255,240,130),rgb(140,250,160),rgb(110,226,255),rgb(130,150,255),rgb(214,130,255)];W_=rgb(236,232,252);y1=5.0;o=shaft(-4.3,y1,.17,W_,GOLD2,rgb(110,96,190),spike=.6)
    o+=[crystal(6.4,.60,rgb(150,232,255),(0,y1+1.7,0),(0,15,0),6,.18),crystal(6.75,.30,rgb(255,255,255),(0,y1+1.7,0),(0,45,0),6,.1),*[loft([(math.sin(a)*.50,y1+2.7,-math.cos(a)*.50),(math.sin(a)*.42,y1+5.6,-math.cos(a)*.42)],[(.05,.05),(.03,.03)],P[i],sides=4,per=1,mat='glow') for i,a in enumerate((k/6*2*pi+math.radians(45) for k in range(6)))],*me([loft([(math.sin(a)*.60,y1+2.42,-math.cos(a)*.60),(math.sin(a)*.46,y1+6.1,-math.cos(a)*.46),(0,y1+8.1,0)],[.045,.04,.012],GOLD2,sides=4,per=1) for a in(i/6*2*pi+math.radians(15) for i in range(0,6,2))])]
    for i,c in enumerate(P): # seven shards in a rising spiral
        a=i/7*2*pi;r=.98+.05*i;y=y1+1.55+.42*i;o+=[crystal(1.15,.19,c,(math.sin(a)*r,y,-math.cos(a)*r),(-13*math.cos(a),0,-13*math.sin(a)),5,.55)]
    for i in range(7): # the crown that holds the stone
        a=i/7*2*pi+.2;d=A((math.sin(a),0,-math.cos(a)));o.append(me(loft([d*.24+[0,y1+.15,0],d*.72+[0,y1+.55,0],d*.78+[0,y1+1.25,0],d*.60+[0,y1+2.05,0]],[(.06,.16),(.06,.18),(.05,.13),(.01,.02)],GOLD2,sides=6,per=3,up=tuple(d),tip=light(GOLD2,.5))))
    o+=me([lathe([(.19,.75),(.46,.55),(.60,.25),(.44,.02),(.56,-.14),(.36,-.38),(.22,-.45)],GOLD2,14,sharp=24,wave=lambda a,y:1+.05*math.cos(a*7)).move(0,y1+.05,0)])
    R=ring_(1.45,.07,.13,GOLD2,34).rot(0,0,90);o+=[me(R.move(0,y1+1.05,0).rot(9,0,12,at=(0,y1+1.05,0)))]+[stone((0,0,0),.12,P[i],6).rot(0,0,90).move(math.sin(i/7*2*pi)*1.45,.08,-math.cos(i/7*2*pi)*1.45).move(0,y1+1.05,0).rot(9,0,12,at=(0,y1+1.05,0)) for i in range(7)]
    o+=[crystal(.95,.20,P[4],(0,-4.95,0),(180,0,0),6)]
    return make('w12',o,*[sash((.1*s,y1-.45,.16),c,s,L,.13,W_) for s,c,L in((1,P[5],2.6),(-1,P[0],2.1))])
def w13(): # Gravewarden Blade: the back of something that was buried standing
    G=rgb(126,255,186);B=rgb(226,214,184);D=rgb(150,132,110);L,y0=9.3,2.3;cv=lambda t:-.55*t*t;fr=lambda t:wtip(.86,.80,.75,.62,.10)(t)*(1-.09*max(0,math.sin(t*24))**6);bk=wtip(.42,.86,.8,.8)
    o=blade(L,y0,fr,bk,cv,.20,sec=([(-1,.7),(-.6,1),(-.2,.95),(-.12,.62),(.30,.62),(.36,.95),(.46,.90),(.93,.12)],['back','flat','lip','hollow','lip','flat','bevel']),cols=dict(flat=rgb(196,184,158),hollow=rgb(74,66,72),lip=rgb(240,232,208),bevel=rgb(232,224,200),back=D),edge=G,ew=.13,n=40,rough=.12)
    for i in range(9): # a spine along the back
        t=.02+.095*i;y,z=at(L,y0,cv,t,-bk(t)-.05);k=1-.06*i;o+=[lathe([(.10,.36),(.24,.32),(.19,.14),(.19,-.10),(.25,-.28),(.10,-.32)],B,8,sharp=40).scale(k).move(0,y,z),horn([(0,y+.08,z+.12),(0,y+.02,z+.55*k),(0,y+.34*k,z+.92*k)],[.15*k,.11*k,.015],B,D,sides=6)]+[horn([(sx*.12,y,z),(sx*.36*k,y+.05,z-.02),(sx*.42*k,y+.28*k,z-.22)],[.09,.07,.02],B,sides=5) for sx in(1,-1)]
    for i in range(6): y,z=at(L,y0,cv,.16+.105*i,.06);o+=rune(i,y,z,.23,.30,G,.065)
    # a jawed skull holds the blade
    k=Clay().ball((0,.30,.05),(.66,.64,.70)).ball((0,-.02,-.42),(.46,.36,.36),k=.25).ball((.36,.06,-.36),(.2,.14,.24),k=.12).ball((-.36,.06,-.36),(.2,.14,.24),k=.12).cut((.25,.22,-.66),(.19,.17,.30),k=.06).cut((-.25,.22,-.66),(.19,.17,.30),k=.06).cut((0,-.04,-.82),(.08,.12,.2),k=.04)
    for r in(90,-90):
        sx=-1 if r==90 else 1;q=[k.mesh(620,56,B),*[ball(.10,G,(x,.22,-.56),'glow',7) for x in(-.25,.25)],*[block(.085,.17,.10,rgb(250,242,220),bev=.02).move(x,-.34,-.70+.35*x*x) for x in(-.27,-.16,-.05,.05,.16,.27)],crackline([(0,0)]*2,.01,.01,D)[0] if 0 else block(.01,.01,.01,B,bev=0)]
        o+=[p.scale(1.08).rot(0,r,0).move(sx*.10,1.62,0) for p in q[:-1]]
    for s in(-1,1): o+=[loft([(0,1.35,s*.45),(0,1.15,s*1.05),(0,1.55,s*1.62),(0,2.5,s*1.72)],[(.20,.24),(.20,.24),(.16,.18),(.015,.02)],B,sides=7,tip=D,per=5),*[lathe([(.25,.05),(.29,0),(.25,-.05)],D,8,sharp=30).rot(s*q,0,0).move(0,yy,s*zz) for q,yy,zz in((100,1.22,.80),(66,1.28,1.32))]]
    o+=[cord(-2.35,.85,rgb(64,58,72),.21,.27)]+[helix(.235,.29,-2.2,.7,2.2,.17,.05,rgb(120,96,76))]+[lathe([(.24,.30),(.36,.16),(.30,.02),(.40,-.16),(.30,-.36),(0,-.46)],B,9,sharp=40).move(0,-2.45,0)]
    ly=-4.0;lx,lz=.42,.55;o+=chain([(0,-2.85,.05),(.2,-3.15,.35),(lx,ly+.55,lz)],.10,rgb(130,126,120))+[p.move(lx,ly,lz) for p in me([lathe([(0,.52),(.10,.44),(.30,.30),(.30,.24)],rgb(96,92,96),6,sharp=14),lathe([(.28,-.26),(.32,-.34),(.14,-.44),(0,-.44)],rgb(96,92,96),6,sharp=14),*[block(.04,.56,.04,rgb(96,92,96),bev=0).move(math.sin(a)*.27,0,-math.cos(a)*.27) for a in(k/6*2*pi for k in range(6))]])+[flame([(0,-.26,0),(.02,.0,0),(-.02,.26,.02)],.17,G,rgb(230,255,240),flat=.9)]]
    return make('w13',o)
def w14(): # Comet Ringstaff: a small sky that turns round a star
    B,Y_=rgb(126,158,255),rgb(255,238,150);N=rgb(38,42,96);y1=5.6;c=(0,8.0,0);o=shaft(-4.2,y1,.17,N,GOLD2,rgb(92,72,170))
    for i in range(9): a=i*2.4;y=-3.4+i*1.0;o.append(lathe([(0,.05),(.06,.0),(0,-.05)],Y_,4,mat='glow').rot(90,0,0).move(0,0,-.19).rot(0,a*57,0).move(0,y,0)) if abs(y)>1.2 else None
    for R,w,d,col,rx,ry,rz in((1.75,.09,.20,GOLD2,0,0,0),(1.46,.06,.13,rgb(214,222,250),0,58,24),(1.20,.05,.11,GOLD2,52,20,-30)): o.append(me(ring_(R,w,d,col,40).rot(rx,ry,rz).move(*c)))
    for i in range(24): a=i/24*2*pi;o.append(me(block(.26,.10 if i%6 else .30,.035,DGOLD if i%6 else light(GOLD2,.5),bev=0).move(0,1.75,0).rot(math.degrees(a),0,0).move(*c)))
    s_=[];
    for q in range(8): L=1.02 if q%2==0 else .58;s_.append(lathe([(0,L),(.15,.24),(.19,.06),(0,-.1)],Y_ if q%2==0 else rgb(255,214,110),4,mat='glow',sharp=8).rot(q*45,0,0))
    s_+=[crystal(.52,.16,Y_,(0,0,0),(0,0,s*90),4,.1) for s in(1,-1)]+[ball(.30,rgb(255,250,214),(0,0,0),'glow',10)];o+=[p.move(*c) for p in s_]
    def pl(r,col,R,a,rx,ry,rz,ringc=None): # a planet on its ring
        m=rotm(rx,ry,rz)@A((0,math.cos(a)*R,math.sin(a)*R))+A(c);q=[ball(r,col,(0,0,0),n=12).paint(lambda v,c0:mix(c0,light(c0,.45),.8*(math.sin(v[1]/r*7)>.1)))]
        if ringc: q.append(me(ring_(r*1.7,r*.32,r*.22,ringc,20).rot(0,0,68)))
        return [p.move(*m) for p in q]
    o+=pl(.30,rgb(255,140,104),1.75,.75,0,0,0)+pl(.24,rgb(120,226,214),1.75,2.65,0,0,0)+pl(.27,rgb(190,130,255),1.46,-1.0,0,58,24,GOLD2)+pl(.16,rgb(255,226,170),1.20,2.2,52,20,-30)+pl(.20,rgb(120,180,255),1.75,-2.0,0,0,0)
    # a crescent carries the rings, and the tail of a comet runs down the staff
    o+=[me(shell(2.05,.20,.12,GOLD2,pi-1.0,pi+1.0).move(*c)),*me([lathe([(.17,.62),(.34,.46),(.46,.20),(.34,-.04),(.44,-.16),(.24,-.36)],GOLD2,12,sharp=24).move(0,y1+.0,0)]),*setting(y1+.50,0,.20,B,GOLD2,.10,8)]+[me(ball(.13,GOLD2,(0,c[1]+math.cos(pi-s*1.05)*2.05,math.sin(pi-s*1.05)*2.05))) for s in(-1,1)]
    for k in range(3): o.append(loft([(math.sin(t*8+k*2.1)*(.24+.10*t),y1-.5-3.6*t,-math.cos(t*8+k*2.1)*(.24+.10*t)) for t in np.linspace(0,1,14)],[(.12,.05),(.11,.045),(.08,.035),(.01,.01)],[B,rgb(190,210,255),rgb(150,120,255)][k],sides=5,per=2,mat='glow'))
    return make('w14',o)
def w15(): # Voidking's Edge: a blade that broke, and does not care
    V_,Pk=rgb(178,88,255),rgb(255,120,226);K=rgb(44,34,66);L,y0=10.4,2.9;cv=lambda t:-.9*t*t;g=random.Random(21)
    fr=lambda t:(.62+.50*math.sin(min(1,t/.7)*pi/2))*(1 if t<.74 else max(.012,1-(t-.74)/.26)**.7);bk=lambda t:(.60+.16*math.sin(t*pi))*(1 if t<.80 else max(.02,1-(t-.80)/.20))*(1-.28*max(0,math.sin(t*19+1))**4)
    o=blade(L,y0,fr,bk,cv,.21,sec=([(-1,.3),(-.62,1),(-.34,1),(-.26,.5),(.30,.5),(.38,1),(.60,.92),(.93,.12)],['back','flat','lip','hollow','lip','flat','bevel']),cols=dict(flat=K,hollow=rgb(92,30,150),lip=rgb(170,130,220),bevel=rgb(112,92,150),back=rgb(30,22,46)),edge=V_,ew=.17,n=46,rough=.10)
    for i in range(7): y,z=at(L,y0,cv,.12+.10*i,-.02);o+=rune(i*5+2,y,z,.30-.012*i,.32,rgb(236,196,255) if i%2 else Pk,.075)
    for i,(t,s0,sz) in enumerate(((.22,-1.12,.50),(.36,-1.30,.38),(.50,-1.22,.56),(.64,-1.18,.36),(.77,-.98,.42),(.90,.95,.34),(.72,1.62,.36))): # splinters that hang beside it
        y,z=at(L,y0,cv,t,s0);r=[(sz*(.45+.25*g.random())*math.cos(a),sz*(1.1+.5*g.random())*math.sin(a)) for a in np.linspace(0,2*pi,6)[:-1]];o+=[me(slab(r,.12,K,ridge=.10,sharp=8).rot(0,90,0).rot(g.uniform(-14,22),0,0).move(0,y,z)),slab([(a*1.16,b*1.14) for a,b in r],.07,V_,'glow').rot(0,90,0).move(0,y,z).rot(0,0,0)][0:1]+[crystal(sz*.9,sz*.17,Pk if i%2 else V_,(0,y+.1,z+(-.22 if s0>0 else .22)),(g.uniform(-30,30),0,0),5)]
    # the eclipse: a black disc, a burning rim, a crown of gold round it
    y=1.95;o+=[lathe([(0,.36),(.45,.32),(.80,.20),(.96,0),(.80,-.20),(.45,-.32),(0,-.36)],rgb(20,14,34),24,sharp=60).rot(0,0,90).move(0,y,0),ring_(1.02,.09,.20,V_,30,'glow').move(0,y,0),me(ring_(1.28,.15,.36,GOLD2,36,notch=lambda a:.35*max(0,math.cos(a*12))).move(0,y,0)),me(ring_(1.50,.05,.20,DGOLD,36).move(0,y,0))]
    o+=[p for sx in(1,-1) for p in [slab([(math.sin(a)*q,math.cos(a)*q) for a,q in((k/12*2*pi,.44 if k%3==0 else .15) for k in range(12))],.05,Pk,'glow',ridge=.05).rot(0,90,0).move(sx*.37,y,0)]]
    for a,l,w in((-128,1.7,.24),(-96,1.25,.20),(-62,2.0,.25),(62,2.0,.25),(96,1.25,.20),(128,1.7,.24)): a=math.radians(a);d=1 if a>0 else -1;o.append(me(loft([(0,y+math.cos(q)*r,math.sin(q)*r) for q,r in((a,1.32),(a-d*.06,1.32+l*.45),(a-d*.26,1.32+l*.8),(a-d*.55,1.32+l))],[(.13,w),(.11,w*.8),(.08,w*.45),(.01,.015)],GOLD2,sides=6,per=4,up=(1,0,0),tip=light(GOLD2,.55))))
    o+=wrap(-2.75,.55,rgb(60,20,96),GOLD2,.22,.29,4.0)+rings((-2.75,.58),.24,GOLD2,.10,.31)+pommel(-2.85,.24,GOLD2,V_)
    return make('w15',o,sash((.06,-2.9,.14),rgb(96,34,160),1,2.9,.25,Pk),sash((-.06,-2.9,.14),rgb(60,20,110),-1,2.3,.2,V_))
def w_frost(): # the winter festival's blade: a snowflake, bells and a red cord
    I,R=rgb(146,226,255),rgb(214,52,66);L,y0=9.0,2.4;cv=lambda t:-.4*t*t;f=lambda t:wtip(.80,.74,.75,.72,.16)(t)
    o=blade(L,y0,f,f,cv,.19,DOUBLE,dict(flat=rgb(180,212,240),hollow=rgb(80,134,208),lip=rgb(244,252,255),bevel=rgb(226,242,255)),edge=I,ew=.12,both=True,n=30)
    def flake(r,w,d,col): return [p for k in range(6) for q in([(0,.12*r),(0,r)],[(-.26*r,.86*r),(0,.62*r),(.26*r,.86*r)],[(-.20*r,.60*r),(0,.40*r),(.20*r,.60*r)]) for p in [s.rot(k*60,0,0) for s in stroke(q,w,d,col)]]
    for t,r in((.16,.34),(.36,.27),(.54,.21),(.69,.15)): y,z=at(L,y0,cv,t);o+=[p.move(0,y,z) for p in flake(r,.045,.31,rgb(255,255,255))]
    y=1.7;o+=[p.move(0,y,0) for p in flake(1.02,.12,.62,rgb(240,250,255))]+[me(ring_(.60,.08,.42,GOLD2,26).move(0,y,0)),lathe([(0,.18),(.40,.14),(.54,0),(.40,-.14),(0,-.18)],rgb(60,110,190),16).rot(0,0,90).move(0,y,0)]+setting(y,0,.24,I,GOLD2,.26,6)
    for s in(-1,1): # horns of ice, and fir on them
        o+=[quillon([(1.35,s*.55),(1.2,s*1.15),(1.6,s*1.75),(2.55,s*1.95)],(.24,.22,.16,.015),rgb(150,200,240),rgb(255,255,255))]+[crystal(.8,.13,I,(0,1.35+.18*i,s*(1.0+.38*i)),(s*(30-14*i),0,0),5) for i in range(3)]
        o+=[leaf(.55,.11,rgb(44,120,84),bend=.2).rot(r,0,0).rot(0,yy,0).move(0,1.05,s*.55) for r,yy in((60,0),(100,40),(100,-40),(140,0),(80,80),(80,-80),(-60,0),(-100,30),(-100,-30))]+[ball(.10,R,(q,1.02,s*.55+u),n=8) for q,u in((.12,0),(-.1,.08),(.02,-.12))]
        b=[me(lathe([(0,.62),(.17,.57),(.27,.30),(.33,.0),(.44,-.20),(.50,-.24),(.48,-.30),(.36,-.26),(0,-.20)],GOLD2,14,sharp=30)),me(lathe([(.345,.05),(.375,0),(.40,-.08)],light(GOLD2,.4),14)),me(ball(.11,DGOLD,(0,-.34,0),n=8)),me(ring_(.10,.035,.07,GOLD2,10).move(0,.70,0))];o+=[p.scale(.86).rot(s*10,0,s*8).move(s*.42,-.15,s*.62) for p in b]+[loft([(0,1.2,s*.3),(s*.25,1.0,s*.62),(s*.40,.62,s*.62)],[.045]*3,R,sides=5)]
    o+=wrap(-2.35,.72,rgb(240,244,250),R,.21,.28,4.0)+rings((-2.35,.74),.23,GOLD2,.10,.30)+pommel(-2.45,.23,GOLD2,I)
    return make('w_frost',o,sash((.05,-2.5,.14),R,1,2.4,.22,rgb(255,255,255)),sash((-.05,-2.5,.14),R,-1,1.9,.2,rgb(255,255,255)))
ALL=dict(w1=w1,w2=w2,w3=w3,w4=w4,w5=w5,w6=w6,w7=w7,w8=w8,w9=w9,w10=w10,w11=w11,w12=w12,w13=w13,w14=w14,w15=w15,w_frost=w_frost)
