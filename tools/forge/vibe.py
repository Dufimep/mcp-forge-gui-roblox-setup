"""What makes every realm a place of its own: a gate, an edge (thirteen long), a set for the ground and one great thing to look at.
gate_x: twenty wide inside, the way through is clear up to nineteen. Base at y 0, front -z; gates are seen from both sides."""
from farland import *
from land import foxstatue
def small(c,r,col,seed,sq=(1,1,1),jag=.24): return rock(r,col,seed,22,sq=sq,jag=jag).move(*c)
def arc(a0,a1,n,r,c=(0,0,0),sq=1): return [(c[0]+math.sin(a)*r,c[1]+math.cos(a)*r*sq,c[2]) for a in np.linspace(math.radians(a0),math.radians(a1),n)]
def bar(a,b,r,col,sides=6,**k): return loft([a,b],[r,r],col,sides=sides,per=1,**k)
def orb(r,col,n=10): return lathe([(0,r),(r*.72,r*.7),(r,0),(r*.72,-r*.7),(0,-r)],col,n,sharp=50)
def fires(b,at,s,col=rgb(255,150,60),n=3): # tongues of fire: one tall, smaller ones leaning away
    for i,q in enumerate([0]+[x for x in np.linspace(-1,1,2*(n//2)) ] if n>1 else [0]): b.glow(col if i else light(col,.35),flame([(at[0]+q*.55*s,at[1],at[2]+.2*abs(q)),(at[0]+q*1.15*s,at[1]+.9*s,at[2]),(at[0]+q*1.0*s,at[1]+(2.0 if i else 2.4)*s,at[2]),(at[0]+(q*1.7+.25)*s,at[1]+(2.7 if i else 4.4)*s,at[2]+.1)],(.42 if i else .62)*s,col if i else light(col,.35),per=4,flat=.6))
def dense(p,m=2.6): # more loops along long faces, so the shade of the corners stays in the corners
    V=[];F=[];K=[];at={};c=p.C.mean(0)
    def put(v):
        k=tuple(np.round(v,3))
        if k not in at: at[k]=len(V);V.append(tuple(float(x) for x in v))
        return at[k]
    for f,kk in zip(p.F,p.K):
        q=[np.array(p.V[i]) for i in f]
        if len(f)!=4: F.append(tuple(put(v) for v in q));K.append(kk);continue
        a,b_=max(np.linalg.norm(q[1]-q[0]),np.linalg.norm(q[2]-q[3])),max(np.linalg.norm(q[2]-q[1]),np.linalg.norm(q[3]-q[0]));nu,nv=max(1,int(a/m+.5)),max(1,int(b_/m+.5))
        g=[[put((q[0]*(1-u)+q[1]*u)*(1-v)+(q[3]*(1-u)+q[2]*u)*v) for v in np.linspace(0,1,nv+1)] for u in np.linspace(0,1,nu+1)]
        for i in range(nu):
            for j in range(nv): F.append((g[i][j],g[i+1][j],g[i+1][j+1],g[i][j+1]));K.append(kk)
    n=Piece(V,F,tuple(c),p.mat,p.sharp);n.K=np.array(K);return n
def disk(r,y,col,n=16,rings=4,mat='solid'): return lathe([(r,y-.14)]+[(r*(1-k/rings),y) for k in range(rings)]+[(0,y)],col,n,mat=mat,sharp=20)
def orbat(f,b,k,p,*ps): s=Pen(f,f.joint(k,p,'Body'));return s
def ropeline(a,b,sag,r,col,n=7): a,b=np.array(a,float),np.array(b,float);return loft([a+(b-a)*t-np.array([0,sag*4*t*(1-t),0]) for t in np.linspace(0,1,n)],[r,r],col,sides=5,per=1)
def cane(x,z,h,r,col,lean=0,seed=0): # one pole of bamboo with its knots
    P=[loft([(x,-.4,z),(x+lean*.5,h*.5,z),(x+lean,h,z)],[r,r*.94,r*.86],col,sides=8,per=2,tip=light(col,.2))]
    for k in range(1,int(h/3)): y=k*3+seed%3*.5;P.append(lathe([(r*.98,.14),(r*1.16,0),(r*.98,-.14)],light(col,.25),8).move(x+lean*y/h,y,z))
    return P
JADE,JADE2=rgb(96,168,84),rgb(190,214,110)
# --- bamboo ------------------------------------------------------------------------------------------------------------------
def gate_bamboo():
    f=kit('gate_bamboo');b=Pen(f);C=[JADE,mix(JADE,JADE2,.5),dark(JADE,.12)];T=rgb(206,176,110)
    for s in(-1,1):
        for i,(x,z,h) in enumerate(((10.6,0,25),(11.9,.9,22),(11.7,-1.0,23.5),(12.9,0,19.5))): b(*cane(s*x,z,h,.72,C[i%3],s*.3,i))
        b(*[rope((s*11.7,y,0),2.1,1.8,.34,T,16,8) for y in(4.4,5.0,13.4,14.0)])
    b(*[p for z in(-.8,.8) for p in(loft([(-15.5,20.2,z),(0,19.8,z),(15.5,20.6,z)],[.6,.6,.6],C[1],sides=8,per=3),)],loft([(-14,22.6,0),(0,22.4,0),(14,23,0)],[.55]*3,C[0],sides=8,per=3))
    for s in(-1,1): b(sheet(lambda u,v,s=s:((u-.5)*27*(1-.06*v),25.6-4.6*(1-v)**1.4*1.0+.5*abs(2*u-1)**3*2,s*(.2+4.0*(1-v))),14,3,.55,T,sharp=20,rim=.8))
    b(loft([(-13,26.2,0),(0,25.6,0),(13,26.2,0)],[.7]*3,dark(T,.3),sides=6,per=3),*[shard((x,20.4,z),(x+math.cos(x*3)*2.2,22.4+math.sin(x*5),z*2.4),.34,JADE2 if i%2 else JADE) for i,(x,z) in enumerate([(-9,1.4),(-6,-1.4),(-2.4,1.3),(2,-1.4),(5.6,1.4),(9,-1.3)])])
    hang(b,(-6.5,16.6,0),1.1);hang(b,(6.5,16.6,0),1.1);return f
def edge_bamboo():
    f=kit('edge_bamboo');b=Pen(f);T=rgb(206,176,110);b(*[p for i,x in enumerate(np.linspace(-6,6,9)) for p in cane(x,0,2.5+.7*(i%2)+.2*(i%3),.30,JADE if i%2 else mix(JADE,JADE2,.45),0,i)[:1]],*[bar((-6.6,y,-.36),(6.6,y,-.36),.2,JADE2) for y in(.9,2.0)],*[rope((x,y,-.1),.42,.5,.1,T,8,4) for x,y in((-6,2.0),(0,2.0),(6,2.0))]);return f
def rocks_bamboo():
    f=kit('rocks_bamboo');b=Pen(f);M_=rgb(120,188,90);b(rock(2.4,STONE,3,sq=(1.05,.85,.9),jag=.22).move(0,1.0,0),rock(1.8,M_,11,sq=(1.05,.3,.9),jag=.2).move(.1,2.5,0),*[p for i,(x,z,h,l) in enumerate(((2.6,.4,9,.6),(3.2,-.6,7,1.0),(-2.7,.6,6,-.8))) for p in cane(x,z,h,.3,JADE,l,i)]);s=crown(f,(0,4,0))
    for (x,y,z) in((3.2,8.8,.4),(4.2,6.8,-.6),(-3.5,5.9,.6)): s(*[shard((x,y,z),(x+math.cos(a)*2.1,y+.9*math.sin(a*2),z+math.sin(a)*2.1),.3,JADE2 if k%2 else JADE) for k,a in enumerate(np.arange(5)*1.26)])
    b(*[shard((-1.6,.1,-2),(-1.6+math.cos(a)*1.9,1.7,-2+math.sin(a)*1.9),.26,JADE,JADE2) for a in np.arange(7)*.9]);return f
def big_bamboo(): # a water mill
    f=kit('big_bamboo');b=Pen(f);b(base(5.6,1.4,STONE,10),dense(block(7.4,8,6.6,IVORY,.96),1.6).move(0,5.4,0),*[block(.7,8.6,.7,TIMBER,bev=.06).move(x,5.6,z) for x in(-3.7,3.7) for z in(-3.3,3.3)],*[block(8,.6,.5,TIMBER,bev=.05).move(0,y,-3.4) for y in(1.8,5.4,9.2)],*roof(12,10.5,4.6,9.4,rgb(86,140,96),rgb(48,84,64)));shoji(b,0,3.7,-3.5,3,4,3,3)
    s=Pen(f,f.joint('Gear1',(6.6,5.2,0),'Body'));W=[p.rot(0,90,0).move(6.6,5.2,0) for p in [q for r in(4.6,3.4) for q in halo((0,0,0),r,TIMBER,rays=0,mat='solid',inner=.12)]+[block(.4,9.6,.4,TIMBER,bev=.04).rot(0,0,a) for a in(0,45,90,135)]+[block(1.5,.3,2.6,dark(TIMBER,.2),bev=.05).move(0,4.7,0).rot(0,0,a) for a in range(0,360,45)]];s(*W);b(bar((3,5.2,0),(8.4,5.2,0),.4,TIMBER));return f
# --- ember -------------------------------------------------------------------------------------------------------------------
OBS,LAVA=rgb(66,50,60),rgb(255,124,40)
def gate_ember():
    f=kit('gate_ember');b=Pen(f)
    for s in(-1,1):
        b(horn([(s*12.4,-1,0),(s*13.6,8,0),(s*12.0,17,0),(s*6.4,24,0),(s*.6,27.4,0)],[3.0,2.6,2.0,1.2,.05],OBS,sides=7,tip=rgb(130,70,60)),horn([(s*14,6,.4),(s*17.4,11,.6),(s*18.4,17.6,0)],[1.5,1.0,.05],OBS,sides=6,tip=LAVA),horn([(s*12.6,15,0),(s*15.4,20,0),(s*14.8,25,0)],[1.2,.8,.04],OBS,sides=6,tip=LAVA),lump((s*13.4,.8,1.2),3.0,dark(OBS,.2),5,(1.2,.8,1.1)),lump((s*11.2,.4,-2.0),2.0,OBS,8,(1.1,.7,1)))
        b.glow(LAVA,*[loft([(s*(12.4+1.0*math.sin(k*2+t*3)),2+k*4.4+t*4.2,q*(2.62-.42*k)) for t in(0,.3,.6,1)],[.05,.24,.2,.03],LAVA,sides=4,per=2) for k in range(3) for q in(-1,1)])
        b(lathe([(.7,0),(.9,1.2),(1.9,2.0),(1.9,2.6),(0,2.2)],rgb(120,84,70),9).move(s*9.7,0,-3.2));fires(b,(s*9.7,2.4,-3.2),.9)
    return f
def edge_ember():
    f=kit('edge_ember');b=Pen(f);b(*[small((x,.7+.4*(i%2),0),1.35+.25*(i%3),OBS if i%2 else dark(rgb(120,84,84),.1),i+4,(1.0,1.1+.35*(i%2),.8),.3) for i,x in enumerate(np.linspace(-5.8,5.8,7))]);b.glow(LAVA,*[shard((x,.0,-.7),(x+.3,2.0,-.8),.22,LAVA,rgb(255,220,120)) for x in(-4.8,-.9,2.9)]);return f
def rocks_ember():
    f=kit('rocks_ember');b=Pen(f);b(*[lathe([(r,0),(r*.96,h),(0,h+.12)],[OBS,rgb(98,74,82)][i%2],6,sharp=10,a0=i).move(x,-.2,z) for i,(x,z,r,h) in enumerate(((0,0,1.3,5.2),(1.9,.7,1.1,3.6),(-1.8,.5,1.1,4.2),(.7,-1.8,1.0,2.5),(-1.1,-1.7,1.0,1.7),(3.4,-.6,.9,1.6),(-3.3,-.5,.9,2.4)))]);b.glow(LAVA,lathe([(4.6,.05),(3.2,.22),(0,.3)],LAVA,11,wave=lambda a,y:1+.2*math.cos(a*3+1)),t=.1);return f
def big_ember(): # a small mountain of fire
    f=kit('big_ember');b=Pen(f);b(lathe([(11,-.4),(9.0,3),(6.4,8),(4.6,13),(3.6,16.4),(2.4,16.0),(0,14.6)],OBS,13,sharp=14,wave=lambda a,y:1+.12*math.cos(a*5+y*.3)+.05*math.cos(a*11)).shade(1,.8,1.25),*[lump((math.cos(a)*9.6,.6,math.sin(a)*9.6),2.2,dark(OBS,.1),i,(1.1,.8,1)) for i,a in enumerate(np.arange(7)*.9)]);b.glow(LAVA,lathe([(3.0,15.4),(0,15.7)],LAVA,11),*[loft([(math.sin(a)*3.0,16.1,-math.cos(a)*3.0),(math.sin(a+.1)*4.9,12.6,-math.cos(a+.1)*4.9),(math.sin(a-.1)*6.9,8,-math.cos(a-.1)*6.9),(math.sin(a+.12)*9.6,2.6,-math.cos(a+.12)*9.6),(math.sin(a)*11.4,.1,-math.cos(a)*11.4)],[(.8,.35),(.6,.3),(.9,.3),(.7,.3),(1.6,.1)],LAVA,sides=5,per=3) for a in(-.5,.55,2.0,3.6)]);fires(b,(0,15.4,0),1.5,rgb(255,176,80),4);return f
# --- storm -------------------------------------------------------------------------------------------------------------------
DRIFT,SEA=rgb(150,122,98),rgb(70,120,190)
def gate_storm():
    f=kit('gate_storm');b=Pen(f);R_=rgb(222,206,168)
    for s in(-1,1):
        b(loft([(s*11.4,-1,0),(s*11.2,12,0),(s*11.6,27,0)],[1.1,.95,.6],DRIFT,sides=9,per=3),*[rope((s*11.3,y,0),1.25,1.25,.2,R_,12,6) for y in(3,3.5,18.8,19.3)],*[lathe([(1.35,.3),(1.5,.1),(1.5,-.3),(1.2,-.4)],rgb(206,170,90),10).move(s*11.4,y,0) for y in(1.6,21)],lump((s*12.4,.4,1.6),2.4,rgb(118,130,154),6,(1.2,.7,1)),lump((s*10.4,.2,-2.0),1.6,rgb(150,160,182),9,(1.1,.7,1)))
        s_=Pen(f,f.joint(f'Orb{1 if s<0 else 2}',(s*11.6,29,0),'Body'));s_.glow(rgb(150,220,255),orb(1.1,rgb(150,220,255)).move(s*11.6,29,0));b(*[horn([(s*11.6+math.cos(a)*.6,26.6,math.sin(a)*.6),(s*11.6+math.cos(a)*1.7,28.4,math.sin(a)*1.7),(s*11.6+math.cos(a)*1.2,30.4,math.sin(a)*1.2)],.2,rgb(206,170,90)) for a in(0,2.1,4.2)])
    b(loft([(-15,20.4,0),(0,21.2,0),(15,20.4,0)],[.6,.8,.6],DRIFT,sides=8,per=3),*[ropeline((s*15,20.4,0),(s*12.6,.6,z),-.4,.13,R_) for s in(-1,1) for z in(-4,4)],ropeline((-11.5,26,0),(11.5,26,0),2.6,.16,R_,9))
    w=crown(f,(0,21,0));w(sheet(lambda u,v:((u-.5)*21*(1-.06*v),20.6-(3.0+1.3*math.sin(u*pi)+.5*math.cos(u*17))*v,-.7-1.1*math.sin(v*pi)*math.sin(u*pi)),12,4,.16,rgb(236,240,248)),sheet(lambda u,v:((u-.5)*21*(1-.06*v),19.2-(.5)*v-1.0*math.sin(u*pi)*.4,-1.35-.4*math.sin(u*pi)),12,1,.14,SEA));return f
def edge_storm():
    f=kit('edge_storm');b=Pen(f);b(*[loft([(x,-.4,0),(x+.1,3.0+.4*(i%2),0)],[.52,.44],DRIFT,sides=8,per=1,tip=light(DRIFT,.2)) for i,x in enumerate((-6,-2,2,6))],*[ropeline((x,y,0),(x+4,y,0),.7,.17,rgb(222,206,168),5) for x in(-6,-2,2) for y in(2.7,1.5)],small((-4.2,.2,.3),.9,rgb(118,130,154),3,(1.2,.7,1)),small((4.1,.2,-.2),.8,rgb(150,160,182),4,(1.2,.7,1)));return f
def rocks_storm(): # what the sea gave back: an anchor, a barrel, a crate
    f=kit('rocks_storm');b=Pen(f);I=rgb(96,104,130);b(lump((0,.5,.8),2.4,rgb(118,130,154),3,(1.3,.6,1)),*[p.rot(12,0,-18).move(-.6,.6,0) for p in(bar((0,0,0),(0,6.4,0),.36,I),bar((-1.6,5.2,0),(1.6,5.2,0),.26,I),loft([(-2.7,2.2,0),(-2.0,.5,0),(0,-.2,0),(2.0,.5,0),(2.7,2.2,0)],[.1,.4,.5,.4,.1],I,sides=6,per=3),*halo((0,7.1,0),.7,I,rays=0,mat='solid',inner=.2))],lathe([(.9,0),(1.2,.9),(1.25,1.4),(1.2,1.9),(.9,2.8),(0,2.8)],DRIFT,12).move(3.0,0,-.6),*[lathe([(1.2,.12),(1.32,0),(1.2,-.12)],I,12).move(3.0,y,-.6) for y in(.8,2.0)],block(2.4,2.2,2.4,rgb(176,140,102),bev=.1).rot(0,24,0).move(-3.2,1.1,-1.4));return f
def big_storm(): # a wreck on the rocks
    f=kit('big_storm');b=Pen(f);H=lambda u,v:((u-.5)*22,1.2+7*v**1.2+3.4*abs(2*u-1)**2.6*(.4+v),(-1)*(.3+3.6*v**.6)*(1-abs(2*u-1)**2.4)*1.0)
    L=[sheet(H,12,4,.5,DRIFT,sharp=22),sheet(lambda u,v:(lambda p:(p[0],p[1],-p[2]))(H(1-u,v)),12,4,.5,dark(DRIFT,.12),sharp=22),*[loft([H(u,0),H(u,.5),H(u,1.0),(H(u,1)[0],H(u,1)[1]+1.4,H(u,1)[2])],[.34]*4,dark(DRIFT,.25),sides=5,per=2) for u in(.16,.3,.44,.58,.72,.86)],loft([(-11.4,11.6,0),(-14.2,14.4,0),(-15.4,17.6,0)],[.9,.7,.2],rgb(206,170,90),sides=7),loft([(1,5,0),(1.6,16,.3),(2.4,24,.5)],[.8,.62,.4],DRIFT,sides=8,per=2),bar((-4.6,18.6,.3),(8.2,17.6,.3),.36,DRIFT)]
    b(*[p.rot(-14,0,9).move(0,.4,0) for p in L],*[lump((x,.4,z),r,rgb(118,130,154),i,(1.2,.8,1)) for i,(x,z,r) in enumerate(((-9,3,3.2),(8,3.4,3.6),(0,-4.6,2.8),(11,-2,2.4),(-6,-4,2.2)))]);w=crown(f,(-1,18,0));w(*[p.rot(-14,0,9).move(0,.4,0) for p in(sheet(lambda u,v:(-4.0+11.6*u,18.0-u*.9-(6.4+2.2*math.cos(u*9))*v,-.4-1.6*math.sin(v*pi)),10,4,.16,rgb(230,236,246)),)]);return f
# --- moon --------------------------------------------------------------------------------------------------------------------
PALE,VIO=rgb(226,216,244),rgb(108,84,168)
def gate_moon(): # the round gate of a moon garden
    f=kit('gate_moon');b=Pen(f);n=30;R0,R1=13.0,16.0;cy=9.6
    P=[]
    for i in range(n):
        a0,a1=i/n*2*pi,(i+1)/n*2*pi
        if cy+math.cos((a0+a1)/2)*R0<-1.4: continue
        P.append(slab([(math.sin(a)*r,math.cos(a)*r) for a,r in((a0,R0),(a1,R0),(a1,R1),(a0,R1))][::-1],2.6+.5*(i%2),PALE if i%2 else mix(PALE,VIO,.22)).bevel(.12).move(0,cy,0))
    b(*P,*[rock(2.4,VIO,i,sq=(1.4,.7,1.1)).move(s*13.4,.4,0) for i,s in enumerate((-1,1))]);Y=rgb(255,240,190)
    s=Pen(f,f.joint('Orb1',(0,29.6,0),'Body'));s.glow(Y,slab(arc(150,390,14,3.4)[0:0]+[(x,y) for x,y,_ in arc(35,325,18,3.4)]+[(x,y) for x,y,_ in arc(312,48,14,2.75,(0,.9,0))],.9,Y).move(0,29.6,0))
    b.glow(rgb(206,170,255),*[slab([(0,-.7),(.42,0),(0,.7),(-.42,0)],3.4,rgb(206,170,255)).rot(0,0,-math.degrees(a)).move(math.sin(a)*14.5,cy+math.cos(a)*14.5,0) for a in np.radians([-96,-64,-32,0,32,64,96])]);w=crown(f,(0,21,0))
    w(*[slab([(-.5,0),(.5,0),(.5,-2.2),(-.5,-2.2)],.08,rgb(250,246,255)).move(x,y,0) for x,y in((-4.2,21.8),(-1.4,22.6),(1.4,22.6),(4.2,21.8))]);return f
def edge_moon():
    f=kit('edge_moon');b=Pen(f);b(block(13,1.9,1.0,PALE,bev=.06).move(0,.95,0),sheet(lambda u,v:((u-.5)*13.4,2.75-.9*abs(2*v-1)**1.4,(v-.5)*2.0),6,4,.28,VIO,sharp=18),*[bar((x,2.4,-1.0),(x,2.9,0),.13,light(VIO,.2),5) for x in np.linspace(-6,6,7)]);b.glow(rgb(255,240,190),*[slab(ring(12)*[.5,.5],1.12,rgb(255,240,190)).move(x,1.0,0) for x in(-4,0,4)],t=.15);return f
def rocks_moon():
    f=kit('rocks_moon');b=Pen(f);b(lump((.6,.7,.4),2.1,VIO,4,(1.2,.8,1)),lathe([(1.0,0),(.7,.4),(.5,2.2),(1.2,2.7),(1.2,3.0),(.7,3.1)],PALE,8).move(-2.2,0,-.6),*hip(3.6,1.5,4.3,VIO,dark(VIO,.3),.4,1.6,4,.1)[:1]);b.P=None;f.P[-1]['p'].move(-2.2,0,-.6);b.glow(rgb(255,226,170),lathe([(.7,0),(.8,.6),(.7,1.2)],rgb(255,226,170),8).move(-2.2,3.1,-.6));s=crown(f,(1,0,0));s(*[loft([(x,-.2,z),(x+.2,2.2,z),(x+.9,3.4,z)],[.09,.08,.05],rgb(70,96,120),sides=4,per=2) for x,z in((2.2,-1.6),(3.0,-.8),(1.4,-2.2))],*[shard((x,3.4,z),(x+math.cos(a)*1.1,3.2+.5*math.sin(a),z+math.sin(a)*.5),.3,rgb(226,200,255),WHITE) for x,z in((3.1,-1.6),(3.9,-.8),(2.3,-2.2)) for a in np.arange(6)*1.05]);return f
def big_moon(): # the white fox that waits for the moon
    f=kit('big_moon');b=Pen(f);b(base(7,2.2,VIO,10),lathe([(5.4,0),(5.2,1.0),(0,1.0)],PALE,10).move(0,2.2,0));W=rgb(244,238,252);c=Clay().ball((0,8.2,1.4),(3.2,4.6,3.4)).limb((0,11,.2),(0,15,-1.4),2.0,1.5,k=1).ball((0,16.6,-2.0),(2.2,1.9,2.3),k=.8).limb((0,16.2,-3.4),(0,15.6,-5.4),1.0,.45,k=.6).limb((1.4,9,-1.6),(1.5,3.6,-2.6),1.1,.8,k=.8).limb((-1.4,9,-1.6),(-1.5,3.6,-2.6),1.1,.8,k=.8).ball((2.5,4.6,1.0),(1.6,1.6,2.8),k=.7).ball((-2.5,4.6,1.0),(1.6,1.6,2.8),k=.7)
    b(c.mesh(1300,64,W),*both(shard((1.2,17.4,-1.8),(2.4,21.4,-1.6),1.0,W,rgb(255,190,214),flat=.4)));s=crown(f,(0,4,4));s(*[loft([(0,4.4,3.6),(x*.5,6.5,6.6),(x,12+3*math.cos(x*.3),7.0),(x*1.35,17+3*math.cos(x*.3),5.4)],[(.6,.6),(1.4,1.0),(1.7,1.1),(.05,.05)],W,sides=8,per=4,tip=rgb(200,160,255)) for x in(-8,-4.2,0,4.2,8)]);Y=rgb(255,240,190);b.glow(rgb(190,120,255),*both(shard((.7,17.0,-3.9),(1.7,17.5,-3.3),.24,rgb(190,120,255))));o=Pen(f,f.joint('Orb1',(0,25.6,-1),'Body'));o.glow(Y,orb(1.7,Y,14).move(0,25.6,-1));return f
# --- celestial ---------------------------------------------------------------------------------------------------------------
MARB=rgb(252,246,236)
def column(x,z,h,r,col=MARB,trim=GOLD,flute=12): return [lathe([(r*1.5,0),(r*1.5,.8),(r*1.15,1.3),(r,1.6),(r*.99,3.4),(r*.95,h*.5),(r*.90,h-4),(r*.88,h-2),(r*1.1,h-1.7),(r*1.5,h-.9),(r*1.5,h)],col,flute*2,wave=lambda a,y:1-.045*(math.cos(a*flute)>.2),sharp=30).move(x,0,z),lathe([(r*.95,.2),(r*1.2,0),(r*.95,-.25)],trim,16).move(x,h-2.1,z),lathe([(r*1.05,.2),(r*1.3,0),(r*1.05,-.25)],trim,16).move(x,1.8,z)]
def wing(x,y,s,L=9,col=WHITE,n=7): return [feather(L*(1-.09*k),1.0-.05*k,col if k%2 else mix(col,(1,.9,.7),.4),GOLD if k==0 else None).scale(s,1,1).rot(0,0,-s*(18+15*k)).move(x,y-.35*k,.12*k) for k in range(n)]
def gate_celestial():
    f=kit('gate_celestial');b=Pen(f);b(*[p for s in(-1,1) for x,z in((11.4,0),(14.6,0)) for p in column(s*x,z,20 if x<12 else 15,1.15 if x<12 else .85)],slab([(-14,0),(14,0),(14.4,1.6),(-14.4,1.6)],3.2,MARB).bevel(.2).move(0,20,0),slab([(-13,0),(13,0),(13,.5),(-13,.5)],3.6,GOLD).move(0,21.6,0),slab([(-9,0),(9,0),(0,4.6)],2.4,MARB).bevel(.15).move(0,22.1,0),*[p for s in(-1,1) for p in wing(s*8.6,23.4,s)]);Y=rgb(255,226,130);s=Pen(f,f.joint('Sun',(0,29.6,0),'Body'));s.glow(Y,*halo((0,29.6,0),3.0,Y,rays=16,ray=1.6,w=.3));b.glow(Y,slab([(0,-1.1),(.8,0),(0,1.1),(-.8,0)],2.8,Y).move(0,23.8,0));return f
def edge_celestial():
    f=kit('edge_celestial');b=Pen(f);b(block(13,.6,1.1,MARB,bev=.06).move(0,.3,0),block(13,.45,1.2,GOLD,bev=.06).move(0,2.75,0),*[lathe([(.34,0),(.2,.4),(.42,1.0),(.2,1.7),(.32,2.0)],MARB,8).move(x,.6,0) for x in np.linspace(-5.4,5.4,7)],*[block(.95,3.0,1.2,MARB,bev=.08).move(x,1.5,0) for x in(-6.2,6.2)],*[orb(.5,GOLD,8).move(x,3.4,0) for x in(-6.2,6.2)]);return f
def rocks_celestial():
    f=kit('rocks_celestial');b=Pen(f);b(*[p.rot(0,0,8) for p in column(0,0,6.4,.95)[:1]],*[p.rot(0,20,92).move(3.4,1.0,-1.4) for p in(lathe([(.95,-2),(.9,2)],MARB,20,wave=lambda a,y:1-.05*(math.cos(a*10)>.2)),)],lump((-2.0,.4,-.8),1.2,MARB,4,(1.2,.7,1)),lathe([(1.1,0),(1.4,.5),(1.0,1.5),(1.3,2.2),(1.0,2.2)],GOLD,12).move(-3.4,0,.6));s=crown(f,(-3.4,2,0));s(*bush((-3.4,2.9,.6),1.2,rgb(255,214,120),WHITE,12,3));return f
def big_celestial(): # the bell that only heaven rings
    f=kit('big_celestial');b=Pen(f);b(base(8,1.6,MARB,12),*[p for x in(-5,5) for z in(-3.4,3.4) for p in column(x,z,14,.7)],*[p.move(0,1.4,0) for p in hip(15,6,14.2,rgb(255,206,110),GOLD,1.6)],orb(.9,GOLD).move(0,22.2,0),*[p for s in(-1,1) for p in wing(s*5.6,14.6,s,6.4,n=5)]);s=Pen(f,f.joint('Lamp1',(0,14.4,0),'Body'));s(lathe([(0,0),(1.0,-.2),(1.7,-1.2),(1.9,-3.8),(2.5,-5.4),(2.2,-5.5),(0,-3)],GOLD,18).move(0,13.6,0),lathe([(1.95,.2),(2.1,0),(1.95,-.2)],rgb(255,240,190),18).move(0,10.6,0),orb(.5,WHITE).move(0,7.9,0));return f
# --- frost -------------------------------------------------------------------------------------------------------------------
SNOW,FUR=rgb(244,250,255),rgb(128,98,84)
def gate_frost(): # two tusks of a beast nobody has seen
    f=kit('gate_frost');b=Pen(f);W=rgb(248,240,222)
    for s in(-1,1): b(horn([(s*11,-1,0),(s*15.4,7,0),(s*14.6,16,0),(s*8.4,23,0),(s*1.6,25.4,0)],[2.3,2.1,1.6,1.0,.05],W,sides=10,tip=rgb(190,226,255)),*[lathe([(q*1.25,.5),(q*1.36,0),(q*1.25,-.5)],rgb(110,150,196) if i%2 else FUR,10).rot(0,0,-s*t).move(s*x,y,0) for i,(x,y,q,t) in enumerate(((14.6,5.2,1.75,24),(15.0,6.4,1.7,18),(14.4,16.0,1.32,-24),(13.8,17.2,1.24,-30)))],lump((s*12.2,.6,.6),3.2,SNOW,6,(1.5,.7,1.2)),*[crystal((s*(13.4+dx),0,dz),(s*(15.4+dx*1.7),h,dz*1.7),.9,ICE,ICE2,6,i) for i,(dx,dz,h) in enumerate(((0,-2,7),(1.8,.6,9),(-1.2,2,5.6)))])
    b(ropeline((-12.6,18,0),(12.6,18,0),-3.6,.34,FUR,9));w=crown(f,(0,21,0));w(*[lathe([(.22*q,.1),(.32*q,-.3),(0,-2.6*q)],ICE2,6,sharp=8).move(x,21.4-.027*x*x,0) for x,q in zip(np.linspace(-9,9,11),[1,.7,1.3,.8,1.2,1.5,.9,1.3,.7,1.1,.8])]);return f
def edge_frost():
    f=kit('edge_frost');b=Pen(f);b(*[small((x,.4,0),1.7,SNOW,i,(1.25,.62,.8),.1) for i,x in enumerate(np.linspace(-5.4,5.4,5))],*[crystal((x,.4,0),(x+l,h,.1),.42,ICE,ICE2,5,i) for i,(x,l,h) in enumerate(((-4.4,-.5,3.4),(-3.5,.3,2.4),(.2,.2,3.8),(1.1,.7,2.6),(4.6,.5,3.2)))]);return f
def rocks_frost():
    f=kit('rocks_frost');b=Pen(f);b(lump((0,1.2,0),2.4,rgb(134,156,190),3,(1.1,.9,1)),lump((.1,2.6,0),2.0,SNOW,8,(1.15,.42,1.05),.1),lump((2.8,.3,-1),1.6,SNOW,5,(1.3,.5,1),.1),*[crystal((x,0,z),(x+a,h,z+c),r,ICE,ICE2,6,i) for i,(x,z,a,c,h,r) in enumerate(((-2.6,.2,-1.0,0,5.0,.6),(-3.3,-.8,-1.2,-.5,3.2,.45),(-1.9,-1.8,-.2,-1.0,3.6,.5),(2.4,1.4,.8,.7,4.0,.5)))]);return f
def big_frost(): # a frozen fall between two cliffs
    f=kit('big_frost');b=Pen(f);R_=rgb(120,146,186);b(*[lump((s*(6.2-.3*k),1.5+4.2*k,1.4+.5*k),4.4-.5*k,R_ if k%2 else dark(R_,.14),k*2+(s>0),(1,1,.9),.24) for s in(-1,1) for k in range(4)],lump((0,9,4.4),6.4,dark(R_,.12),9,(1.2,1.5,.7),.2),*[lump((s*5.0,17.2,2.4),3.4,SNOW,11+s,(1.3,.42,1.2),.1) for s in(-1,1)],lump((0,17.6,4),4.4,SNOW,15,(1.3,.36,1),.1),lump((0,.2,-3.4),5.0,SNOW,18,(1.4,.3,.9),.1));b.glow(ICE2,*[loft([(x,16.8,1.4),(x*1.03,15.4,-.4-.3*(i%2)),(x*1.08,8,-1.0-.5*(i%3)*.6),(x*1.2,.2,-1.8-.5*(i%2))],[(.7,.5),(.95,.6),(.85,.55),(1.1,.6)],ICE2,sides=6,per=3) for i,x in enumerate(np.linspace(-3.6,3.6,6))],t=.3);b(*[lathe([(.4,0),(.3,-1),(0,-4.2-1.3*(i%3))],ICE,6,sharp=8).move(x,14.4,-1.3) for i,x in enumerate((-4.6,-2.6,-.9,1.4,3.1,4.8))]);return f
# --- abyss -------------------------------------------------------------------------------------------------------------------
CORAL,TEAL=rgb(255,132,128),rgb(110,240,222)
def coralbush(b,at,s,col,seed=1):
    def grow(p,d,L,r,n,sd):
        rn=random.Random(sd);q=p+d*L;b(loft([p,(p+q)/2,q],[r,r*.86,r*.7],col,sides=6,per=1,tip=light(col,.35)))
        if n: 
            for k in range(2): a=rn.uniform(0,6.28);e=d+np.array([math.cos(a),0,math.sin(a)])*.8;grow(q-d*.1*s,e/np.linalg.norm(e),L*.76,r*.7,n-1,sd*5+k)
    for k in range(3): a=seed+k*2.1;d=np.array([math.cos(a)*.5,1,math.sin(a)*.5]);grow(np.array(at,float),d/np.linalg.norm(d),1.7*s,.36*s,2,seed*3+k)
def shell(at,s,col,n=9): return [loft([(0,0,0),(math.sin(a)*3.4*s,math.cos(a)*3.2*s,-.7*s),(math.sin(a)*4.6*s,math.cos(a)*4.4*s,0)],[(.2*s,.2*s),(.75*s,.4*s),(.82*s,.3*s)],col if k%2 else light(col,.4),sides=6,per=3,up=(0,0,1)).move(*at) for k,a in enumerate(np.linspace(-1.25,1.25,n))]
def gate_abyss():
    f=kit('gate_abyss');b=Pen(f);S1=rgb(126,166,180)
    for s in(-1,1):
        b(*column(s*11.6,0,19 if s<0 else 20,1.35,S1,rgb(214,186,120)),lump((s*12.6,.6,1.4),2.6,rgb(76,104,132),5,(1.3,.8,1)));coralbush(b,(s*13.6,1,-1.4),1.3,CORAL,2+s);coralbush(b,(s*11,1,2.6),1.0,rgb(206,120,230),5+s);b(*[loft([(s*(10+k*.5),0,2-k),(s*(10.6+k*.5),4,2.3-k),(s*(9.8+k*.5),8,1.8-k),(s*(10.5+k*.5),12-k,2-k)],[(.5,.1),(.66,.1),(.5,.09),(.03,.03)],rgb(54,150,122),sides=4,per=3,tip=rgb(150,226,140)) for k in range(2)])
    b(dense(block(27,2.2,3.4,S1,bev=0),2.6).move(-.5,20.7,0),*shell((0,21.6,-.6),1.35,rgb(255,190,206)),*[p.rot(0,180,0) for p in shell((0,21.6,-.6),1.35,rgb(255,190,206))]);o=Pen(f,f.joint('Orb1',(0,23.2,0),'Body'));o.glow(TEAL,orb(1.5,TEAL,12).move(0,23.2,-1.9),orb(1.5,TEAL,12).move(0,23.2,1.9));return f
def edge_abyss():
    f=kit('edge_abyss');b=Pen(f);b(*[small((x,.5,0),1.5+.2*(i%2),rgb(76,112,136) if i%2 else rgb(104,140,158),i+2,(1.2,.75,.8)) for i,x in enumerate(np.linspace(-5.4,5.4,5))],*[loft([(x,0,z),(x+.4,1.8,z),(x-.2,3.6+.5*(i%2),z)],[(.34,.08),(.42,.08),(.02,.02)],rgb(54,150,122),sides=4,per=2,tip=rgb(150,226,140)) for i,(x,z) in enumerate(((-6,-.4),(-5.4,.3),(1.2,-.5),(1.9,.2)))],*[loft([(4,.9,0),(4+math.cos(a)*.7,2.2,math.sin(a)*.5),(4+math.cos(a)*1.4,3.2,math.sin(a)*.8)],[.3,.24,.2],CORAL,sides=5,per=1,tip=light(CORAL,.4)) for a in(.2,1.7,3.2,4.7)]);b.glow(TEAL,orb(.3,TEAL,6).move(-2.2,1.6,-.7),orb(.22,TEAL,6).move(-1.4,1.3,-.8));return f
def rocks_abyss(): # a clam that keeps a light
    f=kit('rocks_abyss');b=Pen(f);C=rgb(190,170,226);b(*[p.rot(-68,0,0).move(0,.7,1.3) for p in shell((0,0,0),.72,C)],*[p.rot(-16,0,0).move(0,.9,1.5) for p in shell((0,0,0),.72,C)],lump((3.2,.5,.6),1.5,rgb(76,112,136),4,(1.2,.8,1)));b.glow(TEAL,orb(.85,rgb(214,255,250),12).move(0,1.7,-.2));coralbush(b,(3.4,.8,.4),.9,CORAL,4);coralbush(b,(-3.2,0,.4),.8,rgb(255,176,110),7);return f
def big_abyss(): # something large holds a sunken bell tower
    f=kit('big_abyss');b=Pen(f);S1=rgb(126,166,180);T,U=rgb(150,84,160),rgb(255,190,200);b(*[p.rot(0,0,-9) for p in(lathe([(4.6,0),(4.2,1),(3.8,1.4),(3.5,13),(4.2,13.6),(4.2,14.6),(0,14.6)],S1,10,sharp=20),*[block(.9,5,.9,S1).move(math.cos(a)*3.2,17,math.sin(a)*3.2) for a in np.arange(4)*pi/2+.78],*hip(10,4.4,19.4,rgb(60,130,140),rgb(36,84,104),.8))],*[lump((math.cos(a)*6,.4,math.sin(a)*6),2.2,rgb(76,104,132),i,(1.2,.7,1)) for i,a in enumerate(np.arange(5)*1.25)])
    for i,(a,h,d) in enumerate(((.3,15,1),(2.3,12,-1),(3.7,17,1),(5.2,9,-1))):
        P=[(math.cos(a+d*t*2.4)*(9.6-5.0*min(1,t*1.5)+2.0*max(0,t-.72)*4),h*t**.85-.6,math.sin(a+d*t*2.4)*(9.6-5.0*min(1,t*1.5)+2.0*max(0,t-.72)*4)) for t in np.linspace(0,1,8)];b(loft(P,[1.5,1.35,1.15,.95,.75,.5,.3,.08],T,sides=8,per=3,tip=U));Q=spline(P,2);b(*[lathe([(.34*(1-k/16),.1),(0,.16)],U,6).move(*(np.array(Q[k])*[.86,1,.86]+[0,.3,0])) for k in range(3,12,2)])
    b.glow(TEAL,*[orb(1.0,TEAL).move(2.6,16.8,0)]);return f
# --- dune --------------------------------------------------------------------------------------------------------------------
SAND1,SAND2,LAPIS=rgb(238,202,138),rgb(208,164,102),rgb(44,96,190)
def gate_dune():
    f=kit('gate_dune');b=Pen(f)
    for s in(-1,1): b(slab([(-3.4,0),(3.4,0),(2.5,22),(-2.5,22)],5,SAND1).bevel(.2).move(s*13,0,0),slab([(-3.1,0),(3.1,0),(3.6,1.6),(-3.6,1.6)],6,GOLD).bevel(.12).move(s*13,22,0),*[slab([(-3.5+y*.04,y),(3.5-y*.04,y),(3.5-y*.04,y+.7),(-3.5+y*.04,y+.7)],5.3,c).move(s*13,0,0) for y,c in((1.2,LAPIS),(18.6,LAPIS),(19.7,GOLD))],*[slab([(-1.1,0),(1.1,0),(1.1,1.5),(-.2,1.5),(-.2,2.2),(-1.1,2.2)],5.3,SAND2).move(s*13,y,0) for y in(5,9,13)])
    b(dense(block(21.2,3,3.6,SAND1,bev=0),2.4).move(0,20.7,0),dense(block(22.4,1.1,4.6,SAND2,bev=0),2.4).move(0,22.75,0),*[p for q in(-1,1) for s in(-1,1) for p in [slab([(0,-.35),(5.6-.7*k,-.1),(6.0-.7*k,.35),(0,.4)],.3,[LAPIS,GOLD,rgb(70,190,180)][k]).scale(s,1,1).move(s*1.4,21.4-.78*k,q*2.0) for k in range(3)]]);G=rgb(255,190,80);b.glow(G,slab(ring(18)*[1.5,1.5],4.6,G).move(0,20.8,0));return f
def edge_dune():
    f=kit('edge_dune');b=Pen(f);b(*[block(w,h,1.7,SAND1 if i%2 else SAND2,bev=.1).rot(0,3*(i%3-1),2*(i%3-1)).move(x,h/2-.2,0) for i,(x,w,h) in enumerate(((-5.2,2.5,2.6),(-2.5,2.6,3.2),(.3,2.6,2.2),(3.0,2.5,3.0),(5.6,2.1,1.7)))],*[slab([(0,-.4),(.4,0),(0,.4),(-.4,0)],1.9,LAPIS).move(x,y,0) for x,y in((-2.5,1.9),(3.0,1.7))],small((.4,-.1,-1.0),1.7,SAND1,3,(1.7,.4,.7),.08),small((5,-.1,-.8),1.3,SAND1,5,(1.5,.4,.8),.08));return f
def rocks_dune():
    f=kit('rocks_dune');b=Pen(f);U=rgb(206,112,70);urn=lambda s,c:[lathe([(.5,0),(.62,.2),(1.2,1.5),(1.05,2.5),(.5,3.0),(.55,3.4),(.75,3.6),(.4,3.5)],c,12).scale(s),lathe([(1.2,.14),(1.27,0),(1.2,-.14)],LAPIS,12).move(0,1.5,0).scale(s)]
    b(*[p.move(0,0,0) for p in urn(1.15,U)],*[p.rot(78,30,0).move(2.6,.9,-1.6) for p in urn(.9,SAND2)],*[p.move(-2.3,-.6,.5) for p in urn(.95,rgb(180,84,60))],lump((1.0,-.2,.6),3.4,SAND1,3,(1.5,.24,1.2),.06));W=rgb(240,230,206);b(Clay().ball((-3.6,1.0,-1.8),(.95,.9,1.2)).limb((-3.6,.7,-2.8),(-3.6,.4,-3.7),.55,.36).cut((-3.1,1.1,-2.7),.32).cut((-4.1,1.1,-2.7),.32).mesh(200,34,W),*[horn([(-3.6+s*.7,1.5,-1.6),(-3.6+s*1.9,1.9,-1.4),(-3.6+s*2.4,3.0,-1.8)],.26,W,sides=6) for s in(-1,1)]);return f
def big_dune(): # a king up to his chin in sand
    f=kit('big_dune');b=Pen(f);S=SAND1;c=Clay().ball((0,8.2,0),(4.0,5.0,3.8)).ball((0,4.4,-.4),(2.9,2.4,3.0),k=1).limb((0,8.6,-3.6),(0,6.9,-4.5),.55,.75,k=.4).ball((0,5.4,-3.5),(1.35,.4,.5),k=.3).ball((1.7,8.7,-3.0),(1.0,.5,.7),k=.4).ball((-1.7,8.7,-3.0),(1.0,.5,.7),k=.4).limb((0,3.4,-2.8),(0,-.4,-3.2),.75,.55,k=.2)
    b(c.mesh(1300,62,S),*[p.rot(0,0,0) for s in(-1,1) for p in(slab([(3.0,14),(6.2,9),(7.0,0),(4.2,0),(3.4,8)],5.4,LAPIS).scale(s,1,1).move(0,0,1.2),*[slab([(3.2+.0*k,12.6-2.1*k),(5.4+.35*k,11.0-2.1*k),(5.6+.35*k,10.1-2.1*k),(3.3,11.7-2.1*k)],5.8,GOLD).scale(s,1,1).move(0,0,1.2) for k in range(5)])],lathe([(4.4,0),(4.6,1.4),(3.6,4.2),(0,5.4)],LAPIS,16,sharp=30).move(0,10.6,.6),lathe([(4.6,.6),(4.75,0),(4.6,-.6)],GOLD,18).move(0,11.4,.5),horn([(0,11.4,-4.2),(0,13.2,-5.2),(0,14.8,-4.6),(0,15.4,-5.6)],[.6,.5,.42,.05],GOLD,sides=7),lump((0,-.6,-1),9.5,SAND1,3,(1.25,.28,1.0),.05),lump((6,-.2,-4),4,SAND1,6,(1.4,.3,1),.05));b.glow(rgb(110,246,220),*both(slab(almond(.85,.42,0),.5,rgb(110,246,220)).move(1.65,8.5,-3.75)));return f
# --- fungal ------------------------------------------------------------------------------------------------------------------
STALK,GLOWC=rgb(238,224,216),rgb(130,255,214)
def shroom(b,x,z,h,r,col,lean=0,g=GLOWC,seed=3,tilt=0):
    P,Q=cap(r,r*.62,col,STALK,g,9,seed);T=lambda p:p.rot(0,0,tilt).move(x+lean,h,z);b(loft([(x,-.6,z),(x+lean*.35,h*.5,z),(x+lean,h+.2,z)],[r*.30,r*.2,r*.22],STALK,sides=9,per=3,tip=WHITE),*[T(p) for p in P]);b.glow(g,*[T(p) for p in Q])
def gate_fungal():
    f=kit('gate_fungal');b=Pen(f);shroom(b,-12.4,0,20,9.2,rgb(126,72,196),2.0,GLOWC,3,-9);shroom(b,12.8,.4,16.6,7.6,rgb(40,136,196),-1.4,rgb(255,240,150),5,8);shroom(b,-15.6,1.6,8,3.2,rgb(214,90,150),-.6,GLOWC,7);shroom(b,15.6,-1.4,6.4,2.7,rgb(126,72,196),.6,GLOWC,9);shroom(b,-10.8,-2.6,3.8,1.6,rgb(40,136,196),0,GLOWC,11);w=crown(f,(0,20,0));w(ropeline((-9,19.6,0),(10.6,18.4,0),1.8,.2,rgb(90,130,90),9),*[loft([(x,18.6-.02*x,0),(x+.2,17.6,0),(x,16.6-.5*(i%2),0)],[.08,.07,.05],rgb(90,130,90),sides=4,per=1) for i,x in enumerate((-5.6,-1.8,2.2,6.2))]);w.glow(rgb(255,240,150),*[lathe([(0,.5),(.5,.1),(.62,-.6),(0,-.7)],rgb(255,240,150),8).move(x,16.3-.5*(i%2),0) for i,x in enumerate((-5.6,-1.8,2.2,6.2))]);return f
def edge_fungal():
    f=kit('edge_fungal');b=Pen(f);K=rgb(104,78,92);b(loft([(-6.6,.9,0),(-2,1.0,.1),(3,.9,-.1),(6.6,1.0,0)],[1.0,1.1,1.0,1.05],K,sides=9,per=2,tip=light(K,.2)),*[lathe([(.7,0),(.7,.06),(0,.1)],rgb(214,180,150),9).rot(0,0,s*-90).move(s*6.6,.95,0) for s in(-1,1)])
    for i,(x,h,r) in enumerate(((-4.6,2.7,.95),(-3.4,2.1,.6),(.6,3.0,1.1),(1.9,2.3,.65),(4.9,2.5,.85))): c=[rgb(126,72,196),rgb(40,136,196),rgb(214,90,150)][i%3];b(bar((x,1.5,-.1),(x,h,-.1),r*.24,STALK),lathe([(r,0),(r*.82,r*.45),(0,r*.8)],c,9,sharp=40).move(x,h,-.1));b.glow(GLOWC,lathe([(r*.94,0),(r*.2,.02)],GLOWC,9).move(x,h-.06,-.1))
    return f
def rocks_fungal():
    f=kit('rocks_fungal');b=Pen(f);[shroom(b,x,z,h,r,c,l,g,i) for i,(x,z,h,r,c,l,g) in enumerate(((0,0,4.4,2.6,rgb(214,90,150),.3,GLOWC),(2.6,-.8,2.8,1.7,rgb(126,72,196),.4,GLOWC),(-2.3,-.6,3.2,1.5,rgb(40,136,196),-.4,rgb(255,240,150)),(1.0,-2.3,1.5,.9,rgb(40,136,196),0,GLOWC)))];b(lump((-.6,.2,1.2),2.0,rgb(86,72,112),4,(1.5,.5,1)));return f
def big_fungal(): # an old stump somebody lives in
    f=kit('big_fungal');b=Pen(f);K=rgb(112,84,98);b(lathe([(8.6,-.4),(6.4,1.4),(5.4,5),(5.6,9.6),(5.0,9.8),(3.9,9.7),(2.9,9.7),(1.9,9.6),(0,9.2)],K,18,sharp=16,wave=lambda a,y:1+.09*math.cos(a*7)+.05*math.cos(a*13+y)).shade(1,.8,1.15),disk(4.9,9.9,rgb(222,190,158),18),disk(3.7,9.95,rgb(190,150,124),18),disk(3.3,9.99,rgb(226,196,164),18),disk(2.0,10.03,rgb(190,150,124),14),disk(1.6,10.07,rgb(230,202,170),14),slab([(-1.6,0),(1.6,0),(1.6,3.2),(0,4.8),(-1.6,3.2)],1.4,WOOD).bevel(.15).move(0,.3,-6.2),*[loft([(math.sin(a)*5.6,1.0,-math.cos(a)*5.6),(math.sin(a)*8.6,.5,-math.cos(a)*8.6),(math.sin(a+.2)*11.6,-.4,-math.cos(a+.2)*11.6)],[1.4,.9,.1],K,sides=7) for a in(.8,1.9,2.9,4.1,5.4)]);Y=rgb(255,236,150);b.glow(Y,*[slab(ring(12)*[r,r],.8,Y).rot(0,-a,0).move(math.sin(math.radians(a))*5.55,y,-math.cos(math.radians(a))*5.55) for a,y,r in((30,6.6,1.0),(-34,5.6,.85))])
    shroom(b,0,.4,16.5,7.2,rgb(126,72,196),.4,GLOWC,3);shroom(b,-6.8,-2.0,6.6,2.8,rgb(214,90,150),-.6,GLOWC,5);shroom(b,7.2,-1.0,8.2,3.2,rgb(40,136,196),.6,rgb(255,240,150),8);return f
# --- iron --------------------------------------------------------------------------------------------------------------------
STEEL,BRASS,FIRE=rgb(98,96,122),rgb(214,152,84),rgb(255,150,60)
def gate_iron():
    f=kit('gate_iron');b=Pen(f)
    for s in(-1,1):
        b(block(4.4,2,5,dark(STEEL,.3),bev=.2).move(s*12.4,1,0),*[bar((s*x,1,z),(s*x,21,z),.42,STEEL,8) for x in(11.2,13.8) for z in(-1.4,1.4)],*[bar((s*(11.2 if k%2 else 13.8),2+k*3.8,z),(s*(13.8 if k%2 else 11.2),5.8+k*3.8,z),.24,BRASS) for k in range(5) for z in(-1.4,1.4)],lathe([(1.5,0),(1.5,8),(1.9,8.4),(1.9,9.4),(1.3,9.4)],dark(STEEL,.2),12).move(s*15.6,14,0),bar((s*15.6,.4,0),(s*15.6,14,0),.7,BRASS,9),*[lathe([(1.55,.3),(1.8,0),(1.55,-.3)],BRASS,12).move(s*15.6,y,0) for y in(16,20)]);fires(b,(s*15.6,23.2,0),1.0,FIRE)
    b(block(30,2.6,3.4,STEEL,bev=.16).move(0,22.2,0),*[lathe([(.34,0),(.3,.25),(0,.35)],BRASS,7).rot(q*90,0,0).move(x,22.2,q*1.7) for x in np.linspace(-13,13,9) for q in(-1,1)],block(12,1,3.8,BRASS,bev=.1).move(0,20.6,0))
    for i,(x,r,y) in enumerate(((0,3.6,25.6),(5.2,2.3,24.9),(-5.0,2.1,24.8))): s=Pen(f,f.joint(f'Gear{i+1}',(x,y,0),'Body'));s(*[p.move(x,y,0) for p in gear(r,1.0,BRASS if i%2==0 else rgb(160,160,184),12)])
    b.glow(FIRE,*[slab(ring(10)*[.7,.7],4.0,FIRE).move(x,20.6,0) for x in(-4,0,4)]);return f
def edge_iron():
    f=kit('edge_iron');b=Pen(f);b(*[bar((-6.6,y,0),(6.6,y,0),r,c,8) for y,r,c in((.7,.55,STEEL),(2.0,.34,BRASS),(2.9,.2,STEEL))],*[block(.8,3.4,1.2,dark(STEEL,.25),bev=.08).move(x,1.6,0) for x in(-6,0,6)],*[lathe([(.62,.3),(.8,.1),(.8,-.1),(.62,-.3)],BRASS,9).rot(0,0,90).move(x,.7,0) for x in(-3,3)]);b.glow(FIRE,orb(.36,FIRE,8).move(0,3.6,0));return f
def rocks_iron():
    f=kit('rocks_iron');b=Pen(f);b(block(3,2.6,3,rgb(142,112,92),bev=.12).rot(0,14,0).move(-1.4,1.3,.4),*[block(3.2,.4,.4,STEEL,bev=.03).rot(0,14,0).move(-1.4+d*0,y,-1.1) for d,y in((0,.4),(0,2.3))],lathe([(1.2,0),(1.2,3.2),(0,3.2)],rgb(176,84,60),12).move(2.0,0,.6),*[lathe([(1.22,.16),(1.34,0),(1.22,-.16)],STEEL,12).move(2.0,y,.6) for y in(.9,2.3)],*[p.rot(74,0,20).move(1.6,.7,-2.0) for p in gear(1.7,.5,BRASS,10)],*[p.rot(0,20,0).move(-1.6,4.0,.2) for p in gear(1.3,.45,rgb(160,160,184),9)]);return f
def big_iron(): # the great hammer
    f=kit('big_iron');b=Pen(f);b(base(8,1.8,dark(STEEL,.3),8),block(5,3.2,5,STEEL,.9,bev=.2).move(0,3.4,0),*[p for s in(-1,1) for p in(block(1.8,20,2.6,STEEL,bev=.15).move(s*6,11,0),*[block(2.0,.7,2.8,BRASS,bev=.08).move(s*6,y,0) for y in(3,9,15)],lathe([(1.0,18),(1.0,25),(1.4,25.4),(1.4,26.4),(.9,26.4)],dark(STEEL,.2),10).move(s*6,0,2.6))],block(15,3,4,STEEL,bev=.2).move(0,21.4,0),bar((0,12,0),(0,22,0),1.0,rgb(190,192,210),10),block(6.2,5,5.6,dark(STEEL,.15),.94,bev=.25).move(0,11,0),block(6.6,.8,6,BRASS,bev=.1).move(0,9.2,0));b.glow(FIRE,slab([(-1.8,-.35),(1.8,-.35),(1.8,.35),(-1.8,.35)],4.6,FIRE).move(0,5.4,0),*[slab(ring(10)*[.8,.8],4.2,FIRE).move(x,21.4,0) for x in(-3.6,0,3.6)]);[fires(b,(s*6,26,2.6),.8,FIRE,2) for s in(-1,1)]
    for i,(x,r) in enumerate(((7.6,3.0),(-7.6,2.4))): s=Pen(f,f.joint(f'Gear{i+1}',(x,13,-1.8),'Body'));s(*[p.move(x,13,-1.8) for p in gear(r,.8,BRASS,12)])
    return f
# --- blood -------------------------------------------------------------------------------------------------------------------
GOTH,CRIM,BGLOW=rgb(92,74,102),rgb(160,28,50),rgb(255,84,90)
def spire(x,z,h,r,col=GOTH,top=CRIM): return [lathe([(r*1.25,0),(r*1.25,1.0),(r,1.4),(r*.92,h*.72),(r*1.2,h*.75),(r*1.2,h*.79)],col,8,sharp=20).move(x,0,z),lathe([(r*1.3,0),(r*.6,h*.1),(0,h*.3)],top,8,sharp=20).move(x,h*.79,z)]
def gate_blood():
    f=kit('gate_blood');b=Pen(f);A=lambda r,k=1:[(-r,0)]+[(-r,9)]+[(-r*math.cos(t)**1.0,9+math.sin(t)*r*1.35*k) for t in np.linspace(.15,1.35,7)]+[(0,9+r*1.5*k)]
    out=A(13.2);inn=A(10.2,1.0)
    for s in(-1,1):
        for i in range(len(out)-1): q=[out[i],inn[i],inn[i+1],out[i+1]];b(slab([(s*x,y) for x,y in(q if s<0 else q[::-1])],3.2,GOTH if i%2 else dark(GOTH,.12)).bevel(.12))
        b(*spire(s*14.4,0,25,1.7),*spire(s*17.2,.4,17,1.2),*[horn([(s*x,y,0),(s*(x+1.4),y+1.4,0),(s*(x+1.2),y+3.0,0)],.36,CRIM) for x,y in((12.4,17.4),(9.2,22.0),(5.0,25.8))],*[p for z in(-1,1) for p in(loft([(s*1.0,24,z*1.4),(s*4.4,26.2,z*1.6),(s*8.0,24.4,z*1.5)],[.2,.3,.04],GOTH,sides=5,per=3),)])
        b.glow(BGLOW,*[slab([(-.55,0),(.55,0),(.55,2.4),(0,3.8),(-.55,2.4)],3.7,BGLOW).move(s*14.4,y,0) for y in(5,11)])
    o=Pen(f,f.joint('Lamp1',(0,23,0),'Body'));o(bar((0,23.6,0),(0,20.8,0),.12,NIGHT),lathe([(0,.9),(.9,.2),(.2,.1)],NIGHT,8).move(0,20.6,0),lathe([(.2,0),(.7,-.4),(0,-1.2)],NIGHT,8).move(0,18.6,0));o.glow(BGLOW,lathe([(.5,.2),(.9,-.6),(.5,-1.9)],BGLOW,8).move(0,20.4,0));b(lump((0,28.8,0),.1,GOTH,1),*[slab([(0,0),(.7,1.6),(0,4.4),(-.7,1.6)],.7,CRIM,ridge=.2).move(0,28.4,0)]);return f
def edge_blood():
    f=kit('edge_blood');b=Pen(f);b(block(13,.9,1.3,GOTH,bev=.08).move(0,.45,0),*[bar((-6.4,y,0),(6.4,y,0),.13,NIGHT) for y in(1.5,2.9)],*[p for i,x in enumerate(np.linspace(-5.2,5.2,9)) for p in(bar((x,.8,0),(x,3.2,0),.12,NIGHT),shard((x,3.1,0),(x,4.1+.2*(i%2),0),.26,CRIM if i%2 else NIGHT))],*[block(1.0,3.4,1.3,GOTH,.94,bev=.08).move(x,1.7,0) for x in(-6.1,6.1)]);return f
def rocks_blood():
    f=kit('rocks_blood');b=Pen(f);b(lathe([(1.3,0),(1.0,.4),(.3,.8),(.26,4.4),(.5,4.6)],NIGHT,8),*[loft([(0,3.0,0),(s*1.6,3.0,0),(s*2.0,4.4,0)],[.16,.16,.16],NIGHT,sides=5,per=3) for s in(-1,1)],*[lathe([(.5,0),(.5,.2),(.3,.3),(.28,1.2),(0,1.2)],rgb(250,236,220),7).move(x,y,0) for x,y in((-2.0,4.4),(0,4.7),(2.0,4.4))]);b.glow(rgb(255,190,110),*[flame([(x,y,0),(x+.1,y+.5,0),(x,y+1.2,0)],.24,rgb(255,190,110),per=2) for x,y in((-2.0,5.6),(0,5.9),(2.0,5.6))]);s=crown(f,(0,0,-1))
    for x,z,q in((2.6,-1.2,1.3),(-2.6,-1.0,1.1),(.2,-2.2,1.0)): s(*bush((x,.9*q,z),q,rgb(70,60,86),rgb(110,84,120),10,3),*[p for a in(.4,2.4,4.6) for p in [shard((x+math.cos(a)*q,1.5*q,z+math.sin(a)*q),(x+math.cos(a)*q+math.cos(t)*.6,1.9*q,z+math.sin(a)*q+math.sin(t)*.6),.24,CRIM,BGLOW) for t in(0,1.6,3.1,4.7)]])
    return f
def big_blood(): # the ruined window of a chapel
    f=kit('big_blood');b=Pen(f);n=22;b(base(9.5,1.4,dark(GOTH,.2),8,rim=1.02),*spire(-8.2,0,27,1.8),*spire(8.2,0,20,1.8),block(14,5,2.6,GOTH,bev=.2).move(0,3.8,0),*[slab([(math.sin(a)*r,math.cos(a)*r) for a,r in((i/n*2*pi,5.6),((i+1)/n*2*pi,5.6),((i+1)/n*2*pi,7.2),(i/n*2*pi,7.2))][::-1],2.4,GOTH if i%2 else dark(GOTH,.14)).bevel(.1).move(0,13.4,0) for i in range(n) if i not in(2,3)],*[loft([(0,13.4,0),(math.sin(a)*5.8,13.4+math.cos(a)*5.8,0)],[.34,.3],NIGHT,sides=5,per=1) for a in np.arange(8)*pi/4],*halo((0,13.4,0),2.2,NIGHT,rays=0,mat='solid',inner=.16),*[lump((x,.8,z),r,GOTH,i,(1.1,.9,1)) for i,(x,z,r) in enumerate(((6.0,-3,1.6),(3.6,-4.2,1.0),(-5,-3.4,1.2)))])
    for i in range(8): a=i*pi/4+pi/8;c=[BGLOW,rgb(255,150,90),rgb(220,70,170)][i%3];b.glow(c,slab([(math.sin(t)*r,math.cos(t)*r) for t,r in((a-.32,2.5),(a-.35,5.4),(a,5.6),(a+.35,5.4),(a+.32,2.5))],.4,c).move(0,13.4,0),t=.15)
    return f
# --- prism -------------------------------------------------------------------------------------------------------------------
PR=[rgb(120,236,255),rgb(255,140,226),rgb(190,150,255),rgb(255,230,140)];PK=rgb(108,96,156)
def cluster(at,s,seed=1,n=7,spread=.5): 
    rn=random.Random(seed);at=np.array(at,float);P=[]
    for i in range(n): a=i*2.4+rn.random();q=0 if i==0 else rn.uniform(.5,1);d=np.array([math.cos(a)*spread*q,1,math.sin(a)*spread*q]);L=s*(1.0 if i==0 else rn.uniform(.45,.8));P.append(crystal(at+[math.cos(a)*s*.16*q,-.1*s,math.sin(a)*s*.16*q],at+d*L,s*(.17 if i==0 else .11),PR[(i+seed)%4],WHITE,6,i))
    return P
def gate_prism():
    f=kit('gate_prism');b=Pen(f)
    for s in(-1,1): b(crystal((s*13.4,-1,.4),(s*3.0,27,-.4),2.5,PR[0] if s<0 else PR[1],WHITE,6,3),crystal((s*14.6,-1,-.8),(s*13.0,21,-1.6),1.7,PR[2],WHITE,6,5),crystal((s*15.4,-1,1.0),(s*19.4,14,1.6),1.4,PR[3] if s<0 else PR[0],WHITE,6,7),crystal((s*12.8,0,-2.4),(s*13.4,8,-4.6),1.0,PR[1] if s<0 else PR[2],WHITE,6,9),lump((s*14.4,.6,.4),3.4,PK,4,(1.2,.7,1.1)))
    o=Pen(f,f.joint('Orb1',(0,30.6,0),'Body'));o.glow(PR[0],lathe([(0,2.6),(1.3,.7),(1.3,-.7),(0,-2.6)],PR[0],6,sharp=8).paint(lambda v,c:PR[int((math.atan2(v[2],v[0])+pi)/(2*pi)*6)%4]).move(0,30.6,0));return f
def edge_prism():
    f=kit('edge_prism');b=Pen(f);b(*[crystal((x,-.3,0),(x+l,h,.15*(-1)**i),r,PR[i%4],WHITE,5,i) for i,(x,l,h,r) in enumerate(((-5.8,-.5,2.6,.42),(-4.8,.1,3.7,.52),(-3.6,.5,2.2,.4),(-1.2,-.3,3.0,.46),(-.1,.3,4.0,.55),(1.1,.5,2.4,.4),(3.6,-.4,2.6,.42),(4.7,.0,3.6,.52),(5.8,.5,2.3,.4)))],*[small((x,.1,0),1.3,PK,i,(1.7,.5,.8)) for i,x in enumerate((-4.7,0,4.7))]);return f
def rocks_prism(): # an open geode
    f=kit('rocks_prism');b=Pen(f);b(Clay().ball((0,1.9,0),(3.0,2.7,2.6)).cut((-.2,2.6,-2.2),(2.1,1.9,2.2),k=.2).mesh(420,40,PK),*[crystal((math.cos(a)*1.3,2.3+math.sin(a)*1.2,-.1),(math.cos(a)*.5,2.4+math.sin(a)*.5,-2.0),.3,PR[i%3],WHITE,5,i) for i,a in enumerate(np.arange(7)*.9)],*cluster((3.6,0,.4),3.2,4,5));b.glow(PR[0],orb(.7,PR[0],8).move(-.1,2.4,-.3));return f
def big_prism():
    f=kit('big_prism');b=Pen(f);b(*cluster((0,1,0),21,2,9,.62),*[lump((math.cos(a)*5.6,.6,math.sin(a)*5.2),3.0,PK if i%2 else dark(PK,.15),i,(1.2,.7,1)) for i,a in enumerate(np.arange(6)*1.05)],*cluster((7.6,0,-3.4),6,5,5),*cluster((-7.4,0,-3.0),5,8,5));o=[(-7,17,1),(8,19,2),(-4.6,23,-2)]
    for i,p in enumerate(o): s=Pen(f,f.joint(f'Orb{i+1}',p,'Body'));s(crystal((p[0],p[1]-1.7,p[2]),(p[0]+.3,p[1]+2.0,p[2]),.7,PR[i],WHITE,6,i))
    return f
# --- grave -------------------------------------------------------------------------------------------------------------------
BONE,TOMB,SOUL=rgb(236,228,208),rgb(142,146,158),rgb(130,255,200)
def skull(at,s,tris=420): c=Clay().ball((0,1.2,0),(1.7,1.55,1.8)).ball((0,-.1,-.6),(1.1,.8,.95),k=.5).cut((.65,1.0,-1.5),(.46,.45,.7),k=.12).cut((-.65,1.0,-1.5),(.46,.45,.7),k=.12).cut((0,.4,-1.7),(.18,.26,.5),k=.08);return [c.mesh(tris,44,BONE).scale(s).move(*at),*[block(.26,.42,.24,WHITE,bev=.03).scale(s).move(at[0]+x*s,at[1]-.78*s,at[2]-1.28*s) for x in(-.6,-.2,.2,.6)]]
def eyesof(at,s): return [orb(.28,SOUL,7).scale(s).move(at[0]+x*s,at[1]+1.0*s,at[2]-1.15*s) for x in(-.65,.65)]
def gate_grave(): # ribs over the way, a skull above
    f=kit('gate_grave');b=Pen(f)
    for s in(-1,1): b(*[horn([(s*(11.0+.6*abs(k)),-1,k*3.2),(s*15.2,8,k*3.0),(s*14.0,16.6,k*2.4),(s*8.0,22.6,k*1.6),(s*1.6,24.4-.4*abs(k),k*1.2)],[1.2,1.15,1.0,.8,.5],BONE,sides=8) for k in(-1,0,1)],block(3.6,2.4,9,TOMB,.9,bev=.25).move(s*12,.9,0),lump((s*14.2,.3,-3),1.8,TOMB,5,(1.2,.7,1)))
    b(*[lathe([(.6,-.9),(1.15,-.4),(1.15,.4),(.6,.9)],BONE,8).rot(90,0,0).move(0,24.6,z) for z in(-3.0,-1.0,1.0,3.0)],*skull((0,25.2,-5.2),1.5));b.glow(SOUL,*eyesof((0,25.2,-5.2),1.5))
    for i,s in enumerate((-1,1)): l=Pen(f,f.joint(f'Lamp{i+1}',(s*7,22.6,0),'Body'));l(bar((s*7,23,0),(s*7,19,0),.1,NIGHT),lathe([(0,.8),(.8,.1),(.8,-.1)],NIGHT,6).move(s*7,18.8,0),lathe([(.8,.1),(.8,-.1),(0,-.3)],NIGHT,6).move(s*7,16.6,0));l.glow(SOUL,flame([(s*7,16.7,0),(s*7+.3,17.4,0),(s*7-.1,18.6,0)],.55,SOUL,per=3))
    return f
def edge_grave():
    f=kit('edge_grave');b=Pen(f);T=lambda w,h:[(-w/2,0),(w/2,0),(w/2,h*.7),(w*.32,h*.92),(0,h),(-w*.32,h*.92),(-w/2,h*.7)];b(*[slab(T(w,h),.7,TOMB if i%2 else dark(TOMB,.16)).bevel(.08).rot(4*(i%2)-2,0,l).move(x,-.1,0) for i,(x,w,h,l) in enumerate(((-5.4,1.9,3.0,5),(-2.6,1.7,2.3,-7),(.2,2.0,3.4,2),(3.0,1.6,2.2,8),(5.5,1.9,2.9,-4)))],small((-1.2,-.1,-.3),1.2,rgb(96,92,90),2,(2.2,.3,.8)),small((4.2,-.1,-.2),1.2,rgb(96,92,90),4,(2.2,.3,.8)));b.glow(SOUL,*[slab([(0,-.55),(.34,0),(0,.55),(-.34,0)],.95,SOUL).move(x,h,0) for x,h in((-5.4,1.7),(.2,2.0))]);return f
def rocks_grave():
    f=kit('rocks_grave');b=Pen(f);C=rgb(110,80,70);O=[(-1.0,-3),(1.0,-3),(1.6,1.4),(.9,3),(-.9,3),(-1.6,1.4)];b(slab(O,1.4,C).bevel(.12).rot(-78,0,0).rot(0,24,0).move(.6,.9,.4),slab(O,.35,light(C,.12)).bevel(.08).rot(-52,30,14).move(2.6,1.5,-.4),*skull((-2.6,.9,-1.4),.85,260),*[loft([(-3.4+.8*i,.2,1.0),(-3.2+.8*i,.3,2.4)],[.2,.2],BONE,sides=5,per=1) for i in range(2)]);b.glow(SOUL,*eyesof((-2.6,.9,-1.4),.85),*[flame([(.4+q,1.2,.2),(.7+q,2.6,.2),(.2+q,4.4,.4)],.5,SOUL,per=3) for q in(-.6,.6)],t=.2);return f
def big_grave(): # what is left of a giant
    f=kit('big_grave');b=Pen(f);S=[(0,1.2,-9),(0,2.4,-4),(0,3.2,2),(0,2.2,8),(0,.4,12)];Q=spline(S,3);b(*[lathe([(.6,-.8),(1.3,-.3),(1.3,.3),(.6,.8)],BONE,8).rot(90,0,0).move(*q) for q in Q[1:]],*[horn([(s*.6,3.0,z),(s*5.4*k,5.8*k,z-.3),(s*7.0*k,11.0*k,z-1.0),(s*3.6*k,15.4*k,z-2.2)],[.75,.7,.55,.06],BONE,sides=7) for z,k in((-3.6,.86),(-.8,1),(2.0,1.0),(4.8,.88),(7.4,.7)) for s in(-1,1)],*skull((0,2.6,-12.0),2.9,700),lump((0,-.6,2),8.5,rgb(96,100,92),3,(1.1,.2,1.6),.1));b.glow(SOUL,*eyesof((0,2.6,-12),2.9),*[flame([(q*1.4,3.4,q*2),(q*2.2,5.6,q*2),(q*1.0,9,q*2+.4)],1.0,SOUL,per=3) for q in(-1,0,1)],t=.25);return f
# --- astral ------------------------------------------------------------------------------------------------------------------
AW,AN,AY,AC=rgb(232,234,252),rgb(66,76,176),rgb(255,228,136),rgb(140,214,255)
def gate_astral():
    f=kit('gate_astral');b=Pen(f)
    for s in(-1,1): b(*column(s*11.8,0,18,1.2,AW,GOLD,10),lathe([(1.6,0),(1.3,1.6),(0,2.6)],AN,10).move(s*11.8,18,0),*[loft([(s*13.4,15.6,0),(s*16.8,18.4,0),(s*17.2,22.6,0),(s*14.6,25.6,0)],[(.2,.3),(.75,.5),(.7,.4),(.03,.03)],GOLD,sides=6,per=4)]);o=Pen(f,f.joint(f'Orb{1 if s<0 else 2}',(s*11.8,22.8,0),'Body'));o.glow(AY,star(1.5,.42,5,.7,AY).move(s*11.8,22.8,0))
    b(*[loft([(x,y,0) for x,y,_ in arc(-90,90,12,11.8,(0,17.4,0),.62)],[(.5,.7)]*2,AN,sides=6,per=2),loft([(x,y,0) for x,y,_ in arc(-90,90,12,13.0,(0,17.4,0),.64)],[(.24,.5)]*2,GOLD,sides=5,per=2)]);s=Pen(f,f.joint('Sun',(0,28.6,0),'Body'));s.glow(AY,orb(1.3,AY,12).move(0,28.6,0));s(*[p.rot(rx,0,rz).move(0,28.6,0) for r,rx,rz in((2.8,70,14),(4.0,62,-24)) for p in halo((0,0,0),r,GOLD,rays=0,mat='solid',inner=.16)],orb(.6,AC,8).move(2.7,29.2,.6),orb(.75,rgb(255,150,120),8).move(-3.6,27.4,1.4));b.glow(AC,*[star(.75,.4,4,.5,AC).move(x,y-1.7,0) for x,y,_ in arc(-52,52,5,11.4,(0,17.4,0),.62)]);return f
def edge_astral():
    f=kit('edge_astral');b=Pen(f);b(*[p for x in(-6,0,6) for p in(lathe([(.75,0),(.75,.4),(.45,.7),(.4,2.5),(.62,2.8),(.62,3.0),(0,3.0)],AW,8).move(x,0,0),)],*[loft([(x,2.6,0),(x+1.5,1.5,0),(x+3,1.1,0),(x+4.5,1.5,0),(x+6,2.6,0)],[.17]*3,GOLD,sides=5,per=2) for x in(-6,0)]);b.glow(AY,*[star(.55,.42,4,.35,AY).move(x,3.7,0) for x in(-6,0,6)],*[star(.42,.42,4,.3,AC).move(x,.7,0) for x in(-3,3)]);return f
def rocks_astral(): # a star that fell
    f=kit('rocks_astral');b=Pen(f);b(*[small((math.cos(a)*3.0,.2,math.sin(a)*2.8),1.2,AN if i%2 else rgb(110,118,184),i,(1.2,.7,1)) for i,a in enumerate(np.arange(8)*.785)],lathe([(2.6,.1),(0,-.1)],dark(AN,.4),10));b.glow(AY,star(2.3,.44,5,1.3,AY).rot(24,20,16).move(0,1.9,0));b.glow(AC,*[shard((math.cos(a)*1.4,.2,math.sin(a)*1.4),(math.cos(a)*2.4,1.6,math.sin(a)*2.4),.2,AC) for a in np.arange(6)*1.05]);return f
def big_astral(): # an orrery
    f=kit('big_astral');b=Pen(f);b(base(7.4,1.6,AW,12),disk(6.6,1.68,AN,16),lathe([(3.0,0),(1.6,1.0),(1.0,3),(.9,7),(1.7,8.4),(1.7,9.2)],AW,12).move(0,1.6,0),*[loft([(math.cos(a)*1.2,9.6,math.sin(a)*1.2),(math.cos(a)*3.2,11.6,math.sin(a)*3.2),(math.cos(a)*2.6,14.2,math.sin(a)*2.6)],[.3,.26,.06],GOLD,sides=5,per=3) for a in(.5,2.6,4.7)],lathe([(7.0,.3),(7.3,0),(7.0,-.3)],GOLD,18).move(0,1.3,0));c=(0,16.4,0);s=Pen(f,f.joint('Sun',c,'Body'));s.glow(AY,orb(2.5,AY,14).move(*c));s(*[p.rot(rx,0,rz).move(*c) for r,rx,rz in((5.0,78,10),(7.4,68,-18),(9.8,84,8)) for p in halo((0,0,0),r,GOLD,rays=0,mat='solid',inner=.2)],*[p for x,y,z,r,cl in((4.9,.9,.8,1.0,AC),(-7.0,-2.0,1.8,1.4,rgb(255,150,120)),(3.0,-.6,-9.3,1.7,rgb(190,150,255)),(-4.0,1.2,8.8,1.1,rgb(150,240,190))) for p in(orb(r,cl,10).move(c[0]+x,c[1]+y,c[2]+z),)],*[p.rot(76,0,20).move(-7.0,14.4,1.8) for p in halo((0,0,0),2.2,AW,rays=0,mat='solid',inner=.2)]);return f
# --- void --------------------------------------------------------------------------------------------------------------------
VK,VD,VG,VC=rgb(74,56,108),rgb(38,28,62),rgb(226,110,255),rgb(120,226,255)
def slabstone(x0,x1,y0,y1,z,col,seed): rn=random.Random(seed);j=lambda:rn.uniform(-.5,.5);return slab([(x0+j(),y0+j()),(x1+j(),y0+j()),(x1+j(),y1+j()),(x0+j(),y1+j())],z,col,ridge=.25).bevel(.18)
def gate_void(): # a gate that broke and never fell
    f=kit('gate_void');b=Pen(f);k=0
    for s in(-1,1):
        b(slabstone(s*11.8-2.1,s*11.8+2.1,-1,6.6,3.6,VK,3+s),horn([(s*14.0,1,0),(s*18.0,6,.4),(s*18.6,13,0)],[1.4,1.0,.05],VD,sides=6,tip=VG),horn([(s*13.4,.5,1.4),(s*15.6,3.4,3.0),(s*15.8,7.4,3.4)],[.9,.6,.04],VD,sides=6,tip=VG))
        for i,(y0,y1,dx,t) in enumerate(((8.2,13,.7*s,4*s),(14.8,19.6,-.4*s,-5*s))): k+=1;p=(s*11.8+dx,(y0+y1)/2,0);o=Pen(f,f.joint(f'Orb{k}',p,'Body'));o(slabstone(-1.9,1.9,y0-p[1],y1-p[1],3.4,VK if i else mix(VK,VD,.4),7+k).rot(0,0,t).move(*p));o.glow(VG,slab([(0,-1.3),(.34,0),(0,1.3),(-.34,0)],4.2,VG).rot(0,0,t).move(*p))
        b.glow(VG,slab([(0,-2),(.36,0),(0,2),(-.36,0)],4.3,VG).move(s*11.8,3,0))
    for i,(x,w,t) in enumerate(((-8.6,3.0,7),(0,4.2,0),(8.6,3.0,-7))): k+=1;p=(x,22.6+1.2*(i==1),0);o=Pen(f,f.joint(f'Orb{k}',p,'Body'));o(slabstone(-w,w,-1.5,1.5,3.6,VK if i%2 else VD,20+i).rot(0,0,t).move(*p));i==1 and o.glow(VG,slab(almond(2.4,1.2,0),4.6,VG).move(*p));i==1 and o(slab([(-.3,-1.0),(.3,-1.0),(.3,1.0),(-.3,1.0)],5.0,VD).move(*p),*[horn([(p[0]+q*2.6,p[1]+1.4,0),(p[0]+q*4.0,p[1]+3.6,0),(p[0]+q*3.4,p[1]+6.2,0)],[.7,.5,.03],VD,sides=6,tip=VG) for q in(-1,1)])
    return f
def edge_void():
    f=kit('edge_void');b=Pen(f);b(*[horn([(x,-.4,0),(x+l,1.8,0),(x+l*2.2,h,0)],[.75,.5,.03],VD if i%2 else VK,sides=4,per=2,tip=VG) for i,(x,l,h) in enumerate(((-5.6,.3,3.2),(-3.7,-.4,4.0),(-1.6,.3,2.8),(.6,-.3,3.8),(2.6,.4,3.0),(4.4,-.3,4.1),(6.0,.2,2.8)))],*[small((x,0,0),1.1,VD,i,(2.0,.5,.8)) for i,x in enumerate((-4.4,0,4.4))]);b.glow(VG,*[shard((x,.1,-.6),(x+.2,1.6,-.6),.16,VG) for x in(-2.7,1.6,5.2)]);return f
def rocks_void():
    f=kit('rocks_void');b=Pen(f);b(*[horn([(math.cos(a)*1.8,-.3,math.sin(a)*1.8),(math.cos(a)*3.2,1.8,math.sin(a)*3.2),(math.cos(a)*2.0,4.6,math.sin(a)*2.0)],[.7,.5,.03],VD,sides=6,tip=VG) for a in np.arange(6)*1.047]);b.glow(VG,lathe([(1.9,.1),(1.2,.25),(0,.1)],VG,10,wave=lambda a,y:1+.16*math.cos(a*5)));p=(0,4.6,0);o=Pen(f,f.joint('Orb1',p,'Body'));o(lathe([(0,1.4),(1.0,.6),(1.0,-.6),(0,-1.4)],VK,6,sharp=8).move(*p));o.glow(VC,slab(almond(.7,.4,0),2.2,VC).move(*p));return f
def big_void(): # a hand out of the dark
    f=kit('big_void');b=Pen(f);b(*[lump((math.cos(a)*7,.2,math.sin(a)*7),2.6,VD if i%2 else VK,i,(1.2,.7,1)) for i,a in enumerate(np.arange(9)*.7)],loft([(0,-1,1),(.4,5,.6),(0,9.4,0)],[3.0,2.3,2.8],VK,sides=10,per=3),lump((0,11.4,0),4.2,VK,4,(1.05,.95,.62),.12))
    for i,(x,l,t) in enumerate(((-3.0,9.4,-14),(-1.0,11.2,-4),(1.1,10.8,5),(3.0,8.8,15))): r=math.radians(t);d=lambda k,z:(x+math.sin(r)*k,13.4+math.cos(r)*k,z);b(horn([d(-1,0),d(l*.42,-.6),d(l*.72,-2.4),d(l*.86,-5.6)],[1.15,1.0,.8,.05],VK,sides=8,tip=VG),*[lathe([(1.0,.3),(1.22,0),(1.0,-.3)],VD,8).rot(-10,0,-t).move(*d(l*.40,-.55))])
    b(horn([(-3.4,9.8,-.4),(-6.6,11.4,-1.6),(-7.6,14.4,-3.4),(-6.4,16.6,-5.4)],[1.3,1.1,.8,.05],VK,sides=8,tip=VG),lathe([(2.6,.5),(3.0,0),(2.6,-.5)],rgb(226,186,110),12).move(.3,5.4,.5));b.glow(VG,lathe([(6.4,.1),(4.6,.35),(0,.2)],VG,16,wave=lambda a,y:1+.12*math.cos(a*7)),*[loft([(q*.9,3,-2.1),(q*1.4+.3,6,-2.2),(q*.5,9.4,-2.5),(q*1.4,12,-2.7)],[.05,.2,.16,.03],VG,sides=4,per=3) for q in(-1,1)],t=.1);o=Pen(f,f.joint('Orb1',(0,19.6,-5.6),'Body'));o.glow(VC,orb(1.6,VC,12).move(0,19.6,-5.6));return f
def wishtree(): # the lobby's own: an old cherry tree with lanterns and wishes, a bench round its foot
    f=kit('wishtree');b=Pen(f);K=rgb(112,78,84);b(*trunk([(0,-.6,0),(-1.4,5,.4),(.6,10,-.2),(0,15,.2)],[2.6,2.0,1.6,1.0],K,sides=9,tw=90),*[loft(p,[1.0,.75,.45,.05],K,sides=7,per=3) for p in([(-.8,7,0),(-6,10.5,1),(-10,12.6,.4),(-12.6,12.0,0)],[(.6,9,0),(5.6,12.6,-1.4),(9.8,14.6,-1),(12.4,13.8,0)],[(0,10,0),(1,14,4.6),(.4,16.4,8.4),(-1,16.4,10.6)],[(0,11,0),(-1,15,-4.4),(.6,17.4,-7.6),(2,17,-9.8)])],lathe([(5.4,1.5),(5.4,2.0),(3.6,2.0),(3.6,1.5)],TIMBER,16),*[block(.6,1.6,.6,dark(TIMBER,.2),bev=.05).move(math.cos(a)*4.5,.8,math.sin(a)*4.5) for a in np.arange(8)*pi/4],lathe([(3.4,0),(3.4,.7),(0,.8)],rgb(112,176,88),14))
    A,B=rgb(255,190,218),rgb(255,240,247);s=crown(f,(0,12,0))
    for i,(x,y,z,r) in enumerate(((0,19.4,0,6.2),(-8.6,14.6,.6,4.6),(8.6,16.2,-.8,4.8),(-.4,18.0,7.4,4.6),(1.2,18.6,-6.8,4.6),(-5.4,18.0,-4.4,4.0),(5.4,18.6,4.6,4.0),(-12.0,12.8,0,3.0),(12.2,14.2,0,3.0),(-4.6,17.6,4.8,3.6))): s(*bush((x,y,z),r,A if i%2 else mix(A,B,.35),B,20,i+2,w=.36,flat=.7))
    for x,y,z in((-9.4,9.4,1.0),(8.8,10.6,-1.4),(-4.4,8.6,-2.2),(5.0,9.4,2.6),(0,10.4,-7.6)): hang(b,(x,y,z),1.0,[PAPER,rgb(255,150,130)][int(abs(x))%2])
    w=crown(f,(0,12,0)) if 0 else s;w(*[slab([(-.5,0),(.5,0),(.5,-1.6),(-.5,-1.6)],.08,[rgb(250,246,240),rgb(255,214,120),rgb(170,220,255)][i%3]).rot(0,a*40,0).move(math.cos(a)*7.4,11.6+.5*math.sin(a*3),math.sin(a)*6.4) for i,a in enumerate(np.arange(10)*.63)]);return f
REALMS=('bamboo','ember','storm','moon','celestial','frost','abyss','dune','fungal','iron','blood','prism','grave','astral','void')
ALL={k+'_'+r:globals()[k+'_'+r] for r in REALMS for k in('gate','edge','rocks','big')};ALL['wishtree']=wishtree
