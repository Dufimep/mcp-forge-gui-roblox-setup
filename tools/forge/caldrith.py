"""Caldrith, the Drowned Moon: a knight who walked down into the black sea to shut its gate, and came back with the sea inside
him. Five evolutions, one greatsword that grows with him, and the props of his leaps. His blue cloak hangs in strips on
joints of its own (Drape<column>r<row>): the game lets them fall, stream and swing as cloth does (Client/Cloth.luau)."""
from kit import *
import varekh as vk
from varekh import ragged,ring,ray,slot,shard,hand,prop,fit,hull,INKY,WHITE_
BLUE=rgb(34,84,196);DEEP=rgb(16,34,96);TIDE=rgb(10,12,34);MAIL=rgb(74,82,104);LEATHER=rgb(74,54,48);STRAP=rgb(46,34,38);BONEW=rgb(206,204,214)
FEET=-1.9
LV={ # steel, trim, glow of the abyss, glow of the slits, cloak, what the cloak runs into
 1:dict(S=rgb(108,116,138),T=rgb(128,138,164),G=rgb(120,96,255),E=rgb(150,226,255),B=rgb(34,80,178),H=rgb(16,24,62)),
 2:dict(S=rgb(94,102,130),T=rgb(134,144,180),G=rgb(140,84,255),E=rgb(176,150,255),B=rgb(36,82,192),H=rgb(20,14,54)),
 3:dict(S=rgb(78,90,124),T=rgb(150,164,198),G=rgb(76,150,255),E=rgb(130,236,255),B=rgb(30,92,214),H=rgb(18,14,60)),
 4:dict(S=rgb(148,158,188),T=rgb(236,214,150),G=rgb(120,120,255),E=rgb(226,244,255),B=rgb(38,88,226),H=rgb(38,24,120)),
 5:dict(S=rgb(54,58,92),T=rgb(196,214,255),G=rgb(160,70,255),E=rgb(236,220,255),B=rgb(44,74,236),H=rgb(60,14,130))}
def base(id):
    f=Figure(id,14);f.joint('Body',(0,5.4,0));f.joint('Tail',(0,4.9,0));f.joint('Head',(0,10.35,.1),'Body');f.joint('Halo',(0,Y+.6,2.2),'Body')
    for s,i in((1,'R'),(-1,'L')):
        f.joint('Arm'+i,(s*2.8,9.2,0),'Body');f.joint('Fore'+i,(s*2.8,6.6,0),'Arm'+i);f.joint('LegB'+i,(s*.92,4.85,0),'Tail');f.joint('ShinB'+i,(s*1.02,1.65,-.18),'LegB'+i)
    f.joint('Hand',(2.8,3.6,0),'ForeR');return f
def rivet(x,y,z,c,r=.07): return lathe([(0,r),(r*.8,r*.5),(r,0),(0,-.02)],c,6).rot(-90,0,0).move(x,y,z)
# the helm: a closed one, drawn to a prow in front, swept fins along the crown -----------------------------------------
def helm(c,lv):
    S,T,G,E=c['S'],c['T'],c['G'],c['E'];D=dark(S,.42);o=[]
    def bowl(a,t):
        y=lerpk([(0,1.62),(.1,1.55),(.28,1.18),(.5,.55),(.74,-.2),(1,-1.2)],t);r=lerpk([(0,.02),(.1,.46),(.28,.98),(.5,1.22),(.74,1.24),(1,1.02)],t);k=.24*gauss(math.sin(a),0,.2)*max(0,math.cos(a))*min(1,t*2.2)
        return (math.sin(a)*r*.98,Y+y,-math.cos(a)*r*1.1-k+.1)
    o.append(tube(bowl,18,9,S))
    o.append(sheet(lambda u,v:(lambda a:(math.sin(a)*1.0*(1.08-.03*v),Y+.02-.16*v,-math.cos(a)*1.12*(1.1-.02*v)+.02))((u-.5)*2.5),14,1,.05,INKY)) # the dark behind the slit
    def visor(u,v): # two plates that meet in a sharp prow and run down to a point
        a=(u-.5)*2*1.32;m=gauss(a,0,.42);y=.0-1.52*v-.62*m*v**1.4+.26*(1-m)*(1-v)-.16*m*(1-v);r=lerpk([(0,1.32),(.45,1.36),(1,1.05)],v)
        return (math.sin(a)*r*(.96-.1*v*m),Y+y,-math.cos(a)*r*1.02-.52*gauss(a,0,.3)*(1-.25*v)+.06)
    p=sheet(visor,18,8,.11,S,sharp=26);p.paint(lambda v,c0:mix(c0,D,.75*max(gauss((v[1]-Y+.62)*1.0+.42*abs(v[0]),0,.045),gauss((v[1]-Y+.98)+.42*abs(v[0]),0,.045))*(abs(v[0])>.18)));o.append(p)
    for q in(0,1): o.append(loft([np.array(visor(i/18,q))*[1.02,1,1.02] for i in range(19)],[.055+.02*q]*3,T,sides=4,per=1))
    o.append(loft([np.array(visor(.5,j/8))+[0,0,-.03] for j in range(9)],[.06]*3,T,sides=4,per=1))
    def brow(u,v): a=(u-.5)*2*1.5;m=gauss(a,0,.36);return (math.sin(a)*(1.27+.12*v),Y+.86-.5*v-.24*m*v+.2*(1-m)*v+.1*abs(a),-math.cos(a)*(1.3+.2*v)-.3*m*v+.05)
    o.append(sheet(brow,16,3,.12,S,sharp=28));o.append(loft([np.array(brow(i/16,1))*[1.02,1,1.02] for i in range(17)],[.065]*3,T,sides=4,per=1))
    for s in(-1,1):
        for k in range(4): a=s*(.42+.2*k);o.append(slab([(-.035,-.2),(.035,-.2),(.035,.2),(-.035,.2)],.06,INKY).rot(0,-math.degrees(a),s*16).move(math.sin(a)*1.32,Y-.78-.03*k,-math.cos(a)*1.4-.28*gauss(a,0,.3)+.02))
        o.append(lathe([(0,.16),(.24,.13),(.36,.04),(.36,-.08)],T,10).rot(0,0,-s*90).move(s*1.25,Y+.02,.12));o+=[rivet(math.sin(s*a)*1.36,Y+.46+.1*a,-math.cos(a)*1.42,T,.055) for a in(.5,.85,1.2)]
    # fins: blades of steel swept back like the back of something that lives deep down
    n=(4,5,6,6,7)[lv-1];br={1:(1,2),2:(3,),3:(),4:(),5:()}[lv]
    for i in range(n):
        t=i/(n-1);a=math.radians(38+104*t);L=(1.7+.36*lv)*(.6+.75*math.sin(pi*(.14+.62*t)))*(.45 if i in br else 1);y0=Y+.1+math.sin(a)*1.42;z0=-math.cos(a)*1.5+.12;w=.36
        out=[(-w,-.2),(w,-.2),(w*.92,L*.4),(w*.25+.16,L*(.86 if i in br else .78)),(.42 if i not in br else .1,L),(-.12,L*(.8 if i not in br else .7)),(-w*.7,L*.38)]
        o.append(slab(out,.13,S if i%2 else mix(S,T,.35),ridge=.07,hole=(0,L*.3)).paint(lambda v,c0,L=L:mix(c0,(light(T,.2) if lv<5 else G),max(0,min(1,(v[1]/L-.45)*1.4)))).rot(0,90,0).rot(6+92*t,0,0).move(0,y0,z0))
    o.append(loft([(0,Y+1.12,-1.2),(0,Y+1.58,-.62),(0,Y+1.72,.1),(0,Y+1.34,.95),(0,Y+.4,1.42)],[(.14,.12)]*3,T,sides=6,per=3))
    # the mark on the brow: a moon, lying on its back
    o+=[p.move(0,Y+1.02,-1.62) for p in crescent(.36 if lv<4 else .5,T if lv<5 else G,whole=lv>=4,d=.12,mat='solid' if lv<5 else 'glow')]
    e=[slab([(-.33,-.015),(-.2,.075),(.24,.05),(.33,-.03),(.12,-.075),(-.2,-.06)],.05,E,'glow',ridge=.02).rot(0,-24*s,s*(10+lv)).move(s*.5,Y+.14,-1.22+.02) for s in(1,-1)]
    return o,e
def crescent(R,col,whole=True,d=.14,mat='solid',a0=36,a1=324,inner=.74): # opens upward
    A=[math.radians(a) for a in np.linspace(a0,a1 if whole else a1-92,26)];out=[(math.sin(a)*R,math.cos(a)*R) for a in A];c=(0,R*(1.16-inner));r=R*inner;B=[]
    for x,y in out[::-1]:
        v=np.array([x-c[0],y-c[1]]);v/=np.linalg.norm(v);B.append((c[0]+v[0]*r,c[1]+v[1]*r))
    B[0]=out[-1] if whole else (B[0][0]*.98+.03,B[0][1]+.06*R);B[-1]=out[0];n=len(out);V=[];F=[]
    for z in(-d/2,d/2): V+=[(x,y,z) for x,y in out]+[(x,y,z) for x,y in B[::-1]]
    m=2*n
    for i in range(n-1): F+=[(i,i+1,n+i+1,n+i),(m+i,m+n+i,m+n+i+1,m+i+1),(i,m+i,m+i+1,i+1),(n+i,n+i+1,m+n+i+1,m+n+i)]
    F+=[(0,n,m+n,m),(n-1,m+n-1,m+2*n-1,2*n-1)];return [Piece(V,F,col,mat,30).fix()]
# mail: small rings that overlap, drawn as scales ----------------------------------------------------------------------
def mail(fn,rows,cols,w,L,col): return scales(fn,rows,cols,w,L,col,light(col,.35),tiltout=4)
def around(rx,rz,y0,y1,a0=0,a1=360,flare=0):
    def fn(u,v): a=math.radians(a0+(a1-a0)*u);k=1+flare*v;return (math.sin(a)*rx*k,y0+(y1-y0)*v,-math.cos(a)*rz*k),-math.degrees(a)
    return fn
def filigree(at,s,col,size=1.0,yaw=0): # a silver wave engraved on a plate
    o=[curl((0,0,0),.36*size,.055*size,col,1.25,-.6,s,flat=.7),curl((s*.5*size,-.3*size,0),.24*size,.045*size,col,1.2,.4,s,flat=.7),loft([(-s*.3*size,-.34*size,0),(0,-.44*size,-.01),(s*.44*size,-.62*size,0),(s*.86*size,-.44*size,.02)],[.05*size,.05*size,.02],col,sides=4,per=3)]
    return [p.rot(0,yaw,0).move(*at) for p in o]
def drip(x,y,z,L,col=INKY,w=.13): return loft([(x,y,z),(x+.02,y-L*.4,z+.02),(x-.02,y-L*.8,z),(x,y-L,z)],[w,w*.5,w*.8,.01],col,sides=6,per=2)
def crack(pts,w,G): # light inside a wound
    return loft(pts,[(.01,.01),(w,w*.5),(w*.8,w*.4),(.01,.01)],G,sides=4,per=2,mat='glow')
# the cloak: strips that overlap, each cut in rows; a strip is a chain in the game ----------------------------------------
def cloak(f,c,lv,cols=7,rows=4,y0=10.0,y1=-1.2,open=62,flare=1.0,wind=.7,cut=.5,seed=3,pre=0,tint=None):
    g=random.Random(seed);B,H=(tint or (c['B'],c['H']));S=light(c['T'],.15);N=cols*7
    def fn(u,v):
        a=math.radians(open+(360-2*open)*u);s,k=math.sin(a),math.cos(a);w=lerpk([(0,2.2),(.08,3.0),(.3,3.1),(1,3.35*flare)],v);d=lerpk([(0,1.62),(.08,2.12),(.3,2.2),(1,2.75*flare)],v)
        r=1+(.05+.05*v)*math.sin(u*cols*2*2*pi+.6);return np.array((s*w*r,y0+(y1-y0)*v-.3*abs(s)*(1-v)*(v>.02),-k*d*r+wind*v*v))
    for i in range(cols):
        ln=1-cut*.55*g.random()*(1 if i%2 else .55);par='Body';J=[]
        for r in range(rows):
            nm=f'Drape{pre+i}r{r}';f.joint(nm,tuple(fn((i+.5)/cols,r/rows*ln)),par);par=nm;last=r==rows-1;rag=[g.random() for _ in range(9)]
            def q(u,v,i=i,r=r,ln=ln,last=last,rag=rag):
                uu=(i-.16+1.32*u)/cols;uu=max(0,min(1,uu));k=1.0
                if last: j=min(8,int(round(u*8)));k=1-(cut*(.25+.7*rag[j]) if j%2 else cut*.12*rag[j]) if v>.35 else 1-(1-(1-(cut*(.25+.7*rag[j]) if j%2 else 0)))*(v/.35)*.5
                vv=(r+(1.14 if not last else 1.0)*v*k)/rows*ln;p=fn(uu,vv);e=abs(u-.5)*2;return tuple(p*np.array([1-.012*(i%2)-.02*(1-v)*(r>0),1,1-.012*(i%2)-.02*(1-v)*(r>0)]))
            p=sheet(q,8,2 if not last else 5,.075,B,sharp=52,rim=1.0 if not last else 1.2)
            def paint(v,c0,i=i):
                t=max(0,min(1,(y0-v[1])/(y0-y1)));k=mix(c0,H,max(0,(t-.3)/.7)**1.25);ang=math.atan2(v[0],v[2]);k=mix(k,dark(k,.5),.55*max(0,-math.sin((ang)*cols*2.2)));return mix(k,S,.0)
            p.paint(paint);p.own=p.C.copy();f.add(nm,p)
            if r==0: f.add(nm,loft([np.array(q(j/8,.02))*[1.02,1,1.02] for j in range(9)],[.08]*3,S,sides=4,per=1))
            if last and lv>=2: # what the sea left at the hem
                for _ in range(1+(lv>3)): u=g.random();e=q(u,.9);f.add(nm,drip(e[0],e[1]+.1,e[2],.5+.5*g.random(),TIDE,.07))
        if lv>=3: # a line of moonlight sewn along every other strip
            for r in range(rows): f.add(f'Drape{pre+i}r{r}',*( [loft([fn((i+.5)/cols,(r+k/3)/rows*ln)*[1.018,1,1.018] for k in range(4)],[.035]*3,S,sides=4,per=1)] if i%2==0 else [] ))
def tabard(f,c,lv,pre,front=True,w=1.7,L=5.2,rows=3,y=5.0):
    s=-1 if front else 1;g=random.Random(7+pre);par='Body';S=light(c['T'],.15)
    def fn(u,v): x=(u-.5)*w*(1+.22*v);return np.array((x,y-L*v,s*(1.72+.55*v+.1*math.cos((u-.5)*3*pi))))
    for r in range(rows):
        nm=f'Drape{pre}r{r}';f.joint(nm,tuple(fn(.5,r/rows)),par);par=nm;last=r==rows-1;rag=[g.random() for _ in range(9)]
        def q(u,v):
            k=1.12 if not last else 1-(.45*rag[int(round(u*8))] if int(round(u*8))%2 else .05)*max(0,(v-.3)/.7)-.0;return tuple(fn(u,(r+v*k)/rows))
        p=sheet(q,8,4,.07,c['B'],sharp=52);p.paint(lambda v,c0:mix(mix(c0,c['H'],max(0,(y-v[1])/L-.25)**1.2),dark(c0,.5),.35*max(0,math.cos(v[0]*7))));f.add(nm,p)
        for e in(0,1): f.add(nm,loft([np.array(fn(.06+.88*e,(r+k/3)/rows))+[0,0,s*.045] for k in range(4)],[.045]*3,S,sides=4,per=1))
        if r==1 and front: f.add(nm,*[p.move(0,y-L*(1.5/rows),s*(1.72+.32)-.14) for p in crescent(.44,S,True,.06)])
# greatsword ---------------------------------------------------------------------------------------------------------------
def sword(h,c,lv,L=None):
    x,y,z=h;L=L or (11.6,12.0,12.6,13.2,14.4)[lv-1];S=mix(c['S'],rgb(190,200,220),.55) if lv<5 else rgb(58,60,98);T,G=c['T'],c['G'];g=random.Random(31+lv);W=(.74,.78,.86,.92,1.06)[lv-1]
    prof=[(1.75,.62),(2.2,.8),(2.9,1.0),(3.7,.86),(4.6,.8),(L*.55,.82),(L*.78,.86),(L*.9,.8)];nick={g.randrange(6,24):.1+.12*g.random() for _ in range((6,5,3,0,0)[lv-1])};nick2={g.randrange(6,24):.1+.12*g.random() for _ in range((5,4,3,0,0)[lv-1])}
    pts=[];n=26
    for i in range(n+1):
        t=1.75+(L*.9-1.75)*i/n;pts.append((lerpk(prof,t)*W,t))
    lo=[(-w+nick.get(i,0),t) for i,(w,t) in enumerate(pts)];hi=[(w-nick2.get(i,0),t) for i,(w,t) in enumerate(pts)];tip=[(0,L+1.5)]
    out=lo+[(-.52*W,L*.97)]+tip+[(.52*W,L*.97)]+hi[::-1];o=[]
    V=[];F=[];m=len(out)
    # a blade with a raised spine, a hollow along it and bevelled edges
    core=[(a*.62,b) for a,b in out]
    for z0,ps in((0,out),(-.17,core),(.17,core)): V+=[(a,b,z0) for a,b in ps]
    for i in range(m-1): F+=[(i,i+1,m+i+1,m+i),(i+1,i,2*m+i,2*m+i+1)]
    k=len(lo)+1 # index of the tip
    for q,r in((m,1),(2*m,-1)):
        for i in range(k): a,b,cc,d=q+i,q+i+1,q+m-2-i,q+m-1-i;F.append(((a,b,cc,d) if r>0 else (d,cc,b,a)) if b!=cc else ((a,b,d) if r>0 else (d,b,a)))
    F+=[(0,m,m-1),(0,m-1,2*m),(m,0,2*m),(m-1,2*m-1,3*m-1)] if False else []
    b=Piece(V,F,S,'solid',16).fix();b.paint(lambda v,c0:mix(mix(c0,dark(c0,.25),max(0,1-(v[1]-1.7)/2.4)),light(c0,.55),.6*(abs(v[2])<.03)));o.append(b)
    o.append(slab([(-.13*W,2.6),(.13*W,2.6),(.1*W,L*.78),(0,L*.86),(-.1*W,L*.78)],.4,dark(S,.62),ridge=0))
    marks=(5,7,9,11,13)[lv-1]
    for i in range(marks): # words cut into the hollow, lit from inside
        t=3.4+(L*.74-3.4)*i/(marks-1);s=.16+.05*(i%3);q=[[(-.07,-s),(.07,-s*.4),(-.03,s*.2),(.06,s),(-.08,s*.3),(.02,-s*.3)],[(0,-s),(.08,0),(0,s),(-.08,0)],[(-.08,-s*.6),(.08,-s),(.03,0),(.08,s*.8),(-.05,s),(-.02,0)]][i%3];o.append(slab(q,.44,G if lv>1 else c['E'],'glow').move(0,t,0))
    if lv>=2: # the sea along the edge: black, with a rim of light
        for s in((1,) if lv<4 else (1,-1)):
            e=[(s*(lerpk(prof,t)*W+.02+.07*(j%2)+.05*lv*.4*g.random()),t) for j,t in enumerate(np.linspace(3.0,L*.9,22))]+[(s*.5*W,L*.98),(0,L+1.62)];i_=[(s*(abs(a)-.3),b) for a,b in e[:-1]][::-1]
            o.append(slab((e+i_) if s>0 else (e+i_)[::-1],.12,G,'glow'));e2=[(a*1.0-s*.05,b) for a,b in e];o.append(slab((e2+i_) if s>0 else (e2+i_)[::-1],.24,TIDE))
        for i in range(2+lv): t=g.uniform(3.5,L*.85);s=g.choice((1,-1));o.append(horn([(s*lerpk(prof,t)*W*.9,t,0),(s*(lerpk(prof,t)*W+.3+.08*lv),t-.35,.03),(s*(lerpk(prof,t)*W+.36+.1*lv),t-1.0-.12*lv,0)],[.16,.1,.01],TIDE,G,sides=5))
    if lv>=4: # crystal of the deep grows out of the base
        for i,(a,t,q,k) in enumerate(((.7,2.7,1.9,-34),(-.7,2.9,1.7,34),(.75,3.9,1.3,-26),(-.75,4.2,1.15,28))): o.append(lathe([(0,q),(.2,q*.55),(.24,.1),(0,-.3)],mix(G,WHITE_,.25),5,mat='glow').rot(0,0,k).move(a,t,0))
    # guard: a moon that holds the blade; and horns that run up along it
    gd=[p.rot(0,0,0).move(0,1.35,0) for p in crescent((1.35,1.4,1.5,1.7,1.95)[lv-1],T,True,.34)];o+=gd+[p.scale(.82,.82,1.5,at=(0,1.35,0)) for p in [q.copy() for q in gd]]
    o+=[lathe([(0,.3),(.34,.24),(.46,0),(.34,-.24),(0,-.3)],G if lv>1 else c['E'],10,mat='glow').rot(90,0,0).move(0,1.45,0),ring(.5,.12,.3,T,n=18,mat='solid').move(0,1.45,0)]
    o=[p.rot(0,90,0).move(x,y,z) for p in o]
    o+=vk.grip(h,rgb(30,50,104),T,lo=-2.3,hi=1.0)+[lathe([(.31,.09),(.37,0),(.31,-.09)],T,8).move(x,y+k,z) for k in(-1.5,-.6,.35)]+[p.rot(0,90,0).move(x,y-2.95,z) for p in [ring(.42,.13,.2,T,n=16,mat='solid')]+[lathe([(0,.22),(.2,.1),(.2,-.1),(0,-.22)],G,6,mat='glow')]]
    return o
def ribbon(f,h,c): # a strip of the cloak tied round the grip
    x,y,z=h;par='Hand'
    for r in range(3):
        nm=f'Drape40r{r}';a=(x,y-2.4-1.2*r,z+.12);f.joint(nm,a,par);par=nm
        f.add(nm,sheet(lambda u,v,r=r:(x+(u-.5)*.5*(1-.3*(r==2)*v),y-2.4-1.2*(r+v*(1.12 if r<2 else 1-.4*abs(u-.5)))+0,z+.12+.09*math.sin(v*3+r*2)),3,3,.05,mix(c['B'],c['H'],r*.4)))
# armour -------------------------------------------------------------------------------------------------------------------
def legs(f,c,lv):
    S,T,G=c['S'],c['T'],c['G']
    for s,i in((1,'R'),(-1,'L')):
        mir=(lambda ps:[p.mirror() for p in ps]) if s<0 else (lambda ps:ps)
        th=[loft([(.86,5.0,.02),(.98,3.8,-.12),(1.02,2.6,-.2),(1.02,1.5,-.16)],[.84,.78,.62,.5],MAIL if i=='L' or lv<3 else INKY,sides=10,per=3),sheet(lambda u,v:(.98+math.sin((u-.5)*4.0)*(.92-.16*v),4.55-2.2*v,-.12-.08*v-math.cos((u-.5)*4.0)*(.92-.18*v)),8,3,.12,S),
            loft([(.98+math.sin((u-.5)*4.0)*.79,2.32,-.2-math.cos((u-.5)*4.0)*.79) for u in np.linspace(0,1,9)],[.08]*3,T,sides=4,per=1)]
        th+=mail(around(.98,.98,4.6,3.4,110,250),3,6,.2,.42,MAIL) and [p.move(.98,0,-.1) for p in mail(around(.9,.9,4.4,3.2,115,245),3,6,.2,.44,MAIL)]
        sh=[loft([(1.02,1.7,-.16),(1.04,.6,.0),(1.02,-.6,.16),(1.0,-1.35,.12)],[.5,.56,.42,.36],INKY,sides=9,per=3),
            sheet(lambda u,v:(1.03+math.sin((u-.5)*4.8)*(.72-.2*v+.06*math.sin(v*pi)),1.35-2.6*v-.18*gauss(u,.5,.12)*v,-.02+.16*v-math.cos((u-.5)*4.8)*(.72-.18*v)-.2*gauss(u,.5,.1)),10,5,.11,S,sharp=28),
            Clay().ball((0,0,0),(.62,.6,.55)).mesh(90,24,S).move(1.02,1.65,-.38),horn([(1.02,1.75,-.75),(1.04,2.2,-1.12),(1.04,2.95,-1.2)],[.36,.26,.012],S if lv<5 else INKY,T if lv<5 else G,sides=6),
            lathe([(.62,.1),(.74,0),(.62,-.1)],T,12).move(1.02,1.2,-.05),lathe([(.5,.1),(.6,0),(.5,-.1)],T,12).move(1.0,-1.0,.12)]
        sh+=[sheet(lambda u,v,k=k:(1.0+math.sin((u-.5)*3.1)*(.5-.03*k),-1.2-.12*k-.38*v*(1-.3*abs(u-.5)*2),.1-.36*k-math.cos((u-.5)*3.1)*(.4+.05*k)-.12*v),6,2,.1,S if k%2 else dark(S,.18)) for k in range(4)]
        sh+=[loft([(1.0,-1.35,.42),(1.0,-1.6,-.1),(1.0,-1.66,-.85),(1.0,-1.72,-1.55)],[(.42,.3),(.46,.28),(.4,.2),(.04,.05)],S,sides=8,per=3),horn([(1.0,-1.3,.4),(1.0,-1.2,.85),(1.0,-.95,1.3)],[.16,.1,.01],T,sides=5)]
        sh+=[loft([(1.02+.55*math.sin(a),.35-.02*a,.02-.6*math.cos(a)) for a in np.linspace(0,6.28,9)],[(.06,.09)]*3,LEATHER,sides=4,per=2)]
        if lv>=3: sh+=[crack([(1.35,.9,-.55),(1.2,.3,-.72),(1.42,-.3,-.45),(1.25,-.8,-.4)],.06,G)]
        if lv>=4: th+=filigree((1.02,3.5,-1.12),1,T,.62);sh+=filigree((1.02,.55,-.98),-1,T,.5)
        f.add('LegB'+i,*mir(th));f.add('ShinB'+i,*mir(sh),color=G)
def body(f,c,lv):
    S,T,G=c['S'],c['T'],c['G'];f.add('Body',torso(MAIL,INKY).paint(lambda v,c0:mix(c0,dark(MAIL,.5),.6*(math.sin(v[0]*16)*math.sin(v[1]*16)>.1))))
    f.add('Body',*cuirass(S,T,keel=.62,point=1.0),*lames(dark(S,.12),T,rows=3))
    f.add('Body',*filigree((.95,8.75,-2.02),1,T,1.0,-26),*filigree((-.95,8.75,-2.02),-1,T,1.0,26),*filigree((.78,7.55,-1.98),1,T,.72,-22),*filigree((-.78,7.55,-1.98),-1,T,.72,22))
    f.add('Body',*[p.move(0,8.3,-2.42) for p in crescent(.5 if lv<4 else .7,T,lv>=3,.12)],gem((0,8.4,-2.42),.2 if lv<4 else .3,G if lv>1 else c['E']),color=G)
    # mail under the plates, belts, pouches
    f.add('Body',*mail(around(1.72,1.4,4.95,3.1,0,360,.24),4,17,.29,.6,MAIL))
    f.add('Body',*skirt(S,T,n=8,y=4.9,length=2.0+.18*lv,rows=2,pointy=.45,flare=.6,rx=1.78,rz=1.42,skip=(0,4)))
    f.add('Body',loft([(math.sin(a)*1.8,5.0+.12*math.sin(a),-math.cos(a)*1.5) for a in np.linspace(0,2*pi,19)],[(.1,.2)]*3,LEATHER,sides=4,per=1),loft([(math.sin(a)*1.86,4.75-.35*math.cos(a+1),-math.cos(a)*1.55) for a in np.linspace(0,2*pi,19)],[(.08,.13)]*3,STRAP,sides=4,per=1))
    f.add('Body',ring(.3,.09,.12,T,n=14,mat='solid').move(0,5.02,-1.62),block(.55,.7,.4,LEATHER,.85).move(-1.5,4.5,-1.0),block(.6,.22,.46,STRAP).move(-1.5,4.75,-1.02),*[horn([(1.55,4.9,-.95),(1.75,4.2,-1.1),(1.95,3.2,-1.2)],[.13,.13,.05],LEATHER,sides=6)])
    # a strap across the chest with a buckle: the scabbard is long gone
    f.add('Body',loft([body_at(a,y,.27) for a,y in((-1.35,9.4),(-.9,8.9),(-.45,8.0),(0.1,7.2),(.6,6.5),(1.1,6.0))],[(.07,.16)]*3,LEATHER,sides=4,per=3))
    tabard(f,c,lv,30,True);tabard(f,c,lv,31,False,w=1.9,L=4.6)
def mantle(f,c,lv): # blue cloth round the neck and over the shoulders, sewn with silver
    B,H=c['B'],c['H'];S=light(c['T'],.2)
    def cowl(u,v,k=1.0):
        a=pi+(u-.5)*2*pi*.985;r=lerpk([(0,1.05),(.25,1.7),(.6,2.75),(1,3.35)],v)*k;d=lerpk([(0,1.0),(.25,1.42),(.6,1.75),(1,2.1)],v)*k
        return (math.sin(a)*r*(1+.03*math.sin(a*13)*v),10.62-.3*v-1.15*v*v+.1*math.sin(a*9+1)*v-.35*max(0,math.cos(a))*v,-math.cos(a)*d*(1+.05*math.sin(a*11)*v))
    p=ragged(lambda u,v:cowl(u,v),44,7,B,5,.22,.12);p.paint(lambda v,c0:mix(mix(c0,H,max(0,min(.6,(9.6-v[1])*.6))),dark(c0,.5),.4*max(0,math.sin(math.atan2(v[0],-v[2])*13))));f.add('Body',p)
    f.add('Body',loft([np.array(cowl(i/44,.72))*[1.02,1,1.03]+[0,.05,0] for i in range(45)],[.045]*3,S,sides=4,per=1))
    z=[np.array(cowl(i/66,.72+(.13 if i%2 else .02)))*[1.025,1,1.035]+[0,.05,0] for i in range(67)];f.add('Body',loft(z,[.03]*3,S,sides=4,per=1))
    # folds wound twice round the throat
    for k,(y,r,t) in enumerate(((10.45,1.42,6),(10.95,1.22,-7))): f.add('Body' if k==0 else 'Head',tube(lambda a,q:(math.sin(a)*(r+.34*math.cos(q*2*pi)*(1+.12*math.sin(a*5+k))),y+.36*math.sin(q*2*pi)+.06*math.sin(a*3+k),-math.cos(a)*(r*.92+.32*math.cos(q*2*pi))+.05),22,7,mix(B,H,.18*k),sharp=60).rot(t*.6,0,t*.3,at=(0,y,0)))
    f.add('Body',lathe([(0,.16),(.32,.12),(.4,0),(.3,-.1)],c['T'],10).rot(-90,0,0).move(-1.25,9.95,-1.62),*[p.move(-1.25,9.95,-1.78) for p in crescent(.24,light(S,.3),True,.06)])
def arms(f,c,lv):
    S,T,G=c['S'],c['T'],c['G']
    f.add('ArmR',*upper_arm(S,INKY),*[p.move(2.8,0,0) for p in mail(around(.74,.74,8.3,7.0,20,340),4,7,.2,.4,MAIL)]);f.add('ForeR',*gauntlet(S,T,INKY),*fist(INKY,S),color=G)
    f.add('ForeR',*[lathe([(.9-.06*k,.09),(1.0-.06*k,0),(.88-.06*k,-.12)],S if k%2 else T,12).move(2.8,6.2-.42*k,0) for k in range(4)],loft([(2.8+.7*math.sin(a),4.75,-.7*math.cos(a)) for a in np.linspace(0,6.28,9)],[(.05,.09)]*3,LEATHER,sides=4,per=2))
    f.add('Body',*pauldron(S,T,rows=4,size=1.24 if lv<4 else 1.4),*filigree((3.62,10.25,-.95),1,T,.6,-62))
    if lv>=4: f.pair('Body','Body',*[horn([(3.2+.3*i,10.6-.4*i,.2),(4.3+.35*i,11.7-.5*i,.5),(4.7+.5*i,13.3-1.2*i,.7)],[.42-.06*i,.3,.012],S if lv<5 else INKY,T if lv<5 else G,sides=6) for i in range(2 if lv<5 else 3)])
    # the left one: broken in the first fight, and what holds it together now is not his
    L=lambda ps:[p.mirror() for p in ps]
    if lv==1:
        f.add('ArmL',*L(vk.arm(MAIL)),*L([p.move(2.8,0,0) for p in mail(around(.7,.7,9.1,7.0,0,340),5,7,.2,.4,MAIL)]));f.add('ForeL',*L(vk.forearm(BONEW,INKY,None)),*L(hand(INKY,curl=.55)))
        f.add('ForeL',*L([lathe([(.5-.035*k,.12),(.58-.035*k,0),(.5-.035*k,-.12)],BONEW if k%3 else dark(BONEW,.25),9).rot(4*(k%2)-2,0,9*(k%2)-5).move(2.82,6.4-.27*k,0) for k in range(8)]))
        f.add('Body',*L([p for i,p in enumerate(pauldron(dark(S,.12),T,rows=2,size=1.12)) if i!=2]));f.add('ForeL',*L([drip(2.7,3.0,.1,.8),drip(2.95,3.3,-.2,.5)]))
    else:
        f.add('Body',*L(pauldron(S if lv>=4 else dark(S,.2),T,rows=4 if lv>=4 else 3,size=1.2 if lv<4 else 1.4)))
        f.add('ArmL',*L([*vk.arm(TIDE),*[crack([(3.35,8.8-.4*k,-.4),(3.3-.1*k,8.3-.4*k,-.62),(3.4,7.8-.3*k,-.45),(3.1,7.4-.2*k,-.5)],.07+.01*lv,G) for k in range(2)]]),color=G)
        k=.92+.09*lv;f.add('ForeL',*L([loft([(2.8,6.75,0),(2.9,6.0,.02),(2.86,5.0,0),(2.8,4.2,0)],[.5*k,.64*k,.5*k,.36*k],TIDE,sides=9,per=3),*[horn([(3.2,6.4-.7*i,.25),(3.7+.1*lv,6.7-.7*i,.7),(3.9+.16*lv,7.5-.7*i,1.0)],[.26,.18,.01],TIDE,G,sides=5) for i in range(1+min(3,lv//2+1))],
            *[p.scale(k*1.05,1.1,k*1.05,at=(2.8,3.9,0)) for p in hand(TIDE,claw=G,curl=.4,long=1.05+.08*lv,spread=1.15)],crack([(3.2,6.2,-.5),(3.05,5.6,-.68),(3.25,5.0,-.5),(3.0,4.4,-.42)],.1,G),crack([(2.4,6.0,-.45),(2.5,5.3,-.55),(2.35,4.8,-.4),(2.6,4.4,-.35)],.07,G)]),color=G)
        f.add('ForeL',*L([drip(2.6+.2*i,3.2-.2*i,.1*i,.6+.2*i,TIDE,.1) for i in range(3)]))
        if lv>=4: f.add('ForeL',*L([sheet(lambda u,v:(2.86+math.sin((u-.5)*3.6+1.2)*(.86-.1*v),6.7-1.9*v,-math.cos((u-.5)*3.6+1.2)*(.86-.1*v)),7,3,.1,S)]))
def knight(lv):
    c=LV[lv];f=base(f'caldrith{lv}');S,T,G,E=c['S'],c['T'],c['G'],c['E'];g=random.Random(lv)
    body(f,c,lv);legs(f,c,lv);arms(f,c,lv);mantle(f,c,lv);o,e=helm(c,lv);f.add('Head',*o);f.add('Head',*e,color=E,name='Eyes')
    f.add('Hand',*sword((2.8,3.6,0),c,lv),color=G);ribbon(f,(2.8,3.6,0),c)
    cloak(f,c,lv,cols=(6,6,7,8,9)[lv-1],rows=4,y1=(.2,-.4,-1.0,-2.0,-3.4)[lv-1],flare=(1,1.04,1.12,1.25,1.45)[lv-1],wind=(.5,.7,.9,1.3,2.0)[lv-1],cut=(.62,.58,.5,.36,.5)[lv-1],seed=3+lv)
    if lv>=2: # out of the seams of the armour, the dark
        for _ in range(3+2*lv): a=g.uniform(-1.4,1.4);y=g.uniform(5.4,7.2);p=body_at(a,y,.2);f.add('Body',drip(*p,g.uniform(.5,1.3),TIDE,.11))
        f.add('Body',crack([(.35,8.0,-2.3),(.7,7.6,-2.25),(.55,7.1,-2.15),(.95,6.8,-1.95)],.08,G),crack([(-.5,8.9,-2.15),(-.9,8.3,-2.15),(-.7,7.9,-2.2),(-1.2,7.4,-1.95)],.07,G),color=G)
    if lv==2: f.add('Head',horn([(-1.1,Y+.7,.1),(-1.9,Y+1.5,.35),(-2.2,Y+2.7,.2),(-1.8,Y+3.8,-.1)],[.4,.3,.18,.01],TIDE,G,sides=7),horn([(-1.2,Y+.1,.3),(-2.0,Y+.3,.8),(-2.5,Y+1.1,1.0)],[.28,.2,.01],TIDE,G,sides=6))
    if lv==3: # half a halo: a wave of black water that stands behind him
        q=(0,Y+.4,2.4);f.J['Halo']=(q,'Body');f.add('Halo',*slot([p.rot(0,0,-28) for p in crescent(3.7,TIDE,True,.26,a0=60,a1=286,inner=.84)],q),*slot([p.rot(0,0,-28) for p in crescent(3.3,G,True,.1,'glow',a0=66,a1=280,inner=.95)]+[curl((math.sin(a)*3.75,math.cos(a)*3.75,0),.62,.16,G,1.1,-a+.4,1,'glow') for a in(2.0,2.7,3.4,4.1)],q),color=G)
    if lv>=3: # spines of black coral up the back
        for i in range(3+lv): s=1 if i%2 else -1;y=9.6-.62*(i//2)*1.2;q=1.0+.16*lv;f.add('Body',horn([(s*(.5+.22*(i%3)),y,1.5),(s*(1.0+.4*(i%3)),y+1.0*q,2.5*q**.5),(s*(1.2+.6*(i%3)),y+2.3*q,3.0*q**.5)],[.32,.22,.01],TIDE,G,sides=5))
    if lv==4: f.add('Halo',*slot(crescent(3.7,S,True,.2,inner=.86)+crescent(3.42,E,True,.09,'glow',inner=.95)+[ring(4.05,.06,.07,T,40,320,n=40,mat='solid')]+[ray(a,3.75,(1.5 if a%40==20 else .8),.15,T,'solid') for a in range(60,301,20)],(0,Y+.6,2.2)),color=E)
    if lv==5: # the moon that went down with him, in pieces, and still in the sky
        q=(0,Y+1.0,2.9);f.J['Halo']=(q,'Body');pale=rgb(206,218,250)
        m=crescent(5.0,pale,False,.34,a0=32,a1=430,inner=.86)
        for p in m: p.paint(lambda v,c0:mix(mix(c0,rgb(96,88,190),max(0,min(1,.5-.09*v[1]))),rgb(120,126,190),.55*(math.sin(v[0]*3.1+1)*math.sin(v[1]*2.7)>.5)))
        f.add('Halo',*slot(m,q));f.add('Halo',*slot(crescent(4.42,E,False,.1,'glow',a0=36,a1=424,inner=.965)+[ring(5.75,.05,.06,G,40,300,n=50,taper=True)]+[ray(a,5.1,(2.2 if a%60==0 else 1.0),.2 if a%60==0 else .13,G) for a in range(60,321,20)],q),color=G)
        g5=random.Random(5)
        for k in range(7): a=math.radians(332+9*k+g5.uniform(-3,3));z=5.0+.35*k*(-1)**k*.6;f.add('Halo',rock(.62-.055*k,pale,k+2,30,(1,1.3,.6),.3).move(q[0]+math.sin(a)*z,q[1]+math.cos(a)*z+.1*k,q[2]))
        for i,(x,y,z,s) in enumerate(((-5.8,3.4,.6,.75),(6.1,4.2,1.4,.9),(-6.8,7.0,2.2,.55),(6.6,8.8,2.2,.5),(4.6,.6,1.0,.45),(-4.4,.2,1.4,.6))): f.joint(f'Orb{i+1}',(x,y,z),'Body');f.add(f'Orb{i+1}',rock(s,mix(T,rgb(120,130,190),.5),i+3,36,(1,1.2,.8),.3).move(x,y,z),lathe([(0,s*.9),(s*.2,s*.2),(0,-s*.7)],G,5,mat='glow').rot(0,0,30*i).move(x+.2*s,y,z-.5*s),color=G)
        for s in(-1,1): f.pair('Body','Body',*[horn([(1.2+.5*i,9.4-.6*i,1.6),(3.0+.9*i,10.8-.4*i,2.9),(4.6+.9*i,12.6-1.5*i,2.6),(5.0+1.2*i,14.6-2.6*i,1.4)],[.42,.34,.2,.01],TIDE,G,sides=6) for i in range(2)]) if s>0 else None
    return tall(f)
def tall(f,k=1.2,w=1.13): # long legs under a narrow waist: he was made for a taller world
    up=(4.9-FEET)*(k-1)
    for q in f.P:
        p=q['p'];leg=q['j'].startswith(('LegB','ShinB'))
        if leg:
            sx=.92 if p.V[:,0].mean()>0 else -.92;p.V=(p.V-[sx,4.9,0])*[w,k,w]+[sx,4.9,0]
        elif q['j']=='Body': p.V=p.V*[.93,1,.95]
        p.V=p.V+[0,up,0]
        if q['j']=='Head': p.V=(p.V-[0,Y+up,0])*.93+[0,Y+up-.12,0]
    for j,(p,u) in list(f.J.items()):
        p=np.array(p,float)
        if j.startswith('ShinB'): p=(p-[0,4.9,0])*[1,k,1]+[0,4.9,0]
        if j!='Root': p=p+[0,up,0]
        f.J[j]=(tuple(p),u)
    return f
def even(f): # after bake(): what a neighbour hides is not darker, or every seam would show
    for q in f.P:
        if q['j'].startswith('Drape') and hasattr(q['p'],'own'): q['p'].C=np.clip(q['p'].own*(.45+.55*np.clip(q['p'].C/np.maximum(q['p'].own,1e-3),0,1).mean(1)[:,None]**0.35),0,1)
    return f
ALL={f'caldrith{i}':(lambda i=i:knight(i)) for i in range(1,6)}
def blade(lv): # the same sword for the hand of whoever carries him, and for the sky
    def make():
        f=Figure(f'tide{lv}',16);f.folder='Ult';f.joint('Body',(0,0,0));f.add('Body',*sword((0,4,0),LV[lv],lv),color=LV[lv]['G']);return fit(f)
    return make
def cape(k): # mantle and cloak alone, to be worn by a player
    def make():
        lv=(2,4)[k-1];c=LV[lv];f=Figure(f'tidecape{k}',14);f.folder='Ult';f.joint('Body',(0,5.4,0));mantle(f,c,lv);cloak(f,c,lv,cols=6,rows=4,y1=(.0,-1.2)[k-1],flare=(1.02,1.16)[k-1],wind=.8,cut=(.6,.36)[k-1],seed=4+k)
        f.P=[q for q in f.P if q['j']!='Head']+[{**q,'j':'Body'} for q in f.P if q['j']=='Head'];return f
    return make
STONE=rgb(118,124,146);MOSS=rgb(70,92,104)
def ruinpillar():
    f=prop('ruinpillar',10);p=lathe([(1.7,-.2),(1.75,.5),(1.35,.7),(1.2,1.0),(1.12,3),(1.06,5.5),(1.0,7.6),(0,7.9)],STONE,16,wave=lambda a,y:1-.07*abs(math.sin(a*8))*(1<y<7.7));p.V[:,1]+=np.where(p.V[:,1]>7.4,.9*np.sin(p.V[:,0]*2.2)+.6*p.V[:,2],0)
    f.add('Body',p.paint(lambda v,c:mix(mix(c,MOSS,.7*(v[1]<2+math.sin(v[0]*4))),dark(c,.4),.5*(math.sin(v[1]*5+v[0]*3)>.93))),rock(.8,STONE,4,40).move(2.0,.4,-.9),rock(.55,STONE,7,40).move(-1.7,.3,1.4),rock(.4,STONE,9,30).move(1.2,.2,-2.1));return fit(f)
def ruinarch():
    f=prop('ruinarch',14);o=[]
    for s in(-1,1): o+=[block(1.7,9 if s<0 else 6.2,1.7,STONE,.94).move(s*4,(9 if s<0 else 6.2)/2,0),block(2.2,.7,2.2,light(STONE,.12)).move(s*4,.3,0),block(2.1,.5,2.1,light(STONE,.12)).move(s*4,(9 if s<0 else 6.2),0)]
    for i in range(6): a=math.radians(172-20*i);o.append(block(1.75,1.5,1.5,mix(STONE,MOSS,.25*(i%2))).rot(0,0,math.degrees(a)-90).move(math.cos(a)*4.1,9.2+math.sin(a)*4.1,0))
    o+=[rock(1.0,STONE,3,50).move(3.2,.6,-1.9),rock(.7,STONE,5,40).move(1.4,.4,1.0),rock(1.2,STONE,8,50,(1.4,.7,1)).move(-1.5,.5,-1.2)];f.add('Body',*o);return fit(f)
def brokenmoon(): # hangs over the last leap: a whole moon with a bite out of it, and what fell off
    f=prop('brokenmoon',20);p=Clay().ball((0,0,0),(10,10,10)).cut((7.2,6.6,-5.5),5.2,k=.8).cut((9.5,2.0,-2),3.2,k=.6).mesh(1500,54,WHITE_,smooth=2);g=random.Random(3);C=[(V3(g.gauss(0,1),g.gauss(0,1),g.gauss(-.6,1)),g.uniform(.9,2.6)) for _ in range(26)];C=[(c/np.linalg.norm(c)*10,q) for c,q in C]
    p.paint(lambda v,c:mix(mix(c,rgb(150,160,214),.35),rgb(86,92,160),.75*max([max(0,1-np.linalg.norm(v-k)/q) for k,q in C]+[0,.6*(np.linalg.norm(v)<9.3)])));f.add('Body',p)
    f.add('Body',*[rock(1.5-.18*i,rgb(190,200,236),i+2,40,(1,1.1,.8),.3).move(7.5+1.5*i*.8,7.0+(i*37%5)-1.2*i,-6-.6*i) for i in range(6)]);return fit(f)
PROPS={**{f'tide{i}':blade(i) for i in range(1,6)},'tidecape1':cape(1),'tidecape2':cape(2),'ruinpillar':ruinpillar,'ruinarch':ruinarch,'brokenmoon':brokenmoon}
