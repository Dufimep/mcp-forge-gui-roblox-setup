"""What every picture of the interface shows, of real stuff (relic.py). Front = -z, as in icons3d.py; the game's own figures lend their
heads (guardian, fox, stone lion, oni)."""
import colorsys
from relic import *
import relic,base
import icons3d as I
import items3d as X
from icons3d import cut,coin,disc,tor,ringf,bx,star,sph,bow_,gemf,tilt,mv,GO,GD,ST,SD,WO,WD,RE,BL,NA,GR,VI,OR,PA,WH,JA,IN,YE,CY,TE
au=lambda *p:mt('gold',*p);st=lambda *p:mt('steel',*p);ir=lambda *p:mt('iron',*p);br=lambda *p:mt('bronze',*p);le=lambda *p:mt('leather',*p);wd=lambda *p:mt('wood',*p);lq=lambda *p:mt('lacquer',*p);cl=lambda *p:mt('cloth',*p);pa=lambda *p:mt('parch',*p);bo=lambda *p:mt('bone',*p);sn=lambda *p:mt('stone',*p);jd=lambda *p:mt('jade',*p);gm=lambda *p:mt('gem',*p);gl=lambda *p:mt('glow',*p);gs=lambda *p:mt('glass',*p);fu=lambda *p:mt('fur',*p)
_rock=X.rock
def rocky(r,col,seed=1,tris=60,sq=(1,1,1),jag=.28): # the stone an ore sits in is stone; only what sticks in it shines
    p=_rock(r,col,seed,tris,sq,jag)
    if r>=.95 and sq[1]>.5: p.m='stone';g=sum(col)/3;p.C=np.array([[ (g+(c-g)*.62)*.62+.05 for c in col]]*len(p.V));p.sharp=24
    return p
X.rock=rocky
def tone(ps,k=.74,s=1.0): # candy colours become those of old things
    for p in ps: g=p.C.mean(1,keepdims=True);p.C=np.clip((g+(p.C-g)*s)*k,0,1)
    return ps
def auto(ps,first=None,ores=False,k=.74):
    ps=flat(ps)
    for i,p in enumerate(ps):
        if getattr(p,'m',None): continue
        c=p.C.mean(0);mx,mn=c.max(),c.min();s=(mx-mn)/max(mx,1e-4)
        if p.mat=='glow': p.m='gem' if p.sharp<=14 else 'glow';continue
        if first and i==0: p.m=first;tone([p],.8);continue
        if p.sharp<=12 and s>.10: p.m='gem';continue
        if ores: p.m='metal';continue
        q=guess(p)
        if q=='lacquer' and c[1]>=c[0] and c[1]>c[2]*1.15: q='cloth'
        p.m=q
        if q not in('gold','steel'): tone([p],k)
    return ps
def w(kind,rz=0,s=3.0,x=0,y=0,z=0,cutto=None): # a weapon of the game, its flat to the front, s high
    ps,_=base.picture(kind)
    for p in ps: p.rot(0,90,0)
    V=np.vstack([p.V for p in ps]);m=(V.min(0)+V.max(0))/2;k=s/(V[:,1].max()-V[:,1].min())
    for p in ps: p.V=(p.V-m)*k;p.rot(0,0,rz).move(x,y,z)
    return ps
def figure(mod,name,joint='Head',extra=(),mats=None,drop=()): # part of a figure of the game
    M=__import__(mod);f=getattr(M,name)();o=[]
    for q in f.P:
        if q['j']==joint or q['j'] in extra:
            p=q['p'];p.m=None;o.append(p)
    for p in o:
        if p.mat in('glow','bone'): p.m='gem' if p.sharp<=12 else 'glow'
        elif mats: p.m=mats(p) or guess(p)
        else: p.m=guess(p)
        if p.m not in('gold','steel','glow','gem'): tone([p],.86,1.1)
    V=np.vstack([p.V for p in o]);m=(V.min(0)+V.max(0))/2;k=3/(V.max(0)-V.min(0))[:2].max()
    for p in o: p.V=(p.V-m)*k
    return o
# coins: old money, cast, a square hole, signs round it -------------------------------------------------------------------
def cash(R=1.3,a=.34,h=.20,c=GO,glyph=1):
    n=56;V=[];rows=[(0,h*.5),(.10,h*.5),(.12,h*.22),(.80,h*.22),(.84,h*.5),(1,h*.5),(1.03,h*.2)];m=len(rows)
    for s in(-1,1):
        for i in range(n):
            t=i/n*2*pi;q=a/max(abs(math.cos(t)),abs(math.sin(t)))
            for u,z in rows: r=q+(R-q)*u if u<=.12 or u>=.80 else q+(R-q)*u;V.append((math.sin(t)*r,math.cos(t)*r,s*z))
    F=[]
    for k in(0,1):
        o=k*n*m
        for i in range(n):
            j=(i+1)%n
            for b in range(m-1): f=(o+i*m+b,o+i*m+b+1,o+j*m+b+1,o+j*m+b);F.append(f if k else f[::-1])
    for i in range(n):
        j=(i+1)%n;o=n*m;F.append((i*m+m-1,j*m+m-1,o+j*m+m-1,o+i*m+m-1));F.append((j*m,i*m,o+i*m,o+j*m))
    P=[Piece(V,F,c,sharp=34).fix()]
    if glyph:
        from arms import GLYPH,stroke
        for k in range(4):
            q=(.5*(R*.84+a));an=k*pi/2
            for l in GLYPH[(k*2+glyph)%6]: P+=[p.rot(0,90,0).move(math.sin(an)*q,math.cos(an)*q,0) for p in stroke([(x*.17,y*.20) for x,y in l],.075,h*.86,c,'solid')]
    return P
def coins(): return au([p.rot(-64,0,0).move(-.55,-1.25+.24*i,.55) for i in range(4) for p in cash(1.12,.30,.22)],[p.rot(-8,26,14).move(-.62,.38,.35) for p in cash(1.18,.32,.22,glyph=0)],[p.rot(-6,-14,-9).move(.42,-.12,-.75) for p in cash(1.42,.36,.24)])
def arc(R0,R1,a0,a1,c,w=.5,z=0,n=26,cy=0): # a cut of light: wide in the middle, nothing at its ends
    V=[];o=[]
    pts=[(math.sin(math.radians(a))*R0,math.cos(math.radians(a))*R0+cy,z) for a in np.linspace(a0,a1,n)];r=[(w*max(.015,math.sin(i/(n-1)*pi)**.9),.03) for i in range(n)]
    return mt('fire' if w>.3 else 'glow',loft(pts,[(q[0],q[0]*.5) for q in r],c,sides=20,per=1,up=(0,0,1),sharp=80))
def attack(): return w('sword',-43,4.1,.05,-.05,-.3)+arc(1.85,0,-66,88,rgb(255,70,14),.62,.45,cy=-.45)+arc(2.12,0,-54,80,rgb(255,140,40),.34,.30,cy=-.45)+arc(2.22,0,-38,70,rgb(255,226,150),.07,.15,cy=-.45)+gl([star(4,.34*k,.22,rgb(255,190,90),.05,.02,.0).move(x,y,-.2) for x,y,k in((1.95,.35,1),(-1.7,.85,.8),(1.55,-.55,.6))])
def shield_(c=rgb(40,62,120),boss=rgb(70,200,255),trim=GO,crack=False):
    o=[(0,1.62),(.42,1.34),(.95,1.22),(1.30,1.36),(1.32,.35),(1.02,-.62),(.52,-1.30),(0,-1.78)];O_=o+[(-x,y) for x,y in o[-2:0:-1]];S_=lambda k,dy=0:[(x*k,y*k+dy) for x,y in O_]
    P=st(cut(S_(1.06),.34,ST,.08,.08))+lq(cut(S_(.86,.0),.46,c,.05,.22))+(au if trim is GO else st)([loft([(x*.88,y*.88,-.30) for x,y in O_+O_[:1]],[.055]*3,trim,sides=6,per=1,sharp=70)])
    T=au if trim is GO else st
    P+=T([cut([(-.10,1.25),(.10,1.25),(.10,-1.35),(0,-1.5),(-.10,-1.35)],.20,trim,.03).move(0,0,-.38)])
    for s in(-1,1): P+=T([horn([(s*.22,.30,-.46),(s*.62,.55-.26*i,-.48),(s*(1.02-.06*i),.95-.46*i,-.40),(s*(1.10-.08*i),1.32-.52*i,-.34)],[.14,.13,.09,.01],trim,sides=6) for i in range(3)])
    P+=T([ringf(.44,.10,trim).move(0,.10,-.52)])+gm(lathe([(0,.26),(.22,.22),(.36,.05),(.36,-.1),(0,-.12)],boss,10,sharp=10).rot(-90,0,0).move(0,.10,-.52))+T([sph(.09,trim,1,1,.7).move(x*.965,y*.965,-.22) for x,y in O_[::1]])
    return P
def paint(p,fn): p.C=np.array([fn(*v) for v in p.V],float);return p
def seg(x,y,pts,r0,r1): # how deep a point lies in a brush stroke that thins out
    best=-9;n=len(pts)-1
    for i in range(n):
        (ax,ay),(bx_,by)=pts[i],pts[i+1];dx,dy=bx_-ax,by-ay;t=max(0,min(1,((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy)));q=(i+t)/n;best=max(best,(r0+(r1-r0)*q)-math.hypot(x-ax-dx*t,y-ay-dy*t))
    return best
def fox(): # a festival mask of white lacquer: narrow gold eyes, red brush strokes
    W_,R_,G_,B_=rgb(238,230,214),rgb(176,20,26),rgb(214,150,50),rgb(20,14,16)
    M=[([(0,.18),(0,.95)],.05,.17),([(.13,.42),(.34,.82),(.62,1.02)],.03,.10),([(.24,.02),(.60,.20),(.98,.52)],.20,.02),([(.62,-.38),(1.04,-.20)],.075,.01),([(.56,-.56),(.98,-.46)],.065,.01)]
    def col(x,y,z):
        a=abs(x)
        if z>.15: return B_
        d=max(seg(a,y,*m) for m in M);c=mix(W_,R_,max(0,min(1,.5+d/.035)))
        d=seg(a,y,[(.30,.05),(.55,.17),(.80,.34)],.10,.01);c=mix(c,B_,max(0,min(1,.5+d/.03)))
        if z<-1.42 and y>-.62: c=B_
        if abs(y+.80+.10*a)<.028 and z<-.7 and a<.42: c=B_
        return c
    C=Clay().ball((0,.35,.05),(1.02,.80,.62)).ball((.55,-.10,.0),(.55,.52,.45)).ball((-.55,-.10,.0),(.55,.52,.45)).ball((0,-.35,-.55),(.42,.42,.72)).ball((0,-.52,-1.05),(.27,.24,.42)).ball((0,-.86,-.35),(.36,.26,.45))
    o=mt('mask',C.mesh(9000,84,lambda v:col(*v),sharp=80))
    for s in(-1,1):
        e=lathe([(0,1.45),(.16,.95),(.34,.35),(.42,-.1),(0,-.2)],W_,4,sharp=24).rot(0,45,0).scale(1,1,.5).rot(0,0,-s*17).move(s*.66,.98,.05);o+=mt('mask',e)
        o+=mt('mask',lathe([(0,1.05),(.12,.68),(.25,.25),(.30,-.02),(0,-.1)],R_,4,sharp=24).rot(0,45,0).scale(1,1,.4).rot(0,0,-s*17).move(s*.655,1.02,-.13))
        o+=gl(almond_(.21,.055,rgb(255,190,60)).rot(0,-s*26,s*24).move(s*.55,.165,-.60))
        o+=au(loft([(s*.36,.93,-.20),(s*.66,1.02,-.36),(s*.98,.86,-.16)],[.05,.06,.05],GO,sides=6))
        o+=cl(loft([(s*1.02,.10,.1),(s*1.36,-.20,.05),(s*1.22,-.85,-.05),(s*1.40,-1.45,0)],[.05,.06,.06,.05],R_,sides=6))+au(sph(.17,GO).move(s*1.40,-1.50,0),ringf(.10,.035,GO).move(s*1.40,-1.30,0))+cl(lathe([(.05,0),(.10,-.2),(.13,-.55),(0,-.58)],R_,10,sharp=30).move(s*1.40,-1.60,0))
    return o
def almond_(w,h,c): return cut([(-w,0),(-w*.4,h),(w*.4,h*.8),(w,0),(w*.4,-h*.7),(-w*.4,-h)],.06,c,.01)
def helm():
    o=figure('guardians','ember','Head');return o
def ruby(c=rgb(220,20,40),k=1.0): # a heart of cut stone
    a=np.linspace(0,2*pi,29)[:-1];pts=[(16*math.sin(t)**3/14*k,(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))/13*k) for t in a];V=[];F=[];n=len(pts);cy=.05
    for r,z in((1,0),(.72,-.42*k),(.40,-.56*k)): V+=[(x*r,(y-cy)*r+cy,z) for x,y in pts]
    V+=[(x*.6,(y-cy)*.6+cy,.4*k) for x,y in pts]
    for l in(0,1): F+=[(l*n+i,l*n+(i+1)%n,(l+1)*n+(i+1)%n,(l+1)*n+i) for i in range(n)]
    F+=[(i,(i+1)%n,3*n+(i+1)%n,3*n+i)[::-1] for i in range(n)]+[tuple(range(2*n,3*n)),tuple(range(3*n,4*n))[::-1]];return gm(Piece(V,F,c,sharp=9).fix())
def heart(plus=False):
    a=np.linspace(0,2*pi,41);P=ruby()+au([loft([(16*math.sin(t)**3/14*1.05,(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))/13*1.05,-.05) for t in a],[.085]*3,GO,sides=6,per=1,sharp=70)])+au([horn([(s*.2,-1.05,-.05),(s*.85,-1.28,-.05),(s*1.5,-.82,0),(s*1.72,-.05,0)],[.13,.14,.10,.01],GO,sides=6) for s in(-1,1)])
    return P+(st([bx(.30,1.0,.2,WH,.05).move(0,.1,-.62),bx(1.0,.30,.2,WH,.05).move(0,.1,-.62)]) if plus else [])
def glass_orb(c,inner,ring=GO): return gs(sph(1.15,c))+gl(inner)+au([ringf(1.32,.09,ring).rot(0,62,24)])+au([horn([(s*.35,-1.55,-.2),(s*.95,-1.25,-.55),(s*1.12,-.55,-.62)],[.16,.13,.01],ring,sides=6) for s in(-1,1)])
def pearl(): return st([I.cres(1.55,ST,.62,.46,.36,.06).rot(0,0,-28)])+au([horn([(-1.0,-.95,-.1),(-.35,-1.5,-.35),(.55,-1.42,-.4),(1.05,-.85,-.35)],[.02,.14,.14,.01],GO,sides=6)])+mt('pearl',sph(.80,rgb(228,232,255)).move(.36,-.05,-.12))+gl([star(4,.30,.2,rgb(220,235,255),.05,.02,0).move(1.35,.95,-.3)])
def talisman(): 
    O_=[(-.98,1.2),(-.62,1.55),(.62,1.55),(.98,1.2),(.98,-1.2),(.62,-1.55),(-.62,-1.55),(-.98,-1.2)]
    from arms import GLYPH,stroke
    g=[p.rot(0,90,0).move(0,.05,-.26) for l in GLYPH[4] for p in stroke([(x*.62,y*.78) for x,y in l],.13,.14,rgb(210,150,255),'glow')]
    return tilt(au(cut(O_,.26,GO,.06))+lq(cut([(x*.86,y*.90) for x,y in O_],.34,rgb(70,34,110),.04))+gl(g)+au([sph(.10,GO).move(x,y,-.2) for x in(-.66,.66) for y in(-1.18,1.18)])+cl([loft([(0,1.5,0),(.05,1.95,0),(.35,2.05,0)],[.06]*3,rgb(170,30,40),sides=6)]),-12)
def tongue(pts,w,c,c2,sh=(.55,1,.82,.50,.20,.01)): # one flame: round and smooth, its colour runs from the root to the tip
    q=loft(pts,[(w*k,w*k*.62) for k in sh],c,sides=26,per=7,sharp=80,up=(0,0,1));lo,hi=q.V[:,1].min(),q.V[:,1].max();q.C=np.array([mix(c2,c,min(1,max(0,((v[1]-lo)/(hi-lo))*1.25))) for v in q.V]);return q
def flamey(c,c2,s=1,z=0): # a fire of many tongues, dark ones behind, the hot heart in front
    k=mix(c,(0,0,0),.25);o=[]
    for x,h,w,bend,zz,a,b_ in((0,2.0,1.05,.22,.25,k,c),(-.62,1.15,.62,-.30,.20,k,c),(.66,1.35,.58,.30,.22,k,c),(-.98,.25,.36,-.22,.05,k,c),(1.02,.35,.34,.24,.05,k,c),(-.16,1.30,.80,-.20,-.10,c,c2),(.42,.75,.50,.22,-.15,c,c2),(-.55,.45,.44,-.18,-.12,c,c2),(.04,.25,.56,.10,-.32,c2,light(c2,.6))):
        y0=-1.45;H=h-y0;o.append(tongue([(x*.42*s,y0*s,zz*s),((x*.95+bend*.2)*s,(y0+H*.16)*s,zz*s),((x*1.12-bend*.35)*s,(y0+H*.36)*s,zz*s),((x*.92+bend*.30)*s,(y0+H*.60)*s,zz*s),((x*.95-bend*.10)*s,(y0+H*.82)*s,zz*s),((x*1.02+bend*.75)*s,(y0+H)*s,zz*s)],w*s*.62,a,b_))
    o+=[tongue([((x)*s,(y-.16)*s,-.2),((x+.05)*s,y*s,-.2),((x-.03)*s,(y+.22)*s,-.2)],.085*s,c,c2,(.5,1,.01)) for x,y in((-.85,.95),(.98,1.35),(-.42,1.62),(.55,1.72))]
    return mt('fire',o)
def forge(): 
    A_=ir(I.anvil_()[0]);T=st(I.anvil_()[1]);h=I.hammer_(ST,WO,.85);H=wd(h[0])+st(h[1])+au(h[2])
    return mv(A_+T,0,-.55,0)+mv(tilt(H,-38),.55,1.0,-.3)+gl([bx(1.5,.13,.3,rgb(255,120,30),.03).move(-.25,.54,-.1)])+gl([star(4,q,.2,rgb(255,200,110),.05,.02,0).move(x,y,-.6) for x,y,q in((-.75,1.05,.42),(-1.3,.75,.24),(-.35,1.45,.22),(-1.05,1.45,.16))])
def bag():
    b=le(Clay().ball((0,-.35,0),(1.25,1.02,.9)).ball((0,.45,0),(.75,.5,.55)).ball((.5,-.6,-.2),(.6,.6,.6)).ball((-.55,-.55,-.2),(.6,.6,.6)).mesh(2600,60,rgb(112,62,38),sharp=70))
    return b+le(lathe([(.55,0),(.92,.50),(.82,.60),(.45,.1)],rgb(122,70,44),30,wave=lambda a,y:1+.14*math.cos(a*9)).move(0,.62,0))+au([tor(.66,.09,GO).move(0,.62,0),tor(.66,.09,GO).move(0,.80,0)])+cl([loft([(s*.5,.70,-.45),(s*.95,.25,-.72),(s*.75,-.35,-.95)],[.06,.06,.05],rgb(150,30,34),sides=6) for s in(-1,1)])+au([sph(.12,GO).move(s*.75,-.42,-.96) for s in(-1,1)])+au([p.scale(.44).rot(-6,0,0).move(0,-.42,-1.02) for p in cash(1.2,.32,.3)])+au([p.scale(.42).rot(-70,0,20*i).move(.95+.35*i,-1.28+.05*i,-.75) for i in range(2) for p in cash(1.2,.32,.24,glyph=0)])
def chest(open_=False): return wd(I.chest_()[:2])+auto(I.chest_()[2:])
def banner2():
    o=[]
    for s,c in((1,rgb(150,26,34)),(-1,rgb(32,56,120))):
        def f(u,v,s=s): return (-.05-1.25*u,1.05-1.5*v-.18*math.sin(u*3.0)-.1*u,.10*math.sin(u*6+v*2))
        q=wd(loft([(0,-2.2,0),(0,1.35,0)],[.09,.09],rgb(80,46,32),sides=10,per=1))+au([lathe([(0,.62),(.16,.2),(.10,.0),(.17,-.1),(.0,-.2)],GO,6,sharp=14).move(0,1.5,0),sph(.13,GO).move(0,-2.2,0)])+cl([sheet(f,14,10,.05,c,rim=1)])+au([loft([f(u,v) for u in np.linspace(0,1,12)],[.045]*3,GO,sides=5,per=1) for v in(0,1)])+au([ringf(.30,.05,GO).move(-.65,.18,-.10),star(4,.30,.4,GO,.08,.04,.01).move(-.65,.18,-.12)])
        q=tilt(q,-26);q=[p.scale(-1,1,1) if s<0 else p for p in q];o+=mv(q,s*.35,0,-.25*s)
    return o
def laurel(): 
    o=[]
    for s in(1,-1):
        o+=au(bow_(1.45,s*22,s*172,.06,GO));
        for a in range(34,172,15):
            for k in(0,1): o+=au([leaf(.78,.22,mix(GO,GD,.25*k),bend=.35).rot(0,0,-s*(a+(-34 if k else 46))).move(s*math.sin(math.radians(a))*1.45,math.cos(math.radians(a))*1.45,-.07*k)])
    return o+gm(gemf(.62,rgb(60,150,255),8))+au([ringf(.72,.09,GO)])
def scales():
    o=au([lathe([(0,2.0),(.14,1.85),(.10,1.6),(.17,1.45),(.09,1.2),(.09,-1.1),(.20,-1.25),(.75,-1.45),(.85,-1.65),(0,-1.65)],GO,20,sharp=40)])+au([loft([(-1.5,1.10,0),(-.7,1.42,0),(0,1.38,0),(.7,1.42,0),(1.5,1.10,0)],[.05,.09,.12,.09,.05],GO,sides=8)])
    for s in(-1,1): o+=st([loft([(s*1.5,1.08,0),(s*1.5+dx,-.35,dz)],[.025,.025],ST,sides=4,per=1) for dx,dz in((-.6,0),(.6,0),(0,-.55),(0,.55))])+au([lathe([(.72,.06),(.66,-.10),(.40,-.30),(0,-.36),(0,-.28),(.38,-.22),(.62,-.04)],GO,26,sharp=50).move(s*1.5,-.38,0)])
    return o+gm(small_gem(-1.5,-.36,rgb(60,220,150)))+au([p.scale(.34).rot(-70,0,0).move(1.5,-.45+.09*i,0) for i in range(3) for p in cash(1.2,.32,.24,glyph=0)])
def small_gem(x,y,c,s=.42,z=0): return [p.scale(s).move(x,y,z) for p in gemf(1,c,8)]
def hourglass(): return gs(lathe([(0,1.25),(.72,1.22),(.80,.85),(.52,.35),(.10,.0),(.52,-.35),(.80,-.85),(.72,-1.22),(0,-1.25)],rgb(150,190,210),28,sharp=70))+mt('sand',lathe([(0,.45),(.42,.42),(.40,.28),(.07,.0),(0,0)],rgb(240,180,80),22,sharp=60),lathe([(0,-.55),(.45,-.95),(.68,-1.16),(0,-1.18)],rgb(240,180,80),22,sharp=60))+au([lathe([(0,.16),(.98,.16),(1.08,.06),(1.08,-.06),(.98,-.16),(0,-.16)],GO,28,sharp=40).move(0,s*1.42,0) for s in(-1,1)])+au([loft([(math.sin(a)*.92,-1.3,math.cos(a)*.92),(math.sin(a)*.98,0,math.cos(a)*.98),(math.sin(a)*.92,1.3,math.cos(a)*.92)],[.08,.05,.08],GO,sides=8) for a in(.5,.5+pi*2/3,.5+pi*4/3)])
def wing_(c=ST): return st([feather(2.5-.26*i,.40-.02*i,mix(ST,rgb(150,170,210),.12*i),bend=.45).rot(0,0,-22-i*15).move(-1.0+.10*i,-.55-.16*i,-.07*i) for i in range(6)])+au([horn([(-1.35,-1.15,-.2),(-1.05,-.35,-.35),(-.35,.35,-.35),(.75,.95,-.25),(1.55,1.15,-.1)],[.20,.24,.17,.10,.01],GO,sides=7)])+gm(small_gem(-1.0,-.5,rgb(80,210,255),.34,-.62))
def oni(): # a war mask: red lacquer, gold brows and fangs, two black horns with gold tips
    R_,D_,G_=rgb(150,16,20),rgb(60,6,12),rgb(20,12,14)
    def col(x,y,z):
        a=abs(x);c=mix(R_,D_,max(0,min(1,(z+.75)*1.0)))
        if z>.25: return G_
        for m in(([(.62,-.05),(.80,-.55),(.58,-1.0)],.05,.02),([(.25,-.12),(.52,-.42),(.62,-.85)],.045,.015),([(0,.62),(0,1.0)],.02,.07),([(.20,.68),(.42,1.0)],.02,.05)): c=mix(c,D_,max(0,min(1,.5+seg(a,y,*m)/.03)))
        if seg(a,y,[(.24,.10),(.62,.22)],.16,.10)>0: c=G_
        if seg(a,y,[(0,-.72),(.42,-.66)],.22,.12)>0 and z<-.3: c=G_
        return c
    C=Clay().ball((0,.30,0),(1.02,.95,.75)).ball((0,-.55,-.05),(.80,.70,.70)).ball((.52,-.15,-.35),(.36,.32,.40)).ball((-.52,-.15,-.35),(.36,.32,.40)).ball((0,-.12,-.72),(.20,.28,.30)).ball((.15,-.26,-.72),(.17,.15,.2)).ball((-.15,-.26,-.72),(.17,.15,.2)).ball((0,-1.12,-.30),(.36,.24,.36)).ball((.42,.46,-.52),(.36,.16,.26)).ball((-.42,.46,-.52),(.36,.16,.26))
    o=mt('mask',C.mesh(8000,80,lambda v:col(*v),sharp=80))
    for s in(-1,1):
        o+=mt('horn',horn([(s*.56,.95,-.25),(s*.98,1.38,-.35),(s*1.22,1.95,-.15),(s*.98,2.55,.1)],[.27,.22,.14,.01],rgb(34,26,28),sides=14))+au(tor(.27,.07,GO).rot(0,0,-s*38).move(s*.60,1.0,-.26))
        o+=au([horn([(s*(.14+.02*i),.40+.05*i,-.90+.03*i),(s*(.50+.04*i),.62+.10*i,-.82),(s*(.98-.02*i),.70+.24*i,-.45),(s*(1.18-.06*i),1.0+.22*i,-.25)],[.05,.10,.08,.01],GO,sides=6) for i in range(2)])
        o+=gl(almond_(.20,.075,rgb(255,170,40)).rot(0,-s*24,s*16).move(s*.42,.17,-.80))
        o+=mt('bone',horn([(s*.32,-.86,-.62),(s*.36,-.58,-.74),(s*.33,-.28,-.70)],[.09,.07,.01],rgb(236,220,180),sides=8),horn([(s*.16,-.50,-.74),(s*.17,-.68,-.78),(s*.16,-.88,-.74)],[.07,.05,.01],rgb(236,220,180),sides=8),*[bx(.09,.13,.08,rgb(236,220,180),.02).move(s*x,-.52,-.70) for x in(.05,)])
        o+=au(ringf(.13,.05,GO).rot(0,60,0).move(s*1.02,-.35,-.05))+cl(lathe([(.04,0),(.09,-.2),(.14,-.7),(0,-.74)],rgb(150,20,26),10,sharp=30).move(s*1.04,-.5,0))
    return o+gm(lathe([(0,.2),(.17,.1),(.2,0),(0,-.1)],rgb(255,170,40),8,sharp=10).rot(-90,0,0).scale(1,1.4,1).move(0,.86,-.72))
def lantern_(): # a wayfarer's lantern that carries a spirit
    G=GO;o=au([lathe([(0,1.62),(.10,1.55),(.16,1.40),(.30,1.30),(1.12,.92),(1.20,.82),(.72,.80),(0,.80)],G,6,sharp=20),lathe([(0,-1.0),(.78,-1.0),(1.02,-1.10),(1.02,-1.24),(.6,-1.38),(.2,-1.55),(0,-1.75)],G,6,sharp=20),tor(.30,.06,G).rot(90,0,0).move(0,1.92,0)])
    o+=au([loft([(math.sin(a)*.86,.86,math.cos(a)*.86),(math.sin(a)*.94,-.1,math.cos(a)*.94),(math.sin(a)*.86,-1.05,math.cos(a)*.86)],[.075,.055,.075],G,sides=6) for a in [i*pi/3 for i in range(6)]])
    o+=au([horn([(math.sin(a)*1.05,.90,math.cos(a)*1.05),(math.sin(a)*1.35,.92,math.cos(a)*1.35),(math.sin(a)*1.50,1.18,math.cos(a)*1.50)],[.09,.07,.01],G,sides=6) for a in [i*pi/3 for i in range(6)]])
    o+=[p.move(0,-.10,0) for p in flamey(rgb(20,90,255),rgb(120,220,255),.50)]+mt('void',*[sph(.075,IN,1.3,.9,.5).move(s*.15,-.38,-.40) for s in(-1,1)])
    o+=gl([sph(r,rgb(120,210,255)).move(x,y,-1.0) for x,y,r in((-1.25,.1,.09),(1.3,-.45,.07),(-1.05,-.75,.06),(1.15,.45,.05))])
    return o+cl([lathe([(.06,0),(.12,-.15),(.16,-.6),(0,-.64)],rgb(170,28,34),10,sharp=30).move(0,-1.78,0)])
def shards(c=rgb(255,60,50)): return st([p.rot(0,0,-a) for a,l in zip(range(0,360,36),(1.9,1.35)*5) for p in[cut([(-.22,.45),(.22,.45),(.13,l*.7),(0,l),(-.13,l*.7)],.22,ST,.03,.10)]])
def gate():
    R_=rgb(170,34,30);return lq([loft([(s*1.02,-1.6,0),(s*.92,1.0,0)],[.19,.16],R_,sides=14,per=1) for s in(-1,1)],bx(2.5,.22,.26,R_,.04).move(0,.45,0))+ir([bx(.46,.34,.46,rgb(50,48,56),.05).move(s*1.03,-1.55,0) for s in(-1,1)])+lq([loft([(-1.72,1.30,0),(-.9,1.12,0),(0,1.08,0),(.9,1.12,0),(1.72,1.30,0)],[(.17,.24)]*5,R_,sides=6,e=5)])+ir([loft([(-1.85,1.56,0),(-.9,1.34,0),(0,1.29,0),(.9,1.34,0),(1.85,1.56,0)],[(.10,.32)]*5,rgb(44,42,50),sides=6,e=5)])+au([bx(.42,.52,.18,GO,.04).move(0,.78,-.06)])
def torii_isle(): return sn(rock(1.2,rgb(120,96,78),6,130,(1.15,.95,1),.24).move(0,-1.05,0))+mt('cloth',lathe([(0,.28),(1.25,.22),(1.45,.0),(1.25,-.22),(0,-.25)],rgb(86,130,60),28,wave=lambda a,y:1+.08*math.cos(a*5)+.04*math.cos(a*11)).move(0,-.55,0))+[p.scale(.80).move(.15,.95,0) for p in gate()]+sn([rock(.24,rgb(130,126,130),i+3,30,(1,.8,1),.2).move(x,-.25,z) for i,(x,z) in enumerate(((-1.0,-.5),(1.05,-.35),(-.75,-.85)))])+fu([sph(.40,rgb(214,110,140),1.2,.8,1).move(-1.05,.55,.1),sph(.30,rgb(230,140,166),1.2,.8,1).move(-.72,.82,.0)])+wd(loft([(-1.0,-.35,.1),(-.95,.4,.1)],[.08,.06],rgb(80,50,40),sides=7))
def armillary(): return gs(sph(.72,rgb(50,120,190)))+au([ringf(1.42,.07,GO).scale(1,1,1),ringf(1.30,.06,GO).rot(0,58,0),ringf(1.30,.06,GO).rot(0,-58,0),tor(1.36,.08,GO,sq=1.6).rot(18,0,-20)])+br([ringf(1.18,.05,GD).rot(0,90,30)])+au([horn([(0,-1.4,0),(0,-1.75,0),(0,-2.0,0)],[.16,.2,.4],GO,sides=12)])+gl([star(4,.24,.25,rgb(200,240,255),.04,.02,0).move(-.3,.35,-.75)])
def sign(o,c,d=.36): return mt('gem',cut(o,d,c,.03,.24))+au([loft([(x,y,0) for x,y in o+o[:1]],[.055]*3,GO,sides=6,per=1,sharp=70)])
def chev(c,y,m): return m(cut([(-1.35,y-.25),(0,y+.62),(1.35,y-.25),(1.35,y-.72),(0,y+.12),(-1.35,y-.72)],.30,c,.05,.10))
def comma(c,m,rz): return [p.rot(0,0,rz) for p in m([loft([(math.sin(a)*1.25,math.cos(a)*1.25,-.05) for a in np.linspace(-.25,2.55,20)],[.02,.10,.20,.30,.36,.30],c,sides=12,per=1,sharp=70)])]
def mirror(ps): return [q for p in flat(ps) for q in (p,(lambda r:(setattr(r,'m',getattr(p,'m',None)),r)[1])(p.copy().scale(-1,1,1)))]
def shuriken(): return st([p.rot(0,0,a) for a in(0,90,180,270) for p in[cut([(-.16,.3),(.34,.42),(.74,1.0),(.12,1.95),(-.30,1.05)],.20,ST,.04,.10)]])+ir(coin(.46,.36,rgb(60,62,74),b=.05))+au(ringf(.46,.07,GO))+gm([p.rot(-90,0,0).move(0,0,-.2) for p in[lathe([(0,.2),(.2,.1),(.24,0),(0,-.1)],CY,8,sharp=10)]])
def eye(): return bo(Clay().ball((0,0,0),(1.45,.88,.62)).mesh(1800,54,rgb(40,30,48),sharp=70))+gs(coin(.78,.25,rgb(150,40,230),b=.12).move(0,0,-.52))+gl(ringf(.52,.07,rgb(230,150,255)).move(0,0,-.68))+mt('void',cut([(0,.5),(.11,0),(0,-.5),(-.11,0)],.12,IN,.02).move(0,0,-.70))+au([loft([(-1.85,-.12,-.1),(-1.0,.72,-.45),(0,1.0,-.5),(1.0,.72,-.45),(1.85,-.12,-.1)],[.03,.13,.17,.13,.03],GO,sides=8),loft([(-1.85,-.12,-.1),(-.9,-.70,-.42),(0,-.90,-.45),(.9,-.70,-.42),(1.85,-.12,-.1)],[.03,.11,.14,.11,.03],GO,sides=8)])+au([horn([(x*.55,.95-.12*abs(x),-.5),(x*.62,1.4-.12*abs(x),-.45),(x*.75,1.85-.3*abs(x),-.35)],[.12,.09,.01],GO,sides=6) for x in(-1.6,-.8,0,.8,1.6)])+gm([lathe([(0,-.05),(.16,-.3),(.12,-.55),(0,-.75)],rgb(180,90,255),8,sharp=10).move(0,-.95,-.45)])
def rings2(): return au(ringf(.95,.17,GO).rot(0,-28,0).move(-.60,.1,0))+st(ringf(.95,.17,ST).rot(0,34,0).move(.60,-.1,0))+gm(small_gem(-.95,1.05,rgb(255,70,70),.30,-.2),small_gem(.95,-1.02,rgb(80,170,255),.30,-.2))
def portal(c,rim): return rim+gl([p.move(0,0,-.05) for p in I.swirl(c,4,1.12)])+mt('void',coin(1.2,.10,mix(c,(0,0,0),.8),b=.02).move(0,0,.12))+gm([p.scale(.24).move(math.sin(a)*1.42,math.cos(a)*1.42,-.25) for a in(0,pi/2,pi,3*pi/2) for p in[lathe([(0,.5),(.6,.3),(.8,0),(0,-.4)],c,8,sharp=10).rot(-90,0,0)]])
def comet():
    c,h=rgb(255,64,14),rgb(255,190,70);o=sn(rock(.70,rgb(96,60,50),4,110,(1.05,1,1),.24).move(.92,.85,-.2))+gl([p.move(.92,.85,-.2) for p in[]])
    for dx,dy,w,L,a,b_,z in((0,0,1.0,2.9,mix(c,(0,0,0),.25),c,.35),(.10,.55,.52,2.1,c,h,.2),(.50,-.05,.52,2.0,c,h,.2),(.02,.02,.62,1.9,h,light(h,.5),.0)):
        q=tongue([(0,0,z),(.05,.45,z),(-.05,1.0,z),(.06,1.7,z),(-.04,2.3,z),(0,L,z)],w*.78,a,b_,(.75,1,.72,.42,.18,.01)).rot(0,0,135).move(1.1+dx*.6,1.05+dy*.6-.3,0);o+=mt('fire',q)
    return o+mt('fire',tongue([(0,-.7,.1),(0,-.3,.1),(0,.2,.1),(0,.8,.1)],1.05,c,h,(.75,1,.8,.01)).rot(0,0,135).move(1.0,.92,0))
def tome(c=rgb(34,56,104)): 
    b=I.book_(c);return pa(b[0])+le(b[1:4])+au(cut([(-.55,0),(0,.75),(.55,0),(0,-.75)],.10,GO,.03,.05).move(.08,0,-.48))+gm(small_gem(.08,0,rgb(110,210,255),.34,-.62))+au([p for x in(-.80,.98) for y in(-1.22,1.22) for p in[bx(.42,.42,.90,GO,.05).move(x,y,0)]])+au([bx(.55,.24,.92,GO,.05).move(1.0,0,0)])
def lock(): L=I.flat(I.ICON['Lock']());return st(L[:3])+ir(L[3])+au([cut([(-.55,-.15),(.55,-.15),(.42,-1.0),(0,-1.25),(-.42,-1.0)],.12,GO,.04).move(0,.15,-.42)])+mt('void',coin(.17,.14,IN,b=.02).move(0,-.40,-.50),cut([(-.07,0),(.07,0),(.13,-.42),(-.13,-.42)],.12,IN,.02).move(0,-.40,-.50))+au([sph(.09,GO).move(x,y,-.40) for x in(-.78,.78) for y in(.0,-1.18)])
def letter(seal=rgb(160,24,30)): return tilt(pa([bx(2.9,1.95,.16,rgb(226,204,160),.05),cut([(-1.38,.92),(1.38,.92),(0,-.28)],.12,rgb(206,180,134),.03).move(0,0,-.12)])+mt('wax',coin(.46,.24,seal,b=.09).move(0,-.22,-.22),star(4,.28,.4,seal,.12,.06,.02).move(0,-.22,-.36))+au([loft([(-1.44,y,-.03),(1.44,y,-.03)],[.035]*2,GO,sides=5,per=1) for y in(-.96,.96)]),8)
def scrollx(): s=I.flat(I.scroll_());return tilt(pa(s[:3])+au(s[3:7])+auto(s[7:]),8)
def scrollrolled(): L=I.flat(I.ICON['Scroll']());return pa(L[0])+auto(L[1:])
def gift(): g=I.flat(I.gift(rgb(130,22,34),GO));return lq(g[:2])+au(g[2:])
def cog(): L=I.flat(I.cog(SD,BL));return ir(L[0])+br(L[1])+au(L[2])+[p.scale(.42).move(1.35,-1.15,-.25) for p in br(I.flat(I.cog(SD,BL))[0])+au(coin(.5,.8,GO,b=.08))]
def tablet(): 
    from arms import GLYPH,stroke
    return tilt(jd(cut([(-1.55,.62),(-1.25,.85),(1.25,.85),(1.55,.62),(1.55,-.62),(1.25,-.85),(-1.25,-.85),(-1.55,-.62)],.30,rgb(44,112,84),.08))+au([loft([(x,y,-.16) for x,y in((-1.3,.62),(1.3,.62),(1.3,-.62),(-1.3,-.62),(-1.3,.62))],[.04]*3,GO,sides=5,per=1)])+au([p.rot(0,90,0).move(-.78+.78*i,0,-.18) for i in range(3) for l in GLYPH[i+2] for p in stroke([(x*.36,y*.36) for x,y in l],.10,.10,GO,'solid')])+cl([loft([(1.5,0,0),(1.95,.25,0),(2.15,-.3,0),(2.0,-1.0,0)],[.07,.06,.09,.02],rgb(160,28,36),sides=6)]),16)
def sunmoon(): return br(coin(1.62,.22,rgb(120,84,50),b=.05))+au(ringf(1.58,.12,GO))+au([p.rot(0,0,-a) for a in range(-150,31,20) for p in[cut([(-.10,.78),(.10,.78),(0,1.32)],.14,GO,.02,.05).move(0,0,-.14)]])+au(coin(.66,.36,GO,b=.08).move(0,0,-.1))+st([I.cres(.98,ST,.62,.32,.18,.04).rot(0,0,132).move(.12,-.10,-.26)])+gm(small_gem(-.1,.12,rgb(255,170,60),.30,-.42))+au([sph(.09,GO).move(math.sin(a)*1.58,math.cos(a)*1.58,-.12) for a in np.linspace(0,2*pi,13)[:-1]])
def purse_open(): return chest()
def cuirass_():
    from kit import cuirass,pauldron,lames
    o=[]
    for p in flat(cuirass(rgb(46,64,112),GOLD)): o.append(p)
    for p in flat(pauldron(rgb(46,64,112),GOLD)): o+=[p,p.copy().scale(-1,1,1)]
    for p in flat(lames(rgb(46,64,112),GOLD)): o.append(p)
    V=np.vstack([p.V for p in o]);m=(V.min(0)+V.max(0))/2;k=3.2/np.ptp(V,0)[:2].max()
    for p in o: p.V=(p.V-m)*k
    return auto(o)
def clover(c,rim=True,m=jd): 
    o=[]
    for a in(0,90,180,270):
        L=[(0,.05),(.30,.32),(.62,.55),(.80,.92),(.66,1.28),(.34,1.38),(0,1.16),(-.34,1.38),(-.66,1.28),(-.80,.92),(-.62,.55),(-.30,.32)];q=m(cut(L,.26,c,.08,.10))+(au([loft([(x,y,-.02) for x,y in L+L[:1]],[.05]*3,GO,sides=6,per=1,sharp=70)]) if rim else [])
        o+=[p.rot(0,0,a+45) for p in q]
    return o+au(sph(.20,GO,1,1,.8).move(0,0,-.12))+au([loft([(0,-.2,.12),(.12,-1.0,.12),(.62,-1.9,.12)],[.07,.08,.05],GO,sides=7)])
def sight(): return st(ringf(1.32,.13,ST))+au(ringf(1.02,.05,GO))+st([p.rot(0,0,a) for a in(0,90,180,270) for p in[cut([(-.17,1.75),(.17,1.75),(.10,1.1),(0,.55),(-.10,1.1)],.20,ST,.03,.09)]])+gm([lathe([(0,.3),(.24,.18),(.32,0),(0,-.2)],rgb(255,40,40),8,sharp=10).rot(-90,0,0)])
def metalbars(): return br(bx(.72,1.0,.72,rgb(150,96,56),.07).move(-1.0,-.9,0))+st(bx(.72,1.8,.72,ST,.07).move(0,-.5,0))+au(bx(.72,2.7,.72,GO,.07).move(1.0,-.05,0))
def velvet_crown():
    ps,_=base.picture('crown');V=np.vstack([p.V for p in ps]);m=(V.min(0)+V.max(0))/2
    for p in ps: p.V=(p.V-m)*.86
    return ps
def pin(): return gm(lathe([(0,1.05),(.55,.95),(.92,.5),(.92,.05),(.42,-.95),(0,-1.75)],rgb(210,30,44),10,sharp=10))+au([ringf(.62,.10,GO).move(0,.35,-.62),tor(.95,.07,GO).move(0,.28,0)])+st(sph(.30,WH,1,1,.5).move(0,.35,-.78))
def boltx(): return gl(I.bolt(rgb(255,214,90),1.02))+fu([sph(.55,rgb(66,70,92)).move(-.7,1.05,.35),sph(.72,rgb(80,86,110)).move(.05,1.2,.4),sph(.50,rgb(60,64,84)).move(.85,1.0,.35)])
def wavex(): # a breaking wave, foam on its lip
    o=[]
    for (x,y,z),r,w,c in(((.35,.15,0),1.2,.44,rgb(20,90,190)),((-.95,-.55,-.35),.72,.30,rgb(40,150,215))):
        q=loft([(x+math.cos(a)*r*k,y+math.sin(a)*r*k,z) for a,k in [(math.radians(200-i*22),1-.030*i) for i in range(20)]],[w*(.35+.65*min(1,i/5))*(1-.045*max(0,i-6)) if i<19 else .01 for i in range(20)],c,sides=22,per=2,sharp=80);o+=gs(q)
        o+=mt('pearl',[sph(w*(.26+.10*((i*7)%3)),rgb(236,246,255)).move(x+math.cos(a)*(r*k+w*.86),y+math.sin(a)*(r*k+w*.86),z-.1) for i,(a,k) in enumerate([(math.radians(120-i*15),1-.02*i) for i in range(10)])])
    return o+gs(lathe([(0,.18),(1.3,.14),(1.75,-.05),(1.5,-.2),(0,-.24)],rgb(16,70,160),30,wave=lambda a,y:1+.05*math.cos(a*7),sharp=80).move(-.1,-1.15,0))+mt('pearl',[sph(r,rgb(236,246,255)).move(x,y,-.4) for x,y,r in((1.55,1.25,.09),(-.4,1.6,.07),(-1.65,.45,.08))])
def twig(): 
    o=au(loft([(-1.2,-1.6,0),(-.5,-.75,0),(.1,.1,0),(.55,1.0,0)],[.09,.075,.06,.03],GO,sides=8))
    for x,y,a,L in((.52,.95,-24,1.5),(-.45,-.70,46,1.55),(-.35,-.55,-84,1.6),(.10,.10,40,1.45),(.15,.15,-78,1.5)): o+=jd(leaf(L,.42,mix(rgb(30,120,60),rgb(110,190,70),(a+90)/160),bend=.3).rot(0,0,a).move(x,y,-.05))
    return o
def drop(): 
    return gs(lathe([(0,1.55),(.16,.95),(.62,.10),(.88,-.45),(.78,-.98),(.42,-1.25),(0,-1.32)],rgb(20,90,210),34,sharp=80))+au([horn([(0,-1.55,0),(math.sin(a)*.75,-1.30,math.cos(a)*.75),(math.sin(a)*1.05,-.65,math.cos(a)*1.05),(math.sin(a)*.86,.0,math.cos(a)*.86)],[.12,.12,.09,.01],GO,sides=6) for a in np.linspace(0,2*pi,6)[:-1]+pi])+au(sph(.16,GO).move(0,-1.6,0))
def elite(): return au(star(8,1.75,.42,GO,.22,.12,.03))+gm(cut([(0,1.25),(.42,.42),(1.25,0),(.42,-.42),(0,-1.25),(-.42,-.42),(-1.25,0),(-.42,.42)],.42,rgb(110,50,190),.02,.22).move(0,0,-.18))
def vials(c,sh):
    b=I.bottle(c,sh);return gs(b[0])+au(b[1])+wd(b[2])+gl([sph(.10*q,light(c,.5)).move(x,y,-.9) for x,y,q in((.3,-.55,1),(-.15,-.75,.7))])+au([loft([(math.sin(a)*1.02,-.35,-math.cos(a)*1.02) for a in np.linspace(-1.2,1.2,14)],[.05]*3,GO,sides=6,per=1)] if sh in(0,) else [])
def furnace(): L=I.flat(I.ICON['Furnace']());return sn(L[0])+ir(L[1:4])+auto(L[4:])
def awaken(): return au(star(8,1.85,.55,GO,.26,.12,.04))+br(star(8,1.45,.58,rgb(170,100,50),.34,.12,.03,a=pi/8))+gm([lathe([(0,.42),(.42,.32),(.66,.05),(.66,-.1),(0,-.2)],rgb(255,120,30),10,sharp=10).rot(-90,0,0).move(0,0,-.16)])+au(ringf(.72,.10,GO).move(0,0,-.2))+gl([star(4,.34,.25,rgb(255,236,180),.05,.03,0).move(-.15,.18,-.66)])
def ult(): return gm([p.rot(0,0,-a) for a,l in zip(range(0,360,40),(1.95,1.5,1.8)*3) for p in[cut([(-.26,.30),(.26,.30),(.15,l*.65),(0,l),(-.15,l*.65)],.30,rgb(120,50,220),.02,.14)]])+gl(I.bolt(rgb(255,220,110),.92).move(0,0,-.42))
def soul(): return flamey(rgb(30,90,255),rgb(120,210,255),.95)+mt('void',*[sph(.13,IN,1.5,.8,.5).rot(0,0,s*22).move(s*.26,-.72,-.95) for s in(-1,1)])
def dust(): return mt('sand',lathe([(0,1.0),(.32,.78),(.85,.05),(1.4,-.55),(1.62,-.80),(0,-.85)],rgb(226,160,60),30,wave=lambda a,y:1+.08*math.cos(a*5+y*4)+.03*math.cos(a*13)))+au([rock(.16+.05*(i%3),GO,i,16,(1,1,1),.25).move(x,y,z) for i,(x,y,z) in enumerate(((-.6,-.35,-.75),(.45,-.2,-.72),(.1,.35,-.42),(-1.0,-.68,-.6),(.95,-.6,-.75),(-.15,-.62,-1.05)))])+gl([star(4,q,.18,rgb(255,232,160),.04,.02,0).move(x,y,-.9) for x,y,q in((-.55,1.0,.42),(.65,.75,.30),(.05,1.5,.22),(-1.2,.25,.2),(1.25,.05,.2))])
def setting(ps,m,g):
    for q in ps:
        c=q.C.mean(0)
        if np.allclose(c,g,atol=.10) or (q.m in('lacquer','cloth') and q.sharp<=16): q.m='gem'
        elif np.allclose(c,m,atol=.08): q.m='gold' if m[0]>.9 and m[2]<.45 else 'metal'
    return ps
def j(p,m,g): return setting(auto(X.PLACE[p](m,g,[]),k=1),m,g)
def necklace_():
    o=au([tor(.13,.045,GO,sq=1).rot(90 if i%2 else 0,0,0).rot(0,0,-a).move(math.sin(math.radians(a))*1.35,math.cos(math.radians(a))*1.35+.55,-.05) for i,a in enumerate(range(-150,151,10))])
    return o+au([horn([(s*.10,-.55,-.2),(s*.62,-.50,-.25),(s*.92,-.95,-.2),(s*.70,-1.55,-.15)],[.12,.13,.09,.01],GO,sides=6) for s in(-1,1)])+au(ringf(.56,.11,GO).move(0,-1.12,-.22))+gm([p.scale(.52).move(0,-1.12,-.30) for p in gemf(1,rgb(30,190,130),8)])+gm(lathe([(0,.1),(.16,-.15),(.12,-.4),(0,-.62)],rgb(30,190,130),8,sharp=10).move(0,-1.72,-.2))
def bell(): return br([lathe([(0,1.25),(.35,1.2),(.70,.95),(.82,.3),(.92,-.5),(1.22,-1.0),(1.18,-1.12),(.9,-1.05),(0,-.95)],rgb(150,100,56),34,sharp=50)])+au([tor(r,.07,GO).move(0,y,0) for r,y in((.76,.75),(.90,-.35),(1.18,-1.04))]+[ringf(.26,.09,GO).move(0,1.48,0)])+au([sph(.10,GO).move(math.sin(a)*.86,.2,-math.cos(a)*.86) for a in(-.9,-.45,0,.45,.9)])+ir(sph(.24,rgb(60,56,60)).move(0,-1.2,0))
def medal(): L=I.flat(I.ICON['Medal']());return cl(L[:2])+au(L[2:])
def titlex(): L=I.flat(I.ICON['Titles']());return cl(L[:2])+au(L[2])+lq(L[3])+au(L[4:])
def tup(): return au(cut([(0,1.6),(1.05,.15),(.42,.42),(.34,-1.5),(0,-1.15),(-.34,-1.5),(-.42,.42),(-1.05,.15)],.30,GO,.04,.16))
T=dict(Guardians=helm,Awaken=awaken,Summons=lantern_,Beasts=fox,Quests=scrollx,Titles=titlex,Realms=torii_isle,Rebirth=lambda:comma(GO,au,0)+comma(rgb(120,60,200),lambda *a:mt('enamel',*a),180)+gl(sph(.36,rgb(220,170,255))),
 Relic=lambda:gm(mv(gemf(1.35,rgb(40,200,150),8),0,.1,0))+au([tor(1.32,.09,GO).move(0,.28,0)])+au([horn([(math.sin(a)*1.3,.25,-math.cos(a)*1.3),(math.sin(a)*1.05,-.55,-math.cos(a)*1.05),(0,-1.4,0)],[.10,.09,.05],GO,sides=6) for a in np.linspace(0,2*pi,7)[:-1]]),
 Settings=cog,Codes=tablet,Daily=sunmoon,Coin=coins,Chi=lambda:glass_orb(rgb(30,110,220),mv(I.swirl(rgb(190,240,255),3,.92),0,0,-.98)),Gifts=gift,Invite=letter,Star=lambda:au(star(5,1.75,.46,GO,.34,.30,.03)),Lock=lock,
 Auto=lambda:mirror([])+comma(ST,st,0)+comma(ST,st,180)+w('dagger',-40,1.7,0,0,-.2),Scroll=scrollrolled,Techniques=shuriken,Eyes=eye,Admin=velvet_crown,Ult=ult,Pearl=pearl,Seal=talisman,Soul=soul,Dust=dust,Forge=forge,Bag=bag,Store=chest,Party=banner2,
 Duel=lambda:w('sword',42,4.0,0,0,.25)+w('katana',-42,4.0,0,0,-.3),Season=laurel,Status=cuirass_,Trade=scales,Mail=lambda:letter(rgb(40,60,130)),Book=tome,Medal=medal,Trophy=lambda:auto(I.flat(I.ICON['Trophy']())),Chest=chest,Clock=hourglass,
 Info=lambda:mt('enamel',coin(1.45,.34,rgb(30,60,120),b=.08))+au([ringf(1.45,.14,GO),bx(.36,1.15,.3,GO,.06).move(0,-.30,-.22),sph(.24,GO,1,1,.7).move(0,.68,-.28)]),Check=lambda:sign([(-1.5,.10),(-1.0,.55),(-.42,-.10),(1.15,1.45),(1.6,1.15),(-.38,-1.15)],rgb(40,170,90)),
 Cancel=lambda:[p.rot(0,0,45) for p in sign([(-.30,1.6),(.30,1.6),(.30,.30),(1.6,.30),(1.6,-.30),(.30,-.30),(.30,-1.6),(-.30,-1.6),(-.30,-.30),(-1.6,-.30),(-1.6,.30),(-.30,.30)],rgb(190,30,40))],Plus=lambda:sign([(-.36,1.5),(.36,1.5),(.36,.36),(1.5,.36),(1.5,-.36),(.36,-.36),(.36,-1.5),(-.36,-1.5),(-.36,-.36),(-1.5,-.36),(-1.5,.36),(-.36,.36)],rgb(40,170,90)),
 Upgrade=lambda:chev(GO,.62,au)+chev(rgb(180,110,60),-.42,br),Arrow=lambda:tilt(tup(),-90),Event=comet,Bell=bell,Heart=heart,Health=lambda:heart(True),Shield=shield_,Guard=lambda:shield_(rgb(80,86,104),rgb(255,190,70),ST),Luck=lambda:clover(rgb(34,120,62)),
 Crit=sight,Critdmg=lambda:shards()+w('dagger',-42,3.0,0,0,-.35)+gl(arc(1.75,0,-60,60,rgb(255,70,50),.18,.2)),Strike=attack,Break=lambda:shield_(rgb(70,74,92),rgb(60,64,80),ST)+gl(cut([(.12,1.6),(-.30,.5),(.12,.3),(-.25,-.5),(.02,-.55),(-.06,-1.7),(.38,-.35),(.14,-.3),(.46,.5),(.12,.55),(.5,1.4)],.16,rgb(255,110,30),.01).move(0,0,-.72)),
 Speed=wing_,Spirit=lambda:flamey(rgb(0,180,130),rgb(150,255,200),.95),Damage=lambda:w('greatsword',-43,4.1)+arc(1.9,0,-62,84,rgb(230,10,20),.60,.45,cy=-.5)+arc(2.2,0,-40,72,rgb(255,120,100),.07,.2,cy=-.5),Bond=rings2,Summon=lambda:portal(rgb(170,80,255),br(ringf(1.42,.22,GD))+au(ringf(1.64,.06,GO))),
 Weapon=lambda:w('sword',-43,4.1),Crown=velvet_crown,Necklace=necklace_,Jade=lambda:jd(ringf(1.05,.36,rgb(70,190,130)).move(0,-.3,0))+au([ringf(1.05,.10,GO).move(0,-.3,-.30),sph(.17,GO).move(0,1.05,0),sph(.14,GO).move(0,-1.75,0)])+cl([loft([(0,.9,0),(0,1.75,0)],[.06,.06],rgb(170,30,40),sides=6,per=1),*[loft([(x,-1.8,0),(x*2.2,-2.6,0)],[.08,.03],rgb(170,30,40),sides=6,per=1) for x in(-.12,0,.12)]]),
 Ring=lambda:j('ring',rgb(250,196,84),rgb(60,120,255)),Bracelet=lambda:j('bracelet',rgb(250,196,84),rgb(230,40,60)),Earring=lambda:j('earring',rgb(250,196,84),rgb(40,200,140)),Belt=lambda:[setattr(q,'m','leather' if q.m in('lacquer','cloth') and i==0 else q.m) or q for i,q in enumerate(j('belt',rgb(250,196,84),rgb(200,40,40)))],
 core=lambda:gs(sph(.9,rgb(255,120,30)))+gl(sph(.42,rgb(255,220,140),1,1,.6).move(0,0,-.75))+au([ringf(1.3,.11,GO).rot(0,58,24),ringf(1.3,.11,GO).rot(0,-58,-24)]),mat=lambda:auto(I.flat(I.ICON['mat']())),flask1=lambda:vials(rgb(210,30,50),0),flask2=lambda:vials(rgb(40,110,230),1),flask3=lambda:vials(rgb(230,170,50),2),flask4=lambda:vials(rgb(140,60,220),3),
 Furnace=furnace,Crucible=lambda:auto(I.flat(I.ICON['Crucible']()),k=.6),Mould=lambda:auto(I.flat(I.ICON['Mould']()),'stone'),Anvil=lambda:ir(I.anvil_()[0])+st(I.anvil_()[1]),Hammer=lambda:w('hammer',-38,4.0),Quench=lambda:[setattr(q,'m','wood') or q if i==0 else q for i,q in enumerate(auto(I.flat(I.ICON['Quench']())))],Brew=lambda:ir(I.flat(I.ICON['Brew']())[:2])+auto(I.flat(I.ICON['Brew']())[2:]),
 Earth=lambda:sn(rock(1.35,rgb(120,88,64),4,120,(1.1,.9,1),.24))+auto(I.flat(I.ICON['Earth']())[1:]),Fire=lambda:flamey(rgb(255,60,10),rgb(255,200,60)),Storm=boltx,Water=drop,
 Void=lambda:mt('void',sph(.95,rgb(30,14,60)))+gl([p.move(0,0,-.1) for p in I.swirl(rgb(170,80,255),3,1.75)])+gm(small_gem(0,0,rgb(200,140,255),.34,-.95)),Pure=lambda:st(star(4,1.85,.30,WH,.26,.20,.02))+gm(gemf(.55,rgb(200,240,255),8))+au(ringf(.72,.07,GO)),Wave=wavex,Leaf=twig,LeafOld=lambda:jd(tilt([leaf(3.2,.95,rgb(70,170,80),bend=.35).move(0,-1.5,0)],-32)),Boss=oni,Elite=elite,Lucky=lambda:clover(GO,False,au),
 Rank=lambda:chev(GO,.95,au)+chev(ST,.05,st)+chev(rgb(180,110,60),-.85,br),World=armillary,Pin=pin,Portal=lambda:portal(rgb(40,210,170),ir(ringf(1.42,.24,SD))+st(ringf(1.68,.05,ST))),Chart=metalbars,Vip=velvet_crown,Home=gate)
for i in range(1,9): T['ore%d'%i]=lambda i=i:[setattr(p,'m','gem' if p.mat=='glow' or (i==5) else ('stone' if q==0 and i in(1,) else 'steel' if i in(3,) else 'stone')) or p for q,p in enumerate(I.flat(I.ore(i)))]
T['v7']=lambda:[p.move(0,.25,0) for p in flamey(rgb(40,110,255),rgb(150,230,255),.80)]+au([horn([(math.sin(a)*.35,-1.25,math.cos(a)*.35),(math.sin(a)*1.05,-1.05,math.cos(a)*1.05),(math.sin(a)*1.25,-.35,math.cos(a)*1.25)],[.13,.12,.01],GO,sides=6) for a in np.linspace(0,2*pi,6)[:-1]+pi])
T['v8']=lambda:[p.scale(.85).move(0,-.45,-.1) for p in ruby(rgb(200,14,26))]+[p.move(0,.72,.25) for p in flamey(rgb(255,60,10),rgb(255,200,60),.62)]
X.IT['brew_fortune']=lambda:X.flask_(WH,3,[setattr(p,'m',p.m) or p for p in clover(rgb(60,170,70))])
def ores(n):
    o=I.flat(X.IT[n]());k=int(n[1:]) if n[1:].isdigit() else 0
    return auto(o,None,True)
def thing(n):
    if n in T: ps=T[n]()
    elif n.startswith('brew_'):
        c=dict(chi=(70,200,250),coins=(255,176,40),might=(230,40,40),ward=(60,150,220),fortune=(80,200,90),harvest=(200,120,50),spirit=(150,90,240),bond=(240,90,150)).get(n[5:],(120,120,220));ps=vials(rgb(*c),dict(chi=0,coins=1,might=2,ward=0,fortune=3,harvest=1,spirit=3,bond=0).get(n[5:],0))+[p for p in auto(I.flat(X.IT[n]())[len(I.flat(X.flask_(WH,0,[]))):])]
    elif '_' in n:
        p,s=n.split('_');m,g,fn=X.SET[s];ps=auto([q for q in I.flat(X.PLACE[p](m,g,I.flat(fn())))],k=.95)
        setting(ps,m,g)
    else: ps=ores(n)
    ps=flat(ps)
    for p in ps: k=getattr(p,'m',None);p.scale(-1,1,1);p.m=k
    flatones={'Check','Cancel','Plus','Upgrade','Arrow','Info','Rebirth','Auto','Crit','Duel','Strike','Weapon','Damage','Rank','Trade','Portal','Summon'}
    return ps,dict(ry=180 if n in flatones else 196,rx=-2 if n in flatones else -9)
