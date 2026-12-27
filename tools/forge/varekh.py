"""Varekh, the owner's guardian: five evolutions that are five figures, their weapons, and the props of their ultimates."""
from kit import *
INKY=rgb(16,15,24);COAL=rgb(30,28,42);SOOT=rgb(46,44,62);PALE=rgb(236,232,238);SNOW=rgb(246,246,252);BLOOD=rgb(150,8,22);NIGHT=rgb(24,22,40);AURUM=rgb(240,180,70);WHITE_=rgb(255,255,255)
def base(id):
    f=Figure(id,14);f.joint('Body',(0,6,0));f.joint('Tail',(0,4.6,0),'Body');f.joint('Head',(0,10.4,0),'Body');f.joint('Halo',(0,Y+.5,1.9),'Head')
    for s,i in((1,'R'),(-1,'L')): f.joint('Arm'+i,(s*2.8,9.2,0),'Body');f.joint('Fore'+i,(s*2.8,6.6,0),'Arm'+i)
    f.joint('Hand',(2.8,3.6,0),'ForeR');return f
# cloth torn by a thousand years: every other column of the hem ends early -------------------------------------------
def ragged(fn,nu,nv,col,seed=1,cut=.42,thick=.07,to=None,start=.3,glow=0):
    g=random.Random(seed);k=[1-(cut*(.45+.55*g.random()) if i%2 else cut*.16*g.random()) for i in range(nu+1)];q=lambda u:k[min(nu,max(0,round(u*nu)))]
    p=sheet(lambda u,v:fn(u,v*(q(u) if v>.4 else 1-(1-q(u))*(v/.4))),nu,nv,thick,col,sharp=44)
    if to is not None:
        h=[fn(.5,0)[1],fn(.5,1)[1]]
        def c(v,c0): t=max(0,min(1,((h[0]-v[1])/(h[0]-h[1])-start)/(1-start)));return mix(c0,to,t**1.5)
        p.paint(c)
    return p
def cloak(col,to,seed=3,y0=9.95,y1=.2,open=46,flare=1.0,wind=1.5,nu=30,nv=9,folds=9,cut=.4,start=.35):
    def fn(u,v):
        a=math.radians(open+(360-2*open)*u);s,c=math.sin(a),math.cos(a);w=lerpk([(0,1.7),(.12,3.05),(.35,3.25),(1,3.6*flare)],v);d=lerpk([(0,1.0),(.12,1.7),(.35,2.0),(1,3.0*flare)],v)
        r=1+.085*math.sin(a*folds)*min(1,v*2.2);b=max(0,-c);return (s*w*r,y0+(y1-y0)*v-.35*abs(s)*(1-v)*(v>.02),-c*d*r+wind*v*v*(.35+b)+.12*math.sin(v*7+a*2)*v)
    return ragged(fn,nu,nv,col,seed,cut,to=to,start=start)
def hood(col,inner=INKY,point=.55,seed=2):
    def fn(u,v):
        a=pi+(u-.5)*2*2.2;e=math.radians(94-150*v);r=1.5+.12*math.sin(e*2);edge=abs(u-.5)*2;s=math.sin(a);c=math.cos(a)
        x=s*math.cos(e)*r*(1+.05*edge);y=Y+.2+math.sin(e)*1.72+point*max(0,1-v*2.6)*(.2+.8*edge**2);z=-c*math.cos(e)*1.62+.18-.55*edge**3*(1-.5*v)+.5*max(0,1-v*2)*(1-edge)
        return (x,y,z)
    p=sheet(fn,18,9,.11,col,sharp=60)
    def cowl(u,v): a=pi+(u-.5)*2*pi*.96;r=lerpk([(0,1.25),(.5,2.0),(1,2.95)],v);return (math.sin(a)*r,10.35-1.15*v+.12*math.sin(a*6)*v,-math.cos(a)*r*.62-.1+.1*v)
    return [p,ragged(cowl,22,4,col,seed,.5,.1)]
def leg(skin,trouser,s=1,bend=0,rag=.35,seed=1,foot=True,x=.78):
    k=bend;H=(x,4.95,0);K=(x+.18,2.75+.35*k,-.5-1.1*k);A=(x+.05,.55+.35*k,.35+.25*k);T=(x+.1,-1.0+.3*k,.05+.35*k)
    o=[loft([H,((H[0]+K[0])/2+.06,(H[1]+K[1])/2,(H[2]+K[2])/2-.1),K,(K[0]*.5+A[0]*.5,(K[1]+A[1])/2+.1,(K[2]+A[2])/2+.14),A],[.72,.66,.5,.5,.24],skin,sides=9,per=2)]
    if foot: o+=[loft([A,(A[0]+.02,A[1]-.4,A[2]+.02),(T[0],T[1]+.35,T[2]-.16),(T[0],T[1]-.05,T[2]-.42)],[(.22,.24),(.25,.34),(.27,.24),(.14,.08)],skin,sides=8,per=2)]+[loft([(T[0]+(i-1.5)*.12,T[1]+.12,T[2]-.36),(T[0]+(i-1.5)*.135,T[1]-.2+.03*i,T[2]-.6)],[.085,.05],skin,sides=5,per=1) for i in range(4)]
    if trouser:
        P=np.array([H,K,A]);
        def fn(u,v): a=u*2*pi*.9999;q=P[0]*(1-v*1.55)+P[1]*v*1.55 if v<.645 else P[1]*(1-(v-.645)/.355)+P[2]*(v-.645)/.355;r=.86+.12*v+.06*math.sin(a*5)*v;return (q[0]+math.sin(a)*r,q[1],q[2]-math.cos(a)*r)
        o.append(ragged(fn,14,7,trouser,seed,rag))
    return o
def legs(f,skin,trouser,bends=(0,.55),**k):
    f.add('Tail',*leg(skin,trouser,bend=bends[0],seed=5,**k));f.add('Tail',*[p.mirror() for p in leg(skin,trouser,bend=bends[1],seed=8,**k)])
def hand(skin,claw=None,x=2.8,y=3.75,curl=.35,spread=1.0,long=1.0,palm=None): # hangs open, fingers down, ready to take
    o=[Clay().ball((0,.0,0),(.30,.5,.44)).limb((0,.75,0),(0,.35,0),.3,.3).mesh(110,28,palm or skin)]
    for i in range(4):
        z=(-.33+.22*i)*spread;L=(.92,1.08,1.0,.8)[i]*long;q=[(0,-.32,z),(-.10,-.32-L*.42,z*1.18),(-.22-curl*.2,-.32-L*.78,z*1.25),(-.42-curl*.5,-.32-L*1.02,z*1.25)];o.append(loft(q,[.115,.105,.085,.05],skin,sides=6,per=2))
        if claw: o.append(horn([q[2],q[3],(q[3][0]-.34-curl*.3,q[3][1]-.42,q[3][2])],[.075,.065,.004],claw,sides=5))
    o.append(loft([(-.08,.15,-.38),(-.2,-.2,-.66),(-.34,-.55,-.7)],[.12,.1,.06],skin,sides=6,per=2));return [p.move(x,y,0) for p in o]
def forearm(col,skin,rag=None,x=2.8): # thin, wrapped
    o=[loft([(x,6.75,0),(x+.08,6.1,0),(x+.02,5.1,0),(x,4.25,0)],[.46,.5,.38,.27],skin,sides=9,per=2)]
    if rag: o+=[ragged(lambda u,v:(x+math.sin(u*2*pi*.9999)*(.6+.3*v),7.0-2.1*v,-math.cos(u*2*pi*.9999)*(.6+.34*v)+.16*v),12,4,rag,4,.5)]
    for i in range(3): o.append(lathe([(.41-.04*i,.07),(.46-.04*i,0),(.41-.04*i,-.07)],col,9).rot(0,0,8-9*(i%2)).move(x,4.95-.33*i,0))
    return o
def arm(skin,sleeve=None,x=2.8):
    o=[loft([(x-.55,9.55,0),(x-.05,9.3,0),(x+.12,8.4,0),(x+.04,7.4,0),(x,6.6,0)],[.6,.66,.56,.46,.44],skin,sides=9,per=2)]
    if sleeve: o.append(ragged(lambda u,v:(x-.75*max(0,1-v*3.4)**1.5+math.sin(u*2*pi*.9999)*lerpk([(0,.1),(.16,.72),(.3,.84),(1,1.05)],v),10.05-.5*(v>.0)*min(1,v*3)-2.6*v,-math.cos(u*2*pi*.9999)*lerpk([(0,.1),(.16,.78),(.3,.9),(1,1.12)],v)),13,7,sleeve,7,.35))
    return o
def ring(r,w,d,col,a0=0,a1=360,n=48,mat='glow',jag=0,seed=1,taper=False): # a broken or whole hoop facing the front, centred on 0
    g=random.Random(seed);V=[];F=[];full=a1-a0>=359.9;m=n if full else n+1
    for i in range(m):
        t=i/n;a=math.radians(a0+(a1-a0)*t);k=(1+jag*(g.random()-.35))*(math.sin(pi*min(1,max(0,t)))**.4 if taper and not full else 1)+.02
        for q,z in((r-w*k*.55,0),(r,-d),(r+w*k,0),(r,d)): V.append((math.sin(a)*q,math.cos(a)*q,z))
    F=[(i*4+j,i*4+(j+1)%4,((i+1)%m)*4+(j+1)%4,((i+1)%m)*4+j) for i in range(n) for j in range(4)]
    if not full: F+=[(3,2,1,0),tuple((m-1)*4+j for j in range(4))]
    return Piece(V,F,col,mat,30).fix()
def ray(a,r,L,w,col,mat='glow',d=.1,waist=.22,hook=0): # one spike of a halo, thickest near the hoop
    return slab([(-w*.35,-.28*L*.3),(-w,L*.08),(-w*.32,L*waist+L*.12),(hook*L*.18,L),(w*.32,L*waist+L*.1),(w,L*.08),(w*.35,-.28*L*.3)],d,col,mat,ridge=d*.8,hole=(0,L*.14)).move(0,r,0).rot(0,0,-a)
def slot(ps,at): return [p.move(*at) for p in ps]
def faceless(f,eye,skin=INKY,h=.2,w=.36,slant=10): f.add('Head',skull_back(skin),face(skin,brow=.12,cheek=.05,nose=.12,chin=.06,jaw=.66));eyes(f,eye,slant=slant,h=h,w=w,z=-1.1)
def mask(skin,crack=None,seed=3): # a still, young face
    p=face(skin,brow=.085,cheek=.05,nose=.16,chin=.07,jaw=.62)
    if crack is not None: p.paint(lambda v,c:mix(c,crack,.96*max((abs(v[0]-.42-.10*math.sin(v[1]*7+1))<.05)*(v[1]<Y+.95),(abs(v[1]-(Y-.25)-.35*(v[0]-.42)-.06*math.sin(v[0]*15))<.045)*(v[0]>.05),(abs(v[0]-.72-.5*(v[1]-Y))<.045)*(v[1]>Y-.1))))
    return [p,slab([(-.15,0),(0,-.05),(.15,0),(0,.045)],.06,dark(skin,.5)).move(0,Y-.62,-1.13)]
def mane(f,col,tip,long=7.5,back=9,fringe=7,wild=.0,seed=2,w=.62,part=.55): # hair with weight: a bowl, long locks behind, strands before the ears
    g=random.Random(seed);f.add('Head',lathe([(0,1.32),(.78,1.14),(1.24,.6),(1.34,0),(1.24,-.55),(.9,-.95)],col,16,wave=lambda a,y:1+.035*math.cos(a*14)).scale(1,1,1.05).move(0,Y+.12,.22))
    for i in range(back):
        a=(i-(back-1)/2)/((back-1)/2);L=long*(1-.22*abs(a))*(.86+.24*g.random());o=wild*(g.random()*.8+.4)
        f.add('Head',lock([(a*.6,Y+1.0-.25*abs(a),.55),(a*1.25,Y-.2+o*.7,1.35+o*.5),(a*1.45,Y-L*.34+o,1.75+o),(a*1.75+.18*math.sin(i*2),Y-L*.7+o*.6,2.25+o*1.3),(a*1.9-.2*math.sin(i*3),Y-L,3.0+o*1.5)],w*(1.05-.25*abs(a)),col,tip))
    for s in(-1,1):
        for i in range(2): f.add('Head',lock([(s*(.7+.25*i),Y+1.0,-.6+.3*i),(s*(1.2+.1*i),Y+.2,-.92+.35*i),(s*(1.22+.12*i),Y-1.2,-1.0+.4*i),(s*(1.4+.1*i),Y-3.1-.7*i,-.9+.5*i)],w*.55,col,tip))
    for i in range(fringe):
        a=(i-(fringe-1)/2)/((fringe-1)/2);d=.3*g.random();m=max(0,1-abs(a-.12)*1.5)*part;f.add('Head',lock([(a*.5,Y+1.42,-.35),(a*.95,Y+1.2,-1.06),(a*1.12+.1*(a>0),Y+.72+.2*m-.25*abs(a),-1.3+.26*abs(a)),(a*1.16+.12*(a>0),Y+.34+.5*m-d-.5*abs(a),-1.32+.36*abs(a))],w*.44,col,tip))
def spikes(f,col,tip,n=11,seed=4,size=1.0): # hair that stands up like a flame
    g=random.Random(seed);f.add('Head',lathe([(0,1.3),(.78,1.12),(1.24,.58),(1.34,0),(1.22,-.6)],col,16,wave=lambda a,y:1+.05*math.cos(a*9)).move(0,Y+.12,.18))
    for r,(m,e,L) in enumerate(((n,14,2.3),(n-2,42,2.5),(n-5,72,2.2))):
        for i in range(m):
            a=math.radians(-150+300*(i+.5*(r%2))/(m-1)) if r<2 else i/m*2*pi;el=math.radians(e+g.uniform(-8,10));l=L*size*g.uniform(.8,1.2);c=math.cos(el);d=V3(math.sin(a)*c,math.sin(el),-math.cos(a+pi)*c if False else math.cos(a)*c)
            p=V3(0,Y+.1,.15)+d*1.05;f.add('Head',lock([p,p+d*l*.4+[0,.12,0],p+d*l*.75+[0,.2,.12],p+d*l+[0,.62*size,.34]],.52*size,col,tip,flat=.6))
    for i in range(6): a=(i-2.5)/2.5;f.add('Head',lock([(a*.45,Y+1.38,-.45),(a*.95,Y+1.2,-1.12),(a*1.15,Y+.74-.2*abs(a),-1.34+.26*abs(a)),(a*1.12+.1,Y+.46-.5*abs(a)-.16*g.random(),-1.36+.36*abs(a))],.31,col,tip))
def robe(f,col,trim,sash,skin,open=1.0,hem=.35,to=None,y1=1.4,seed=6): # half open over the chest, a wide sash, the skirt torn
    f.add('Body',torso(skin,skin).paint(lambda v,c:mix(c,dark(skin,.45),.6*max(gauss(v[1],7.6,.1),gauss(v[1],6.9,.08),gauss(v[0],0,.09)*(v[1]<9))*(v[2]<0))))
    for s in(1,-1): f.add('Body',sheet(lambda u,v,s=s:body_at(s*(.12+open*.42*(1-v)**.8+1.35*u),9.95-4.4*v,.2+.1*v+.03*(s>0)),8,7,.1,col),loft([body_at(s*(.12+open*.42*(1-v)**.8),9.95-4.4*v,.27) for v in np.linspace(0,1,8)],[(.16,.08)]*3,trim,sides=4,per=1))
    f.add('Body',sheet(lambda u,v:body_at(pi+(u-.5)*3.1,9.95-4.5*v,.2+.1*v),9,5,.1,col),tube_band(lambda a,v:body_at(a,6.15-1.35*v,.36+.03*math.sin(v*9)),sash,20),loft([body_at(i/18*2*pi,5.5,.46) for i in range(19)],[.09]*3,trim,sides=5,per=1))
    def sk(u,v): a=pi+(u-.5)*2*pi*.9999;k=1+.10*math.sin(a*9)*v;return (math.sin(a)*(1.6+1.15*v)*k,5.0+(y1-5.0)*v,-math.cos(a)*(1.35+1.05*v)*k+.5*v*v)
    f.add('Body',ragged(sk,28,6,col,seed,hem,.09,to=to,start=.3))
def pinion(L,w,col,tip,mat='solid'): return feather(L,w,col,tip,bend=.22,mat=mat)
def wing(cols,n=9,span=7.0,first=3.2,rows=2,sweep=26,make=None,lift=18,seed=1): # the right one: long feathers fan from a bent arm of bone and down
    g=random.Random(seed);B=spline([(1.0,9.0,1.35),(2.6,10.6,2.0),(4.3,12.1,2.5),(6.0,12.5,3.0)],6);o=[];m=len(B)-1
    for r in range(rows):
        k=n+3*r if r else n
        for i in range(k):
            t=(i+.5)/k;p=np.array(B[int(round(t*m))]);a=lerpk([(0,172),(.5,140),(.8,104),(1,lift+40)],t);L=(lerpk([(0,first),(.45,span*.78),(.8,span),(1,span*1.05)],t))*(1 if r==0 else .5 if r==1 else .3)*g.uniform(.94,1.05);c,tip=cols[(i+r)%len(cols)] if isinstance(cols[0],tuple) and isinstance(cols[0][0],tuple) else cols
            q=(make or pinion)(L,(.62 if r==0 else .56)*(1 if L>3 else .8),c,tip);o.append(q.rot(0,sweep*(.4+.6*t),0).rot(8,0,-a).move(p[0],p[1],p[2]+.05-.13*r+.02*i))
    return B,o
def wingbone(B,col): return loft([tuple(p) for p in B],[(.5,.42),(.42,.36),(.3,.26),(.12,.1)],col,sides=8,per=1)
def cube(s,col): # a shard of light: one long crystal and two splinters that keep it company
    o=[lathe([(0,s*.98),(s*.17,s*.30),(s*.25,-.06*s),(0,-s*.78)],mix(col,WHITE_,.35),5,mat='glow').rot(8,20,-14)]
    for x,y,k,a in((.36,-.12,.42,-38),(-.33,.20,.34,30)): o.append(lathe([(0,s*k),(s*k*.24,s*k*.2),(0,-s*k*.8)],col,4,mat='glow').rot(0,40,a).move(s*x,s*y,s*.08))
    return o
def w_shade(h): # nothing but the dark on its fingers
    return [horn([(h[0]-.1,h[1]-.6,h[2]-.35+.24*i),(h[0]-.35,h[1]-1.4,h[2]-.5+.33*i),(h[0]-.75,h[1]-2.2,h[2]-.6+.4*i)],[.1,.075,.004],SOOT,SNOW,sides=5) for i in range(4)]
def w_halo(h,c1,c2): # a small spiked ring, held by the light in its middle
    o=[ring(1.75,.2,.14,SNOW),ring(1.35,.07,.07,c2)]+[ray(a,1.9,(2.3 if a%90==0 else 1.1),.24 if a%90==0 else .16,SNOW if a%90==0 else c2,hook=.6) for a in range(0,360,30)]
    return [p.rot(0,90,0).rot(14,0,0).move(h[0],h[1]-.6,h[2]-.2) for p in o]
def w_bearer(h,c1,c2): # a dying sun: black, with a mouth of fire
    x,y,z=h[0]-.1,h[1]-1.9,h[2]-.4;o=[lathe([(0,1.12),(.6,.95),(1.0,.5),(1.12,0),(1.0,-.5),(.6,-.95),(0,-1.12)],INKY,20).paint(lambda v,c:mix(c,c2,.9*(math.sin(v[0]*5+v[1]*3)*math.sin(v[2]*4-v[1]*4)>.62))).move(x,y,z)]
    for i in range(9): a=i/9*2*pi;b=a+.55;o.append(flame([(x+math.sin(a)*1.05,y+math.cos(a)*1.05,z-.15),(x+math.sin(a+.25)*1.6,y+math.cos(a+.25)*1.6,z-.1),(x+math.sin(b)*(2.1+.5*(i%2)),y+math.cos(b)*(2.1+.5*(i%2))+.35,z+.1)],.42,c2,c1,up=(0,0,1)))
    return o+[ring(1.2,.16,.1,c1).move(x,y,z),ring(2.35,.045,.045,c1).rot(68,20,0).move(x,y,z),ring(2.0,.04,.04,c2).rot(-52,-30,0).move(x,y,z)]
def w_vow(h,c1,c2,L=12.5): # a slab of night with a broken, burning edge
    x,y,z=h;g=random.Random(9);n=13;edge=[];back=[]
    for i in range(n+1):
        t=i/n;k=1.35+.5*t-(1.7*max(0,t-.8)/.2);edge.append((k*(1 if i%2 else .72)+.12*g.random(),1.4+L*t+(.55 if i%2 else 0)*(t<.95)));back.append((-(.62+.18*(i%3==0))*(1-max(0,t-.86)/.14*.6),1.4+L*t*.97))
    out=back+edge[::-1];body=slab([(a*.86,b) for a,b in out],.3,COAL,ridge=.16,hole=(.2,1.4+L*.5));rim=slab(out,.13,c1,'glow');vein=slab([(-.12,2.2),(.12,3.0),(-.05,L*.45),(.22,L*.6),(.02,L*.98),(-.2,L*.62),(-.02,L*.44),(-.28,3.1)],.66,c1,'glow')
    o=[p.rot(0,90,0).move(x,y,z) for p in(body,rim,vein)]
    o+=[*grip(h),*[horn([(x,y+1.3,z+s*.3),(x,y+1.55,z+s*1.5),(x,y+(2.6 if s>0 else .5),z+s*2.3)],[.34,.27,.02],COAL,c2) for s in(-1,1)],gem((x,y+1.5,z),.42,c1).rot(0,90,0,at=(x,y+1.5,z))]
    for i in range(3): o.append(cloth(loft([(x,y-1.9,z+.1),(x+.25*(i-1),y-3.0,z+.7),(x-.2*(i-1),y-4.3-.4*i,z+1.0),(x+.35*(i-1),y-5.6-.6*i,z+1.8)],[(.12,.04),(.26,.05),(.22,.05),(.02,.02)],BLOOD,sides=4,tip=INKY)))
    return o
def grip(h,col=rgb(60,10,20),trim=COAL,lo=-1.9,hi=1.2):
    return [tube(lambda a,t:(h[0]+math.sin(a)*(.2+.03*math.sin(t*44+(a>pi)*pi)),h[1]+lo+(hi-lo)*t,h[2]-math.cos(a)*(.27+.03*math.sin(t*44))),8,16,col,sharp=60),lathe([(.2,.2),(.36,.08),(.3,-.14),(0,-.6)],trim,8).move(h[0],h[1]+lo,h[2])]
def w_dawn(h,c1,c2,L=11.5): # white steel, a sun for a guard, dawn along the edge
    x,y,z=h;out=[(-.46,2.6),(-.52,L*.55),(-.36,L*.9),(0,L+2.4),(.5,L*.9),(.72,L*.55),(.6,2.6)];b=slab([(a*.8,q) for a,q in out],.24,SNOW,ridge=.15,hole=(.05,L*.5));e=slab(out,.1,c1,'glow');v=slab([(-.07,3),(.0,L*.98),(.07,3)],.6,c2,'glow')
    o=[p.rot(0,90,0).move(x,y,z) for p in(b,e,v)]+grip(h,rgb(240,236,240),AURUM)+[lathe([(0,.24),(.62,.2),(.86,0),(.62,-.2),(0,-.24)],INKY,18).rot(0,0,90).move(x,y+1.9,z)]
    return o+[p.rot(0,90,0).move(x,y+1.9,z) for p in [ring(.95,.16,.12,c1)]+[ray(a,1.02,1.9 if a%90==0 else 1.0,.2,AURUM,'solid') for a in range(0,360,30)]]
# the five ----------------------------------------------------------------------------------------------------------------
W1=rgb(226,230,246)
def varekh1(): # a hood, a torn cloak, two white eyes
    f=base('varekh1');A=rgb(196,192,206);f.add('Body',torso(COAL,INKY),*lames(INKY,COAL,rows=2),cloak(INKY,rgb(64,62,84),seed=3,cut=.5),loft([body_at(i/16*2*pi,5.1,.2) for i in range(17)],[.13]*3,SOOT,sides=5,per=1))
    def sk(u,v): a=pi+(u-.5)*2*pi*.9999;k=1+.12*math.sin(a*7)*v;return (math.sin(a)*(1.5+.7*v)*k,5.0-2.9*v,-math.cos(a)*(1.25+.6*v)*k+.3*v*v)
    f.add('Body',ragged(sk,22,5,COAL,12,.55,.08,to=SOOT));f.add('Head',*hood(INKY));faceless(f,rgb(250,250,255));legs(f,A,None)
    f.pair('ArmR','ArmL',*arm(INKY,INKY));f.pair('ForeR','ForeL',*forearm(SOOT,A,INKY),*hand(A,curl=.5));f.add('Hand',*w_shade((2.8,3.6,0)))
    H=(0,Y+.5,1.9);f.add('Halo',*slot([ring(2.7,.17,.1,W1,a,b,n=16,jag=.9,seed=a,taper=True) for a,b in((-62,18),(40,112),(196,262))]+[ray(-24,2.8,1.5,.15,W1),ray(78,2.8,1.0,.12,W1)],H),color=W1);return f
def varekh2():
    f=base('varekh2');A=rgb(214,206,218);M=rgb(255,34,156);P=rgb(150,12,92);f.add('Body',torso(INKY,INKY),*cuirass(COAL,P,keel=.5,point=1.0,low=7.2,back=False),*lames(INKY,P,rows=3),cloak(INKY,P,seed=5,cut=.55,flare=1.16,wind=2.0,start=.5))
    f.add('Body',cloak(P,M,seed=6,cut=.4,flare=.92,wind=1.5,nu=20,nv=6,open=62,start=.4).scale(.95,1,.93,at=(0,8,0)))
    def sk(u,v): a=pi+(u-.5)*2*pi*.9999;k=1+.12*math.sin(a*7)*v;return (math.sin(a)*(1.55+.85*v)*k,5.0-3.4*v,-math.cos(a)*(1.3+.75*v)*k+.4*v*v)
    f.add('Body',ragged(sk,24,5,INKY,12,.55,.08,to=P));f.add('Head',*hood(INKY,point=1.0,seed=7));faceless(f,rgb(255,236,250),h=.24,w=.38,slant=16);legs(f,A,INKY)
    for i in range(5): a=(i-2)/2;f.add('Head',lock([(a*.6,Y+1.3,-.75),(a*.98,Y+1.05,-1.26),(a*1.12,Y+.62-.2*abs(a),-1.46),(a*1.1+.08,Y+.42-.7*abs(a),-1.42)],.27,SNOW,rgb(255,190,232)))
    for s in(-1,1): f.add('Head',lock([(s*.85,Y+.6,-1.0),(s*1.1,Y-.8,-1.35),(s*1.25,Y-2.6,-1.5),(s*1.5,Y-4.6,-1.3)],.36,SNOW,rgb(255,190,232)))
    f.pair('Body','Body',*[horn([(2.1+.55*i,9.9-.15*i,.2),(3.1+.7*i,11.0+.5*(1-i),.35),(3.4+1.1*i,12.6-1.0*i,.1)],[.36,.27,.012],INKY,M) for i in range(2)])
    f.pair('ArmR','ArmL',*arm(INKY,INKY));f.pair('ForeR','ForeL',*forearm(P,INKY,INKY),*hand(INKY,claw=M,curl=.3),color=M);f.add('Hand',*w_halo((2.8,3.6,0),rgb(255,214,244),M),color=M)
    H=(0,Y+.5,1.9);f.add('Halo',*slot([ring(3.0,.24,.13,SNOW,jag=.5,seed=2),ring(2.45,.06,.06,M)],H),*slot([ray(a,3.15,3.6 if a%120==0 else 1.35 if a%60==0 else .75,.3 if a%120==0 else .18,SNOW) for a in range(0,360,20)],H),color=SNOW)
    f.add('Halo',*slot([lathe([(0,.42),(.3,.3),(.42,0),(.3,-.3),(0,-.42)],INKY,12).move(math.sin(math.radians(a))*4.4,math.cos(math.radians(a))*4.4,0) for a in(60,180,300)]+[ring(.55,.08,.06,M).move(math.sin(math.radians(a))*4.4,math.cos(math.radians(a))*4.4,0) for a in(60,180,300)],H),color=M);return f
def varekh3():
    f=base('varekh3');S=rgb(240,226,222);N=rgb(30,38,84);T=rgb(196,204,232);B=rgb(58,92,190);K=rgb(24,16,24);O=rgb(255,132,30);robe(f,N,T,B,S,open=1.5,to=rgb(14,16,40),y1=2.2)
    crack=lambda v,c:mix(c,K,.95*max((abs(v[0]-.9-.28*math.sin(v[1]*2.4))<.09),(abs(v[1]-8.2-.7*math.sin(v[0]*2.2))<.07)*(v[0]>.2),(abs(v[0]-.2-.45*(v[1]-8.6))<.07)*(v[1]>8.4))*(v[2]<0)*(v[1]>6.4))
    f.P[0]['p'].paint(crack);H=rgb(214,212,226) # pale hakama
    def hk(u,v): a=pi+(u-.5)*2*pi*.9999;k=1+.13*math.cos(a*8)*v**.6;return (math.sin(a)*(1.45+.75*v)*k,4.9-4.4*v,-math.cos(a)*(1.2+.75*v)*k+.55*v*v)
    f.add('Tail',ragged(hk,30,6,H,21,.22,.09,to=rgb(120,124,168),start=.45));legs(f,S,None)
    f.add('Body',*cloth(*[loft([(-1.35,5.5,-.9),(-1.9-.2*i,4.2,-1.5),(-1.7+.3*i,2.6-.5*i,-1.7),(-2.2+.4*i,.8-.7*i,-1.2)],[(.2,.05),(.42,.06),(.4,.06),(.1,.03)],B,sides=4,tip=rgb(26,40,110)) for i in range(2)]))
    f.add('Head',skull_back(S),*mask(S,K));mane(f,SNOW,rgb(186,192,224),long=9.6,back=11,fringe=8);G=slab([(-.3,-.02),(-.09,.13),(.17,.12),(.3,.18),(.15,-.08),(-.09,-.1)],.12,O,'glow',ridge=.05)
    f.add('Head',G.rot(0,-20,7).move(.44,Y+.12,-1.09),color=O);f.add('Head',slab([(-.3,.03),(0,-.05),(.3,.04),(0,-.12)],.05,K).rot(0,20,-4).move(-.44,Y+.02,-1.12)) # the other eye is shut
    f.pair('ArmR','ArmL',arm(S)[0]);f.add('ArmL',*[p.mirror() for p in sleeve(N,T,y=11.4,wide=1.25,long=2.6,low=.6)]);f.add('ForeL',*[p.mirror() for p in sleeve(N,T,wide=1.55,long=3.7,low=1.9)])
    f.add('ArmR',ragged(lambda u,v:(2.65+math.sin(u*2*pi*.9999)*(.74+.2*v),9.8-1.7*v,-math.cos(u*2*pi*.9999)*(.78+.2*v)),12,3,N,7,.5));f.pair('ForeR','ForeL',*forearm(K,S),*hand(S,curl=.6,palm=S))
    # threads of ember round the arm that holds the sun, and off the fingers
    f.add('ForeR',*[tube(lambda a,t,q=q:(2.8+math.sin(t*11+q)*(.72-.18*t)+math.sin(a)*.045,6.7-2.9*t,math.cos(t*11+q)*(.72-.18*t)+math.cos(a)*.045),4,26,O,'glow') for q in(0,2.1,4.2)],color=O)
    f.add('Hand',*w_bearer((2.8,3.6,0),rgb(255,190,84),rgb(255,70,14)),color=rgb(255,100,20))
    f.joint('WingL',(-1.0,9.0,1.35),'Body');Bn,W=wing((SNOW,rgb(196,204,236)),n=10,span=7.6,rows=3);f.add('WingL',*[p.mirror() for p in W],wingbone(Bn,SNOW).mirror())
    q=(0,Y+.5,1.9);f.add('Halo',*slot([ring(3.1,.09,.08,O),ring(3.45,.045,.05,rgb(255,190,84),20,340,taper=True)]+[ray(a,3.2,1.0 if a%60 else 1.9,.13,O) for a in range(0,360,30)],q),color=O);return f
def plate(f,K,T,glow):
    f.add('Body',torso(INKY,INKY),*cuirass(K,T,keel=.8,point=1.2),*lames(INKY,T),*skirt(K,T,n=8,length=2.6,rows=2,pointy=.5,flare=.55),gem((0,8.35,-2.4),.5,glow),color=glow)
def shoulder(K,T,glow): # three claws of plate, one over the other
    return [*pauldron(K,T,rows=3,size=1.3),*[horn([(3.3+.25*i,10.3-.45*i,.1),(4.6+.35*i,11.5-.7*i,.3),(5.3+.5*i,13.2-1.3*i,.1)],[.5-.07*i,.36,.012],K,glow,sides=6) for i in range(3)]]
def shard(L,w,c,tip,mat='solid'): return slab([(-w*.42,0),(-w*.9,L*.32),(-w*.5,L*.62),(-w*.62,L*.66),(.05,L),(w*.35,L*.6),(w*.72,L*.34),(w*.36,0)],.1,c,mat,ridge=.09,hole=(0,L*.4)).paint(lambda v,c0:mix(c0,tip,max(0,min(1,(v[1]/L-.35)*1.5))))
def varekh4():
    f=base('varekh4');K=rgb(28,24,34);R=rgb(176,14,30);G=rgb(255,36,40);S=rgb(238,222,220);plate(f,K,R,G)
    f.add('Body',cloak(INKY,rgb(140,6,22),seed=9,y0=9.6,y1=-1.6,open=66,flare=1.5,wind=3.4,nu=32,nv=10,cut=.5,start=.4),*skirt(rgb(90,6,18),R,n=7,length=3.7,rows=1,pointy=.9,flare=.55))
    for s in(-1,1): f.add('Body',sheet(lambda u,v,s=s:(s*(1.0+1.55*v+.3*math.sin(u*pi)),9.9+(2.9-1.2*u)*v-.3*u,1.35-2.1*u-.35*v),6,4,.13,K),loft([(s*(1.0+1.55+.3*math.sin(u*pi)),9.9+(2.9-1.2*u)-.3*u,1.35-2.1*u-.35) for u in np.linspace(0,1,7)],[.09]*3,R,sides=4,per=1)) # a high torn collar
    f.pair('Body','Body',*shoulder(K,R,G));f.pair('ArmR','ArmL',*upper_arm(K,INKY));f.pair('ForeR','ForeL',*gauntlet(K,R,INKY,fin=3,glow=G),color=G);f.add('ForeR',*fist(INKY,K));f.add('ForeL',*[p.mirror() for p in hand(INKY,claw=G,curl=.4,long=1.15)],color=G)
    f.pair('Tail','Tail',*leg(INKY,None,foot=False),*[p for p in(sheet(lambda u,v:(.95+math.sin((u-.5)*4.2)*(.62-.2*v),3.4-2.9*v,-.45+.75*v-math.cos((u-.5)*4.2)*(.6-.2*v)),6,4,.12,K),horn([(.95,3.3,-1.0),(1.0,3.9,-1.45),(1.0,4.7,-1.5)],[.42,.3,.012],K,R),loft([(.85,.7,.3),(.9,-.3,.1),(.92,-1.2,-.25),(.92,-1.9,-.5)],[(.36,.42),(.34,.44),(.24,.24),(.02,.02)],K,sides=7,per=2))])
    f.add('Head',skull_back(S),*mask(S));eyes(f,G,slant=15,h=.13,w=.3,z=-1.1);spikes(f,SNOW,rgb(210,204,220),size=1.12)
    f.add('Head',sheet(lambda u,v:(math.sin((u-.5)*2.5)*1.12,Y-.38-.95*v,-math.cos((u-.5)*2.5)*1.2-.08+.12*v),10,4,.1,K).paint(lambda v,c:mix(c,R,.9*(abs(abs(v[0])-.36)<.06)))) # a half mask
    f.add('Hand',*w_vow((2.8,3.6,0),G,rgb(200,0,26)),color=G)
    f.joint('WingR',(1.0,9.0,1.35),'Body');f.joint('WingL',(-1.0,9.0,1.35),'Body')
    B,W=wing((rgb(226,18,34),rgb(110,0,16)),n=9,span=8.6,rows=2,make=shard,seed=3);f.add('WingR',*W,wingbone(B,rgb(120,6,20)));B,W=wing((INKY,rgb(74,14,34)),n=9,span=8.6,rows=2,make=shard,seed=5);f.add('WingL',*[p.mirror() for p in W],wingbone(B,INKY).mirror())
    q=(0,Y+.5,1.9);f.add('Halo',*slot([ring(3.0,.2,.13,G),ring(3.7,.07,.06,G)]+[ray(a,3.1,(5.2 if a==180 else 3.6),.42,G,hook=0) for a in(0,90,180,270)]+[ray(a,3.75,1.0,.16,G) for a in(30,60,120,150,210,240,300,330)],q),color=G)
    f.pair('Body','Body',*[lathe([(0,.62),(.16,.1),(.2,-.08),(.12,-.24),(0,-.28)],rgb(210,6,26),7).move(x,y,z) for x,y,z in((4.3,6.0,-.6),(5.2,8.0,.9),(3.9,3.0,1.2))]);return f
def varekh5():
    f=base('varekh5');W=rgb(246,240,240);T=AURUM;G=rgb(255,176,48);R=rgb(255,36,54);V=rgb(92,70,255);C=rgb(170,16,40);S=rgb(250,238,232)
    f.add('Body',torso(INKY,S),*cuirass(W,T,keel=.7,point=1.2),*lames(C,T),*skirt(W,T,n=8,length=3.2,rows=2,pointy=.7,flare=.6),*skirt(C,T,n=7,length=4.6,rows=1,pointy=1.0,flare=.62),lathe([(0,.2),(.5,.16),(.66,0),(.5,-.16),(0,-.2)],INKY,16).rot(90,0,0).move(0,8.35,-2.4),ring(.74,.12,.09,G).move(0,8.35,-2.45),*[ray(a,.8,.9 if a%90==0 else .5,.1,G).move(0,8.35,-2.45) for a in range(0,360,45)],color=G)
    f.add('Body',cloak(W,C,seed=11,y0=9.7,y1=-2.4,open=64,flare=1.55,wind=3.6,nu=32,nv=10,cut=.3,start=.42),cloak(INKY,rgb(120,10,34),seed=12,y0=9.5,y1=-3.0,open=70,flare=1.72,wind=4.3,nu=26,nv=7,cut=.45,start=.45))
    f.pair('Body','Body',*pauldron(W,T,rows=4,size=1.36),*[ray(-20-26*i,0,3.6-.6*i,.42,T,'solid',d=.16).rot(0,14,0).move(3.7,10.4-.35*i,.1) for i in range(3)])
    f.pair('ArmR','ArmL',*upper_arm(W,INKY));f.pair('ForeR','ForeL',*gauntlet(W,T,INKY,fin=2,glow=G),color=G);f.add('ForeR',*fist(INKY,W));f.add('ForeL',*[p.mirror() for p in hand(INKY,claw=G,curl=.2,long=1.2)],color=G)
    f.pair('Tail','Tail',*leg(INKY,None,foot=False),sheet(lambda u,v:(.95+math.sin((u-.5)*4.2)*(.62-.2*v),3.4-2.9*v,-.45+.75*v-math.cos((u-.5)*4.2)*(.6-.2*v)),6,4,.12,W),horn([(.95,3.3,-1.0),(1.0,3.9,-1.45),(1.0,4.7,-1.5)],[.42,.3,.012],T),loft([(.85,.7,.3),(.9,-.3,.1),(.92,-1.2,-.25),(.92,-1.9,-.5)],[(.36,.42),(.34,.44),(.24,.24),(.02,.02)],W,sides=7,per=2))
    f.add('Head',skull_back(S),*mask(S));eyes(f,G,slant=12,h=.15,w=.31,z=-1.1);mane(f,SNOW,rgb(255,214,150),long=11.5,back=11,fringe=8,wild=.55,seed=5)
    f.add('Head',*[slab([(-.22,0),(0,-.12),(.22,0),(.05,L)],.12,T,ridge=.07).rot(-10,0,-a*17).move(a*.38,Y+1.18-.09*a*a,-1.0+.12*abs(a)) for a,L in((-3,1.1),(-2,1.6),(-1,2.2),(0,3.2),(1,2.2),(2,1.6),(3,1.1))],gem((0,Y+1.3,-1.25),.24,R),color=R)
    f.add('Hand',*w_dawn((2.8,3.6,0),G,R),color=G)
    f.joint('WingR',(1.0,9.0,1.35),'Body');f.joint('WingL',(-1.0,9.0,1.35),'Body')
    B,Q=wing((rgb(255,206,110),rgb(214,120,24)),n=11,span=12.4,first=5,rows=2,seed=7);f.add('WingL',*[p.mirror() for p in Q],wingbone(B,T).mirror())
    B,Q=wing((rgb(150,150,255),rgb(66,40,214)),n=10,span=12.8,first=5.4,rows=2,make=shard,seed=8);f.add('WingR',*Q,wingbone(B,rgb(60,48,140)))
    # the halo, whole: a black sun, its hoop, and a crown of rays
    q=(0,Y+.7,2.3);f.J['Halo']=(q,'Head');f.add('Halo',*slot([lathe([(0,.16),(2.2,.12),(2.7,0),(2.2,-.12),(0,-.16)],INKY,30).rot(90,0,0),ring(2.75,.34,.16,G,n=60),ring(3.75,.09,.08,R,n=60),ring(5.6,.12,.09,T,n=60,mat='solid')]+[ray(a,3.0,(5.6 if a%90==0 else 3.6 if a%45==0 else 2.1),(.5 if a%90==0 else .34 if a%45==0 else .22),G) for a in np.arange(0,360,15)]+[slab([(0,.7),(.22,0),(0,-.5),(-.22,0)],.16,T,ridge=.1).rot(0,0,-a).move(math.sin(math.radians(a))*5.8,math.cos(math.radians(a))*5.8,0) for a in range(15,360,30)],q),color=G)
    for i,(x,y,z,s) in enumerate(((-5.6,3.4,-.6,1.0),(5.9,3.0,.4,1.25),(-6.9,6.2,1.6,.7),(6.9,6.4,1.2,.62),(4.4,.4,-.8,.6),(-4.0,.0,1.2,.75))): f.joint(f'Orb{i+1}',(x,y,z),'Body');f.add(f'Orb{i+1}',*slot([p.rot(20*i,31*i,14) for p in cube(s,R)],(x,y,z)),color=R)
    return f
# what their ultimates put on the stage (Assets.Ult) ------------------------------------------------------------------------
def prop(n,h=10): f=Figure(n,h);f.folder='Ult';f.joint('Body',(0,0,0));return f
def fit(f): # the measure of the thing itself, standing on the ground
    V=np.vstack([q['p'].V for q in f.P]);lo,hi=V[:,1].min(),V[:,1].max()
    for q in f.P: q['p'].move(0,-lo,0)
    f.height=float(hi-lo);return f
def hull(p,th): # the drawn line round a shape: a slightly larger shell turned inside out, so only its rim is seen, from every side
    V=p.V;key={};ix=[key.setdefault(tuple(np.round(v,3)),len(key)) for v in V];N=np.zeros((len(key),3))
    for f in p.F:
        n=np.zeros(3)
        for i in range(1,len(f)-1): n+=np.cross(V[f[i]]-V[f[0]],V[f[i+1]]-V[f[0]])
        for i in f: N[ix[i]]+=n
    N/=np.maximum(1e-9,np.linalg.norm(N,axis=1))[:,None];q=Piece(V+N[ix]*th,[tuple(f[::-1]) for f in p.F],WHITE_,mat='glow',sharp=180);return q
def thorn(): # a claw of glowing crystal as tall as a tower, one edge burning
    f=prop('thorn');g=random.Random(4);P=[(0,-1.5,0),(.5,2.5,-.2),(.7,6.5,-1.0),(.1,10.5,-3.0),(-1.0,13.6,-6.2)];R=[(1.7,2.1),(1.5,1.9),(1.15,1.5),(.7,.95),(.02,.02)]
    f.add('Body',loft(P,R,rgb(92,92,100),sides=7,per=3,sharp=14,tip=rgb(170,170,180),twist=20),*[horn([(.3+.2*g.random(),1.5+2.2*i,-.3-.25*i*i*.35),(1.5-.1*i,2.6+2.3*i,-1.2-.45*i),(1.9-.2*i,4.2+2.3*i,-1.2-.6*i)],[.62-.07*i,.4,.01],rgb(170,170,180),rgb(92,92,100),sides=5) for i in range(4)],*[horn([(.1,1.0+2.4*i,.6-.3*i),(-1.3,2.0+2.4*i,.4-.45*i),(-1.7,3.7+2.4*i,-.2-.6*i)],[.55-.06*i,.36,.01],rgb(170,170,180),rgb(92,92,100),sides=5) for i in range(4)],color=WHITE_)
    e=[(p[0],p[1]+.25,p[2]-r[1]*.98) for p,r in zip(P,R)];f.add('Body',loft(e,[(.10,.34),(.13,.36),(.11,.3),(.08,.22),(.01,.01)],WHITE_,mat='glow',sides=4,per=3),color=WHITE_)
    return fit(f)
def vowsword(): f=prop('vowsword');f.add('Body',*[p for p in w_vow((0,4,0),WHITE_,rgb(200,0,26))],color=WHITE_);return fit(f)
def dawnsword(): f=prop('dawnsword');f.add('Body',*w_dawn((0,4,0),WHITE_,rgb(255,40,60)),color=WHITE_);return fit(f)
def halowheel(): # the crown behind the god, big enough to hang in the sky; faces the front
    f=prop('halowheel');q=(0,11,0);f.add('Body',*slot([ring(5.0,.30,.22,WHITE_,n=72),ring(5.32,.05,.08,WHITE_,n=72),ring(7.6,.10,.10,WHITE_,n=72)],q),color=WHITE_,name='Heart');f.add('Body',*slot([ray(a,5.3,(5.6 if a%90==0 else 3.8 if a%45==0 else 2.2),(.72 if a%90==0 else .5 if a%45==0 else .3),WHITE_,d=.2) for a in np.arange(0,360,11.25)],q),color=WHITE_)
    f.add('Body',*slot([ring(6.6,.2,.16,rgb(170,170,170),n=72)]+[slab([(0,1.1),(.34,0),(0,-.8),(-.34,0)],.24,rgb(190,190,190),ridge=.14,mat='glow').rot(0,0,-a).move(math.sin(math.radians(a))*7.9,math.cos(math.radians(a))*7.9,0) for a in np.arange(11.25,360,22.5)],q),color=WHITE_);return fit(f)
def voidcube(): f=prop('voidcube');f.add('Body',*cube(6,WHITE_),color=WHITE_);return fit(f)
def darksun(): # a young star: a white heart in a coat of flames that are all wound the same way round it. Three parts, so that the game can grade its colour
    f=prop('darksun');g=np.random.default_rng(5);f.add('Body',lathe([(math.sin(t)*2.3,math.cos(t)*2.3) for t in np.linspace(0,pi,9)],WHITE_,16,mat='glow',sharp=180),color=WHITE_,name='Heart')
    for i in range(40):
        z=1-2*(i+.5)/40;a0=i*2.39996;e0=math.asin(z);near=i%2==0;far=g.uniform(3.2,4.4) if near else g.uniform(5.2,7.2);sw=g.uniform(.9,1.3) if near else g.uniform(1.2,1.8);P=[]
        for k in range(9):
            t=k/8;r=1.9+(far-1.9)*t**1.2;a=a0+sw*t**1.1;e=e0*(1-.35*t);P.append((math.cos(a)*math.cos(e)*r,math.sin(e)*r,math.sin(a)*math.cos(e)*r))
        w=g.uniform(.34,.52) if near else g.uniform(.30,.50);W=[(w*q,w*q*.32) for q in(.4,.9,1.05,.98,.8,.58,.36,.16,.012)];f.add('Body',loft(P,W,WHITE_,mat='glow',sides=4,per=2,sharp=180),color=WHITE_,name='Inner' if near else 'Outer')
    return fit(f)
def voiddome(): # a world of its own: a black sky seen from inside, light only along its horizon, and a black floor. One hundred across the radius
    f=prop('voiddome',100);g=np.random.default_rng(9);n=96;E=[0,1.5,3.5,7,12,20,31,45,62,80];st=g.uniform(0,1,n)**3;st=(st+np.roll(st,1)*.4)/1.4;V=[];C=[];F=[]
    for j,e in enumerate(E):
        for i in range(n):
            a=i/n*2*pi;q=math.radians(e);V.append((math.cos(a)*math.cos(q)*100,math.sin(q)*100,math.sin(a)*math.cos(q)*100));t=e/90;k=.95*math.exp(-(e/5.5)**1.2)+.55*st[i]*math.exp(-((e-16)/15)**2)+.02;C.append((k,k,k))
    V.append((0,100,0));C.append((.01,.01,.01));m=len(E)
    for j in range(m-1):
        for i in range(n): a,b=j*n+i,j*n+(i+1)%n;F.append((a,b,b+n,a+n))
    for i in range(n): F.append(((m-1)*n+i,(m-1)*n+(i+1)%n,m*n))
    d=Piece(V,F,WHITE_,sharp=80);d.C=np.array(C,float)
    # seen from inside
    v=d.V;q=F[0];nrm=np.cross(v[q[1]]-v[q[0]],v[q[2]]-v[q[0]]);mid=v[list(q)].mean(0)
    if nrm@mid>0: d.F=[tuple(x[::-1]) for x in d.F]
    f.add('Body',d);V=[(0,0,0)];C=[(.05,.05,.05)];F=[];R_=[8,20,38,60,82,100]
    for j,r in enumerate(R_):
        for i in range(48): a=i/48*2*pi;V.append((math.cos(a)*r,2.4*max(0,(r-32)/68)**1.25,math.sin(a)*r));k=.045+.5*(r/100)**5;C.append((k,k,k))
    for i in range(48): F.append((0,1+(i+1)%48,1+i))
    for j in range(len(R_)-1):
        for i in range(48): a,b=1+j*48+i,1+j*48+(i+1)%48;F.append((a,b,b+48,a+48))
    e=Piece(V,F,WHITE_,sharp=80);e.C=np.array(C,float);q=e.F[60];nrm=np.cross(e.V[q[1]]-e.V[q[0]],e.V[q[2]]-e.V[q[0]])
    e.F=[(x if np.cross(e.V[x[1]]-e.V[x[0]],e.V[x[2]]-e.V[x[0]])[1]>0 else tuple(x[::-1])) for x in e.F];f.add('Body',e,name='Floor')
    f.bake=lambda *a,**k:f;return f
PROPS=dict(voiddome=voiddome,thorn=thorn,vowsword=vowsword,dawnsword=dawnsword,halowheel=halowheel,voidcube=voidcube,darksun=darksun)
ALL=dict(varekh1=varekh1,varekh2=varekh2,varekh3=varekh3,varekh4=varekh4,varekh5=varekh5)
