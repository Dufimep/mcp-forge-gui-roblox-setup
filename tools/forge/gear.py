"""What players forge: a weapon and a crown of every realm, and the pieces of limited recipes (folder Gear).
Weapons: the fist at the origin, pointing up, edge to the front. Crowns: the middle of the head at the origin, a head one
stud in radius, face to the front (-z). The game scales both to the character."""
from kit import *
import weapons as W
from wild import star
def make(name,*ps):
    f=Figure(name,None);f.folder='Gear';f.joint('Body',(0,0,0));L=[]
    def flat(q):
        for x in q:
            if isinstance(x,(list,tuple)): flat(x)
            else: L.append(x)
    flat(ps);f.add('Body',*L);return f
O=(0,0,0)
def ribbon(at,c,s=1,L=2.2,w=.22): x,y,z=at;return loft([(x,y,z),(x+s*.45,y-L*.35,z+.35),(x+s*.2,y-L*.7,z+.45),(x+s*.55,y-L,z+.8)],[(w*.8,.05),(w,.05),(w*.85,.05),(.03,.03)],c,sides=4)
def band(r,y,h,col,mat='solid',sz=1.06,n=24,out=.12): return lathe([(r,h/2),(r+out,h/2-.04),(r+out,-h/2+.04),(r,-h/2)],col,n,sz=sz,mat=mat).move(0,y,.04)
def spot(a,r,y,sz=1.06): a=math.radians(a);return (math.sin(a)*r,y,-math.cos(a)*r*sz+.04)
def around(fn,n,r,y,a0=0,a1=360,face=True,lean=0): # fn(i,t) grows along +y; set round the head, leaning out
    o=[]
    for i in range(n):
        full=abs(a1-a0)>=360;t=i/(n if full else max(1,n-1));a=a0+(a1-a0)*t
        for p in [fn(i,t)] if not isinstance(fn(i,t),list) else fn(i,t): o.append(p.rot(lean,0,0).rot(0,-a,0).move(*spot(a,r,y)))
    return o
STEEL2=rgb(196,206,222);BONE=rgb(236,226,200)
# weapons -------------------------------------------------------------------------------------------------------------
def w1():
    G,D=rgb(150,240,120),rgb(60,130,60);o=W.spear(O,G,rgb(220,255,190),.8,3.6)
    o+=[lathe([(.2,.09),(.25,0),(.2,-.09)],rgb(120,170,80),8).move(0,y,0) for y in(-3.2,-2.0,2.4,3.6,4.8)]+[leaf(1.3-.2*i,.26,mix(D,G,.25*i),bend=.5).rot(0,0,s*(58+14*i)).move(0,4.6-.75*i,0) for i in range(3) for s in(-1,1)];return make('w1',o,ribbon((.1,5.7,.1),rgb(230,250,210)))
def w2():
    R,Y_=rgb(255,96,40),rgb(255,190,70);b,e=blade_=W.blade(O,8.8,.78,rgb(58,44,52),R,1.7,serr=.16,belly=.14);o=[*W.grip(O,rgb(110,30,24),GOLD,-2.3),W.tsuba(O,rgb(70,54,60),n=4,wob=.24,r=.95),b,e]
    o+=[slab([(-.10,0),(.10,.5),(-.06,1.0),(.12,1.6),(0,2.2),(-.16,1.5),(.02,.95),(-.18,.45)],.34,Y_,'glow').rot(0,90,0).move(0,2.6+2.1*i,-.05-.25*i*i*.5) for i in range(3)]
    return make('w2',o,ribbon((0,-2.4,.1),R,1,2.4),ribbon((0,-2.4,.1),Y_,-1,1.8))
def w3():
    C,S=rgb(120,226,255),rgb(214,228,240);b,e=W.blade(O,8.2,.46,rgb(190,214,240),C,1.2);o=[*W.grip(O,rgb(34,48,92),S,-1.9),W.tsuba(O,S,n=8,wob=.12),b,e]
    o+=[feather(1.5-.25*i,.28,rgb(236,246,255),C,bend=.3).rot(0,90,0).rot(s*(150-20*i),0,0).move(s*.12,1.1,.35) for i in range(3) for s in(1,)]+[slab([(-.1,1.0),(.22,.25),(.04,.22),(.16,-.7),(-.22,.08),(-.02,.12)],.3,rgb(255,240,140),'glow').rot(0,90,0).move(0,2.6,.02)]
    return make('w3',o,ribbon((0,-2.0,.1),C,1,1.8,.16))
def w4():
    P,L=rgb(255,190,226),rgb(150,120,220);o=W.bow(O,P,L);o+=[slab([(math.cos(a)*1.0,math.sin(a)*1.0) for a in np.linspace(-2.2,2.2,13)]+[(math.cos(a)*.82-.36,math.sin(a)*.84) for a in np.linspace(1.75,-1.75,11)],.16,rgb(255,246,214),'glow',ridge=.05).rot(0,-90,0).move(0,0,-1.1)];return make('w4',o,ribbon((0,-1.0,-.3),P,1,2.0))
def w5():
    C,V=rgb(150,236,226),rgb(255,226,150);o=W.shaft(O,-3.8,4.6,.18,rgb(236,240,246),GOLD);b,e=W.blade((0,3.6,0),4.6,.85,rgb(206,232,238),C,1.6,tip=.66,belly=.2);o+=[b,e]
    o+=[curl((s*.55,4.5,.0),.62,.17,rgb(246,250,255),1.3,1.6 if s<0 else 1.5,s) for s in(-1,1)]+[slab([(math.sin(i/8*2*pi+.39)*.5,math.cos(i/8*2*pi+.39)*.5) for i in range(8)],.42,GOLD,ridge=.06).rot(0,90,0).move(0,5.0,0),gem((.28,5.0,0),.26,C).rot(0,90,0,at=(.28,5,0)),gem((-.28,5.0,0),.26,C).rot(0,90,0,at=(-.28,5,0))]
    return make('w5',o,ribbon((.1,4.4,.2),V,1,2.6),ribbon((-.1,4.4,.2),V,-1,2.0))
def w6(): return make('w6',W.frostaxe(O,rgb(130,220,255),rgb(255,255,255)))
def w7():
    T,C=rgb(64,232,220),rgb(255,130,120);o=W.trident(O,T,C);o+=[horn([(s*.15,4.6-.8*i,0),(s*(.75-.1*i),4.9-.8*i,.1),(s*(.95-.1*i),5.5-.8*i,.05)],.17,C,rgb(255,210,190)) for i in range(3) for s in(-1,1)]+[lathe([(0,.34),(.34,0),(0,-.34)],rgb(250,246,255),10).move(0,5.1,-.55)];return make('w7',o)
def w8():
    A=rgb(255,176,50);o=W.sunblade(O,A,rgb(80,200,220));o+=[slab([(-.3,0),(.3,0),(.16,1.6),(0,2.0),(-.16,1.6)],.36,rgb(214,150,60),ridge=.04).rot(0,90,0).move(0,2.4,0)];return make('w8',o,ribbon((0,-2.0,.1),rgb(80,200,220),1,2.0))
def w9():
    G,M=rgb(120,255,190),rgb(200,110,230);x=W.shaft(O,-4.6,6.6,.18,rgb(96,72,60),rgb(210,196,160));o=[*x]
    q=[p for p in W.scythe(O,G,M)][5:]
    s=W.scythe(O,G,M);o=x+[p for p in s[len(x):len(x)+2]]
    for i,(r,at,t) in enumerate(((1.15,(0,6.6,.15),-12),(.7,(0,5.6,.75),-34),(.52,(0,4.7,-.55),30))): # caps on the shaft
        cap=lathe([(0,.72),(.45,.62),(.82,.3),(1,-.05),(.86,-.16),(.3,-.05)],M,14).paint(lambda v,c:mix(M,rgb(255,214,250),max(0,min(1,v[1]*1.1))));dots=[lathe([(0,.1),(.15,0),(0,-.1)],G,7,mat='glow').rot(0,0,-38).move(.56,.52,0).rot(0,a+20*i,0) for a in range(0,360,72)]
        o+=[p.scale(r,r,r).rot(t,0,0).move(*at) for p in[cap,*dots,lathe([(.26,.0),(.2,-.9)],rgb(250,240,220),8)]]
    return make('w9',o)
def w10():
    A=rgb(255,120,50);o=W.hammer(O,A,A);o+=[horn([(s*.9,6.4,z),(s*1.9,7.2,z),(s*1.9,8.3,z*.6)],.32,rgb(60,60,74)) for s in(-1,1) for z in(-.9,.9)];return make('w10',o,ribbon((0,4.8,.2),rgb(180,40,34),1,2.4,.3))
def w11(): return make('w11',W.rapier(O,rgb(255,60,96),rgb(150,14,46)))
def w12(): return make('w12',W.prismlance(O,rgb(170,240,255),rgb(255,150,230)))
def w13():
    G=rgb(130,255,190);b,e=W.blade(O,9.0,1.0,BONE,G,.7,tip=.8,base=.6,belly=.12,serr=.18,th=.17);o=[*W.grip(O,rgb(60,56,70),rgb(170,160,130),-2.4),b,e]
    # a skull on either flat of the blade
    k=Clay().ball((0,.22,0),(.70,.66,.62)).ball((0,-.42,-.16),(.44,.40,.42),k=.25).cut((.28,.10,-.62),(.22,.2,.34),k=.06).cut((-.28,.10,-.62),(.22,.2,.34),k=.06).cut((0,-.2,-.66),(.09,.14,.3),k=.04)
    for r in(90,-90): o+=[k.mesh(420,48,BONE).rot(0,r,0).move(-.12 if r==90 else .12,2.0,-.1)]+[lathe([(0,.15),(.13,0),(0,-.15)],G,7,mat='glow').move(x,2.1,-.56).rot(0,r,0,at=(0,2.1,0)).move(-.10 if r==90 else .10,0,-.1) for x in(-.28,.28)]
    o+=[horn([(0,1.3,s*.6),(0,1.7,s*1.5),(0,2.8,s*1.9)],.24,BONE) for s in(-1,1)]
    return make('w13',o,ribbon((0,-2.5,.1),rgb(70,64,90),1,2.2))
def w14():
    B,Y_=rgb(130,160,255),rgb(255,236,150);o=W.shaft(O,-4,5.8,.17,rgb(30,32,72),GOLD);o+=halo((0,7.5,0),1.5,GOLD,rays=0,mat='solid',inner=.13);o+=[q.rot(0,62,0,at=(0,7.5,0)) for q in halo((0,7.5,0),1.15,B,rays=0,inner=.09)]
    o+=[slab([(math.sin(k/10*2*pi)*(.86 if k%2==0 else .36),math.cos(k/10*2*pi)*(.86 if k%2==0 else .36)) for k in range(10)],.2,Y_,'glow',ridge=.22).move(0,7.5,0)]+[lathe([(0,r),(r*.72,r*.7),(r,0),(r*.72,-r*.7),(0,-r)],c,10).move(math.sin(a)*1.5,7.5+math.cos(a)*1.5,0) for a,r,c in((.7,.3,rgb(255,140,110)),(2.7,.22,rgb(140,230,220)),(4.4,.36,rgb(150,130,240)))]
    o+=[flame([(0,5.9,.1),(s*.6,5.0,.5),(s*.35,3.9,.7),(s*.7,2.8,1.1)],.24,B,rgb(230,240,255)) for s in(-1,1)];return make('w14',o)
def w15(): return make('w15',W.eclipseblade(O,rgb(180,90,255),rgb(255,120,220)))
def w_frost():
    I,R=rgb(150,226,255),rgb(214,60,70);b,e=W.blade(O,8.8,.86,rgb(232,244,255),I,.8,belly=.16,tip=.76);o=[*W.grip(O,R,GOLD,-2.3),b,e]
    o+=[slab([(-.07,-1),(.07,-1),(.07,1),(-.07,1)],.42,I if k%1 else rgb(255,255,255),'glow').rot(0,0,k*60).scale(1.0,1.0,1).rot(0,90,0).move(0,2.0,0) for k in range(3)]+[slab([(-.05,0),(.28,.3),(.2,.36),(0,.16),(-.2,.36),(-.28,.3)],.42,rgb(255,255,255),'glow').move(0,.55,0).rot(0,0,k*60).rot(0,90,0).move(0,2.0,0) for k in range(6)]
    for s in(-1,1): # two bells on a cord
        bell=lathe([(0,.62),(.2,.56),(.3,.2),(.44,-.12),(.56,-.3),(.5,-.36),(0,-.3)],GOLD,12);o+=[bell.rot(0,0,s*12).move(s*.55,.15,.25),lathe([(0,.14),(.14,0),(0,-.14)],rgb(150,100,30),7).move(s*.62,-.25,.25),loft([(0,1.0,.1),(s*.35,1.05,.3),(s*.5,.7,.25)],[.05]*3,R,sides=4)]
    o+=[horn([(0,1.25,s*.4),(0,1.35,s*1.1),(0,2.1,s*1.7)],.26,rgb(210,238,255),rgb(255,255,255)) for s in(-1,1)]+[slab([(0,0),(-.75,.42),(-.85,-.36)],.2,R,ridge=.08).move(0,-2.75,0),slab([(0,0),(.75,.42),(.85,-.36)],.2,R,ridge=.08).move(0,-2.75,0)]
    return make('w_frost',o)
# crowns --------------------------------------------------------------------------------------------------------------
def k1():
    S,D=rgb(226,198,130),rgb(150,112,62);o=[lathe([(0,1.62),(.3,1.45),(1.1,1.05),(2.0,.52),(2.36,.24),(2.3,.12),(1.2,.62),(0,.9)],S,30,wave=lambda a,y:1+.012*math.cos(a*15)).paint(lambda v,c:mix(S,D,.5*(math.hypot(v[0],v[2])*3.1%1>.62)))]
    o+=[lathe([(2.3,.07),(2.44,0),(2.3,-.07)],D,30).move(0,.2,0),lathe([(0,.24),(.16,.12),(.2,-.1)],rgb(190,50,50),8).move(0,1.62,0)]+[leaf(1.0,.24,rgb(110,190,90) if i%2 else rgb(70,150,70),bend=.6).rot(0,0,-70-22*i).rot(0,-28,0).move(1.0,1.15,-.55) for i in range(3)]
    o+=[loft([(s*1.1,.45,0),(s*1.12,-.5,-.1),(s*.45,-1.12,-.35)],[.05]*3,rgb(190,50,50),sides=5) for s in(-1,1)];return make('k1',o)
def k2():
    K,R,Y_=rgb(62,48,58),rgb(255,96,40),rgb(255,196,80);o=[band(1.0,.42,.34,K),band(1.05,.42,.12,R,'glow'),gem((0,.46,-1.24),.26,Y_)]
    for s in(-1,1):
        P=[(s*.78,.62,-.45),(s*1.6,1.15,-.55),(s*1.95,2.1,-.35),(s*1.45,2.95,-.2)];o+=[horn(P,.36,K,R,sides=7),horn([(s*.98,.42,-.1),(s*1.65,.62,.1),(s*1.9,1.15,.35)],.2,K,R)]
        o+=[flame([(s*.9,.8,.2),(s*1.15,1.6,.45),(s*.95,2.3,.75)],.24,R,Y_)]
    o+=[slab([(-.3,0),(.3,0),(.1,.55),(0,.9),(-.1,.55)],.14,K,ridge=.08).move(0,.62,-1.12)];return make('k2',o)
def k3():
    C,S=rgb(110,220,255),rgb(236,246,255);o=[band(1.0,.38,.36,rgb(40,56,108)),band(1.04,.38,.09,rgb(255,226,120),'glow'),slab([(-.1,.55),(.24,.12),(.05,.1),(.16,-.45),(-.24,-.02),(-.03,0)],.18,rgb(255,236,140),'glow').move(0,.42,-1.24)]
    for s in(-1,1): o+=[feather(1.9-.34*i,.34,S if i%2==0 else rgb(150,196,240),C,bend=.35).rot(38+20*i,0,0).rot(0,0,-s*(22+6*i)).move(s*1.08,.42+.05*i,.0+.12*i) for i in range(4)]+[lathe([(0,.1),(.24,.08),(.28,0),(.24,-.08),(0,-.1)],GOLD,10).rot(0,0,90).move(s*1.16,.42,-.02)]
    o+=[loft([(s*.12,.35,1.1),(s*.45,-.35,1.55),(s*.3,-1.1,1.75),(s*.7,-1.8,2.1)],[(.16,.05),(.2,.05),(.16,.05),(.03,.03)],rgb(60,90,170),sides=4,tip=C) for s in(-1,1)];return make('k3',o)
def k4():
    L,P=rgb(244,236,255),rgb(214,150,240);o=[band(1.0,.5,.16,rgb(190,170,230))]
    for s in(-1,1):
        ear=[(-.62,0),(-.5,.9),(-.1,1.75),(.34,1.0),(.58,0)];o+=[slab([(a*s,b) for a,b in ear][::s],.3,L,ridge=.2).paint(lambda v,c:mix(L,P,max(0,min(1,(v[1]-.9)/.8)))).rot(8,-s*16,-s*16).move(s*.72,.72,-.06),slab([(a*s*.56,.12+b*.66) for a,b in ear][::s],.16,rgb(255,150,206),ridge=.2).rot(8,-s*16,-s*16).move(s*.74,.72,-.19)]
        o+=[lathe([(0,.16),(.13,0),(0,-.24)],rgb(255,226,150),7).move(s*1.12,.02,-.1),loft([(s*1.1,.45,-.08),(s*1.12,.1,-.1)],[.035,.035],GOLD,sides=4)]
    o+=[slab([(math.cos(a)*.34,math.sin(a)*.34) for a in np.linspace(-2.3,2.3,11)]+[(math.cos(a)*.28-.12,math.sin(a)*.29) for a in np.linspace(1.75,-1.75,9)],.12,rgb(255,244,190),'glow',ridge=.03).rot(0,0,90).move(0,.66,-1.2)];return make('k4',o)
def k5():
    W_,C=rgb(250,252,255),rgb(150,240,230);o=[p.rot(80,0,0).move(0,1.75,.1) for p in halo(O,1.25,rgb(255,226,140),rays=0,inner=.1)]
    for i in range(6):
        a=i*60+30;x,y,z=spot(a,1.28,1.75,1);r=.36 if i%2 else .46;o+=[Clay().ball((0,0,0),(r,r*.72,r*.8)).ball((r*.9,-.05,0),(r*.66,r*.5,r*.6)).ball((-r*.85,-.06,.02),(r*.6,r*.46,r*.55)).ball((r*.2,r*.5,0),(r*.5,r*.4,r*.45)).mesh(150,26,W_).rot(0,-a,0).move(x,y,z)]
    o+=[band(1.0,.45,.14,GOLD),gem((0,.5,-1.2),.2,C)]+[curl((s*1.14,.62,-.12),.34,.1,W_,1.3,1.6,s).rot(0,s*70,0,at=(s*1.14,.62,-.12)) for s in(-1,1)];return make('k5',o)
def k6():
    I,B=rgb(196,234,255),rgb(96,160,230);o=[band(1.0,.45,.3,rgb(60,84,140)),band(1.04,.58,.1,rgb(255,255,255)),gem((0,.5,-1.24),.24,rgb(140,230,255))]
    for s in(-1,1):
        main=[(s*.75,.6,-.1),(s*1.25,1.35,.05),(s*1.35,2.3,-.1),(s*1.05,3.1,-.35)];o+=[horn(main,.24,B,I),*[horn([p,(p[0]+s*d[0]*.6,p[1]+d[1]*.5,p[2]+d[2]*.5),(p[0]+s*d[0],p[1]+d[1],p[2]+d[2])],.14,mix(B,I,.5),rgb(255,255,255)) for p,d in(((s*1.15,1.2,.03),(.95,.55,-.35)),((s*1.34,1.9,-.02),(.95,.75,.1)),((s*1.28,2.5,-.18),(-.65,.75,-.1)))]]
        o+=[Clay().ball((s*1.05,.45,.25),(.4,.34,.5)).mesh(90,20,rgb(246,250,255))]
    return make('k6',o)
def k7():
    C,T=rgb(255,122,110),rgb(80,226,214);o=[band(1.0,.45,.26,GOLD),*[lathe([(0,.15),(.15,0),(0,-.15)],rgb(250,246,255),8).move(*spot(a,1.18,.45)) for a in(-60,-30,30,60)],gem((0,.5,-1.25),.26,T)]
    def twig(i,t):
        h=[1.75,1.05,1.4,1.0][i%4] if i else 1.95;c=mix(C,rgb(255,180,150),.4*(i%2));return [horn([(0,0,0),(.12,h*.5,.03),(0,h,.1)],.17,c,rgb(255,226,210)),horn([(.06,h*.35,0),(.42,h*.55,.02),(.46,h*.86,.05)],.11,c,rgb(255,226,210)),horn([(.05,h*.5,0),(-.34,h*.68,.02),(-.36,h*.95,.05)],.1,c,rgb(255,226,210))]
    o+=around(twig,9,1.02,.52,lean=9);return make('k7',o)
def k8():
    A=rgb(255,186,60);o=[band(1.0,.42,.28,GOLD),band(1.05,.42,.08,rgb(60,190,200),'glow')]
    o+=[p.move(0,1.35,-1.05) for p in halo(O,.62,GOLD,rays=0,mat='solid',inner=.1)]+[lathe([(0,.12),(.4,.08),(.5,0),(0,-.05)],A,16,mat='glow').rot(-90,0,0).move(0,1.35,-1.05)]
    o+=[slab([(-.13,0),(.13,0),(0,.95 if i%2==0 else .6)],.12,GOLD,ridge=.06).move(0,.72,0).rot(0,0,-120+30*i).move(0,1.35,-1.03) for i in range(9)]
    o+=around(lambda i,t:slab([(-.24,0),(.24,0),(.16,.45),(0,.72),(-.16,.45)],.1,GOLD,ridge=.06),6,1.06,.52,75,285)+[loft([(s*1.12,.4,.1),(s*1.2,-.4,.1),(s*1.1,-1.0,.0)],[(.05,.13)]*3,rgb(60,190,200),sides=4) for s in(-1,1)];return make('k8',o)
def k9():
    M,G=rgb(196,96,226),rgb(130,255,190);cap=lathe([(0,1.75),(.6,1.66),(1.25,1.3),(1.68,.72),(1.75,.42),(1.6,.3),(1.0,.45),(0,.55)],M,26).paint(lambda v,c:mix(rgb(250,226,240),M,1) if v[1]>.44 or math.hypot(v[0],v[2])>1.65 else rgb(250,236,220))
    o=[cap,*[lathe([(0,.1),(.22 if i%2 else .3,.02),(0,-.1)],G,9,mat='glow').rot(0,0,-q).move(math.sin(math.radians(q))*1.68,.42+math.cos(math.radians(q))*1.32,0).rot(0,a,0) for i,(q,a) in enumerate(((0,0),(38,20),(40,95),(36,170),(42,245),(38,310),(66,55),(68,130),(66,205),(68,280),(66,345)))]]
    c2=lathe([(0,.5),(.36,.42),(.6,.12),(.56,0),(.2,.08)],rgb(120,170,240),14);o+=[c2.rot(0,0,-34).move(1.3,1.15,.35),lathe([(.13,.1),(.11,-.6)],rgb(250,240,220),7).rot(0,0,-34).move(1.3,1.15,.35),lathe([(1.02,.36),(1.08,.2),(1.02,.1)],rgb(250,236,220),18)];return make('k9',o)
def k10():
    K,A=rgb(70,72,88),rgb(255,120,50);o=[p.scale(.80,.88,.80) for p in dome(K,GOLD,y=0,r=1.36)]+[p.scale(.84,.84,.84) for p in neckguard(K,GOLD,y=.1,r=1.30,rows=3)]
    o+=[p.scale(.74,.62,.8).move(0,.0,.0) for p in crest(GOLD,h=2.6,spread=2.1,y=1.15,z=-1.35)];o+=[slab([(math.sin(i/8*2*pi+.39)*.3,math.cos(i/8*2*pi+.39)*.3) for i in range(8)],.14,A,'glow',ridge=.1).move(0,.62,-1.28)]
    o+=[flame([(0,1.55,.1),(0,2.2,.7),(0,1.9,1.6),(0,1.0,2.2)],.34,A,rgb(255,214,110),flat=.5)];return make('k10',o)
def k11():
    from wild import batwing
    R,K=rgb(255,54,92),rgb(66,18,38);o=[band(1.0,.45,.24,K),band(1.05,.45,.07,R,'glow')]
    o+=around(lambda i,t:horn([(0,0,0),(.05,.55+.3*(i%2),-.05),(0,1.0+.6*(i%2),-.18)],.2,K,R,sides=5),10,1.02,.5)
    o+=[slab([(0,-.42),(.3,.02),(.2,.3),(0,.16),(-.2,.3),(-.3,.02)],.2,R,'glow',ridge=.12).move(0,.56,-1.24)]
    for s in(-1,1): w=slab([(0,0),(.35,.95),(1.55,1.45),(1.32,.95),(1.5,.6),(1.05,.5),(1.05,.12),(.6,.18),(.45,-.2)],.1,K,ridge=.06).paint(lambda v,c:mix(K,R,.45*max(0,min(1,v[0]/1.5))));o+=[(w if s>0 else w.mirror()).rot(0,-s*24,0).move(s*1.05,.5,.1)]
    return make('k11',o)
def k12():
    P=[rgb(120,236,255),rgb(255,140,226),rgb(255,230,140),rgb(170,150,255),rgb(140,255,190)];o=[band(1.0,.42,.18,rgb(244,240,255)),band(1.03,.56,.05,GOLD)]
    for a,h,i in((0,1.5,0),(-26,1.05,1),(26,1.05,2),(-50,.75,3),(50,.75,4)): x,y,z=spot(a,1.12,.5);o+=[lathe([(0,h),(.24,h*.62),(.2,.1),(0,-.1)],P[i],6,sharp=8).rot(-6,0,-a*.35).rot(0,-a,0).move(x,y,z)]
    o+=[lathe([(0,.18),(.12,0),(0,-.18)],P[i%5],5,mat='glow').move(*spot(a,1.2,.42)) for i,a in enumerate((-80,-38,-13,13,38,80))]+[loft([spot(a,1.14,.5+.28*abs(math.sin(math.radians(a*3.4)))) for a in np.linspace(-84,84,19)],[.05]*3,GOLD,sides=4,per=1)];return make('k12',o)
def k13():
    G=rgb(130,255,190);B=BONE;o=[band(1.0,.45,.3,dark(B,.35)),lathe([(1.12,.06),(1.18,0),(1.12,-.06)],G,24,mat='glow',sz=1.06).move(0,.45,.04)]
    o+=around(lambda i,t:horn([(0,0,0),(0,.7,-.12),(0,1.35 if i%2==0 else .85,.16)],[(.2,.12),(.17,.1),(.02,.02)],B,sides=6),12,1.05,.52)
    s=Clay().ball((0,.2,0),(.46,.44,.42)).ball((0,-.2,-.12),(.3,.28,.28),k=.2).cut((.18,.12,-.4),(.13,.13,.22),k=.05).cut((-.18,.12,-.4),(.13,.13,.22),k=.05).cut((0,-.1,-.42),(.06,.09,.2),k=.03).mesh(300,40,B);o+=[s.move(0,.72,-1.12)]+[lathe([(0,.09),(.08,0),(0,-.09)],G,6,mat='glow').move(x,.84,-1.42) for x in(-.18,.18)];return make('k13',o)
def k14():
    B,Y_=rgb(130,160,255),rgb(255,236,150);T=lambda p:p.rot(14,0,10).move(0,1.0,0);o=[T(p.rot(90,0,0)) for p in halo(O,1.75,GOLD,rays=0,mat='solid',inner=.07)]+[p.rot(90,0,0).rot(-20,0,-14).move(0,1.0,0) for p in halo(O,1.45,B,rays=0,inner=.06)]
    st=lambda r:slab([(math.sin(k/10*2*pi)*(r if k%2==0 else r*.42),math.cos(k/10*2*pi)*(r if k%2==0 else r*.42)) for k in range(10)],.12,Y_,'glow',ridge=.12)
    o+=[T(st(.42 if i==0 else .28).move(0,0,-1.75).rot(0,-a,0)) for i,a in enumerate((0,75,150,225,295))]+[T(lathe([(0,r),(r*.72,r*.7),(r,0),(r*.72,-r*.7),(0,-r)],c,10).move(math.sin(a)*1.75,0,-math.cos(a)*1.75)) for a,r,c in((.65,.2,rgb(255,140,110)),(3.3,.28,rgb(150,130,240)),(5.7,.17,rgb(140,230,220)))]
    o+=[band(1.0,.45,.12,rgb(44,48,104)),st(.3).move(0,.52,-1.22)];return make('k14',o)
def k15():
    K,V,P=rgb(34,22,54),rgb(176,84,255),rgb(255,130,226);o=[band(1.0,.45,.34,K),band(1.05,.45,.1,V,'glow'),gem((0,.55,-1.28),.3,P)]
    o+=around(lambda i,t:[slab([(-.2,0),(.2,0),(.26,.5),(0,1.75 if i%2==0 else 1.1),(-.26,.5)],.18,K,ridge=.12),slab([(-.07,.16),(.07,.16),(.09,.55),(0,1.35 if i%2==0 else .85),(-.09,.55)],.5,V,'glow')],8,1.05,.55,lean=8)
    o+=[lathe([(0,.42),(.16,.05),(0,-.42)],V if i%2 else P,4,sharp=8,mat='glow').rot(0,0,14).move(math.sin(a)*1.7,2.3+.22*math.sin(i*2.2),-math.cos(a)*1.7) for i,a in enumerate(np.linspace(0,2*pi,7)[:-1])]
    for s in(-1,1): o+=[horn([(s*1.0,.5,.0),(s*1.75,.9,.1),(s*2.05,1.75,.0),(s*1.75,2.5,-.2)],.26,K,V)]
    return make('k15',o)
def k_frost():
    I,W_=rgb(150,226,255),rgb(255,255,255);o=[band(1.0,.45,.22,rgb(210,232,250)),band(1.04,.45,.07,I,'glow')]
    o+=around(lambda i,t:lathe([(0,1.0 if i%2==0 else .62),(.15,.35),(.13,0),(0,-.1)],mix(I,W_,.45),6,sharp=8),11,1.05,.55,48,312,lean=8)
    F=[]
    for k in range(6): F+=[slab([(-.06,.1),(.06,.1),(.05,.95),(0,1.08),(-.05,.95)],.16,W_,'glow').rot(0,0,k*60),slab([(0,.42),(.34,.72),(.27,.80),(0,.56),(-.27,.80),(-.34,.72)],.13,W_,'glow').rot(0,0,k*60)]
    o+=[p.scale(.95,.95,1).move(0,1.25,-1.12) for p in F]+[gem((0,1.25,-1.24),.2,I)]+[Clay().ball((s*1.12,.42,.05),(.3,.3,.3)).mesh(60,16,W_) for s in(-1,1)];
    for s in(-1,1): o+=[lathe([(0,.28),(.1,.25),(.14,.08),(.22,-.1),(.2,-.14),(0,-.1)],GOLD,9).move(s*1.16,-.12,.0)]
    return make('k_frost',o)
ALL={k:v for k,v in list(globals().items()) if re.fullmatch(r'[wk](\d+|_\w+)',k)} if (re:=__import__('re')) else {}
