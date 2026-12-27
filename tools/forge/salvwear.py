"""What the bearer of the Forgotten Salvation wears: a body of cloth for every awakening, in pieces named after the limbs of
the player they sit on (salvwear<k>), the cloth that hangs from it (salvcape<k>), and the blade that is a sword, an open
blade, a pair of great scissors and a spear (salvblade<k>). 2.5 units are one stud of a plain player."""
import salv
from salv import *
K=2.5
LIMB={'Head':(0,11.5,0),'UpperTorso':(0,8,0),'LowerTorso':(0,5.5,0),'RightUpperArm':(3.75,8.42,0),'RightLowerArm':(3.75,6.94,0),'RightHand':(3.75,5.38,0),'RightUpperLeg':(1.25,3.95,0),'RightLowerLeg':(1.25,2.0,0),'RightFoot':(1.25,.38,0)}
WV={1:dict(C=rgb(48,48,62),Q=rgb(70,68,88),L=rgb(38,60,150),T=rgb(214,170,92),M=rgb(74,72,86),G=rgb(255,214,130)),
 2:dict(C=rgb(44,45,68),Q=rgb(66,70,104),L=rgb(40,76,200),T=rgb(226,180,92),M=rgb(66,68,92),G=rgb(255,216,132)),
 3:dict(C=rgb(40,42,68),Q=rgb(62,66,108),L=rgb(44,80,224),T=rgb(236,188,92),M=rgb(58,62,90),G=rgb(255,220,138)),
 4:dict(C=rgb(38,38,66),Q=rgb(60,60,112),L=rgb(66,78,240),T=rgb(246,200,104),M=rgb(54,56,90),G=rgb(255,228,150)),
 5:dict(C=rgb(32,30,62),Q=rgb(56,50,112),L=rgb(88,70,250),T=rgb(255,212,118),M=rgb(48,48,86),G=rgb(255,236,170))}
TW=[(4.7,1.78),(5.3,1.8),(6.0,1.4),(6.6,1.34),(7.4,1.55),(8.4,1.9),(9.1,2.05),(9.6,1.8),(9.95,1.15),(10.3,.8)];TD=[(4.7,1.2),(5.3,1.2),(6.0,1.02),(6.6,1.0),(7.4,1.16),(8.4,1.36),(9.1,1.26),(9.6,1.02),(9.95,.82),(10.3,.74)]
def tb(a,y,o=0): w,d=lerpk(TW,y)+o,lerpk(TD,y)+o;return np.array((math.sin(a)*w,y,-math.cos(a)*d))
SH,EL,WR=np.array((2.12,9.35,0)),np.array((3.2,7.5,0)),np.array((3.7,5.7,0))
def limb(p,q,rs,o=0): # the skin of a limb: a round, t down
    p,q=np.array(p,float),np.array(q,float);d=(q-p)/np.linalg.norm(q-p);x=np.array((1.,0,0));x=x-d*(x@d);x/=np.linalg.norm(x);z=np.cross(x,d);z=z if z[2]>0 else -z
    return lambda a,t:p+(q-p)*t+(x*math.sin(a)-z*math.cos(a))*(lerpk(rs,t)+o)
def ringon(fn,t,w,col,n=16,h=None,mat='solid',a0=0,a1=PI2): return line([fn(a,t) for a in np.linspace(a0,a1,n+1)],w,col,mat,h)
def both(f,name,ps,color=None): # one side is made, the other mirrored
    f.add('Right'+name,*ps,color=color);f.add('Left'+name,*[p.copy().mirror() for p in ps],color=color)
FOLD=lambda k,s=.5:(lambda v,c0:mix(c0,dark(c0,.6),s*max(0,math.sin(math.atan2(v[0],-v[2])*k+v[1]*1.4))))
def path(P,w,G,T,glow): return line(P,w,G if glow else T,'glow' if glow else 'solid',w*.5)
def hood(lv,c): # up: it stands round the face; the brow of it comes to a point
    C,L,T=c['C'],c['L'],c['T'];open_={1:.62,2:.7,3:.84}[lv];z0={1:-.42,2:-.3,3:-.12}[lv]
    def fn(u,v): # u from cheek to cheek over the top, v from the rim to the nape
        a=(u-.5)*2*2.45;r=1.72+.26*math.sin(v*pi)*.6;w=1.0+.04*math.cos(a);tip=max(0,math.cos(a))
        y=11.42+math.cos(a)*r*1.02*w-(.3*v*v*max(0,math.cos(a)));x=math.sin(a)*r*(1-.42*v**3)*(1.0 if a*a<2.2 else 1-.1*(abs(a)-1.48));z=-1.52-(.34*tip**3)*(1-v)+z0*0+3.1*v**.9*(1-.1*tip)+(1-open_)*-.3*(1-v)
        if v>.8: k=(v-.8)/.2;x*=1-.25*k;y-=.35*k*tip
        return np.array((x,y,z))
    p=sheet(fn,20,10,.12,C,sharp=60,rim=1).paint(FOLD(5,.35));n=len(p.V)//2;ins=slice(n,None) if np.linalg.norm(p.V[:n]-[0,11.4,0],axis=1).mean()>np.linalg.norm(p.V[n:]-[0,11.4,0],axis=1).mean() else slice(0,n);p.C[ins]=mix(L,C,.35)
    o=[p,line([fn(u,.0) for u in np.linspace(0,1,21)],.055,T),line([fn(u,.13)*[1.02,1.008,1] for u in np.linspace(.04,.96,19)],.03,T)]
    back=lathe([(0,1.78),(.8,1.6),(1.42,1.0),(1.7,.1),(1.62,-.7),(1.35,-1.3),(1.0,-1.55)],dark(C,.12),18).move(0,11.42,.26);back.warp(lambda v:(v[0]*.985,v[1],max(v[2],.1+.2*abs(v[0]))));o.append(back.paint(FOLD(6,.3)))
    if lv>=2: o+=on(fn,.5,.36,[cog(.3,.19,10,.05,T,.16),slab([(0,.17),(.05,0),(0,-.17),(-.05,0)],.07,T)] if lv>2 else glass(.2,T),.05,(0,11.4,0))
    if lv>=3: o+=[line([fn(.5+s*(.06+.3*t),.24+.5*t)*[1.02,1.01,1.0] for t in np.linspace(0,1,8)],.035,c['G'],'glow') for s in(1,-1)]
    return o
def cowl(lv,c,down=False): # the cloth round the neck; down: the hood lies on the shoulders
    C,L,T=c['C'],c['L'],c['T'];o=[]
    for k,(y,r,h,b) in enumerate(((9.75,1.75,.55,.0),(10.15,1.42,.5,.25)) if not down else ((9.7,1.85,.6,.0),(10.05,1.6,.55,.3))): o.append(tube(lambda a,t,y=y,r=r,h=h,b=b,k=k:np.array((math.sin(a)*(r-.3*t+.16*math.sin(t*pi))*1.12,y+h*t+.12*math.sin(a*2+k*2)+(.22*-math.cos(a)*-1 if down else 0)-.1*(1-t)*math.cos(a),-math.cos(a)*(r-.3*t+.16*math.sin(t*pi))+.05)),20,5,mix(C,c['Q'],.4*k)).paint(FOLD(6,.45)))
    if down:
        def bag(u,v): a=(u-.5)*2*1.9;return np.array((math.sin(a)*(1.5+.6*math.sin(v*pi)),10.25-.35*v-1.3*v*v*math.cos(a)*.9,math.cos(a)*(1.05+.95*math.sin(v*pi*.8))+.25))
        p=sheet(bag,16,6,.1,C,sharp=60).paint(FOLD(6,.4));o+=[p,line([bag(u,1) for u in np.linspace(0,1,17)],.05,T),line([bag(u,.0) for u in np.linspace(0,1,17)],.05,T)]
    return o
def mouthcloth(c): # the scarf over nose and mouth
    fn=lambda u,v:(lambda a:np.array((math.sin(a)*(1.58+.08*v),11.32-.95*v-.1*math.cos(a)*(1-v)*-1,-math.cos(a)*(1.56+.1*v)-.06*math.sin(v*pi))))((u-.5)*2*1.75);p=sheet(fn,16,4,.08,c['Q'],sharp=60).paint(lambda v,c0:mix(c0,dark(c0,.6),.5*max(0,math.sin(v[1]*11+v[0]*1.2))));return [p,line([fn(u,0) for u in np.linspace(0,1,17)],.04,c['T'])]
def plate(P,c,nu=8,nv=5,th=.1,edge=(1,1,1),col=None): # a plate of dark metal with a gold rim
    T=c['T'];o=[sheet(P,nu,nv,th,col or c['M'],sharp=36)];u=np.linspace(0,1,9)
    if edge[0]: o.append(line([P(x,0) for x in u],.05,T))
    if edge[1]: o.append(line([P(x,1) for x in u],.05,T))
    if edge[2]: o+=[line([P(k,x) for x in np.linspace(0,1,6)],.045,T) for k in(0,1)]
    return o
def globe(R,T,G): # half a globe of thin lines: longitude, latitude
    o=[ring(R,.1,.12,T,n=30,mat='solid')]
    for x in(-.62,0,.62): o.append(line([(math.sin(math.asin(x))*R*math.sin(t),R*math.cos(t),-R*.55*math.sin(t)*math.cos(math.asin(x))) for t in np.linspace(.1,pi-.1,11)],.035,T))
    for y in(-.5,0,.5): r=R*math.sqrt(1-y*y);o.append(line([(math.sin(a)*r,y*R,-math.cos(a)*r*.55) for a in np.linspace(-pi/2,pi/2,11)],.035,T if y else G,'solid' if y else 'glow'))
    return o+[lathe([(0,.3*R),(.22*R,.2*R),(.3*R,0),(.22*R,-.2*R),(0,-.3*R)],G,10,mat='glow').move(0,0,-.12*R)]
def hourglass(h,T,G,M): # a real one in a metal frame
    o=[lathe([(0,h),(.5*h,h),(.54*h,.94*h),(.5*h,.86*h),(0,.86*h)],T,12),lathe([(0,-.86*h),(.5*h,-.86*h),(.54*h,-.94*h),(.5*h,-h),(0,-h)],T,12),lathe([(.36*h,.86*h),(.38*h,.6*h),(.08*h,0),(.38*h,-.6*h),(.36*h,-.86*h)],mix(G,rgb(200,220,255),.75),10),lathe([(0,.42*h),(.34*h,.4*h),(.09*h,.02*h),(0,0)],G,8,mat='glow').scale(1.12,1,1.12),lathe([(0,-.42*h),(.24*h,-.62*h),(.36*h,-.86*h)],G,8,mat='glow').scale(1.12,1,1.12)]
    return o+[loft([(math.sin(a)*.46*h,-.9*h,math.cos(a)*.46*h),(math.sin(a)*.5*h,0,math.cos(a)*.5*h),(math.sin(a)*.46*h,.9*h,math.cos(a)*.46*h)],[.05*h]*3,T,sides=5,per=2) for a in(.8,2.37,3.94,5.5)]
def numeral(n,s,col): # I, II, III, V, X as strokes
    P={'I':[((0,.5),(0,-.5))],'V':[((-.3,.5),(0,-.5)),((.3,.5),(0,-.5))],'X':[((-.3,.5),(.3,-.5)),((.3,.5),(-.3,-.5))]};o=[];x=0;W=[{'I':.3}.get(k,.75) for k in n];x=-sum(W)/2
    for k,w in zip(n,W):
        for a,b in P[k]: o.append(line([((x+w/2+a[0])*s,a[1]*s,0),((x+w/2+b[0])*s,b[1]*s,0)],.12*s,col))
        x+=w
    return o
def wear(lv):
    def make():
        c=WV[lv];C,Q,L,T,M,G=(c[k] for k in 'CQLTMG');f=Figure(f'salvwear{lv}',13);f.folder='Ult'
        for n,p in LIMB.items():
            f.joint(n,p)
            if n.startswith('Right'): f.joint('Left'+n[5:],(-p[0],p[1],p[2]))
        glow=lv>=3;gl=G if glow else T
        # trunk -----------------------------------------------------------------------------------------------------------
        o=[tube(lambda a,t:tb(a,10.2-4.5*t,.02),22,10,C).paint(FOLD(8,.35))]
        front=lambda s:(lambda u,v:tb(s*(-.12+1.35*u),9.7-3.8*v,.1+.04*v))
        for s in(-1,1): o.append(sheet(front(s),7,7,.07,C if s>0 else Q,sharp=60).paint(FOLD(8,.35)))
        o.append(line([front(1)(0,v) for v in np.linspace(0,1,9)],.045,T))
        for s in(-1,1): # lines of gold: thin at first, later the roads the power takes
            o.append(path([tb(s*a,y,.2) for a,y in((1.3,9.35),(.95,8.9),(.72,8.2),(.8,7.5),(.62,6.8),(.5,6.1))],.034+.006*lv,G,T,glow))
            if lv>=2: o.append(path([tb(s*a,y,.2) for a,y in((1.5,8.7),(1.2,8.0),(1.25,7.2),(1.05,6.5))],.03+.005*lv,G,T,glow));o+=[stud(tb(s*.3,8.9-.62*i,.22),.1,T) for i in range(4)]
            if lv>=4: o.append(path([tb(s*a,y,.2) for a,y in((2.6,9.2),(2.3,8.4),(2.55,7.5),(2.2,6.5))],.05,G,T,True))
        if lv<=3: o+=cowl(lv,c)
        else: o+=cowl(lv,c,True)
        strap=[tb(a,y,.2) for a,y in((-1.5,9.0),(-1.0,8.65),(-.4,8.05),(.2,7.3),(.8,6.65),(1.4,6.2))];o.append(line(strap,.06,LEA,h=.17,per=3));o+=buckle(tb(.1,7.42,.32),.18,T,-6)
        if lv==2: # what he carries the blade in: a ring and a hook on his back
            o+=[p.rot(0,180,0).rot(0,0,0).move(0,8.4,1.62) for p in [ring(.5,.12,.14,M,n=20,mat='solid'),ring(.36,.05,.16,T,n=18,mat='solid'),slab([(-.2,.5),(.2,.5),(.12,1.0),(-.12,1.0)],.14,M,ridge=.04),slab([(-.2,-.5),(.2,-.5),(.12,-1.0),(-.12,-1.0)],.14,M,ridge=.04)]]
        if lv==3: # the hourglass at his heart
            o+=[p.move(*tb(0,8.35,.5)) for p in hourglass(.74,T,G,M)]+[line([tb(s*.2,8.9,.4),tb(s*.55,9.25,.3),tb(s*1.1,9.5,.25)],.04,T,per=4) for s in(1,-1)]+[ringpart for s in(1,-1) for ringpart in [line([tb(s*.22,7.75,.45),tb(s*.5,7.3,.3),tb(s*1.0,6.9,.22)],.04,T,per=4)]]
        if lv==4: o+=[p.move(*tb(0,8.4,.22)) for p in globe(.78,T,G)]+[p.move(*(tb(0,8.4,.16))) for p in [cog(1.12,.94,18,.08,mix(M,T,.5),.12)]]
        if lv==5: o+=[p.scale(1.0,1.0,1).move(*tb(0,8.4,.4)) for p in dial(1.0,T,G,(25,145),face=rgb(14,14,34),d=.13,w=.13)]+[cog(1.34,1.12,20,.09,mix(M,T,.55),.1).move(*tb(0,8.4,.32))]
        f.add('UpperTorso',*o,color=G)
        if lv>=3: # plates over shoulders and chest
            y=[]
            for s in(1,-1):
                P=lambda u,v,s=s:tb(s*(.5+.12*v+1.05*u),9.45-1.7*v-.3*u*v+.12*u*(1-v),.24+.14*math.sin(u*pi)*(1-.6*v));y+=plate(P,c,7,4)
            f.add('UpperTorso',*y)
        if lv==5: # the great clock he carries on his back
            q=(0,9.3,2.1);H=[ring(2.9,.13,.14,T,n=48,mat='solid'),ring(2.6,.04,.05,G,n=40),cog(2.1,1.8,28,.12,mix(M,T,.4),.09)]+[slab([(-.05,0),(.05,0),(.11 if i%3==0 else .06,.42),(0,1.05 if i%3==0 else .5),(-(.11 if i%3==0 else .06),.42)],.1,T if i%3 else G,'solid' if i%3 else 'glow',ridge=.04).move(0,2.95,0).rot(0,0,-30*i) for i in range(12)]+[slab([(-.05,.5),(.05,.5),(.1,1.2),(.04,1.85),(-.04,1.85),(-.1,1.2)],.08,T,ridge=.03).rot(0,0,60*i) for i in range(6)]
            f.joint('Clock',q,'UpperTorso');f.joint('ClockA',q,'UpperTorso');f.joint('ClockB',q,'UpperTorso');f.add('Clock',*slot(H,q),color=G);f.add('ClockA',*slot(clockhand(2.7,.24,G,.08,'glow'),(q[0],q[1],q[2]+.12)),color=G);f.add('ClockB',*slot(clockhand(1.7,.3,T,.09),(q[0],q[1],q[2]+.2)))
        # hips ---------------------------------------------------------------------------------------------------------------
        o=[tube(lambda a,t:tb(a,6.2-1.6*t,.04-.0*t),20,4,Q),line([tb(a,5.95,.16) for a in np.linspace(0,PI2,25)],.08,LEA,h=.3)]+buckle(tb(0,5.95,.3),.32,T)
        if lv==1: # a small compass of brass, a bag for his notes
            w=tb(-.75,5.25,.42);o+=[p.scale(.36,.36,.9).rot(0,36,0).move(*w) for p in dial(1.0,T,G,(20,140),face=LINEN)]+[ring(.1,.035,.03,T,n=10,mat='solid').move(w[0],w[1]+.48,w[2]),line([tb(-.3,5.85,.3),tb(-.5,5.5,.42),w+[0,.5,0]],.03,T,per=4)]
            P=tb(1.45,5.0,.55);o+=[block(.8,.95,.44,rgb(70,52,44),.92).rot(0,-83,0).move(*P),slab([(-.42,0),(.42,0),(.34,-.5),(0,-.62),(-.34,-.5)],.52,rgb(88,66,54)).rot(0,-83,0).move(P[0],P[1]+.5,P[2]),stud(P+[.3,0,-.03],.09,T),block(.62,.7,.2,LINEN,.95).rot(0,-83,6).move(P[0]-.05,P[1]+.24,P[2]+.05)]
        else:
            Rn=['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI'];fn=lambda u,v:tb((u-.5)*PI2,6.2-.5*v,.26)
            for i in range(12): o+=on(fn,((i+.5)/12)%1,.5,numeral(Rn[(i+6)%12],.2,gl),.02)
            o.append(line([tb(a,5.5+.34*math.sin(a),.24) for a in np.linspace(0,PI2,25)],.06,LEA,h=.16));w=tb(-.95,5.0,.5);R=.36+.04*lv;o+=[p.scale(R,R,.9).rot(0,46,0).move(*w) for p in dial(1.0,T,G,(20,140),face=C if lv>3 else LINEN)]+[line([tb(-.3,5.85,.3),tb(-.55,5.45,.45),w+[0,R*1.2,0]],.035,T,per=4)]
            if lv>=3: o+=[p.scale(1,1,1).rot(0,-62,0).move(*tb(1.05,5.2,.42)) for p in ([cog(.5,.34,12,.1,T,.16),cog(.26,.12,8,.12,M,.2)] if lv<5 else [cog(.62,.44,14,.1,T,.14),cog(.32,.16,8,.12,G,.2,'glow')])]
        f.add('LowerTorso',*o,color=G)
        # arms ------------------------------------------------------------------------------------------------------------------
        ua=limb(SH+[-.1,.12,0],EL,[(0,.62),(.2,.64),(.55,.5),(1,.42)]);la=limb(EL+[-.05,.12,0],WR,[(0,.44),(.3,.48),(.7,.4),(1,.35)])
        a=[tube(lambda t,v:ua(t,v),14,7,C).paint(FOLD(5,.35)),lathe([(0,.54),(.44,.4),(.62,.1),(.6,-.2)],C,14).rot(0,0,20).move(*(SH+[-.02,.16,0])),lathe([(0,.42),(.3,.3),(.42,0),(.3,-.3),(0,-.42)],C,12).move(*EL),ringon(ua,.72,.05,T)]
        a.append(path([ua(.9+.5*math.sin(t*4),t) *[1,1,1]+[.05,0,0] for t in np.linspace(.08,.95,8)],.034+.006*lv,G,T,glow))
        fo=[tube(lambda t,v:la(t,v),14,6,C if lv<3 else Q).paint(FOLD(5,.35)),ringon(la,.92,.05,T)]
        cu=lambda u,v:la(u*PI2*.9999,.62-.34*v)+(la(u*PI2,.5)-la(u*PI2+pi,.5))*.5*(.06+.42*v);fo+=[sheet(cu,16,3,.07,Q,sharp=60),line([cu(u,1) for u in np.linspace(0,1,17)],.045,T)]
        for k in range(1 if lv<2 else 3): fo.append(ringon(la,.72+.07*k,.035,T))
        if lv>=2: B=lambda u,v:la((u-.5)*PI2,.76+.14*v)*[1,1,1]+(la((u-.5)*PI2,.8)-la((u-.5)*PI2+pi,.8))*.06;fo+=[line([B(u,.5) for u in np.linspace(0,1,17)],.06,M,h=.26)]+[q for i in range(6) for q in on(B,(i+.5)/6,.5,numeral(('I','V','X')[i%3],.17,gl),.05,(3.55,6.2,0))]
        if lv>=3:
            V=lambda u,v:la((u-.5)*2.6+1.2,-.02+.62*v)+(la((u-.5)*2.6+1.2,.4)-la((u-.5)*2.6+1.2+pi,.4))*(.11+.05*math.sin(u*pi));fo+=plate(V,c,7,4,.08)+on(V,.5,.5,glass(.2,T,G),.03,(3.5,6.6,0))
            for k in range(2 if lv<5 else 3): # layered guards on the shoulder
                Sg=lambda u,v,k=k:np.array((2.12+math.cos((u-.5)*2.5)*(1.02-.02*k)*(.25+.85*v)-.1*k*0,9.95+.12*k-.42*k-.95*v**1.5+.12*math.cos((u-.5)*2.5)*(1-v),math.sin((u-.5)*2.5)*(1.02-.02*k)*(.25+.85*v)));a+=plate(Sg,c,9,3,.09,(0,1,0),mix(M,Q,.25*k))
            a+=[p for k in range(lv-1) for p in [slab([(-.2,-.1),(.2,-.1),(.27,.45),(.1,1.0),(.03,1.62-.1*k),(-.03,1.62-.1*k),(-.1,1.0),(-.27,.45)],.09,mix(M,T,.2+.2*(k%2)),ridge=.08,hole=(0,.45)).rot(0,40,0).rot(0,0,-26-25*k).move(2.55+.12*k,9.95-.14*k,.02)]]
        fo+=[loft([la(0,.86)*0+WR+[-.02,.45,0],WR,WR+[.03,-.35,0]],[.43,.42,.36],LEA,sides=12,per=2)]
        both(f,'UpperArm',a,G);both(f,'LowerArm',fo,G)
        both(f,'Hand',salv.fingers(3.72,5.3,T,M,True) if lv>=3 else [q for q in salv.fingers(3.72,5.3,T,M,True) if True],G)
        # legs ------------------------------------------------------------------------------------------------------------------
        ul=limb((1.02,5.25,0),(1.2,2.95,0),[(0,.88),(.25,.84),(.6,.66),(1,.52)]);ll=limb((1.2,3.0,0),(1.25,.5,.04),[(0,.54),(.25,.58),(.6,.46),(1,.38)])
        t=[tube(lambda a,v:ul(a,v),14,7,Q).paint(FOLD(5,.35)),lathe([(0,.5),(.36,.36),(.52,0),(.36,-.36),(0,-.5)],Q,12).move(1.2,2.97,0),ringon(ul,.5,.06,LEA,h=.22)]+buckle(ul(0,.5)+[0,0,-.05],.14,T)+[path([ul(1.35+.25*math.sin(v*5),v)+[.03,0,0] for v in np.linspace(.05,.95,7)],.034+.006*lv,G,T,glow)]
        s=[tube(lambda a,v:ll(a,v),14,7,LEA),tube(lambda a,v:ll(a,-.02+.12*v)+(ll(a,.1)-ll(a+pi,.1))*(.1+.08*(1-v)),16,2,C),ringon(lambda a,v:ll(a,-.02)+(ll(a,.1)-ll(a+pi,.1))*.18,0,.045,T)]
        for k in range(3): s+=[ringon(ll,.3+.22*k,.07,SOFT,h=.16)]+buckle(ll(0,.3+.22*k)+[0,0,-.05],.11,T)
        s.append(sheet(lambda u,v:ll((u-.5)*2.2,.04+.8*v)+(ll((u-.5)*2.2,.4)-ll((u-.5)*2.2+pi,.4))*.07,7,4,.06,mix(M,C,.4) if lv<3 else M,sharp=40));s.append(line([ll(0,v)+[0,0,-.13] for v in(.08,.4,.8)],.04,gl,'glow' if glow else 'solid'))
        if lv>=3: Kp=lambda u,v:np.array((1.2+math.sin((u-.5)*2.4)*.72,3.55-1.0*v-.2*math.cos((u-.5)*2.4)*(v-.3)*2,-math.cos((u-.5)*2.4)*.78));t+=plate(Kp,c,7,3,.09)+on(Kp,.5,.45,[slab([(0,.3),(.1,0),(0,-.3),(-.1,0)],.07,T,ridge=.04)],.03,(1.2,3,0))
        b=[loft([(1.26,.62,.42),(1.27,.4,.1),(1.28,.26,-.7),(1.3,.18,-1.3)],[(.42,.42),(.48,.4),(.46,.26),(.22,.12)],LEA,sides=10,per=3),block(.62,.3,.5,LEA,.85).move(1.26,.14,.46),line([(1.27+.45*math.sin(a),.32,-.36-.92*math.cos(a)) for a in np.linspace(-1.9,1.9,11)],.035,T),block(.72,.1,1.7,dark(LEA,.4),.8).move(1.28,.06,-.36)]
        if lv>=3: b.append(horn([(1.29,.32,-.95),(1.3,.24,-1.4),(1.31,.16,-1.62)],[.3,.2,.02],M,sides=6))
        both(f,'UpperLeg',t,G);both(f,'LowerLeg',s,G);both(f,'Foot',b,G)
        # head: only what lies round it, the face stays the player's own ------------------------------------------------------------
        if lv<=3: f.add('Head',*hood(lv,c),color=G)
        if lv==1: f.add('Head',*mouthcloth(c))
        if lv>=4: # a thin circlet with the hands of a clock standing on it
            R=lambda a:np.array((math.sin(a)*1.62,12.35+.12*math.cos(a),-math.cos(a)*1.62));h=[line([R(a) for a in np.linspace(0,PI2,29)],.06,T,h=.14)];n=((0,1.0),(-26,.66),(26,.66)) if lv==4 else ((0,1.4),(-24,.95),(24,.95),(-50,.7),(50,.7))
            for a,Lg in n: p=R(math.radians(a));h+=[slab([(-.14,0),(-.05,Lg*.4),(-.15,Lg*.56),(0,Lg),(.15,Lg*.56),(.05,Lg*.4),(.14,0),(0,-.24)],.08,T,ridge=.05).rot(-14,0,0).rot(0,-a,0).move(*p)]
            f.add('Head',*h,gem(R(0)+[0,.04,-.1],.16,G),color=G)
        return f
    return make
def strips(f,pre,fn,cols,rows,c,**k): chain(f,pre,fn,cols,rows,c['C'],k.pop('inn',c['L']),trim=c['T'],hem=k.pop('hem',.16),tw=.05,nu=k.pop('nu',5),nv=2,**k)
def cape(lv):
    def make():
        c=WV[lv];C,L,T,G=c['C'],c['L'],c['T'],c['G'];f=Figure(f'salvcape{lv}',13);f.folder='Ult';f.joint('Body',(0,8,0));g=random.Random(lv)
        def cloak(y1,cols,rows,open=70,flare=1.0,wind=1.0,cut=.2,w0=1.0,pre=0,deco=None):
            k=[1-cut*g.random() for _ in range(cols)]
            def fn(u,v):
                a=math.radians(open+(360-2*open)*u);s,q=math.sin(a),-math.cos(a);w=lerpk([(0,1.7),(.08,2.5*w0),(.25,2.85*w0),(1,3.2*flare)],v);d=lerpk([(0,1.2),(.08,1.6),(.25,1.85),(1,2.7*flare)],v);r=1+(.02+.05*v)*math.sin(u*cols*4*pi+.6);return np.array((s*w*r,9.95+(y1-9.95)*v-.3*abs(s)*(1-v)*(v>.02),q*d*r+wind*v*v+.12))
            strips(f,pre,fn,cols,rows,c,ln=lambda i:k[i],hem=.12+.6*cut,side=False,paint=FOLD(9,.35),deco=deco)
        def tail(y1,flare=1.0,cols=6,rows=3,a0=14,deco=None,pre=10,y0=6.0):
            def fn(u,v): a=math.radians(a0+(360-2*a0)*u);s,q=math.sin(a),-math.cos(a);w=lerpk([(0,1.75),(.2,2.0),(1,2.6*flare)],v);d=lerpk([(0,1.2),(.2,1.45),(1,2.3*flare)],v);r=1+.045*math.sin(a*9)*v;return np.array((s*w*r,y0+(y1-y0)*v,q*d*r+.3*v*v))
            strips(f,pre,fn,cols,rows,c,over=.08,hem=.2,paint=FOLD(9,.35),deco=deco)
        def ribbon(pre,p,q,w,rows,inn=None,sway=.15): # a long band from p to q
            p,q=np.array(p,float),np.array(q,float);x=np.cross(q-p,(0,0,1.));x/=np.linalg.norm(x)
            def fn(u,v): b=p+(q-p)*v;return b+x*(u-.5)*w*(1+.4*v)+np.array((0,-.0,1.2*math.sin(v*pi*.8)*sway*4+.3*math.sin(v*9+pre)))+x*.28*math.sin(v*7.5+pre)
            chain(f,pre,fn,1,rows,c['L'] if inn is None else inn,c['C'],over=0,hem=.22,trim=T,tw=.04,nu=4,nv=2,th=.05,deco=lambda nm,i,r,z,last:f.add(nm,*on(z,.5,.6,[slab([(0,.3),(.09,0),(0,-.3),(-.09,0)],.05,T,ridge=.03)],.03,(0,8,0))) if last else None)
        mark=lambda s=.24:(lambda nm,i,r,q,last:f.add(nm,*on(q,.5,.55,glass(s,T),.035)) if last else None)
        def chart(cols,rows,over,W,H,at0,curves): # a drawing that runs over the whole cloak, cut to the pieces it lies on
            def deco(nm,i,r,q,last):
                for P,w,m in curves:
                    run=[]
                    for x,y in P+[(9,9)]:
                        uu,vv=.5+x/W,at0-y/H;ins=i/cols-.004<=uu<=(i+1)/cols+.004 and r/rows-.004<=vv<=(r+1)/rows+.004
                        if ins: run.append(np.array(q((uu*cols-i+over)/(1+2*over),(vv*rows-r)/(1.13 if not last else 1)))*[1.012,1,1.012]+[0,0,.05])
                        if (not ins or x>8) and run:
                            if len(run)>1: f.add(nm,line(run[::2] if len(run)>4 and len(run)%2 else run,w,light(T,.35) if m else T,'solid',w*.4))
                            run=[]
            return deco
        arc=lambda R,a0=0,a1=360,n=44,x=0,y=0:[(x+R*math.sin(math.radians(a0+(a1-a0)*k/n)),y+R*math.cos(math.radians(a0+(a1-a0)*k/n))) for k in range(n+1)]
        ray=lambda a,r0,r1,n=5:[(math.sin(math.radians(a))*(r0+(r1-r0)*k/n),math.cos(math.radians(a))*(r0+(r1-r0)*k/n)) for k in range(n+1)]
        if lv==1: cloak(5.4,5,3,open=78,cut=.42,flare=.94,wind=.9,deco=mark(.2))
        if lv==2: cloak(3.6,6,3,open=84,cut=.3,flare=1.0,wind=1.2);tail(1.6,1.0,5,2,deco=mark(.28))
        if lv==3: cloak(2.4,6,4,open=86,cut=.22,flare=1.06,wind=1.4,deco=mark(.24));tail(1.3,1.05,5,2,deco=mark(.32))
        if lv==4: # cloth that hangs like folded wings, and bands that float
            cloak(1.6,6,4,open=84,cut=.3,flare=1.2,wind=2.0,deco=chart(6,4,.14,10.5,8.4,.55,[(arc(2.5),.05,0),(arc(1.5),.035,1)]+[([(x*2.5*math.sin(k/12*pi),2.5*math.cos(k/12*pi)) for k in range(13)],.03,0) for x in(-.55,0,.55)]+[(ray(90,-2.5,2.5,16),.03,0)]+[(ray(45*i,2.6,3.2,3),.05,i%2) for i in range(8)]));tail(1.1,1.1,5,2,deco=mark(.32))
            for s in(1,-1): ribbon(20+(s>0),(s*1.1,9.7,1.5),(s*3.1,.9,3.3),.42,4);ribbon(30+(s>0)*2,(s*1.7,5.9,1.0),(s*3.3,1.0,2.5),.36,3)
        if lv==5:
            cloak(.6,7,4,open=80,cut=.16,flare=1.42,wind=2.8,deco=chart(7,4,.14,12.0,9.4,.52,[(arc(3.3),.055,0),(arc(2.7),.035,1),(arc(1.35),.045,0),(arc(.5,n=16),.05,1)]+[(ray(30*i,2.7,3.3 if i%3 else 4.0,3),.055,i%3==0) for i in range(12)]+[(ray(-38,-.5,2.5,8),.06,1),(ray(52,-.4,1.9,7),.06,0)]+[(arc(.3,n=10,x=2.0*math.sin(a),y=2.0*math.cos(a)),.05,k%2) for k,a in enumerate((1.9,3.6,5.2))]));tail(.9,1.2,5,2,deco=mark(.34))
            for s in(1,-1): ribbon(20+(s>0),(s*1.0,9.8,1.7),(s*4.2,.4,4.6),.52,4);ribbon(30+(s>0)*2,(s*1.8,5.9,1.0),(s*4.0,.7,2.9),.42,3)
        f.box=lv;return f
    return make
# the blade -------------------------------------------------------------------------------------------------------------------
def blade(k): # 16 units: grip 0..3.6, blade to 16. Halves on joints of their own: they turn round the star at the root of the blade
    def make():
        f=prop(f'salvblade{k}',16);W1=rgb(240,246,255);D=rgb(34,36,58);T=rgb(206,214,236) if k==1 else rgb(255,214,124);G=rgb(170,210,255) if k==1 else rgb(236,226,255);gl=rgb(120,170,255) if k==1 else rgb(190,170,255);y0=4.3;Lb=11.6+.6*(k-1)
        f.J['Body']=((0,y0,0),'Root');f.joint('BladeA',(0,y0,0));f.joint('BladeB',(0,y0,0));f.joint('Shaft',(0,y0,0));f.joint('Wheel',(0,y0,0))
        def half(s): # one edge of the blade, one horn of the crescent, one half of the grip
            out=[(0,.5),(.62,.75),(.78,1.6),(.6,2.5),(.74,4.2),(.76,Lb*.7),(.62,Lb*.88),(0,Lb+1.0)];o=[slab([(x*s,y) for x,y in out][::s],.07,W1,ridge=.0)]
            o.append(slab([(x*s,y) for x,y in((0,.6),(.42,.95),(.5,1.7),(.36,2.6),(.44,4.2),(.44,Lb*.68),(.28,Lb*.84),(0,Lb*.94))][::s],.2,mix(W1,T,.55)));o.append(slab([(x*s,y) for x,y in((0,1.0),(.2,1.4),(.24,2.2),(.13,3.2),(.17,5.0),(.16,Lb*.6),(.05,Lb*.74),(0,Lb*.74))][::s],.27,D))
            for i in range(5): t=2.6+i*(Lb*.62-2.6)/4;o.append(slab([(s*.27,t+.24),(s*.34,t),(s*.27,t-.24),(s*.2,t)][::s],.32,gl,'glow'))
            for i in range(3): t=Lb*(.34+.16*i);o.append(slab([(s*.66,t),(s*1.02,t+.42),(s*.74,t+.62)][::s],.08,W1)) # small teeth along the edge
            th=np.linspace(0,1,12);mo=lambda q,w:(s*(.42+math.sin(q*2.42)*(2.35-.62*w)-.0),.55-(1.0-.52*w)*math.cos(q*1.35)*(1-q*.2)+2.75*q*q);cr=[mo(q,0) for q in th];ci=[mo(q,1-q**3) for q in th] # the crescent
            poly=[(a,b) for a,b in cr]+[(a,b) for a,b in ci[::-1][1:]];o.append(slab(poly if s>0 else poly[::-1],.24,T,ridge=.06));o.append(line([(*mo(q,.5*(1-q**3)),-.17) for q in th],.06,gl,'glow'))
            g=[(s*.13,-.35,0),(s*.17,-1.6,0),(s*.17,-2.9,0),(s*.13,-3.7,0)];o.append(loft(g,[(.15,.24),(.17,.27),(.17,.27),(.13,.2)],D,sides=8,per=2))
            for i in range(5): o.append(line([(s*.0,-.75-.52*i,-.27),(s*.2,-.8-.52*i,-.25),(s*.35,-.86-.52*i,0),(s*.2,-.9-.52*i,.25),(0,-.95-.52*i,.27)],.05,T))
            o.append(ring(.44,.13,.18,T,n=18,mat='solid').move(s*.42,-4.1,0));o.append(gem((s*.42,-4.1,-.02),.17,gl));return [p.move(0,y0,0) for p in o]
        f.add('BladeA',*half(1),color=gl);f.add('BladeB',*half(-1),color=gl)
        star=[(math.sin(a)*(1.0 if i%4==0 else .66 if i%2==0 else .27),math.cos(a)*(1.0 if i%4==0 else .66 if i%2==0 else .27)) for i,a in enumerate(np.linspace(0,PI2,17)[:-1])]
        f.add('Wheel',cog(.66,.44,12,.42,T,.16).move(0,y0,0),*[slab(star,.12,W1 if z<0 else G,ridge=.1).move(0,y0,z) for z in(-.3,.3)],lathe([(0,.42),(.18,.3),(.24,0),(.18,-.3),(0,-.42)],gl,10,mat='glow').rot(90,0,0).move(0,y0,0),color=gl)
        sh=[loft([(0,-.3,0),(0,-3,0),(0,-7.4,0)],[.13,.15,.13],T,sides=8,per=2),*[lathe([(.15,.1),(.24,.05),(.24,-.05),(.15,-.1)],D,10).move(0,-1.4-1.5*i,0) for i in range(4)],horn([(0,-7.2,0),(0,-8.0,0),(0,-9.0,0)],[.24,.2,.01],W1,sides=6),ring(.5,.1,.12,T,40,320,n=20,mat='solid').rot(0,0,180).move(0,-7.3,0),gem((0,-7.3,-.05),.16,gl)]
        f.add('Shaft',*[p.move(0,y0,0) for p in sh],color=gl)
        f.height=16;return f
    return make
# the things his power leaves standing about --------------------------------------------------------------------------------------
def rainblade(k): # what falls from the broken sky
    f=prop(f'eclipse{k}',12);W1=rgb(226,240,255);B=rgb(70,130,255);D=rgb(26,34,80);T=rgb(150,200,255);o=[]
    if k==1: o=[slab([(-.5,4),(-.62,8.5),(0,12),(.62,8.5),(.5,4)],.2,W1,ridge=.12),slab([(-.16,4),(-.18,8.6),(0,10.2),(.18,8.6),(.16,4)],.5,B,'glow'),slab([(-1.7,4.7),(-.4,3.7),(0,3.3),(.4,3.7),(1.7,4.7),(.5,4.4),(0,4.6),(-.5,4.4)],.34,T,ridge=.05),lathe([(.16,3.6),(.18,1.2),(.15,.6)],D,8),lathe([(0,.8),(.34,.4),(0,0)],T,8)]
    if k==2: o=[lathe([(.14,8.6),(.15,1),(.02,0)],D,8),slab([(-.2,8.4),(-.75,9.2),(-.5,9.8),(0,13),(.5,9.8),(.75,9.2),(.2,8.4)],.24,W1,ridge=.14),slab([(-.1,8.7),(0,11.6),(.1,8.7)],.6,B,'glow'),ring(.85,.16,.16,T,-60,60,n=14,mat='solid').rot(0,0,180).move(0,8.9,0),lathe([(.15,.12),(.3,0),(.15,-.12)],T,8).move(0,8.2,0),lathe([(.15,.12),(.3,0),(.15,-.12)],T,8).move(0,3.2,0)]
    if k==3: o=[slab([(-.3,3.6),(-1.2,4.6),(-1.35,7.6),(-.7,10.4),(.4,12.2),(.1,9.8),(.3,7.4),(.9,5.2),(.3,3.6)],.26,W1,ridge=.12),slab([(-.5,4.6),(-.75,7.4),(-.2,10.2),(-.2,7.4),(.0,4.6)],.5,B,'glow'),lathe([(.17,3.8),(.2,1.0),(.16,.5)],D,8),slab([(-.9,3.4),(.9,3.4),(.6,3.9),(-.6,3.9)],.4,T),ring(.34,.12,.14,T,n=14,mat='solid').move(0,.2,0)]
    f.add('Body',*o,color=B);return fit(f)
def shatter(name,R,n,seed,col,edge): # a round of broken glass, every splinter on a joint of its own: rings round the place that was struck
    f=prop(name,2*R);g=random.Random(seed);o=[];rs=[0,.2,.46,.76,1.0];k=0;f.J['Body']=((0,R,0),'Root');f.add('Body',lathe([(0,.02),(.02,0),(0,-.02)],edge,4).move(0,R,0))
    for i in range(4):
        m=(4,6,8,9)[i];a0=g.random()*6
        A=[a0+PI2*(j+g.uniform(-.24,.24))/m for j in range(m)]
        for j in range(m):
            a,b=A[j],A[(j+1)%m]+(PI2 if j==m-1 else 0);r0,r1=rs[i]*R,rs[i+1]*R
            q=[(math.sin(t)*r*g.uniform(.94,1.05),math.cos(t)*r*g.uniform(.94,1.05)) for t,r in((a,r0),(a,r1),((a+b)/2,r1*1.03),(b,r1),(b,r0))] if i else [(0,0),(math.sin(a)*r1,math.cos(a)*r1),(math.sin((a+b)/2)*r1*1.1,math.cos((a+b)/2)*r1*1.1),(math.sin(b)*r1,math.cos(b)*r1)]
            c=np.mean(q,0);k+=1;nm=f'Shard{k}';f.joint(nm,(c[0],R+c[1],0));p=[(x-c[0],y-c[1]) for x,y in q];p=[(x*.985,y*.985) for x,y in p]
            f.add(nm,slab(p[::-1],.05*R*.4,mix(col,rgb(255,255,255),.35*g.random())).move(c[0],R+c[1],0));f.add(nm,line([(x+c[0],y+R+c[1],0) for x,y in p+p[:1]],.014*R,edge,'solid',.03*R))
    f.height=2*R;return f
def bigclock(): # a clock as tall as a house, standing behind whoever stops the time
    f=prop('bigclock',20);T,G,M=rgb(255,214,124),rgb(190,210,255),rgb(60,62,100);R=8.4;q=(0,10,0);f.J['Body']=(q,'Root')
    for n in('Rim','Works','HandH','HandM','Outer'): f.joint(n,q)
    Rn=['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI']
    f.add('Rim',*slot([ring(R,.42,.4,T,n=64,mat='solid'),ring(R*.93,.08,.12,G,n=56),ring(R*.7,.1,.14,T,n=52,mat='solid')]+[p.move(0,R*.81,-.05).rot(0,0,-30*i) for i in range(12) for p in numeral(Rn[i],1.05,G if i%3==0 else T)]+[slab([(-.05,0),(.05,0),(.05,.4),(-.05,.4)],.14,T).move(0,R*.93,0).rot(0,0,-6*i) for i in range(60) if i%5],q),color=G)
    f.add('Works',*slot([cog(R*.62,R*.54,36,.3,mix(M,T,.45),.06)]+[slab([(-.12,R*.12),(.12,R*.12),(.34,R*.34),(.1,R*.55),(-.1,R*.55),(-.34,R*.34)],.2,T,ridge=.06,hole=(0,R*.33)).rot(0,0,45*i) for i in range(8)]+[ring(R*.13,.2,.4,T,n=20,mat='solid')],q))
    f.add('HandM',*slot(clockhand(R*.9,.95,G,.16,'glow'),(0,10,-.35)),color=G);f.add('HandH',*slot(clockhand(R*.58,1.15,T,.2),(0,10,-.6)))
    f.add('Outer',*slot([ring(R*1.13,.08,.1,G,-168,168,n=60,taper=True)]+[slab([(-.18,0),(.18,0),(.3,.7),(0,1.7 if i%3==0 else 1.0),(-.3,.7)],.2,T,ridge=.08).move(0,R*1.04,0).rot(0,0,-30*i) for i in range(12)],q),color=G);f.height=20;return f
def skygear(): # one wheel of what turns the sky
    f=prop('skygear',10);T,M,G=rgb(255,214,124),rgb(70,72,116),rgb(160,200,255);R=4.4;f.J['Body']=((0,5,0),'Root');f.add('Body',*slot([cog(R,R*.8,22,.5,mix(M,T,.35),.12),ring(R*.72,.1,.3,G,n=44),ring(R*.24,.3,.7,T,n=20,mat='solid')]+[slab([(-.2,R*.26),(.2,R*.26),(.42,R*.5),(.24,R*.8),(-.24,R*.8),(-.42,R*.5)],.34,T,ridge=.08,hole=(0,R*.5)).rot(0,0,60*i) for i in range(6)],(0,5,0)),color=G);f.height=10;return f
def meteor():
    f=prop('salvmeteor',6);p=rock(3.0,rgb(58,48,74),11,320,(1,1.05,1),.42);g=random.Random(4);C=[np.array([g.gauss(0,1) for _ in range(3)]) for _ in range(16)];C=[c/np.linalg.norm(c) for c in C];hot=rgb(255,150,70)
    def pt(v,c): n=v/np.linalg.norm(v);d=sorted(abs(n@k) for k in C)[:2];return mix(mix(c,hot,.95*max(0,1-d[0]*16)),rgb(255,230,170),.9*max(0,1-d[0]*34))
    p.paint(pt);f.add('Body',p.move(0,3,0));f.add('Body',*[slab([(-.12*k,0),(0,-.9*k),(.12*k,0),(0,.9*k)],.1,hot,'glow').rot(g.uniform(-40,40),g.uniform(0,360),g.uniform(0,90)).move(*(C[i]*2.95+[0,3,0])) for i,k in enumerate((1,1.3,.9,1.2,.8,1.1,1.0,1.3))],color=hot);return fit(f)
def fang(): # a blade of dark glass that comes up out of the ground, bent inwards
    f=prop('salvfang',10);L=[];o=[]
    p=slab([(-1.0,0),(-1.15,2.4),(-.9,5.4),(0,10),(.62,5.4),(.9,2.4),(1.0,0)],.5,rgb(34,38,74),ridge=.3).paint(lambda v,c:mix(c,rgb(200,220,255),max(0,min(.95,(v[1]-3.5)/6.5+.5*(abs(v[0])>.8)))));e=slab([(-.12,.5),(-.2,4.5),(0,8.4),(.2,4.5),(.12,.5)],1.15,rgb(130,180,255),'glow')
    bend=lambda v:(v[0],v[1]*(1-.012*v[1]),v[2]-.026*v[1]**2);f.add('Body',p.warp(bend),color=rgb(130,180,255));f.add('Body',e.warp(bend),color=rgb(130,180,255));f.add('Body',rock(.9,rgb(60,60,84),4,40).move(-1.0,.2,.5),rock(.7,rgb(60,60,84),6,34).move(1.0,.15,-.4));return fit(f)
def otherworld(): # another world, whole, hanging upside down: a city on a disc of rock, wheels in its flank
    f=prop('otherworld',30);g=random.Random(8);S1,S2=rgb(104,108,150),rgb(70,70,112);W1=rgb(212,218,244);G=rgb(255,220,150);V=rgb(150,120,255);T=rgb(255,208,116);R=15;o=[];gl=[]
    o.append(lathe([(0,2.0),(6,2.2),(11,1.6),(14.4,.5),(15,-.6),(13.2,-3),(9.6,-6.2),(5.4,-10),(2.2,-13.5),(0,-16)],S1,26,wave=lambda a,y:1+.07*math.sin(a*5+y)+.05*math.sin(a*11+y*2)).paint(lambda v,c:mix(rgb(86,104,150),mix(c,S2,max(0,min(1,-v[1]/10))),1 if v[1]<.9 else .35)))
    for i in range(34): # towers, higher in the middle
        a=g.random()*PI2;r=12.4*math.sqrt(g.random());h=(9.5*(1-r/14)+1.6)*g.uniform(.7,1.2);w=g.uniform(.55,1.0);x,z=math.sin(a)*r,-math.cos(a)*r;col=mix(W1,S1,g.random()*.6);o.append(block(w*1.5,h,w*1.5,col,.86).rot(0,g.uniform(0,90),0).move(x,1.6+h/2,z));o.append(lathe([(0,2.0*w),(.35*w,.9*w),(1.05*w,0)],mix(V,S2,.4),6).move(x,1.6+h,z))
        for k in range(2): gl.append(slab([(-.1,.26),(.1,.26),(.1,-.26),(-.1,-.26)],w*1.62,G,'glow').rot(0,g.uniform(0,90),0).move(x,1.6+h*(.4+.3*k),z))
    o+=[lathe([(1.5,0),(1.3,9),(1.0,14),(.2,17.5),(0,18)],W1,8).move(0,1.5,0)];gl+=[ring(2.6,.2,.2,G,n=30).rot(90,0,0).move(0,14,0)]
    o+=[cog(4.6,3.7,20,.9,T,.12).rot(0,0,0).rot(0,e,0).move(math.sin(math.radians(e))*-9.4,-4.4,-math.cos(math.radians(e))*9.4) for e in(0,72,144,216,288)]
    f.add('Body',*o);f.add('Body',*gl,color=G);return fit(f)
def accretion(): # light that has nearly fallen in
    f=prop('accretion',2);n=72;V=[];F=[];C=[];rows=[(1.12,rgb(255,255,255)),(1.4,rgb(255,214,150)),(1.9,rgb(255,120,190)),(2.6,rgb(150,70,255)),(3.4,rgb(60,30,160))]
    for j,(r,c) in enumerate(rows):
        for i in range(n): a=PI2*i/n;w=1+.05*math.sin(a*5+j*1.4);V.append((math.sin(a)*r*w,1+.05*math.sin(a*3+j),-math.cos(a)*r*w));C.append(mix(c,rgb(255,255,255),.45*max(0,math.sin(a*7+j*1.1))**3))
    F=[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(4) for i in range(n)];F+=[q[::-1] for q in F];p=Piece(V,F,(1,1,1),'glow',80);p.C=np.array(C,float);f.add('Body',p,color=(1,1,1));f.height=2;return f
PROPS={**{f'salvwear{i}':wear(i) for i in range(1,6)},**{f'salvcape{i}':cape(i) for i in range(1,6)},'salvblade1':blade(1),'salvblade2':blade(2),**{f'eclipse{i}':(lambda i=i:rainblade(i)) for i in(1,2,3)},
 'skyglass':lambda:shatter('skyglass',10,27,5,rgb(120,160,240),rgb(230,244,255)),'bigclock':bigclock,'skygear':skygear,'salvmeteor':meteor,'salvfang':fang,'otherworld':otherworld,'accretion':accretion}
ALL=PROPS
