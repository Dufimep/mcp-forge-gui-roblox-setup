# the sound of the 30-second trailer: the game's own score and the game's own sound makers, no voice
import json,re,numpy as np,soundfile as sf
from scipy import signal
S='/tmp/claude-0/s/451803826324/scratchpad/';TB=S+'tb/'
src=open(S+'tr/sfx.py').read();exec(src.split('# A: the thread')[0])
L=json.load(open(TB+'cut.json'));H=json.load(open(TB+'hits.json'));LEN=sum(k for _,_,k in L)/24
VO=dict(light=lambda d:A.shine(d*.8),bolt=lambda d:A.thunder(d),fire=lambda d:A.fire(d,1.3),wind=lambda d:wh(d,4200,300,.2),dark=lambda d:A.void(d,120,40),water=lambda d:A.splash(max(.7,d)),ice=lambda d:A.ice(d),stone=lambda d:A.stone(d),cut=lambda d:A.slash(.45,5200,.6))
V=dict(g1=('light','stone'),g2=('bolt','stone'),g4=('fire','light'),g6=('fire','fire'),g8=('dark','stone'),b1=('wind','cut'),b2=('fire','light'),b3=('bolt','ice'),s1=('light','stone'),p3=('water','dark'),p2=('water','water'),p5=('fire','stone'),p4=('dark','cut'),d1=('ice','cut'))
GR=dict(b1=(1.3,48,26,1.,.55),b3=(.9,120,30,.8,.42),p2=(.9,55,14,.5,.4),p3=(.95,66,30,1.,.42),p5=(.9,42,22,1.,.5),p4=(1.2,38,18,.9,.5),g1=(.7,80,30,.9,.2))
t0=0;T={}
for j,(n,a,k) in enumerate(L):
    T[n]=t0
    if j: cut(t0,.26,.55,(-1)**j)
    if n in V:
        for f,p in H[n]:
            if not a<=f<a+k: continue
            t=t0+(f-a)/24;q=.45+.55*p;pan=(-1)**(j+f)*.25;g=1.1 if n in('g4','g8','p4','d1') else 1.
            put(t-.32,wh(.42,3800,300,.72),.30*q*g,-pan,.2);hit(t,.66*q*g,34 if g<1.05 else 28,1.6 if k<44 else 2.4);put(t,A.punch(.9),.55*q*g,pan,.2);put(t,VO[V[n][0]](1.1),.42*q*g,pan,.4);put(t+.05,VO[V[n][1]](.9),.32*q*g,-pan,.4)
    if n in GR: d,f,ro,no,g=GR[n];put(t0+.05,A.growl(d,f,ro,no),g,.2*(-1)**j,.6)
    if n=='b2': put(t0+.1,A.flute(1100,.8),.22,.3,.8)
    t0+=k/24
put(0,A.whoomp(1.),.4,wet=.6);put(0,A.shine(2.),.16,wet=.9);put(.2,A.chirps(3.2,7),.05,wet=.5);put(T['g1']-.75,A.rise(.72,300,8000),.36,wet=.3)
e=T['end'];put(e-.8,A.rise(.78,200,9000),.40,wet=.2);hit(e,1.05,26,4);put(e,A.gong(55,6),.5,wet=1.);put(e,A.shine(3),.26,wet=1.);put(e,A.slash(.8,6000,.7),.36,wet=.5);put(e+1.2,A.shine(1.2),.10,wet=.9)
i=src.index('n=int(2.6*SR)');j=src.index('tt=np.arange(N)/SR');exec(src[i:j]);n=int(LEN*SR);x=np.tanh(x*.95)[:n]
M,_=sf.read(S+'tr/snd/music.wav',dtype='float32',always_2d=True);m=np.zeros((n,2))
def lay(at,a,b,fi,fo):
    s=M[int(a*SR):int(b*SR)].copy();q=int(fi*SR);s[:q]*=np.linspace(0,1,q)[:,None]**.5 if q else 1;q=int(fo*SR);s[-q:]*=np.linspace(1,0,q)[:,None]**.5;i=int(at*SR);s=s[:n-i];m[i:i+len(s)]+=s
g1=T['g1'];lay(0,82-g1,82.02,.12,.02);lay(g1,82,82+(e-g1)+.03,.002,.03);lay(e,128,128+LEN-e,.002,.02)
tt=np.arange(n)/SR;y=m*1.0+x*10**(-4/20)*np.interp(tt,[0,g1-.1,g1,e,LEN],[.7,.7,1,1,1.1])[:,None];y*=np.clip((LEN-tt)/1.5,0,1)[:,None]
def limit(x,c=.86,la=.004):
    k=int(la*SR);p=np.abs(x).max(1);from scipy.ndimage import maximum_filter1d,uniform_filter1d
    g=np.minimum(1,c/np.maximum(maximum_filter1d(p,2*k+1),1e-6));b=signal.lfilter([1-np.exp(-1/(.12*SR))],[1,-np.exp(-1/(.12*SR))],g-1)+1;g=uniform_filter1d(np.minimum(g,b),k);return np.clip(x*g[:,None],-c,c)
y=limit(y*1.0);sf.write(TB+'snd30.wav',y,SR,subtype='PCM_16')
R=lambda z:' '.join('%d'%(20*np.log10(np.sqrt((z[int(a*SR):int((a+1)*SR)]**2).mean())+1e-9)) for a in range(int(LEN)));print('len',LEN,T);print('all  ',R(y));print('music',R(m));print('fx   ',R(x*10**(-4/20)))
