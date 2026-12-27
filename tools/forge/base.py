"""The seventeen things the Forge can pour, before an ore gives them its colour: pale steel (the mesh 'Metal' takes the colour of
the ore in the game), dark iron, old gold, leather. Same space as arms.py: fist at the origin, pointing up, edge to -z."""
from arms import *
from relic import mt
G_,DG,ST_,DK_,LE_,RD=GOLD2,DGOLD,SILVER,rgb(70,74,88),rgb(74,42,32),rgb(150,28,34)
STEEL=dict(flat=rgb(176,186,204),hollow=rgb(92,102,126),lip=rgb(226,234,246),bevel=rgb(240,246,255),back=rgb(110,118,140),flat2=rgb(150,160,182))
def wing(y,s,L,r,col,tip,n=3,up=.55,drop=.0): # feathers of metal laid over each other: one half of a guard
    return [quillon([(y-.10*i,s*.15),(y+up*.25-.20*i+drop,s*L*(.42-.05*i)),(y+up*(1-.42*i)+drop,s*L*(.82-.12*i)),(y+up*(1.9-.75*i)+drop,s*L*(1.04-.17*i))],(r,r*1.05,r*.7,r*.08),mix(col,DG,.25*i),tip,.62) for i in range(n)]
def maw(y,z,k,col,eye): # the head of a beast that swallows the blade: brow, cheek, fangs, an eye on each flat
    o=[]
    for x in(1,-1): o+=[me(horn([(x*.18*k,y-.25*k,z-.1*k),(x*.36*k,y+.18*k,z-.32*k),(x*.30*k,y+.62*k,z-.52*k)],[.18*k,.15*k,.02],col,sides=6)),me(horn([(x*.18*k,y-.25*k,z+.1*k),(x*.36*k,y+.18*k,z+.32*k),(x*.30*k,y+.62*k,z+.52*k)],[.18*k,.15*k,.02],col,sides=6)),stone((x*.33*k,y+.02*k,z),.12*k,eye) if x>0 else stone((.33*k,y+.02*k,z),.12*k,eye).scale(-1,1,1),me(loft([(x*.34*k,y+.32*k,z-.3*k),(x*.42*k,y+.18*k,z),(x*.34*k,y+.32*k,z+.3*k)],[.07*k,.1*k,.07*k],light(col,.2),sides=6))]
    return o+[me(lathe([(.30*k,-.55*k),(.42*k,-.35*k),(.46*k,.0),(.38*k,.30*k),(.30*k,.34*k)],col,10,sx=.78,sz=1.25,sharp=24).move(0,y,z))]
def handle(lo,hi,skin,band,r=.19,rz=.25,trim=G_): return mt('leather',wrap(lo,hi,skin,band,r,rz))+rings((lo,hi),r*1.05,trim,.10,rz*1.05)
def pole(lo,hi,r,c,trim=G_): return mt('wood',shaft(lo,hi,r,c,trim,None)[:1])+shaft(lo,hi,r,c,trim)[1:]+mt('leather',cord(-1.15,1.1,LE_,r*1.14,r*1.14))+rings((-1.22,1.17),r*1.14,trim,.09)
def silk(*a,**k): return mt('cloth',tassel(*a,**k))
def x_sword():
    L,y0=7.6,1.55;f=lambda t:.50*(1+.16*math.exp(-t*9)+.10*math.exp(-((t-.80)/.10)**2))*(1 if t<.84 else max(.012,1-(t-.84)/.16)**.8);o=blade(L,y0,f,f,th=.17,sec=DOUBLE,cols=STEEL,n=46,rough=.03)
    o+=[p for i in range(5) for p in mt('gold',me(rune(i,y0+1.35+.80*i,0,.20,.27,G_,.07)))]
    o+=[p for s in(-1,1) for p in wing(1.25,s,1.75,.24,G_,light(G_,.4),3,.55)]+[me(plate([(-.42,1.0),(.42,1.0),(.62,1.5),(.30,2.05),(0,2.5),(-.30,2.05),(-.62,1.5)],.50,G_,.05,ridge=.06))]+setting(1.52,0,.26,rgb(60,130,255),G_,.27,8)
    return o+handle(-1.9,.92,rgb(40,34,40),rgb(94,52,36))+[me([lathe([(.2,.1),(.36,0),(.30,-.2),(.18,-.26)],G_,10,sharp=26).move(0,-1.95,0),*[ring_(.36,.09,.20,G_,20).move(0,-2.55,0)]])]+silk((.0,-2.85,0),RD,rgb(200,44,44),G_,1,2.0,.2)
def x_katana():
    L,y0=8.4,1.4;cv=lambda t:-1.5*t**1.7;fr=lambda t:.32*(1 if t<.90 else (1-(t-.90)/.10)**.75+.012);bk=lambda t:.27*(1 if t<.87 else max(.02,1-(t-.87)/.13)**.6)
    sec=([(-1,.55),(-.72,1),(-.3,1),(-.2,.72),(.02,.72),(.10,1),(.38,.86),(.93,.1)],['back','flat','lip','hollow','lip','flat','bevel']);o=blade(L,y0,fr,bk,cv,.12,sec,{**STEEL,'flat':rgb(120,130,152),'hollow':rgb(44,48,62)},n=48,wave=lambda t:.10*math.sin(t*46)+.05*math.sin(t*81+1),rough=.03)
    o+=me([lathe([(.17,.55),(.22,.48),(.21,.0),(.25,-.06)],G_,8,sx=.62,sz=1.7,sharp=20).move(0,1.25,.02)])+[p.rot(0,0,90).move(0,1.12,0) for p in me([ring_(.86,.12,.22,DK_,30,notch=lambda a:.8*max(0,math.cos(a*4))**6),ring_(.36,.12,.19,G_,16)])]
    o+=[mt('iron',me(loft([(math.sin(b)*.42,1.12,math.cos(b)*.42),(math.sin(b+.42)*.62,1.12,math.cos(b+.42)*.62),(math.sin(b+.25)*.80,1.12,math.cos(b+.25)*.80)],[(.05,.08)]*3,DK_,sides=5,per=3))) for b in np.linspace(0,2*pi,7)[:-1]]
    return o+mt('leather',wrap(-2.4,.95,rgb(214,206,190),rgb(112,22,30),.17,.25,4.6))+rings((-2.4,.95),.19,G_,.09,.26)+me([lathe([(.19,.1),(.27,0),(.25,-.30),(.12,-.44),(0,-.46)],G_,10,sz=1.35,sharp=26).move(0,-2.45,0)])+silk((.02,-2.8,.1),RD,rgb(190,36,40),G_,1,1.9,.17)
def x_greatsword():
    L,y0=8.6,1.9;f=lambda t:(.98+.10*math.sin(t*3.2)-.36*math.exp(-((t-.10)/.045)**2)+.16*math.exp(-((t-.17)/.03)**2))*(1 if t<.80 else max(.012,1-(t-.80)/.20)**.72);o=blade(L,y0,f,f,th=.27,sec=DOUBLE,cols=STEEL,n=70,rough=.06)
    o+=[p for i in range(6) for p in mt('gold',me(rune(i+1,y0+1.9+.85*i,0,.25,.36,G_,.09)))]+[p for s in(-1,1) for p in wing(1.45,s,2.3,.32,DK_,ST_,3,.62)]+maw(1.55,0,1.45,G_,rgb(255,60,40))
    return o+handle(-3.0,.95,rgb(34,28,32),rgb(86,34,30),.24,.30)+pommel(-3.05,.28,DK_,rgb(255,60,40))+[mt('iron',chain([(0,-3.6,.1),(.3,-3.9,.6),(.4,-3.4,1.05)],.15,DK_,.055))]
def x_dagger():
    L,y0=3.9,1.0;cv=lambda t:-.55*math.sin(t*2.7)*t;f=lambda t:.46*(1+.35*math.exp(-((t-.55)/.22)**2)-.10*math.exp(-t*8))*(1 if t<.72 else max(.012,1-(t-.72)/.28)**.8);b=lambda t:.34*(1 if t<.60 else max(.012,1-(t-.60)/.40)**.9);o=blade(L,y0,f,b,cv,.15,SINGLE,STEEL,n=34,rough=.03)
    o+=[p for i in range(2) for p in mt('gold',me(rune(i+2,y0+.9+.7*i,-.05,.17,.26,G_,.06)))]
    o+=[quillon([(.85,s*.12),(.80,s*.62),(1.12,s*1.05),(1.60,s*.98)],(.19,.17,.12,.012),G_,light(G_,.4)) for s in(-1,1)]+setting(.92,0,.22,rgb(60,230,150),G_,.22,8)
    return o+handle(-1.35,.62,rgb(30,34,36),rgb(48,88,66),.16,.21)+[me(horn([(0,-1.3,0),(0,-1.75,.05),(0,-2.15,-.2),(0,-2.3,-.62)],[.23,.24,.16,.02],G_,sides=7))]+silk((0,-1.7,.18),rgb(36,120,84),rgb(60,180,124),G_,1,1.4,.15)
def x_rapier():
    L,y0=8.6,1.1;f=lambda t:.17*(1 if t<.90 else max(.012,1-(t-.90)/.10))*(1+.9*math.exp(-t*16));o=blade(L,y0,f,f,th=.15,sec=RIDGE,cols=STEEL,n=40,rough=.02)
    for a in(0,60,120,180,240,300): r=math.radians(a);o.append(me(loft([(math.sin(r)*.1,1.35,-math.cos(r)*.1),(math.sin(r+.5)*.72,1.05,-math.cos(r+.5)*.72),(math.sin(r+1.2)*.80,.45,-math.cos(r+1.2)*.80),(math.sin(r+1.7)*.46,.10,-math.cos(r+1.7)*.46)],[.07,.08,.08,.05],G_,sides=6,per=5)))
    o+=[me(lathe([(.86,.45),(.92,.55),(.86,.66),(.50,.95),(.2,1.1),(.2,1.0),(.46,.84),(.78,.58)],G_,24,sharp=40)),me(loft([(0,.6,-.88),(0,-.3,-1.05),(0,-1.3,-.75),(0,-1.75,-.2)],[.075,.09,.085,.06],G_,sides=7,per=5))]+[quillon([(.8,s*.2),(.72,s*1.1),(.95,s*1.6)],(.11,.10,.05),G_,light(G_,.4)) for s in(-1,1)]
    return o+handle(-1.7,.5,rgb(38,26,40),rgb(96,34,78),.15,.17)+pommel(-1.75,.17,G_,rgb(220,60,160))
def x_spear():
    f=lambda t:.72*(.36+.64*math.exp(-((t-.26)/.24)**2))*(1 if t<.55 else max(.012,1-(t-.55)/.45)**.85);y=4.7;o=blade(4.3,y+.5,f,f,th=.17,sec=RIDGE,cols=STEEL,n=34,rough=.03)
    o+=[quillon([(y+.35,s*.1),(y+.55,s*.75),(y+1.2,s*1.05),(y+1.9,s*.78)],(.17,.17,.11,.012),G_,light(G_,.4)) for s in(-1,1)]+setting(y+.55,0,.22,rgb(255,70,60),G_,.16,8)+[me(lathe([(.18,.7),(.32,.45),(.24,.2),(.36,0),(.22,-.3)],G_,10,sharp=26).move(0,y,0))]
    o+=mt('fur',[loft([(math.sin(a)*.2,y-.2,-math.cos(a)*.2),(math.sin(a)*.52,y-.55,-math.cos(a)*.52),(math.sin(a)*.42,y-1.35-.15*(i%3),-math.cos(a)*.42)],[.14,.15,.02],mix(RD,rgb(230,60,50),.3*(i%3)),sides=5,per=3) for i,a in enumerate(np.linspace(0,2*pi,13)[:-1])])
    return o+pole(-4.4,y,.17,rgb(92,48,34))
def x_glaive():
    L,y=5.0,4.4;cv=lambda t:-.95*t**1.6;fr=lambda t:(.62+.70*math.sin(min(1,t*1.12)*pi)**.8*t)*(1 if t<.86 else max(.012,1-(t-.86)/.14)**.7);bk=lambda t:.46*(1 if t<.74 else max(.02,1-(t-.74)/.26)**.7)*(1+.5*math.exp(-((t-.60)/.045)**2));o=blade(L,y+.7,fr,bk,cv,.20,SINGLE,STEEL,n=54,rough=.04)
    o+=[p for i in range(3) for p in mt('gold',me(rune(i,y+2.0+.85*i,.0-.10*i,.22,.30,G_,.08)))]+maw(y+.45,0,1.05,G_,rgb(70,230,190))+[quillon([(y+.2,.2),(y+.1,.85),(y+.55,1.3),(y+1.15,1.15)],(.15,.14,.1,.012),G_,ST_)]
    return o+pole(-4.4,y,.18,rgb(44,48,58))+silk((.05,y-.2,.15),rgb(30,110,100),rgb(60,180,160),G_,1,2.0,.18)
def x_trident():
    y=4.2;o=[]
    for s in(-1,0,1):
        f=lambda t:.40*(.45+.55*math.exp(-((t-.25)/.22)**2))*(1 if t<.5 else max(.012,1-(t-.5)/.5)**.85);p=blade(2.7 if s else 3.3,0,f,f,th=.15,sec=RIDGE,cols=STEEL,n=22,rough=.03);o+=[q.move(0,y+(1.75 if s else 1.55),s*1.28) for q in p]
        if s: o.append(quillon([(y+.2,s*.1),(y+.35,s*.85),(y+.95,s*1.34),(y+1.85,s*1.28)],(.24,.23,.19,.16),ST_,light(ST_,.3)));o.append(quillon([(y+1.55,s*1.3),(y+1.2,s*1.72),(y+1.45,s*2.02)],(.11,.09,.01),G_,light(G_,.4)))
    o+=[me(lathe([(.2,1.7),(.24,1.0),(.40,.55),(.46,.1),(.30,-.2),(.38,-.45),(.2,-.7)],G_,10,sharp=26).move(0,y,0))]+setting(y+.35,0,.26,rgb(40,190,230),G_,.34,8)
    return o+pole(-4.4,y-.5,.18,rgb(34,56,72))+mt('cloth',sash((.05,y-.4,.05),rgb(24,96,116),1,2.2,.2,G_))
def x_axe():
    y=3.3;o=[];
    e=[(.1,.72),(.75,.62),(1.45,1.15),(1.95,2.0),(2.55,1.55),(2.95,.75),(3.05,-.2),(2.85,-1.15),(2.35,-2.05),(1.75,-2.35),(1.55,-1.5),(1.05,-.85),(.1,-.72)]
    o+=[me(plate([(a,y+b) for a,b in e],.34,rgb(150,158,176),.07,1.3,ridge=.03)),me(plate([(a*1.02+(.34 if a>1.4 else -9),y+b*1.02) for a,b in e if a>1.4],.10,ST_,.03,1.4))]
    o+=[mt('iron',me(plate([(a*.62+.22,y+b*.55-.1) for a,b in e],.46,DK_,.04,1.2)))]+[p for i in range(2) for p in mt('gold',me(rune(i+1,y+.12,1.05+.62*i,.26,.56,G_,.08)))]
    o+=[me(plate([(-.1,y+.55),(-.7,y+.42),(-1.65,y+.95),(-1.15,y+.1),(-1.75,y-.75),(-.7,y-.38),(-.1,y-.55)],.34,rgb(150,158,176),.06,1.3)),me(horn([(0,y+.5,0),(0,y+1.5,0),(0,y+2.5,-.05)],[.27,.2,.012],ST_,sides=6)),me(plate([(-.46,y+.85),(.46,y+.85),(.56,y),(.46,y-.85),(-.46,y-.85),(-.56,y)],.64,G_,.07,1.25))]+setting(y,0,.30,rgb(255,120,40),G_,.34,8)+rivets([(s*.34,y+q,z) for s in(1,-1) for q in(.6,-.6) for z in(.3,-.3)],ST_,.09)
    return o+pole(-3.9,y-.7,.19,rgb(80,46,32))+mt('cloth',sash((.05,y-.9,.1),RD,1,1.9,.2,G_))
def x_hammer():
    y=3.4;b=lambda z,w,h,d,c,q=.08:me(block(w,h,d,c,bev=q).move(0,y,z));o=[mt('iron',b(0,1.55,1.75,1.5,DK_,.12))]
    for s in(-1,1): o+=[b(s*.98,1.80,2.0,.42,ST_,.10),b(s*1.42,1.42,1.6,.55,rgb(160,166,182),.12),b(s*1.82,1.75,1.95,.34,ST_,.12)]
    o+=[p for i in range(2) for s in(1,) for p in mt('gold',me(rune(i*2,y,-.36+.72*i,.42,1.72,G_,.10)))]+[me(horn([(0,y+.8,0),(0,y+1.5,0),(0,y+2.3,0)],[.34,.24,.012],G_,sides=6)),me(plate([(-.26,y+1.05),(.26,y+1.05),(.26,y-1.05),(-.26,y-1.05)],1.86,G_,.05)),me(lathe([(.24,.4),(.42,.2),(.44,-.1),(.26,-.4)],G_,10,sharp=26).move(0,y-1.2,0))]
    return o+pole(-3.8,y-1.1,.21,rgb(70,42,32))+[mt('iron',chain([(0,-3.6,.15),(.3,-4.3,.55),(.35,-3.7,1.0)],.17,DK_,.06))]
def x_scythe():
    y=4.6;L=5.4;cv=lambda t:0;f=lambda t:.62*(1 if t<.35 else max(.012,1-(t-.35)/.65)**.8)*(1+.15*math.sin(t*4));b=lambda t:.30*(1 if t<.5 else max(.012,1-(t-.5)/.5)**.8)*(1+.7*max(0,(1-((t*5)%1))**2-.1)*(t<.78));o=[]
    P=blade(L,0,f,b,cv,.17,SINGLE,STEEL,n=54,rough=.04)+[p for i in range(3) for p in mt('gold',me(rune(i+3,.95+.85*i,.06,.19,.28,G_,.07)))]
    def bend(v): r=3.7;a=v[1]/r*1.02;q=r+v[2];return (v[0],y-3.45+math.cos(a)*q+.55*math.sin(a),-math.sin(a)*q*1.12)
    for p in P: m=getattr(p,'metal',False);p.warp(bend);p.metal=m;o.append(p)
    o+=[me(plate([(-.55,y+.65),(.60,y+.62),(.80,y-.05),(.45,y-.75),(-.45,y-.75),(-.75,y)],.56,G_,.06)),me(horn([(0,y+.2,.4),(0,y+.55,1.1),(0,y+.3,1.8)],[.24,.18,.012],ST_,sides=6)),me(horn([(0,y+.5,0),(0,y+1.1,.1),(0,y+1.7,-.05)],[.2,.14,.012],G_,sides=6))]+setting(y-.05,0,.28,rgb(180,90,255),G_,.30,8)
    return o+pole(-4.4,y-.6,.18,rgb(46,36,48))+mt('cloth',sash((.05,y-.7,.1),rgb(74,34,110),1,2.4,.22,G_))
def x_bow():
    o=[]
    for s in(-1,1):
        p=[(0,s*.6,-.25),(0,s*1.6,-1.05),(0,s*3.0,-1.45),(0,s*4.4,-.85),(0,s*5.3,.10),(0,s*5.85,.05),(0,s*6.35,-.65)];o+=mt('wood',loft(p,[(.30,.24),(.34,.26),(.32,.22),(.26,.18),(.19,.14),(.15,.11),(.02,.02)],rgb(98,50,32),sides=8,e=2.6,up=(1,0,0),per=4))
        o+=[me(loft([A(q)+[0,0,-.24*k] for q,k in zip(p,(1.0,1.15,1.15,1,.75,.5,.2))],[(.07,.11)]*6+[(.01,.01)],G_,sides=5,up=(1,0,0),per=4)),me(horn([(0,s*2.2,-1.45),(0,s*2.75,-2.05),(0,s*3.5,-2.25)],[.17,.12,.012],ST_,sides=6)),me(horn([(0,s*3.5,-1.45),(0,s*4.1,-1.8),(0,s*4.75,-1.7)],[.14,.1,.012],ST_,sides=6)),me(horn([(0,s*5.7,.1),(0,s*6.2,-.2),(0,s*6.55,-.95)],[.17,.12,.012],G_,sides=6))]
        o+=[me(lathe([(.34,.14),(.42,.09),(.42,-.09),(.34,-.14)],G_,12,sx=.86,sz=1.12,sharp=26).rot(a*s*-1,0,0).move(0,s*q,z)) for q,z,a in((1.3,-.85,-36),(3.0,-1.45,0),(4.6,-.70,44))]+[loft([(0,s*5.5,.12),(0,0,.42)],[.035,.035],rgb(240,236,220),sides=5,mat='glow',per=2)]
    return o+mt('leather',cord(-.8,.8,LE_,.27,.32).move(0,0,-.15))+[q.move(0,0,-.15) for q in rings((-.85,.85),.28,G_,.1,.33)]+[p for s in(-1,1) for p in setting(s*1.32,-.86,.17,rgb(90,220,120),G_,.26,8)]+silk((.05,-1.0,.0),rgb(40,100,60),rgb(80,170,90),G_,1,1.8,.17)
def x_staff():
    y=5.6;o=[me(loft([(0,y+math.cos(a)*1.35-.05,math.sin(a)*1.18) for a in np.linspace(-2.75,2.75,30)],[.10]+[.17]*4+[.10],G_,sides=8,per=2)),me(loft([(0,y+math.cos(a)*1.78+.02,math.sin(a)*1.55) for a in np.linspace(-1.1,1.1,16)],[.02,.11,.16,.11,.02],ST_,sides=6,per=2))]
    o+=[lathe([(0,1.05),(.42,.55),(.56,.1),(.40,-.45),(0,-.95)],rgb(90,200,255),8,mat='solid',sharp=6).move(0,y,0)];o[-1].m='gem'
    o+=[me(horn([(0,y-1.25,s*.18),(0,y-.95,s*.62),(0,y-.3,s*.66)],[.15,.12,.012],G_,sides=6)) for s in(-1,1)]+[me(ring_(.36,.07,.14,ST_,18).move(.0,y-.5,s*1.45)) for s in(-1,1)]+[me(ring_(.30,.06,.12,ST_,18).move(.0,y-1.05,s*1.28)) for s in(-1,1)]+[me(horn([(0,y+1.25,0),(0,y+1.75,0),(0,y+2.7,0)],[.2,.22,.012],G_,sides=6)),me(lathe([(.16,.8),(.32,.5),(.24,.2),(.42,-.1),(.22,-.5)],G_,10,sharp=26).move(0,y-1.9,0))]
    return o+pole(-4.4,y-2.0,.17,rgb(72,46,40))+silk((.05,y-2.2,.1),rgb(40,80,150),rgb(80,140,220),G_,1,1.9,.17)
def x_fan():
    o=[];n=11
    for i in range(n):
        a=(i-(n-1)/2)*13.2;st=i%2==0
        o+=[p.rot(a,0,0).move(.05*(i%2),0,0) for p in([me(plate([(-.10,.4),(.10,.4),(.30,3.9),(.14,4.5),(0,5.15),(-.14,4.5),(-.30,3.9)],.10,ST_ if st else rgb(130,138,158),.03))]+([me(plate([(-.05,.5),(.05,.5),(.10,3.3),(-.10,3.3)],.18,G_,.02))] if st else []))]
    def silk_(u,v): a=math.radians((u-.5)*132);r=1.7+2.1*v;return (.0+.05*math.cos(u*2*pi*5.5),math.cos(a)*r,-math.sin(a)*r)
    o+=mt('cloth',[sheet(silk_,44,8,.05,lambda v:mix(rgb(120,20,30),rgb(196,46,40),max(0,min(1,(math.hypot(v[1],v[2])-1.7)/2.1))),rim=1)])+[me(loft([(sx*.10,math.cos(a)*r,-math.sin(a)*r) for a in np.linspace(-1.15,1.15,30)],[(.05,.07)]*3,G_,sides=5,per=1)) for r in(1.72,3.78) for sx in(1,-1)]
    return o+setting(0,0,.26,rgb(255,190,60),G_,.18,8)+[me(plate([(-.30,-.35),(.30,-.35),(.42,.6),(-.42,.6)],.30,G_,.05))]+silk((.05,-.3,.05),RD,rgb(210,60,50),G_,1,2.2,.2)
def x_chakram():
    o=[me(ring_(2.35,.42,.30,rgb(150,158,178),52))]+[me(ring_(1.88,.09,.42,G_,44)),me(ring_(2.62,.05,.36,G_,48))]
    for i in range(8):
        a=i/8*360;o+=[p.rot(a,0,0) for p in[me(plate([(-.72,2.55),(.52,2.55),(.60,3.05),(.30,3.65),(-.62,4.25),(-.30,3.45),(-.66,3.0)],.20,ST_,.06,1.4,ridge=.03))]+(mt('gold',me(rune(i,2.35,0,.17,.38,G_,.06))) if i%2 else setting(2.35,0,.15,rgb(70,210,255),G_,.14,8))]
    return o+mt('leather',[cord(-1.0,1.0,LE_,.20,.24)])+rings((-1.05,1.05),.21,G_,.12,.25)+[me(horn([(0,s*1.0,0),(0,s*1.55,0),(0,s*1.95,0)],[.24,.2,.24],G_,sides=7)) for s in(-1,1)]
def x_lance():
    y=1.7;k=lambda t:.86*(1-t)**.80+.012;o=[me(tube(lambda a,q:(lambda r:(math.sin(a)*r,y+9.0*q,-math.cos(a)*r))(k(q)*(1-.22*abs(math.sin(a*3+q*15))**2)),42,60,rgb(196,206,226),sharp=30))] # a drill of steel, a gold vine wound up its flutes
    o+=[mt('gold',me(loft([(math.sin(w0-5*q+1.05)*k(q)*.96,y+9.0*q,-math.cos(w0-5*q+1.05)*k(q)*.96) for q in np.linspace(.04,.80,30)],[(.075*(1-.8*q),.075*(1-.8*q)) for q in np.linspace(0,1,30)],G_,sides=6,per=1))) for w0 in(0,2*pi/3,4*pi/3)]
    o+=[me(lathe([(k(t)+.04,.10),(k(t)+.13,.03),(k(t)+.13,-.06),(k(t)+.05,-.12)],G_,20,sharp=26).move(0,y+9.0*t,0)) for t in(.02,.34)]
    o+=[me(lathe([(.45,.95),(.95,.80),(1.55,.30),(1.78,-.25),(1.70,-.32),(1.42,.12),(.85,.56),(.3,.66)],G_,28,sharp=40).move(0,y-.35,0)),mt('iron',me(lathe([(1.50,.42),(1.66,.16),(1.72,.18),(1.55,.48)],DK_,28,sharp=30).move(0,y-.35,0)))]+[p.rot(0,a+90,0) for a in range(0,360,90) for p in[stone((1.42,y+.10,0),.20,rgb(255,70,70))]]+[p.rot(0,a,0) for a in range(0,360,60) for p in[quillon([(y-.55,1.55),(y-.45,1.95),(y-.05,2.15),(y+.55,2.2)],(.20,.17,.11,.01),G_,light(G_,.4),.6)]]
    return o+handle(-1.7,1.25,rgb(40,34,40),rgb(94,52,36),.20,.20)+[me(lathe([(.3,.15),(.62,-.15),(.70,-.7),(.45,-1.3),(0,-1.75)],G_,12,sharp=26).move(0,-1.75,0))]
def x_crown():
    o=[];n=80;R=1.55
    def rim(u,v): a=u*2*pi;q=abs(((u*8+.5)%1)*2-1);r=R*(1+.10*v);return (math.sin(a)*r,-.55+v*(.75+1.0*q**2.2*(1+.55*max(0,math.cos(a))**3)),-math.cos(a)*r)
    o.append(me(sheet(rim,n,8,.12,G_,sharp=50)))
    o+=[me(tor_(R+.05,.13,G_,-.55)),me(tor_(R+.08,.09,G_,.12))]
    for i in range(16):
        a=(i+.5)/16*2*pi;big=i%2==0;q=stone((0,0,0),.17 if big else .10,rgb(230,40,60) if i%4==0 else rgb(60,140,255) if big else rgb(255,250,240)).rot(0,90,0);o.append(q.rot(0,-math.degrees(a),0).move(math.sin(a)*(R+.10),-.22,-math.cos(a)*(R+.10)))
    for i in range(8): # points of gold, leaves between them
        a=(i+.5)/8*2*pi;r=R*1.10;o.append(me(lathe([(0,.40),(.10,.2),(.17,.02),(.08,-.16),(.0,-.2)],ST_,8,sharp=20).move(math.sin(a)*r,1.26+.55*max(0,math.cos(a))**3,-math.cos(a)*r)))
    c=stone((0,0,0),.36,rgb(255,36,56),10).rot(0,90,0).move(0,.52,-R*1.10-.05);o+=[c,me(tor_f(.42,.085,G_).move(0,.52,-R*1.10))]
    for s in(-1,1): o+=[me(horn([(s*.45,.35,-R*1.08),(s*1.05,.62,-R*.98),(s*1.55,1.35,-R*.70),(s*1.62,2.25,-R*.42)],[.16,.18,.13,.012],G_,light(G_,.4),sides=6)),me(horn([(s*.42,.2,-R*1.10),(s*.95,.22,-R*1.02),(s*1.5,.62,-R*.78)],[.12,.11,.012],DG,sides=6))]
    return o
def tor_(R,r,c,y=0,n=40): m=10;V=[(math.cos(i/n*2*pi)*(R+math.cos(j/m*2*pi)*r),y+math.sin(j/m*2*pi)*r,math.sin(i/n*2*pi)*(R+math.cos(j/m*2*pi)*r)) for i in range(n) for j in range(m)];return Piece(V,[(i*m+j,i*m+(j+1)%m,(i+1)%n*m+(j+1)%m,(i+1)%n*m+j) for i in range(n) for j in range(m)],c,'solid',70).fix()
def tor_f(R,r,c): return tor_(R,r,c).rot(90,0,0)
KINDS='sword katana rapier dagger fan chakram greatsword spear glaive trident lance axe hammer scythe bow staff crown'.split()
def pieces(k): return [p for p in _fl(globals()['x_'+k]())]
def _fl(L):
    o=[]
    for p in L:
        if p is None: continue
        o+=_fl(p) if isinstance(p,(list,tuple)) else [p]
    return o
POSE=dict(sword=(90,-45,1.5),katana=(90,-45,1.7),rapier=(80,-45,1.5),dagger=(90,-45,1.25),fan=(90,0,1),chakram=(72,0,1),greatsword=(90,-45,1.2),spear=(90,-45,1.55),glaive=(90,-45,1.25),trident=(90,-45,1.2),lance=(70,-45,1.15),axe=(90,-38,1.1),hammer=(62,-40,1.1),scythe=(90,-32,1.1),bow=(90,-45,1.15),staff=(90,-45,1.3),crown=(0,0,1))
def picture(k): # turned and a little stouter, so that it reads when it is small; long poles lose their lower half
    ps=pieces(k);ry,rz,w=POSE[k];lo=dict(spear=-1.7,glaive=-2.0,trident=-1.6,staff=-1.0,axe=-2.6,hammer=-2.4,scythe=-2.6).get(k)
    if lo is not None:
        ps=[p for p in ps if p.V[:,1].max()>lo]
        for p in ps: m=getattr(p,'m',None);t=getattr(p,'metal',False);p.warp(lambda v:(v[0],max(v[1],lo),v[2]) if v[1]<lo else v);p.metal=t;p.m=m if m else __import__('relic').guess(p)
    from relic import guess
    for p in ps:
        if not getattr(p,'m',None) or p.m=='glow': p.m=guess(p)
        if p.m=='glow' and k!='bow': p.m='gem'
        p.scale(w,1,w)
    return ps,dict(ry=ry,rz=rz,rx=0 if k not in('crown','hammer','lance') else (-14 if k=='crown' else -6))

def game(k): # as the game wears it: 'Metal' takes the colour of the ore, 'Trim' keeps its own and shines too, the rest is plain
    from relic import guess
    f=Figure('x_'+k,None);f.folder='Gear';f.joint('Body',(0,0,0));S,M,T=[],[],[]
    for p in pieces(k):
        m=getattr(p,'m',None) or guess(p);(S if p.mat!='solid' else M if m in('steel','metal') else T if m in('gold','iron','bronze') else S).append(p)
    f.add('Body',*S)
    if T: f.add('Body',*T,name='Trim')
    if M: f.add('Body',*M,name='Metal')
    return f
ALL={'x_'+k:(lambda k=k:game(k)) for k in KINDS}
