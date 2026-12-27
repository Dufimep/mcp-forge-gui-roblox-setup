"""Every ore, vein, flask and jewel with a picture of its own (the sheets icon3 and icon4), made like icons3d.py.
items3d.py <part>/<parts> <out dir> [names] | items3d.py sheet"""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import icons3d as I
from icons3d import *
GY=rgb(128,126,142);DK=rgb(62,60,82);BO=rgb(238,228,204)
def bed(c,s=3,r=1.15,y=-.55): return [rock(r,c,s,70,(1.25,.62,1),.22).move(0,y,0)]
def nug(c,L,seed=5,j=.18): return [rock(r,mix(c,WH,.10*(i%3)),seed+i,30,(1,1,.85),j).move(x,y,z) for i,(x,y,z,r) in enumerate(L)]
SPOT=((-.62,.18,-.92,.3),(.35,.42,-.88,.36),(.05,-.35,-1.12,.32),(.82,-.12,-.72,.27),(-.35,.78,-.45,.27),(-.78,-.42,-.78,.2))
def lump(c,v,s=3,r=1.2): return [rock(r,c,s,80,(1.12,.88,1),.22)]+nug(v,SPOT,s+4) # nuggets of metal in stone
def seam(c,v,s=3): return [rock(1.22,c,s,80,(1.08,.9,1),.18)]+[loft([(x,y,-1.0+.16*abs(x)+.1*abs(y)) for x,y in L],[.05,.12,.13,.10,.04],v,sides=10,mat='glow',sharp=70) for L in(((-.95,.35),(-.5,.1),(-.1,.32),(.35,.0),(.95,.22)),((-.1,.32),(.05,.62),(-.1,.95)),((.35,.0),(.25,-.4),(.5,-.8)),((-.5,.1),(-.62,-.35),(-.4,-.7)))]
def bars(c,m=None): m=m or light(c,.25);return [bx(1.5,.62,.9,dark(c,.15),.12,.78).move(-.68,-.55,0),bx(1.5,.62,.9,c,.12,.78).move(.74,-.55,.1),bx(1.5,.62,.9,m,.12,.78).move(.04,.1,0)] # raw metal, cast
def pile(c,d=None): d=d or dark(c,.25);return nug(c,((-.62,-.42,-.1,.78),(.66,-.45,-.05,.72),(.05,.42,.05,.7)),3,.16)+nug(light(c,.35),((.1,-.7,-.75,.36),),9)
def spikes(c,c2,k=0,base=None): return mv(crystal(c,c2,k),0,.1,0)+bed(base or dark(c,.5))
def cubes(c): return [bx(1.15,1.15,1.15,q,.07).rot(8,r,0).move(x,y,z) for x,y,z,r,q in((-.5,-.35,0,24,c),(.62,-.55,-.1,-18,light(c,.2)),(.2,.52,.1,40,light(c,.35)))]+[bx(.55,.55,.55,light(c,.45),.05).rot(10,12,8).move(-.25,-.72,-.85)]
def shale(c): return [rock(1.2-.13*i,mix(c,WH,.12*i),3+i,60,(1.2,.3,.95),.18).rot(0,i*37,5*(-1)**i).move((-1)**i*.12,-.72+.46*i,0) for i in range(4)]
def geode(c,v,v2=None): return [rock(1.35,c,4,90,(1,1,.6),.12),coin(1.02,.2,light(c,.55),b=.05).move(0,0,-.72),coin(.86,.24,dark(v,.3),b=.05).move(0,0,-.74)]+[lathe([(0,.62),(.2,.38),(.17,0),(0,0)],mix(v,v2 or WH,.2+.12*(i%4)),6,sharp=8).rot(-68+(i%3)*7,0,a).move(math.sin(math.radians(-a))*r,math.cos(math.radians(a))*r,-.72) for i,(a,r) in enumerate([(k*45,.55) for k in range(8)]+[(20,.15),(200,.18)])]
def egg(c,v): return [rock(1.12,c,6,70,(.95,1.15,.95),.1)]+[ringf(1.16,.1,v,mat='glow').scale(.96,1.12,1).rot(0,a,s) for a,s in((58,20),(-58,-20))]
def gem_(c,s=8): return mv(gemf(1.35,c,s),0,.15,0)
def sprig(c=GR,at=(0,.75,-.2),k=.62): return mv([leaf(1.3*k,.42*k,c,bend=.35).rot(0,0,a) for a in(-52,4,56)],*at)
def small(fn,s,x,y,z=-.95): return [p.scale(s).move(x,y,z) for p in flat(fn)]
def fla(c,c2,x,y,z,h=1,w=.36): return [flame([(x,y,z),(x+.12,y+.3*h,z),(x-.08,y+.75*h,z),(x+.08,y+1.2*h,z)],w,c,c2,flat=.7,sides=12,sharp=70)]
def cloud(c,x=0,y=0,z=0,s=1): return [p.scale(s).move(x,y,z) for p in(sph(.55,c).move(0,.1,0),sph(.42,c).move(-.55,-.08,0),sph(.45,c).move(.55,-.05,0),sph(.34,c).move(.95,-.2,0),sph(.32,c).move(-.95,-.2,0))]
def skull(c=BO): return [Clay().ball((0,.2,0),(.95,.85,.85)).ball((0,-.55,-.2),(.55,.45,.5)).mesh(1100,42,c,sharp=70),*[sph(.25,IN,1,1.05,.6).move(s*.36,.08,-.78) for s in(-1,1)],cut([(-.1,-.3),(.1,-.3),(0,-.08)],.1,IN,.02).move(0,0,-.78),*[bx(.03,.3,.05,IN,.01).move(x,-.72,-.68) for x in(-.18,0,.18)]]
RAIN=(RE,OR,YE,GR,CY,BL,VI)
ORE=[
 lambda:lump(rgb(118,112,104),rgb(226,138,88),3)+sprig(rgb(110,196,90),(-.5,.7,-.3)),lambda:lump(rgb(96,122,104),rgb(190,206,210),6),lambda:seam(rgb(90,104,100),rgb(86,240,160),4),
 lambda:lump(rgb(112,98,100),rgb(196,186,184),5),lambda:seam(rgb(66,48,54),rgb(255,130,50),7),lambda:bed(rgb(66,46,52))+fla(RE,OR,-.45,-.1,-.2,1.0,.42)+fla(OR,YE,.45,-.1,-.25,1.1,.42)+gem_(rgb(255,84,60),6)[:0]+small(gemf(1,rgb(255,96,64),8),.62,0,.1,-.7),
 lambda:lump(rgb(104,112,140),rgb(130,190,255),8),lambda:cubes(rgb(150,170,206))+small([bolt(YE)],.42,-.3,-.25,-1.05),lambda:spikes(rgb(96,150,255),rgb(220,240,255),1,DK)+small([bolt(YE)],.5,.15,-.35,-.95),
 lambda:shale(rgb(240,160,196))+small(flower(PK),.42,-.45,.55,-.7),lambda:[rock(1.2,rgb(96,88,140),4,80,(1.1,.9,1),.18)]+small([cres(1.0,rgb(255,240,190))],.72,.1,.05,-1.0),lambda:pile(rgb(214,206,236))+small(foxhead(),.4,.35,.35,-.8)[:0]+small([star(4,.6,.35,WH,.12,.1,.02)],.62,.45,.62,-.7),
 lambda:[rock(1.05,rgb(186,196,226),4,70,(1.1,.8,1),.2)]+cloud(WH,-.1,-.72,-.5,.95)+cloud(WH,.35,.62,-.45,.6),lambda:bars(rgb(226,190,110)),lambda:spikes(rgb(110,226,196),WH,0,rgb(200,210,230)),
 lambda:lump(rgb(130,160,196),rgb(222,240,255),9),lambda:geode(rgb(120,146,190),rgb(150,220,255)),lambda:spikes(rgb(140,214,255),WH,1,rgb(210,232,250)),
 lambda:lump(rgb(72,104,128),rgb(150,226,220),4)+small([curl((0,0,0),.8,.25,CY,turns=1.1,a0=200)],.0001,0,0)[:0],lambda:bars(rgb(70,150,176))+[loft([(.55,.35,-.2),(.6,.9,-.2),(.45,1.35,-.2)],[.12,.1,.05],rgb(255,120,110),sides=10),loft([(.6,.75,-.2),(.9,1.05,-.2),(.95,1.3,-.2)],[.09,.08,.04],rgb(255,120,110),sides=10),loft([(.58,.6,-.2),(.25,.85,-.2),(.2,1.15,-.2)],[.09,.08,.04],rgb(255,120,110),sides=10)],lambda:bed(rgb(70,96,124))+[sph(r,rgb(236,238,255)).move(x,y,z) for x,y,z,r in((-.55,.15,-.2,.52),(.5,.05,-.3,.46),(0,.72,0,.42),(.05,-.3,-.95,.34))],
 lambda:shale(rgb(232,190,120)),lambda:bars(rgb(240,176,72))+small([star(8,1.0,.6,YE,.2,.08)],.42,.05,.12,-.6),lambda:pile(rgb(255,200,70))+small([sph(.55,rgb(30,130,160),1,1.25,.6),sph(.3,GO).move(0,.75,0)],.62,.05,.1,-.85),
 lambda:lump(rgb(110,96,120),rgb(170,220,120),5),lambda:bed(rgb(80,74,108))+[q for x,y,s,c in((-.5,.0,.8,rgb(80,230,220)),(.5,-.05,.62,rgb(200,120,240)),(.0,.35,.95,rgb(120,240,190))) for q in small([lathe([(0,.55),(.45,.4),(.68,.05),(.6,-.05),(.18,-.08),(.15,-.7),(0,-.7)],c,20,sharp=50)],s,x,y+.2,-.2)],lambda:seam(rgb(74,60,96),rgb(150,255,170),8),
 lambda:lump(rgb(80,74,80),rgb(210,120,70),7),lambda:bars(rgb(70,76,104)),lambda:cubes(rgb(96,70,72))+fla(OR,YE,.2,.75,-.2,.9,.4),
 lambda:lump(rgb(112,72,90),rgb(240,110,140),6),lambda:bars(rgb(150,60,84)),lambda:gem_(rgb(226,40,84),10)+small([star(4,.6,.35,WH,.1,.1,.02)],.6,.55,.6,-.7),
 lambda:spikes(rgb(200,226,255),rgb(255,214,244),0,rgb(160,150,200)),lambda:[rock(.95,rgb(240,240,255),4,40,(1.1,1.1,1),.1).move(0,.1,0)]+[p for i,c in enumerate(RAIN[:6]) for p in tilt([cut([(-.2,1.0),(.2,1.0),(0,1.75)],.3,c,.05)],i*60)],lambda:bed(rgb(150,140,190))+[lathe([(0,h),(.27,h*.72),(.25,0),(0,0)],c,6,sharp=8).rot(0,0,-a).move(x,-.45,z) for x,h,a,z,c in((-.85,1.2,-30,-.1,RE),(-.5,1.7,-16,.05,OR),(-.15,2.1,-4,.1,YE),(.25,2.0,6,.1,GR),(.6,1.6,18,.0,CY),(.95,1.1,32,-.1,VI))],
 lambda:lump(rgb(106,122,114),rgb(170,240,200),4),lambda:shale(rgb(222,214,196))+small([star(4,.6,.35,rgb(120,255,190),.1,.1,.02,'glow')],.5,.3,.2,-1.0),lambda:skull()+small(crown_(),.5,0,.95,0),
 lambda:[rock(1.1,rgb(84,86,120),5,80,(1.05,.95,1),.2).move(-.25,-.25,0),*fla(OR,YE,.35,.35,-.1,1.1,.5),*nug(rgb(255,190,110),((-.5,-.1,-.95,.24),(.1,-.5,-.95,.2),(-.75,-.6,-.6,.17)),3)],lambda:[star(5,.95,.5,YE,.4,.25,.06).move(.45,.5,-.1),*[loft([(.15-.2*i,.2-.2*i+.3*i,0),(-.6,-.45-.25*i,0),(-1.35+.35*i,-.95-.25*i,0)],[.24,.16,.02],c,sides=12) for i,c in enumerate((CY,BL,VI))]],lambda:[rock(1.15,rgb(46,44,100),4,80,(1.1,.95,1),.15)]+[star(4,r*2,.35,c,.12,.1,.02,'glow').move(x,y,z) for x,y,z,r,c in((-.4,.25,-1.05,.26,WH),(.5,-.1,-1.0,.2,YE),(0,-.5,-1.05,.15,CY),(.3,.65,-.75,.15,PK))],
 lambda:[sph(.95,rgb(40,34,62)),*nug(rgb(120,110,150),((-.95,.55,-.3,.3),(.95,.35,-.4,.26),(.75,-.75,-.3,.3),(-.8,-.6,-.4,.24),(0,1.15,-.1,.22)),4)],lambda:bars(rgb(112,70,180),rgb(180,120,255)),lambda:egg(rgb(52,30,86),rgb(214,120,255)),
]
VEIN=[lambda:pile(rgb(176,236,230))+small([lathe([(0,.9),(.35,.2),(.45,-.2),(0,-.6)],CY,18,sharp=70)],.55,.45,.85,-.3),lambda:spikes(rgb(255,150,90),YE,2,rgb(120,70,60)),lambda:[bow_(1.0,-140,140,.24,rgb(200,140,255)),*mv(gemf(.55,rgb(240,200,255),8),0,-.05,-.1),*[star(4,.4,.35,WH,.1,.08,.02).move(x,y,-.3) for x,y in((-1.0,1.0),(1.05,.85))]],lambda:geode(rgb(120,90,150),rgb(255,160,226)),
 lambda:[horn([(-1.2,-.6,0),(-.2,-.75,0),(.8,-.1,0),(1.1,1.2,0)],.62,rgb(255,214,130),rgb(255,250,230),sides=14),*[tor(.62-.08*i,.1,GO).rot(0,0,82-22*i).move(-1.0+.5*i,-.62+.05*i,0) for i in range(3)]],lambda:pile(rgb(255,214,70))+[star(8,.75,.6,YE,.3,.12).move(.1,.35,-.85)],lambda:[*wisp(rgb(110,120,255),rgb(200,214,255),1.0),*[q for x in(-.32,.32) for q in[sph(.18,WH,1,1.3,.5,'glow').move(x,-.35,-.78)]]],lambda:[heart(rgb(255,64,84),1.0).move(0,-.35,0),*fla(OR,YE,-.35,.55,.1,1.0,.42),*fla(OR,YE,.35,.55,.1,1.0,.42),*fla(YE,WH,0,.45,-.1,1.2,.4)],
 lambda:mv(crystal(rgb(110,255,160),WH,0),0,.25,0)+[loft([(x*.3,-.5,-.2),(x*.9,-.85,-.35),(x*1.5,-1.15,-.1)],[.2,.15,.03],WO,sides=12) for x in(-1,-.25,.35,1)]+sprig(GR,(-.75,-.35,-.6),.55),lambda:[q for q in gemf(1.0,rgb(214,226,255),6)]+[star(4,1.75,.22,WH,.16,.1,.03).move(0,.1,.3),ringf(1.3,.08,GO).rot(0,58,20)]]
def flask_(c,shape,mark): return bottle(c,shape)+small(mark,.4,0,-.35,-1.12 if shape!=2 else -.86)
FLASK=dict(chi=lambda:flask_(rgb(70,200,250),0,swirl(WH,2,1.0)),coins=lambda:flask_(rgb(255,196,60),1,[coin(1.0,.3,GO),star(4,.6,.4,WH,.2,.1,.02).move(0,0,-.2)]),might=lambda:flask_(rgb(240,70,62),2,tilt(sword(WH,GO,.36,2.6),-38)),ward=lambda:flask_(rgb(86,190,110),3,shield(BL)),fortune=lambda:flask_(rgb(255,150,60),0,foxhead()),harvest=lambda:flask_(rgb(176,136,250),1,[cres(1.2,YE)]),spirit=lambda:flask_(rgb(150,90,240),2,wisp(CY,WH)),bond=lambda:flask_(rgb(255,120,180),3,[heart(WH,1.1)]))
# jewels: six places, eight sets; metal, stone and sign of each set
SET=dict(
 hermit=(rgb(150,190,110),rgb(110,220,120),lambda:tilt([leaf(2.4,.8,rgb(80,210,100),bend=.2).move(0,-1.2,0)],-30)),ember=(rgb(232,130,70),rgb(255,90,50),lambda:[flame([(0,-1.1,0),(.3,-.1,0),(-.2,.7,0),(.2,1.5,0)],1.0,RE,YE,flat=.6,sides=12,sharp=70)]),
 runner=(rgb(150,176,226),rgb(80,150,255),lambda:[bolt(YE,.95)]),keeper=(rgb(206,196,240),rgb(180,150,255),lambda:[cres(1.25,rgb(255,240,190))]),iron=(rgb(176,186,206),rgb(120,140,176),lambda:shield(rgb(110,130,170),WH)),
 tide=(rgb(120,214,222),rgb(40,170,220),lambda:[lathe([(0,1.5),(.2,.9),(.7,.05),(.85,-.5),(.6,-1.0),(0,-1.2)],CY,24,sharp=70)]),caravan=(rgb(255,204,80),rgb(255,170,40),lambda:[coin(1.15,.3,GO),star(5,.75,.45,WH,.2,.1,.02).move(0,0,-.2)]),pilgrim=(rgb(120,86,190),rgb(190,90,255),lambda:[sph(.8,rgb(36,20,70)),*mv(swirl(rgb(220,150,255),3,1.3),0,0,-.4)]))
def j_necklace(m,g,s): return [q for k in(-1,1) for q in[sph(.13 if i%2 else .1,m if i%2 else g).move(k*math.sin(t)*1.15,.3+math.cos(t)*1.05,0) for i,t in enumerate(np.linspace(0,2.45,11))]]+[coin(.74,.26,m).move(0,-.85,0),coin(.58,.32,dark(g,.35)).move(0,-.85,0)]+small(s,.36,0,-.85,-.32)
def j_jade(m,g,s): return [ringf(.95,.3,g).move(0,-.3,0),tor(.95,.32,m).rot(90,0,0).scale(.18,1,1).move(-.95,-.3,0)][:1]+[loft([(0,.72,0),(0,1.35,0)],[.07,.07],m,sides=12,per=1),sph(.2,m).move(0,.86,0),*[loft([(x,-1.5,0),(x*1.8,-2.05,0)],[.1,.05],m,sides=10,per=1) for x in(-.14,.14)],sph(.18,m).move(0,-1.4,0)]+small(s,.42,0,-.3,-.05)
def j_ring(m,g,s): return [ringf(.95,.2,m).rot(0,20,0).move(0,-.45,0),lathe([(.42,.22),(.52,.1),(.34,-.24),(.2,-.24)],m,16).move(0,.5,0),coin(.56,.3,m).move(0,.92,-.05),coin(.45,.36,g).move(0,.92,-.05)]+small(s,.3,0,.92,-.32)
def j_bracelet(m,g,s): return [tor(1.2,.24,m,sq=1.6).rot(-24,0,0),*[sph(.17,g).move(math.sin(a)*1.3,-.52*math.cos(a),-math.cos(a)*1.25) for a in(-1.05,-.7,.7,1.05)],coin(.55,.26,m).move(0,-.5,-1.3),coin(.43,.32,g).move(0,-.5,-1.3)]+small(s,.29,0,-.5,-1.52)
def j_earring(m,g,s): return [q for k in(-1,1) for q in mv([ringf(.24,.07,m).move(0,1.25,0),sph(.18,m).move(0,.88,0),lathe([(0,.6),(.18,.32),(.5,-.35),(.44,-.78),(0,-1.0)],g,24,sharp=70),tor(.25,.08,m).move(0,.42,0)]+small(s,.24,0,-.35,-.5),k*.68,-.12*k,0)]
def j_belt(m,g,s): return [tor(1.35,.3,mix(dark(g,.45),LE,.45),sq=1.4).scale(1,1,.78).rot(-22,0,0),bx(1.15,1.05,.2,m,.14).move(0,-.5,-1.22),bx(.86,.76,.26,dark(g,.3),.1).move(0,-.5,-1.24),*[sph(.11,m).move(k*1.0,-.33,-.98) for k in(-1,1)]]+small(s,.32,0,-.5,-1.46)
PLACE=dict(necklace=j_necklace,jade=j_jade,ring=j_ring,bracelet=j_bracelet,earring=j_earring,belt=j_belt)
IT={}
for i,f in enumerate(ORE): IT['o%d'%(i+1)]=f
for i,f in enumerate(VEIN): IT['v%d'%(i+1)]=f
for k,f in FLASK.items(): IT['brew_'+k]=f
G3=list(IT)
G4=[f'{p}_{s}' for s in SET for p in PLACE]
for s,(m,g,fn) in SET.items():
    for p,f in PLACE.items(): IT[f'{p}_{s}']=(lambda f=f,m=m,g=g,fn=fn:f(m,g,flat(fn())))
I.ICON.update(IT)
if __name__=='__main__':
    if sys.argv[1]=='sheet':
        from PIL import Image
        for k,L in((3,G3),(4,G4)):
            s=Image.new('RGBA',(1024,1024))
            for i,n in enumerate(L): s.paste(Image.open(f'{S_}/icon3/{n}.png'),(i%8*128,i//8*128))
            s.save(f'{S_}/icon3/sheet{k}.png')
        print('sheets',len(G3),len(G4))
    else:
        i,n=map(int,sys.argv[1].split('/'));L=sys.argv[3].split(',') if len(sys.argv)>3 else G3+G4;I.render(L[i::n],sys.argv[2])
