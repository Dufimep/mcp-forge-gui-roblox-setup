"""Weapons: built round the right fist h, pointing up, edge to the front."""
from kit import *
def shaft(h,lo,hi,r,col,trim,n=10): 
    p=[loft([(h[0],h[1]+lo,h[2]),(h[0],h[1]+hi,h[2])],[r,r],col,sides=8,per=6)]
    for y in(lo+.1,-.9,.95,hi-.1): p.append(lathe([(r,.16),(r*1.45,.1),(r*1.45,-.1),(r,-.16)],trim,8).move(h[0],h[1]+y,h[2]))
    p.append(lathe([(r,.2),(r*1.7,-.1),(r*1.2,-.5),(0,-1.0)],trim,6).move(h[0],h[1]+lo,h[2]));return p
def grip(h,col,trim,lo=-1.5,hi=.95):
    p=[tube(lambda a,t:(h[0]+math.sin(a)*(.2+.025*math.sin(t*44+(a>pi)*pi)),h[1]+lo+(hi-lo)*t,h[2]-math.cos(a)*(.27+.03*math.sin(t*44))),8,18,col,sharp=60)]
    p.append(lathe([(.2,.18),(.3,.1),(.3,-.12),(.16,-.3),(0,-.34)],trim,8).move(h[0],h[1]+lo,h[2]));return p
def tsuba(h,col,y=1.05,r=.78,n=6,wob=.14):
    o=[(math.sin(i/36*2*pi)*r*.72*(1+wob*math.cos(i/36*2*pi*n)),math.cos(i/36*2*pi)*r*(1+wob*math.cos(i/36*2*pi*n))) for i in range(36)]
    return slab(o,.2,col).bevel(.05).rot(90,0,0).move(h[0],h[1]+y,h[2])
def blade(h,L,w,steel,glow,curve=1.0,y=1.15,tip=.86,th=.13,serr=0,base=1.0,belly=0):
    """returns steel body and burning edge"""
    n=20;c=[];r=[]
    for i in range(n+1):
        t=i/n;c.append((h[0],h[1]+y+L*t,h[2]-curve*t*t*(1 if curve>0 else 1)))
        k=(1-.15*t+belly*math.sin(t*pi))*(1 if t<tip else max(.02,(1-(t-tip)/(1-tip)))**.72)*(base+(1-base)*min(1,t*6));k*=1+serr*(1-(t*7)%1)*(t<tip);r.append(k*w)
    V=[];C=[];S=[(1,0,1.18),(.42,.62,.9),(-.55,1,.62),(-.95,.55,.5),(-.95,-.55,.5),(-.55,-1,.62),(.42,-.62,.9)]
    for p,k in zip(c,r):
        for a,b,q in S: V.append((p[0]+b*th*min(1,k/w*1.4),p[1],p[2]-a*k));C.append(np.clip(np.array(steel)*q,0,1))
    m=len(S);F=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for i in range(n) for j in range(m)]+[tuple(range(m)),tuple(n*m+j for j in range(m))]
    b=Piece(V,F,sharp=24);b.C=np.array(C);V=[]
    for p,k in zip(c,r):
        for a,b_ in((1.13,0),(.86,.24),(.86,-.24)): V.append((p[0]+b_*th*1.4*min(1,k/w*1.4),p[1]+.02,p[2]-a*k))
    F=[(i*3+j,i*3+(j+1)%3,(i+1)*3+(j+1)%3,(i+1)*3+j) for i in range(n) for j in range(3)]+[(0,1,2),(n*3,n*3+1,n*3+2)]
    return b.fix(),Piece(V,F,glow,'glow').fix()
def odachi(h,c1,c2): b,e=blade(h,9.2,.62,STEEL,c1,1.5);return [*grip(h,INK,GOLD,-2.2),tsuba(h,GOLD),b,e,lathe([(.36,.5),(.42,.2),(.4,-.1)],GOLD,8,sx=.6).move(h[0],h[1]+1.4,h[2])]
def katana(h,c1,c2): b,e=blade(h,7.6,.46,rgb(205,225,245),c1,1.1);return [*grip(h,rgb(40,60,100),GOLD,-1.9),tsuba(h,rgb(214,228,240),n=8,wob=.1),b,e]
def staff(h,c1,c2): # a pilgrim's staff with rings
    o=shaft(h,-4.2,6.2,.17,WOOD,GOLD);x,y,z=h
    pts=[(x+math.sin(a)*.95*(1-.25*abs(math.cos(a))),y+7.3-math.cos(a)*1.15,z) for a in np.linspace(.35,2*pi-.35,11)];o.append(loft(pts,[.15]*3,GOLD,sides=6,per=1));o.append(lathe([(0,.95),(.16,.5),(.2,.2),(.34,0),(.16,-.3)],GOLD,8).move(x,y+8.5,z))
    o.append(slab([(-.42,0),(0,-.6),(.42,0),(0,.8)],.12,c1,'glow',ridge=.22).move(x,y+7.25,z))
    for s in(-1,1):
        for i in range(2): o.append(loft([(x+s*(.95+.2*i+math.sin(a)*.4),y+7.0-.65*i+math.cos(a)*.42,z+math.sin(a*2)*.12) for a in np.linspace(0,2*pi*.96,8)],[.055]*2,GOLD,sides=4,per=1))
    return o
def spear(h,c1,c2,W=.75,L=3.4):
    o=shaft(h,-4.4,6,.16,rgb(40,70,56),GOLD);x,y,z=h
    o.append(leaf(L,W,STEEL,bend=0,ridge=.2).move(x,y+6.1,z));o.append(slab([(-W*.42,.3),(0,-.1),(W*.42,.3),(W*.3,L*.45),(0,L*.8),(-W*.3,L*.45)],.3,c1,'glow',ridge=.1,hole=(0,L*.35)).move(x,y+6.25,z))
    for s in(-1,1): o.append(loft([(x+s*.12,y+6.1,z),(x+s*.95,y+6.5,z),(x+s*1.15,y+7.4,z)],[(.2,.12),(.2,.1),(.02,.02)],GOLD,sides=6,up=(0,0,1)));o.append(flame([(x+s*.1,y+5.7,z+.1),(x+s*.5,y+4.9,z+.4),(x+s*.3,y+4,z+.5)],.22,c1,c2,up=(0,0,1)))
    return o
def trident(h,c1,c2):
    o=shaft(h,-4.2,5.2,.2,rgb(24,60,96),GOLD);x,y,z=h
    for s in(-1,0,1):
        top=4.2 if s==0 else 3.4;p=[(x+s*.1,y+5.2,z),(x+s*1.25,y+5.55,z),(x+s*1.45,y+6.6,z),(x+s*1.2,y+5+top,z)] if s else [(x,y+5,z),(x,y+7,z),(x,y+5+top,z)]
        o.append(loft(p,[(.24,.2),(.24,.16),(.2,.14),(.02,.02)] if s else [(.28,.22),(.3,.18),(.02,.02)],STEEL,sides=6,e=1.4,up=(0,0,1)))
        o.append(slab([(-.38,-.5),(0,-.2),(.38,-.5),(.16,.2),(0,1.15),(-.16,.2)],.14,c1,'glow',ridge=.12,hole=(0,.1)).move(x+s*1.22,y+4.9+top,z))
    o.append(lathe([(.2,.5),(.62,.25),(.5,0),(.62,-.25),(.2,-.5)],GOLD,8).move(x,y+5.1,z));return o
def bow(h,c1,c2):
    x,y,z=h;o=[]
    for s in(-1,1):
        p=[(x,y+s*.5,z-.2),(x,y+s*2.2,z-1.5),(x,y+s*4.4,z-1.2),(x,y+s*5.6,z+.1),(x,y+s*6.1,z-.9)];o.append(loft(p,[(.3,.24),(.36,.2),(.28,.15),(.18,.12),(.03,.03)],c2,sides=6,e=1.5,up=(1,0,0),tip=rgb(255,240,246)))
        for i in range(3): o.append(leaf(1.15-.2*i,.34,rgb(255,176,206),bend=.4).rot(s*(35+18*i)-(0 if s>0 else 180)*0,0,0).scale(1,s,1).move(x,y+s*(1.7+1.2*i),z-1.45+.12*i))
        o.append(loft([(x,y+s*5.6,z+.1),(x,y,z+.18)],[.035,.035],c1,sides=4,mat='glow',per=1))
    o+=[tube(lambda a,t:(x+math.sin(a)*.25,y-.8+1.6*t,z-.15-math.cos(a)*.28),8,4,dark(c2,.4)),gem((x,y+1.05,z-.55),.34,c1)];return o
def club(h,c1,c2): # a spiked iron club
    x,y,z=h;o=grip(h,rgb(120,40,40),GOLD,-1.7,1.2);M=rgb(66,62,92)
    o.append(lathe([(.34,0),(.5,.35),(.62,2),(.95,5.2),(1.0,6.4),(.72,7.0),(0,7.1)],M,8,sharp=20).move(x,y+1.2,z).bevel(.07))
    for r in range(4):
        q=[.66,.78,.9,1.0][r]
        for i in range(6): a=i/6*2*pi+r*.52;o.append(horn([(x+math.sin(a)*q*.8,y+2.5+r*1.35,z-math.cos(a)*q*.8),(x+math.sin(a)*(q+.6),y+2.65+r*1.35,z-math.cos(a)*(q+.6))],[.24,.02],STEEL,sides=5,per=2))
    for k in(1.35,4.0,7.6): o.append(lathe([(.62+.052*k,.16),(.76+.052*k,.08),(.76+.052*k,-.12),(.62+.052*k,-.2)],GOLD if k!=4 else c1,8,mat='solid' if k!=4 else 'glow').move(x,y+k,z))
    return o
def ringstaff(h,c1,c2):
    x,y,z=h;o=shaft(h,-4,6,.17,rgb(38,28,56),GOLD);o+=halo((x,y+7.5,z),1.15,GOLD,rays=0,mat='solid',inner=.15)
    for i in range(5): a=(i-2)*.55;o.append(feather(1.9,.34,rgb(56,40,96),c2).rot(0,0,math.degrees(-a)).move(x+math.sin(a)*1.15,y+7.5+math.cos(a)*1.15,z))
    o.append(slab([(math.sin(i/10*2*pi)*(.75 if i%2 else .3),math.cos(i/10*2*pi)*(.75 if i%2 else .3)) for i in range(10)],.14,c1,'glow',ridge=.14).move(x,y+7.5,z))
    for s in(-1,1): o.append(loft([(x+s*.6,y+6.4,z),(x+s*.9,y+5.4,z+.2),(x+s*.6,y+4.2,z+.4)],[(.16,.05),(.2,.05),(.05,.03)],rgb(190,50,64),sides=4))
    return o
def hammer(h,c1,c2):
    x,y,z=h;o=shaft(h,-3.6,6.6,.27,WOOD,GOLD);R=rgb(120,128,146)
    H=slab([(-1.25,-1.0),(-.8,-1.45),(.8,-1.45),(1.25,-1.0),(1.25,1.0),(.8,1.45),(-.8,1.45),(-1.25,1.0)],3.2,R).bevel(.16).move(x,y+6.4,z);o.append(H)
    for s in(-1,1):
        o.append(slab([(-1.5,-1.2),(-1.0,-1.75),(1.0,-1.75),(1.5,-1.2),(1.5,1.2),(1.0,1.75),(-1.0,1.75),(-1.5,1.2)],.7,GOLD).bevel(.13).move(x,y+6.4,z+s*1.75));o.append(slab([(math.sin(i/8*2*pi+.39)*.95,math.cos(i/8*2*pi+.39)*.95) for i in range(8)],.2,c1,'glow',ridge=.16).move(x,y+6.4,z+s*2.12))
        o.append(slab([(-.16,-1.1),(.16,-1.1),(.16,1.1),(-.16,1.1)],2.4,c1,'glow').rot(0,0,0).move(x+s*1.24,y+6.4,z).scale(1,.5,1,at=(x,y+6.4,z)))
    return o
def sunblade(h,c1,c2):
    x,y,z=h;b,e=blade(h,7.8,1.0,rgb(255,214,120),c1,.2,tip=.8,belly=-.18,th=.16);o=[*grip(h,rgb(140,60,30),GOLD,-1.9),b,e]
    o+=[p.rot(0,90,0,at=(x,y+1.2,z)) for p in halo((x,y+1.2,z),.7,GOLD,rays=10,ray=.75,w=.16,mat='solid')];o.append(gem((0,0,0),.36,c2).rot(0,90,0).move(x+.18,y+1.2,z));o.append(gem((0,0,0),.36,c2).rot(0,90,0).move(x-.18,y+1.2,z));return o
def naginata(h,c1,c2):
    b,e=blade((h[0],h[1]+4.2,h[2]),4.6,.62,rgb(216,212,250),c1,1.9,tip=.7);x,y,z=h
    o=[*shaft(h,-4.4,5.3,.16,rgb(56,40,96),rgb(210,206,240)),b,e,*[p.rot(0,90,0,at=(x,y+5.2,z)) for p in [curl((x+.1,y+5.3,z),.8,.17,rgb(214,210,250),1.0,-1.2)]]]
    for s in(-1,1): o.append(loft([(x,y+4.9,z+.1),(x+s*.35,y+3.8,z+.6),(x+s*.2,y+2.6,z+.5),(x+s*.5,y+1.6,z+.9)],[(.18,.05),(.22,.05),(.2,.05),(.04,.03)],c2,sides=4))
    return o
def greatblade(h,c1,c2):
    x,y,z=h;b,e=blade(h,9.4,1.15,rgb(196,226,246),c1,1.3,tip=.78,base=.6,belly=.16,th=.17);o=[*grip(h,rgb(40,70,120),GOLD,-2.4),b,e]
    o.append(loft([(x,y+1.0,z+.7),(x,y+1.3,z),(x,y+1.1,z-.9),(x,y+1.9,z-1.5)],[(.34,.3),(.5,.42),(.34,.28),(.03,.03)],GOLD,sides=7,up=(1,0,0)))
    for i in range(4): o.append(horn([(x,y+2.6+1.35*i,z+.55-.05*i),(x,y+3.2+1.35*i,z+1.3-.1*i),(x,y+3.9+1.35*i,z+1.35-.2*i)],.24,c2,light(c2)))
    return o
def sixblade(h,c1,c2): b,e=blade(h,5.8,.5,rgb(200,190,200),c1,1.6,serr=.22);return [*grip(h,INK,GOLD,-1.2),tsuba(h,rgb(90,30,40),r=.62,n=4,wob=.25),b,e]
def glaive(h,c1,c2):
    x,y,z=h;o=shaft(h,-3.6,4.6,.18,rgb(36,34,80),rgb(150,220,226))
    for s in(-1,1):
        b,e=blade((x,y,z),4.2,.62,rgb(150,170,220),c1,2.0,tip=.6);d=0 if s==1 else 180
        o+=[q.move(0,3.4,0).rot(d,0,0,at=(x,y+.5,z)) for q in(b,e)]
    o.append(gem((x,y+4.4,z-.25),.34,c1));o.append(gem((x,y+4.4,z+.25),.34,c1));return o
def scythe(h,c1,c2):
    x,y,z=h;o=shaft(h,-4.6,6.6,.18,rgb(46,44,66),rgb(150,170,190));n=18;D=rgb(150,170,196)
    def arc(t): a=.15+t*1.75;return np.array([0,1.2-5.6*(1-math.cos(a))*.62+1.0*math.sin(a*1.6),-5.4*math.sin(a*.92)])+np.array([x,y+6.4,z])
    def row(q,th,e=0):
        V=[]
        for i in range(n+1):
            t=i/n;p=arc(t);d=arc(min(1,t+.02))-arc(max(0,t-.02));d/=np.linalg.norm(d);inn=np.array([0,d[2],-d[1]]);inn=inn if inn[1]<0 or t>.6 and inn[2]>0 else -inn;w=(1.55*(1-t)**.75+.03)*(.75+.25*min(1,t*5));V+= [tuple(p+np.array([th*(1-t*.6),0,0])+inn*w*e),tuple(p+inn*w*q),tuple(p-np.array([th*(1-t*.6),0,0])+inn*w*e)]
        return V
    F=[(i*3+j,i*3+(j+1)%3,(i+1)*3+(j+1)%3,(i+1)*3+j) for i in range(n) for j in range(3)]+[(0,1,2),(n*3,n*3+1,n*3+2)]
    o+=[Piece(row(1.0,.16),F,D,sharp=24).fix(),Piece(row(1.12,.10,.86),F,c1,'glow').fix()]
    o+=[lathe([(0,.75),(.42,.45),(.5,0),(.42,-.5),(.2,-.8)],rgb(236,226,200),9).move(x,y+6.9,z+.1),gem((x,y+6.95,z-.5),.26,c1),*[horn([(x,y+7.2,z+.35+.3*i),(x,y+8.2-.5*i,z+.9+.5*i),(x,y+8.7-.9*i,z+1.6+.6*i)],.2,rgb(236,226,200)) for i in range(3)]]
    for s in(-1,1): o.append(loft([(x+s*.12,y+5.9,z+.1),(x+s*.6,y+4.8,z+.5),(x+s*.35,y+3.5,z+.5),(x+s*.7,y+2.2,z+.9)],[(.2,.05),(.26,.05),(.22,.05),(.03,.03)],c2,sides=4))
    return o
def fans(h,c1,c2):
    x,y,z=h;o=[loft([(x,y-1.0,z),(x,y+.9,z)],[.24,.26],INK,sides=7,per=2),lathe([(.3,.2),(.42,.05),(.3,-.15)],GOLD,8).move(x,y+.95,z)];W=rgb(240,252,250);n=9
    for i in range(n):
        a=(i-(n-1)/2)*15.5;o.append(loft([(x,y+.9,z),(x+math.sin(math.radians(a))*4.7,y+.9+math.cos(math.radians(a))*4.7,z)],[(.09,.12),(.05,.09)],GOLD,sides=4,per=1))
        if i<n-1:
            a+=7.75;o.append(slab([(-.16,1.7),(.16,1.7),(.62,4.3),(.3,4.9),(0,4.55),(-.3,4.9),(-.62,4.3)],.07,W,ridge=.12).paint(lambda v,c:mix(W,c2,min(1,max(0,(math.hypot(v[0],v[1])-2.6)/1.7)))).rot(0,0,-a).move(x,y+.9,z))
    o+=[loft([(x+math.sin(b)*4.75,y+.9+math.cos(b)*4.75,z-.02) for b in np.linspace(-1.1,1.1,13)],[(.08,.1)]*3,c1,sides=4,per=1,mat='glow'),slab([(math.sin(k/8*2*pi)*(.7 if k%2 else .28),math.cos(k/8*2*pi)*(.7 if k%2 else .28)) for k in range(8)],.16,c1,'glow',ridge=.08).move(x,y+3.7,z)]
    for s in(-1,1): o.append(loft([(x+s*.1,y-1.0,z),(x+s*.5,y-2.2,z+.3),(x+s*.2,y-3.5,z+.5),(x+s*.6,y-4.6,z+.8)],[(.16,.05),(.2,.05),(.16,.05),(.03,.03)],c2,sides=4))
    return o
def prismlance(h,c1,c2):
    x,y,z=h;P=[rgb(120,236,255),rgb(255,140,226),rgb(255,230,140)];o=shaft(h,-4.4,5.4,.17,rgb(236,230,255),GOLD)
    o+=[lathe([(0,5.4),(.62,1.4),(.78,.7),(0,-.9)],c1,6,sharp=8,mat='glow').move(x,y+6.4,z),*[lathe([(0,2.4),(.34,.5),(0,-.7)],P[i],5,sharp=8).rot(0,0,24).move(.62,0,0).rot(0,i*120+30,0).move(x,y+6.0,z) for i in range(3)],*[q.rot(90,0,0).move(x,y+5.6,z) for q in halo((0,0,0),1.35,GOLD,rays=0,mat='solid',inner=.14)],*[lathe([(0,.5),(.2,0),(0,-.5)],P[i],5,sharp=8).move(x+math.sin(i*2.1)*1.35,y+5.6,z-math.cos(i*2.1)*1.35) for i in range(3)],lathe([(0,.5),(.36,0),(0,-1.3)],P[0],6,sharp=8).move(x,y-5.2,z)];return o
def rapier(h,c1,c2):
    x,y,z=h;b,e=blade(h,8.6,.27,rgb(236,220,230),c1,.15,tip=.72,th=.12);o=[*grip(h,rgb(60,14,34),GOLD,-1.6),b,e,lathe([(.0,.0),(.8,.12),(.95,.42),(.82,.5),(.3,.2)],GOLD,12,wave=lambda a,y:1+.06*math.cos(a*6)).rot(180,0,0).move(x,y+1.35,z)]
    o+=[loft([(x,y+1.0,z-.8),(x,y+.2,z-1.15),(x,y-.9,z-.8),(x,y-1.3,z-.2)],[.1,.1,.09,.06],GOLD,sides=5),slab([(0,-1),(1.0,.1),(.62,.62),(0,.25),(-.62,.62),(-1.0,.1)],.2,c1,'glow',ridge=.12).scale(.5,.5,1).rot(0,90,0).move(x,y+1.9,z)]
    for s in(-1,1): o+=[q.scale(s,1,1,at=(x,y,z)).fix() for q in(sheet(lambda u,v:(x+.2+1.5*v,y+1.5+(.9-1.1*u)*v-.1*math.sin(v*6),z+(u-.5)*.3),4,3,.07,c2),)]
    return o
def frostaxe(h,c1,c2):
    x,y,z=h;o=shaft(h,-4.2,6.4,.24,rgb(40,58,104),rgb(196,214,236));I=rgb(170,222,255)
    H=[(-.2,1.5),(-1.4,2.5),(-3.2,3.3),(-2.7,1.6),(-3.35,.1),(-2.7,-1.4),(-3.1,-2.9),(-1.4,-1.9),(-.2,-1.2)]
    for s,k in((1,1.0),(-1,.62)):
        p=slab([(a*k,b*k) for a,b in H],.42,I,ridge=.24).paint(lambda v,c,k=k:mix(rgb(56,110,200),rgb(236,250,255),min(1,max(0,(-v[0]/k-.4)/2.4)))).fix();q=slab([(a*k*1.02,b*k) for a,b in(H[2:7])]+[(a*k*.90,b*k*.94) for a,b in H[6:1:-1]],.5,c1,'glow');o+=[w.rot(0,-90 if s>0 else 90,0).move(x,y+5.0,z) for w in(p,q)]
    o+=[lathe([(0,2.4),(.42,.6),(.5,0),(.3,-.4)],c1,6,sharp=8,mat='glow').move(x,y+6.6,z),*[lathe([(.3,.3),(.5,.15),(.5,-.15),(.3,-.3)],GOLD,8).move(x,y+k,z) for k in(3.4,6.2)],gem((x-.32,y+5.0,z),.4,c2).rot(0,90,0,at=(x-.32,y+5,z)),gem((x+.32,y+5.0,z),.4,c2).rot(0,90,0,at=(x+.32,y+5,z))]
    return o
def clockblade(h,c1,c2): # a hand of the great clock
    x,y,z=h;T=rgb(226,238,240);o=[*grip(h,rgb(24,70,84),GOLD,-2.2),*[q.rot(0,90,0,at=(x,y+1.9,z)) for q in halo((x,y+1.9,z),.95,GOLD,rays=0,mat='solid',inner=.2)]]
    B=[(-.28,2.7),(-.95,4.0),(-.5,5.4),(-.42,7.6),(-1.35,8.6),(-.42,9.0),(0,11.6),(.42,9.0),(1.35,8.6),(.42,7.6),(.5,5.4),(.95,4.0),(.28,2.7)]
    o+=[slab(B,.3,T,ridge=.2,hole=(0,8.7)).rot(0,90,0).move(x,y,z),slab([(-.16,3.4),(-.5,4.1),(-.22,5.4),(-.16,8.2),(0,10.8),(.16,8.2),(.22,5.4),(.5,4.1),(.16,3.4)],.46,c1,'glow',ridge=.06).rot(0,90,0).move(x,y,z)]
    for i in range(12): a=i*pi/6;o.append(block(.36,.22 if i%3 else .34,.08,GOLD if i%3 else c1).rot(-math.degrees(a),0,0).move(x,y+1.9+math.cos(a)*.78,z-math.sin(a)*.78))
    o+=[gem((0,0,0),.36,c2).rot(0,90,0).move(x+s*.16,y+1.9,z) for s in(-1,1)];return o
def eclipseblade(h,c1,c2): # the edge of a sun behind a black moon
    x,y,z=h;K=rgb(30,20,48);b,e=blade(h,10.6,1.15,rgb(44,30,72),c1,.9,y=2.7,tip=.7,th=.17,base=.45,belly=.16);o=[*grip(h,rgb(70,24,110),GOLD,-2.7),b,e]
    o+=[p.rot(0,90,0,at=(x,y+2.3,z)) for p in halo((x,y+2.3,z),1.45,GOLD,rays=0,mat='solid',inner=.22)]
    o+=[lathe([(0,.3),(.8,.22),(1.12,0),(.8,-.22),(0,-.3)],K,18).rot(0,0,90).move(x,y+2.3,z),lathe([(1.1,.09),(1.24,0),(1.1,-.09)],c1,20,mat='glow').rot(0,0,90).move(x,y+2.3,z)]
    for i in range(7): a=math.radians(-150+50*i);L=1.5 if i%2 else .95;o.append(horn([(x,y+2.3+math.cos(a)*1.4,z-math.sin(a)*1.4),(x,y+2.3+math.cos(a+.12)*(1.4+L*.6),z-math.sin(a+.12)*(1.4+L*.6)),(x,y+2.3+math.cos(a+.34)*(1.4+L),z-math.sin(a+.34)*(1.4+L))],[.2,.12,.01],GOLD,sides=5))
    for s in(-1,1): o.append(loft([(x+s*.1,y+1.1,z+.2),(x+s*.6,y-.3,z+.7),(x+s*.3,y-1.9,z+.8),(x+s*.8,y-3.8,z+1.4)],[(.2,.05),(.28,.05),(.24,.05),(.03,.03)],c2,sides=4,tip=c1))
    return o
ALL=dict(eclipseblade=eclipseblade,scythe=scythe,fans=fans,prismlance=prismlance,rapier=rapier,frostaxe=frostaxe,clockblade=clockblade,staff=staff,spear=spear,trident=trident,odachi=odachi,katana=katana,bow=bow,club=club,ringstaff=ringstaff,hammer=hammer,sunblade=sunblade,naginata=naginata,greatblade=greatblade,sixblades=sixblade,glaive=glaive)
