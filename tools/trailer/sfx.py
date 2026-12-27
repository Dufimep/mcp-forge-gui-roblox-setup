# the effects track of the trailer -> snd/sfx.wav (uses the sound makers of the game's own sound file)
import sys,importlib.util,json,numpy as np,soundfile as sf
from scipy import signal
D='/tmp/claude-0/s/451803826324/scratchpad/tr/';sp=importlib.util.spec_from_file_location('ga','/home/user/guardian-rising/tools/audio.py');A=importlib.util.module_from_spec(sp);sp.loader.exec_module(A)
G0=A.growl;A.growl=lambda d,f,rough=26,noisy=.6:G0(d,[(0,f*.8),(.25,f*1.3),(1,f*.7)],rough,noisy);F0=A.flute;A.flute=lambda f,d:F0(A.curve(d,[(0,f*.8),(.2,f*1.2),(1,f)]),d) if 0 else F0(f,d)
SR=48000;N=int(141*SR);bus=np.zeros((N,2),np.float32);send=np.zeros((N,2),np.float32);r=np.random.default_rng(3)
def put(t,x,g=.5,pan=0.,wet=.25,a=None,b=None):
    x=np.asarray(x,float);x=signal.resample_poly(x,160,147);pk=np.abs(x).max()+1e-9;x=x/pk*g;i=int(t*SR)
    if i<0: x=x[-i:];i=0
    n=min(len(x),N-i)
    if n<=0: return
    x=x[:n];p=np.linspace(pan if a is None else a,pan if b is None else b,n);L=np.cos((p+1)*np.pi/4)*1.41;R=np.sin((p+1)*np.pi/4)*1.41;y=np.stack([x*L,x*R],1);d=240;y[d:,1]=y[d:,1]*.8+(x*R)[:-d]*.2 if n>d else y[:,1];bus[i:i+n]+=y;send[i:i+n]+=y*wet
wh=lambda d,top=2600,bot=300,pk=.5:A.whoosh(d,bot,top,bot*.6,1.4,pk)
def cut(t,g=.34,d=.7,s=1): put(t-d*.55,wh(d,3200,260,.55),g,wet=.2,a=-.7*s,b=.7*s)
def hit(t,g=.8,lo=36,d=2.2): put(t-.004,A.boom(d,lo),g,wet=.35)
bell=lambda k,d=2.4:A.bell(A.note(k),d)
# A: the thread
put(.2,A.sweep(6,[(0,500),(.6,1400),(1,5200)],1.2)*np.linspace(.2,1,A.N(6))**1.5,.10,wet=.8,a=-.6,b=.4)
for i,(t,k) in enumerate(((1.2,20),(2.4,23),(3.5,25),(4.3,22),(5.1,27))): put(t,bell(k),.07,(-1)**i*.5,1.)
for i in range(16): put(3.6+i*.15,A.pluck(A.note(12+i%9),.5),.05,-.6+i*.08,.6) # it unravels
put(5.35,A.rise(.65,400,7000),.22,wet=.4);put(6,A.whoomp(.9),.45,wet=.5)
for i in range(46): put(6.1+i*.092,A.pluck(A.note(8+(i*5)%16),.4,.7),.035+.03*(i/46),r.uniform(-.8,.8),.6) # weaving
put(8.6,A.shine(1.6),.16,wet=.8);put(10.2,A.rise(.85,300,8000),.24,wet=.4);put(10.95,A.gong(98,4),.4,wet=.8);cut(11,.3)
# B: the astrolabe
for i in range(26): put(11.05+i*.19,A.ticks([0],1500+300*(i%3)),.05+.02*(i%4==0),.5*np.sin(i),.35)
put(11,A.ring(73.4,5,((1,1),(2.02,.4),(3.1,.2)),.8),.14,wet=.7);put(15.4,A.rise(.62,300,7000),.2,wet=.4)
# C: the golden age
put(16,A.whoomp(1.),.5,wet=.6);put(16,A.gong(147,5),.3,wet=.8);put(16,A.shine(2.4),.2,wet=.9)
for i in range(6): put(16.15+i*.16,wh(.5,1500,200),.10,-.8+i*.3,.4)
for i,t in enumerate((17.4,17.9,17.9,18.4,18.4)): put(t+.1,A.drum(120,60,.6),.22,(0,-.4,.4,-.7,.7)[i],.5);put(t+.05,bell((15,13,17,11,18)[i],2.),.09,(0,-.4,.4,-.7,.7)[i],.9)
# D: the sun goes out
put(24.2,A.back(A.gong(73,2.2)) if hasattr(A,'back') else A.gong(73,2.2),.2,wet=.6);put(24.4,wh(1.6,900,120,.5),.24,wet=.5)
put(26.3,A.void(3.1,60,34),.5,wet=.4);put(28.2,A.suck(1.1,4000),.34,wet=.3);hit(29.35,.95,30,3);put(29.35,A.gong(55,6),.5,wet=.9);put(29.4,A.fire(2.7,.8),.30,wet=.2);put(29.4,wh(1.2,1800,100,.2),.35,wet=.5)
# E: war
hit(32,.7);put(32.4,A.thunder(2.2),.8,wet=.5);put(32.5,A.crackle(2.,260,800,7000,.6,2),.30,wet=.4);put(32.6,A.stone(1.8,1,34),.35,wet=.4);put(32,A.fire(2.6,.6),.2,wet=.2)
for t,p in((34.9,-.6),(35.25,.4),(35.7,0)): hit(t,.7,34,1.8);put(t+.02,A.growl(1.3,58 if p else 44),.5,p,.6);put(t,A.fire(.7),.22,p,.3)
put(36.7,A.growl(1.0,40),.3,0,.7)
for i in range(44): put(37.4+i*.034,A.drum(140,70,.18),.10+.05*(i/44),r.uniform(-.9,.9),.35) # marching
put(37.5,A.growl(1.4,90,30,.9),.34,-.5,.6);put(37.7,A.growl(1.3,64,24,.8),.36,.5,.6);put(38.2,A.rise(.76,300,6000),.3,wet=.3)
hit(38.98,1.,32,3);put(38.98,A.gong(82,3),.3,wet=.7)
for i in range(5): put(39.0+i*.16,A.slash(.4,5200-300*i,.5),.42,(-1)**i*.5,.4);put(39.03+i*.16,A.steel(1500+260*i,.5),.16,(-1)**i*.5,.6)
# F: one by one
for i in range(7): t=40.5+i*.5;p=(0,-.55,.4,-.85,.85,-.3,.6)[i];put(t,A.drum(95,42,.8),.42,p,.6);put(t,A.back(bell(16-i*2,.5)) if hasattr(A,'back') else bell(16-i*2,.5),.10,p,.8);put(t+.02,A.crackle(1.0,120,2500,9000,1.2),.09,p,.5);put(t,bell(14-i*2,2.4),.12,p,1.)
hit(44.02,.45,30,2.6);put(44,A.filt(A.noise(2.6),60,500)*.6*A.env(2.6,.8,1.),.2,wet=.5);put(44.3,A.sweep(1.1,[(0,5200),(1,1600)],1.)*A.env(1.1,.05,1.5),.10,wet=.9);put(45.2,bell(21,3),.16,.1,1.)
# G: the mist
wind=A.filt(A.noise(13.2),120,900);u=np.linspace(0,1,len(wind));wind=wind*(.55+.45*np.sin(u*19)*np.sin(u*7+1));put(46,wind*np.minimum(1,u*6)*np.minimum(1,(1-u)*8+.02),.20,wet=.3,a=-.5,b=.5)
for t in(46.9,48.6,50.4,51.6): put(t,A.steel(620+r.uniform(-60,90),1.6),.06,r.uniform(-.7,.7),1.)
put(49.9,wh(.9,1100,200),.14,wet=.5);put(52.4,A.rumble(3.8,120,.6)*np.linspace(.2,1,A.N(3.8)),.5,wet=.4);put(53,A.growl(2.6,38,18,.7),.34,0,.9);put(54.1,wh(1.6,1500,140,.6),.26,wet=.6)
put(56.5,A.void(2.2,70,46),.34,wet=.5);put(56.6,A.whoomp(.8),.5,wet=.6);put(56.6,A.shine(1.2),.12,wet=.8);put(58.0,A.rise(1.0,200,8000),.42,wet=.3);put(58.05,A.fire(1.,.5),.22,wet=.3);put(59.04,A.whoomp(.8),.55,wet=.7);put(59.05,A.shine(.8),.22,wet=1.);put(59.05,A.sweep(.8,[(0,7000),(1,1800)],1.)*A.env(.8,.01,2),.12,wet=.8);put(59.5,A.drum(80,40,.4),.40,0,.3)
# I: the realms
hit(60,1.,30,3.4);put(60,A.gong(65,5),.35,wet=.9);put(60.1,A.chirps(3.2,7),.06,wet=.5);put(60.2,A.shine(2),.10,wet=.8)
for i,t in enumerate((63.5,66,68.5,70.5,73,75.5,77.5,79.5)): cut(t,.34,.7,(-1)**i);put(t,A.drum(110,45,.8),.5,0,.4)
leafs=A.filt(A.noise(2.5),1800,7000);put(63.5,leafs*(.5+.5*np.sin(np.linspace(0,22,len(leafs)))**2)*A.env(2.5,.2,.6),.07,wet=.3);put(64.1,A.growl(1.6,46,20,.6),.30,.1,.8)
rain=A.filt(A.noise(2.5),900,9000);put(66,rain*A.env(2.5,.05,.4),.13,wet=.2);put(66.35,A.thunder(1.9),.75,.4,.5);put(67.55,A.thunder(1.2),.55,-.5,.5);put(66.9,A.flute(740,.9),.14,-.2,1.)
put(68.5,A.fire(2.,.5),.34,wet=.2);put(69,A.growl(1.2,70,34,1.),.24,-.3,.7)
snow=A.filt(A.noise(2.5),300,1500);put(70.5,snow*(.6+.4*np.sin(np.linspace(0,9,len(snow))))*A.env(2.5,.3,.4),.18,wet=.4);put(71,A.growl(1.7,42,12,.5),.36,.2,.9)
put(73,A.water(2.5,.5,1200,40),.18,wet=.5);put(73.4,A.growl(2.,52,8,.3),.32,0,1.);put(75.5,A.chirps(1.8,26),.10,wet=.5);put(75.7,A.growl(1.5,60,26,.8),.32,-.1,.8)
put(77.6,A.shine(1.8),.16,wet=.9);[put(t,A.sweep(.7,[(0,6500),(1,2500)],1.)*A.env(.7,.02,1.6),.08,p,.8) for t,p in((77.6,-.5),(78.1,.3),(78.5,-.4),(78.8,.4))];put(78,A.flute(880,1.2),.12,.1,1.)
put(79.5,A.void(2.5,58,30),.44,wet=.5);put(80.1,A.growl(1.9,34,16,.7),.5,0,.9);put(81.3,A.rise(.7,300,7000),.3,wet=.2)
# J, K: the blows of the fight, at the moment they flash in the picture
H=json.load(open(D+'hits.json'));VO=dict(light=lambda d:A.shine(d*.8),bolt=lambda d:A.thunder(d),fire=lambda d:A.fire(d,1.3),wind=lambda d:wh(d,4200,300,.2),dark=lambda d:A.void(d,120,40),water=lambda d:A.splash(max(.7,d)),ice=lambda d:A.ice(d),stone=lambda d:A.stone(d),cut=lambda d:A.slash(.45,5200,.6))
SEQ=[('g1',82,0,36,('light','stone'),1),('g2',83.5,0,36,('bolt','stone'),1),('g3',85,0,36,('cut','water'),1),('g4',86.5,12,72,('fire','light'),1.1),('g5',89,4,40,('wind','cut'),1),('g6',90.5,2,38,('fire','fire'),1),('g7',92,32,56,('dark','fire'),1),('g8',93,32,80,('dark','stone'),1.15),('b1',95,0,36,('fire','cut'),1),('b2',96.5,0,36,('fire','light'),1),('b3',98,4,28,('cut','ice'),1),('s1',99,0,36,('light','stone'),1),('p2',100.5,12,36,('water','water'),1),('p4',101.5,12,36,('dark','stone'),1),('p3',102.5,12,36,('dark','water'),1),('k3',103.5,8,40,('light','wind'),.7),('k4',104.83,0,16,('light','light'),.9),('d1',105.5,0,60,('ice','cut'),1.15),('k1',108,0,60,('dark','fire'),1.1),('k2',113.5,10,154,('dark','fire'),1.2)]
json.dump([[a,b,c,d] for a,b,c,d,_,_ in SEQ],open(D+'seq.json','w'))
for j,(n,t0,a,b,vs,g) in enumerate(SEQ):
    cut(t0,.26,.55,(-1)**j)
    for f,p in H[n]:
        if not a<=f<b: continue
        t=t0+(f-a)/24;q=.45+.55*p;pan=(-1)**(j+f)*.25
        put(t-.32,wh(.42,3800,300,.72),.30*q*g,-pan,.2);hit(t,.66*q*g,34 if g<1.1 else 28,1.6 if b-a<50 else 2.4);put(t,A.punch(.9),.55*q*g,pan,.2)
        put(t,VO[vs[0]](1.1),.42*q*g,pan,.4);put(t+.05,VO[vs[1]](.9),.32*q*g,-pan,.4)
put(82.25,A.growl(.7,80,30,.9),.2,.4,.4);put(95.1,A.growl(1.3,48,26,1.),.55,-.2,.6);put(96.6,A.flute(1100,.8),.22,.3,.8);put(98.05,A.growl(.9,120,30,.8),.42,.2,.6);put(100.55,A.growl(.9,55,14,.5),.4,-.2,.6);put(102.5,A.growl(.95,66,30,1.),.42,.2,.6)
put(103.5,A.rise(1.3,300,9000),.34,wet=.3);put(104.83,A.shine(1.),.3,wet=.8);put(104.85,A.gong(196,2),.2,wet=.8)
for i in range(6): put(106.65+i*.11,A.slash(.3,4600+300*(i%3),.4),.24,(-1)**i*.6,.3)
# the last halo
for i in range(5): t=110.5+i*.6;hit(t,.5+.08*i,40-3*i,1.2);put(t,A.shine(.6),.14+.03*i,(-1)**i*.3,.6);put(t+.1,A.void(.5,80+20*i,50),.18,0,.3)
put(119.5,A.gong(49,3),.5,wet=.8);put(119.6,A.void(2.4,52,30),.4,wet=.6);put(119.5,A.fire(2.4,.4),.22,wet=.3);cut(119.5,.3)
# L: the faces
for i in range(8): t=122+i*.5;put(t-.12,wh(.34,4800,400,.6),.32,0,.2,a=.9*(-1)**i,b=0);put(t,A.punch(.7),.42,0,.25);put(t+.01,A.steel(1250+90*i,.7),.10,(-1)**i*.4,.6)
for i in range(9): put(126+i*.035,A.punch(.4),.22,-.8+i*.2,.2)
put(126.3,A.rise(1.05,200,9000),.42,wet=.2)
# M: the name
hit(128,1.1,26,4);put(128,A.gong(55,7),.55,wet=1.);put(128.02,A.fire(3.,.7),.26,wet=.3);put(128,A.shine(3),.26,wet=1.);put(128.0,A.slash(.8,6000,.7),.4,wet=.5);put(129.2,A.shine(1.2),.10,wet=.9);put(131.4,wh(.8,2600,300),.14,wet=.5);put(131.5,bell(20,3),.12,0,1.);put(133.2,A.shine(1.4),.08,wet=.9)
fire=A.fire(8,.2);put(128.5,fire,.09,wet=.2)
# room
n=int(2.6*SR);t=np.arange(n)/SR;h=np.stack([signal.sosfilt(signal.butter(1,[150/(SR/2),6000/(SR/2)],'band',output='sos'),r.standard_normal(n))*np.exp(-t*2.9)*np.minimum(1,t/.012) for _ in(0,1)],1);h/=np.sqrt((h**2).sum(0));wet=np.stack([signal.fftconvolve(send[:,c],h[:,c])[:N] for c in(0,1)],1);x=bus+wet*.9
tt=np.arange(N)/SR
for a,b in((127.38,127.985),): x*=(1-.985*np.clip((tt-a)/.08,0,1)*np.clip((b-tt)/.01,0,1))[:,None]
x=np.tanh(x*.95);sf.write(D+'snd/sfx.wav',x[:138*SR].astype(np.float32),SR,subtype='FLOAT');print('peak %.2f'%np.abs(x).max(),' '.join('%.0f'%(20*np.log10(np.sqrt((x[int(a*SR):int((a+4)*SR)]**2).mean())+1e-9)) for a in range(0,136,4)))
