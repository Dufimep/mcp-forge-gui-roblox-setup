"""The lobby: paved ring road, avenues, plaza, courts, koi pond, party camp, pavilion, hedges, lantern strings.
Paving: y 0 is the ground it lies on, its walking surface is at y .36. Everything else stands on y 0, front -z."""
from land import *
SAND,SAND2,GROUT=rgb(202,187,158),rgb(182,165,137),rgb(126,112,98);CURB,CURB2=rgb(150,158,186),rgb(120,128,162);NAVY=rgb(44,66,136);LEAF,LEAF2=rgb(64,142,70),rgb(116,190,92);WATER=rgb(70,190,214)
TOP=.36
def stone(pts,col,top=TOP,low=.2,inset=.16,drop=.05): # one laid slab: pts go round its outline on the ground (x,z)
    p=np.array(pts,float);c=p.mean(0);d=p-c;L=np.linalg.norm(d,axis=1)[:,None];o=p-d/L*.10;i=p-d/L*(.10+inset);n=len(p)
    V=[(x,low,z) for x,z in o]+[(x,top-drop,z) for x,z in o]+[(x,top,z) for x,z in i];F=[(k,(k+1)%n,(k+1)%n+n,k+n) for k in range(n)]+[(k+n,(k+1)%n+n,(k+1)%n+2*n,k+2*n) for k in range(n)]+[tuple(range(2*n,3*n))]
    q=Piece(V,F,col,sharp=20);q.C[:2*n]=dark(col,.16);return q.fix()
def bed(pts,y=.24,col=GROUT): n=len(pts);return Piece([(x,y,z) for x,z in pts],[tuple(range(n))],col).fix() if n<5 else fanbed(pts,y,col)
def fanbed(pts,y,col): # a flat strip given as two rows
    h=len(pts)//2;a,b=pts[:h],pts[h:][::-1];V=[(x,y,z) for x,z in a]+[(x,y,z) for x,z in b];return Piece(V,[(i,i+1,h+i+1,h+i) for i in range(h-1)],col)
def up(p): # flat things face the sky
    n=np.zeros(3)
    for f in p.F: a,b,c=p.V[f[0]],p.V[f[1]],p.V[f[2]];n+=np.cross(b-a,c-a)
    if n[1]<0: p.F=[f[::-1] for f in p.F]
    return p
AT=lambda a,r:(math.sin(a)*r,-math.cos(a)*r) # angle 0 points to -z
def arcstone(a0,a1,r0,r1,col,n=1,**k): return stone([AT(a0+(a1-a0)*i/n,r1) for i in range(n+1)]+[AT(a1+(a0-a1)*i/n,r0) for i in range(n+1)],col,**k)
def tone(rn,a=SAND,b=SAND2): return mix(mix(a,b,rn.random()),(1,1,1),rn.uniform(-.0,.10))
def roadarc(): # fifteen degrees of the ring road, 139..161 studs from the middle of the island; the origin is that middle
    f=kit('roadarc');b=Pen(f);rn=random.Random(5);W=math.radians(15);h=W/2;n=6;P=[up(fanbed([AT(-h+W*i/n,161) for i in range(n+1)]+[AT(h-W*i/n,139) for i in range(n+1)],.24,GROUT))]
    R=[141,145.2,150,154.8,159];C=[7,6,6,7]
    for q in range(4):
        m=C[q];o=(q%2)*.5
        for k in range(-1,m+1):
            a0,a1=-h+W*(k+o)/m,-h+W*(k+1+o)/m;a0,a1=max(a0,-h),min(a1,h)
            if a1-a0>W/m*.2: P.append(arcstone(a0,a1,R[q],R[q+1],tone(rn),top=TOP+rn.uniform(-.02,.02)))
    for r0,r1,m in((139,141,7),(159,161,8)):
        for k in range(m): P.append(arcstone(-h+W*k/m,-h+W*(k+1)/m,r0,r1,CURB if k%2 else CURB2,top=.62,low=-.3,drop=.14))
    b(*P);return f
def straight(name,w,L,cols,rows): # a stretch of road along z, w wide, L long, middle at the origin
    f=kit(name);b=Pen(f);rn=random.Random(w);i=w/2-1.5;P=[up(bed([(-w/2,-L/2),(w/2,-L/2),(w/2,L/2),(-w/2,L/2)]))]
    X=np.linspace(-i,i,cols+1)
    for q in range(cols):
        o=(q%2)*.5
        for k in range(-1,rows+1):
            z0,z1=max(-L/2,-L/2+L*(k+o)/rows),min(L/2,-L/2+L*(k+1+o)/rows)
            if z1-z0>L/rows*.2: P.append(stone([(X[q],z0),(X[q+1],z0),(X[q+1],z1),(X[q],z1)],tone(rn),top=TOP+rn.uniform(-.02,.02)))
    m=max(2,round(L/5))
    for s in(-1,1):
        for k in range(m): z0,z1=-L/2+L*k/m,-L/2+L*(k+1)/m;P.append(stone([(s*i,z0),(s*w/2,z0),(s*w/2,z1),(s*i,z1)],CURB if (k+(s>0))%2 else CURB2,top=.62,low=-.3,drop=.14))
    b(*P);return f
def road(): return straight('road',22,14,4,3)
def lane(): return straight('lane',12,10,2,2)
def plazaarc(): # an eighth of the great plaza, 34..84 from the middle
    f=kit('plazaarc');b=Pen(f);rn=random.Random(9);W=math.radians(45);h=W/2;n=8;P=[up(fanbed([AT(-h+W*i/n,84) for i in range(n+1)]+[AT(h-W*i/n,32) for i in range(n+1)],.24,GROUT))]
    for r0,r1,m,ca,cb in((32,34.5,6,NAVY,dark(NAVY,.2)),(34.5,41,5,SAND,SAND2),(41,48,6,SAND,SAND2),(48,49.2,8,GOLD,GOLD),(49.2,57,6,SAND2,rgb(182,170,150)),(57,65,7,SAND2,rgb(182,170,150)),(65,66.2,10,GOLD,GOLD),(66.2,73,8,SAND,SAND2),(73,80,9,SAND,SAND2),(80,84,8,NAVY,dark(NAVY,.2))):
        for k in range(m): P.append(arcstone(-h+W*k/m,-h+W*(k+1)/m,r0,r1,tone(rn,ca,cb) if ca is not GOLD else GOLD,top=TOP+(.03 if ca is GOLD else rn.uniform(-.02,.02)),inset=.1 if ca is GOLD else .16))
    # a compass leaf of blue stone in the middle of the sector
    P+=[stone([AT(0,63.5),AT(.055,57),AT(0,50.5),AT(-.055,57)],rgb(86,128,206),top=TOP+.09,inset=.3)]
    b(*P);return f
def court(): # a round forecourt, sixteen across the radius
    f=kit('court');b=Pen(f);rn=random.Random(3);P=[]
    for r0,r1,m,ca,cb,t in((0,4.2,1,NAVY,NAVY,0),(4.2,5.2,16,GOLD,GOLD,.03),(5.2,9.8,12,SAND,SAND2,0),(9.8,14.4,18,SAND,SAND2,0),(14.4,16,20,CURB,CURB2,.0)):
        if r0==0: P.append(stone([AT(i/16*2*pi,r1) for i in range(16)],ca));continue
        for k in range(m): P.append(arcstone(2*pi*k/m,2*pi*(k+1)/m,r0,r1,tone(rn,ca,cb) if ca is SAND else (ca if k%2 else cb),top=TOP+t+(rn.uniform(-.02,.02) if ca is SAND else 0),low=-.3 if r1==16 else .2,n=1,inset=.1 if ca is GOLD else .16))
    b(up(Piece([(0,.24,0)]+[(math.sin(i/20*2*pi)*15.8,.24,math.cos(i/20*2*pi)*15.8) for i in range(20)],[(0,1+i,1+(i+1)%20) for i in range(20)],GROUT)),*P);return f
def pond(): # a koi pond, about thirty by twenty, with a small red bridge across its waist
    f=kit('pond');b=Pen(f);rn=random.Random(12);E=lambda a,k=1:(math.cos(a)*(14.2+1.6*math.cos(2*a)+1.2*math.sin(3*a+.6))*k,math.sin(a)*(9.6-2.4*math.cos(2*a)+.8*math.cos(3*a))*k)
    n=26;o=[E(i/n*2*pi,.97) for i in range(n)];b(up(Piece([(0,.05,0)]+[(x,.05,z) for x,z in o],[(0,1+i,1+(i+1)%n) for i in range(n)],rgb(30,92,120))))
    w=up(Piece([(0,.42,0)]+[(x,.42,z) for x,z in o],[(0,1+i,1+(i+1)%n) for i in range(n)],WATER,mat='spirit'));b.glow(WATER,w,t=.28,mat='spirit')
    for i in range(30):
        a=i/30*2*pi+rn.uniform(-.05,.05);x,z=E(a);s=rn.uniform(1.0,1.75);b(rock(s,STONE if i%3 else STONE2,i,24,sq=(1.15,.72,1.0),jag=.2).move(x,.25*s,z))
        if i%4==1: b(rock(s*.7,rgb(112,176,88),i+40,20,sq=(1.1,.4,1),jag=.2).move(x,.25*s+.72*s*.75,z))
    for i,(x,z,r) in enumerate(((-7,2.6,1.7),(-9.2,-.8,1.2),(-5.2,-3.4,1.4),(7.6,-2.6,1.6),(9.4,1.4,1.3),(6.0,3.6,1.1))):
        c=LEAF2 if i%2 else LEAF;b(up(Piece([(x,.52,z)]+[(x+math.cos(k/11*5.7+i)*r,.50+.05*(k%2),z+math.sin(k/11*5.7+i)*r) for k in range(12)],[(0,1+k,2+k) for k in range(11)],c)))
        if i in(0,3,4):
            for k in range(12): a=k*2.4;q=.55 if k<6 else .95;b(shard((x,.62,z),(x+math.cos(a)*q,1.5-.55*(k>5),z+math.sin(a)*q),.24,rgb(255,176,206),rgb(255,240,246),flat=.4))
            b.glow(rgb(255,226,120),lathe([(0,.3),(.18,.1),(0,-.1)],rgb(255,226,120),6,sharp=8).move(x,1.0,z))
    for i,(x,z,a,c) in enumerate(((-3.4,1.2,35,rgb(255,120,60)),(3.6,-.4,-120,rgb(255,244,236)),(8.0,.2,80,rgb(255,190,70)),(-8.6,.9,200,rgb(255,96,72)))):
        s=Pen(f,f.joint(f'Orb{i+1}',(x,.5,z),'Body'));s(*[p.rot(0,a,0).move(x,.44,z) for p in(loft([(0,0,-1.3),(0,.05,-.5),(0,.03,.5),(.12,0,1.2)],[(.06,.05),(.36,.2),(.26,.16),(.04,.04)],c,sides=7,per=3,tip=rgb(255,250,244)),shard((0,.02,1.1),(.5,.02,2.0),.26,rgb(255,250,244)),shard((0,.02,1.1),(-.35,.02,1.95),.26,rgb(255,250,244)))])
    # the bridge
    Z=np.linspace(-9.6,9.6,13);Y=lambda z:.5+3.0*(1-(z/9.6)**2);R_=rgb(204,50,44)
    for i in range(len(Z)-1): z=(Z[i]+Z[i+1])/2;b(block(5.0,.34,1.5,TIMBER if i%2 else light(TIMBER,.12),bev=.05).rot(math.degrees(math.atan((Y(Z[i+1])-Y(Z[i]))/1.6))*-1,0,0).move(0,Y(z),z))
    for s in(-1,1):
        b(loft([(s*2.55,Y(z)-.25,z) for z in Z],[(.26,.34)]*3,R_,sides=4,per=1),loft([(s*2.55,Y(z)+1.9,z) for z in Z],[(.2,.2)]*3,R_,sides=6,per=1))
        for i in(0,3,6,9,12): b(lathe([(.24,0),(.24,2.3),(.34,2.35),(.34,2.6),(0,2.95)],R_ if i not in(0,12) else DRED,7).move(s*2.55,Y(Z[i])-.2,Z[i]))
    f.boxes=None;return f
def campfire(): # the Party Camp: a fire, three benches and three cushions
    f=kit('campfire');b=Pen(f);b(lathe([(0,.5),(3.0,.5),(3.4,.3),(3.4,0)],rgb(96,84,84),12,sharp=20),*[rock(.72,STONE if i%2 else STONE2,i+3,24,sq=(1,.8,1)).move(math.cos(i/11*2*pi)*3.0,.5,math.sin(i/11*2*pi)*3.0) for i in range(11)])
    b(*[loft([(math.cos(a)*2.0,.5,math.sin(a)*2.0),(math.cos(a)*.3,2.1,math.sin(a)*.3)],[.34,.26],rgb(92,58,42),sides=6,per=1,tip=rgb(48,34,36)) for a in(.3,1.55,2.8,4.05,5.3)])
    s=Pen(f,f.joint('Sway',(0,.8,0),'Body'))
    for i,(r,h,c) in enumerate(((1.25,5.0,rgb(255,120,40)),(.95,4.0,rgb(255,178,60)),(.6,2.9,rgb(255,236,150)))):
        for k in range(4-i): a=k/(4-i)*2*pi+i*.7;d=np.array([math.cos(a),0,math.sin(a)])*r*.55;s.glow(c,flame([d*1.0+[0,.7,0],d*1.5+[0,.7+h*.35,0],d*.7+[0,.7+h*.7,0],d*.9+[0,.7+h*(1 if k==0 else .8),0]],r*.9,c,per=2,sides=6,flat=.6))
    for i in range(3):
        a=math.radians(90+120*i);T=lambda p,a=a:p.rot(0,-math.degrees(a)+90,0).move(math.cos(a)*9.2,0,math.sin(a)*9.2)
        b(*[T(p) for p in(loft([(-3.6,1.25,0),(3.6,1.25,0)],[.95,.95],TIMBER,sides=9,per=2,sharp=24,e=2.6),lathe([(.82,0),(.6,.06)],light(TIMBER,.35),9).rot(0,0,90).move(-3.62,1.25,0),lathe([(.82,0),(.6,-.06)],light(TIMBER,.35),9).rot(0,0,90).move(3.62,1.25,0),*[block(.9,.8,1.9,dark(TIMBER,.25),bev=.06).move(x,.4,0) for x in(-2.4,2.4)],loft([(-2.2,2.12,0),(2.2,2.12,0)],[(.95,.16)]*2,(RED,rgb(58,110,200),rgb(236,178,66))[i],sides=8,per=1,up=(0,0,1),e=3))])
    return f
def pavilion(): # an open hall of four posts under a swept roof, twenty across
    f=kit('pavilion');b=Pen(f);b(base(12.6,1.0,STONE,8,0,rim=1.06).rot(0,22.5,0),block(17,.35,17,rgb(150,104,70),bev=.1).move(0,1.15,0),*[block(16.6,.06,.12,dark(TIMBER,.4),bev=0).move(0,1.35,z) for z in range(-8,9,2)])
    for x in(-1,1):
        for z in(-1,1): b(*post(x*7.4,z*7.4,1.2,10.4,.52,RED,cap=GOLD,foot=STONE2))
    for q in range(4): b(*[p.rot(0,90*q,0) for p in(beam((-8.6,10.4,-7.4),(8.6,10.4,-7.4),.9,.8,DRED),beam((-8.0,9.2,-7.4),(8.0,9.2,-7.4),.4,.4,TIMBER),*[block(.26,.9,.26,GOLD,bev=0).move(x,9.8,-7.4) for x in(-4,0,4)])])
    b(*hip(24,7.4,10.8,ROOF,ROOF2,lift=2.2),lathe([(0,2.6),(.5,1.9),(.9,1.2),(.5,.7),(1.0,.3),(1.1,-.3)],GOLD,10).move(0,18.6,0))
    for q in(1,2,3): # low benches on three sides
        T=lambda p,q=q:p.rot(0,90*q,0);b(T(block(12.4,.4,2.1,light(TIMBER,.1),bev=.08).move(0,2.7,-6.6)),*[T(block(.5,1.4,1.6,DRED,bev=.05).move(x,1.95,-6.6)) for x in(-5,0,5)])
    b(lathe([(2.6,0),(2.6,-.28),(.5,-.5),(.5,-1.6),(1.2,-1.9)],light(TIMBER,.12),12).move(0,3.2,0))
    for x,z in((-7.6,-7.6),(7.6,-7.6),(-7.6,7.6),(7.6,7.6)): hang(b,(x*1.22,8.6,z*1.22),.9)
    return f
def hedge(): # ten studs of clipped hedge with blossoms
    f=kit('hedge');b=Pen(f);rn=random.Random(4);b(block(10,.7,2.6,CURB2,bev=.14).move(0,.35,0));A,B=LEAF,LEAF2
    g=block(9.7,2.0,2.2,dark(A,.2),bev=.4).move(0,1.6,0).shade(1,.7,1.15);b(g)
    for i in range(30):
        x=-4.6+9.2*(i%10)/9+rn.uniform(-.2,.2);s=(-1,0,1)[i//10];y=2.55 if s==0 else 1.7+rn.uniform(-.5,.6);z=s*1.0+rn.uniform(-.1,.1);d=np.array([rn.uniform(-.7,.7),.45 if s else .42,s*.6 if s else rn.uniform(-.7,.7)]);b(shard((x,y,z),np.array([x,y,z])+d,.34,A if i%2 else mix(A,B,.6),B))
    for i in range(9): x,s=-4.2+i*1.05,(-1,1)[i%2];c=(rgb(255,150,196),rgb(255,240,250),rgb(255,214,110))[i%3];b(*[shard((x,2.35-.5*(i%3),s*1.15),(x+math.cos(k*1.57)*.42,2.35-.5*(i%3)+math.sin(k*1.57)*.42,s*1.35),.17,c,light(c,.3)) for k in range(4)])
    return f
def planter(): # a round stone tub of flowers
    f=kit('planter');b=Pen(f);rn=random.Random(8);b(lathe([(2.6,0),(2.6,.5),(2.2,.7),(2.0,1.5),(2.5,2.1),(2.7,2.5),(2.3,2.55),(2.2,2.2),(0,2.2)],IVORY,12,sharp=22).bevel(.06),lathe([(2.24,1.35),(2.28,1.15),(2.12,1.0)],NAVY,12));b(*bush((0,2.7,0),1.9,LEAF,LEAF2,16,3,w=.3,flat=.6))
    for i in range(12):
        a=i*2.4;r=.6+.13*i;c=(rgb(255,140,186),rgb(255,222,110),rgb(250,250,255),rgb(170,150,255))[i%4];o=np.array([math.cos(a)*r,4.05-.085*i,math.sin(a)*r]);b(*[shard(o,o+[math.cos(k*1.257+i)*.55,.22,math.sin(k*1.257+i)*.55],.2,c,light(c,.4),flat=.25) for k in range(5)],lathe([(0,.18),(.15,.04),(0,-.1)],GOLD,6).move(*(o+[0,.12,0])))
    return f
def festoon(): # paper lanterns on a rope between two posts, twenty-six apart
    f=kit('festoon');b=Pen(f)
    for s in(-1,1): b(*post(s*13,0,0,13.4,.42,DRED,cap=GOLD,foot=STONE2),lathe([(0,1.3),(.3,.9),(.55,.4),(.3,0)],GOLD,8).move(s*13,13.4,0))
    y=lambda x:12.6-2.6*(1-(x/13)**2);b(loft([(x,y(x),0) for x in np.linspace(-13,13,9)],[.09]*3,rgb(120,70,50),sides=5,per=1))
    for i,x in enumerate((-8.8,-4.4,0,4.4,8.8)): hang(b,(x,y(x)-1.7,0),.95 if i%2 else 1.15,PAPER if i%2 else rgb(255,150,120))
    b(*[slab([(-.45,0),(.45,0),(0,-1.0)],.08,(RED,GOLD,ROOF)[i%3]).move(x,y(x)-.1,0) for i,x in enumerate((-11,-6.6,-2.2,2.2,6.6,11))]);return f
def komainu(): # a lion dog of stone on its plinth
    f=kit('komainu');b=Pen(f);b(block(5.4,1.2,7.4,STONE2,bev=.14).move(0,.6,0),block(4.6,2.4,6.4,STONE,bev=.14).move(0,2.4,0),block(5.2,.6,7.0,STONE2,bev=.1).move(0,3.9,0),slab([(0,-.7),(.7,0),(0,.7),(-.7,0)],.2,GOLD,ridge=.08).move(0,2.4,-3.25))
    y=4.2;S=rgb(196,202,220);c=Clay().ball((0,y+2.0,1.5),(1.7,1.9,1.9)).ball((0,y+3.2,-.2),(1.55,1.9,1.6),k=.8).limb((.95,y+2.6,-.9),(1.05,y+.45,-1.7),.72,.55,.4).limb((-.95,y+2.6,-.9),(-1.05,y+.45,-1.7),.72,.55,.4).ball((1.05,y+.35,-2.0),(.68,.42,.8)).ball((-1.05,y+.35,-2.0),(.68,.42,.8)).ball((1.5,y+.7,1.0),(.75,.75,1.5)).ball((-1.5,y+.7,1.0),(.75,.75,1.5)).ball((0,y+5.6,-1.1),(1.6,1.45,1.5),k=.6).ball((0,y+5.1,-2.3),(1.05,.8,.9),k=.4).ball((.62,y+6.1,-2.2),(.42,.34,.4),k=.2).ball((-.62,y+6.1,-2.2),(.42,.34,.4),k=.2)
    b(c.mesh(900,56,S),lathe([(0,.3),(.36,.1),(.3,-.15),(0,-.25)],dark(S,.4),8).move(0,y+5.55,-3.12),loft([(-.8,y+4.75,-2.7),(0,y+4.55,-3.2),(.8,y+4.75,-2.7)],[.05,.1,.05],NIGHT,sides=4))
    for i in range(11): # curls of the mane
        a=math.radians(-128+25.6*i);p=(math.sin(a)*1.75,y+5.5+math.cos(a)*1.55,-.35);b(lathe([(0,.36),(.5,.16),(.62,-.1),(.3,-.36)],mix(S,ROOF,.35),8).rot(-90,0,0).move(*p),lathe([(0,.3),(.42,.1),(.5,-.1),(.3,-.3)],mix(S,ROOF,.5),8).rot(-90,0,0).move(p[0]*1.05,p[1]-.35,.75))
    b(*both(loft([(1.0,y+6.7,-.9),(1.7,y+7.2,-.8),(1.75,y+6.4,-1.0)],[.34,.3,.08],mix(S,ROOF,.35),sides=6)),flame([(0,y+2.0,3.0),(0,y+3.8,3.9),(0,y+5.4,3.5),(0,y+6.6,4.2)],1.3,mix(S,ROOF,.35),mat='solid',flat=.5),slab([(-.5,-.6),(.5,-.6),(.62,.4),(-.62,.4)],.7,RED).move(0,y+3.9,-1.75),lathe([(0,.42),(.36,.3),(.42,0),(.36,-.3),(0,-.42)],GOLD,9).move(0,y+3.3,-2.15))
    b.glow(rgb(120,220,255),*[lathe([(0,.16),(.17,0),(0,-.16)],rgb(120,220,255),6,sharp=8).move(s*.62,y+6.08,-2.58) for s in(-1,1)]);return f
def signpost(): # a post of three arrows; the words are put on by the map builder
    f=kit('signpost');b=Pen(f);b(*post(0,0,0,10.6,.44,TIMBER,cap=GOLD,foot=STONE2),rock(1.0,STONE,4,24,sq=(1.1,.7,1)).move(1.0,.35,.5),rock(.7,STONE2,6,24).move(-.9,.3,-.5),*hip(3.4,1.3,10.9,ROOF,ROOF2,lift=.6));hang(b,(0,8.9,-1.5),.55);return f
def cup(): # the champions' cup before the Hall of Fame
    f=kit('cup');b=Pen(f);b(base(5.4,1.1,STONE,10,0),base(4.0,1.1,NAVY,10,1.1),base(2.6,1.4,IVORY,10,2.2));b(lathe([(1.5,0),(1.5,.4),(.7,.8),(.45,1.6),(.7,2.2),(1.9,3.2),(2.5,4.8),(2.65,6.2),(2.35,6.2),(2.1,4.8),(0,3.6)],GOLD,16,sharp=30).move(0,3.6,0),*both(loft([(2.3,8.8,0),(3.9,9.0,0),(3.7,7.2,0),(2.0,6.4,0)],[.24,.3,.24],GOLD,sides=7)))
    s=[(math.sin(k/10*2*pi)*(1.15 if k%2==0 else .5),math.cos(k/10*2*pi)*(1.15 if k%2==0 else .5)) for k in range(10)];b.glow(rgb(150,226,255),slab(s,.3,rgb(150,226,255),'glow',ridge=.25).move(0,7.9,-2.45));o=Pen(f,f.joint('Orb1',(0,11.4,0),'Body'));o.glow(rgb(255,236,150),slab(s,.5,rgb(255,236,150),'glow',ridge=.35).scale(1.35).move(0,11.4,0));return f
ALL=dict(roadarc=roadarc,road=road,lane=lane,plazaarc=plazaarc,court=court,campfire=campfire,pavilion=pavilion,hedge=hedge,planter=planter,festoon=festoon,komainu=komainu,signpost=signpost,cup=cup)
if __name__=='__main__':
    import sys,view;L=[ALL[i]() for i in sys.argv[2].split(',')];[f.bake() for f in L];print({f.name:f.tris() for f in L});view.shot(L,sys.argv[1],angles=(28,),size=(460,400),samples=10,pitch=float(sys.argv[3]) if len(sys.argv)>3 else 16,height=float(sys.argv[4]) if len(sys.argv)>4 else None,cols=4)
