"""The forge place, one piece per station, so that each can move on its own: the furnace with its bellows, the crucible that
tips, the table with the moulds, the anvil, the quenching trough, the brewing table, the wall of tools and the hall round them.
Base at y 0, front -z. Joints that move in the game: Bellow, Pot (crucible), Pan (scales), Ladle, Sign."""
from vibe import *
import arms as W
from arms import ball,chain,me as _me,rings,cord,helix,crystal
from lobby import stone,arcstone,up,AT
_kit=kit
def kit(name): f=_kit(name);f.folder='Smithy';return f # not a piece of the map: the game's own scene of the work needs it too
class Pen(Pen):
    def glow(s,col,*ps,t=0,mat='glow',name=None):
        for p in ps: p.mat=mat
        s.f.add(s.j,*ps,color=col,t=t,name=name)
BRK,BRK2=rgb(104,82,92),rgb(136,104,104);IRON=rgb(70,72,92);IRON2=rgb(112,116,142);WOODD,WOODL=rgb(98,62,48),rgb(158,106,70);FIRE,HOT=rgb(255,122,36),rgb(255,214,110);BRASS=rgb(232,178,84);COP=rgb(196,112,74);STONE_=rgb(128,126,150);AQUA=rgb(90,220,235)
A=np.array
def bricks(w,h,d,at,seed=1,rowh=.78,open_=None,cols=(BRK,BRK2),bow=0): # the front of a wall laid in bricks; open_(x,y) leaves a hole
    g=random.Random(seed);o=[];n=int(h/rowh)
    for r in range(n):
        x=-w/2-(.9 if r%2 else 0)
        while x<w/2-.05:
            L=1.6+.5*g.random();x0,x1=max(x,-w/2),min(x+L,w/2);x+=L;y=(r+.5)*rowh;c=(x0+x1)/2
            if x1-x0<.3 or (open_ and open_(c,y)): continue
            o.append(block(x1-x0-.09,rowh-.09,d*(1+.25*g.random()),mix(mix(cols[0],cols[1],g.random()),(.2,.12,.12),.16*g.random()),bev=.07).move(at[0]+c,at[1]+y,at[2]-bow*(1-(2*c/w)**2)))
    return o
def plank(a,b,w,h,col,seed=0): # a beam with a worn face
    g=random.Random(seed);p=beam(a,b,w,h,col);return p
def rivet_row(pts,col=BRASS,r=.13,ax='z'): return [lathe([(0,r),(r*.8,r*.6),(r,0)],col,6,sharp=60).rot(-90,0,0).move(*p) for p in pts]
def flask_(c,h,r,kind=0): # bottles: round, tall, cone
    prof=[[(0,-.02),(r*.9,0),(r,.25*h),(r*.86,.5*h),(r*.3,.66*h),(r*.28,.86*h)],[(0,-.02),(r*.62,0),(r*.64,.6*h),(r*.26,.76*h),(r*.25,.9*h)],[(0,-.02),(r,0),(r*.96,.08*h),(r*.28,.66*h),(r*.27,.88*h)]][kind];top=prof[-1]
    return lathe(prof,c,10,mat='glow',sharp=40),[lathe([(top[0]*1.3,top[1]+.02),(top[0]*1.35,top[1]+.1),(top[0]*.9,top[1]+.12)],BRASS,9),lathe([(top[0]*.95,top[1]+.1),(top[0]*1.05,top[1]+.38),(0,top[1]+.4)],rgb(170,120,80),8)]
def furnace():
    f=kit('f_furnace');b=Pen(f);f.joint('Bellow',(-7.2,2.6,-1.2),'Body')
    b(slab([(-6.4,0),(6.4,0),(6.0,1.4),(-6.0,1.4)],9.4,STONE_).bevel(.16),block(9.6,9.4,6.2,rgb(62,44,54),.9,bev=.1).move(0,6.0,.9))
    mouth=lambda x,y:abs(x)<2.9 and y<4.9-.5*(x/2.9)**2
    b(*bricks(10.2,9.4,.9,(0,1.4,-2.25),3,open_=mouth,bow=.5));
    for s in(-1,1): b(*[p.rot(0,-90*s,0).move(s*4.85,1.4,.8) for p in bricks(6.0,8.6,.7,(0,0,0),5+s)])
    # an arch of cut stones round the mouth
    for i in range(9): a=math.radians(-90+180*i/8);b(block(1.15,1.02,1.5,mix(STONE_,rgb(176,170,190),.5*(i%2)),.84,bev=.09).rot(0,0,-math.degrees(a)).move(math.sin(a)*3.25,3.6+math.cos(a)*3.0,-3.1))
    for s in(-1,1): b(block(1.25,2.2,1.6,STONE_,bev=.1).move(s*3.3,2.4,-3.1))
    # the fire inside
    b.glow(rgb(255,92,24),slab([(-2.9,1.4),(2.9,1.4),(2.9,4.4),(1.7,6.1),(-1.7,6.1),(-2.9,4.4)],.3,rgb(255,92,24),'glow').move(0,0,-2.3),name='Fire')
    g=random.Random(2);b(*[rock(.55+.25*g.random(),mix(rgb(44,34,40),rgb(90,50,44),g.random()),i,14).move(g.uniform(-2.5,2.5),1.75+.25*g.random(),g.uniform(-3.0,-2.2)) for i in range(16)])
    b.glow(HOT,*[rock(.34,HOT,40+i,12).move(g.uniform(-2.3,2.3),2.05,g.uniform(-2.9,-2.3)) for i in range(9)]);fires(b,(0,2.0,-2.4),.82,FIRE,5)
    # a guardian's face of iron over the mouth: brow, eyes that glow, horns
    b(*[p.move(0,8.35,-3.35) for p in(slab([(-2.7,.2),(-1.9,1.15),(0,1.5),(1.9,1.15),(2.7,.2),(1.8,-.45),(.7,-.25),(0,-1.25),(-.7,-.25),(-1.8,-.45)],.7,IRON,ridge=.42,hole=(0,.25)).bevel(.06),)],*[loft([(s*2.2,8.9,-3.4),(s*4.1,9.5,-3.9),(s*5.3,11.1,-3.7),(s*5.0,12.8,-3.2)],[(.6,.5),(.52,.44),(.34,.3),(.03,.03)],IRON2,sides=7,tip=BRASS) for s in(-1,1)])
    b.glow(FIRE,*[slab([(-.55,-.02),(-.1,.24),(.55,.34),(.35,-.12),(-.2,-.2)],.2,FIRE,'glow').rot(0,0,0).scale(s,1,1).move(s*1.15,8.62,-3.9) for s in(-1,1)])
    # the chimney: narrowing, bound with iron, a crown on top
    b(loft([(0,10.4,.8),(0,13.5,.9),(0,18.6,1.0),(0,22.0,1.0)],[(4.5,2.9),(2.6,2.1),(1.9,1.8),(1.8,1.7)],BRK,sides=8,e=3.2,per=3,sharp=20),*[loft([(0,y-.35,z),(0,y+.35,z)],[(rx,rz)]*2,IRON,sides=8,e=3.2,per=1,sharp=20) for y,rx,rz,z in((10.6,4.75,3.15,.8),(14.6,2.55,2.15,.9),(18.4,2.1,2.0,1.0),(21.8,2.2,2.1,1.0))])
    b(*rivet_row([(x,10.6,-2.42) for x in(-3.4,-1.7,0,1.7,3.4)],BRASS,.2));
    for s in(-1,1): # copper pipes
        b(loft([(s*4.9,2.6,-1.4),(s*6.0,2.6,-1.4),(s*6.2,3.4,-1.2),(s*6.2,9.0,-.6),(s*5.6,10.6,.2),(s*3.2,12.4,.8)],[.34]*6,COP,sides=8,per=3),*[lathe([(.34,.22),(.5,.18),(.5,-.18),(.34,-.22)],BRASS,10).move(s*6.2,y,-1.0+.05*y) for y in(4.0,8.2)])
    b(lathe([(0,.9),(.62,.62),(.9,0),(.62,-.62),(0,-.9)],COP,14).rot(90,0,0).move(6.2,6.2,-1.5),lathe([(.0,.2),(.62,.2),(.7,.0)],IVORY,14).rot(-90,0,0).move(6.2,6.2,-2.1),block(.09,.6,.06,rgb(210,50,40),bev=0).rot(0,0,-38).move(6.35,6.35,-2.38))
    # the bellows on their stand
    b(*[beam((-9.4+x,0,-1.2+z),(-9.2+x*.8,2.4,-1.2+z*.8),.36,.36,WOODD,n=1) for x in(-1.4,1.4) for z in(-1.2,1.2)],block(3.6,.4,3.2,WOODL,bev=.06).move(-9.2,2.5,-1.2))
    B=Pen(f,'Bellow');B(*[sheet(lambda u,v,k=k:(-7.3-(3.5*v),3.1+.9*k+(.34*(k%2)),-1.2+math.sin((u-.5)*pi)*1.0*(1-abs(v-.35)*.5)),6,3,.5,rgb(130,56,48) if k%2 else rgb(96,40,38)) for k in range(0)])
    for k in range(6): w=.52+.48*math.sin((k+.6)/6.2*pi);B(slab([(-.2-.1*(k%2),-.55*w-.2),(-1.6,-1.25*w-.12*(k%2)),(-3.4,-1.05*w-.12*(k%2)),(-3.9,0),(-3.4,1.05*w+.12*(k%2)),(-1.6,1.25*w+.12*(k%2)),(-.2-.1*(k%2),.55*w+.2)],.34,rgb(134,56,48) if k%2 else rgb(98,40,40),sharp=30).rot(90,0,0).move(-7.2,3.0+.33*k,-1.2))
    for y in(2.78,4.98): B(slab([(-.1,-.55),(-1.6,-1.45),(-3.5,-1.25),(-4.1,0),(-3.5,1.25),(-1.6,1.45),(-.1,.55)],.24,WOODL).bevel(.05).rot(90,0,0).move(-7.2,y,-1.2))
    b(lathe([(.42,0),(.34,.7),(.2,1.8),(.26,1.9)],BRASS,10).rot(0,0,-90).move(-7.0,3.2,-1.2));B(loft([(-10.8,5.0,-1.2),(-12.2,5.5,-1.2),(-12.9,5.4,-1.2)],[.2,.18,.22],WOODD,sides=7),*[ball(.3,BRASS,(-13.0,5.4,-1.2))]);return f
def band(prof,col,n=18): # a hoop: its profile runs round and closes, nothing is filled in
    m=len(prof);V=[(math.sin(2*pi*k/n)*r,y,math.cos(2*pi*k/n)*r) for k in range(n) for r,y in prof];F=[(k*m+i,k*m+(i+1)%m,(k+1)%n*m+(i+1)%m,(k+1)%n*m+i) for k in range(n) for i in range(m)]
    p=Piece(V,F,col);c=np.array(p.V)[list(F[0])];nrm=np.cross(c[1]-c[0],c[2]-c[0]);mid=np.array([0,0,0]);out=c.mean(0)*np.array([1,0,1]);inner=min(r for r,_ in prof)
    lead=c.mean(0)-np.array([math.sin(pi/n),0,math.cos(pi/n)])*(sum(r for r,_ in prof)/m)
    return p if nrm@lead>0 else Piece(V,[f[::-1] for f in F],col)
def crucible(): # a pot on a gantry; the joint Pot tips it towards -z
    f=kit('f_crucible');b=Pen(f);f.joint('Pot',(0,6.2,0),'Body')
    for s in(-1,1): b(beam((s*4.0,0,1.8),(s*3.3,8.6,0),.62,.62,WOODD),beam((s*4.0,0,-1.8),(s*3.3,8.6,0),.62,.62,WOODD),beam((s*3.85,1.5,-1.5),(s*3.85,1.5,1.5),.4,.4,WOODL,n=1),block(1.3,1.5,1.1,IRON,bev=.09).move(s*3.3,8.5,0),lathe([(.0,.4),(.52,.34),(.6,0),(.52,-.34),(0,-.4)],BRASS,12).rot(0,0,90).move(s*3.1,6.2,0),beam((s*3.3,8.2,0),(s*3.2,5.7,0),.5,.24,IRON,n=1))
    b(beam((-4.6,9.2,0),(4.6,9.2,0),.8,.9,WOODL),*[rope((s*3.3,9.2,0),.72,.72,.16,rgb(206,176,120),12,6).rot(0,0,90,at=(s*3.3,9.2,0)) for s in(-1,1)],lathe([(.3,.3),(.62,.26),(.62,-.26),(.3,-.3)],IRON2,14).rot(0,0,90).move(0,9.2,0))
    P=Pen(f,'Pot');P(lathe([(1.35,-2.1),(1.75,-1.7),(2.15,-.6),(2.25,.7),(2.5,1.15),(2.5,1.45),(2.12,1.45),(1.95,.9),(1.7,-.6),(0,-1.4)],IRON,18,sharp=30).move(0,6.2,0),*[band([(2.24,.2),(2.42,.14),(2.42,-.14),(2.2,-.2)],BRASS).move(0,6.2+y,0) for y in(.35,)],band([(1.86,.14),(2.02,.1),(1.98,-.12),(1.8,-.16)],BRASS).move(0,5.0,0),sheet(lambda u,v:((u-.5)*1.5*(1-.45*v),7.5+.25*v-.32*math.cos((u-.5)*pi)*(.4+.6*v),-2.0-1.35*v),6,3,.2,IRON),*[bar((s*2.2,6.2,0),(s*3.4,6.2,0),.3,IRON2,8) for s in(-1,1)])
    P(*[lathe([(0,.17),(.14,.1),(.17,0)],BRASS,6).rot(-90,0,0).rot(0,-a,0).move(math.sin(math.radians(a))*2.42,6.55,-math.cos(math.radians(a))*2.42) for a in range(0,360,30)],loft([(3.3,6.2,0),(4.7,6.2,0),(4.9,5.6,0),(4.9,4.4,0)],[.2,.2,.18,.22],IRON2,sides=6))
    P.glow(FIRE,disk(1.98,7.18,FIRE,18,3,'glow'),name='Melt');P.glow(HOT,*[lathe([(0,.16),(r,.06),(r*1.1,0)],HOT,9,mat='glow').move(x,7.2,z) for x,z,r in((.4,.3,.42),(-.7,-.5,.3),(-.2,.9,.24),(.9,-.7,.2))])
    P(slab([(-.75,.4),(0,1.0),(.75,.4),(.45,-.65),(0,-1.0),(-.45,-.65)],.24,BRASS,ridge=.16).move(0,5.5,-2.28));P.glow(FIRE,slab([(-.28,.1),(0,.45),(.28,.1),(0,-.5)],.3,FIRE,'glow',ridge=.12).move(0,5.5,-2.42));return f
def moulds(): # a stone table: a channel, a mould for a sword, three small ones
    f=kit('f_moulds');b=Pen(f);b(block(10.4,1.0,5.6,STONE_,bev=.14).move(0,3.3,0),*[block(1.5,2.9,4.6,mix(STONE_,BRK,.4),.92,bev=.1).move(x,1.4,0) for x in(-3.9,3.9)],block(6.2,.5,3.4,WOODD,bev=.06).move(0,1.0,.2),*[block(1.4,.42,.7,c,.86,bev=.06).rot(0,r,0).move(x,y,z) for x,y,z,r,c in((-1.6,1.45,0,8,IRON2),(0,1.45,.2,-5,COP),(1.6,1.45,0,4,BRASS),(-.8,1.86,.1,90,BRASS),(.9,1.86,.1,84,IRON2))])
    tray=lambda w,d,x,z:[block(w,.55,d,rgb(82,70,78),bev=.09).move(x,4.05,z)]
    b(*tray(8.6,2.0,-.4,-1.35),*tray(2.3,2.0,-3.4,1.25),*tray(2.3,2.0,-.6,1.25),*tray(2.3,2.0,2.2,1.25))
    sw=[(-4.0,-1.35),(-3.7,-1.62),(-2.6,-1.55),(-2.6,-2.0),(-2.2,-2.0),(-2.15,-1.72),(1.9,-1.72),(3.3,-1.35),(1.9,-.98),(-2.15,-.98),(-2.2,-.70),(-2.6,-.70),(-2.6,-1.15),(-3.7,-1.08)]
    flatp=lambda o,y,c:up(Piece([(x,y,z) for x,z in o],[tuple(range(len(o)))],c,'glow'))
    b.glow(FIRE,flatp(sw,4.36,FIRE),name='Melt');b.glow(HOT,flatp([(-2.0,-1.45),(1.8,-1.45),(2.6,-1.35),(1.8,-1.25),(-2.0,-1.25)],4.39,HOT))
    for x,o in((-3.4,[(math.sin(k/18*2*pi)*(.62),math.cos(k/18*2*pi)*(.62)) for k in range(18)]),(-.6,[(-.62,-.3),(-.32,.05),(0,-.45),(.32,.05),(.62,-.3),(.5,.5),(-.5,.5)]),(2.2,[(0,-.65),(.5,-.1),(.28,.6),(-.28,.6),(-.5,-.1)])): b.glow(FIRE,flatp([(x+a,1.25+c) for a,c in o],4.36,FIRE),name='Cast')
    b(*[bar((4.35,4.0,-1.9+.0),(4.35,4.0,1.9),.2,IRON2,6)],lathe([(.5,0),(.62,.5),(.55,.55),(.42,.12),(0,.1)],IRON,10).move(4.6,3.9,1.9),bar((4.6,4.3,1.9),(6.3,5.6,2.4),.12,WOODD));return f
def anvil():
    f=kit('f_anvil');b=Pen(f);f.joint('Hammer',(3.4,4.9,-.2),'Body')
    b(lathe([(2.5,0),(2.35,.4),(2.2,1.9),(2.35,2.25),(2.0,2.4),(0,2.4)],WOODD,14,sharp=26,wave=lambda a,y:1+.03*math.cos(a*7)).paint(lambda v,c:mix(c,WOODL,.6*(v[1]>2.2)*(.5+.5*math.cos(math.hypot(v[0],v[2])*9)))),*[lathe([(2.3,.2),(2.5,.16),(2.5,-.16),(2.3,-.2)],IRON,16).move(0,y,0) for y in(.6,1.8)],*[lathe([(0,.15),(.13,.08),(.15,0)],BRASS,6).rot(-90,0,0).rot(0,-a,0).move(math.sin(math.radians(a))*2.46,1.8,-math.cos(math.radians(a))*2.46) for a in range(0,360,40)])
    prof=[(-1.7,2.4),(1.7,2.4),(1.55,2.85),(.85,3.2),(.8,3.75),(1.7,4.15),(2.0,4.3),(2.0,5.05),(-2.0,5.05),(-2.0,4.45),(-.85,3.8),(-.85,3.2),(-1.55,2.85)]
    b(slab(prof,1.7,IRON).bevel(.12,24,1.5),loft([(-1.9,4.72,0),(-3.1,4.76,0),(-4.4,5.0,0)],[(.62,.36),(.44,.3),(.04,.04)],IRON,sides=8,up=(0,0,1),e=2.4),slab([(1.9,4.45),(3.0,4.7),(3.0,5.05),(1.9,5.05)],1.4,IRON).bevel(.07,24,1.4),block(3.7,.12,1.5,rgb(176,184,210),bev=.04).move(0,5.1,0))
    b(*[p for s in(-1,1) for p in(slab([(math.sin(k/12*2*pi)*(.5 if k%2 else .22),math.cos(k/12*2*pi)*(.5 if k%2 else .22)) for k in range(12)],.08,BRASS,ridge=.06).move(.05,4.62,s*.88),)],*[loft([(math.cos(q)*r*s-.0+s*1.15,3.05+math.sin(q)*r,-1.0) for q,r in((k*.6,.34*(1-.08*k)) for k in range(9))],[.05]*3,BRASS,sides=5,per=1) for s in(-1,1)])
    # the piece on it, still hot
    hot=W.blade(5.0,-2.2,W.wtip(.42,.82,.8),W.wtip(.36,.84,.8),lambda t:0,.11,cols=dict(flat=rgb(255,150,60),hollow=rgb(255,220,130),lip=rgb(255,190,90),bevel=rgb(255,226,150),back=rgb(230,90,40)),n=16)
    b.glow(FIRE,*[Piece(p.V,p.F,FIRE,'glow',p.sharp).rot(0,0,90).move(.4,5.26,-.1) for p in hot],name='Work')
    H=Pen(f,'Hammer');H(bar((3.4,4.9,-.4),(2.6,8.6,.6),.17,WOODD,8),*[p.rot(0,-24,-14).move(2.45,8.9,.65) for p in(block(1.1,1.1,2.1,IRON2,bev=.12),block(1.22,1.22,.3,BRASS,bev=.06).move(0,0,-1.0),block(1.22,1.22,.3,BRASS,bev=.06).move(0,0,1.0))],cord(4.95,5.9,rgb(140,46,44),.2,.2).rot(0,0,0).move(3.25,0,-.3)) if False else H(*[p.rot(0,0,-16).rot(0,30,0).move(2.5,2.4,-1.9) for p in(bar((0,0,0),(0,4.2,0),.17,WOODD,8),cord(.3,1.5,rgb(150,46,44),.2,.2),block(1.05,1.1,2.1,IRON2,bev=.12).move(0,4.4,0),block(1.18,1.24,.28,BRASS,bev=.06).move(0,4.4,-1.0),block(1.18,1.24,.28,BRASS,bev=.06).move(0,4.4,1.0),lathe([(0,.3),(.24,.2),(.22,-.1)],BRASS,8).move(0,5.0,0))]);return f
def trough(): # the quench: a long stone bath, runes, a swinging ladle
    f=kit('f_quench');b=Pen(f);w,d,h=8.2,3.9,3.0
    out=lambda k,y:[(sx*(w/2-c1)*k if c1 else 0,y,0) for sx,c1 in()]
    def rim(hw,hd,c,y): return [(-hw+c,y,-hd),(hw-c,y,-hd),(hw,y,-hd+c),(hw,y,hd-c),(hw-c,y,hd),(-hw+c,y,hd),(-hw,y,hd-c),(-hw,y,-hd+c)]
    L=[rim(3.7,1.55,.8,0),rim(3.8,1.65,.8,.5),rim(3.6,1.5,.8,.8),rim(4.0,1.85,.8,2.5),rim(4.3,2.1,.9,2.6),rim(4.3,2.1,.9,3.1),rim(3.7,1.5,.8,3.1),rim(3.6,1.4,.8,2.2)];V=[p for q in L for p in q];n=8
    b(Piece(V,[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(len(L)-1) for i in range(n)]+[tuple(range(n))],STONE_,sharp=20).fix().bevel(.07))
    b.glow(AQUA,up(Piece(rim(3.66,1.46,.8,2.72),[tuple(range(8))],AQUA,'glow')),name='Water');b.glow(rgb(190,250,255),*[lathe([(r,.0),(r*1.05,.05),(r*1.12,.0)],rgb(200,250,255),16,mat='glow').move(x,2.76,z) for x,z,r in((-1.2,.2,.7),(-1.2,.2,1.15),(1.7,-.3,.5))])
    b.glow(AQUA,*[p.rot(0,90,0).move(-2.7+1.08*i,1.62,-1.74) for i in range(6) for p in W.rune(i,0,0,.40,.18,AQUA,.10)]);b(*[loft([(s*3.9,.3,-1.9),(s*4.2,1.5,-2.0),(s*4.0,2.8,-2.1),(s*4.5,3.5,-2.4)],[.3,.26,.24,.1],BRASS,sides=6) for s in(-1,1)])
    f.add(b.j,*[p.rot(0,0,62).move(2.3,3.6,.2) for p in W.blade(5.0,-1.2,W.wtip(.40,.82,.8),W.wtip(.34,.84,.8),lambda t:0,.10,cols=dict(flat=rgb(170,190,220),hollow=rgb(90,110,160),bevel=rgb(236,246,255)),n=12)+W.wrap(-2.6,-1.25,rgb(60,40,60),rgb(190,60,60),.17,.22)],name='Rest');return f
def brewing(): # cauldron, shelf of bottles, scales, a book, herbs that dry
    f=kit('f_brew');b=Pen(f);f.joint('Ladle',(-3.4,5.2,-.4),'Body');f.joint('Pan',(3.5,6.9,-1.3),'Body');PU=rgb(120,70,170)
    b(block(7.6,.55,4.2,WOODL,bev=.09).move(2.5,3.7,.2),*[lathe([(.34,0),(.42,.3),(.24,.7),(.34,1.8),(.24,2.9),(.42,3.4)],WOODD,8).move(x,0,z) for x in(-.7,5.7) for z in(-1.3,1.7)],block(7.0,.3,3.4,WOODD,bev=.05).move(2.5,1.0,.2),*[beam((-.9,y,2.5),(5.9,y,2.5),1.3,.3,WOODL,n=1) for y in(6.6,8.9)],*[beam((x,3.9,2.7),(x,10.6,2.7),.45,.45,WOODD,n=1) for x in(-1.0,6.0)],*[sheet(lambda u,v:((u-.5)*7.9*(1+.06*v)+2.5,11.3-1.0*v,2.9-2.2*v),8,2,.3,PU)])
    C=[rgb(255,86,96),rgb(90,200,255),rgb(140,255,130),rgb(255,214,90),rgb(206,120,255),rgb(255,150,70)];g=random.Random(6)
    for r,(y,z) in enumerate(((6.76,2.4),(9.06,2.4))):
        for i in range(7): q,cap=flask_(C[(i+r*2)%6],1.0+.35*g.random(),.40+.06*g.random(),(i+r)%3);x=-.4+.97*i;b.glow(C[(i+r*2)%6],q.move(x,y,z));b(*[p.move(x,y,z) for p in cap])
    for i,(x,z,k) in enumerate(((.2,-.9,2),(1.0,-.2,0),(5.4,.9,1))): q,cap=flask_(C[(i*2+1)%6],1.5,.55,k);b.glow(C[(i*2+1)%6],q.move(x,3.98,z));b(*[p.move(x,3.98,z) for p in cap])
    b(*[p.rot(0,-12,0).move(2.3,4.05,-.7) for p in(block(1.7,.16,1.5,rgb(120,44,60),bev=.03),*[sheet(lambda u,v,s=s:(s*(.03+.8*u),.12+.16*math.sin(u*pi)**.7,(v-.5)*1.36),5,1,.1,IVORY) for s in(-1,1)],*[block(.52,.03,.06,rgb(120,100,110),bev=0).move(s*.42,.30,-.45+.2*k) for s in(-1,1) for k in range(5)])])
    b(lathe([(.62,0),(.55,.16),(.13,.3),(.1,2.8),(.18,2.9),(0,3.1)],BRASS,10).move(3.9,3.98,-.9));P=Pen(f,'Pan');P(beam((2.8,6.85,-.9),(5.0,6.95,-.9),.12,.14,BRASS,n=1),*[p for x in(2.8,5.0) for p in(lathe([(.0,-.02),(.42,.05),(.55,.22),(.5,.22),(.4,.1),(0,.04)],BRASS,12).move(x,5.2,-.9),*[bar((x+math.sin(a)*.5,5.4,-.9-math.cos(a)*.5),(x,6.85,-.9),.03,BRASS,4) for a in(.3,2.4,4.5)])])
    b(*[p.move(4.4,3.98,.3) for p in(lathe([(.42,0),(.5,.1),(.34,.22),(.66,.8),(.7,.86),(.58,.86),(.2,.36),(0,.34)],STONE_,12),bar((.1,.45,0),(.75,1.5,.2),.13,STONE_,7))])
    # the cauldron on its fire
    b(lathe([(1.0,1.2),(1.7,1.45),(2.2,2.3),(2.25,3.2),(1.9,3.9),(2.05,4.15),(2.35,4.25),(2.35,4.5),(1.85,4.5),(1.75,4.0)],IRON,18,sharp=34).move(-3.4,0,-.4),*[loft([(-3.4+math.sin(a)*1.5,1.6,-.4-math.cos(a)*1.5),(-3.4+math.sin(a)*2.0,.8,-.4-math.cos(a)*2.0),(-3.4+math.sin(a)*1.9,0,-.4-math.cos(a)*1.9)],[.34,.26,.36],IRON,sides=6) for a in(.5,2.6,4.7)],*[p.move(-3.4,2.7,-.4) for p in(lathe([(2.24,.2),(2.42,.12),(2.42,-.12),(2.2,-.2)],BRASS,18),)],*[loft([(-3.4+s*(2.2+.55*math.sin(q)),3.4-.55*math.cos(q),-.4) for q in np.linspace(0,pi,7)],[.13]*3,BRASS,sides=6,per=1) for s in(-1,1)])
    G=rgb(130,255,130);b.glow(G,disk(1.9,4.32,G,18,3,'glow').move(-3.4,0,-.4),name='Brew');b.glow(light(G,.5),*[ball(r,light(G,.4),(-3.4+x,4.35,-.4+z),'glow',9) for x,z,r in((.5,-.6,.34),(-.7,.2,.26),(.1,.7,.2),(1.0,.3,.18),(-.3,-1.1,.17))]);fires(b,(-3.4,.1,-.4),.42,rgb(120,140,255),3)
    b(*[bar((-3.4+math.sin(a)*1.2,.2,-.4-math.cos(a)*1.2),(-3.4-math.sin(a)*1.0,.35,-.4+math.cos(a)*1.0),.24,WOODD,6) for a in(.4,1.5,2.7)]);L=Pen(f,'Ladle');L(bar((-3.6,4.1,-.7),(-2.5,7.6,-.2),.13,WOODL,7),ball(.2,BRASS,(-2.48,7.7,-.18)))
    for i,x in enumerate((.2,1.5,2.8,4.1,5.2)): c=[rgb(110,170,90),rgb(196,120,180),rgb(230,190,100)][i%3];b(bar((x,10.3,1.5),(x,9.9,1.4),.04,rgb(206,176,120),4),*[leaf(1.15,.17,c,bend=.4).rot(180,0,0).rot(0,0,(k-1.5)*11).rot(0,k*50,0).move(x,10.0,1.4) for k in range(4)])
    return f
def rack(): # a wall of tools and finished blades
    f=kit('f_rack');b=Pen(f);b(*[beam((s*4.6,0,0),(s*4.6,9.6,0),.6,.6,WOODD) for s in(-1,1)],*[block(9.0,1.05,.26,mix(WOODL,WOODD,.25*(i%3)),bev=.05).move(0,1.7+1.12*i,.1) for i in range(7)],beam((-5.0,9.7,0),(5.0,9.7,0),.7,.8,WOODD),*[bar((x,y,0),(x,y,-.7),.11,IRON2,6) for y in(3.0,6.6) for x in(-3.4,-1.2,1.0,3.2)])
    sw=lambda c,L,w,gc:W.blade(L,1.3,W.wtip(w,.85,.8),W.wtip(w,.85,.8),lambda t:0,.10,W.DOUBLE,dict(flat=c,hollow=dark(c,.45),bevel=light(c,.6)),n=10)+W.wrap(-1.4,1.0,dark(gc,.4),gc,.16,.2,2)+[block(.4,.26,1.7,BRASS,bev=.06).move(0,1.15,0),lathe([(0,.2),(.24,0),(0,-.24)],BRASS,8).move(0,-1.6,0)]
    for x,c,L,w,gc,r in((-3.0,rgb(176,196,224),4.6,.34,rgb(180,50,50),0),(-1.1,rgb(236,196,110),4.2,.40,rgb(50,110,170),0),(.8,rgb(150,220,200),4.9,.30,rgb(90,60,150),0)): b(*[p.rot(0,90,0).rot(0,0,180).move(x,7.0,-.55) for p in sw(c,L,w,gc)])
    b(*[p.move(2.9,0,-.55) for p in(bar((0,2.6,0),(0,5.9,0),.13,WOODD,7),block(1.5,.75,.75,IRON2,bev=.09).move(0,6.2,0))],*[p.move(4.0,0,-.5) for p in(bar((-.16,3.0,0),(.18,5.2,0),.08,IRON2,5),bar((.16,3.0,0),(-.18,5.2,0),.08,IRON2,5),bar((.18,5.2,0),(.02,6.0,0),.09,IRON2,5),bar((-.18,5.2,0),(-.02,6.0,0),.09,IRON2,5))]);return f
def hall(): # open on three sides, a great roof with a gap for the chimney, the smith's sign, a floor of slabs with a ring of light
    f=kit('f_hall');b=Pen(f);f.joint('Sign',(0,17.6,-13.4),'Body');g=random.Random(4);R=[(0,8.2),(8.2,14.2),(14.2,19.4)]
    fl=[]
    for k,(r0,r1) in enumerate(R[1:]):
        n=(14,22)[k]
        for i in range(n): a0,a1=2*pi*(i+.5*k)/n,2*pi*(i+1+.5*k)/n;p=arcstone(a0,a1,r0,r1,mix(rgb(120,112,130),rgb(160,148,156),g.random()),n=2,top=.62,low=-.3,inset=.2,drop=.1);fl.append(p)
    fl+=[stone([AT(2*pi*i/8+(j)*2*pi/8,r) for j,r in((0,7.2),(1,7.2))]+[AT(2*pi*(i+1)/8,3.2),AT(2*pi*i/8,3.2)],mix(rgb(120,112,130),rgb(160,148,156),g.random()),top=.62,low=-.3,inset=.2) for i in range(8)]+[stone([AT(2*pi*j/8,3.0) for j in range(8)],rgb(92,80,98),top=.7,low=-.3)]
    b(*fl);b.glow(FIRE,*[loft([(math.sin(a)*7.7,.52,-math.cos(a)*7.7) for a in np.linspace(q*pi/4+.05,(q+1)*pi/4-.05,6)],[(.24,.12)]*2,FIRE,sides=4,per=1,mat='glow',up=(0,1,0)) for q in range(8)],name='Channel')
    P=[(x,z) for x in(-13.6,13.6) for z in(-11.5,11.0)]
    for x,z in P:
        b(slab([(-1.5,0),(1.5,0),(1.25,1.7),(-1.25,1.7)],3.0,STONE_).bevel(.12).move(x,.4,z),lathe([(.95,0),(.86,.4),(.80,13.6),(.92,14)],WOODD,10,sharp=40).move(x,2.1,z),*[lathe([(.86,.3),(1.06,.24),(1.06,-.24),(.86,-.3)],BRASS if q else IRON,12).move(x,y,z) for q,y in enumerate((2.9,9.4,14.6))])
        sx,sz=(1 if x<0 else -1),(1 if z<0 else -1);b(beam((x,11.6,z),(x+sx*3.6,15.6,z),.6,.6,WOODD),beam((x,11.6,z),(x,15.6,z+sz*3.4),.6,.6,WOODD))
    for z in(-11.5,11.0): b(beam((-16,16.3,z),(16,16.3,z),1.1,1.2,WOODL,n=3))
    for x in(-13.6,13.6): b(beam((x,16.3,-14),(x,16.3,13.5),1.0,1.1,WOODL,n=3))
    RC,RD=rgb(152,56,50),rgb(104,34,40)
    for s in(-1,1): # two swept slopes in rows of tiles; the ridge stays open in the middle at the back for the chimney
        def slope(u,v,s=s): z=-15.5+30.5*u;return (z,17.2+8.4*max(0.,1-v)**1.35+1.1*(2*u-1)**4+.5*v**6,s*(1.0+17.6*v))
        q=lambda u,v:(lambda p:(p[2],p[1],p[0]))(slope(u,v))
        for r in range(6): v0,v1=r/6,(r+1.18)/6;b(sheet(lambda u,v,v0=v0,v1=v1:tuple(A(q(u,min(1.03,v0+(v1-v0)*v)))+[0,.16*v+.10*abs(math.sin(u*14*pi)),0]),28,2,.3,RC if r%2 else mix(RC,RD,.5),sharp=50))
        b(loft([q(0,v) for v in np.linspace(0,1.02,7)],[(.34,.42)]*3,BRASS,sides=5,per=1),loft([q(1,v) for v in np.linspace(0,1.02,7)],[(.34,.42)]*3,BRASS,sides=5,per=1),loft([A(q(u,1.03))+[0,-.1,0] for u in np.linspace(0,1,9)],[(.3,.3)]*3,BRASS,sides=5,per=1))
        for z,u in((-15.6,0),(15.1,1)): b(loft([A(q(u,1.0)),A(q(u,1.0))+[s*1.2,.5,-.3],A(q(u,1.0))+[s*1.7,1.7,-.3]],[.42,.3,.03],BRASS,sides=6))
    b(loft([(0,26.6,-16),(0,25.6,-8),(0,25.5,3)],[(.7,.8)]*3,RD,sides=6,e=3,per=3),loft([(0,26.4,-15.6),(0,27.6,-16.8),(0,29.6,-16.6)],[.6,.45,.04],BRASS,sides=7))
    # the frame that carries the roof: rafters under the tiles, king post, struts, a crest in the gable
    zq=lambda z:(z+15.5)/30.5
    for z in(-13.4,-1.0,12.8):
        for s in(-1,1):
            r=[A((p[2]*s if s>0 else p[2],p[1],p[0])) for p in[slope(zq(z),v,1) for v in(.0,.2,.4,.6,.8,.98)]];r=[A((s*abs(p[0]),p[1]-.75,z)) for p in r];b(loft(r,[(.42,.40)]*3,WOODD,sides=4,sec=[(.85,.85),(-.85,.85),(-.85,-.85),(.85,-.85)],per=2,sharp=20))
            b(beam((s*13.6,16.7,z),(s*13.6,18.0,z),.7,.7,WOODD,n=1),beam((s*6.8,16.7,z),(s*6.8,20.4,z),.55,.55,WOODD,n=1),beam((s*13.0,16.9,z),(s*7.0,19.9,z),.4,.4,WOODD,n=1))
        if z<12: b(beam((0,16.7,z),(0,24.9,z),.8,.8,WOODD,n=1),beam((-13.6,16.5,z),(13.6,16.5,z),.8,.8,WOODL,n=2))
        b(beam((-7.0,20.3,z),(7.0,20.3,z),.6,.55,WOODL,n=2))
    b(slab([(0,2.4),(1.5,1.3),(1.9,-.3),(1.0,-1.8),(0,-2.5),(-1.0,-1.8),(-1.9,-.3),(-1.5,1.3)],.5,RD).bevel(.1).move(0,20.6,-14.0),slab([(0,1.7),(.75,.35),(.35,-.2),(.65,-.95),(0,-1.75),(-.65,-.95),(-.35,-.2),(-.75,.35)],.3,BRASS,ridge=.2).move(0,20.6,-14.3))
    # the stack goes on through the open end of the ridge
    b(loft([(0,21.8,10.6),(0,27.0,10.6),(0,31.4,10.6)],[(1.8,1.7),(1.65,1.6),(1.6,1.55)],BRK,sides=8,e=3.2,per=2,sharp=20),*[loft([(0,y-.4,10.6),(0,y+.4,10.6)],[(r_,r_)]*2,IRON,sides=8,e=3.2,per=1,sharp=20) for y,r_ in((26.8,2.0),(31.2,2.05))],*[block(.75,1.2,.75,IRON,bev=.06).move(x,32.1,10.6+z) for x in(-1.4,1.4) for z in(-1.4,1.4)]);fires(b,(0,31.2,10.6),.75,FIRE,3)
    S_=Pen(f,'Sign');S_(*[bar((x,17.4,-13.4),(x,15.6,-13.4),.1,IRON2,5) for x in(-2.4,2.4)],slab([(-3.6,1.3),(-3.0,1.75),(3.0,1.75),(3.6,1.3),(3.3,-1.2),(0,-1.75),(-3.3,-1.2)],.5,WOODD).bevel(.1).move(0,13.9,-13.4),*[p.move(0,13.95,-13.75) for p in(slab([(-1.5,.1),(1.2,.1),(2.0,.35),(2.0,.62),(-1.3,.62),(-2.4,.45)],.24,BRASS).bevel(.04),slab([(-.45,.1),(.45,.1),(.35,-.4),(.9,-.8),(-.9,-.8),(-.35,-.4)],.24,BRASS).bevel(.04))],*[p.rot(0,0,-28).move(.35,14.9,-13.8) for p in(block(.2,1.5,.2,BRASS,bev=.02),block(.95,.42,.34,BRASS,bev=.05).move(0,.75,0))])
    for s in(-1,1): # banners and lanterns between the posts
        b(sheet(lambda u,v,s=s:(s*10.6+(u-.5)*2.4,15.4-5.4*v-(.7 if v>.95 else 0)*(1-abs(u-.5)*2)*-1,-11.6-.25*math.sin(v*5)*v),4,7,.1,rgb(166,44,48)).shade(1,.7,1.1),bar((s*10.6-1.5,15.5,-11.6),(s*10.6+1.5,15.5,-11.6),.14,BRASS,6),*[slab([(-.55,.5),(0,.95),(.55,.5),(.35,-.6),(0,-.9),(-.35,-.6)],.1,BRASS,ridge=.06).move(s*10.6,12.9,-12.0)])
        hang(b,(s*6.2,15.4,-11.6),1.1,rgb(255,190,110));hang(b,(s*13.6,15.4,0),1.1,rgb(255,190,110))
    return f
def chains(): # one strand; the pot hangs on two of them
    f=kit('f_chain');b=Pen(f);b(*W.chain([(0,0,0),(0,7,0),(0,14.5,0)],.62,IRON2,.15),lathe([(.0,.5),(.42,.4),(.5,0),(.42,-.4),(0,-.5)],BRASS,10).move(0,-.1,0));return f
ALL=dict(f_chain=chains,f_furnace=furnace,f_crucible=crucible,f_moulds=moulds,f_anvil=anvil,f_quench=trough,f_brew=brewing,f_rack=rack,f_hall=hall)
