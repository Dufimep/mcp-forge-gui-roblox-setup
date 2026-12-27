# mix.py [sfx] -> snd/music.wav, snd/music_vo.wav (and snd/final.wav with effects)
import numpy as np,soundfile as sf,sys,os
from scipy import signal
D='/tmp/claude-0/s/451803826324/scratchpad/tr/snd/';SR=48000;N=138*SR;r=np.random.default_rng(4)
def rd(f):
    x,_=sf.read(D+f,dtype='float32',always_2d=True);x=x[:N];x=np.repeat(x,2,1) if x.shape[1]==1 else x[:,:2];return np.vstack([x,np.zeros((N-len(x),2),np.float32)])
def filt(x,lo=None,hi=None,o=2):
    if lo: x=signal.sosfilt(signal.butter(o,lo/(SR/2),'high',output='sos'),x,axis=0)
    if hi: x=signal.sosfilt(signal.butter(o,hi/(SR/2),output='sos'),x,axis=0)
    return x
def shelf(x,f,db): lo=filt(x,None,f,1);return lo+(x-lo)*10**(db/20)
def low(x,f,db): lo=filt(x,None,f,1);return lo*10**(db/20)+(x-lo)
def hall(d=3.4):
    n=int(d*SR);t=np.arange(n)/SR;o=[]
    for c in(0,1):
        w=r.standard_normal(n);y=sum(filt(w[:,None],a,b)[:,0]*np.exp(-6.9*t/rt)*g for a,b,rt,g in((60,300,3.0,.8),(300,1500,2.7,1.),(1500,4500,2.0,.8),(4500,11000,1.1,.45)));y*=np.minimum(1,t/.03);e=np.zeros(n)
        for k in range(14): e[int((.011+.075*(k/14)**1.3+r.uniform(0,.004))*SR)]+=(.9-.05*k)*r.choice((-1,1))*22
        o.append(np.concatenate([np.zeros(int(.022*SR)),y+e]))
    h=np.stack(o,1);return h/np.sqrt((h**2).sum(0))
def auto(P): t,g=zip(*P);return np.interp(np.arange(N)/SR,t,[10**(x/20) for x in g]).astype(np.float32)[:,None]
B={k:rd('bus_%s.wav'%k) for k in('strings','brass','keys','perc','synth')};c1=rd('stem_choir.wav');c2=rd('choir_ms.wav');k1=rd('stem_keys.wav')
rm=lambda x:np.sqrt((x**2).mean())+1e-9;c2=c2*rm(c1)/rm(c2);dl=lambda x,ms:np.vstack([np.zeros((int(ms*48),2),np.float32),x])[:N]
B['choir']=c1*[1.1,.7]+dl(c2,17)*[.7,1.1]+dl(c1[:,::-1],31)*.5
# the recorded instruments, balanced
G=dict(strings=1.0,brass=1.05,keys=1.5,perc=.95,synth=.62,choir=2.3);E=dict(strings=lambda x:shelf(filt(x,32),3200,3.),brass=lambda x:shelf(filt(x,35),2500,3.5),keys=lambda x:shelf(filt(x,60),3000,2),perc=lambda x:shelf(low(filt(x,28),110,1.5),3500,4),synth=lambda x:filt(x,26),choir=lambda x:shelf(filt(x,110),2600,4.5));W=dict(strings=.55,brass=.62,keys=.95,perc=.38,synth=.22,choir=1.15)
A=dict(choir=auto([(0,4),(16,3),(24,3),(32,1),(40,3),(56,3),(60,0),(82,-2),(98,-1),(107.9,0),(108,-2),(122,0),(128,-2.5),(138,-1)]),strings=auto([(0,3),(15,2),(24,1),(32,0),(40,4),(56,2),(60,0),(82,-1),(108,1),(138,1)]),brass=auto([(0,0),(60,0),(82,-.5),(108,1.5),(138,1)]),perc=auto([(0,0),(81,0),(82,-.5),(108,.5),(138,1)]),keys=auto([(0,2),(40,3),(60,0),(128,0),(130,3),(138,3)]),synth=auto([(0,0),(138,0)]))
h=hall();dry=np.zeros((N,2));wet=np.zeros((N,2));LV={}
for k in B:
    x=E[k](B[k])*G[k]*A[k];LV[k]=x;dry+=x;wet+=x*W[k]
x=k1*.0 # the old keyboard track is not used
rv=np.stack([signal.fftconvolve(wet[:,c],h[:,c])[:N] for c in(0,1)],1)*.62;mus=dry+filt(rv,120);mus=mus*auto([(0,-7),(8,-6),(15.5,-3),(16,-2),(24,-1),(29.3,0),(39.9,0),(40.6,-9),(46,-11),(54,-9),(56,-6),(59,0),(60,0),(81,-1.5),(82,-1),(105,0),(108,1),(121.9,1),(122.2,-2.5),(127,0),(128,1.5),(131,0),(138,-1)])
# silence before the two great blows
t=np.arange(N)/SR
def hole(a,b,db=-34): return 1-(1-10**(db/20))*np.clip((t-a)/.10,0,1)*np.clip((b-t)/.006,0,1)
mus*=(hole(59.06,59.985)*hole(127.36,127.985))[:,None]
def comp(x,th,ra,at=.012,re=.22,mk=0):
    e=np.abs(x).max(1);n=48;e=e[:len(e)//n*n].reshape(-1,n).max(1);g=np.zeros(len(e));s=0;ka,kr=np.exp(-n/SR/at),np.exp(-n/SR/re)
    for i,v in enumerate(e): s=v+(s-v)*(ka if v>s else kr);g[i]=s
    d=20*np.log10(g+1e-9);q=-np.maximum(0,d-th)*(1-1/ra)+mk;q=np.interp(np.arange(len(x)),np.arange(len(q))*n,q);return x*10**(q/20)[:,None]
def limit(x,c=.89):
    e=np.abs(x).max(1);n=240;m=np.maximum.reduceat(e,np.arange(0,len(e),n));m=np.maximum(np.maximum(m,np.r_[m[1:],0]),np.r_[0,m[:-1]]);g=np.minimum(1,c/(m+1e-9));s=1.;o=np.zeros_like(g)
    for i in range(len(g)-1,-1,-1): g[i]=min(g[i],(g[i+1] if i+1<len(g) else 1)+.12)
    for i,v in enumerate(g): s=min(v,s+(1-s)*.018);o[i]=s
    return np.clip(x*np.interp(np.arange(len(x)),np.arange(len(o))*n+n/2,o)[:,None],-c*1.03,c*1.03)
mus=comp(mus,-13,2.2,mk=0);mus=np.tanh(mus*.92)/.92
pre=mus*1.18;fade=np.clip((138-t)/1.6,0,1)[:,None]
sf.write(D+'music.wav',limit(pre*fade),SR,subtype='PCM_16')
# the voice
vo=sf.read(D+'../vo/all.wav',dtype='float32')[0];vo=vo if vo.ndim==1 else vo[:,0]
VO=[(2,0,5.16),(9,7.26,13.8),(17,15.04,18.58),(25,19.74,24.48),(33,25.73,29.48),(40,30.45,34.33),(48,35.24,39.61),(57,40.54,42.39),(63,43.45,49.77),(75,50.66,51.77),(109,52.70,55.04),(119.6,55.73,57.58),(130,58.51,60.37)]
v=np.zeros(N)
for at,a,b in VO: s=vo[int(max(0,a-.05)*SR):int((b+.22)*SR)].copy();s[:480]*=np.linspace(0,1,480);s[-4800:]*=np.linspace(1,0,4800);i=int((at-.05)*SR);v[i:i+len(s)]+=s
v=v[:,None];v=filt(v,85);v=low(v,190,2.5);v=shelf(v,3000,2.5);v=v/ (np.abs(v).max()+1e-9);v=comp(np.repeat(v,2,1),-22,3.2,.004,.12,8);v*=.62/np.percentile(np.abs(v[np.abs(v)>.01]),97)
vr=np.stack([signal.fftconvolve(v[:,c],h[:int(2.2*SR),c])[:N] for c in(0,1)],1);vr=filt(vr,250,6500);V=v*.95+vr*.16
e=signal.sosfiltfilt(signal.butter(1,3/(SR/2),output='sos'),(np.abs(v).max(1)>.03).astype(float));e=np.clip(e*1.25,0,1)
mid=filt(mus,350,5000,1);duck=mus-mid*(e*.42)[:,None];duck*=(1-e*.30)[:,None]
sx=(rd('sfx.wav')*auto([(0,-3),(24,-5),(31,-5),(39.9,-4),(40,-5),(46,-3),(59.9,-3),(60,-4),(81.9,-5),(82,-6.5),(108,-6),(121.9,-5),(127.9,-4),(128,-3.5),(138,-3)]) if len(sys.argv)>1 else 0*mus);V=V*1.22
bed=duck*1.02+sx;G=np.ones(N);W=lambda x:np.sqrt((filt(x,200,6000,1)**2).mean())+1e-9
for at,a,b in VO: # the bed steps back until every line stands clearly in front
    i,j=int(at*SR),int((at+b-a)*SR);act=np.abs(V[i:j]).max(1)>.04;q=20*np.log10(W(V[i:j][act])/W(bed[i:j][act]));need=min(0,-(8.5-q));k=10**(need/20);G=np.minimum(G,1-(1-k)*np.clip((t-at+.28)/.25,0,1)*np.clip((at+b-a+.45-t)/.4,0,1));print('line %5.1f  voice over bed %.1f dB -> bed %.1f dB'%(at,q,need))
bed=bed*G[:,None];out=bed+V;FI=out*.86
if len(sys.argv)>1: sf.write(D+'final.wav',limit(out*.86*fade,.82),SR,subtype='PCM_16')
else: sf.write(D+'music_vo.wav',limit(out*1.0*fade,.82),SR,subtype='PCM_16')
Q=[(0,8),(8,16),(16,24),(24,32),(32,40),(40,46),(46,56),(56,59),(59.2,59.9),(60,64),(64,82),(82,108),(108,122),(122,127),(128,132),(132,138)];db=lambda x:20*np.log10(rm(x))
for k in LV: print(k.ljust(8),' '.join('%4.0f'%db(LV[k][int(a*SR):int(b*SR)]) for a,b in Q))
print('music   ',' '.join('%4.0f'%db(pre[int(a*SR):int(b*SR)]) for a,b in Q));print('voice   ',' '.join('%4.0f'%db(V[int(a*SR):int(b*SR)]) for a,b in Q))
print('final   ',' '.join('%4.0f'%db(FI[int(a*SR):int(b*SR)]) for a,b in Q))
# which notes sound? compare the twelve pitch classes with the written chords
F=np.fft.rfftfreq(65536,1/SR);S0=mus.mean(1);ok=0;tot=0
for a,ch in((17,'Bb D F'),(21,'C E G'),(61,'D F A'),(63,'Bb D F'),(65,'F A C'),(85,'D F A'),(87,'Bb D F'),(109,'E G B'),(111,'C E G'),(113,'G B D'),(129,'D F# A')):
    y=np.abs(np.fft.rfft(S0[int(a*SR)-32768+20000:][:65536]*np.hanning(65536)));p=np.zeros(12);u=(F>120)&(F<2200);np.add.at(p,np.round(69+12*np.log2(F[u]/440)).astype(int)%12,y[u]**2);nm='C C# D D# E F F# G G# A Bb B'.split();top=[nm[i] for i in np.argsort(-p)[:3]];ok+=len(set(top)&set(ch.split()));tot+=3;print(a,ch,'->',top,end=' | ')
print('\nmatch',ok,'/',tot)
