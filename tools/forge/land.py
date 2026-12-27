"""The world: trees, rocks, gates, shrines, training props and realm landmarks (ServerStorage.Kit). Base at y 0, front -z.
Whatever hangs on the joint Sway is moved by the wind in the game."""
from beasts import *;import folk
STONE,STONE2=rgb(168,168,182),rgb(118,118,140);IVORY=rgb(244,232,210);TIMBER=rgb(126,84,56);RED=rgb(206,52,44);DRED=rgb(140,30,34);NIGHT=rgb(46,36,58);ROOF,ROOF2=rgb(58,82,140),rgb(34,48,98);PAPER=rgb(255,226,160)
def kit(name,h=10): f=Figure(name,h);f.folder='Kit';f.joint('Body',(0,0,0));return f
class Pen: # adds to one joint with less typing
    def __init__(s,f,j='Body'): s.f=f;s.j=j
    def __call__(s,*ps): s.f.add(s.j,*ps)
    def glow(s,col,*ps,t=0,mat='glow'):
        for p in ps: p.mat=mat
        s.f.add(s.j,*ps,color=col,t=t)
def both(*ps): return [q for p in ps for q in(p,p.mirror())]
def shard(at,tip,w,col,c2=None,flat=.3): # a leaf of eight faces
    a,b=np.array(at,float),np.array(tip,float);d=b-a;L=np.linalg.norm(d);t=d/L;s=np.cross(t,[0,1,0.]);s=s/np.linalg.norm(s) if np.linalg.norm(s)>.05 else np.array([1,0,0.]);n=np.cross(s,t);m=a+d*.42
    V=[a,m+s*w,m+n*w*flat,m-s*w,m-n*w*flat,b];F=[(0,2,1),(0,3,2),(0,4,3),(0,1,4),(5,1,2),(5,2,3),(5,3,4),(5,4,1)];p=Piece(V,F,sharp=20);p.C=np.array([dark(col,.25),col,light(col,.15),col,dark(col,.3),c2 or light(col,.3)]);return p.fix()
def bush(c,r,col,c2,n=15,seed=1,L=1.0,w=.3,flat=.75,core=True): # a crown of pointed leaves round a dark heart
    rn=random.Random(seed);c=np.array(c,float);P=[rock(r*.80,dark(col,.22),seed,sq=(1,flat,1),jag=.16).move(*c)] if core else []
    for i in range(n):
        y=1-(i+.5)/n*1.62;q=math.sqrt(max(0,1-y*y));a=i*2.39996+rn.random()*.4;d=np.array([math.cos(a)*q,y*flat,math.sin(a)*q]);k=r*rn.uniform(.95,1.25)*L;b=c+d*r*.42;e=c+d*k*1.12+np.array([0,-.16*k*(1-y),0]);P.append(shard(b,e,r*w*rn.uniform(.85,1.2),col if i%3 else mix(col,c2,.5),c2))
    return P
def trunk(pts,r,col,sides=7,per=3,root=True,tw=40):
    P=[loft(pts,r,col,sides=sides,per=per,twist=tw,sharp=22,tip=light(col,.12))];b=np.array(pts[0],float)
    if root: P+=[loft([b+[0,r[0]*1.1,0],b+[math.cos(a)*r[0]*1.1,r[0]*.42,math.sin(a)*r[0]*1.1],b+[math.cos(a)*r[0]*2.0,-.25,math.sin(a)*r[0]*2.0]],[r[0]*.5,r[0]*.42,.05],col,sides=5,per=2,sharp=20) for a in(.4,2.1,3.6,5.0)]
    return P
def base(r,h,col,n=10,y=0,step=.86,rim=1.12): return lathe([(r*rim,0),(r*rim,h*.35),(r*1.0,h*.55),(r*.98,h),(0,h)],col,n,sharp=20).bevel(.12).move(0,y,0)
def post(x,z,y0,y1,r,col,cap=GOLD,foot=STONE2,n=9): return [lathe([(r*1.02,y0),(r,y0+(y1-y0)*.5),(r*.94,y1)],col,n,sharp=30).move(x,0,z),lathe([(r*1.7,y0-.05),(r*1.7,y0+r*.7),(r*1.25,y0+r*1.1),(r*1.0,y0+r*1.1)],foot,8,sharp=20).move(x,0,z),lathe([(r*1.0,y1-r*.2),(r*1.35,y1-r*.4),(r*1.35,y1-r*1.1),(r,y1-r*1.3)],cap,n).move(x,0,z)]
def beam(a,b,h,w,col,rise=0,n=4,flare=0): # a long timber, curved up at its ends if wanted
    a,b=np.array(a,float),np.array(b,float);P=[a+(b-a)*i/n+np.array([0,rise*(2*i/n-1)**2,0]) for i in range(n+1)];return loft(P,[(w/2*1.18,h/2*1.18*(1+flare*(2*i/n-1)**2)) for i in range(n+1)],col,sides=4,sec=[(.85,.85),(-.85,.85),(-.85,-.85),(.85,-.85)],up=(0,1,0),per=1,sharp=20)
def roof(w,d,h,y,col=ROOF,trim=ROOF2,lift=1.4,gable=IVORY,ridge=True,x0=0,z0=0,tiles=2.0,curve=1.7): # swept gabled roof with rolls of tiles
    P=[];nx=max(6,int(w/6)*2);up=lambda x:lift*abs(2*x/w)**3
    def S(s): return lambda u,v:((u-.5)*w*(1-.05*v),y+h*v**curve+up((u-.5)*w)*(1-v)**1.5,s*d/2*(1-v))
    for s in(-1,1):
        f=S(s);P.append(sheet(f if s<0 else (lambda u,v,f=f:f(1-u,v)),nx,5,.5,col,sharp=30,rim=.7))
        n=max(5,int(w/tiles))
        for i in range(n+1): u=i/n;P.append(loft([np.array(f(u,v))+[0,.12,0] for v in(0,.25,.5,.75,1)],[.30,.27,.24],light(col,.13),sides=5,per=1,up=(1,0,0),sharp=50));P.append(slab(ring(6)*[.38,.38],.25,trim).rot(0,0 if s<0 else 180,0).move(*(np.array(f(u,0))+[0,.05,s*.12])))
        P.append(loft([np.array(f(u,0))+[0,-.35,-s*.15] for u in np.linspace(0,1,nx+1)],[(.32,.34)]*3,trim,sides=4,per=1,sharp=20))
        for q in(0,1): P.append(loft([np.array(f(q,v))+[(.15 if q else -.15),.28,0] for v in(0,.2,.4,.6,.8,1)],[.52,.42,.42],trim,sides=6,per=2));e=np.array(f(q,0));o=np.array([1.0 if q else -1.0,0,s*1.0]);P.append(horn([e+[0,.25,0],e+o*.7+[0,.7,0],e+o*1.0+[0,1.7,0]],.42,GOLD))
    if ridge:
        P.append(beam((-w*.5,y+h+.35,0),(w*.5,y+h+.35,0),1.2,1.0,trim,rise=.7,n=6))
        for s in(-1,1): P+=[loft([(s*w*.49,y+h+.6,0),(s*w*.53,y+h+1.8,0),(s*w*.475,y+h+3.0,0),(s*w*.44,y+h+3.5,0)],[(.6,.5),(.52,.42),(.3,.24),(.02,.02)],GOLD,sides=6),*[slab([(0,-.4),(1.1,.5),(0,.5)],.16,GOLD).scale(s,1,1).move(s*(w*.51),y+h+1.6+.5*i,0) for i in(0,1)]]
    for s in(-1,1): P.append(slab([(-d/2*.86,y+.1),(d/2*.86,y+.1),(d/2*.42,y+h*.42),(0,y+h*.93),(-d/2*.42,y+h*.42)],.5,gable).rot(0,90,0).move(s*w*.46,0,0));P.append(slab([(0,-.9),(.5,0),(0,.9),(-.5,0)],.3,GOLD,ridge=.1).rot(0,90,0).move(s*(w*.46+.3),y+h*.6,0))
    return [p.move(x0,0,z0) for p in P]
def hip(w,h,y,col,trim,lift=1.2,curve=1.8,n=4,top=.12): # square roof with flying corners
    def fn(a,t):
        k=max(abs(math.sin(a)),abs(math.cos(a)));r=w/2*(1-(1-top)*t)/k;c=(1/k-1)/.4142;return (math.sin(a)*r,y+h*t**curve+lift*c**2.2*(1-t)**2.0,-math.cos(a)*r)
    P=[tube(fn,24,5,col,sharp=30).shade(1,.86,1.12)]
    for q in range(4):
        a=q*pi/2+pi/4;P.append(loft([np.array(fn(a,t))+[0,.18,0] for t in(0,.2,.4,.6,.8,1)],[.42,.34,.3],trim,sides=5,per=2));e=np.array(fn(a,0));o=np.array([math.sin(a),0,-math.cos(a)]);P.append(horn([e,e+o*.9+[0,.5,0],e+o*1.3+[0,1.6,0]],.36,GOLD))
        for i in range(-3,4): b=q*pi/2+math.atan(i/4.2);P.append(loft([np.array(fn(b,t))+[0,.08,0] for t in(0,.3,.65,1)],[.22,.2,.12],light(col,.14),sides=4,per=1,sharp=50))
        P.append(loft([np.array(fn(q*pi/2-pi/4+pi/2*i/6,0))+[0,-.25,0] for i in range(7)],[(.26,.3)]*3,trim,sides=4,per=1))
    return P
def lantern(at,s=1,col=PAPER,frame=NIGHT): # ribbed paper with a tassel
    n=7;b=lathe([(.45,1.0)]+[(.92*math.sin(pi*(.2+.6*i/(n-1)))**.6-(.07 if i%2 else 0),.86-1.72*i/(n-1)) for i in range(n)]+[(.45,-1.0)],col,10,mat='glow',sharp=24).scale(s).move(*at);return [b],[lathe([(.45,.12),(.6,.05),(.6,-.12),(.42,-.18)],frame,10).scale(s).move(at[0],at[1]+q*1.0*s,at[2]) for q in(-1,1)]+[lathe([(0,.0),(.14,-.1),(.2,-1.0),(0,-1.0)],RED,6).scale(s).move(at[0],at[1]-1.1*s,at[2]),loft([(at[0],at[1]+1.1*s,at[2]),(at[0],at[1]+2.0*s,at[2])],[.05*s]*2,frame,sides=4,per=1)]
def hang(b,at,s=1,col=PAPER):
    n=sum(k.startswith('Lamp') for k in b.f.J);b=Pen(b.f,b.f.joint(f'Lamp{n+1}',(at[0],at[1]+2*s,at[2]),'Body'));g,o=lantern(at,s,col);b(*o);b.glow(col,*g)
def shoji(b,x,y,z,w,h,cols=3,rows=4,col=PAPER,frame=TIMBER,t=0): # a glowing paper wall in a lattice
    b.glow(col,slab([(-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2)],.2,col,'glow').move(x,y,z),t=t)
    for i in range(cols+1): b(block(.32 if i in(0,cols) else .18,h,.5,frame,bev=0).move(x-w/2+w*i/cols,y,z-.05))
    for i in range(rows+1): b(block(w,.32 if i in(0,rows) else .18,.5,frame,bev=0).move(x,y-h/2+h*i/rows,z-.05))
def torii(b,w,h,t,col,cap,plate=GOLD,glow=None,rope_=True):
    for s in(-1,1): b(loft([(s*(w/2+t*.35),0,0),(s*(w/2+.02*t),h*.5,0),(s*w/2-s*t*.2,h*.97,0)],[t*.62,t*.52,t*.46],col,sides=10,per=2),lathe([(t*.95,-.1),(t*.95,t*.5),(t*.72,t*1.0),(t*.6,t*1.0)],cap,8,sharp=18).move(s*(w/2+t*.35),0,0),lathe([(t*.5,.2*t),(t*.66,.1*t),(t*.66,-.2*t),(t*.5,-.3*t)],GOLD,10).move(s*(w/2-t*.1),h*.70,0))
    b(beam((-w/2-t*1.2,h*.80,0),(w/2+t*1.2,h*.80,0),t*.75,t*.62,col),beam((-w/2-t*2.0,h*.985,0),(w/2+t*2.0,h*.985,0),t*.82,t*.95,col,rise=t*.7,n=8),beam((-w/2-t*2.4,h*.985+t*.72,0),(w/2+t*2.4,h*.985+t*.72,0),t*.62,t*1.45,cap,rise=t*.95,n=8,flare=.25))
    b(*[horn([(s*(w/2+t*2.4),h*.985+t*1.65,0),(s*(w/2+t*3.0),h*.985+t*2.1,0),(s*(w/2+t*3.3),h*.985+t*3.0,0)],t*.42,GOLD) for s in(-1,1)])
    pl=[slab([(-t*.8,-h*.085),(t*.8,-h*.085),(t*.9,h*.085),(-t*.9,h*.085)],t*.8,cap).bevel(.1).move(0,h*.892,0)];b(*pl);q=slab([(0,-h*.062),(t*.55,0),(0,h*.062),(-t*.55,0)],t*1.0,plate,ridge=t*.12).move(0,h*.892,0);(b.glow(glow,q) if glow else b(q))
    if rope_: b(loft([(-w/2,h*.76,-t*.35),(-w*.25,h*.70,-t*.6),(0,h*.68,-t*.7),(w*.25,h*.70,-t*.6),(w/2,h*.76,-t*.35)],[t*.16,t*.3,t*.16],rgb(236,214,150),sides=7,per=4,twist=1400,sec=[(1,0),(.55,.5),(.2,1),(-.55,.6),(-1,0),(-.5,-.6),(0,-1),(.6,-.5)],sharp=60),*[slab([(-.28,0),(.12,0),(.12,-.7),(.42,-.7),(.42,-1.5),(.16,-1.5),(.16,-2.3),(-.24,-2.3),(-.24,-1.35),(.02,-1.35),(.02,-.8),(-.28,-.8)],.06,rgb(255,252,244)).scale(t*.5).move(x*w,h*(.67+.9*x*x*.5),-t*.7) for x in(-.3,-.1,.1,.3)])
def ringg(n,r,w,d,c,col,mat='solid',mark=None): # a stone or light ring standing up
    P=[slab([(-w/2,-(math.pi*r/n)*1.02),(w/2,-(math.pi*r/n)*.94),(w/2,(math.pi*r/n)*.94),(-w/2,(math.pi*r/n)*1.02)],d*(1+.12*(i%2)),col if i%2 else mix(col,NIGHT,.18),mat).bevel(.10 if mat=='solid' else .02).move(-r,0,0).rot(0,0,i/n*360).move(*c) for i in range(n)];return P
def swirl(r,c,cols,arms=5,t=.35,turn=1.6): # a turning door of light
    P=[]
    for i in range(arms):
        a0=i/arms*2*pi;pts=[(c[0]+math.cos(a0+turn*k*2)*r*(1-k)**.85,c[1]+math.sin(a0+turn*k*2)*r*(1-k)**.85,c[2]-.8*k) for k in np.linspace(0,.97,9)];P.append((cols[i%len(cols)],loft(pts,[(r*.05,.06),(r*.24,.12),(r*.2,.12),(.03,.03)],cols[i%len(cols)],sides=6,up=(0,0,1),per=2)))
    return P
def door(b,r,c,cols,back,t=.4):
    b=Pen(b.f,b.f.joint('Swirl',c,'Body'));b.glow(back,lathe([(0,.15),(r*.6,.1),(r,0),(r*.6,-.1),(0,-.15)],back,28).rot(90,0,0).move(*c),t=t,mat='spirit')
    for col,p in swirl(r*.98,(c[0],c[1],c[2]-.25),cols): b.glow(col,p)
# --- trees ----------------------------------------------------------------------------------------------------------------
def crown(f,at): f.joint('Sway',at,'Body');return Pen(f,'Sway')
def tree_sakura():
    f=kit('tree_sakura');b=Pen(f);K=rgb(96,62,60);A=rgb(255,166,200);B=rgb(255,226,238);b(*trunk([(0,-.4,0),(.5,2.6,.2),(-.4,5.4,0),(.5,8.6,.2)],[1.25,.85,.7,.5],K));s=crown(f,(0,5.4,0))
    T=[(.4,14.6,.2,4.0),(4.9,11.6,.8,3.3),(-4.6,12.0,-.8,3.4),(1.0,11.0,4.4,3.0),(-1.0,11.4,-4.3,3.0)];s(*[loft([(-.3+.2*i,5.2+.4*i,0),((x-.2)*.45,y*.72,z*.4),(x*.86,y-r*.5,z*.86)],[.5,.32,.14],K,sides=5,per=2) for i,(x,y,z,r) in enumerate(T)])
    for i,(x,y,z,r) in enumerate(T): s(*bush((x,y,z),r,A if i%2 else mix(A,B,.35),B,15,i+3,w=.30,flat=.66))
    s(*[shard((x,y,z),(x+.5,y-.35,z+.3),.16,A,B) for x,y,z in((3.2,7.6,1.6),(-3.0,8.0,1.2),(1.8,6.6,-2.4),(-1.6,7.0,3.0))]);return f
def tree_bamboo():
    f=kit('tree_bamboo');b=Pen(f);G=[rgb(116,182,74),rgb(150,204,92)];s=crown(f,(0,0,0));L=[rgb(70,164,74),rgb(126,212,96)]
    for i in range(6):
        h=13+(i*7)%8;x,z=math.cos(i*1.4)*2.4,math.sin(i*1.4)*2.4;lean=np.array([x*.16,1,z*.16]);P=s;n=int(h/2.6)
        for k in range(n): a=np.array([x,0,z])+lean*(k*2.6-.3);q=a+lean*2.6;r=.46*(1-.35*k/n);P(loft([a,a+lean*.18,a+lean*2.4,q],[r*1.22,r,r*.96,r*1.2],G[(i+k)%2],sides=7,per=1,sharp=30))
        top=np.array([x,0,z])+lean*n*2.6
        for k in range(3):
            c=np.array([x,0,z])+lean*(n*2.6-1.4-k*2.6);a0=i*1.1+k*2.0
            for j in range(4): a=a0+j*.55;d=np.array([math.cos(a),-.18-.12*j%2,math.sin(a)]);P(shard(c+d*.3,c+d*(3.6-.5*k),.55,L[(j+k)%2],light(L[1],.3)))
        P(shard(top,top+lean*2.2,.4,L[1]))
    return f
def tree_ember():
    f=kit('tree_ember');b=Pen(f);K=rgb(58,42,50);O=rgb(255,120,44);Y=rgb(255,206,96);b(*trunk([(0,-.4,0),(.9,4.4,0),(-.6,8.4,.5),(1.4,12.6,0),(1.0,15.4,-.6)],[1.55,1.05,.8,.42,.04],K,sides=6,tw=90),*[loft(p,[.62,.4,.04],K,sides=5,per=3,sharp=18) for p in([(.2,6,0),(3.4,8.6,.6),(5.6,12.8,-.5)],[(-.4,7.6,.4),(-3.6,9.8,0),(-5.0,13.6,1.1)],[(.4,9.6,.2),(.9,11.6,3.2),(.4,14.2,4.2)],[(0,9.0,0),(-.6,10.8,-3.0),(.6,13.4,-4.0)])])
    b.glow(O,*[loft([(x0,y0,z0),(x1,y1,z1),(x2,y2,z2)],[(.04,.05),(.16,.12),(.03,.03)],O,sides=4,per=2) for x0,y0,z0,x1,y1,z1,x2,y2,z2 in((.7,1,-1.3),(1.2,3.0,-.95),(.7,5,-.75)) and [(.2,.6,-1.5,1.0,2.8,-1.05,.5,5.2,-.85),(1.3,1.2,.8,1.7,3.4,.55,.9,5.4,.55),(-1.1,1.0,.6,-.2,3.6,.75,-.7,6,.7)]]);s=crown(f,(0,8,0))
    for i,(x,y,z,k) in enumerate(((1.1,14.4,-.4,1.25),(5.4,12.2,-.4,1.1),(-4.8,13.0,1.0,1.15),(.5,13.6,4.0,1),(.5,12.8,-3.8,1))):
        for j in range(6): a=j/6*2*pi+i;d=np.array([math.cos(a),0,math.sin(a)]);c=O if j%2 else Y;s.glow(c,flame([np.array([x,y-.6,z]),np.array([x,y+.3,z])+d*1.25*k,np.array([x,y+1.8*k,z])+d*1.0*k,np.array([x,y+(3.2+.5*(j%2))*k,z])+d*1.7*k],.72*k,c,per=2,sides=5,up=(d[0],0,d[2])))
    return f
def pad(c,r,h,col,c2,n=7,seed=1): # a tier of pine needles
    rn=random.Random(seed);c=np.array(c,float);V=[c+[0,h,0],c+[0,-h*.12,0]];F=[];C=[c2,dark(col,.5)]
    for i in range(2*n): a=i/(2*n)*2*pi+seed;k=r*(1 if i%2==0 else .66)*rn.uniform(.88,1.12);V.append(c+[math.cos(a)*k,(-h*.42 if i%2==0 else 0)+rn.uniform(-.1,.1)*h,math.sin(a)*k]);C.append(light(col,.12) if i%2==0 else col)
    for i in range(2*n): j=(i+1)%(2*n);F+=[(0,2+j,2+i),(1,2+i,2+j)]
    p=Piece(V,F,sharp=16);p.C=np.array(C);return p.fix()
def tree_storm():
    f=kit('tree_storm');b=Pen(f);K=rgb(104,74,64);A=rgb(38,116,106);B=rgb(96,190,158);b(*trunk([(0,-.4,0),(1.7,3.8,0),(.1,7.6,.4),(2.2,11.4,0),(4.0,13.2,-.2)],[1.25,.9,.72,.46,.2],K,sides=7,tw=70),*[loft(p,[.42,.28,.12],K,sides=5,per=3) for p in([(.4,7,.4),(-2.0,7.8,1.0),(-3.6,9.2,1.6)],[(1.2,9.6,.2),(3.6,8.2,-1.0),(5.6,8.6,-1.8)],[(1.0,9.0,.2),(.8,10.4,-2.0),(.6,11.4,-2.8)])]);s=crown(f,(.6,8,.2))
    for i,(x,y,z,r) in enumerate(((3.8,13.4,0,4.2),(-3.4,9.4,1.6,3.4),(5.6,8.8,-1.8,3.2),(.6,11.4,-2.8,2.9))): s(pad((x,y,z),r,1.5,A,B,8,i+1),pad((x+.3,y+1.05,z),r*.66,1.35,mix(A,B,.3),B,7,i+5),pad((x+.45,y+1.95,z),r*.34,1.1,mix(A,B,.5),light(B,.2),6,i+9))
    return f
def tree_moon():
    f=kit('tree_moon');b=Pen(f);K=rgb(74,58,100);A=rgb(142,100,224);B=rgb(214,190,255);Y=rgb(255,236,170);b(*trunk([(0,-.4,0),(-.8,3.4,.2),(.5,6.8,0),(0,9.6,0)],[1.2,.8,.62,.4],K));s=crown(f,(0,8,0))
    T=[(0,12.6,0,3.7),(3.6,10.8,1.6,2.7),(-3.6,11.0,.2,2.8),(.6,10.6,-3.6,2.6)];s(*[loft([(0,7,0),(x*.5,y*.8,z*.5),(x*.9,y-r*.4,z*.9)],[.42,.28,.12],K,sides=5,per=2) for x,y,z,r in T]);
    for i,(x,y,z,r) in enumerate(T): s(*bush((x,y,z),r,A if i%2==0 else mix(A,B,.3),B,12,i+20,w=.3,flat=.6))
    for i in range(12): # hanging strands with drops of light
        a=i/12*2*pi+.2;r=4.4+.9*(i%3);y=10.6-.5*(i%2);l=3.6+1.3*(i%3);p=[(math.cos(a)*r*.8,y+.9,math.sin(a)*r*.8),(math.cos(a)*r*1.1,y-l*.3,math.sin(a)*r*1.1),(math.cos(a+.1)*r*1.06,y-l*.7,math.sin(a+.1)*r*1.06),(math.cos(a)*r*1.14,y-l,math.sin(a)*r*1.14)];s(loft(p,[(.12,.05),(.34,.07),(.28,.06),(.05,.03)],A if i%2 else B,sides=4,per=2,up=(math.cos(a),0,math.sin(a)),tip=B))
        if i%2==0: s.glow(Y,lathe([(0,.45),(.22,0),(0,-.45)],Y,5,sharp=5).move(p[-1][0],p[-1][1]-.35,p[-1][2]))
    return f
def tree_celestial():
    f=kit('tree_celestial');b=Pen(f);W_=rgb(255,246,228);A=rgb(255,206,96);B=rgb(255,246,196);b(*trunk([(0,-.4,0),(.7,3.2,.3),(-.5,6.6,-.2),(.2,10.4,0)],[1.1,.74,.6,.42],W_,tw=120),lathe([(.86,.4),(1.12,.2),(1.12,-.2),(.86,-.4)],GOLD,12).move(.65,3.0,.25),lathe([(.7,.3),(.94,.15),(.94,-.15),(.7,-.3)],GOLD,12).move(-.45,6.6,-.2));s=crown(f,(0,8,0))
    T=[(0,14.0,0,3.6),(4.0,11.6,0,2.7),(-4.0,11.8,.6,2.7),(0,11.4,-3.8,2.5),(.4,11.0,3.7,2.4)];s(*[loft([(0,8,0),(x*.5,y*.8,z*.5),(x*.9,y-r*.4,z*.9)],[.4,.26,.12],W_,sides=5,per=2) for x,y,z,r in T])
    for i,(x,y,z,r) in enumerate(T): s(*bush((x,y,z),r,A,B,14,i+40,w=.36,flat=.62))
    s.glow(rgb(255,236,150),*halo((0,17.6,0),1.9,rgb(255,236,150),rays=8,ray=.7,w=.18));return f
def rocks():
    f=kit('rocks');b=Pen(f);M_=rgb(112,176,88);b(rock(2.6,STONE,3,sq=(1.05,.95,.9),jag=.22).move(0,1.3,0),rock(1.8,STONE2,5,sq=(1,.8,1)).move(2.6,.7,1.0),rock(1.4,STONE2,7,sq=(1,.8,1)).move(-2.4,.5,-1.0),rock(.9,STONE,9).move(.5,.3,-2.6),rock(2.0,M_,11,sq=(1.05,.3,.9),jag=.2).move(.1,3.0,0),*[shard((2.4+.3*math.cos(i),1.6,1+.3*math.sin(i)),(2.4+math.cos(i)*1.1,2.7,1+math.sin(i)*1.1),.2,M_,light(M_)) for i in range(0,6)],*[shard((-2.6,.2,.6),(-2.6+math.cos(i)*1.2,1.5,.6+math.sin(i)*1.2),.2,M_,light(M_)) for i in range(0,6)]);return f
def flowers():
    f=kit('flowers');b=Pen(f);s=crown(f,(0,0,0));G=rgb(84,170,78);C_=[rgb(255,140,186),rgb(255,222,110),rgb(250,250,255),rgb(170,150,255)]
    for i in range(8):
        a,r=i*2.4,.5+i*.36;x,z=math.cos(a)*r,math.sin(a)*r;h=1.6+.5*(i%3);c=C_[i%4];s(loft([(x,-.1,z),(x+.12,h*.5,z),(x,h,z)],[.09,.07,.05],G,sides=4,per=2),*[shard((x,h,z),(x+math.cos(k*1.256+i)*.62,h+.28,z+math.sin(k*1.256+i)*.62),.2,c,light(c,.4),flat=.25) for k in range(5)],lathe([(0,.16),(.14,.04),(0,-.1)],GOLD,6).move(x,h+.08,z),shard((x,.2,z),(x+.7,.9,z+.3),.16,G,light(G)))
    s(*[shard((math.cos(i*.7)*1.6,-.1,math.sin(i*.7)*1.6),(math.cos(i*.7)*2.3,1.1+.3*(i%2),math.sin(i*.7)*2.3),.16,G,light(G)) for i in range(9)]);return f
# --- things that stand about -----------------------------------------------------------------------------------------------
def lamp():
    f=kit('lamp');b=Pen(f);b(lathe([(1.45,0),(1.45,.4),(1.15,.75),(.7,.95),(.52,1.3),(.44,2.6),(.5,3.9),(.72,4.3),(1.35,4.75),(1.4,5.05),(0,5.05)],STONE,6,sharp=16).bevel(.05),*[block(.24,1.75,.24,STONE2,bev=0).move(x*.82,5.95,z*.82) for x in(-1,1) for z in(-1,1)],*hip(3.9,1.5,6.75,STONE2,dark(STONE2,.3),lift=.7,top=.1),lathe([(.0,1.3),(.22,.95),(.42,.5),(.3,.15),(.5,0)],STONE,8).move(0,8.1,0),rock(.5,rgb(118,176,92),3,sq=(1.5,.4,1)).move(-.8,.75,.7));b.glow(PAPER,lathe([(.5,.85),(.72,.5),(.72,-.5),(.5,-.85)],PAPER,8).move(0,5.95,0));return f
def bannerk():
    f=kit('banner');b=Pen(f);b(*post(0,0,0,14,.38,TIMBER),beam((-2.8,13.0,-.3),(2.8,13.0,-.3),.5,.5,TIMBER,rise=.5),lathe([(0,1.4),(.3,1.0),(.62,.4),(.4,.1),(.62,0),(.3,-.3)],GOLD,8).move(0,14.2,0));s=Pen(f,f.joint('Sway',(0,12.8,-.5),'Body'))
    fn=lambda u,v:((u-.5)*4.4*(1-.05*math.sin(v*5)),12.8-8.2*v+(abs(u-.5)*2)*1.3*max(0,v-.8)*5*-1+.0,-.55-.32*math.sin(v*5+u*1.4)*v);s(sheet(fn,8,9,.1,RED).shade(1,.68,1.08),*[loft([np.array(fn(q,j/9))+[0,0,-.04] for j in range(10)],[.1]*2,GOLD,sides=4,per=1) for q in(0,1)],loft([np.array(fn(j/8,1))+[0,0,-.03] for j in range(9)],[.11]*3,GOLD,sides=4,per=1),*[slab([(math.sin(a)*r,math.cos(a)*r) for a in np.arange(16)/16*2*pi],.08,c).move(0,9.8,-.9-.06*k) for k,(r,c) in enumerate(((1.45,IVORY),(1.2,DRED)))],curl((0,9.75,-1.05),.66,.34,IVORY,1.5,.4,flat=.2));return f
def monument():
    f=kit('monument');b=Pen(f);S=rgb(204,208,226);D=rgb(140,146,176);G=rgb(104,206,255)
    b(base(10,2,STONE,14,0,rim=1.0),base(8.2,1.5,STONE2,14,2.0,rim=1.0));b(*[leaf(4.6,1.5,rgb(255,190,212) if i%2 else rgb(255,226,236),bend=.8).rot(-52-14*(i%2),0,0).rot(0,i*360/16,0).move(math.sin(math.radians(i*22.5))*-6.6,3.5,math.cos(math.radians(i*22.5))*-6.6*-1*-1) for i in range(16)])
    c=Clay().ball((0,5.0,.2),(5.0,1.5,4.0)).limb((3.6,5.0,-.6),(.8,4.7,-3.6),1.5,1.0,.6).limb((-3.6,5.0,-.6),(-.8,4.9,-3.2),1.5,1.0,.6).ball((0,8.0,.6),(2.9,3.4,2.1),k=.8).ball((0,11.4,.4),(3.7,2.1,2.0),k=.9).limb((3.5,11.8,.3),(4.5,8.6,-.4),1.25,1.0,.5).limb((-3.5,11.8,.3),(-4.5,8.6,-.4),1.25,1.0,.5).limb((4.5,8.6,-.4),(1.1,7.3,-3.3),1.0,.6,.4).limb((-4.5,8.6,-.4),(-1.1,7.3,-3.3),1.0,.6,.4).ball((0,7.2,-3.5),(1.4,.55,.8),k=.4).limb((0,12.6,.3),(0,14.4,.1),1.1,1.0,.4);b(c.mesh(1700,70,S,sharp=40))
    b(*[sheet(lambda u,v,s=s:(s*(.2+3.6*u+.5*v),12.9-6.2*v-.9*u,-1.55-.9*math.sin(v*2.4)+1.6*u*u),6,7,.25,D) for s in(-1,1)],*[loft([(s*.35,12.9,-1.6),(s*.4,9.8,-2.55),(s*1.0,7.0,-2.2)],[(.2,.16)]*3,GOLD,sides=5) for s in(-1,1)],*beads(15,2.6,2.0,(0,12.6,-.1),.42,[rgb(130,70,56),GOLD],drop=1.2))
    H=[p.move(0,-Y,0).scale(1.75).move(0,16.4,-.2) for p in(skull_back(S),face(S,brow=.08,cheek=.05,nose=.2,snarl=0))];b(*H,*[loft([(s*.35,16.62,-2.12),(s*.85,16.45,-2.08),(s*1.35,16.7,-1.8)],[.03,.09,.03],NIGHT,sides=4) for s in(-1,1)],*[p for s in(-1,1) for p in(loft([(s*1.75,17.0,0),(s*2.2,16.2,.1),(s*1.9,14.8,.1)],[(.25,.45),(.32,.5),(.24,.3)],S,sides=6),)],lathe([(0,3.2),(.55,2.9),(.8,2.3),(.5,1.75),(1.15,1.5),(1.9,.8),(2.05,.1)],D,14,wave=lambda a,y:1+.04*math.cos(a*14)).move(0,17.3,.15),lathe([(.56,.18),(.72,0),(.56,-.18)],GOLD,12).move(0,19.05,.15))
    b.glow(G,gem((0,17.7,-2.2),.42,G),*crystalset((0,8.2,-4.2)));b.glow(rgb(255,236,170),*halo((0,17.2,3.6),6.4,rgb(255,236,170),rays=22,ray=1.8,w=.5,inner=.6))
    b.glow(G,*[loft([(k*.6,y+1.4,4.4),(k*w*.7,y+1.7,4.0),(k*w,y+.7,1.0),(k*w*.88,y-.6,-1.6),(k*w*.62,y-1.5,-3.2)],[(.4,.5),(.46,.62),(.4,.55),(.28,.36),(.02,.03)],G,sides=6,up=(0,1,0),mat='bone') for i in range(5) for k in(-1,1) for y,w in((6.6+i*2.5,7.8-abs(i-1.5)*.7),)],*[lathe([(0,.9),(.8,.6),(1.0,0),(.8,-.6),(0,-.9)],G,7,mat='bone').move(0,5+i*2.1,4.7) for i in range(8)],t=.15,mat='bone');return f
def crystalset(c): return [lathe([(0,1.9),(.75,.5),(.75,-.5),(0,-1.9)],rgb(150,236,255),6,sharp=8).move(*c)]
def pedestal():
    f=kit('pedestal');b=Pen(f);b(base(4.3,1.0,STONE2,8,0),lathe([(3.7,1.0),(3.3,1.6),(3.0,2.6),(3.5,3.4),(4.3,3.7),(4.3,4.2),(3.9,4.4),(0,4.4)],STONE,8,sharp=18).bevel(.08),*[slab([(-.8,-.9),(.8,-.9),(.6,.8),(-.6,.8)],.3,IVORY,ridge=.06).rot(-9,0,0).move(0,2.4,-3.05).rot(0,45*i+22.5,0) for i in range(8)],*[slab([(0,-.5),(.36,0),(0,.5),(-.36,0)],.3,GOLD,ridge=.12).rot(-9,0,0).move(0,2.4,-3.25).rot(0,45*i+22.5,0) for i in range(8)],lathe([(3.9,.0),(3.9,.16),(3.6,.2),(3.5,.06),(0,.06)],GOLD,24).paint(lambda v,c:dark(STONE2,.2) if math.hypot(v[0],v[2])<3.4 else c).move(0,4.4,0));b.glow(rgb(130,220,255),*[slab([(math.sin(a)*(1.0 if k%2 else .4),math.cos(a)*(1.0 if k%2 else .4)) for k,a in enumerate(np.arange(8)/8*2*pi)],.1,rgb(130,220,255)).rot(90,0,0).scale(2.6,1,2.6).move(0,4.45,0)]);return f
def awakenUp():
    f=kit('awakenUp');b=Pen(f);b(base(13,1.6,STONE,12,rim=1.0),base(10.4,1.1,STONE2,12,1.6,rim=1.0))
    for x in(-8,8):
        for z in(-6,6): b(*post(x,z,2.6,17,.85,RED))
    b(*[beam((-10.4,16.4,z),(10.4,16.4,z),1.3,1.2,DRED,rise=.3) for z in(-6,6)],*[beam((x,15.4,-8),(x,15.4,8),1.1,1.1,DRED) for x in(-8,8)],beam((0,16.6,-8),(0,16.6,8),1.5,1.4,DRED),*roof(25,20,6.6,17.4,rgb(196,84,44),rgb(120,40,34),lift=2.2));B=rgb(188,132,60)
    s=Pen(f,f.joint('Bell',(0,15.8,0),'Body'));s(lathe([(3.95,5.6),(4.1,6.1),(3.7,6.7),(3.45,8.2),(3.3,10.2),(2.9,12.0),(1.9,13.4),(.7,13.9),(0,14.0)],B,24),*[lathe([(r+.05,.22),(r+.22,.1),(r+.22,-.1),(r+.05,-.22)],light(B,.3),24).move(0,y,0) for y,r in((6.9,3.62),(9.3,3.36),(11.4,3.02))],*[lathe([(0,.3),(.24,.16),(.28,0)],GOLD,6).rot(-90,0,0).move(0,10.2+.6*(k%2)+.0,-3.32).rot(0,k*22.5,0) for k in range(16)],loft([(-1.0,13.6,0),(-.9,14.9,0),(0,15.6,0),(.9,14.9,0),(1.0,13.6,0)],[.34]*3,GOLD,sides=7),*[slab([(-.5,-1.1),(.5,-1.1),(.5,1.1),(-.5,1.1)],.1,rgb(255,246,220)).rot(0,k*90+45,0).move(math.sin(math.radians(k*90+45))*-3.6,8.0,math.cos(math.radians(k*90+45))*-3.6) for k in range(4)]);s.glow(rgb(255,170,70),flame([(0,7.4,-3.7),(.35,8.0,-3.9),(-.1,8.8,-3.85),(.3,9.7,-3.6)],.7,rgb(255,170,70)))
    b(loft([(5.2,8.4,0),(12.6,8.6,0)],[.72,.72],TIMBER,sides=8,per=1),*[lathe([(.74,.2),(.9,.1),(.9,-.1),(.74,-.2)],GOLD,8).rot(0,0,90).move(x,8.45,0) for x in(5.6,8.6,11.8)],*[loft([(x,8.6,0),(x-.4,16,0)],[.08,.08],rgb(226,204,150),sides=4,per=1) for x in(7,11)])
    for i in range(8): a=i/8*2*pi+.39;p=(math.cos(a)*11.4,0,math.sin(a)*11.4);c=rgb(255,150,50) if i%2 else rgb(255,210,90);b(lathe([(.4,1.5),(.5,2.2),(1.1,3.1),(1.2,3.4),(0,3.2)],NIGHT,7,sharp=18).move(*p));b.glow(c,*[flame([(p[0]+math.cos(k)*.3,3.2,p[2]+math.sin(k)*.3),(p[0]+math.cos(k)*.7,3.9,p[2]+math.sin(k)*.7),(p[0]+math.cos(k)*.3,4.9,p[2]+math.sin(k)*.3),(p[0]+math.cos(k)*.6,5.9,p[2]+math.sin(k)*.6)],.42,c,per=2,sides=5) for k in(0,2.1,4.2)])
    return f
def scrollstand():
    f=kit('scrollstand');b=Pen(f);b(base(4.1,1,STONE2,8),*[slab([(-1.8,1.0),(1.8,1.0),(1.5,2.1),(1.1,2.5),(1.9,3.6),(2.3,4.6),(1.5,4.0),(.6,3.3),(-.6,3.3),(-1.5,4.0),(-2.3,4.6),(-1.9,3.6),(-1.1,2.5),(-1.5,2.1)],.8,RED).bevel(.08).rot(0,90,0).move(x,0,0) for x in(-3.2,3.2)],beam((-4.2,2.7,0),(4.2,2.7,0),.7,2.6,TIMBER),*[lathe([(0,.5),(.42,.3),(.5,0),(.42,-.3),(0,-.5)],GOLD,8).move(x,3.0,z) for x in(-3.75,3.75) for z in(-.9,.9)],sheet(lambda u,v:((u-.5)*5.6,3.12-.0*u,(v-.5)*2.9),4,3,.1,rgb(120,40,60)));return f
def foxstatue(x,z,s,S,cl):
    j=lambda a,b_,c:(x+a*s,b_*s+3.8,z+c*s);c=Clay().ball(j(0,1.2,.4),(1.15*s,1.3*s,1.2*s)).limb(j(0,1.6,-.1),j(0,3.0,-.5),.95*s,.6*s,.4).limb(j(.5,1.8,-.6),j(.45,.2,-1.0),.42*s,.3*s,.2).limb(j(-.5,1.8,-.6),j(-.45,.2,-1.0),.42*s,.3*s,.2).ball(j(0,3.8,-.7),(.78*s,.72*s,.75*s),k=.3).path([j(0,3.65,-1.2),j(0,3.5,-1.7),j(0,3.45,-2.05)],[.42*s,.26*s,.12*s],.25)
    return [c.mesh(520,46,S),*[q for a in(-1,1) for q in ear(j(a*.42,4.25,-.55),1.15*s,.34*s,S,cl,lean=14*a,back=6,turn=18*a)],*[loft([j(0,.6,1.3),j(.0+k*.7,1.6,2.3),j(k*1.1,3.4,2.4),j(k*1.0,4.8,1.6)],[.3*s,.62*s,.55*s,.02],S,sides=8,tip=cl) for k in(-.8,0,.8)],lathe([(.66*s,.2),(.84*s,.1),(.84*s,-.15),(.66*s,-.25)],cl,10).move(*j(0,2.7,-.45)),lathe([(0,.24),(.2,.1),(.24,-.1),(0,-.24)],GOLD,8).move(*j(0,2.45,-1.25))]
def summongate():
    f=kit('summongate');b=Pen(f);b(base(15,1.6,STONE,14,rim=1.0));torii(b,20,24,2.3,rgb(60,80,190),NIGHT,glow=rgb(140,226,255));C1,C2=rgb(120,220,255),rgb(190,150,255);b(*ringg(18,7.7,1.5,1.1,(0,10.6,.1),STONE2));door(b,7.0,(0,10.6,0),[C1,C2],rgb(74,64,180),t=.35)
    for x in(-13.4,13.4): b(lathe([(2.4,1.5),(2.4,2.4),(2.0,2.8),(2.0,3.4),(2.3,3.8),(0,3.8)],STONE2,8,sharp=18).bevel(.06).move(x,0,-5),*foxstatue(x,-5,1.25,IVORY,RED))
    return f
def fuser():
    f=kit('fuser');b=Pen(f);D=rgb(66,56,96);G=rgb(255,220,110);b(base(11,1.4,STONE,12,rim=1.0),lathe([(3.4,1.4),(3.0,2.2),(4.6,3.2),(5.9,5.2),(6.0,7.2),(5.4,8.6),(5.9,9.2),(5.9,9.8),(5.0,9.8),(4.7,8.8),(0,8.6)],D,20),*[lathe([(r+.02,.25),(r+.25,.12),(r+.25,-.12),(r+.02,-.25)],GOLD,20).move(0,y,0) for y,r in((5.0,5.75),(8.5,5.4))]);b.glow(G,lathe([(0,.3),(3.0,.2),(4.6,0),(4.6,-.3)],G,20).move(0,9.1,0))
    for i in range(3):
        a=i/3*2*pi+pi/2;d=np.array([math.cos(a),0,math.sin(a)]);b(loft([d*4.0+[0,4.6,0],d*6.6+[0,3.4,0],d*6.0+[0,1.4,0],d*7.4+[0,1.2,0]],[.75,.62,.5,.7],GOLD,sides=7),*[horn([d*5.6+[0,8.6,0],d*7.6+[0,10.2,0],d*7.2+[0,12.0,0]],.5,GOLD)]);c=d*8.6
        s=Pen(f,f.joint(f'Orb{i+1}',(c[0],13,c[2]),'Body'));s.glow(G,lathe([(0,1.9),(1.1,.7),(1.1,-.7),(0,-1.9)],G,6,sharp=8).move(c[0],13,c[2]));s(*[slab([(-.18,0),(.18,0),(0,1.5)],.2,GOLD).move(0,1.6,0).rot(0,0,q*90+45).move(c[0],13,c[2]) for q in range(4)])
    b.glow(rgb(255,200,80),*[loft([(math.cos(a)*4.2,9.2,math.sin(a)*4.2),(math.cos(a+.6)*3.4,11,math.sin(a+.6)*3.4),(math.cos(a+1.2)*2.0,12.6,math.sin(a+1.2)*2.0),(math.cos(a+1.6)*.6,14.6,math.sin(a+1.6)*.6)],[(.6,.2),(.7,.22),(.4,.16),(.02,.02)],rgb(255,200,80),sides=6) for a in(0,2.09,4.19)],t=.15)
    b(*[loft([(s*5.8,7.4,0),(s*7.6,7.6,0),(s*7.7,5.6,0),(s*5.9,5.4,0)],[.42]*3,GOLD,sides=7) for s in(-1,1)]);return f
def portal():
    f=kit('portal');b=Pen(f);C1,C2=rgb(214,130,255),rgb(130,210,255);b(base(13,1.6,STONE2,14,rim=1.0),base(10.2,1.0,STONE,14,1.6,rim=1.0),*ringg(22,11.2,2.9,3.0,(0,14,0),STONE2));b.glow(C1,*[slab([(-.5,-.9),(.5,-.9),(.5,.9),(-.5,.9)],3.5,C1,ridge=.1).move(-11.2,0,0).rot(0,0,i/11*360+8).move(0,14,0) for i in range(11)]);door(b,9.7,(0,14,0),[C1,C2],rgb(112,56,204),t=.3)
    for s in(-1,1): b(slab([(-2.2,1.8),(2.2,1.8),(1.7,8.6),(2.4,10.2),(.4,12.6),(-1.6,9.4)],4.4,NIGHT).scale(s,1,1).bevel(.14).move(s*11.0,0,0),*[horn([(s*(12.2+.2*k),8.6-k*2.4,-.5+.5*k),(s*(14.4+.1*k),9.8-k*2.4,-.5+.5*k),(s*(15.0),12.0-k*2.6,-.5+.5*k)],.8-.12*k,GOLD) for k in range(2)]);b.glow(C1,gem((s*11,6.0,-2.4),1.0,C1))
    b(*[horn([(s*1.0,25.2,0),(s*3.4,27.0,0),(s*4.0,30.0,0)],1.0,GOLD) for s in(-1,1)],lathe([(0,2.4),(1.2,1.0),(1.6,0),(1.2,-1.0),(0,-2.0)],NIGHT,8,sharp=18).move(0,26.2,0));b.glow(C2,gem((0,26.3,-1.6),1.0,C2));return f
def chest():
    f=kit('chest');b=Pen(f);b(base(9,1.2,STONE,12,rim=1.0));W=[(-5.4,1.4),(5.4,1.4),(5.9,6.0),(-5.9,6.0)];b(slab(W,7.2,RED).bevel(.12),*[block(1.2,5.1,7.7,GOLD,bev=.08).move(x,3.7,0) for x in(-4.6,0,4.6)],*[beam((-6.2,y,z),(6.2,y,z),.7,.5,GOLD) for y in(1.6,5.9) for z in(-3.75,3.75)])
    s=Pen(f,f.joint('Lid',(0,6.0,3.6),'Body'));s(tube(lambda a,t:((t-.5)*11.8,6.1+max(0,math.cos(a))*3.6,-math.sin(a)*3.75),16,2,RED,sharp=30),*[tube(lambda a,t,x=x:(x+(t-.5)*1.2,6.1+max(0,math.cos(a))*3.85,-math.sin(a)*4.0),16,1,GOLD,sharp=30) for x in(-4.6,0,4.6)],slab([(-1.1,1.2),(1.1,1.2),(1.1,-.6),(0,-1.6),(-1.1,-.6)],.7,GOLD,ridge=.1).move(0,6.0,-4.1));s.glow(rgb(255,244,170),gem((0,6.1,-4.6),.62,rgb(255,244,170)))
    b(*[lathe([(0,.18),(.78,.18),(.85,.05),(.85,-.05),(.78,-.18),(0,-.18)],GOLD,12).rot(80*(i%2)+8*i,0,17*i).move(-5+i*1.25,1.5+.3*(i%2),-5.4+(i%3)*.7) for i in range(9)],*[horn([(s*5.8,5.6,z),(s*7.2,6.4,z),(s*7.4,8.0,z)],.5,GOLD) for s in(-1,1) for z in(-2.6,2.6)]);b.glow(rgb(120,226,255),lathe([(0,.8),(.6,.2),(0,-.7)],rgb(120,226,255),6,sharp=8).rot(0,0,30).move(4.6,1.9,-5.2),lathe([(0,.7),(.5,.2),(0,-.6)],rgb(255,120,190),6,sharp=8).rot(20,0,-30).move(-6.2,1.8,-4.4));return f
def board():
    f=kit('board');b=Pen(f);b(slab([(-7.4,0),(7.4,0),(7.0,1.4),(-7.0,1.4)],4,STONE).bevel(.14))
    for s in(-1,1): b(*post(s*6.9,0,1.2,18,.72,RED));hang(b,(s*8.9,14.2,-.6),1.0)
    b(block(13,15,1,NIGHT,bev=.05).move(0,10.2,-.2),*[beam((-6.4,y,-.35),(6.4,y,-.35),.7,1.3,GOLD) for y in(2.5,17.6)],*[beam((s*7.0,16.4,-.4),(s*9.2,16.6,-.6),.4,.4,TIMBER,n=1) for s in(-1,1)],*roof(18,6.4,3.2,18.2,lift=1.3,tiles=1.6));return f
def shrine():
    f=kit('shrine');b=Pen(f);b(slab([(-20.4,0),(20.4,0),(20,3),(-20,3)],24,STONE).bevel(.18),*[slab([(-7+.3*i,0),(7-.3*i,0),(7-.3*i,1),(-7+.3*i,1)],2.1,STONE2).bevel(.1).move(0,i,-13-(2-i)*1.9) for i in range(3)])
    for i in range(6):
        for z in(-8.4,8.4): b(*post(-16+i*6.4,z,3,15,.82,RED,n=8))
    b(block(31,11,14,IVORY,bev=.1).move(0,8.5,1))
    for i in range(-2,3):
        if i: shoji(b,i*6,7.8,-6.2,5,8.6,3,4,rgb(255,232,180))
    b(block(5.2,8.8,.6,NIGHT,bev=.1).move(0,7.4,-6.2),*[block(2.2,8.0,.7,rgb(150,40,40),bev=.12).move(s*1.25,7.2,-6.5) for s in(-1,1)],*[lathe([(.3,.1),(.42,0),(.3,-.1)],GOLD,8).rot(90,0,0).move(s*.5,7.0,-6.95) for s in(-1,1)],*[beam((-19,14.2,z),(19,14.2,z),1.2,1.2,DRED) for z in(-8.4,8.4)],*[slab([(-.9,0),(.9,0),(.5,-1.3),(-.5,-1.3)],1.4,GOLD).bevel(.05).move(-16+i*6.4,13.7,-8.6) for i in range(6)],*roof(43,28,7.4,15,lift=3.0),block(19,6,9,IVORY,bev=.1).move(0,22.6,0),*roof(26,17,6.2,25.4,lift=2.2))
    for i in(-1,0,1): shoji(b,i*5.4,23.2,-4.55,3.6,3,2,2,rgb(255,232,180))
    b(*[slab([(math.sin(a)*3.7,math.cos(a)*3.7) for a in np.arange(20)/20*2*pi],.8,GOLD).bevel(.1).move(0,18.4,-13.4)],*[slab([(-.5,0),(.5,0),(0,1.4)],.5,GOLD).move(0,3.5,0).rot(0,0,k*30).move(0,18.4,-13.4) for k in range(12)]);b.glow(rgb(120,220,255),slab([(math.sin(a)*(2.8 if k%2 else 1.2),math.cos(a)*(2.8 if k%2 else 1.2)) for k,a in enumerate(np.arange(16)/16*2*pi)],1.0,rgb(120,220,255),ridge=.2).move(0,18.4,-13.7))
    for k in(-16.4,-9.6,9.6,16.4): hang(b,(k,11.0,-10.8),1.25)
    b(loft([(-8,13.4,-9.4),(-4,12.2,-9.8),(0,11.8,-9.9),(4,12.2,-9.8),(8,13.4,-9.4)],[.3,.62,.3],rgb(236,214,150),sides=8,per=4,twist=1200,sec=[(1,0),(.55,.5),(.2,1),(-.55,.6),(-1,0),(-.5,-.6),(0,-1),(.6,-.5)],sharp=60));return f
def relicshop():
    f=kit('relicshop');b=Pen(f);J=rgb(34,140,116);b(slab([(-12.3,0),(12.3,0),(12,1.6),(-12,1.6)],18,STONE).bevel(.15),block(20,11,10,rgb(236,220,190),bev=.1).move(0,7,3),beam((-10.8,12.6,-2.2),(10.8,12.6,-2.2),1.0,.8,TIMBER),*[beam((-10.6,y,-2.15),(10.6,y,-2.15),.5,.5,TIMBER,n=1) for y in(4.5,8.6)],*[block(.5,11,.5,TIMBER,bev=0).move(x,7,-2.15) for x in(-10,-5,0,5,10)])
    for s in(-1,1): b(*post(s*10.6,-6.6,1.6,13.4,.7,J));hang(b,(s*7,10.2,-7.0),1.1,rgb(140,255,210))
    b(slab([(-9.2,0),(9.2,0),(9.0,3.4),(-9.0,3.4)],3,TIMBER).bevel(.12).move(0,1.6,-4.8),beam((-9.8,5.3,-4.8),(9.8,5.3,-4.8),.6,4,J),*roof(27,20,6.6,13.4,rgb(32,132,116),rgb(16,76,80),lift=2.2),sheet(lambda u,v:((u-.5)*18,11.8-2.0*v+.3*math.sin(u*9*pi)**2*v*-1,-7.2-.4*v),18,2,.1,rgb(206,60,60)).paint(lambda v,c:c if int((v[0]+9)//2)%2 else IVORY));C_=[rgb(110,255,200),rgb(255,216,100),rgb(200,140,255)]
    for i in range(-2,3): x=i*3.4;b(lathe([(.7,0),(.8,.2),(.4,.5),(.6,.7)],GOLD,8).move(x,5.6,-4.8));b.glow(C_[i%3],[lathe([(0,1.4),(.7,.4),(.7,-.4),(0,-1.2)],C_[i%3],6,sharp=8),gem((0,0,0),.8,C_[i%3]),flame([(0,-1,0),(.3,0,0),(-.1,.8,0),(.2,1.7,0)],.6,C_[i%3])][i%3].move(x,7.4,-4.8))
    b(*[slab([(math.sin(a)*2.6,math.cos(a)*2.6) for a in np.arange(18)/18*2*pi],.6,NIGHT).bevel(.1).move(0,16.4,-10.4)]);b.glow(rgb(110,255,200),lathe([(0,2.0),(1.2,.8),(1.2,-.6),(0,-2.0)],rgb(110,255,200),6,sharp=8).scale(1,1,.4).move(0,16.4,-10.8));return f
def dojo():
    f=kit('dojo');b=Pen(f);R1,R2=rgb(150,52,78),rgb(88,26,50);b(slab([(-19.3,0),(19.3,0),(19,2),(-19,2)],28,STONE).bevel(.16),slab([(-6,0),(6,0),(6,1),(-6,1)],3,STONE2).bevel(.1).move(0,0,-15.4),block(34,1,24,rgb(196,146,96),bev=.05).move(0,2.4,0),*[block(33.6,.05,.12,rgb(140,96,60),bev=0).move(0,2.93,z) for z in range(-10,11,3)],block(34,11,1,IVORY,bev=.05).move(0,8,11.4),*[block(1,11,22,IVORY,bev=.05).move(s*16.4,8,.6) for s in(-1,1)])
    for s in(-1,1):
        for x in(16.4,6.6): b(*post(s*x,-11,2.4,14.6,.8,RED))
        shoji(b,s*11.5,7.8,-11,8.4,9,4,5,rgb(255,234,190));hang(b,(s*6.6,11.4,-13.8),1.3,rgb(255,170,110))
        b(loft([(s*15,-.1,-18),(s*15,7,-18)],[.8,.66],TIMBER,sides=8,per=2),*[loft([(s*15,2.8+1.5*i,-18),(s*15+math.sin((i-1)*.9)*1.4,2.9+1.5*i,-19.2-.6),(s*15+math.sin((i-1)*.9)*1.9,3.0+1.5*i,-20.4)],[.26,.24,.18],TIMBER,sides=6,per=1) for i in range(3)],rope((s*15,6.2,-18),.78,.78,.14,IVORY,12,8))
    b(*[beam((-18,14.2,z),(18,14.2,z),1.2,1.2,DRED) for z in(-11,11)],*roof(43,32,8.4,15,R1,R2,lift=3.0),block(20,5,10,IVORY,bev=.1).move(0,23.6,0),*roof(26,17,5.8,26,R1,R2,lift=2.2),*[slab([(math.sin(a)*3.9,math.cos(a)*3.9) for a in np.arange(20)/20*2*pi],.8,GOLD).bevel(.12).move(0,18.8,-16.4)],*[slab([(math.sin(a)*3.0,math.cos(a)*3.0) for a in np.arange(20)/20*2*pi],.8,DRED).move(0,18.8,-16.7)]);b.glow(IVORY,*[slab([(0,-.3),(2.2,.5),(1.1,-.8)],.4,IVORY).rot(0,0,k*120).move(0,18.8,-17.2) for k in range(3)])
    for i,c in enumerate((rgb(84,230,160),rgb(255,110,50),rgb(110,180,255),rgb(60,150,240),rgb(190,130,70))): x=(i-2)*5.6;b(slab([(math.sin(a)*2.1,math.cos(a)*2.1) for a in np.arange(8)/8*2*pi+.39],.4,NIGHT).bevel(.08).move(x,9.4,10.7));b.glow(c,[leaf(2.6,.8,c).move(x,8.1,10.3),flame([(x,8.1,10.3),(x+.4,9,10.3),(x-.1,9.9,10.3),(x+.3,11,10.3)],.8,c),slab([(-.3,1.3),(.5,1.3),(.1,.2),(.7,.2),(-.4,-1.4),(-.1,-.2),(-.7,-.2)],.3,c).move(x,9.4,10.3),curl((x,9.4,10.3),1.1,.4,c,1.4,.4,flat=.4,mat='glow'),slab([(-1.2,-1),(1.2,-1),(.4,1.0),(0,.3),(-.4,1.3)],.3,c).move(x,9.4,10.3)][i])
    return f
def eyeshrine():
    f=kit('eyeshrine');b=Pen(f);V1,V2,V3_=rgb(96,82,132),rgb(58,46,92),rgb(140,120,190);P=rgb(206,70,226);b(base(14,1.6,V1,14,rim=1.0),base(10.4,1.2,V2,14,1.6,rim=1.0),lathe([(4.4,2.6),(5.2,3.0),(5.6,4.0),(5.4,4.2),(4.8,4.0),(0,3.7)],V3_,10,sharp=18).bevel(.06).move(0,0,-1));b.glow(rgb(190,130,255),lathe([(0,.12),(3.0,.08),(4.8,0),(4.8,-.2)],rgb(190,130,255),18).move(0,4.02,-1),t=.1)
    for s in(-1,1):
        b(loft([(s*11.6,2.4,5),(s*11.0,9,5),(s*9.8,15,5),(s*8.6,20.4,4.6)],[1.9,1.6,1.3,.9],V2,sides=6,per=2,sharp=18),*[horn([(s*(11.4-.5*i),6+4*i,4),(s*(13.6-.5*i),7.4+4*i,3.6),(s*(14.2-.6*i),10+4*i,4)],.7,V3_,GOLD) for i in range(3)]);b.glow(rgb(255,120,200),lathe([(0,2.4),(1.1,.8),(1.1,-.8),(0,-1.8)],rgb(255,120,200),6,sharp=8).move(s*8.4,22.2,4.6));b.glow(rgb(255,190,90),*[gem((s*(11.1-.45*i),6.2+4*i,3.0+.1*i),.55,rgb(255,190,90)) for i in range(3)])
    o=lambda w,h,n=12:[(-w+2*w*i/n,h*math.sin(pi*i/n)**.85) for i in range(n+1)]+[(w-2*w*i/n,-h*.85*math.sin(pi*i/n)**.85) for i in range(1,n)];b(slab(o(10.6,6.2),2.4,V2,ridge=.3).bevel(.14).move(0,15.6,5.4),slab(o(9.2,4.9),2.4,GOLD).move(0,15.6,5.0),slab(o(8.6,4.4),2.4,rgb(250,240,255),ridge=.5).move(0,15.6,4.7))
    s=Pen(f,f.joint('Iris',(0,15.6,3.6),'Body'));s.glow(P,lathe([(0,.9),(2.0,.6),(3.6,.1),(3.9,-.3)],P,24).rot(-90,0,0).move(0,15.6,3.4));s(lathe([(3.8,.2),(4.15,.1),(4.15,-.3),(3.8,-.4)],V2,24).rot(-90,0,0).move(0,15.6,3.2),slab(almond(1.0,3.0,0),.6,INK,ridge=.1).rot(0,0,0).move(0,15.6,2.4));s.glow(rgb(255,220,244),*[slab([(-.35,0),(0,-.5),(.35,0),(0,1.0)],.3,rgb(255,220,244)).move(0,2.5,0).rot(0,0,k*60+30).move(0,15.6,2.6) for k in range(6)])
    b(*[horn([(i*2.3,20.2-abs(i)*.75,5),(i*2.9,22.2-abs(i)*.8,4.6),(i*3.6,24.4-abs(i)*1.0,5.2)],.6,GOLD) for i in range(-3,4)],*[horn([(i*2.5,11.2+abs(i)*.6,4.6),(i*2.9,9.8+abs(i)*.6,4.2),(i*3.3,8.6+abs(i)*.7,4.6)],.36,GOLD) for i in range(-3,4)]);return f
def gate():
    f=kit('gate');b=Pen(f);torii(b,20,23,2.1,RED,NIGHT)
    for s in(-1,1): hang(b,(s*7.4,14.6,0),1.35)
    return f
# --- training props ----------------------------------------------------------------------------------------------------------
def train_dummy():
    f=kit('train_dummy');src=folk.dummy()
    for k in(-1,0,1):
        j=f.joint(f'Post{k+2}',(k*6.8,0,abs(k)*1.4),'Body')
        for q in src.P: f.P.append({**q,'j':j,'p':q['p'].copy().scale(1.6).move(k*6.8,0,abs(k)*1.4)})
    return f
def train_bamboo():
    f=kit('train_bamboo');b=Pen(f);G=[rgb(128,190,84),rgb(166,216,112)]
    for i in range(9):
        h=9+(i*5)%7;x,z=(i%5-2)*3.2,(i%2)*3-1;n=int(h/2.4)
        for k in range(n): b(loft([(x,k*2.4-.2,z),(x,k*2.4+.1,z),(x,k*2.4+2.1,z),(x,k*2.4+2.4,z)],[.88,.72,.70,.88],G[(i+k)%2],sides=8,per=1,sharp=30))
        if i%3==0: b(loft([(x,n*2.4,z),(x+.2,n*2.4+1.6,z)],[.72,.05],G[1],sides=8,per=1,sharp=20))
        else: b(slab([(math.cos(a)*.7,math.sin(a)*.7) for a in np.arange(10)/10*2*pi],.3,rgb(240,230,180)).rot(90,0,0).rot(0,0,22).move(x,n*2.4,z))
        b(*[shard((x,h*.6,z),(x+math.cos(i+q)*2.4,h*.6+.8,z+math.sin(i+q)*2.4),.32,rgb(84,176,80),rgb(170,226,120)) for q in(0,.7)])
    b(loft([(-8.8,6,-2),(8.8,6,-2)],[.44,.44],rgb(214,176,110),sides=8,per=1),*[rope((x,6,-1.7),.62,.8,.12,rgb(236,220,170),12,8) for x in(-6.4,0,6.4)]);return f
def train_falls():
    f=kit('train_falls');b=Pen(f);W=rgb(130,214,255)
    for i in range(-2,3): b(rock(4.4,STONE if i%2==0 else STONE2,60+i,sq=(.95,1.95-.32*abs(i),.8),jag=.2).move(i*4.2,5.4-abs(i),4.0))
    b(rock(2.6,rgb(108,170,86),71,sq=(1.7,.35,1.1),jag=.2).move(0,13.8,4),*[rock(1.5,[STONE2,STONE][i%2],80+i,sq=(1,.7,1)).move(math.cos(a)*6.6,.4,-1.2+math.sin(a)*4.2) for i,a in enumerate(np.arange(9)/9*2*pi)],rock(2.2,STONE2,95,sq=(1,.6,1)).move(0,1.0,-3.4),*[shard((s*5.5,13,3),(s*5.5+math.cos(i)*1.8,14.8,3+math.sin(i)*1.8),.3,rgb(108,170,86),rgb(170,220,120)) for s in(-1,1) for i in range(5)])
    b.glow(W,sheet(lambda u,v:((u-.5)*(5.4+1.0*v)+.12*math.sin(v*9),13.8-13*v+.0,1.2-1.7*math.sin(min(1,v*2.2)*pi/2)-.15*math.sin(u*14)),14,7,.25,W),t=.25,mat='spirit');b.glow(rgb(240,252,255),*[loft([(x,13.9,1.3),(x*1.02+.1,11.5,-.5),(x*1.1-.1,6,-.75),(x*1.2,.8,-.95)],[(.05,.04),(.24,.1),(.32,.1),(.5,.12)],rgb(240,252,255),sides=5,up=(0,0,1)) for x in(-2.2,-.9,.5,1.9)],t=.1)
    b.glow(rgb(86,190,250),lathe([(0,.3),(3.6,.2),(6.0,0),(6.0,-.4)],rgb(86,190,250),16,sz=.72).move(0,.8,-1.2),t=.15,mat='spirit');b.glow(WHITE,*[rock(1.0,WHITE,120+i,sq=(1.2,.7,1),jag=.2).move(-3+i*1.5,1.1+.2*(i%2),-1.2) for i in range(5)],t=.2);return f
def train_brazier():
    f=kit('train_brazier');b=Pen(f);D=rgb(74,60,84);b(lathe([(2.6,0),(2.6,.5),(1.6,1.2),(1.3,2.6),(2.0,3.4),(4.4,4.4),(5.6,6.2),(5.9,7.1),(5.3,7.2),(4.8,6.2),(0,5.6)],D,16),lathe([(5.55,.35),(6.1,.2),(6.1,-.25),(5.5,-.4)],GOLD,16).move(0,6.9,0),*[loft([(math.sin(a)*4.2,4.6,math.cos(a)*4.2),(math.sin(a)*6.6,3.4,math.cos(a)*6.6),(math.sin(a)*6.2,.2,math.cos(a)*6.2),(math.sin(a)*7.2,0,math.cos(a)*7.2)],[.7,.6,.4,.6],GOLD,sides=6) for a in(0,2.09,4.19)],*[horn([(math.sin(a)*5.6,7.0,math.cos(a)*5.6),(math.sin(a)*7.4,8.0,math.cos(a)*7.4),(math.sin(a)*7.2,10.0,math.cos(a)*7.2)],.62,GOLD) for a in(1.05,3.14,5.24)])
    s=crown(f,(0,6,0))
    for i in range(11): a=i/11*2*pi;k=1 if i%2 else 1.35;r=2.9 if i%2 else 1.9;c=rgb(255,120,40) if i%2 else rgb(255,190,70);s.glow(c,flame([(math.cos(a)*r,5.8,math.sin(a)*r),(math.cos(a+.3)*r*1.35,8.0,math.sin(a+.3)*r*1.35),(math.cos(a+.7)*r*.9,10.4*1,math.sin(a+.7)*r*.9),(math.cos(a+1.0)*r*1.2,9.4+4.4*k,math.sin(a+1.0)*r*1.2)],1.5,c,per=3,up=(math.cos(a),0,math.sin(a))),t=.05)
    s.glow(rgb(255,240,170),flame([(0,5.8,0),(.8,8.6,.3),(-.6,12,-.2),(.6,16.4,.3)],2.1,rgb(255,240,170),flat=.8,per=4));return f
def train_geode():
    f=kit('train_geode');b=Pen(f);A,B=rgb(178,92,250),rgb(250,220,255);b(*[rock(2.6,STONE2 if i%2 else STONE,140+i,sq=(1.15,.8,1),jag=.24).move(math.cos(a)*5.4,.8,1+math.sin(a)*4.2) for i,a in enumerate(np.arange(9)/9*2*pi)])
    for i,(x,h,r,g,z) in enumerate(((0,14,1.9,0,1),(4,9.6,1.5,-20,1),(-4,10.6,1.5,18,1.4),(6,6.6,1.2,-36,0),(-6.4,6.6,1.2,34,.4),(1.8,7.4,1.2,-8,-2.4),(-2,6.4,1.1,10,-2.6),(3.2,4.6,.9,-24,-3.0),(-4.2,4.4,.9,26,-2.8))): q=math.radians(g);c=mix(A,B,.18*(i%3));b.glow(c,folk.crystal((x*.8,.2,z*.8),(x*.8-math.sin(q)*h,h*math.cos(q),z*1.2),r,c,B,6,i))
    return f
def train_drum():
    f=kit('train_drum');b=Pen(f);B=rgb(66,90,206);b(*[slab([(-3.4,0),(3.4,0),(2.4,1.2),(1.5,4.2),(2.6,8.2),(3.4,9.6),(1.4,9.4),(.4,6.4),(-.4,6.4),(-1.4,9.4),(-3.4,9.6),(-2.6,8.2),(-1.5,4.2),(-2.4,1.2)],1.2,TIMBER).bevel(.1).rot(0,90,0).move(s*6.6,0,1) for s in(-1,1)],beam((-7.6,1.1,1),(7.6,1.1,1),1.0,2.0,TIMBER));s=Pen(f,f.joint('Drum',(0,8,1),'Body'));folk.drumshape(f,(0,8,1),5.3,6.0,B,rgb(255,242,214),GOLD,B,joint='Drum',studs=18)
    b.glow(rgb(255,236,120),*[slab([(-.6,2.6),(.9,2.6),(.2,.6),(1.2,.6),(-.7,-2.6),(0,-.3),(-1.1,-.3)],.5,rgb(255,236,120)).scale(s,1,1).rot(0,0,-14*s).move(s*5.4,16.2,1) for s in(-1,1)]);b(*[loft([(s*4.4,1.6,-4.4),(s*3.4,2.4,-8.4)],[.36,.26],rgb(230,190,130),sides=7,per=1) for s in(-1,1)],*[lathe([(0,.6),(.5,.3),(.55,-.2),(0,-.6)],IVORY,8).move(s*3.3,2.45,-8.6) for s in(-1,1)]);return f
def train_skull():
    f=kit('train_skull');b=Pen(f);B=rgb(240,230,208);D=dark(B,.75);s=1
    c=Clay().ball((0,7.4,3),(5.2,4.6,5.2)).ball((0,5.4,-1.6),(3.6,2.7,4.2),k=1.4).ball((0,4.6,-5.4),(2.5,1.7,2.4),k=1.0).ball((3.4,5.8,-.4),(1.5,1.0,2.4),(0,-16,0),k=.7).ball((-3.4,5.8,-.4),(1.5,1.0,2.4),(0,16,0),k=.7).ball((2.4,8.8,-1.6),(1.7,.7,1.4),(0,0,-14),k=.5).ball((-2.4,8.8,-1.6),(1.7,.7,1.4),(0,0,14),k=.5).cut((2.5,7.2,-2.6),(1.5,1.3,2.0),(0,0,-12),k=.3).cut((-2.5,7.2,-2.6),(1.5,1.3,2.0),(0,0,12),k=.3).cut((.8,5.6,-7.4),(.55,.8,1.2),(0,0,-14),k=.2).cut((-.8,5.6,-7.4),(.55,.8,1.2),(0,0,14),k=.2)
    b(c.mesh(1500,70,lambda v:D if (abs(abs(v[0])-2.5)<1.25 and abs(v[1]-7.2)<1.05 and v[2]>-3.6 and v[2]<-.4) else B,sharp=36),*both(*[cone((1.0+.62*i,3.8,-6.6+1.35*i),(1.02+.66*i,1.5+.2*i,-6.9+1.4*i),.52-.05*i,WHITE,sides=6) for i in range(5)],loft([(3.6,9.8,3),(7.0,11.6,4),(8.8,14.8,3),(7.6,18,.2)],[1.3,1.0,.62,.03],rgb(120,92,90),sides=8,sharp=24),*[lathe([(1.16-.24*k,.2),(1.32-.24*k,0),(1.16-.24*k,-.2)],dark(rgb(120,92,90),.3),8).rot(0,0,-62+26*k).move(5.0+1.9*k,10.5+1.9*k,3.5) for k in range(3)]));b.glow(rgb(255,80,60),*both(slab(almond(.8,.5,.4),.4,rgb(255,80,60),ridge=.15).move(2.5,7.2,-1.6)))
    b(loft([(0,12.0,.5),(.4,10.6,-1.2),(.1,9.6,-2.2)],[(.05,.06),(.16,.1),(.03,.03)],D,sides=4),*[rock(1.6,STONE2,160+i,sq=(1.2,.5,1)).move(math.cos(a)*5.8,.2,math.sin(a)*6.0) for i,a in enumerate(np.arange(8)/8*2*pi)]);return f
def train_torii():
    f=kit('train_torii');b=Pen(f);torii(b,11,14,1.45,rgb(214,240,255),rgb(84,126,220),glow=rgb(255,240,170));C1,C2=rgb(130,226,255),rgb(255,244,190);door(b,4.6,(0,5.6,.1),[C1,WHITE],rgb(110,200,255),t=.4)
    for i in range(6): a=i/6*2*pi;p=(math.cos(a)*8.4,6.4+math.sin(a)*6.0,1);c=C2 if i%2 else C1;s=Pen(f,f.joint(f'Orb{i+1}',p,'Body'));s.glow(c,slab([(math.sin(k*pi/4)*(1.0 if k%2==0 else .34),math.cos(k*pi/4)*(1.0 if k%2==0 else .34)) for k in range(8)],.3,c,ridge=.14).move(*p))
    return f
# --- landmarks ---------------------------------------------------------------------------------------------------------------
def land_bamboo():
    f=kit('land_bamboo');b=Pen(f);G1,G2=rgb(62,140,92),rgb(30,84,58);b(slab([(-10.4,0),(10.4,0),(10,2),(-10,2)],20,STONE).bevel(.2),slab([(-3,0),(3,0),(3,1),(-3,1)],2.4,STONE2).bevel(.1).move(0,0,-11))
    for i in range(4):
        w,y=13.4-i*2.3,2+i*8;b(block(w,6,w,IVORY,bev=.1).move(0,y+3,0),*[lathe([(.62-.08*i,0),(.58-.08*i,6)],DRED,7).move(sx*w/2,y,sz*w/2) for sx in(-1,1) for sz in(-1,1)],*[beam((-w/2-.8,y+5.2,z),(w/2+.8,y+5.2,z),.7,.7,DRED,n=1) for z in(-w/2,w/2)],*[beam((x,y+5.2,-w/2-.8),(x,y+5.2,w/2+.8),.7,.7,DRED,n=1) for x in(-w/2,w/2)],*[beam((-w/2-1.4,y+1.0,z),(w/2+1.4,y+1.0,z),.35,.35,DRED,n=1) for z in(-w/2-1.2,w/2+1.2) if i],*hip(w+7,3.6 if i<3 else 6,y+5.8,G1,G2,lift=1.6,top=.34 if i<3 else .08))
        shoji(b,0,y+2.8,-w/2-.15,w*.42,4,3,3,rgb(255,232,180))
    b(loft([(0,38,0),(0,44,0)],[.4,.12],GOLD,sides=7,per=1),*[lathe([(.3,.2),(1.2-.13*k,0),(.3,-.2)],GOLD,12).move(0,38.6+.9*k,0) for k in range(5)],lathe([(0,1.2),(.5,.3),(.4,-.3),(0,-.6)],GOLD,8).move(0,44.4,0));return f
def land_ember():
    f=kit('land_ember');b=Pen(f);K=rgb(88,64,68);D=rgb(58,42,50);O=rgb(255,124,40);Y_=rgb(255,196,80)
    def cone_(x,z,r,h,seed,cr=.22): p=folk.peak(x,z,r,h,K,D,seed,10,.2,6);p.V[:,1]=np.minimum(p.V[:,1],h*(1-cr)-1);return p.fix()
    b(cone_(0,0,11,30,1),cone_(8.6,3,6.6,17,2,.05),cone_(-9,1,6.6,18,3,.05),cone_(1,9,7.6,13,4,.05),*[rock(2.2,D if i%2 else K,170+i,sq=(1.2,.8,1.2)).move(math.cos(i*.7)*11.5,.4,math.sin(i*.7)*11.5) for i in range(9)],*[horn([(math.cos(a)*2.6,21.6,math.sin(a)*2.6),(math.cos(a)*3.4,23.6,math.sin(a)*3.4),(math.cos(a)*2.8,26.4+(i%2)*1.4,math.sin(a)*2.8)],1.1,D,sides=5) for i,a in enumerate(np.arange(8)/8*2*pi)])
    r=lambda y:11*(1-(y+1)/30)**.86
    b.glow(O,lathe([(0,.5),(2.2,.3),(3.2,-.2)],O,12).move(0,22.6,0),*[loft([(math.sin(a+w*math.sin(k*4))*(r(y)*1.02),y,-math.cos(a+w*math.sin(k*4))*(r(y)*1.02)) for k,y in zip(np.linspace(0,1,8),np.linspace(23,.2,8))],[(.7,.45),(1.0,.5),(1.4,.5),(2.0,.5)],O if i%2 else Y_,sides=6,up=(math.sin(a),0,-math.cos(a)),per=2) for i,(a,w) in enumerate(((0,.16),(.9,-.12),(-1.0,.12),(2.6,.12)))]);b.glow(Y_,*[flame([(math.cos(a)*1.2,22.4,math.sin(a)*1.2),(math.cos(a)*2.0,25,math.sin(a)*2.0),(math.cos(a)*1.2,28,math.sin(a)*1.2),(math.cos(a)*2.0,31.5+(i%2)*2,math.sin(a)*2.0)],1.5,Y_,per=3) for i,a in enumerate(np.arange(5)/5*2*pi)],t=.1);return f
def land_storm():
    f=kit('land_storm');b=Pen(f);B=rgb(62,104,214);L=rgb(255,240,170);b(*[rock(4.6,STONE2 if i%2 else STONE,190+i,sq=(1.2,.8,1.1)).move(math.cos(i*1.05)*7,1.4,math.sin(i*1.05)*6.4) for i in range(6)],rock(8,STONE2,199,sq=(1.1,.5,1.05)).move(0,1.4,0),lathe([(5.6,3.4),(5.1,8.4),(4.7,8.5),(4.7,11.4),(4.9,11.5),(4.5,16.4),(4.3,16.5),(4.2,19.4),(4.4,19.5),(4.1,24.6)],IVORY,14,sharp=20).paint(lambda v,c:B if 8.45<v[1]<11.45 or 16.45<v[1]<19.45 else c),lathe([(4.1,24.4),(6.2,25.4),(6.6,25.8),(6.6,26.4),(0,26.4)],NIGHT,14,sharp=20),*[lathe([(.18,0),(.18,1.6)],GOLD,5).move(math.cos(a)*6.2,26.3,math.sin(a)*6.2) for a in np.arange(14)/14*2*pi],loft([(math.cos(a)*6.2,27.9,math.sin(a)*6.2) for a in np.linspace(0,2*pi,15)],[.2]*3,GOLD,sides=5,per=1),*[lathe([(.3,0),(.3,5.4)],NIGHT,5).move(math.cos(a)*3.1,26.3,math.sin(a)*3.1) for a in np.arange(6)/6*2*pi],*hip(10.6,5.6,31.6,rgb(52,84,176),rgb(28,46,116),lift=1.6,top=.06),loft([(0,37,0),(0,41,0)],[.35,.05],GOLD,sides=6,per=1),slab([(-1.6,3.2),(1.6,3.2),(1.6,6.6),(0,8.0),(-1.6,6.6)],.6,NIGHT).bevel(.1).move(0,.2,-5.4))
    s=Pen(f,f.joint('Beam',(0,29,0),'Body'));s.glow(L,lathe([(0,2.6),(1.5,1.6),(2.1,0),(1.5,-1.6),(0,-2.6)],L,8,sharp=8).move(0,29,0));b.glow(rgb(130,220,255),*[curl((x,3.0,-6.4+abs(x)*.4),1.5,.6,rgb(130,220,255),1.3,1.4 if x<0 else 1.6,s=1 if x>0 else -1,mat='glow') for x in(-6.4,6.4)]);return f
def land_moon():
    f=kit('land_moon');b=Pen(f);V1=rgb(120,104,156);b(base(11,1.1,V1,14,rim=1.0));torii(b,18,24,2.3,rgb(120,90,196),rgb(48,34,88),glow=rgb(255,240,190));M=rgb(255,248,220);a=np.linspace(-2.3,2.3,25);R,W=8.6,4.6;o=[(math.sin(t)*R,-math.cos(t)*R) for t in a]+[(math.sin(t)*(R-W*math.cos(t/2.3*pi/2)),-math.cos(t)*(R-W*math.cos(t/2.3*pi/2))) for t in a[::-1][1:-1]]
    s=Pen(f,f.joint('Moon',(0,35,3),'Body'));s.glow(M,Piece([(x,y,z) for z in(-.7,.7) for x,y in o],[(i,(i+1)%len(o),(i+1)%len(o)+len(o),i+len(o)) for i in range(len(o))]+[tuple(range(len(o)-1,-1,-1)),tuple(range(len(o),2*len(o)))],M,'glow',30).fix().rot(0,0,38).move(0,35,3));s(*[lathe([(0,.5),(.36,0),(0,-.5)],GOLD,6).move(math.cos(q)*3.4,35+math.sin(q)*3.4,2.4) for q in(.6,1.5,2.4)])
    for i in range(7): q=i*.9+.4;b.glow(rgb(200,170,255),folk.crystal((math.cos(q)*8.6,.8,math.sin(q)*6+2),(math.cos(q)*9.6,4.4+1.8*(i%3),math.sin(q)*6.8+2),.8,rgb(170,130,240),rgb(240,224,255),6,i))
    return f
def land_celestial():
    f=kit('land_celestial');b=Pen(f);W=rgb(255,248,232);C_=rgb(120,216,255);b(base(12,2,W,16,rim=1.0),lathe([(9.9,1.9),(9.9,2.25),(9.4,2.35),(9.2,2.2),(0,2.2)],GOLD,28),lathe([(6.6,2.2),(6.6,2.36),(0,2.36)],rgb(236,240,255),24))
    for s in(-1,1):
        b(lathe([(2.9,1.8),(2.9,3.0),(2.0,3.8),(1.75,14),(2.0,26.4),(2.9,27.4),(2.9,28.6),(0,28.6)],W,14,wave=lambda a,y:1-.05*(math.cos(a*7)>.3)).move(s*9,0,0),*[lathe([(2.0,.4),(2.5,.2),(2.5,-.2),(2.0,-.4)],GOLD,14).move(s*9,y,0) for y in(4,15,26.2)])
        pts=[(s*9+math.cos(k*.95+(0 if s>0 else pi))*3.3,3.6+k*2.35,math.sin(k*.95)*3.3*s) for k in range(11)]+[(s*7.0,29.0,-3.4),(s*6.0,29.0,-5.4)];c=loft(pts,[.1,.7,.85,.9,.9,.8,.6],rgb(150,226,255),sides=8,per=4,tip=W);b(c);S=spline(pts,4)
        b(*[tuft([S[i],S[i]+np.array([(S[i][0]-s*9)*.35,.6,S[i][2]*.35]),S[i]+np.array([(S[i][0]-s*9)*.5,1.6,S[i][2]*.5])],.34,GOLD) for i in range(4,42,3)])
        h=np.array(pts[-1]);H=Clay().ball(tuple(h),(1.15,.95,1.3)).path([tuple(h+[0,-.1,-.6]),tuple(h+[0,-.3,-1.8]),tuple(h+[0,-.35,-2.7])],[.85,.6,.42],.4);b(H.mesh(300,40,rgb(150,226,255)),*[horn([h+[q*.5,.7,.2],h+[q*.9,1.7,1.0],h+[q*.9,2.8,1.6]],.3,GOLD) for q in(-1,1)],*[loft([h+[q*.4,-.3,-2.5],h+[q*1.3,.2,-3.0],h+[q*2.2,-.4,-2.4]],[.14,.1,.02],GOLD,sides=4) for q in(-1,1)]);b.glow(rgb(255,226,110),*[slab(almond(.3,.18,.4),.14,rgb(255,226,110)).scale(q,1,1).rot(0,-q*40,0).move(*(h+[q*.78,.3,-.8])) for q in(-1,1)])
    b(*roof(31,13,6.4,29,rgb(255,206,90),rgb(190,126,40),lift=2.4));s=Pen(f,f.joint('Sun',(0,15,0),'Body'));G=rgb(255,246,200);s.glow(G,lathe([(0,3.4),(2.4,2.4),(3.4,0),(2.4,-2.4),(0,-3.4)],G,10,sharp=14).move(0,15,0));s.glow(rgb(255,220,120),*halo((0,15,0),5.6,rgb(255,220,120),rays=16,ray=1.6,w=.4),*[q.rot(0,90,0,at=(0,15,0)) for q in halo((0,15,0),4.8,rgb(255,220,120),rays=0,w=.3)]);return f
# --- the duel ground ---------------------------------------------------------------------------------------------------------
def greatsword(b,x,z,tilt,steel,cloth,glow,L=25,W=1.5): # a curved blade as tall as a house, point in the ground
    M=lambda P:[p.rot(0,0,tilt,at=(0,0,0)).move(x,0,z) for p in P];n=9;bend=lambda k:(1-math.cos(k*1.3))*2.2
    pts=[(bend(k),L*k-1.2,0) for k in np.linspace(0,1,n)];w=[.05]+[W*(.62+.38*min(1,k*4)) for k in np.linspace(.1,1,n-1)]
    b(*M([loft(pts,[(q,q*.26) for q in w],steel,sides=4,sec=[(1,0),(-.55,1),(-1,0),(-.55,-1)],per=2,sharp=16,up=(0,0,1))]))
    b.glow(glow,*M([loft([(p[0]-W*.18,p[1],s*.30) for p in pts[2:8]],[(.04,.05),(.16,.07),(.18,.07),(.1,.05)],glow,sides=4,per=2,up=(0,0,1)) for s in(-1,1)]))
    t=np.array(pts[-1]);u=np.array([.18,1,0]);u=u/np.linalg.norm(u);g=lambda k:t+u*k
    b(*M([lathe([(0,.5),(2.6,.32),(3.0,0),(2.6,-.32),(0,-.5)],GOLD,8,sharp=18).scale(1,1,.62).rot(0,0,-10).move(*g(.2)),lathe([(1.5,.6),(1.7,0),(1.5,-.6)],NIGHT,8).scale(1,1,.6).rot(0,0,-10).move(*g(.2)),loft([g(.4),g(3.6),g(7.4)],[(.82,.62),(.72,.55),(.80,.62)],cloth,sides=8,per=3,twist=14),
        *[slab([(0,-.62),(.42,0),(0,.62),(-.42,0)],.2,rgb(250,240,214),ridge=.06).rot(0,0 if s<0 else 180,-10).move(*(g(1.6+1.15*i)+np.array([0,0,s*.62]))) for i in range(5) for s in(-1,1)],lathe([(0,.7),(.75,.45),(.95,0),(.85,-.5),(0,-.7)],GOLD,8).rot(0,0,-10).move(*g(7.8))]))
    return t,u
def duelgate():
    f=kit('duelgate');b=Pen(f);R1,B1=rgb(255,84,66),rgb(72,150,255);b(base(15,1.6,STONE,16,rim=1.0),base(12,1.0,STONE2,16,1.6,rim=1.0),*ringg(20,8.6,1.9,2.0,(0,12.4,1.2),NIGHT));door(b,7.6,(0,12.4,1.2),[R1,B1],rgb(60,40,96),t=.32)
    for s,c,cl in((1,R1,rgb(150,30,34)),(-1,B1,rgb(34,60,140))):
        q=Pen(f);n=len(f.P);greatsword(q,-s*7.4,-1.2-.9*s,-s*31,rgb(214,222,236),cl,c)
    for s,c,cl in((-1,R1,RED),(1,B1,rgb(48,92,206))):
        b(*post(s*14.2,-1,1.2,17,.8,cl),beam((s*12.6,15.6,-1),(s*17.2,15.6,-1),.7,.7,NIGHT,n=1),sheet(lambda u,v,s=s:(s*14.2+(u-.5)*3.0*(1-.1*v),15.0-9.4*v-(.9*abs(u-.5)*2 if v>.98 else 0),-1.9-.35*math.sin(v*3.1)-.2*math.sin(u*6)),4,8,.12,cl),slab([(0,-1.1),(.95,0),(0,1.1),(-.95,0)],.18,GOLD,ridge=.08).move(s*14.2,11.4,-2.5));hang(b,(s*11.6,18.6-4.6,-3.0),1.1,c)
        b(lathe([(2.3,1.5),(2.3,2.3),(1.9,2.7),(1.9,3.3),(2.2,3.7),(0,3.7)],STONE2,8,sharp=18).bevel(.06).move(s*9.2,0,-9.2));b.glow(c,*[flame([(s*9.2+math.cos(k)*.5,3.5,-9.2+math.sin(k)*.5),(s*9.2+math.cos(k)*1.2,4.8,-9.2+math.sin(k)*1.2),(s*9.2+math.cos(k)*.5,6.4,-9.2+math.sin(k)*.5),(s*9.2+math.cos(k)*1.0,8.2,-9.2+math.sin(k)*1.0)],.8,c,per=2,sides=5) for k in(0,1.57,3.14,4.71)])
    return f
def duelpost():
    f=kit('duelpost');b=Pen(f);b(lathe([(2.2,0),(2.2,.8),(1.7,1.4),(1.5,1.4)],STONE2,8,sharp=18).bevel(.06),lathe([(1.2,1.3),(.95,5),(.85,11.6)],NIGHT,8,sharp=26),*[lathe([(r,.32),(r+.24,.16),(r+.24,-.16),(r,-.32)],GOLD,8).move(0,y,0) for y,r in((2.4,1.1),(7.4,.88),(11.2,.84))],*hip(5.2,2.2,12.6,rgb(58,60,96),rgb(34,34,62),lift=.7,top=.1),lathe([(0,.9),(.42,.2),(.34,-.3),(0,-.5)],GOLD,7).move(0,15.4,0));b.glow(PAPER,lathe([(1.35,12.6),(1.5,11.9),(1.05,11.4)],PAPER,8));hang(b,(0,8.6,-2.4),.85);b(beam((0,10.6,-.6),(0,10.7,-2.7),.36,.36,GOLD,n=1));return f
def duelstand(): # three rising benches under a striped awning, 34 wide
    f=kit('duelstand',16);b=Pen(f);W=34;C1,C2=rgb(190,44,48),IVORY
    for i in range(3): b(slab([(-W/2,0),(W/2,0),(W/2,1.6+1.8*i),(-W/2,1.6+1.8*i)],4.0,mix(STONE,STONE2,.25*i)).bevel(.1).move(0,0,-4+4*i),beam((-W/2+1,2.4+1.8*i,-3.4+4*i),(W/2-1,2.4+1.8*i,-3.4+4*i),.45,1.5,TIMBER),*[slab([(-.35,0),(.35,0),(.28,.8),(-.28,.8)],1.2,TIMBER).move(x,1.5+1.8*i,-3.4+4*i) for x in np.linspace(-W/2+3,W/2-3,5)])
    for x in(-W/2+.6,0,W/2-.6): b(*post(x,7.0,0,17,.55,DRED,n=8),*post(x,-5.4,0,13.2,.5,DRED,n=8),beam((x,15.3,8.0),(x,11.7,-6.2),.5,.5,NIGHT,n=2))
    n=12
    for i in range(n):
        u0,u1=i/n,(i+1)/n;x0,x1=-W/2-1+(W+2)*u0,-W/2-1+(W+2)*u1;c=C1 if i%2 else C2;b(sheet(lambda u,v,x0=x0,x1=x1:(x0+(x1-x0)*u,17.0-4.0*v-.7*math.sin(v*3.14),8.4-16.2*v),1,5,.14,c),slab([(0,0),(x1-x0,0),(x1-x0,-1.1),((x1-x0)/2,-1.9),(0,-1.1)],.14,c).move(x0,13.0,-7.8))
    for x in(-W/4,W/4): hang(b,(x,9.4,-6.4),.9)
    return f
def cloudk(name,seed,n):
    f=kit(name,14);b=Pen(f);rn=random.Random(seed);c=Clay();w=20
    for i in range(n): u=(i+.5)/n*2-1;r=(7.0-3.8*abs(u)**1.6)*rn.uniform(.82,1.1);c.ball((u*w,r*.42+1.0,rn.uniform(-2.4,2.4)),(r*1.18,r*.92,r*.86),k=1.6)
    for i in range(n*2): u=rn.uniform(-.9,.9);r=rn.uniform(2.2,3.6);c.ball((u*w,rn.uniform(.6,2.2),rn.choice((-1,1))*rn.uniform(3.0,4.8)*(1-.4*abs(u))),(r*1.3,r*.8,r),k=1.2)
    P=c.mesh(900,64,lambda v:mix(rgb(196,208,236),rgb(255,255,255),max(0,min(1,(v[1]+1.2)/7.5))),sharp=50);P.V[:,1]=np.where(P.V[:,1]<0,P.V[:,1]*.28,P.V[:,1]);b(P.fix())
    return f
def cloud1(): return cloudk('cloud1',3,6)
def cloud2(): return cloudk('cloud2',11,4)
# islands and what stands on their edge ---------------------------------------------------------------------------------------
# Drawn in greys: the game tints rock, soil and grass for every realm. Radius 50 and depth 50 are stretched to size.
def isle(name,seed,sides,rows,spikes,tufts,stones):
    f=kit(name,50);rn=random.Random(seed);W=[(rn.randint(2,4),rn.uniform(0,6.3),.07),(rn.randint(5,8),rn.uniform(0,6.3),.055),(rn.randint(9,14),rn.uniform(0,6.3),.035)];J=[[rn.uniform(-1,1) for _ in range(sides)] for _ in range(rows+1)];L=[rn.uniform(-.05,.05) for _ in range(rows+1)]
    wob=lambda a:sum(k*math.sin(n*a+p) for n,p,k in W)
    def rockfn(a,t):
        i=int(round(a/(2*pi)*sides))%sides;j=int(round(t*rows));step=.045*math.sin(t*rows*pi);r=50*((.965-.05*t)*(1-t**1.5)**.72+.03)*(1+wob(a)*(.5+2.2*t)+L[j]*min(1,t*4)+step+J[j][i]*.085*(1 if j else 0));y=-3.6-46*t**1.12+J[j][i]*2.6*(1 if 0<j<rows else 0)-3*wob(a+1)*t*8*(1-t)
        return (math.sin(a)*r,y,-math.cos(a)*r)
    def tone(v,c): k=.60+.36*max(0,min(1,(v[1]+46)/42))+.07*math.sin(v[1]*1.15+v[0]*.05);return (k,k,k*1.02)
    P=[tube(rockfn,sides,rows,(.8,.8,.8),sharp=11).paint(tone)]
    for i in range(spikes): # hanging spurs
        a=i*2.39996+rn.random();r=50*math.sqrt((i+.6)/spikes)*.70;h=rn.uniform(16,34)*(1.15-r/70);w=rn.uniform(4.5,8.5)*(h/26)**.4;x,z=math.cos(a)*r,math.sin(a)*r;y=-3.6-46*(1-(r/50)**1.6)*.62;q=folk.peak(0,0,w,h,(.8,.8,.8),(.72,.72,.74),seed*31+i,7,.26,4).scale(1,-1,1);q.F=[tuple(reversed(k)) for k in q.F];P.append(q.fix().move(x,y+3,z).paint(tone))
    f.add('Body',*P,name='Rock')
    def soil(a,t): r=50*(.985-.03*t+.012*math.sin(a*tufts*.37+2)+wob(a)*.1*t);return (math.sin(a)*r,-.3-4.6*t-.7*math.sin(a*tufts*.5)*t,-math.cos(a)*r)
    f.add('Body',tube(soil,max(40,tufts),2,(.86,.86,.86),sharp=24).paint(lambda v,c:(lambda k:(k,k,k))(.98 if v[1]>-2 else .72)),name='Soil')
    f.add('Body',*[rock(rn.uniform(2.4,4.6),(.92,.92,.94),seed*50+i,sq=(1,.8,1),jag=.24).move(math.cos(a)*50*.965,rn.uniform(-4.6,-2.4),math.sin(a)*50*.965) for i in range(stones) for a in [i/stones*2*pi+rn.uniform(-.09,.09)]],name='Rock')
    H=[rn.uniform(.45,1.25) for _ in range(tufts)];n=tufts*3
    def drop(a): i=int(round(a/(2*pi)*n))%n;return H[i//3]*(1.0 if i%3==1 else .16)
    def lip(a,t):
        j=int(round(t*3));r,y=((43,.14),(50.1,.02),(51.3,-1.0-drop(a)*1.1),(50.0,-1.5-drop(a)*3.0))[j];r*=1+(.006*math.sin(a*tufts*.21+1) if j else 0);return (math.sin(a)*r,y,-math.cos(a)*r)
    g=tube(lip,n,3,(.9,.9,.9),sharp=50);g.F=[k for k in g.F if len(k)<9];g.fix();f.add('Body',g.paint(lambda v,c:(lambda k:(k,k,k))(1.0 if v[1]>-.4 else max(.7,1.0+v[1]*.07))),name='Grass')
    return f
def isle1(): return isle('isle1',5,22,6,7,30,9)
def isle2(): return isle('isle2',17,20,6,9,28,8)
def isle3(): return isle('isle3',29,40,8,26,84,30)
def wallseg(): # thirteen long: rough courses of stone under a swept cap
    f=kit('wallseg',4);rn=random.Random(7);P=[]
    for row in range(2):
        x=-6.5
        while x<6.4:
            w=min(rn.uniform(1.7,3.1),6.5-x);w=6.5-x if 6.5-x-w<.9 else w;k=rn.uniform(.78,.97);P.append(block(w-.12,1.12,rn.uniform(1.9,2.3)-.22*row,(k,k,k*1.01),bev=.14).move(x+w/2,.62+row*1.14,0));x+=w
    P.append(block(13.1,.5,1.8,(.62,.62,.66),bev=0).move(0,1.0,0))
    P.append(loft([(-6.55,2.5,0),(0,2.42,0),(6.55,2.5,0)],[(1.5,.2)]*3,(.70,.70,.74),sides=4,sec=[(.95,.9),(-.95,.9),(-.95,-.9),(.95,-.9)],up=(0,1,0),per=2,sharp=20))
    P.append(loft([(-6.55,2.95,0),(0,2.87,0),(6.55,2.95,0)],[(1.0,.34)]*3,(1,1,1),sides=6,sec=[(1.25,-.6),(.62,.55),(.2,.95),(-.2,.95),(-.62,.55),(-1.25,-.6)],up=(0,1,0),per=2,sharp=24))
    f.add('Body',*P);return f
def railseg(): # fourteen long: red lacquer, a bronze lotus on the post
    f=kit('railseg',6);b=Pen(f);R,R2=rgb(204,54,46),rgb(142,32,38);BR=rgb(255,206,96)
    b(block(1.15,4.5,1.15,R,bev=.12).move(0,2.0,0),block(1.6,.7,1.6,NIGHT,bev=.1).move(0,.2,0),lathe([(.86,4.05),(.92,4.3),(.8,4.5),(.46,4.62),(.40,4.86),(.74,5.18),(.80,5.5),(.52,5.92),(.16,6.24),(0,6.55)],BR,8,sharp=30),lathe([(.68,3.2),(.72,3.05),(.68,2.9)],BR,8))
    for s in(-1,1):
        z=lambda k:s*(.5+6.5*k)
        b(loft([(0,3.5,z(0)),(0,3.62,z(.5)),(0,3.72,z(1))],[(.42,.34)]*3,R,sides=6,up=(0,1,0),per=2),beam((0,2.35,z(0)),(0,2.35,z(1)),.34,.4,R2,n=1),beam((0,.75,z(0)),(0,.75,z(1)),.4,.5,R2,n=1),block(.5,2.9,.5,R,bev=.05).move(0,2.0,z(.62)))
        for k0,k1 in((.03,.58),(.66,1.0)): b(beam((0,.95,z(k0)),(0,2.2,z(k1)),.2,.2,R,n=1),beam((0,2.2,z(k0)),(0,.95,z(k1)),.2,.2,R,n=1))
    return f
def deckseg(): # fourteen long, eighteen wide: planks on two arched beams
    f=kit('deckseg',2);rn=random.Random(3);P=[]
    for i in range(10): k=rn.uniform(.80,1.0);P.append(block(18,.42,1.32,(k,k*.98,k*.95),bev=.07).rot(0,rn.uniform(-.5,.5),0).move(0,rn.uniform(-.03,.03),-6.3+i*1.4))
    for x in(-7.6,0,7.6): P.append(loft([(x,-.75,-7),(x,-.62,-3),(x,-.58,0),(x,-.62,3),(x,-.75,7)],[(.5,.62),(.5,.5),(.5,.44),(.5,.5),(.5,.62)],(.52,.50,.52),sides=4,sec=[(.9,.9),(-.9,.9),(-.9,-.9),(.9,-.9)],up=(0,1,0),per=2,sharp=20))
    for z in(-6.6,0,6.6): P.append(beam((-9.3,-.95,z),(9.3,-.95,z),.55,.7,(.46,.44,.47),rise=.35,n=4))
    f.add('Body',*P);return f
def gempost(): # a crystal in a stone claw, tinted by its place
    f=kit('gempost',4);b=Pen(f);b(lathe([(1.5,0),(1.55,.35),(1.15,.7),(1.0,1.15),(.7,1.25)],STONE2,8,sharp=18).bevel(.06),*[loft([(math.cos(a)*.95,.95,math.sin(a)*.95),(math.cos(a)*1.25,1.6,math.sin(a)*1.25),(math.cos(a)*.85,2.35,math.sin(a)*.85)],[.3,.24,.05],GOLD,sides=5) for a in(.4,1.97,3.54,5.11)])
    f.add('Body',lathe([(0,1.0),(.78,1.9),(.84,2.6),(0,4.1)],(.95,.95,.95),6,sharp=8).paint(lambda v,c:(lambda k:(k,k,k))(.72+.28*min(1,max(0,(v[1]-1)/2.6)))),lathe([(0,1.4),(.36,1.9),(.38,2.5),(0,3.2)],(.86,.86,.86),5,sharp=8).rot(0,0,-24).move(.3,.1,.3),name='Gem');return f
# unit shapes for effects and ornaments (Assets.Fx): one stud across, pulled to size by the game --------------------------------
def unit(name,*ps):
    f=kit(name,1);f.folder='Fx'
    for p in ps:
        lo,hi=p.V.min(0),p.V.max(0);p.V=(p.V-(lo+hi)/2)/(hi-lo)
    f.add('Body',*ps);return f
W1=(1,1,1)
def u_spike(): return unit('spike',lathe([(1,0),(.92,.18),(.68,.52),(.34,.82),(0,1)],W1,6,sharp=8))
def u_bead(): return unit('bead',lathe([(0,1),(.62,.80),(1,.26),(1,-.26),(.62,-.80),(0,-1)],W1,8,sharp=8))
def u_bar(): return unit('bar',block(1,1,1,W1,bev=.17))
def u_coin(): return unit('coin',lathe([(0,.62),(.70,.62),(.78,1),(.93,1),(1,.62),(1,-.62),(.93,-1),(.78,-1),(.70,-.62),(0,-.62)],W1,12,sharp=16).rot(0,0,90))
def u_chip1(): return unit('chip1',rock(1,W1,5,sq=(1,.75,.85),jag=.34))
def u_chip2(): return unit('chip2',rock(1,W1,23,sq=(.8,1.1,.7),jag=.38))
def u_facet():
    b=bmesh.new();bmesh.ops.create_icosphere(b,subdivisions=2,radius=1);p=Piece([v.co[:] for v in b.verts],[tuple(v.index for v in f.verts) for f in b.faces],W1,sharp=6);b.free();return unit('facet',p.fix())
ALL=dict(tree_sakura=tree_sakura,tree_bamboo=tree_bamboo,tree_ember=tree_ember,tree_storm=tree_storm,tree_moon=tree_moon,tree_celestial=tree_celestial,rocks=rocks,flowers=flowers,lamp=lamp,banner=bannerk,monument=monument,pedestal=pedestal,awakenUp=awakenUp,scrollstand=scrollstand,summongate=summongate,fuser=fuser,portal=portal,chest=chest,board=board,shrine=shrine,relicshop=relicshop,dojo=dojo,eyeshrine=eyeshrine,gate=gate,train_dummy=train_dummy,train_bamboo=train_bamboo,train_falls=train_falls,train_brazier=train_brazier,train_geode=train_geode,train_drum=train_drum,train_skull=train_skull,train_torii=train_torii,land_bamboo=land_bamboo,land_ember=land_ember,land_storm=land_storm,land_moon=land_moon,land_celestial=land_celestial,duelgate=duelgate,duelpost=duelpost,duelstand=duelstand,cloud1=cloud1,cloud2=cloud2,isle1=isle1,isle2=isle2,isle3=isle3,wallseg=wallseg,railseg=railseg,deckseg=deckseg,gempost=gempost,spike=u_spike,bead=u_bead,bar=u_bar,coin=u_coin,chip1=u_chip1,chip2=u_chip2,facet=u_facet)
