"""The sounds of the screens: short round pops and a soft wooden tap (snd/, CC0), low and clean. No brush, no paper, no air: the user heard
those as noise. No bells either. Checked: hardly anything lies above 1500 Hz. Writes assets/ui_sounds/<name>.wav"""
import numpy as np,subprocess,wave
from scipy.signal import butter,sosfiltfilt
R=44100;H='/home/user/guardian-rising/'
def low(x,b): return sosfiltfilt(butter(2,b,'low',fs=R,output='sos'),x)
def load(n): r=subprocess.run(['ffmpeg','-v','error','-i',H+f'tools/ui48/snd/{n}.flac','-ac','1','-ar',str(R),'-f','f32le','-'],capture_output=True).stdout;x=np.frombuffer(r,np.float32).astype(float);e=np.abs(x);return x[np.argmax(e>e.max()*.06):]/e.max()
def pitch(x,k): return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x) # faster and higher
T=lambda d:np.arange(int(d*R))/R
def pop(f,d=.11,drop=1.7,soft=.0025): # a round pop: the tone falls into place at once, then dies away; a little of its octave gives it a skin
    t=T(d*2.2);p=2*np.pi*np.cumsum(f*(1+(drop-1)*np.exp(-t/.008)))/R;return (np.sin(p)+.22*np.sin(2*p)*np.exp(-t/.02))*np.exp(-t/(d*.36))*np.minimum(1,t/soft)
def glide(a,b,d): t=T(d);return np.sin(2*np.pi*np.cumsum(a*(b/a)**(t/d))/R)*np.sin(np.pi*t/d)**1.3
def mix(*L):
    o=np.zeros(max(int(a*R)+len(x) for a,g,x in L))
    for a,g,x in L: k=int(a*R);o[k:k+len(x)]+=x*g
    return o
def tap(n,k,cut=2600): x=low(pitch(load(n),k)[:3500],cut)*np.exp(-np.arange(3500)[:len(pitch(load(n),k)[:3500])]/700);return x/np.abs(x).max()
W5,W7=tap('wood_hit_05',1.),tap('wood_hit_07',1.3);D=low(load('drum')[:int(.8*R)],700);D/=np.abs(D).max()
S=dict(
 press=mix((0,.9,pop(392)),(0,.30,W5)),                                       # any button: one round tap
 menu=mix((0,.8,pop(294)),(0,.25,W5),(.07,.8,pop(440)),(.14,.55,pop(587,.13))), # three steps up: it opens
 close=mix((0,.75,pop(440)),(.07,.8,pop(294,.13)),(0,.2,W5)),                 # and down again
 page=mix((0,.8,pop(330)),(0,.25,W5),(.09,.7,pop(494,.13))),
 card=mix((0,.8,pop(494,.08)),(0,.16,W7)),
 tab=mix((0,.8,pop(440,.08)),(0,.16,W7)),
 guard=mix((0,.6,pop(294)),(.12,1.,D),(.12,.8,pop(98,.34,1.5)),(.13,.35,pop(392,.2)),(.17,.28,pop(587,.2))), # someone stands there
 hit=mix((0,1,D),(0,.7,pop(110,.2,2.))),
 beat=mix((0,.8,pop(66,.22,1.3,.006)),(.18,.55,pop(60,.2,1.3,.006))),          # life runs low
 heal=mix((0,.45,glide(220,440,.42)),(.26,.5,pop(587,.16)),(.34,.35,pop(740,.16))),
 boss=mix((0,.7,D),(.26,1,D),(.26,.8,pop(73,.5,1.6))))
def above(x): # bells and noise both live above 1500 Hz: how much of the sound is there, in per cent
    q=np.abs(np.fft.rfft(x))**2;return 100*q[np.fft.rfftfreq(len(x),1/R)>1500].sum()/q.sum()
if __name__=='__main__':
    n=np.random.default_rng(1).standard_normal(R//4);assert above(np.sin(2*np.pi*2600*T(1))*np.exp(-T(1)/.3))>90 and above(n)>90 # it does hear a bell and a hiss
    LEVEL=dict(press=.5,menu=.5,page=.48,close=.45,card=.42,tab=.42,guard=.8,hit=.75,beat=.6,heal=.36,boss=.85)
    for n,x in S.items():
        x=np.concatenate([x*LEVEL[n]/np.abs(x).max(),np.zeros(400)]);m=int(.012*R);x[-400-m:-400]*=np.linspace(1,0,m)
        assert above(x)<2,(n,above(x))
        w=wave.open(H+f'assets/ui_sounds/{n}.wav','wb');w.setparams((1,2,R,0,'NONE',''));w.writeframes((x*32767).astype('<i2').tobytes());w.close()
        q=np.abs(np.fft.rfft(x))**2;print(n.ljust(6),'%.2f s'%(len(x)/R),'centre %4d Hz'%((q*np.fft.rfftfreq(len(x),1/R)).sum()/q.sum()),'above 1500 Hz %.2f %%'%above(x))
