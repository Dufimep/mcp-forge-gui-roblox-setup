"""The sounds of the screens: real wood, bamboo swishes and a soft drum (snd/, CC0) with a warm body and brush bristles under them.
No bells, nothing that rings: every sound is checked for it. Writes assets/ui_sounds/<name>.wav"""
import numpy as np,subprocess,wave,sys
from scipy.signal import butter,sosfilt
R=44100;H='/home/user/guardian-rising/';rng=np.random.default_rng(7)
def load(n): r=subprocess.run(['ffmpeg','-v','error','-i',H+f'tools/ui48/snd/{n}.flac','-ac','1','-ar',str(R),'-f','f32le','-'],capture_output=True).stdout;x=np.frombuffer(r,np.float32).astype(float);e=np.abs(x);k=np.argmax(e>e.max()*.06);return x[k:]/e.max()
def pitch(x,k): return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x) # faster and higher
def band(x,a,b): return sosfilt(butter(2,[a,b],'band',fs=R,output='sos'),x)
def low(x,b): return sosfilt(butter(2,b,'low',fs=R,output='sos'),x)
T=lambda d:np.arange(int(d*R))/R
def body(f0,f1,d,fall): t=T(d);f=f1+(f0-f1)*np.exp(-t/fall);return np.sin(2*np.pi*np.cumsum(f)/R)*np.exp(-t/(d*.24))*np.minimum(1,t/.0015)
def bristles(d,a,m,b,rough=90): # a brush drawn over paper: its hairs catch and let go
    t=T(d);n=rng.standard_normal(len(t));u=t/d;out=np.zeros(len(t));f=np.where(u<.35,a+(m-a)*u/.35,m+(b-m)*(u-.35)/.65)
    for k,c in enumerate((.55,1,1.9)): # three bands that glide together
        ph=np.cumsum(f*c)/R*2*np.pi;l=low(n*np.cos(ph),800+450*k)*2;q=low(rng.standard_normal(len(t))*np.sin(ph),800+450*k)*2;out+=(l+q)*(1,.95,.75)[k]
    hair=np.clip(1+low(rng.standard_normal(len(t)),rough)*7,.1,2.4);return out*hair*np.sin(np.pi*np.minimum(1,u**.62))**1.4
def mix(*L):
    n=max(int(a*R)+len(x) for a,g,x in L);o=np.zeros(n)
    for a,g,x in L: k=int(a*R);o[k:k+len(x)]+=x*g
    return o
def room(x,k=.10,d=.16): # a small wooden room
    t=T(d);h=low(rng.standard_normal(len(t)),3200)*np.exp(-t/(d*.22));h/=np.sqrt((h**2).sum());y=np.convolve(x,h);y[:len(x)]+=x/k;return y*k
W5,W7,W9=load('wood_hit_05')[:9000],load('wood_hit_07')[:9000],load('wood_hit_09')[:9000];SW={k:load('swosh_'+k)[:int(.45*R)] for k in('03','13','15','19')};D=load('drum')[:int(.9*R)]
tok=lambda k=1.:mix((0,.8,pitch(W5,1.15*k)),(0,.55,body(420*k,190*k,.09,.012)),(0,.10,band(rng.standard_normal(260),1500,5000)*np.exp(-np.arange(260)/50)))
up=lambda k=1.:mix((0,.30,pitch(W5,1.75*k)),(0,.16,body(560*k,330*k,.05,.010)))
stroke=lambda s,k=1.,d=.32:mix((0,.55,band(pitch(SW[s],k),260,7500)),(0,.62,bristles(d,900*k,3300*k,1300*k)))
pat=mix((0,.6,body(150,82,.16,.02)),(0,.22,low(rng.standard_normal(2600)*np.exp(-np.arange(2600)/420),1400)))
flick=lambda k=1.:mix(*[(a,g,band(rng.standard_normal(int(.034*R)),1100*k,4200*k)*np.hanning(int(.034*R))) for a,g in((0,.5),(.030,.9),(.066,.45))])
S=dict(
 press=mix((0,1,tok()),(.075,1,up())),                                                   # any button: down, and up again
 menu=mix((0,.9,tok(.9)),(.05,.8,stroke('13',.95,.36)),(.20,.35,pat)),                   # the menu is brushed onto the screen
 page=mix((0,.9,tok()),(.03,.75,stroke('19',.9,.30)),(.10,.7,stroke('03',1.05,.30)),(.17,.6,stroke('13',1.2,.28)),(.36,.8,pat)), # three strokes, then the page lies there
 close=mix((0,.75,tok(.8)),(.03,.75,stroke('15',.8,.30)[::-1]*.9),(.24,.35,pat)),
 card=mix((0,.6,pitch(W9,1.35)),(0,.35,body(520,300,.06,.01)),(.012,.55,flick())),         # a card is turned over
 tab=mix((0,.6,pitch(W7,1.45)[:4200]),(0,.4,body(480,260,.07,.01)),(.02,.55,stroke('03',1.35,.16))),
 guard=mix((0,.6,tok(.85)),(.05,.7,stroke('19',.8,.34)),(.17,1.15,low(D,900)),(.17,.7,body(120,56,.42,.035)),(.18,.5,flick(.7))), # ink bursts, someone stands there
 hit=mix((0,.9,low(D,1400)),(0,.8,pitch(W7,.8)),(0,.6,body(170,70,.2,.02)),(0,.35,band(rng.standard_normal(5200)*np.exp(-np.arange(5200)/900),300,2600))),
 beat=mix((0,.8,body(74,50,.22,.03)),(.17,.55,body(68,46,.2,.03))),                        # life runs low
 heal=mix((0,.5,bristles(.6,500,1700,2900,30)),(.02,.35,body(200,330,.5,.12)),(.30,.4,up(.8))),
 boss=mix((0,.8,stroke('19',.6,.5)),(.16,1.2,low(D,800)),(.16,.8,body(96,44,.6,.05)),(.44,.8,low(D,600))))
def ring(x): # does a high tone go on after the blow? A bell still looks like itself 14 to 30 ms later (near 1), wood, paper and brushes do not
    k=np.argmax(np.abs(x));t=sosfilt(butter(2,900,'high',fs=R,output='sos'),x)[k+int(.09*R):k+int(.09*R)+4410]
    if len(t)<3000 or np.abs(t).max()<.01*np.abs(x).max(): return 0
    return max((t[:-l]*t[l:]).sum()/np.sqrt((t[:-l]**2).sum()*(t[l:]**2).sum()) for l in range(620,1320,3))
if __name__=='__main__':
    assert ring(np.sin(2*np.pi*2600*T(1))*np.exp(-T(1)/.3))>.9 # it does hear a bell
    LEVEL=dict(press=.62,menu=.6,page=.7,close=.55,card=.55,tab=.5,guard=.85,hit=.8,beat=.6,heal=.4,boss=.9)
    for n,x in S.items():
        x=room(sosfilt(butter(1,55,'high',fs=R,output='sos'),x));x=np.tanh(x/np.abs(x).max()*1.25);x*=LEVEL[n]/np.abs(x).max();m=int(.02*R);x[-m:]*=np.linspace(1,0,m)
        e=np.convolve(x**2,np.ones(441)/441,'same');d=(len(e)-np.argmax(e[::-1]>e.max()*.001))/R;q=np.abs(np.fft.rfft(x));f=np.fft.rfftfreq(len(x),1/R)
        assert ring(x)<.5,(n,'rings')
        w=wave.open(H+f'assets/ui_sounds/{n}.wav','wb');w.setparams((1,2,R,0,'NONE',''));w.writeframes((np.clip(x,-1,1)*32767).astype('<i2').tobytes());w.close()
        print(n.ljust(6),'%.2f s'%d,'centre %4d Hz'%((q*f).sum()/q.sum()),'above 5 kHz %4.1f %%'%(100*(q[f>5000]**2).sum()/(q**2).sum()),'ring %.2f'%ring(x))
