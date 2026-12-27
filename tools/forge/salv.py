"""The Forgotten Salvation: a young keeper of time who walked every road there was to mend one hour, and was left out of all of
them. Five evolutions, his thorn-dial longsword, and cloth on joints of its own (Drape<column>r<row>, see Client/Cloth.luau).
Own design: broken dials, clock hands and hourglasses are his mark, on every buckle, seam and blade."""
from kit import *
import varekh as vk
from varekh import ring,slot,prop,fit,WHITE_
PI2=2*pi;FEET=-1.9
SKIN=rgb(243,228,220);BLOND=rgb(226,190,116);STRAW=rgb(250,232,178);COAT=rgb(26,26,36);SOFT=rgb(40,40,54);COBALT=rgb(34,74,214);DEEP=rgb(16,30,110);SILVER=rgb(196,204,222);IRON=rgb(70,74,94);LINEN=rgb(238,240,248);AUR=rgb(240,190,92);LEA=rgb(34,30,38)
LV={ # coat, its second cloth, lining, trim, metal, glow, eye, hair, tip
 1:dict(C=COAT,Q=SOFT,L=COBALT,T=SILVER,M=IRON,G=rgb(110,160,255),E=rgb(150,186,255),H=BLOND,I=STRAW),
 2:dict(C=rgb(24,24,36),Q=rgb(40,42,62),L=rgb(38,84,230),T=mix(SILVER,AUR,.45),M=rgb(64,68,92),G=rgb(120,180,255),E=rgb(160,204,255),H=rgb(230,196,124),I=rgb(252,238,190)),
 3:dict(C=rgb(22,22,34),Q=rgb(38,38,60),L=rgb(44,76,232),T=AUR,M=rgb(58,60,86),G=rgb(140,190,255),E=rgb(190,220,255),H=rgb(236,206,140),I=rgb(255,244,206)),
 4:dict(C=rgb(20,20,34),Q=rgb(36,34,62),L=rgb(62,70,240),T=rgb(248,200,104),M=rgb(54,54,84),G=rgb(170,190,255),E=rgb(220,232,255),H=rgb(242,218,160),I=rgb(255,250,226)),
 5:dict(C=rgb(16,15,30),Q=rgb(34,28,64),L=rgb(84,66,250),T=rgb(255,212,120),M=rgb(48,46,82),G=rgb(196,190,255),E=rgb(255,238,190),H=rgb(248,232,190),I=rgb(255,255,244))}
def base(id):
    f=Figure(id,14);f.joint('Body',(0,5.4,0));f.joint('Tail',(0,4.9,0));f.joint('Head',(0,10.35,.05),'Body');f.joint('Halo',(0,9.6,2.6),'Body')
    for s,i in((1,'R'),(-1,'L')):
        f.joint('Arm'+i,(s*AX,9.25,0),'Body');f.joint('Fore'+i,(s*AX,6.75,0),'Arm'+i);f.joint('LegB'+i,(s*.78,4.85,0),'Tail');f.joint('ShinB'+i,(s*.84,1.65,-.1),'LegB'+i)
    f.joint('Hand',(AX,3.95,0),'ForeR');return f
AX=2.32
# the measure of him: slim, a narrow waist -------------------------------------------------------------------------------
BW=[(4.2,1.42),(4.9,1.36),(5.6,1.2),(6.3,1.16),(7.2,1.42),(8.2,1.8),(9.0,1.94),(9.5,1.78),(9.95,1.2),(10.4,.7)];BD=[(4.2,1.08),(4.9,1.06),(5.6,.94),(6.3,.92),(7.2,1.06),(8.2,1.24),(9.0,1.2),(9.5,1.02),(9.95,.8),(10.4,.62)]
def at(a,y,o=0): w,d=lerpk(BW,y)+o,lerpk(BD,y)+o;return np.array((math.sin(a)*w,y,-math.cos(a)*d))
def frame(p,du,dv,out):
    n=np.cross(du,dv);n/=np.linalg.norm(n)+1e-9;n=n if n@out>0 else -n;y=-dv/(np.linalg.norm(dv)+1e-9);z=-n;x=np.cross(y,z);x/=np.linalg.norm(x)+1e-9;y=np.cross(z,x);return p,np.array([x,y,z])
def on(fn,u,v,ps,out=.02,c=None): # lays pieces (made facing the front, in the xy plane) on a surface fn(u,v)
    e=.004;p=np.array(fn(u,v),float);q=p*[1,0,1] if c is None else p-np.array(c);P,M=frame(p,np.array(fn(u+e,v))-np.array(fn(u-e,v)),np.array(fn(u,v+e))-np.array(fn(u,v-e)),q);o=[]
    for s in ps: s=s.copy();s.V=s.V@M+P-M[2]*out;s.R=None;o.append(s)
    return o
def line(pts,w,col,mat='solid',h=None,per=1): return loft([tuple(p) for p in pts],[(w*1.15,(h or w*.6)*1.1)]*3,col,sides=3,per=per,mat=mat,e=2)
# his mark ----------------------------------------------------------------------------------------------------------------
def cog(R,r,n,d,col,h=.12,mat='solid',duty=.5,a0=0,a1=360): # a gear: a flat hoop with teeth
    V=[];F=[];full=a1-a0>=359.9;m=n*4
    for i in range(m if full else m+1):
        t=i/m;a=math.radians(a0+(a1-a0)*t);k=R+(h if i%4 in(1,2) else 0)*R
        for q,z in((r,-d/2),(k,-d/2),(k,d/2),(r,d/2)): V.append((math.sin(a)*q,math.cos(a)*q,z))
    N=len(V)//4;F=[(i*4+j,i*4+(j+1)%4,((i+1)%N)*4+(j+1)%4,((i+1)%N)*4+j) for i in range(m) for j in range(4)]
    if not full: F+=[(3,2,1,0),tuple((N-1)*4+j for j in range(4))]
    return Piece(V,F,col,mat,24).fix()
def clockhand(L,w,col,d=.08,mat='solid',heart=True): # a long clock hand: a stem, an eye in it, a spear head
    o=[slab([(-w*.22,-L*.16),(w*.22,-L*.16),(w*.16,L*.52),(-w*.16,L*.52)],d,col,mat,ridge=d*.4),slab([(-w*.2,L*.62),(-w*.9,L*.74),(-w*.22,L*.86),(0,L),(w*.22,L*.86),(w*.9,L*.74),(w*.2,L*.62),(0,L*.56)],d,col,mat,ridge=d*.8,hole=(0,L*.74))]
    if heart: o+=[ring(w*.5,w*.2,d*.6,col,n=14,mat=mat).move(0,L*.52,0),ring(w*.42,w*.2,d*.6,col,n=12,mat=mat).move(0,-L*.14,0)]
    return o
def glass(s,col,sand=None,mat='solid',d=.05): # an hourglass, drawn flat
    o=[slab([(-s*.5,s*.8),(s*.5,s*.8),(s*.05,0),(s*.5,-s*.8),(-s*.5,-s*.8),(-s*.05,0)],d,col,mat,hole=(0,0)),slab([(-s*.62,s*.8),(s*.62,s*.8),(s*.62,s*.95),(-s*.62,s*.95)],d*1.5,col,mat),slab([(-s*.62,-s*.95),(s*.62,-s*.95),(s*.62,-s*.8),(-s*.62,-s*.8)],d*1.5,col,mat)]
    if sand: o+=[slab([(-s*.3,s*.6),(s*.3,s*.6),(0,s*.12)],d*2,sand,'glow'),slab([(-s*.34,-s*.7),(s*.34,-s*.7),(0,-s*.3)],d*2,sand,'glow')]
    return o
def dial(R,col,glow,hands=(35,150),ticks=12,gap=None,d=.08,face=None,w=.1): # a clock: rim, hour marks, two hands, a stone in the middle
    o=[ring(R,w*R,d,col,*((gap or (0,360))),n=36,mat='solid')];lo,hi=gap or (0,360)
    if face: o.append(lathe([(0,.02),(R*.94,.02),(R*.94,-.02),(0,-.02)],face,28).rot(90,0,0))
    for i in range(ticks):
        a=i*360/ticks
        if lo<=a<=hi or lo<=a+360<=hi: q=i%(ticks//4)==0;o.append(slab([(-.03*R,0),(.03*R,0),(.05*R*(1.6 if q else 1),.2*R*(1.35 if q else 1)),(-.05*R*(1.6 if q else 1),.2*R*(1.35 if q else 1))],d*1.2,col if not q else glow,'solid' if not q else 'glow').move(0,R*(.68 if q else .74),0).rot(0,0,-a))
    o+=[p.rot(0,0,-hands[0]).move(0,0,-d*.8) for p in clockhand(R*.86,R*.17,glow,d*.7,'glow',False)]+[p.rot(0,0,-hands[1]).move(0,0,-d*1.2) for p in clockhand(R*.6,R*.2,glow,d*.7,'glow',False)]+[lathe([(0,.12*R),(.12*R,.05*R),(.13*R,-.05*R)],col,10).rot(-90,0,0).move(0,0,-d*1.2)]
    return o
# the head: a quiet young face, hair in waves ---------------------------------------------------------------------------------
def facefn(u,v):
    a=(u-.5)*2*1.82;y=.98-2.12*v;x=lerpk([(0,.94),(.2,1.0),(.42,1.0),(.58,.94),(.74,.76),(.88,.46),(1,.13)],v);z=lerpk([(0,.92),(.18,1.02),(.4,1.0),(.6,1.0),(.8,.98),(.93,.93),(1,.8)],v);f=max(0,math.cos(a))
    s=math.sin(a);k=x*s*(1+.02*abs(s));zz=-math.cos(a)*z if abs(a)<pi/2 else -math.cos(a)*.7
    n=gauss(a,0,.13)*(.05*gauss(v,.4,.12)+.2*gauss(v,.6,.075)*(1 if v<.62 else .8)+.06*gauss(v,.5,.1));l=gauss(a,0,.3)*(.045*gauss(v,.79,.03)+.04*gauss(v,.855,.03)-.03*gauss(v,.82,.018)-.03*gauss(v,.72,.03));b=.055*gauss(v,.335,.06)*gauss(abs(a),.38,.3)-.075*gauss(v,.45,.07)*gauss(abs(a),.42,.22)+.05*gauss(v,.62,.12)*gauss(abs(a),.72,.25)
    return np.array((k,Y+y,zz-(n+l+b)*(.4+.6*f)+.02))
def head(f,c,lv):
    E=c['E'];o=[];p=sheet(facefn,26,22,.1,SKIN,sharp=70,rim=1)
    p.paint(lambda v,c0:mix(mix(c0,rgb(236,176,164),.34*gauss(v[1]-Y,-.42,.2)*gauss(abs(v[0]),.55,.2)+.5*gauss(v[1]-Y,-.74,.05)*gauss(v[0],0,.17)*(v[2]<-.7)),rgb(206,178,190),.45*max(0,min(1,(Y-.98-v[1])*3))));o.append(p)
    o+=[skull_back(mix(SKIN,c['H'],.7),r=1.0).warp(bare),lathe([(.5,.5),(.46,0),(.5,-.75),(.62,-1.0)],mix(SKIN,rgb(206,178,190),.3),14).move(0,Y-1.35,.12)]
    for s in(1,-1): o.append(Clay().ball((0,0,0),(.1,.27,.18)).ball((s*.03,.07,.03),(.1,.17,.12)).cut((s*.12,.05,-.02),(.06,.13,.08)).mesh(60,18,SKIN).rot(8,s*-22,0).move(s*1.0,Y-.12,.08))
    e=[]
    for s in(1,-1): # eyes: narrow and calm, a dial in each iris
        F=lambda u,v,s=s:facefn(.5+s*u,v);U=.121;V=.462;q=lambda ps,du=0,dv=0,h=.0:[z for z in on(lambda u,v:facefn(u,v),.5+s*(U+du),V+dv,[(p if s>0 else p.mirror()).scale(1.36,1.42,1) for p in [z.copy() for z in ps]],h)]
        al=[(-.25,-.035),(-.17,.075),(-.02,.125),(.13,.105),(.27,.045),(.2,-.06),(.03,-.105),(-.14,-.09)]
        o+=q([slab(al,.02,rgb(248,246,252))],h=.012);o+=q([slab([(math.cos(a)*.1,math.sin(a)*.118+.005) for a in np.linspace(0,PI2,15)[:-1]],.02,mix(c['L'],rgb(20,26,70),.45))],h=.02)
        e+=q([slab([(math.cos(a)*.078,math.sin(a)*.096-.004) for a in np.linspace(0,PI2,13)[:-1]],.02,E,'glow')],h=.026);o+=q([slab([(math.cos(a)*.034,math.sin(a)*.05+.004) for a in np.linspace(0,PI2,9)[:-1]],.02,rgb(20,22,54)),slab([(-.006,-.09),(.006,-.09),(.006,.09),(-.006,.09)],.02,rgb(30,36,90))],h=.032);o+=q([slab([(-.055,.035),(-.02,.03),(-.02,.075),(-.052,.078)],.02,rgb(255,255,255))],h=.038)
        o+=q([slab([(-.28,-.03),(-.19,.09),(-.02,.155),(.15,.135),(.33,.075),(.31,.045),(.14,.095),(-.02,.112),(-.16,.062)],.03,rgb(52,36,34))],h=.03) # lashes
        o+=q([slab([(-.16,-.1),(.02,-.125),(.2,-.08),(.03,-.112)],.02,rgb(150,112,104))],h=.02);o+=q([slab([(-.24,-.015),(-.08,.05),(.16,.035),(.36,-.045),(.15,.005),(-.09,.012)],.03,dark(c['H'],.38)).move(0,.0,0).rot(0,0,-4)],0,-.118,.02)
    o+=on(facefn,.5,.812,[slab([(-.17,.0),(-.08,.012),(0,.0),(.08,.012),(.17,.0),(.07,-.016),(-.07,-.016)],.02,rgb(150,86,86))],.012)
    f.add('Head',*o);f.add('Head',*e,color=E,name='Eyes');hair(f,c,lv)
    # the tassel he wears in one ear, and what the other one remembers
    x=-1.1;f.add('Head',ring(.09,.03,.02,c['T'],n=12,mat='solid').rot(0,90,0).move(x,Y-.42,.06),gem((0,0,0),.1,c['L']).move(x,Y-.62,.0),lathe([(0,.1),(.07,.05),(.05,-.1),(.0,-.12)],c['T'],8).move(x,Y-.72,.04),*[loft([(x+.03*i,Y-.8,.04+.02*j),(x+.05*i,Y-1.3,.05+.04*j),(x+.06*i,Y-1.85-.08*((i+j)%2),.07+.05*j)],[.035,.035,.02],c['L'] if (i+j)%2 else light(c['L'],.25),sides=4,per=2) for i in(-1,0,1) for j in(-1,0,1)],color=c['L'])
def bare(v): return (v[0]*(1 if v[2]>-.2 else .9),v[1],max(v[2],-.35-.75*max(0,min(1,(v[1]-Y-.62)*4)))) # keeps what is behind the face behind it
def hair(f,c,lv):
    g=random.Random(12);H,I=c['H'],c['I'];D=dark(H,.3);o=[lathe([(0,1.18),(.6,1.05),(.94,.68),(1.05,.2),(1.04,-.2),(.92,-.6),(.66,-.9)],D,20,wave=lambda a,y:1+.03*math.cos(a*11)).scale(1,1,1.02).move(0,Y+.1,.17).warp(bare)]
    def lk(pts,w,k=0,fl=.42): o.append(loft(pts,[(w*q,w*q*fl) for q in(.45,1,.95,.6,.02)],mix(H,D,.45*(k%2)+.12*g.random()),sides=5,per=2,e=1.6,tip=mix(I,H,.3*g.random()),sharp=60))
    long=(0,.12,.4,.95,2.0)[lv-1]
    for r,(m,hy,lo,w) in enumerate(((12,.86,-.5,.33),(13,.5,-.86,.33),(12,.1,-1.18,.3))): # layers round the back and sides, each strand with a wave of its own
        for i in range(m):
            a=math.radians(80+200*(i+.5*(r%2))/(m-.5));ph=g.random()*6;L=lo-g.uniform(0,.3)-long*(.4+.6*max(0,-math.cos(a)))*(r+1)/3;s,k=math.sin(a),-math.cos(a);am=.07+.03*r;out=g.uniform(-.02,.1)
            P=[(s*.36,Y+1.16-.1*r,.14+k*.36)]
            for t in(.28,.55,.8,1): y=hy+(L-hy)*t;q=1.07+.07*math.sin(min(1,t*1.4)*pi*.6)+.03*r+(.12+out)*t**3;w_=am*math.sin(t*5.6+ph);P.append((s*q+w_*k,Y+y,.17+k*q-w_*s+.06*t*t))
            lk(P,w,i)
    for i in range(9): # over the crown to the back
        a=math.radians(96+168*i/8);s,k=math.sin(a),-math.cos(a);lk([(-.1+s*.1,Y+1.27,.05),(s*.5,Y+1.3+g.uniform(-.03,.05),.12+k*.42),(s*.86,Y+1.08,.16+k*.84),(s*1.05,Y+.66,.17+k*1.05),(s*1.12,Y+.28-.1*(i%2),.18+k*1.13)],.3,i)
    for i in range(10): # tufts from a parting left of the middle
        a=-1.1+2.2*i/9;s=1 if a>-.18 else -1;y=g.uniform(-.03,.07);lk([(-.16+a*.08,Y+1.22,.3),(a*.42-.05,Y+1.38+y,-.1),(a*.82,Y+1.24+y,-.56),(a*1.0+.05*s,Y+.94,-.86),(a*1.08+.1*s,Y+.62-.1*abs(a),-.92+.2*abs(a))],.26,i)
    F=[(-1.0,-.34,.24,-.06),(-.8,.02,.24,-.02),(-.56,.24,.23,.06),(-.34,.42,.2,.06),(-.12,.5,.17,-.05),(.04,.3,.24,.3),(.26,.16,.25,.34),(.5,.1,.24,.32),(.74,-.04,.24,.22),(.94,-.34,.22,.12)]
    for i,(x,y,w,b) in enumerate(F): s=1 if x>-.18 else -1;lk([(-.16+x*.15,Y+1.24,-.3),(x*.62,Y+1.26,-.82),(x*.92+.04*s,Y+.92,-1.1+.2*abs(x)),(x+b*.55,Y+(y+.9)/2+.02,-1.2+.3*abs(x)),(x+b,Y+y,-1.12+.34*abs(x))],w,i,.38)
    lk([(-.02,Y+1.22,-.4),(.1,Y+1.24,-.95),(.22,Y+.8,-1.28),(.12,Y+.3,-1.33),(.24,Y-.12,-1.24)],.12,0,.4) # one strand that never obeys, between the eyes
    for s in(1,-1):
        for i,(L,z) in enumerate(((-.72,-.5),(-1.0,-.2),(-.8,.14))): lk([(s*.62,Y+1.0,-.36+.2*i),(s*1.0,Y+.55,-.44+.24*i),(s*1.1,Y-.02,z-.06),(s*(1.05+.04*i),Y-.45,z-.02),(s*(1.12-.08*i),Y+L-.6*long*.4,z-.1+.05*i)],.2,i)
    lk([(-.1,Y+1.24,.25),(-.02,Y+1.5,.16),(.2,Y+1.68,-.02),(.42,Y+1.64,-.2),(.52,Y+1.48,-.32)],.12);lk([(-.2,Y+1.24,.3),(-.32,Y+1.5,.36),(-.56,Y+1.58,.34),(-.74,Y+1.46,.28)],.12,1)
    f.add('Head',*o)
# clothes -------------------------------------------------------------------------------------------------------------------
def chain(f,pre,fn,cols,rows,out,inn,par='Body',over=.14,ln=lambda i:1,hem=.0,nu=6,nv=3,th=.07,paint=None,trim=None,tw=.05,deco=None,seed=1,side=True):
    """cloth cut into strips that overlap, every strip a chain of joints; the two sides have colours of their own; hem: how far the end of a strip runs to a point"""
    for i in range(cols):
        p0=par;L=ln(i)
        for r in range(rows):
            nm=f'Drape{pre+i}r{r}';f.joint(nm,tuple(fn((i+.5)/cols,r/rows*L)),p0);p0=nm;last=r==rows-1
            def q(u,v,i=i,r=r,last=last,L=L):
                uu=max(0,min(1,(i-over+(1+2*over)*u)/cols));e=abs(u-.5)*2;vv=(r+(1.13 if not last else 1-hem*e**1.3)*v)/rows*L;p=np.array(fn(uu,vv));k=1-.014*(i%2)-.02*(1-v)*(r>0);return p*[k,1,k]
            p=sheet(q,nu,nv+(2 if last else 0),th,out,sharp=60,rim=1.0);n=len(p.V)//2;y=lambda v:v[1]
            if paint: p.paint(lambda v,c0:paint(v,c0))
            inn_=mix(inn,dark(inn,.5),.55*max(0,1-(r+.5)/rows));mr=lambda A:np.linalg.norm(A[:,[0,2]]-[0,.1],axis=1).mean();back=(slice(n,None) if mr(p.V[:n])>=mr(p.V[n:]) else slice(0,n));p.C[back]=inn_;p.own=p.C.copy();p.inside=back;f.add(nm,p)
            if trim: # piping along both sides and round the hem
                ed=[]
                if side: ed=[[q(s,k/3) for k in range(4)] for s in(.02,.98)]
                if last: ed.append([q(k/6,.985) for k in range(7)])
                for e in ed: f.add(nm,line([np.array(k)*[1.006,1,1.006] for k in e],tw,trim))
            if deco: deco(nm,i,r,q,last)
def belt(y,o,col,w=.2,tilt=0,a0=0,n=24,h=.07,ph=0): return line([at(a,y+tilt*math.sin(a+ph),o) for a in np.linspace(0,PI2,n)],h,col,h=w)
def buckle(p,s,col,yaw=0): return [q.rot(0,yaw,0).move(*p) for q in (slab([(-s,-s*.8),(s,-s*.8),(s,s*.8),(-s,s*.8)],.06,col,ridge=0),slab([(-s*.6,-s*.45),(s*.6,-s*.45),(s*.6,s*.45),(-s*.6,s*.45)],.1,LEA),slab([(-.05*s,-s*.5),(.12*s,-s*.5),(.12*s,s*.5),(-.05*s,s*.5)],.13,col))]
def stud(p,r,col): return lathe([(0,r*.7),(r*.7,r*.5),(r,0)],col,8).rot(-90,0,0).move(*p)
def coat(f,c,lv):
    C,Q,L,T,M,G=c['C'],c['Q'],c['L'],c['T'],c['M'],c['G'];o=[]
    fold=lambda v,c0:mix(c0,dark(c0,.6),.5*max(0,math.sin(math.atan2(v[0],-v[2])*9+v[1]*1.3))*(.4+.6*(v[1]<7.4)))
    o.append(tube(lambda a,t:at(a,10.25-5.6*t,.05),22,11,C).paint(fold))
    front=lambda s:(lambda u,v:at(s*(-.16+1.5*u),9.75-4.85*v,.13+.05*v)) # two fronts, one over the other
    for s in(-1,1): o.append(sheet(front(s),9,9,.08,C if s>0 else Q,sharp=60).paint(fold))
    o.append(line([front(1)(0,v) for v in np.linspace(0,1,10)],.05,T))
    for s in(-1,1): # broad lapels that run to a point, lined with silver
        W=lambda u,v,s=s:at(s*(.13+.06*v+(.2+.66*math.sin(min(1,v*1.25)*pi*.62)*(1-.52*v))*u),10.0-3.0*v,.22+.1*math.sin(u*pi)*(1-v)+.04*(1-u))
        o.append(sheet(W,6,9,.07,Q,sharp=60));o.append(line([W(1,v) for v in np.linspace(0,1,10)]+[W(0,1)],.05,T));o+=on(W,.62,.42,glass(.15,T),.03)
    for s in(-1,1):
        for i in range(4): y=7.55-.62*i;o.append(stud(at(s*(.36-.03*i),y,.24),.115,T));o.append(line([at(s*(.36-.03*i),y,.22),at(s*(.62-.02*i),y+.06,.21),at(s*(.86-.02*i),y+.02,.2)],.03,T))
    # a collar that stands, open in front, with a blue inside
    col=lambda u,v:(lambda a,r:np.array((math.sin(a)*r*(1.0+.1*v),9.72+1.0*v+.34*v*(abs(u-.5)*2)**2.2-.1*(1-v),-math.cos(a)*r*(.84+.16*v)+.12+.08*v)))(pi+(u-.5)*2*2.56,lerpk([(0,1.02),(.4,.86),(1,1.1)],v))
    p=sheet(col,24,5,.08,C,sharp=60);n=len(p.V)//2;p.C[n:]=L;o.append(p);o.append(line([col(u,1) for u in np.linspace(0,1,25)],.05,T));o+=on(col,.035,.55,[stud((0,0,0),.1,T)],.02,(0,10,0))+on(col,.965,.55,[stud((0,0,0),.1,T)],.02,(0,10,0))
    # the linen at his throat, folded over itself, held by a blue stone
    for i,(y,w,h,z) in enumerate(((10.32,.44,.34,.98),(9.98,.56,.5,1.12),(9.56,.52,.66,1.24),(9.06,.42,.74,1.32))): o.append(sheet(lambda u,v,y=y,w=w,h=h,z=z,i=i:((u-.5)*2*w*(.62+.5*v),y+.16-h*v-.12*math.cos((u-.5)*2*pi)*v,-z-.06*math.sin(u*pi*5+i)*v-.12*math.sin(v*pi)*(1-(2*u-1)**2)+.32*(2*u-1)**2),14,4,.05,LINEN,sharp=70).paint(lambda v,c0:mix(c0,rgb(172,184,220),.6*max(0,math.sin(v[0]*19)))))
    o.append(tube(lambda a,t:np.array((math.sin(a)*(.66+.04*t),10.62-.55*t,-math.cos(a)*(.62+.05*t)+.1)),18,3,LINEN));o+=[p.move(0,9.86,-1.3) for p in [slab([(0,.26),(.2,.06),(.13,-.2),(0,-.3),(-.13,-.2),(-.2,.06)],.06,T,ridge=.03)]];f.add('Body',gem((0,9.86,-1.38),.15,L),color=light(L,.25))
    # straps across the chest
    o.append(line([at(a,y,.27) for a,y in((-1.45,9.1),(-1.0,8.75),(-.5,8.2),(0,7.55),(.5,6.95),(1.0,6.45),(1.5,6.1))],.06,LEA,h=.15,per=3));o+=buckle(at(.32,7.18,.38),.17,T,-16)
    for y in(6.55,6.1): o.append(belt(y,.24,LEA,.12))
    # belts: a broad one, two that hang aslant, a pouch, his watch
    o.append(belt(5.45,.3,LEA,.27));o+=buckle(at(0,5.45,.42),.3,T)+[stud(at(a,5.45,.38),.07,T) for a in(-.9,-.6,.6,.9)];o.append(belt(5.0,.36,LEA,.13,.42));o.append(belt(4.85,.4,LEA,.11,-.36));o+=buckle(at(.9,5.0+.33,.48),.16,T,-52)
    P=at(1.35,4.55,.62);o+=[block(.62,.78,.36,LEA,.9).rot(0,-78,0).move(*P),slab([(-.33,0),(.33,0),(.26,-.4),(0,-.5),(-.26,-.4)],.44,SOFT).rot(0,-78,0).move(P[0],P[1]+.42,P[2]),stud(P+[.24,0,-.03],.07,T)]
    w=at(-.72,4.3,.7);o+=[p.scale(.3,.3,.8).rot(0,42,0).move(*w) for p in dial(1.0,T,light(G,.3),(20,140),face=LINEN)]+[ring(.09,.03,.02,T,n=10,mat='solid').move(w[0],w[1]+.4,w[2])]+[line([at(-.2,5.35,.45),at(-.45,4.75,.6),at(-.62,4.7,.72),w+[0,.42,0]],.028,T,per=4)]
    f.add('Body',*o,color=light(G,.3))
def skirts(f,c,lv,pre=10,y0=5.1,y1=-1.35,flare=1.0): # the long coat below the belt: six panels, open in front
    C,Q,L,T=c['C'],c['Q'],c['L'],c['T']
    def fn(u,v):
        a=math.radians(12+336*u);s,k=math.sin(a),-math.cos(a);w=lerpk([(0,1.44),(.15,1.62),(1,2.35*flare)],v);d=lerpk([(0,1.16),(.15,1.34),(1,2.15*flare)],v);r=1+.045*math.sin(a*9)*v;return np.array((s*w*r,y0+(y1-y0)*v,k*d*r+.35*v*v))
    def deco(nm,i,r,q,last):
        if last: f.add(nm,*on(q,.5,.5,glass(.27,dark(T,.25)),.035),*on(q,.5,.12,[slab([(0,.3),(.1,0),(0,-.3),(-.1,0)],.05,L,ridge=.03)],.03),*on(q,.5,.8,[slab([(0,.26),(.07,0),(0,-.2),(-.07,0)],.05,L,ridge=.02)],.03),*[line([np.array(q(.5+s*x,y))*[1.012,1,1.012] for x,y in((0,.2),(.2,.4),(.1,.66),(0,.92))],.03,dark(T,.25)) for s in(-1,1)])
        if r==1: f.add(nm,*on(q,.5,.5,[ring(.16,.05,.03,dark(T,.25),n=14,mat='solid'),slab([(0,.12),(.03,0),(0,-.12),(-.03,0)],.05,T)],.03))
    sh=lambda v,c0:mix(mix(c0,Q,.5*max(0,(3-v[1])/6)),dark(c0,.6),.5*max(0,math.sin(math.atan2(v[0],-v[2])*10)))
    chain(f,pre,fn,6,3,C,mix(L,C,.55),over=.09,hem=.12,paint=sh,trim=T,tw=.036,deco=deco,nu=5,nv=2)
def cloak(f,c,lv,pre=0,cols=7,rows=4,y1=-1.55,flare=1.0,wind=1.3,cut=0,seed=5,open=74):
    C,L,T=c['C'],c['L'],c['T'];g=random.Random(seed);k=[1-(cut*g.random()) for _ in range(cols)]
    def fn(u,v):
        a=math.radians(open+(360-2*open)*u);s,q=math.sin(a),-math.cos(a);w=lerpk([(0,1.5),(.06,2.35),(.2,2.7),(1,3.2*flare)],v);d=lerpk([(0,1.0),(.06,1.5),(.2,1.75),(1,2.7*flare)],v);r=1+(.03+.05*v)*math.sin(u*cols*4*pi+.6);return np.array((s*w*r,10.02+(y1-10.02)*v-.28*abs(s)*(1-v)*(v>.02),q*d*r+wind*v*v+.1))
    sh=lambda v,c0:mix(c0,dark(c0,.6),.5*max(0,-math.sin(math.atan2(v[0],-v[2])*cols*2.0)))
    def deco(nm,i,r,q,last):
        if last: f.add(nm,line([np.array(q(j/6,.86))*[1.006,1,1.006] for j in range(7)],.03,T))
        if last and lv>=2: f.add(nm,*on(q,.5,.6,glass(.2,T),.03))
    chain(f,pre,fn,cols,rows,C,L,over=.13,ln=lambda i:k[i],hem=.1+.5*cut,paint=sh,trim=T,tw=.045,deco=deco,side=False,nu=6,nv=2)
    yoke=lambda u,v:(lambda a:np.array((math.sin(a)*(1.12+1.42*v**.8),10.18-.5*v-.62*v*v*abs(math.sin(a)),-math.cos(a)*(.9+.82*v**.8)+.06)))(math.radians(38+284*u));p=sheet(yoke,26,4,.09,C,sharp=60);f.add('Body',p,line([yoke(u,1) for u in np.linspace(0,1,27)],.05,T),line([yoke(u,.72) for u in np.linspace(0,1,27)],.024,T));return yoke
def arms(f,c,lv):
    C,Q,L,T,M,G=c['C'],c['Q'],c['L'],c['T'],c['M'],c['G'];x=AX
    for s,i in((1,'R'),(-1,'L')):
        m=(lambda ps:[p.mirror() for p in ps]) if s<0 else (lambda ps:ps)
        up=[loft([(x-.5,9.55,0),(x-.08,9.32,0),(x+.06,8.5,0),(x+.02,7.5,0),(x,6.65,.02)],[.5,.6,.5,.42,.4],C,sides=12,per=3,sharp=60).paint(lambda v,c0:mix(c0,dark(c0,.6),.5*max(0,math.sin(v[1]*7+v[0]*3))))]+[lathe([(.47,.06),(.52,0),(.47,-.06)],T,14).rot(0,0,6).move(x+.03,8.0,0),lathe([(.44,.1),(.5,.06),(.5,-.06),(.44,-.1)],LEA,14).move(x+.02,7.35,0),stud((x,7.35,-.5),.08,T)]
        fo=[loft([(x,6.95,.0),(x,6.4,0),(x,5.6,0),(x,4.75,0)],[.42,.44,.4,.34],C,sides=10,per=2,sharp=60),*[lathe([(.41-.02*k,.05),(.47-.02*k,0),(.41-.02*k,-.05)],T,14).move(x,6.05-.36*k,0) for k in range(2)]]
        cf=lambda u,v:(lambda a:(x+math.sin(a)*(.42+.24*v),5.55+.62*v+.2*v*abs(math.sin(a*.5)),-math.cos(a)*(.42+.24*v)))(u*PI2*.9999);p=sheet(cf,18,3,.07,Q,sharp=60);n=len(p.V)//2;fo+=[p,line([cf(u,1) for u in np.linspace(0,1,19)],.045,T),*on(cf,.25,.5,glass(.13,T),.03,(x,6,0))]
        fo+=[loft([(x,5.2,0),(x,4.7,0),(x,4.3,0)],[.36,.35,.3],LEA,sides=12,per=2)]
        if i=='R': fo+=fingers(x,3.95,T,M,True)
        else: fo+=[p for p in vk.hand(LEA,claw=mix(T,M,.3),x=x,y=4.0,curl=.5,long=1.06)]+[slab([(-.16,.2),(.16,.2),(.12,-.24),(0,-.34),(-.12,-.24)],.07,M,ridge=.05).rot(0,-90,0).move(x+.33,3.98,0)]
        f.add('Arm'+i,*m(up));f.add('Fore'+i,*m(fo),color=G)
def fingers(x,y,T,M,closed): # a gloved hand closed round a grip along y
    o=[Clay().ball((x+.12,y,.02),(.3,.44,.36)).limb((x,y+.6,0),(x+.05,y+.3,0),.27,.3).mesh(80,22,LEA)]
    for k in range(4): z=y+.33-.22*k;o.append(loft([(x+.3,z,-.12),(x+.16,z-.02,-.44),(x-.16,z-.04,-.46),(x-.3,z-.04,-.2),(x-.2,z-.04,.02)],[.12,.12,.11,.1,.05],LEA,sides=6,per=2));o.append(horn([(x+.2,z,-.42),(x+.02,z,-.56),(x-.3,z-.04,-.5),(x-.42,z-.1,-.3)],[.12,.12,.09,.01],mix(T,M,.3),sides=5))
    o.append(loft([(x+.2,y+.36,.24),(x-.08,y+.3,.42),(x-.3,y+.16,.3)],[.13,.11,.07],LEA,sides=6,per=2));return o
def legs(f,c,lv):
    C,Q,T,M=c['C'],c['Q'],c['T'],c['M']
    for s,i in((1,'R'),(-1,'L')):
        m=(lambda ps:[p.mirror() for p in ps]) if s<0 else (lambda ps:ps);X=.8
        th=[loft([(X-.04,5.0,.02),(X+.04,4.0,-.06),(X+.04,2.8,-.1),(X+.04,1.55,-.08)],[.72,.66,.54,.44],Q,sides=10,per=2,sharp=60).paint(lambda v,c0:mix(c0,dark(c0,.6),.4*max(0,math.sin(v[1]*4+v[0]*5)))),lathe([(.62,.09),(.68,.05),(.66,-.05),(.6,-.09)],LEA,14).rot(0,0,-5).move(X+.03,3.5,-.07)]+buckle((X+.05,3.5,-.76),.12,T)
        sh=[loft([(X+.04,1.75,-.08),(X+.04,.7,.02),(X+.03,-.5,.08),(X+.02,-1.2,.06)],[.46,.5,.38,.3],LEA,sides=10,per=2,sharp=60),lathe([(.5,.1),(.58,.14),(.55,-.06),(.49,-.1)],C,14).move(X+.04,1.5,-.06),line([(X+.04+math.sin(a)*.56,1.62+.1*math.cos(a),-.06-math.cos(a)*.56) for a in np.linspace(0,PI2,15)],.04,T)]
        for k in range(3): y=.75-.62*k;r=.55-.07*k;sh+=[lathe([(r-.04,.08),(r,.05),(r,-.05),(r-.04,-.08)],SOFT,14).move(X+.03,y,.02+.03*k)]+buckle((X+.03,y,.02+.03*k-r-.02),.1,T)
        sh+=[sheet(lambda u,v:(X+.04+math.sin((u-.5)*2.4)*(.52-.12*v),1.75-1.9*v-.2*(1-abs(u-.5)*2)*v,-.04+.08*v-math.cos((u-.5)*2.4)*(.54-.13*v)),8,4,.07,M,sharp=40),*[p.move(X+.04,.95,-.66) for p in glass(.16,T)]]
        sh+=[loft([(X+.02,-1.15,.3),(X+.02,-1.42,.02),(X+.02,-1.62,-.62),(X+.02,-1.74,-1.22)],[(.3,.28),(.34,.28),(.3,.18),(.06,.06)],LEA,sides=10,per=3),block(.44,.42,.36,LEA,.8).move(X+.02,-1.66,.32),horn([(X+.02,-1.5,-.9),(X+.02,-1.66,-1.28),(X+.02,-1.78,-1.46)],[.24,.16,.02],M,sides=6),line([(X+.02+.32*math.sin(a),-1.56,-.3-.72*math.cos(a)) for a in np.linspace(-1.9,1.9,11)],.03,T)]
        f.add('LegB'+i,*m(th));f.add('ShinB'+i,*m(sh))
def shoulder(f,c,lv): # three blades shaped like clock hands, one over the other, on a round plate
    T,M,G=c['T'],c['M'],c['G'];x=AX;n=(3,3,4,5,6)[lv-1];o=[sheet(lambda u,v:(x-.35+math.sin((u-.5)*3.5+1.35)*(1.05*v+.08)*.95,9.95+.42*math.cos(v*1.5)-.62*v*v,-math.cos((u-.5)*3.5+1.35)*(1.05*v+.08)),14,5,.1,M,sharp=40),lathe([(0,.14),(.2,.1),(.26,0)],T,12).rot(0,0,-28).move(x+.05,10.34,0)]
    for k in range(n): L=1.9-.16*k+.16*lv;a=24+24*k;o.append(slab([(-.34,-.1),(.34,-.1),(.42,L*.3),(.16,L*.66),(.05,L),(-.05,L),(-.16,L*.66),(-.42,L*.3)],.09,mix(M,T,.18*(k%2)),ridge=.09,hole=(0,L*.3)).rot(0,38,0).rot(0,0,-a).move(x-.05+.06*k,10.28-.26*k,.05*k));o.append(line([(x-.02+.06*k+math.sin(math.radians(a))*L*t,10.28-.26*k+math.cos(math.radians(a))*L*t+.1,0) for t in(.1,.5,.95)],.035,T))
    return o
def brooch(f,c,lv): # on the left breast: a dial that has lost a third of its rim, and the chains that hold the cloak to it
    T,G=c['T'],c['G'];p=at(-.62,8.95,.42);R=.52+.05*lv;f.add('Body',*[q.scale(R,R,1).rot(0,30,0).move(*p) for q in dial(1.0,T,light(G,.2),(-38,62),gap=(70,330),d=.1,w=.12)],*[q.rot(0,0,a).move(*(p+[0,0,-.04])).rot(0,0,0) for a in(0,90,180,270) for q in [slab([(-.07,R*.9),(.07,R*.9),(0,R*1.75)],.08,T,ridge=.05)]],color=light(G,.2))
    for k,(e,d) in enumerate((((-1.75,9.3,-.7),.5),((-1.95,8.7,-.5),.8),((1.25,9.4,-1.0),1.05))): e=np.array(e);f.add('Body',line([p,p*.66+e*.34-[0,d*.72,.1],p*.33+e*.67-[0,d*.7,.08],e],.035,T,per=5))
    for k in range(3): f.add('Body',loft([p+[-.14+.14*k,-R,-.05],p+[-.16+.16*k,-R-.6,-.12],p+[-.14+.14*k,-R-1.2-.12*(k%2),-.1]],[.035,.045,.02],c['L'] if k%2 else T,sides=5,per=2))
def thornsword(h,c,lv): # a long dark blade with bright edges; its guard is a clock with thorns for hours, and some of them are gone
    x,y,z=h;L=(10.6,11.2,11.8,12.6,13.6)[lv-1];M,T,G=mix(c['M'],rgb(28,30,48),.5),c['T'],c['G'];W=.5+.04*lv;br=rgb(222,230,246);o=[]
    out=[(-W*.72,1.5),(-W,2.3),(-W*.86,3.4),(-W*.92,L*.62),(-W*.8,L*.88),(0,L+1.1),(W*.8,L*.88),(W*.92,L*.62),(W*.86,3.4),(W,2.3),(W*.72,1.5)]
    e=slab(out,.05,br,ridge=0);V=[];o.append(e);core=[(a*.74,b if b<L else L*.98) for a,b in out];o.append(slab(core,.2,M,ridge=.0));o.append(slab([(-.09,1.6),(.09,1.6),(.06,L*.8),(0,L*.9),(-.06,L*.8)],.27,mix(M,BLOOD_,.0)))
    for k in range(6+lv): t=2.9+(L*.72-2.9)*k/(5+lv);o.append(slab([(0,.17),(.045,0),(0,-.17),(-.045,0)],.3,G,'glow').move(0,t,0))
    for s in(-1,1): o.append(slab([(s*W*.7,2.0),(s*(W+.34),2.5),(s*(W+.2),2.9),(s*W*.8,3.3)][::s],.12,M,ridge=.05))
    R=1.12+.07*lv;o+=[ring(R,.13,.16,M,38,322,n=40,mat='solid').move(0,1.0,0),ring(R*.8,.05,.08,T,30,330,n=36,mat='solid').move(0,1.0,0)] # the dial
    lost={1:(2,9),2:(9,),3:(),4:(),5:()}[lv]
    for i in range(12):
        a=30*i
        if 38<=a<=322 and i not in lost: q=i%3==0;o.append(slab([(-.17,0),(.17,0),(.06,.42*(1.5 if q else 1)),(0,.95*(1.45 if q else 1)),(-.06,.42*(1.5 if q else 1))],.12,M,ridge=.07,hole=(0,.2)).paint(lambda v,c0:mix(c0,br,max(0,min(1,v[1]*1.1-.1)))).move(0,R,0).rot(0,0,-a).move(0,1.0,0))
    o+=[p.rot(0,0,-a).move(0,1.0,-.14*k) for a,k in((-60,1),(48,1),(-60,-1),(48,-1)) for p in clockhand(R*.75,.2,T,.05,'solid',False)]+[lathe([(0,.3),(.2,.2),(.26,0),(.2,-.2),(0,-.3)],c['L'],12,mat='glow').rot(90,0,0).move(0,1.0,0)]
    o+=[loft([(0,-1.5,0),(0,-.4,0),(0,.95,0)],[(.17,.19),(.2,.23),(.18,.2)],LEA,sides=10,per=2)]+[lathe([(.2,.04),(.25,0),(.2,-.04)],T,10).rot(0,0,10).move(0,-1.2+.32*k,0) for k in range(6)]+[horn([(0,-1.4,0),(0,-1.9,0),(0,-2.7,0)],[.26,.2,.01],M,sides=6),lathe([(.2,.1),(.32,0),(.2,-.1)],T,12).move(0,-1.55,0),gem((0,-1.55,-.3),.1,c['L'])]
    return [p.rot(0,90,0).move(x,y,z) for p in o]
BLOOD_=rgb(20,20,30)
def tall(f,k=1.30,hs=.92): # long legs, a small head
    up=(4.9-FEET)*(k-1)
    for q in f.P:
        p=q['p'];leg=q['j'].startswith(('LegB','ShinB'));dr=q['j'].startswith('Drape')
        if leg: p.V=(p.V-[0,4.9,0])*[1,k,1]+[0,4.9,0]
        elif dr: b=p.V[:,1]<4.9;p.V[b,1]=(p.V[b,1]-4.9)*k+4.9
        p.V=p.V+[0,up,0]
        if q['j']=='Head': p.V=(p.V-[0,Y-1.2+up,0])*hs+[0,Y-1.2+up,0]
    for j,(p,u) in list(f.J.items()):
        p=np.array(p,float)
        if p[1]<4.9 and j.startswith(('ShinB','Drape')): p=(p-[0,4.9,0])*[1,k,1]+[0,4.9,0]
        if j!='Root': p=p+[0,up,0]
        f.J[j]=(tuple(p),u)
    return f
def even(f):
    for q in f.P:
        if q['j'].startswith('Drape') and hasattr(q['p'],'own'): q['p'].C=np.clip(q['p'].own*(.5+.5*np.clip(q['p'].C/np.maximum(q['p'].own,1e-3),0,1).mean(1)[:,None]**0.35),0,1)
    return f
# what each evolution adds ----------------------------------------------------------------------------------------------------
def cracks(f,c,lv): # the hour he mended broke in him: light runs through his left cheek, down his neck, and further every time
    G=c['E'];P=[[(.70,.33),(.735,.42),(.71,.5),(.75,.58),(.72,.66),(.735,.76)],[(.71,.5),(.66,.58),(.655,.66),(.62,.74)],[(.735,.42),(.80,.46),(.83,.55)],[(.72,.66),(.67,.71),(.66,.82)],[(.70,.33),(.65,.26),(.66,.18)]][:1+lv]
    for q in P: f.add('Head',line([facefn(u,v)*[1.012,1,1]+[0,0,-.014] for u,v in q],.017,G,'glow',.012),color=G)
    for q in ([(-.5,9.4),(-.75,8.9),(-.6,8.4),(-.95,7.9)],[(-.75,8.9),(-1.15,8.6),(-1.3,8.1)],[(-1.1,7.4),(-.9,6.9),(-1.15,6.5)],[(1.1,8.6),(.95,8.1),(1.2,7.6)])[:max(0,lv-2)]: f.add('Body',line([at(a,y,.31) for a,y in q],.03,G,'glow',.02),color=G)
def armour(f,c,lv): # plates over the coat: they leave the linen at the throat free
    M,T,G,L=c['M'],c['T'],c['G'],c['L'];o=[]
    for s in(1,-1):
        P=lambda u,v,s=s:at(s*(.34+.1*v+1.2*u),9.35-2.35*v-.35*u*v+.25*u*(1-v),.36+.12*math.sin(u*pi)*(1-.6*v));p=sheet(P,8,5,.1,M,sharp=34)
        o+=[p,line([P(0,v) for v in np.linspace(0,1,9)],.05,T),line([P(u,1) for u in np.linspace(0,1,9)],.05,T),line([P(u,0) for u in np.linspace(0,1,9)],.05,T),line([P(.18+.64*u,.3+.28*math.sin(u*pi)) for u in np.linspace(0,1,9)],.026,T),*on(P,.5,.72,glass(.17,T,G if lv>3 else None),.03)]
        if lv>=4: o+=on(P,.52,.3,[cog(.3,.2,10,.05,T,.16)],.03)
        for k in range(3): Q=lambda u,v,s=s,k=k:at(s*(.2+1.35*u),6.95-.46*k-.44*v-.12*u,.34-.02*k+.07*v);o+=[sheet(Q,7,2,.07,mix(M,T,.12*(k%2)),sharp=34),line([Q(u,1) for u in np.linspace(0,1,8)],.03,T)]
        for k in range(2 if lv<5 else 3): # plates over the hips
            a0=s*(1.05+.62*k);H=lambda u,v,a0=a0,k=k:(lambda a:np.array((math.sin(a)*(1.72+.34*v),4.95-(1.55-.25*k)*v*(1-.35*abs(2*u-1)**1.5),-math.cos(a)*(1.42+.34*v))))(a0+(u-.5)*.72);o+=[sheet(H,6,5,.09,M,sharp=34),line([H(0,v) for v in np.linspace(0,1,6)]+[H(u,1) for u in np.linspace(.1,.9,7)]+[H(1,v) for v in np.linspace(1,0,6)],.04,T),*on(H,.5,.42,[slab([(0,.34),(.1,0),(0,-.34),(-.1,0)],.06,T,ridge=.03)],.03)]
    f.add('Body',*o,color=G)
    L_=[p.mirror() for p in shoulder(f,c,max(1,lv-2))];f.add('Body',*L_)
    for s,i in((1,'R'),(-1,'L')): # vambraces, with the works of a clock showing at the elbow
        m=(lambda ps:[p.mirror() for p in ps]) if s<0 else (lambda ps:ps);x=AX;V=lambda u,v:(lambda a:(x+math.sin(a)*(.52-.1*v),6.35-1.5*v+.2*math.cos(a*.5)*(1-v),-math.cos(a)*(.52-.1*v)))((u-.5)*3.6+.4)
        f.add('Fore'+i,*m([sheet(V,9,4,.08,M,sharp=34),line([V(u,0) for u in np.linspace(0,1,10)],.04,T),line([V(u,1) for u in np.linspace(0,1,10)],.04,T),*on(V,.5,.45,[slab([(0,.5),(.1,.1),(0,-.5),(-.1,.1)],.06,T,ridge=.03)],.03,(x,6,0)),cog(.34,.2,10,.12,T,.18).rot(0,90,0).move(x+.5,6.72,0),lathe([(0,.1),(.13,.08),(.16,0)],M,10).rot(0,0,-90).move(x+.52,6.72,0)]),color=G)
        X=.84;K=lambda u,v:(lambda a:(X+math.sin(a)*(.6-.05*v),1.95-1.0*v-.35*math.cos(a)*(v-.4),-.1-math.cos(a)*(.62-.05*v)))((u-.5)*2.7);f.add('ShinB'+i,*m([sheet(K,8,4,.09,M,sharp=34),line([K(u,0) for u in np.linspace(0,1,9)],.045,T),line([K(u,1) for u in np.linspace(0,1,9)],.045,T),*on(K,.5,.45,[slab([(0,.36),(.12,0),(0,-.36),(-.12,0)],.06,T,ridge=.04)],.03,(X,1.5,-.1))]))
def scarf(f,c,pre,s,L=6.5,w=.62): # a long band of cloth that streams from the neck
    def fn(u,v): return np.array((s*(.95+.5*v)+(u-.5)*w*(1+.5*v),10.05-L*v*(.72+.28*v),1.35+3.0*v**.6+.14*math.sin(v*7+s)))
    chain(f,pre,fn,1,5,c['L'],mix(c['L'],c['C'],.5),over=0,hem=.22,trim=c['T'],tw=.03,nu=4,nv=3,th=.05,deco=lambda nm,i,r,q,last:f.add(nm,*on(q,.5,.5,glass(.13,c['T']),.03,(0,10,0))) if r%2 else None)
def astro(R,c,lv,f,q): # an astrolabe behind him: every ring turns on its own (Gear<n>)
    T,M,G=c['T'],c['M'],c['G'];g=lambda n,*ps:(f.joint(f'Gear{n}',q,'Halo'),f.add(f'Gear{n}',*slot(ps,q),color=G))
    if lv==2: # broken: a third of it is missing, and it does not turn any more
        f.add('Halo',*slot([ring(R,.11,.12,T,-200,48,n=40,mat='solid'),ring(R*.88,.03,.04,G,-190,30,n=44)]+[slab([(-.05,0),(.05,0),(.09 if i%3==0 else .06,(.62 if i%3==0 else .4)),(0,(.86 if i%3==0 else .46)),(-(.09 if i%3==0 else .06),(.62 if i%3==0 else .4))],.09,T if i%3 else G,'solid' if i%3 else 'glow',ridge=.03).move(0,R*.9-.86,0).rot(0,0,-30*i) for i in range(12) if i not in(2,3,4)],q),color=G)
        for k,(a,r,z) in enumerate(((66,1.04,20),(88,1.1,-30),(112,1.06,55))): a=math.radians(a);f.add('Halo',ring(R,.11,.12,T,-9,9,n=6,mat='solid').move(0,-R,0).rot(10*k,14*k,z).move(q[0]+math.sin(a)*R*r,q[1]+math.cos(a)*R*r,q[2]+.12*k))
        g(1,*[p.rot(0,0,-140).move(0,0,-.1) for p in clockhand(R*.84,.2,G,.07,'glow')]);g(2,*[p.rot(0,0,64).move(0,0,-.16) for p in clockhand(R*.56,.24,T,.08)]);return
    g(1,ring(R,.12,.13,T,n=48,mat='solid'),ring(R*.9,.03,.05,G,n=40),*[slab([(-.05,0),(.05,0),(.1 if i%3==0 else .05,.4),(0,.95 if i%3==0 else .5),(-(.1 if i%3==0 else .05),.4)],.09,T if i%3 else G,'solid' if i%3 else 'glow',ridge=.03).move(0,R+.02,0).rot(0,0,-15*i) for i in range(24)])
    g(2,cog(R*.7,R*.6,24 if lv<5 else 32,.12,mix(M,T,.35),.09),*[slab([(-.07,R*.16),(.07,R*.16),(.12,R*.4),(.05,R*.62),(-.05,R*.62),(-.12,R*.4)],.08,T,ridge=.03).rot(0,0,60*i) for i in range(6)],ring(R*.17,.1,.12,T,n=20,mat='solid'))
    g(3,*[p.rot(0,0,0) for p in clockhand(R*.98,.24,G,.08,'glow')],lathe([(0,.16),(.2,.1),(.24,0)],T,12).rot(-90,0,0).move(0,0,-.12));g(4,*[p.move(0,0,-.1) for p in clockhand(R*.64,.3,T,.09)])
    g(5,ring(R*1.0,.045,.05,T,n=44,mat='solid').scale(1,.42,1).rot(0,0,24),*[lathe([(0,.2),(.14,.14),(.2,0),(.14,-.14),(0,-.2)],G,10,mat='glow').move(math.cos(math.radians(24))*R*k,math.sin(math.radians(24))*R*k,0) for k in(1,-1)])
def crown(f,c,lv): # a thin circlet; three hands of a clock stand up from it
    T,G=c['T'],c['G'];C=lambda a:(math.sin(a)*1.16,Y+.66+.1*math.cos(a),-math.cos(a)*1.2+.02);f.add('Head',line([C(a) for a in np.linspace(0,PI2,33)],.045,T,h=.09))
    for a,L in((0,1.15),(-24,.8),(24,.8))+(((-50,.62),(50,.62)) if lv>4 else ()): r=math.radians(a);p=C(r);f.add('Head',*[q.rot(-16,0,0).rot(0,-a,0).move(p[0],p[1]-.02,p[2]-.05) for q in [slab([(-.13,0),(-.05,L*.4),(-.13,L*.56),(0,L),(.13,L*.56),(.05,L*.4),(.13,0),(0,-.2)],.06,T,ridge=.05)]])
    f.add('Head',gem((0,Y+.8,-1.26),.13,G),color=G)
def handwing(f,c,q,n=5): # wings that are the hands of clocks which have stopped
    T,G,M=c['T'],c['G'],c['M']
    for s,i in((1,'R'),(-1,'L')):
        f.joint('Wing'+i,(s*1.0,9.4,1.7),'Body')
        for k in range(n):
            a=26+27*k;L=(6.6,7.4,6.6,5.2,3.9)[k];col=mix(M,T,.25+.12*k);b=[slab([(-.2,0),(.2,0),(.34,L*.2),(.12,L*.52),(-.12,L*.52),(-.34,L*.2)],.1,col,ridge=.09),slab([(-.14,L*.5),(-.62,L*.66),(-.16,L*.8),(0,L),(.16,L*.8),(.62,L*.66),(.14,L*.5)],.09,T,ridge=.1,hole=(0,L*.66)),slab([(0,L*.12),(.05,L*.3),(0,L*.94),(-.05,L*.3)],.24,G,'glow'),ring(.3,.07,.1,T,n=16,mat='solid').move(0,L*.52,0)]
            f.add('Wing'+i,*[p.rot(0,s*(-14-3*k),0).rot(-6,0,-s*a).move(s*(1.1+.1*k),9.5-.16*k,1.7+.09*k) for p in b],color=G)
        f.add('Wing'+i,lathe([(0,.34),(.42,.26),(.56,0),(.42,-.26),(0,-.34)],T,14).rot(90,0,0).move(s*1.05,9.35,1.75),cog(.8,.56,12,.14,T,.2).move(s*1.05,9.35,1.8))
def stars(f,c,seed=9): # the lining is a night sky: small lights and the lines between them
    g=random.Random(seed);G=c['G']
    for q in list(f.P):
        if q['j'].startswith('Drape') and int(q['j'][5:].split('r')[0])<10 and hasattr(q['p'],'own'):
            p=q['p'];n=len(p.V)//2;t=float((p.V[n:,1].mean()-0)/10);b=p.inside;ix=list(range(len(p.V)))[b];oth=n if ix[0]==0 else -n
            p.C[b]=[mix(mix(c['L'],rgb(150,70,240),max(0,min(1,.75-t))),rgb(16,12,60),max(0,min(.8,t))) for _ in range(n)];p.own=p.C.copy()
            for _ in range(4): i=g.choice(ix);v=p.V[i]+(p.V[i]-p.V[i+oth])*.9;r=g.uniform(.04,.1);f.add(q['j'],lathe([(0,r*1.6),(r*.5,0),(0,-r*1.6)],(1,1,1),4).move(*v))
def salvation(lv):
    c=LV[lv];f=base(f'salvation{lv}');T,G,M=c['T'],c['G'],c['M'];head(f,c,lv);coat(f,c,lv);arms(f,c,lv);legs(f,c,lv);skirts(f,c,lv,flare=(1,1.05,1.1,1.2,1.32)[lv-1],y1=(-1.35,-1.4,-1.45,-1.6,-1.7)[lv-1])
    cloak(f,c,lv,cols=(7,6,7,8,8)[lv-1],y1=(-1.55,-1.2,-1.7,-2.2,-3.0)[lv-1],flare=(1,1.08,1.16,1.32,1.55)[lv-1],wind=(1.3,1.7,1.8,2.3,3.0)[lv-1],cut=(0,.34,.12,.2,.3)[lv-1],open=(74,86,80,76,84)[lv-1],seed=5+lv)
    f.add('Body',*shoulder(f,c,lv));f.add('Hand',*thornsword((AX,3.95,0),c,lv),color=G)
    if lv<3: brooch(f,c,lv)
    if lv>=2: cracks(f,c,lv)
    if lv>=3:
        armour(f,c,lv);scarf(f,c,20,1,6.6+.5*lv);scarf(f,c,21,-1,7.4+.5*lv)
        p=at(0,8.45,.72);f.add('Body',*[q.scale(.62,.62,1).move(*p) for q in dial(1.0,T,G,(25,145),face=c['C'],d=.12,w=.13)]+[cog(.78,.66,16,.08,mix(M,T,.5),.12).move(p[0],p[1],p[2]+.06)],*[line([p+[s*.6,.25,0],at(s*.7,9.0,.5),at(s*1.25,9.35,.3)],.035,T,per=4) for s in(1,-1)],color=G)
        w=at(1.0,4.1,.95);f.add('Body',*[q.scale(1,1,2.2).rot(0,-56,0).move(*w) for q in glass(.42,T,G,d=.09)],line([at(.9,5.0,.5),w+[0,.42,0]],.03,T),color=G) # his hourglass, and the sand in it glows
    q=(0,(9.6,9.9,10.1,10.4,10.8)[lv-1],(2.4,2.5,2.7,3.0,3.3)[lv-1]);f.J['Halo']=(q,'Body')
    if lv>1: astro((0,2.7,3.0,3.6,4.5)[lv-1],c,lv,f,q)
    if lv>=4:
        crown(f,c,lv)
        for k in range(4): # small wheels that go round him
            a=math.radians(45+90*k);p=(math.cos(a)*(4.6+.6*(lv-4)),7.6+2.4*math.sin(a*2+.6),math.sin(a)*2.6);f.joint(f'Orb{k+1}',p,'Body');f.add(f'Orb{k+1}',*[x.move(*p) for x in ([cog(.46,.26,10,.14,T,.2),lathe([(0,.16),(.16,0),(0,-.16)],G,6,mat='glow')] if k%2 else glass(.5,T,G,d=.12))],color=G)
    if lv==5:
        handwing(f,c,q);stars(f,c);R=6.0;f.joint('Gear6',q,'Halo');f.add('Gear6',*slot([cog(R,R*.93,44,.1,mix(M,T,.45),.035),ring(R*1.12,.035,.05,G,-150,150,n=50,taper=True)]+[slab([(-.1,0),(.1,0),(.16,.8),(0,2.0 if i%3==0 else 1.1),(-.16,.8)],.1,T,ridge=.05).move(0,R*1.0,0).rot(0,0,-30*i) for i in range(12)],q),color=G)
        f.joint('Gear7',q,'Halo');ps=[ring(R*.86,.03,.04,G,n=50)]
        for i,(a,r,col) in enumerate(((20,.34,rgb(120,170,255)),(150,.46,rgb(255,206,120)),(255,.26,rgb(220,226,255)))): ps.append(lathe([(0,r),(r*.7,r*.7),(r,0),(r*.7,-r*.7),(0,-r)],col,12,sharp=80).move(math.sin(math.radians(a))*R*.86,math.cos(math.radians(a))*R*.86,0));ps.append(ring(r*1.7,.04,.03,T,n=22,mat='solid').rot(64,0,20).move(math.sin(math.radians(a))*R*.86,math.cos(math.radians(a))*R*.86,0))
        f.add('Gear7',*slot(ps,q),color=G)
    return tall(f)
ALL={f'salvation{i}':(lambda i=i:salvation(i)) for i in range(1,6)}
PROPS={}
