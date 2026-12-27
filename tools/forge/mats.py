"""Pictures of the materials, two sheets: mats.png (8 x 8 cells of 128) and gears.png (6 x 6 cells of 170).
mats.py <mats|gears> <out.png> [names]"""
import sys;sys.path.insert(0,'.')
from kit import *
from gear import make,O,BONE,star,W
import gear,view
def cryst(c,c2,L=((0,2.6,.5,0),(.62,1.7,.38,-24),(-.6,1.9,.4,22),(.25,1.2,.3,-48),(-.3,1.1,.28,50)),glow=False):
    return [lathe([(0,h),(w,h*.68),(w*.86,.1),(0,-.15)],mix(c,c2,.35*(i%3)),6,sharp=8,mat='glow' if glow and i%2 else 'solid').rot(10 if i%2 else -8,i*20,z).move(x*.7,0,(i%2)*.3) for i,(x,h,w,z) in enumerate(L)]
def m1():
    G=rgb(120,200,90);o=[]
    for k,(x,r) in enumerate(((-.62,14),(.0,0),(.62,-14))):
        q=[lathe([(.30,1.55),(.30,.82),(.36,.78),(.36,.72),(.30,.68),(.30,-.68),(.36,-.72),(.36,-.78),(.30,-.82),(.30,-1.6)],mix(G,rgb(70,150,80),.3*k),10,sharp=30)];o+=[p.rot(0,0,r).move(x*.6,0,.35*abs(k-1)) for p in q]
    return o+[leaf(1.5,.34,rgb(90,220,110),bend=.4).rot(0,0,a).move(.1,1.2,-.35) for a in(-70,-105,48)]+[lathe([(.62,.16),(.78,.1),(.78,-.1),(.62,-.16)],rgb(214,60,60),14).scale(1.25,1,.95).move(0,-.55,.1)]
def c1(): return [horn([(-.5,-1.3,0),(.1,-.4,-.1),(.55,.8,0),(.2,2.0,.1)],.75,rgb(206,54,50),rgb(255,214,150),sides=10),lathe([(.7,.25),(.92,.15),(.92,-.2),(.7,-.3)],GOLD,14).rot(0,0,-28).move(-.42,-1.15,0),gem((-.35,-1.1,-.95),.3,rgb(255,226,120))]
def m2(): return [rock(1.25,rgb(64,44,46),3,60,(1,.9,1),.3)]+[flame([(x,.3,-.2),(x+.18,1.2,-.1),(x-.05,2.1,.0)],w,rgb(255,110,40),rgb(255,226,120),flat=.7) for x,w in((0,.62),(-.62,.38),(.6,.4))]+[lathe([(0,.2),(.24,0),(0,-.2)],rgb(255,170,70),6,mat='glow').move(x,y,-1.1) for x,y in((-.4,.1),(.35,-.3),(.1,.35),(-.1,-.55))]
def c2():
    R=rgb(180,62,44);p=lathe([(0,1.25),(.75,1.05),(1.3,.5),(1.5,0),(1.42,-.18),(0,-.25)],R,20,wave=lambda a,y:1+.05*math.cos(a*6));o=[p]
    for i in range(6): a=i*60;o.append(slab([(math.sin(k/6*2*pi)*.42,math.cos(k/6*2*pi)*.42) for k in range(6)],.16,rgb(255,130,50),'glow',ridge=.12).rot(-52,0,0).move(0,.86,-.98).rot(0,a,0))
    return [q.rot(-32,0,0) for q in o+[slab([(math.sin(k/6*2*pi)*.42,math.cos(k/6*2*pi)*.42) for k in range(6)],.16,rgb(255,200,90),'glow',ridge=.12).rot(-90,0,0).move(0,1.25,0),lathe([(1.45,.12),(1.62,0),(1.45,-.16)],rgb(86,40,40),20)]]
def m3(): return cryst(rgb(120,220,255),rgb(230,250,255))+[slab([(-.2,1.0),(.45,.25),(.08,.2),(.3,-.8),(-.45,.12),(-.06,.18)],.2,rgb(255,236,110),'glow').move(.1,1.0,-.85)]
def c3(): return [p.rot(0,0,-24) for p in[feather(3.6,.85,rgb(70,110,220),rgb(150,240,255),bend=.1).move(0,-1.4,0),loft([(0,-2.1,-.1),(0,1.2,-.14)],[.09,.05],rgb(255,236,130),sides=5),slab([(-.18,.8),(.4,.2),(.07,.16),(.27,-.65),(-.4,.1),(-.05,.15)],.18,rgb(255,240,130),'glow').move(.05,.3,-.3)]]
def m4(): # a roll of cloth
    C=rgb(240,214,255);return [lathe([(.7,1.4),(.7,-1.4)],C,18).rot(0,0,90).move(0,.3,0),*[lathe([(.18,.14),(.3,.1),(.3,-.1),(.18,-.14)],GOLD,10).rot(0,0,90).move(s*1.5,.3,0) for s in(-1,1)],sheet(lambda u,v:((u-.5)*2.6,.3-1.8*v,-.72-.35*math.sin(v*5)-.1*v),6,8,.08,C).paint(lambda v,c:mix(C,rgb(190,140,240),max(0,min(1,(-v[1]-.1)/1.4)))),slab([(math.cos(a)*.42,math.sin(a)*.42) for a in np.linspace(-2.3,2.3,11)]+[(math.cos(a)*.34-.15,math.sin(a)*.36) for a in np.linspace(1.75,-1.75,9)],.1,rgb(255,240,170),'glow').move(0,-.55,-1.15)]
def c4(): return [lathe([(0,.95),(.6,.8),(.98,.2),(.95,-.35),(.5,-.88),(0,-.98)],rgb(120,110,255),16,mat='glow').move(0,-.2,0),*[flame([(x,-.1,.15),(x*1.5,.9,.1),(x*1.1,1.9,.0)],w,rgb(110,170,255),rgb(230,240,255),flat=.5) for x,w in((0,.7),(-.6,.5),(.6,.5))],lathe([(1.0,.12),(1.16,0),(1.0,-.12)],GOLD,18).move(0,-.45,0),lathe([(0,.3),(.24,.1),(0,-.3)],rgb(255,255,255),8,mat='glow').move(-.35,.1,-.8)]
def m5(): return [lathe([(.42,.22),(1.25,.26),(1.45,0),(1.25,-.26),(.42,-.22),(.42,.22)],rgb(110,220,190),26).rot(-72,0,0),*[curl((x,y,-.4),r,.17,rgb(250,253,255),1.35,a,s) for x,y,r,a,s in((-.95,-.75,.62,1.2,1),(.95,.65,.55,-1.4,-1),(.55,-.95,.42,1.6,-1))]]
def c5(): return [slab([(math.sin(i/8*2*pi+.39)*1.35,math.cos(i/8*2*pi+.39)*1.35) for i in range(8)],.34,GOLD,ridge=.1),slab([(math.sin(i/8*2*pi+.39)*1.0,math.cos(i/8*2*pi+.39)*1.0) for i in range(8)],.62,rgb(40,90,120),ridge=.1),*[block(.9,.16,.2,rgb(130,250,230),mat='glow').move(0,y,-.46) for y in(-.42,0,.42)],*[block(.16,.52,.2,rgb(130,250,230),mat='glow').move(x,y,-.46) for x,y in((-.37,.2),(.37,-.2))],loft([(0,1.3,0),(.4,1.9,0),(0,2.3,0),(-.4,1.9,0),(0,1.35,0)],[.08]*3,rgb(214,60,60),sides=5)]
def m6(): return cryst(rgb(130,190,250),rgb(255,255,255),((0,2.4,.62,0),(.75,1.6,.46,-30),(-.75,1.7,.48,28),(.35,1.1,.34,-55),(-.4,1.1,.3,56)))
def c6(): return [p.move(0,-.2,0) for p in[horn([(-.9,-1.1,0),(-.2,-.9,-.1),(.8,.1,0),(.75,1.9,.1)],.62,rgb(244,238,222),rgb(190,230,255),sides=10),lathe([(.62,.3),(.8,.2),(.8,-.2),(.62,-.3)],rgb(80,110,180),14).rot(0,0,-76).move(-.75,-1.05,0),*[lathe([(0,.5),(.16,.15),(0,-.2)],rgb(190,236,255),6,sharp=8,mat='glow').rot(0,0,z).move(x,y,-.45) for x,y,z in((.2,-.4,-50),(.72,.4,-70),(-.2,-.8,-20))]]]
def m7():
    C=rgb(255,120,110);T=rgb(255,220,200);return [horn([(0,-1.5,0),(.1,-.2,0),(-.1,.9,.05),(.05,1.8,0)],.42,C,T,sides=8),horn([(.05,-.5,0),(.8,.0,0),(1.0,.9,.05)],.32,C,T),horn([(0,-.1,0),(-.8,.3,0),(-.95,1.3,.05)],.32,C,T),horn([(.6,-.1,0),(1.3,.0,-.1),(1.55,.5,0)],.2,C,T),horn([(-.6,.2,0),(-1.3,.2,-.1),(-1.5,.7,0)],.2,C,T),horn([(0,.7,0),(.5,1.1,0),(.55,1.7,.05)],.2,C,T),lathe([(0,.35),(.8,.2),(1.0,-.1),(0,-.2)],rgb(120,150,170),10).move(0,-1.5,0),lathe([(0,.24),(.24,0),(0,-.24)],rgb(255,250,255),10).move(.6,-1.2,-.7)]
def c7(): return [slab([(0,1.7),(.75,1.2),(1.15,.3),(.95,-.7),(0,-1.6),(-.95,-.7),(-1.15,.3),(-.75,1.2)],.3,rgb(30,130,170),ridge=.42).paint(lambda v,c:mix(rgb(24,90,150),rgb(90,240,220),max(0,min(1,(v[1]+1.6)/3.2)))),*[loft([(-w,y-.1,-.2),(0,y-.42,-.62),(w,y-.1,-.2)],[.07]*3,rgb(170,255,240),sides=5,mat='glow') for w,y in((.8,.9),(.95,.25),(.75,-.4))]]
def m8(): return [rock(1.4,rgb(255,176,50),7,50,(.95,1.1,.8),.2),rock(.62,rgb(255,216,110),4,40,(1,1,.8),.2).move(1.0,-.95,-.4),rock(.5,rgb(236,140,40),9,40,(1,1,.8),.2).move(-1.0,-1.0,-.4),slab([(math.sin(i/8*2*pi)*(.62 if i%2==0 else .24),math.cos(i/8*2*pi)*(.62 if i%2==0 else .24)) for i in range(8)],.12,rgb(255,250,200),'glow').move(-.15,.25,-1.05)]
def c8():
    G=GOLD;B=rgb(40,170,190);return [Clay().ball((0,-.35,0),(1.0,1.15,.55)).mesh(300,40,G),Clay().ball((0,.95,-.05),(.62,.45,.42)).mesh(120,30,B),slab([(-.05,.6),(.05,.6),(.05,-1.4),(-.05,-1.4)],.2,rgb(120,70,30)).move(0,0,-.52),*[horn([(s*.7,y,0),(s*1.35,y+.35*q,0),(s*1.55,y+.9*q,0)],.14,G) for s in(-1,1) for y,q in((.45,1),(-.3,.4),(-.9,-1))],lathe([(0,.1),(.5,.08),(.58,0),(0,-.08)],rgb(255,240,150),16,mat='glow').rot(-90,0,0).move(0,1.85,0),*[slab([(-.62,-.5),(0,-.7),(-.12,.45),(-.7,.35)],.1,B,ridge=.04).move(.75*0+(0 if s<0 else 0),-.35,-.62) if s<0 else slab([(.62,-.5),(.7,.35),(.12,.45),(0,-.7)][::1],.1,B,ridge=.04).move(0,-.35,-.62) for s in(-1,1)]]
def m9():
    def sh(r,h,c): return [lathe([(0,r*.85),(r*.55,r*.72),(r*.95,r*.25),(r,-.02),(r*.8,-.1),(0,-.02)],c,16).move(0,h,0),lathe([(r*.22,h),(r*.28,-.0),(r*.2,-.1)],rgb(250,240,220),9),*[lathe([(0,.08),(r*.2,0),(0,-.08)],rgb(180,255,210),7,mat='glow').rot(0,0,-40).move(r*.62,h+r*.56,0).rot(0,a,0) for a in(20,110,190,280)]]
    return [p.rot(0,0,z).move(x,-1.2,q) for r,h,x,z,q,c in((1.05,1.7,.1,-4,0,rgb(90,230,170)),(.7,1.1,-.9,16,-.35,rgb(200,120,240)),(.58,.8,1.0,-18,-.4,rgb(120,190,255))) for p in sh(r,h,c)]
def c9():
    P=rgb(214,80,190);h=[(math.copysign(abs(math.sin(a))**3,math.sin(a))*1.5,(13*math.cos(a)-5*math.cos(2*a)-2*math.cos(3*a)-math.cos(4*a))/16*1.45) for a in np.linspace(0,2*pi,29)[:-1]];return [slab(h,.5,P,ridge=.45),*[lathe([(0,.1),(q,.05),(0,-.1)],rgb(190,255,220),9,mat='glow').rot(-90,0,0).move(x,y,-.62) for x,y,q in((-.55,.45,.24),(.5,.3,.3),(-.05,-.35,.24),(.75,.85,.15),(-.95,.75,.13))]]
def m10(): return [slab([(-1.2,-.4),(1.2,-.4),(.9,.4),(-.9,.4)],1.1,c).bevel(.08).rot(8,r,0).move(x,y,z) for x,y,z,r,c in((-.68,-.62,.1,8,rgb(70,74,92)),(.78,-.62,-.1,-10,rgb(84,88,108)),(.05,.28,-.1,4,rgb(110,116,140)))]+[block(1.2,.1,.1,rgb(255,130,60),mat='glow').move(.05,.28,-.80)]
def c10(): return [Clay().ball((0,0,0),(1.15,1.15,1.15)).mesh(300,30,rgb(60,56,66)),*[p.rot(0,a,0) for a in(0,60,120) for p in halo(O,1.2,rgb(255,120,40),rays=0,inner=.1)],lathe([(0,.5),(.5,.2),(.5,-.2),(0,-.5)],rgb(255,220,120),12,mat='glow').rot(-90,0,0).move(0,0,-1.05),lathe([(.5,.14),(.72,.1),(.72,-.1),(.5,-.14)],GOLD,16).rot(-90,0,0).move(0,0,-1.12),*[lathe([(.2,.2),(.34,.14),(.34,-.2)],GOLD,10).move(0,s*1.25,0) for s in(-1,1)]]
def m11(): return [lathe([(0,.55),(.75,.55),(1.35,.05),(0,-1.5)],rgb(236,30,66),8,sharp=8).paint(lambda v,c:mix(rgb(150,8,40),rgb(255,90,120),max(0,min(1,(v[1]+1.2)/1.7)))).rot(16,12,0),slab([(-.1,.4),(.1,.4),(.18,.1),(0,-.1)],.1,rgb(255,230,236),'glow').move(-.45,.3,-1.0)]
def c11(): return [lathe([(.95,.22),(1.25,.18),(1.25,-.18),(.95,-.22),(.95,.22)],GOLD,26).rot(-70,0,0).move(0,-.6,0),slab([(math.sin(i/8*2*pi+.39)*.78,math.cos(i/8*2*pi+.39)*.78) for i in range(8)],.5,GOLD,ridge=.1).move(0,.85,-.25),slab([(0,-.55),(.42,.02),(.28,.42),(0,.22),(-.28,.42),(-.42,.02)],.8,rgb(255,40,86),'glow',ridge=.14).move(0,.88,-.3),*[slab([(0,0),(s*.5,.55),(s*1.0,.5),(s*.8,.1),(s*.45,-.2)][::s],.14,rgb(120,20,50),ridge=.06).move(s*.7,.95,-.1) for s in(-1,1)]]
def m12():
    P=[rgb(120,236,255),rgb(255,140,226),rgb(255,230,140),rgb(170,150,255),rgb(140,255,190)];return [lathe([(0,h),(w,h*.68),(w*.86,.1),(0,-.15)],P[i],6,sharp=8,mat='glow' if i%2 else 'solid').rot(0,i*20,z).move(x*.7,-1,(i%2)*.3) for i,(x,h,w,z) in enumerate(((0,2.8,.55,0),(.7,1.9,.42,-26),(-.7,2.0,.42,24),(.35,1.3,.34,-52),(-.4,1.2,.32,54)))]
def c12(): return [Clay().ball((0,0,0),(1.3,.95,.6)).mesh(280,34,rgb(110,60,160)),lathe([(0,.3),(.62,.2),(.8,0),(0,-.1)],rgb(120,240,255),18,mat='glow').rot(-90,0,0).move(0,0,-.42),slab([(0,.7),(.16,0),(0,-.7),(-.16,0)],.4,rgb(30,14,60)).move(0,0,-.66),*[horn([(s*.9,.5,0),(s*1.4,1.1,0),(s*1.3,1.7,.1)],.22,rgb(230,200,255)) for s in(-1,1)],lathe([(0,.12),(.12,0),(0,-.12)],rgb(255,255,255),7,mat='glow').move(-.28,.28,-.82)]
def m13():
    def bone(): return [loft([(0,-1.3,0),(0,1.3,0)],[(.3,.26),(.2,.2),(.3,.26)],BONE,sides=9,per=4)]+[Clay().ball((x,y,0),(.36,.36,.32)).mesh(70,20,BONE) for x in(-.26,.26) for y in(-1.45,1.45)]
    return [p.rot(0,0,z).move(0,0,q) for z,q in((42,.25),(-42,-.25)) for p in bone()]
def c13(): return [lathe([(0,1.4),(.35,1.25),(.95,.9),(1.0,.8),(.8,.78)],rgb(120,110,90),6,sharp=12),lathe([(.7,.8),(.8,0),(.7,-.8)],rgb(130,255,190),6,mat='glow',sharp=12),*[loft([(math.sin(a)*.86,.85,math.cos(a)*.86),(math.sin(a)*.95,0,math.cos(a)*.95),(math.sin(a)*.86,-.85,math.cos(a)*.86)],[.1]*3,rgb(210,196,150),sides=5) for a in np.linspace(0,2*pi,7)[:-1]],lathe([(.8,-.75),(1.05,-.85),(.9,-1.15),(0,-1.2)],rgb(120,110,90),6,sharp=12),*[p.move(0,1.75,0) for p in halo(O,.35,rgb(210,196,150),rays=0,mat='solid',inner=.08)]]
def m14():
    s=slab([(math.sin(k/10*2*pi)*(1.35 if k%2==0 else .6),math.cos(k/10*2*pi)*(1.35 if k%2==0 else .6)) for k in range(10)],.35,rgb(255,232,120),ridge=.38).rot(0,0,14).move(-.3,-.35,-.2);return [s,*[flame([(.2+q*.2,.1+q*.3,.2),(1.0+q*.1,.9+q*.35,.3),(1.8,1.7+q*.3,.4)],w,rgb(130,170,255),rgb(236,244,255),flat=.5) for q,w in((0,.5),(1,.34),(-1,.34))]]
def c14(): return [p.rot(0,0,22) for p in[feather(3.8,.95,rgb(60,50,130),rgb(255,190,110),bend=.1).move(0,-1.5,0),loft([(0,-2.2,-.1),(0,1.3,-.14)],[.09,.05],GOLD,sides=5),*[slab([(math.sin(k/8*2*pi)*(r if k%2==0 else r*.4),math.cos(k/8*2*pi)*(r if k%2==0 else r*.4)) for k in range(8)],.14,rgb(255,240,150),'glow').move(x,y,-.35) for x,y,r in((.1,.9,.42),(-.2,0,.28),(.22,-.6,.22))]]]
def m15(): # a spool of dark thread
    V=rgb(150,70,240);return [lathe([(.45,1.0),(1.0,.95),(1.05,.78),(.5,.75)],rgb(54,36,86),16),lathe([(.45,-1.0),(1.0,-.95),(1.05,-.78),(.5,-.75)][::-1],rgb(54,36,86),16),lathe([(.72,.78)]+[(.78 if i%2 else .92,.7-i*.14) for i in range(11)]+[(.72,-.8)],V,16,sharp=60),*[p for p in[loft([(.6,-.5,-.75),(1.4,-.9,-.8),(1.5,-1.5,-.5),(.7,-1.6,-.6),(-.2,-1.45,-.9)],[.09]*3,rgb(210,140,255),sides=5,mat='glow')]]]
def c15():
    h=[(math.copysign(abs(math.sin(a))**3,math.sin(a))*1.55,(13*math.cos(a)-5*math.cos(2*a)-2*math.cos(3*a)-math.cos(4*a))/16*1.5) for a in np.linspace(0,2*pi,29)[:-1]];return [slab(h,.5,rgb(36,22,60),ridge=.45),*[loft([(x*.2,.2,-.70+abs(x)*.1),(x*.7,.55*y,-.62),(x*1.05,.9*y,-.40)],[.09,.07,.03],rgb(190,90,255),sides=5,mat='glow') for x,y in((-1,1),(1,.9),(-.8,-.6),(.75,-.7),(.05,-1.2))],lathe([(0,.4),(.32,0),(0,-.4)],rgb(255,150,240),6,sharp=8,mat='glow').move(0,.12,-.62)]
def e_frost(): return [lathe([(0,1.2),(.45,1.1),(.72,.5),(.85,-.3),(1.25,-.85),(1.2,-1.0),(0,-.9)],GOLD,20),lathe([(0,.34),(.32,0),(0,-.34)],rgb(160,100,30),10).move(0,-1.15,0),lathe([(.80,.12),(.92,0),(.84,-.14)],rgb(220,50,60),20).move(0,0,0),*[slab([(-.05,.05),(.05,.05),(.05,.6),(-.05,.6)],.14,WHITE,'glow').rot(0,0,60*k).move(0,.35,-.95) for k in range(6)],*[slab([(0,0),(s*.85,.5),(s*.95,-.35)][::s],.22,rgb(220,50,60),ridge=.1).move(0,1.45,-.1) for s in(-1,1)],lathe([(0,.22),(.22,0),(0,-.22)],rgb(236,80,80),8).move(0,1.45,-.25)]
def Soul(): return [flame([(0,-1.0,0),(.35,.3,0),(-.1,1.3,.0),(.35,2.1,0)],1.35,rgb(120,110,255),rgb(214,220,255),flat=.55),flame([(0,-.9,-.5),(.15,.0,-.55),(-.05,.8,-.4)],.75,rgb(220,226,255),rgb(255,255,255),flat=.4),*[lathe([(0,.3),(.17,0),(0,-.3)],rgb(50,36,120),8).move(x,-.35,-1.0) for x in(-.32,.32)]]
def Dust(): return [lathe([(0,1.0),(.35,.8),(.85,.15),(1.35,-.45),(1.5,-.7),(0,-.75)],rgb(236,190,110),18,wave=lambda a,y:1+.06*math.cos(a*5+y*4)),*[slab([(math.sin(k/8*2*pi)*(r if k%2==0 else r*.3),math.cos(k/8*2*pi)*(r if k%2==0 else r*.3)) for k in range(8)],.12,rgb(255,246,190),'glow').move(x,y,-1.0) for x,y,r in((-.5,-.1,.42),(.55,.35,.5),(.15,-.45,.28),(-.75,1.1,.36),(.3,1.55,.3))]]
MATS=['m%d'%i for i in range(1,16)]+['c%d'%i for i in range(1,16)]+['e_frost','Soul','Dust']
GEAR=['w%d'%i for i in range(1,16)]+['k%d'%i for i in range(1,16)]+['w_frost','k_frost']
def posed(n,gears): # turned for the picture, centred, one high
    if gears: f=gear.ALL[n]();turn=(0,62,0,-42) if n[0]=='w' else (0,24,0,0)
    else: f=make(n,globals()[n]());turn=(0,16,0,0)
    f.bake()
    for q in f.P: q['p'].rot(0,turn[1],0).rot(-12 if turn[3]==0 else 0,0,0).rot(0,0,turn[3])
    A=np.vstack([q['p'].V for q in f.P]);lo,hi=A.min(0),A.max(0);m=(lo+hi)/2;k=1/max(hi[0]-lo[0],hi[1]-lo[1])
    for q in f.P: q['p'].V=(q['p'].V-m)*k
    f.P[0]['p'].V=f.P[0]['p'].V;return f
def sheet_(kind,out,names=None):
    from PIL import Image;import cv2
    L=GEAR if kind=='gears' else MATS;n,px=(6,170) if kind=='gears' else (8,128);S=np.zeros((1024,1024,4),np.uint8);pick=names or L;figs=[]
    for i in pick: # each lies centred in a cell a little wider than it
        f=posed(i,kind=='gears');figs.append(f)
    view.shot(figs,out+'.raw.png',angles=(0,),size=(px*2,px*2),height=1.22,samples=24,pitch=0,cols=n,clear=True)
    R=np.asarray(Image.open(out+'.raw.png').convert('RGBA')).astype(np.float32)/255;q=px*2
    for j,i in enumerate(pick):
        c=R[j//n*q:j//n*q+q,j%n*q:j%n*q+q];a=c[...,3];ink=cv2.GaussianBlur(cv2.dilate(a,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(13,13))),(0,0),1.0);ink=np.maximum(ink,a);rgb_=np.clip(c[...,:3]/np.maximum(a[...,None],1e-3)*(a[...,None]>0)*1.12,0,1) if False else np.clip(c[...,:3]*1.1,0,1)
        o=(rgb_*a[...,None]+np.array([.09,.07,.17])*(1-a[...,None]));o=cv2.resize(np.dstack([o*ink[...,None],ink]),(px,px),interpolation=cv2.INTER_AREA);o[...,:3]/=np.maximum(o[...,3:],1e-3);k=L.index(i);S[k//n*px:k//n*px+px,k%n*px:k%n*px+px]=np.clip(o*255+.5,0,255)
    Image.fromarray(S,'RGBA').save(out);b=np.zeros((1024,1024,3))+np.array([58,50,96]);al=S[...,3:]/255;Image.fromarray((S[...,:3]*al+b*(1-al)).astype(np.uint8)).save(out[:-4]+'_view.png');print('ok',out,len(pick))
if __name__=='__main__': sheet_(sys.argv[1],sys.argv[2],sys.argv[3].split(',') if len(sys.argv)>3 else None)
