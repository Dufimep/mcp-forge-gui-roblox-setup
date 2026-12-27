"""The fourteen guardians, each with its own body, head, shoulders and weapon."""
import re
from kit import *;import weapons as W;from kit import _tag
C=open('/home/user/guardian-rising/src/ReplicatedStorage/Shared/Config.luau').read()
DEF={m[0]:dict(w=m[1],c1=rgb(*map(int,m[2].split(','))),c2=rgb(*map(int,m[3].split(',')))) for m in re.findall(r'\{ id = "(\w+)", name = "[^"]+", rarity.*?weapon = "(\w+)".*?c1 = rgb\(([^)]*)\), c2 = rgb\(([^)]*)\)',C)}
def start(id,arms=2):
    f=Figure(id,14);f.joint('Body',(0,6,0));f.joint('Tail',(0,4.4,0),'Body');f.joint('Head',(0,10.4,0),'Body')
    for s,i in((1,'R'),(-1,'L')): f.joint('Arm'+i,(s*2.8,9.2,0),'Body');f.joint('Fore'+i,(s*2.8,6.6,0),'Arm'+i)
    f.joint('Hand',(2.8,3.6,0),'ForeR');d=DEF[id];f.add('Hand',*W.ALL[d['w']]((2.8,3.6,0),d['c1'],d['c2']));spirit_tail(f,d['c1'],d['c2']);return f,d['c1'],d['c2']
def limbs(f,A,T,S,glove=None,plate=None,fin=0,glow=None): f.pair('ArmR','ArmL',*upper_arm(A,S));f.pair('ForeR','ForeL',*gauntlet(A,T,S,fin=fin,glow=glow),*fist(glove or S,plate or A))
def collar(c,r=1.5): return lathe([(.95,10.35),(r*.9,9.95),(r,9.55),(r*.9,9.4)],c,14)
def monk():
    f,c1,c2=start('monk');S=rgb(206,164,128);R=rgb(214,112,40);T=GOLD
    f.add('Body',torso(S,S).paint(lambda v,c:mix(c,dark(S,.3),gauss(v[1],7.7,.12)*.7*(v[2]<0))),*skirt(rgb(150,60,30),T,n=6,length=2.0,rows=2),rope((0,4.85,0),1.6,1.35,.27,rgb(236,214,160)),*banner(0,4.6,3.4,1.2,-1.5,R,T))
    f.add('Body',sheet(lambda u,v:body_at(-.95+2.2*u,lerpk([(0,9.7),(1,5.2)],v)-1.0*(u-.5),.2+.05*math.sin(u*12)),12,8,.12,R),sheet(lambda u,v:body_at(pi-1.3+2.5*u,9.7-4.6*v,.2+.05*math.sin(u*12)),8,4,.12,dark(R,.2)),loft([body_at(-.95+2.2*(i/12),9.7-1.0*(i/12-.5),.3) for i in range(13)],[.12]*3,T,sides=4,per=1))
    f.add('Body',*beads(13,1.95,1.85,(0,9.75,0),.42,[rgb(120,44,30),rgb(150,62,38),rgb(120,44,30),T],drop=.75),gem((0,7.75,-2.0),.5,c1),color=c1)
    f.add('Body',*[drape((-1.9,9.9,-.9),(-3.5,9.5,-1.0),(-3.9,6.6,-.9),(-2.6,6.9,-1.6),4,4,.0,R),drape((-1.9,9.9,1.0),(-3.5,9.5,1.0),(-3.9,6.4,1.0),(-2.4,6.6,1.6),4,4,0,dark(R,.15)),sheet(lambda u,v:(-1.6-2.1*u,10.05-.55*u*u+.15*math.sin(v*pi),-1.05+2.1*v),4,3,.12,R)])
    f.pair('ArmR','ArmL',upper_arm(S,S)[0]);f.pair('ForeR','ForeL',*gauntlet(rgb(236,220,186),T,S),*fist(S,rgb(236,220,186)))
    f.add('Head',skull_back(S),face(S,brow=.10,cheek=.08,nose=.2,snarl=0),*[lathe([(0,.1),(.09,.05),(.1,0)],dark(S,.3),6).move(x,Y+1.05-abs(x)*.12,z) for x in(-.35,0,.35) for z in(-.55,-.15)],slab([(-.16,0),(0,-.26),(.16,0),(0,.34)],.12,c1,'glow',ridge=.1).move(0,Y+.52,-1.22),color=c1)
    f.pair('Head','Head',loft([(1.05,Y+.3,.1),(1.28,Y-.1,.15),(1.1,Y-.85,.1)],[(.16,.28),(.2,.32),(.15,.2)],S,sides=6))
    f.add('Head',*halo((0,Y+.4,1.55),1.95,c1,rays=16,ray=.75,w=.17,alt=.5),color=c1);eyes(f,c1,slant=4,h=.07);return f
def jade():
    f,c1,c2=start('jade');A=rgb(34,122,76);L=rgb(104,196,112);T=GOLD;S=rgb(58,92,70)
    f.add('Body',torso(INK,S),*cuirass(A,T,point=.9),*lames(dark(A,.2),T),rope((0,4.85,0),1.6,1.3,.2,rgb(150,110,60)),*[leaf(2.7,.72,L if i%2 else A,bend=.5).rot(-162,0,0).move(0,4.9,-1.35).rot(0,i*360/8,0) for i in range(8)],gem((0,8.0,-2.3),.42,c1),collar(dark(A,.2)),color=c1)
    f.pair('Body','Body',*[leaf(2.9-.35*i,.95-.1*i,[A,L,A,L][i],bend=.45).rot(0,90,0).rot(0,0,-(52+24*i)).move(2.1+.1*i,9.95-.3*i,0) for i in range(4)],*[leaf(2.2,.62,L,bend=.4).rot(0,90,0).rot(0,s*42,-66).move(2.2,9.8,s*.55) for s in(-1,1)])
    limbs(f,A,T,S,fin=2,glow=c1);f.add('Head',skull_back(INK),face(rgb(176,216,180),snarl=.05,brow=.18),*dome(A,T,ridges=6),*neckguard(A,T,rows=2))
    f.pair('Head','Head',*[leaf(2.7-.45*i,.42,[L,A,L][i],bend=.5).rot(0,-70,0).rot(18+22*i,0,-24-13*i).move(1.25,Y+.55-.12*i,.0+.2*i) for i in range(3)])
    f.add('Head',leaf(2.6,.55,c1,mat='glow',bend=.5).rot(24,0,0).move(0,Y+1.1,-.95),color=c1);eyes(f,c1);plumes(f,c1,c2);return f
def tide():
    f,c1,c2=start('tide');A=rgb(28,78,150);D=rgb(20,44,92);T=GOLD;S=rgb(62,130,170);F=rgb(110,214,236)
    f.add('Body',torso(D,S),*cuirass(A,T,keel=.45),*lames(D,T),*skirt(A,T,n=8,length=2.5,pointy=.25),loft([body_at(i/16*2*pi,4.95,.22) for i in range(17)],[.2]*3,F,sides=6,per=1),gem((0,8,-2.35),.45,c1),collar(D),color=c1)
    f.pair('Body','Body',*pauldron(A,T,rows=3),curl((3.2,10.5,-.2),.95,.42,F,1.35,-2.2),curl((3.55,9.6,.55),.7,.32,light(A,.3),1.3,-2.2),*[slab([(0,-.3),(2.0-.35*i,.6),(1.3,-.1),(.4,-.9)],.09,F,ridge=.05).rot(0,-60+34*i,24).move(3.2,9.4-.2*i,.9) for i in range(3)])
    limbs(f,A,T,S,fin=3);fin=lambda n,L,at,rx,sp:[loft([(at[0],at[1],at[2]),(at[0]*1.15,at[1]+L*.5,at[2]+.25+.3*i/n),(at[0]*1.1,at[1]+L*(.95-.1*i),at[2]+.5+sp*i)],[(.12,.1),(.09,.07),(.02,.02)],T,sides=5) for i in range(n)]
    f.add('Head',skull_back(D),face(rgb(120,190,214),snarl=.08,cheek=.2),*dome(A,T,ridges=4))
    f.add('Head',sheet(lambda u,v:(0+.05*math.sin(v*20),Y+1.35+v*(2.3*math.sin(.35+u*2.4)),-1.0+u*2.6+v*.7),9,3,.14,F).shade(1,.7,1.2),*[loft([(0,Y+1.4,-1.0+u*2.6),(0,Y+1.35+2.42*math.sin(.35+u*2.4),-.3+u*2.6)],[.1,.05],T,sides=4,per=2) for u in(.05,.3,.55,.8)])
    f.pair('Head','Head',sheet(lambda u,v:(1.35+v*(1.7-.7*abs(u-.35)),Y+.9-1.7*u+.65*v,.0+.35*u+v*.75),6,3,.1,F).shade(0,.75,1.2),*[loft([(1.35,Y+.9-1.7*u,.35*u),(1.35+1.7-.7*abs(u-.35),Y+1.55-1.7*u,.35*u+.75)],[.09,.04],T,sides=4,per=2) for u in(0,.35,.7,1)])
    eyes(f,c1);plumes(f,c1,c2);return f
def ember():
    f,c1,c2=start('ember');A=rgb(176,34,28);S=rgb(74,28,32);T=GOLD
    f.add('Body',torso(INK,S),*cuirass(A,T),*lames(rgb(60,24,30),T),*skirt(A,T),rope((0,4.85,0),1.6,1.35,.26,rgb(232,206,150)),*banner(0,4.7,3.4,1.15,-1.62,rgb(34,18,28),T),gem((0,8.0,-2.3),.46,c1),collar(rgb(60,24,30)),color=c1)
    f.pair('Body','Body',*pauldron(A,T,rows=4,spike=.5));limbs(f,A,T,S,INK,A,fin=2,glow=c2)
    f.add('Head',skull_back(INK),face(rgb(66,16,22),snarl=.17,brow=.26,nose=.28),*dome(A,T),*neckguard(A,T),*crest(T,h=3.0,spread=2.5,w=.38),slab([(math.sin(i/12*2*pi)*.42,math.cos(i/12*2*pi)*.42) for i in range(12)],.14,c1,'glow',ridge=.12).move(0,Y+1.15,-1.62),color=c1)
    f.pair('Head','Head',horn([(.16,Y-.72,-1.22),(.62,Y-.8,-1.42),(1.05,Y-.35,-1.45)],.12,BONE),lock([(.12,Y-.38,-1.3),(.6,Y-.45,-1.55),(1.05,Y-.75,-1.45)],.14,rgb(240,230,220)));eyes(f,c1,slant=22);plumes(f,c1,c2);return f
def frost():
    f,c1,c2=start('frost');A=rgb(66,98,152);D=rgb(34,48,86);T=rgb(206,224,240);S=rgb(170,196,222);K=rgb(226,238,250)
    f.add('Body',torso(D,S),*[sheet(lambda u,v,s=s:body_at(s*(.18+1.5*u)+0*v,9.75-4.6*v,.2+.1*v),7,6,.12,A) for s in(-1,1)],sheet(lambda u,v:body_at(pi+(u-.5)*2.9,9.8-5*v,.24+.12*v),8,5,.12,A),*[loft([body_at(s*(.62*(1-v)+.16),9.75-4.6*v,.33) for v in np.linspace(0,1,8)],[(.2,.08)]*3,K,sides=4,per=1) for s in(-1,1)],*skirt(D,T,n=6,length=2.9,rows=1,flare=.55),loft([body_at(i/14*2*pi,5.0,.26) for i in range(15)],[(.16,.34)]*3,K,sides=5,per=1,up=(0,1,0)))
    f.add('Body',Clay().path([(0,9.9,-1.35),(1.35,9.95,-.5),(1.2,10.05,.9),(0,10.1,1.35),(-1.2,10.05,.9),(-1.35,9.95,-.5),(0,9.9,-1.35)],[.42,.46,.4,.46,.42],.2).mesh(220,40,c1),*[cloth(loft([(s*.5,10.1,1.3),(s*1.2,9.6,2.6),(s*.9,8.2,3.3),(s*1.9,6.8,4.2),(s*1.5,5.6,4.6)],[(.4,.1),(.55,.09),(.5,.09),(.42,.08),(.1,.04)],c1 if s>0 else dark(c1,.15),sides=5,up=(1,0,0))) for s in(-1,1)])
    f.pair('Body','Body',sheet(lambda u,v:(1.7+1.9*v,10.0-1.0*v*v,(u-.5)*2.6*(1-.1*v)),5,4,.12,A));f.pair('ArmR','ArmL',upper_arm(A,S)[0],lathe([(.95,1.0),(1.1,-.4),(1.2,-1.5)],A,10).move(2.85,8.4,0))
    f.pair('ForeR','ForeL',*sleeve(A,K),*fist(S,D),loft([(2.8,6.7,0),(2.8,4.3,0)],[.55,.45],D,sides=8))
    f.add('Head',skull_back(D),face(S,brow=.15),lathe([(0,1.75),(.35,1.55),(1.6,.75),(3.15,-.05),(3.2,-.2),(1.6,.5),(0,1.0)],rgb(196,206,220),18,sharp=20,wave=lambda a,y:1+.025*math.cos(a*9)).shade(1,.72,1.15).move(0,Y+.55,.1),lathe([(3.12,.06),(3.3,0),(3.3,-.16),(3.1,-.18)],D,18).move(0,Y+.45,.1),sheet(lambda u,v:(math.sin((u-.5)*2.7)*(1.18+.05*v),Y-.12-.95*v,-math.cos((u-.5)*2.7)*(1.25+.08*v*(1-v)*4)),8,3,.09,D))
    f.add('Head',*[lock([(s*.9,Y+.2,.8),(s*1.35,Y-1.2,1.3),(s*1.1,Y-2.6,1.9),(s*1.7,Y-3.8,2.4)],.42,K) for s in(-1,1)],*[horn([(s*2.2,Y+.62,-1.6),(s*2.3,Y-.1,-1.7)],[.12,.01],c1,sides=5) for s in(-1,-.4,.3,1)]);eyes(f,c1,slant=14,h=.1);plumes(f,c1,c2);return f
def lady(f,skin,robe,trim,sash,under): # a slender robed figure
    k=(.84,1,.88);at=(0,7,0);b=[torso(robe,skin)]
    b+=[sheet(lambda u,v,s=s:body_at(s*(.05+1.6*u),9.85-4.9*v,.16+.1*v+.03*(s>0)),7,6,.1,robe) for s in(-1,1)]+[sheet(lambda u,v:body_at(pi+(u-.5)*2.9,9.9-5*v,.2+.1*v),8,5,.1,robe)]
    b+=[loft([body_at(s*(.75*(1-v)+.08),9.85-3.2*v,.27) for v in np.linspace(0,1,7)],[(.17,.07)]*3,trim,sides=4,per=1) for s in(-1,1)]
    b+=[tube_band(lambda a,v:body_at(a,6.75-1.5*v,.34),sash),tube_band(lambda a,v:body_at(a,6.2-.3*v,.42),trim)]
    f.add('Body',*[p.scale(*k,at=at) for p in b],*skirt(robe,trim,n=6,length=3.1,rows=1,flare=.75,rx=1.4,rz=1.15),*skirt(under,trim,n=5,y=4.6,length=2.0,rows=1,flare=1.0,rx=1.5,rz=1.25))
    f.add('Body',*[slab([(0,-.2),(1.25,-.75),(1.5,0),(1.25,.75),(0,.2)],.22,sash,ridge=.12).rot(0,0,0 if s>0 else 180).move(0,5.9,1.75) for s in(-1,1)],*[cloth(loft([(s*.2,5.8,1.75),(s*.7,4.6,2.1),(s*.6,3.0,2.6)],[(.34,.07),(.4,.06),(.3,.05)],sash,sides=4)) for s in(-1,1)])
    f.pair('Body','Body',sheet(lambda u,v:(1.35+1.75*v,9.85-1.05*v*v,(u-.5)*2.1),5,4,.1,robe));f.pair('ArmR','ArmL',lathe([(.7,.95),(.88,-.2),(.98,-1.6)],robe,10).move(2.72,8.5,0),loft([(2.75,9.2,0),(2.8,6.6,0)],[.5,.42],skin,sides=8,per=3))
    f.pair('ForeR','ForeL',*sleeve(robe,trim,wide=1.5,long=3.6,low=1.7),loft([(2.8,6.7,0),(2.8,4.2,0)],[.42,.32],skin,sides=8),*fist(skin,trim,s=.82))
def hair(f,col,tip,back=5,long=6.5,side=2,w=.55,fringe=5):
    n=back
    for i in range(n): a=(i-(n-1)/2)/max(1,n-1)*2;f.add('Head',lock([(a*.55,Y+.95,.75),(a*1.05,Y-.6,1.45),(a*1.15,Y-.4*long,1.75),(a*1.5,Y-.75*long,2.1),(a*1.3,Y-long*(1-.1*abs(a)),2.7)],w*1.25,col,tip,flat=.55))
    f.pair('Head','Head',*[lock([(.55+.25*i,Y+1.05,-.75+.35*i),(1.15+.14*i,Y+.25,-.85+.4*i),(1.2+.1*i,Y-1.3,-.95+.45*i),(1.35+.1*i,Y-2.9-.4*i,-.85+.5*i)],w*.6,col,tip) for i in range(side)])
    f.add('Head',lathe([(0,1.28),(.75,1.12),(1.2,.6),(1.3,0),(1.22,-.5)],col,14,wave=lambda a,y:1+.03*math.cos(a*12)).scale(1,1,1.05).move(0,Y+.12,.2))
    for i in range(fringe): a=(i-(fringe-1)/2)/(fringe-1)*2;f.add('Head',lock([(a*.5,Y+1.32,-.45),(a*.85,Y+1.0,-1.1),(a*1.0,Y+.42-.12*abs(a),-1.32+.25*abs(a)),(a*.92,Y+.12-.3*abs(a),-1.32+.35*abs(a))],w*.5,col,tip))
def bloom():
    f,c1,c2=start('bloom');S=rgb(255,226,214);lady(f,S,rgb(250,240,246),rgb(214,60,96),rgb(206,44,84),rgb(214,60,96));P=rgb(255,150,190)
    f.add('Head',skull_back(S),face(S,brow=.05,cheek=.05,nose=.13,chin=.06,jaw=.68),slab([(-.18,0),(0,-.07),(.18,0),(0,.06)],.08,rgb(206,44,84)).move(0,Y-.62,-1.2));hair(f,rgb(66,30,58),rgb(150,50,100))
    f.add('Head',*[q for k,(x,y,z,r) in enumerate(((1.15,Y+1.15,-.6,1),(.8,Y+1.65,-.25,.7),(1.45,Y+.65,-.1,.6))) for q in [leaf(.95*r,.4*r,P if j%2 else light(P,.4),bend=.4,ridge=.05).rot(28,0,0).rot(0,0,j*72).rot(0,-38,0).move(x,y,z) for j in range(5)]+[gem((0,0,0),.17*r,c1).rot(0,-38,0).move(x+.1,y,z-.12)]],color=c1)
    f.pair('Body','Body',*[leaf(2.1-.3*i,.75,P if i%2 else light(P,.35),bend=.5).rot(0,90,0).rot(0,0,-60-26*i).move(1.75,10.0-.22*i,0) for i in range(3)]);eyes(f,c2,slant=6,h=.13,w=.26,z=-1.04);plumes(f,c1,c2,2,.5);return f
def storm():
    f,c1,c2=start('storm');S=rgb(86,82,196);D=rgb(52,48,120);T=GOLD;H=rgb(236,238,255)
    f.add('Body',torso(S,S).paint(lambda v,c:mix(c,D,.8*max(gauss(v[1],7.7,.12),gauss(v[1],6.6,.09),gauss(v[1],5.8,.09),gauss(v[0],0,.1)*(v[1]<9))*(v[2]<0))),rope((0,5.0,0),1.65,1.42,.36,rgb(236,222,176)),*skirt(rgb(226,160,40),INK,n=7,length=2.0,rows=1,pointy=.45),*[sheet(lambda u,v:(math.sin(a+(u-.5)*.4)*(1.68+.4*v),4.6-1.4*v,-math.cos(a+(u-.5)*.4)*(1.36+.4*v)),2,3,.05,INK) for a in(-.7,.75,2.2,-2.3)])
    f.add('Body',*[slab([(-.35,0),(.05,0),(-.08,-.5),(.3,-.5),(-.25,-1.5),(-.05,-.8),(-.4,-.8)],.05,rgb(250,248,236)).move(x,4.8,-1.75-.0*abs(x)) for x in(-.8,.8)],loft([(-2.0,9.9,-.5),(-.8,8.6,-1.95),(.9,7.1,-1.9),(1.9,6.2,-.8)],[(.24,.08)]*4,rgb(160,40,52),sides=4),gem((0,7.75,-2.1),.45,c1),color=c1)
    f.pair('Body','Body',*pauldron(rgb(60,56,90),T,rows=2,size=1.22,spike=.8,glow=c1));f.pair('ArmR','ArmL',upper_arm(S,S)[0].scale(1.18,1,1.18,at=(2.8,9,0)),lathe([(.86,.15),(.98,.05),(.98,-.2),(.84,-.3)],T,10).move(2.85,7.6,0));f.pair('ForeR','ForeL',*gauntlet(rgb(60,56,90),T,S,fin=0),*fist(S,rgb(60,56,90),s=1.12))
    f.add('Head',skull_back(S),face(S,snarl=.24,brow=.34,cheek=.24,nose=.3,jaw=.95,chin=.18),slab([(-.42,-.1),(.42,-.1),(.34,.12),(-.34,.12)],.1,INK).move(0,Y-.7,-1.2))
    f.pair('Head','Head',horn([(.2,Y-.78,-1.32),(.24,Y-.42,-1.48),(.26,Y-.1,-1.5)],[.11,.1,.01],BONE),*hornpair([(.62,Y+.85,-.75),(1.15,Y+1.6,-1.0),(1.35,Y+2.7,-.7),(.95,Y+3.6,-.55)],.36,rgb(250,214,120),c1)[:1],horn([(1.05,Y+.1,.0),(1.7,Y+.35,.2),(2.0,Y+.85,.35)],[.28,.2,.02],S))
    for i in range(9): a=(i-4)/4;f.add('Head',lock([(a*.8,Y+1.05-.2*abs(a),-.35+.2*abs(a)),(a*1.6,Y+1.9-.8*abs(a),.6),(a*2.1,Y+1.7-1.6*abs(a),1.7),(a*2.5,Y+1.9-2.6*abs(a),2.6)],.6,H,c1))
    f.add('Head',lathe([(0,1.2),(.8,1.05),(1.22,.5),(1.28,-.2),(1.0,-1.0)],H,12).move(0,Y+.1,.35));eyes(f,c1,slant=24,h=.15);plumes(f,c1,c2);return f
def tengu():
    f,c1,c2=start('tengu');A=rgb(48,36,80);D=rgb(28,22,48);T=GOLD;R=rgb(186,38,52);S=rgb(74,54,120)
    f.add('Body',torso(D,S),*cuirass(A,T,point=.5,low=7.4),*lames(D,T),*skirt(R,T,n=6,length=2.7,rows=1,flare=.6),rope((0,4.9,0),1.6,1.36,.24,rgb(232,206,150)),*[lathe([(0,.32),(.3,.18),(.34,0),(.3,-.18),(0,-.32)],R,8).move(x,y,-1.95) for x in(-.95,.95) for y in(8.9,7.9)],collar(A))
    f.pair('Body','Body',*[feather(3.3-.28*i,.5,A if i%2 else c2,D,bend=.3).rot(0,90,0).rot(0,-14*i+20,0).rot(0,0,-58-17*i).move(1.9+.1*i,9.95-.1*i,.35*i-.6) for i in range(6)],*[feather(4.4-.3*i,.52,D,A,bend=.5).rot(-168+6*i,0,0).rot(0,0,10+9*i).move(.4+.5*i,9.6-.1*i,1.65) for i in range(4)])
    limbs(f,A,T,S,fin=3);f.add('Head',skull_back(D),face(R,brow=.3,cheek=.2,nose=0,snarl=.05),loft([(0,Y+.08,-1.05),(0,Y+.12,-1.9),(0,Y-.02,-2.8),(0,Y-.25,-3.35)],[(.3,.3),(.24,.24),(.17,.18),(.05,.05)],R,sides=8),*[loft([(s*.18,Y+.42,-1.25),(s*.6,Y+.62,-1.3),(s*1.1,Y+1.05,-1.0)],[(.12,.16),(.13,.18),(.02,.02)],rgb(240,236,230),sides=5) for s in(-1,1)])
    f.add('Head',lathe([(.62,0),(.72,.12),(.55,.75),(0,.95)],INK,6,sharp=20).rot(-14,0,0).move(0,Y+1.15,-.65).bevel(.05),*[feather(3.0-.25*abs(i),.42,D if i%2 else A,c2,bend=.5).rot(38,0,0).rot(0,0,-i*17).move(i*.28,Y+.85,.55) for i in range(-3,4)],*[lock([(i*.45,Y+.4,.9),(i*.7,Y-.9,1.5),(i*.9,Y-2.2,1.9)],.45,D) for i in(-2,-1,0,1,2)]);eyes(f,c1,slant=20);plumes(f,c1,c2);return f
def colossus():
    f,c1,c2=start('colossus');R=rgb(136,142,158);D=rgb(84,88,106);T=GOLD
    f.add('Body',torso(D,D),rock(2.0,R,3,sq=(1.32,1.0,.98)).move(0,8.6,-.05),rock(1.35,D,5,sq=(1.15,.9,.95)).move(0,6.4,0),rock(1.4,R,8,sq=(1.25,.6,1.0)).move(0,5.0,0),*[rock(.95,R,20+i,sq=(1,1.1,.7)).move(s*1.05,8.9,-1.3) for i,s in enumerate((-1,1))],*[rock(.7,mix(R,D,.3),30+i).move(math.sin(i*1.05)*1.5,3.7-.3*(i%2),-math.cos(i*1.05)*1.3) for i in range(6)])
    f.add('Body',*[loft([(x0,y0,z0),(x1,y1,z1),(x2,y2,z2)],[(.1,.16),(.13,.16),(.02,.05)],c1,sides=4,mat='glow',per=2) for x0,y0,z0,x1,y1,z1,x2,y2,z2 in((0,8.9,-2.05),(-.35,8.1,-2.0),(.1,7.3,-1.75)) and [(0,9.3,-2.0,-.35,8.4,-2.1,.12,7.2,-1.7),(-.35,8.4,-2.1,-1.2,8.0,-2.0,-1.9,8.2,-1.6),(.0,7.8,-2.05,.9,7.5,-1.9,1.6,7.9,-1.55)]],gem((0,8.55,-2.25),.55,c1),color=c1)
    f.pair('Body','Body',rock(1.75,R,11,sq=(1.05,.95,1.12)).move(3.0,9.9,0),rock(.8,D,12).move(3.6,11.2,.1),horn([(3.2,10.9,-.4),(3.7,12.1,-.5),(3.8,13.1,-.3)],[.55,.35,.02],mix(R,WHITE,.25),sides=5,sharp=12),lathe([(1.45,.2),(1.7,.1),(1.7,-.2),(1.45,-.3)],T,6,sharp=20).rot(0,0,-24).move(3.2,8.95,0).bevel(.05))
    f.pair('ArmR','ArmL',rock(.95,D,14,sq=(.95,1.45,.95)).move(2.85,8.1,0));f.pair('ForeR','ForeL',rock(1.25,R,15,sq=(1,1.35,1.02)).move(2.85,5.5,0),lathe([(1.02,.2),(1.2,.1),(1.2,-.2),(1.02,-.3)],T,6,sharp=20).move(2.85,4.4,0).bevel(.05),*fist(D,R,s=1.25))
    f.pair('ForeR','ForeL',loft([(3.75,6.1,-.8),(3.9,5.4,-.6),(3.6,4.9,-.9)],[(.08,.12),(.1,.14),(.02,.04)],c1,sides=4,mat='glow',per=2),color=c1)
    f.add('Head',rock(1.3,D,17,sq=(1,1.05,1)).move(0,Y-.05,.1),slab([(-1.25,.0),(-1.05,.55),(0,.8),(1.05,.55),(1.25,0),(.4,.12),(0,-.15),(-.4,.12)],.9,R).bevel(.09).move(0,Y+.35,-.85),slab([(-.95,.2),(.95,.2),(.7,-.65),(.3,-.9),(-.3,-.9),(-.7,-.65)],.7,R).bevel(.09).move(0,Y-.6,-.9),slab([(-.3,0),(.3,0),(.42,1.1),(0,1.9),(-.42,1.1)],.5,T).bevel(.08).move(0,Y+.95,-.6))
    f.pair('Head','Head',slab([(0,-.7),(.5,-.2),(.7,.9),(.35,1.6),(0,.8)],.8,R).bevel(.08).move(1.0,Y+.1,.1));eyes(f,c1,slant=10,z=-1.28,h=.14,w=.34,x=.48);return f
def solar():
    f,c1,c2=start('solar');A=rgb(244,190,74);W_=rgb(250,240,220);T=rgb(196,96,36);S=rgb(196,140,96)
    f.add('Body',torso(W_,S),*cuirass(A,T,point=.8,keel=.5),*lames(W_,T),*skirt(A,T,n=8,length=2.6,rows=2,pointy=.4),loft([body_at(i/14*2*pi,4.95,.22) for i in range(15)],[.2]*3,T,sides=6,per=1),*banner(0,4.6,3.5,1.1,-1.6,rgb(206,84,34),A),*[p.move(0,8.1,-2.3) for p in halo((0,0,0),.55,c1,rays=8,ray=.5,w=.12)],gem((0,8.1,-2.35),.34,c1),collar(A),color=c1)
    f.pair('Body','Body',*pauldron(A,T,rows=3,size=1.2),*[slab([(-.3,0),(.3,0),(0,1.7-.25*abs(i))],.12,c1,'glow',ridge=.1,hole=(0,.5)).rot(i*30,0,-32).move(3.5,10.4-.12*abs(i),i*.6) for i in(-1,0,1)],color=c1)
    f.add('Body',drape((-1.8,9.8,1.5),(1.8,9.8,1.5),(2.7,3.4,3.4),(-2.7,3.4,3.4),8,7,0,W_,fold=.22,folds=3).shade(1,.7,1.08))
    limbs(f,A,T,S,fin=2,glow=c1);f.add('Head',skull_back(T),face(A,brow=.12,cheek=.1,nose=.24,snarl=.04),*dome(A,T,ridges=10),*halo((0,Y+.7,1.5),2.0,c1,rays=16,ray=1.35,w=.24,alt=.55),*[p.scale(1,1,1) for p in halo((0,Y+.7,1.62),1.55,A,rays=0,mat='solid',inner=.22)],slab([(-.3,0),(.3,0),(.16,1.0),(0,1.6),(-.16,1.0)],.16,c1,'glow',ridge=.12,hole=(0,.6)).rot(-8,0,0).move(0,Y+.95,-1.5),color=c1)
    f.pair('Head','Head',sheet(lambda u,v:(1.25+.5*v,Y+.6-1.9*u,-.55+.5*v+.2*u),4,2,.1,A),slab([(0,0),(1.5,1.1),(.5,-.5)],.12,A,ridge=.08).rot(0,-24,0).move(1.35,Y+.75,-.3));eyes(f,c1,slant=8);plumes(f,c1,c2);return f
def lunar():
    f,c1,c2=start('lunar');S=rgb(244,234,252);N=rgb(70,50,140);lady(f,S,rgb(98,76,180),rgb(214,210,246),rgb(222,218,250),N)
    f.add('Head',skull_back(S),face(S,brow=.05,cheek=.05,nose=.13,chin=.06,jaw=.68),slab([(-.16,0),(0,-.06),(.16,0),(0,.05)],.08,rgb(120,70,180)).move(0,Y-.62,-1.2));hair(f,rgb(214,214,246),rgb(140,120,220),back=6,long=8.0,w=.6)
    def moon(r,w,at,col,mat='glow',rz=0,d=.18): a=np.linspace(-2.25,2.25,17);o=[(math.sin(t)*r,-math.cos(t)*r) for t in a]+[(math.sin(t)*(r-w*math.cos(t/2.25*pi/2)),-math.cos(t)*(r-w*math.cos(t/2.25*pi/2))) for t in a[::-1][1:-1]];n=len(o);V=[(x,y,z) for z in(-d/2,d/2) for x,y in o];F=[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]+[tuple(range(n-1,-1,-1)),tuple(range(n,2*n))];return Piece(V,F,col,mat,30).fix().rot(0,0,rz).move(*at)
    f.add('Head',moon(1.15,.5,(0,Y+2.45,-.55),c1),lathe([(1.18,.0),(1.32,.12),(1.3,.4),(1.16,.3)],GOLD,16).move(0,Y+.75,.05),slab([(-.28,0),(0,-.5),(.28,0),(0,.75)],.14,c1,'glow',ridge=.1).move(0,Y+1.0,-1.38),color=c1)
    f.pair('Head','Head',*[horn([(1.1+.1*i,Y+1.0,-.4+.3*i),(1.75+.25*i,Y+1.5-.1*i,-.3+.4*i),(2.1+.4*i,Y+2.2-.45*i,-.1+.4*i)],[.12,.09,.01],GOLD) for i in range(3)],loft([(1.35,Y+.5,-.2),(1.5,Y-.6,-.3),(1.45,Y-1.8,-.3)],[.05,.05,.05],GOLD,sides=4),gem((1.45,Y-2.0,-.32),.2,c1),color=c1)
    f.pair('Body','Body',moon(1.25,.55,(3.0,10.2,0),rgb(222,218,250),'solid',-150,.3).rot(0,90,0,at=(3,10,0)),cloth(loft([(1.7,9.8,1.2),(3.4,8.6,2.8),(3.0,6.2,3.4),(4.4,4.4,4.2),(3.9,2.8,4.8)],[(.3,.05),(.5,.05),(.5,.05),(.42,.05),(.06,.03)],c2,sides=5,up=(1,0,0))));eyes(f,c2,slant=8,h=.13,w=.26,z=-1.04);plumes(f,c1,c2,2,.5);return f
def celestial():
    f,c1,c2=start('celestial');A=rgb(66,142,206);L=rgb(196,232,250);T=GOLD;D=rgb(28,60,110);S=rgb(110,170,214)
    f.add('Body',torso(D,S),*cuirass(L,T,keel=.45),*lames(A,T),*scales(lambda u,v:((math.sin((u-.5)*2.4)*1.75,4.7-1.7*v,-math.cos((u-.5)*2.4)*1.45-.35*v),math.degrees((u-.5)*-2.4)),4,7,.42,.85,A,T,-12),*scales(lambda u,v:((math.sin(pi+(u-.5)*2.6)*1.75,4.7-1.7*v,-math.cos(pi+(u-.5)*2.6)*1.45+.35*v),180+math.degrees((u-.5)*-2.6)),4,7,.42,.85,A,T,-12),loft([body_at(i/14*2*pi,4.95,.24) for i in range(15)],[.22]*3,T,sides=6,per=1),gem((0,8.0,-2.35),.5,c1),collar(L),color=c1)
    f.pair('Body','Body',*pauldron(A,T,rows=4,size=1.2),Clay().ball((3.4,10.7,-.4),(.75,.55,1.0)).ball((3.45,10.55,-1.35),(.42,.32,.62)).cut((3.45,10.3,-1.5),(.6,.1,.6)).mesh(220,40,L),*[horn([(3.1+.6*i,11.1,.1),(3.1+.75*i,11.8,.7),(3.2+.7*i,12.3,1.4)],.16,T) for i in(0,1)],*[slab([(-.06,-.05),(.16,.02),(.1,.12)],.1,c1,'glow').move(3.12,10.95,-1.0) for _ in(0,)],color=c1)
    limbs(f,A,T,S,fin=3,glow=c1)
    f.add('Head',skull_back(D),face(rgb(214,236,248),brow=.14,snarl=.03),Clay().ball((0,Y+1.0,.1),(1.32,.95,1.45)).ball((0,Y+1.0,-1.35),(.72,.42,.85),k=.5).ball((.42,Y+1.32,-1.95),(.24,.2,.26),k=.2).ball((-.42,Y+1.32,-1.95),(.24,.2,.26),k=.2).ball((.75,Y+1.45,-.75),(.32,.24,.55),(0,-14,12),k=.2).ball((-.75,Y+1.45,-.75),(.32,.24,.55),(0,14,-12),k=.2).cut((0,Y+.62,-1.5),(.62,.12,.9)).mesh(700,56,lambda v:L if v[1]>Y+.95 else A))
    f.pair('Head','Head',*[horn([(.3+.18*i,Y+.75,-2.0+.4*i),(.32+.18*i,Y+.35,-2.05+.4*i)],[.1,.01],BONE,sides=5) for i in range(3)],loft([(.6,Y+1.75,.1),(1.1,Y+2.7,.7),(1.2,Y+3.6,1.6),(1.8,Y+4.3,2.3)],[.32,.26,.18,.02],T,sides=7),loft([(1.12,Y+2.75,.75),(1.75,Y+3.2,.6),(2.0,Y+3.9,.8)],[.2,.14,.02],T,sides=6),loft([(.62,Y+1.05,-1.95),(1.6,Y+1.3,-2.3),(2.3,Y+.6,-1.9),(3.1,Y+.9,-1.3)],[.1,.08,.06,.01],c1,sides=5,mat='glow'),*[lock([(.9,Y+1.2-.4*i,.6),(1.8,Y+1.0-.6*i,1.4),(2.2,Y+.9-1.0*i,2.5)],.4,A,c1) for i in range(3)],*[slab([(-.24,-.02),(.1,.13),(.3,.16),(.05,-.1)],.1,c1,'glow').rot(0,-34,10).move(.82,Y+1.22,-1.22) for _ in(0,)],color=c1)
    eyes(f,c1);plumes(f,c1,c2);return f
def asura():
    f,c1,c2=start('asura');A=rgb(112,18,34);S=rgb(196,58,62);T=GOLD;D=rgb(50,14,28)
    f.add('Body',torso(S,S).paint(lambda v,c:mix(c,D,.8*max(gauss(v[1],7.7,.12),gauss(v[1],6.6,.09),gauss(v[1],5.8,.09),gauss(v[0],0,.1)*(v[1]<9))*(v[2]<0))),*skirt(A,T,n=8,length=2.5,rows=2,pointy=.35),rope((0,4.95,0),1.62,1.38,.3,rgb(232,206,150)),*banner(0,4.7,3.5,1.1,-1.62,D,T),loft([(-1.9,9.8,-.6),(-.6,8.3,-2.0),(.0,7.2,-1.9),(.6,8.3,-2.0),(1.9,9.8,-.6)],[(.2,.1)]*3,T,sides=5),gem((0,7.2,-2.1),.48,c1),*beads(11,1.7,1.6,(0,9.8,0),.34,[D,T,D],drop=.45),color=c1)
    f.pair('Body','Body',*pauldron(A,T,rows=3,size=1.15,spike=.9))
    f.pair('ArmR','ArmL',upper_arm(S,S)[0]);f.pair('ForeR','ForeL',*gauntlet(A,T,S,fin=2,glow=c2),*fist(S,A))
    for i,y in((2,8.2),(3,7.2)):
        for s,q in((1,'R'),(-1,'L')):
            n=q+str(i);x=3.0;f.joint('Arm'+n,(s*x,y,.9),'Body');f.joint('Fore'+n,(s*x,y-2.6,.9),'Arm'+n);f.joint('Hand'+n,(s*x,y-5.6,.9),'Fore'+n)
        for part,ps in(('Arm',[upper_arm(S,S,3.0,y,.9)[0]]),('Fore',[*gauntlet(A,T,S,3.0,y,.9)[:3],Clay().ball((3.0,y-5.55,.9),(.6,.62,.55)).mesh(90,20,S)]),('Hand',W.sixblade((3.0,y-5.6,.9),c1,c2))): f.pair(part+'R'+str(i),part+'L'+str(i),*ps)
    m=face(S,snarl=.2,brow=.3,cheek=.2,nose=.26);f.add('Head',skull_back(D),m,*[m.copy().scale(.86,.92,.86,at=(0,Y,0)).rot(0,s*96,0).move(0,.05,.12) for s in(-1,1)],lathe([(1.05,.0),(1.24,.1),(1.24,.34),(1.05,.42)],T,14).move(0,Y+.62,.05),*[slab([(-.22,0),(.22,0),(0,1.25)],.14,T,ridge=.1,hole=(0,.35)).move(0,Y+.95,-1.2).rot(0,a,0) for a in(-96,-48,0,48,96)])
    for i in range(7): a=(i-3)/3;f.add('Head',flame([(a*.55,Y+.9,.1),(a*1.0,Y+2.0-.2*abs(a),.35),(a*.75,Y+3.1-.5*abs(a),.2),(a*1.35,Y+4.3-1.1*abs(a),.7)],.62,c2 if i%2 else c1),color=c2 if i%2 else c1)
    eyes(f,c1,slant=24)
    for s in(-1,1): f.add('Head',*[slab([(-.3,-.02),(-.1,.12),(.3,.2),(.1,-.09)],.1,c1,'glow').scale(q,1,1).move(q*.4,Y+.14,-1.02).scale(.86,.92,.86,at=(0,Y,0)).rot(0,s*96,0).move(0,.05,.12) for q in(-1,1)],color=c1)
    plumes(f,c1,c2);return f
def kirin():
    f,c1,c2=start('kirin');A=rgb(38,36,96);L=rgb(92,88,190);T=rgb(150,236,226);D=rgb(20,18,52);S=rgb(60,58,140)
    f.add('Body',torso(D,S),*cuirass(A,T,keel=.6,point=1.0),*lames(D,T),*scales(lambda u,v:((math.sin((u-.5)*5.9)*1.7,4.7-1.8*v,-math.cos((u-.5)*5.9)*1.4*(1+.18*v)),math.degrees((u-.5)*-5.9)),3,14,.42,.95,L,T,-14),loft([body_at(i/14*2*pi,4.95,.22) for i in range(15)],[.2]*3,T,sides=6,per=1),gem((0,8.0,-2.4),.5,c1),collar(A),color=c1)
    f.add('Body',drape((-1.9,9.8,1.5),(1.9,9.8,1.5),(3.3,3.0,3.8),(-3.3,3.0,3.8),9,8,0,D,fold=.25,folds=3).paint(lambda v,c:mix(c,L,max(0,(5.5-v[1])/3))),*[slab([(math.sin(k/8*2*pi)*(.26 if k%2 else .09),math.cos(k/8*2*pi)*(.26 if k%2 else .09)) for k in range(8)],.05,c1,'glow').move(x,y,1.95+(9.8-y)*.36) for x,y in((-.9,8.3),(.7,7.4),(-1.6,6.0),(1.5,5.4),(.1,4.6))],color=c1)
    f.pair('Body','Body',*pauldron(A,T,rows=3,size=1.2),*[horn([(3.0+.35*i,10.3-.35*i,.5),(3.7+.5*i,11.4-.4*i,1.2),(3.9+.7*i,12.7-.7*i,1.4)],.32-.05*i,L,c1) for i in range(3)]);limbs(f,A,T,S,fin=3,glow=c1)
    H=Clay().ball((0,Y+.35,.25),(1.15,1.15,1.35)).ball((0,Y-.15,-1.35),(.62,.62,1.05),(12,0,0),k=.55).ball((0,Y-.5,-2.15),(.5,.42,.5),k=.35).ball((.6,Y+.55,-.75),(.3,.26,.6),(8,-18,14),k=.22).ball((-.6,Y+.55,-.75),(.3,.26,.6),(8,18,-14),k=.22).cut((0,Y-.75,-1.95),(.62,.08,.8)).cut((.3,Y-.32,-2.6),.11,k=.08).cut((-.3,Y-.32,-2.6),.11,k=.08)
    f.add('Head',H.mesh(900,60,lambda v:A if v[1]>Y-.05+.12*v[2]*0 else L),sheet(lambda u,v:((u-.5)*1.0*(1-.55*v),Y+1.42-.95*v+.05-.12*(abs(u-.5)*2)**2,-.35-2.0*v),4,5,.1,T),loft([(0,Y+1.1,-.95),(0,Y+2.4,-1.7),(0,Y+3.9,-2.0),(0,Y+5.4,-1.9)],[(.36,.36),(.27,.27),(.15,.15),(.01,.01)],c1,sides=6,mat='glow',twist=260,e=1.3),color=c1)
    f.pair('Head','Head',leaf(1.3,.3,A,bend=.3).rot(-10,0,-38).move(.85,Y+1.05,.2),slab([(-.34,-.04),(-.05,.13),(.34,.2),(.1,-.1)],.12,c1,'glow').rot(0,-52,8).move(.82,Y+.42,-1.05),color=c1)
    for i in range(7): f.add('Head',flame([(0,Y+1.35-.42*i,.9+.12*i),(.25*(-1)**i,Y+1.9-.5*i,2.0+.1*i),(.1*(-1)**i,Y+1.5-.6*i,3.0),(.4*(-1)**i,Y+1.9-.75*i,3.9-.15*i)],.62,c1 if i%2 else c2,up=(1,0,0)),color=c1 if i%2 else c2)
    plumes(f,c1,c2);return f
def build(id): return globals()[id]()
ALL=[i for i in DEF if i in globals()]
