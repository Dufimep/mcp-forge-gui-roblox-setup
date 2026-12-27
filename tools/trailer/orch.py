# an orchestra of recorded instruments (VSCO 2 CE, CC0): plays the notes of score.py.  orch.py <strings|brass|keys|perc|synth>
import sys,os,re,glob,math,random,numpy as np,soundfile as sf
from scipy import signal
B='/tmp/claude-0/s/451803826324/scratchpad/';V=B+'smp/vsco/';SR=48000;LEN=int(142*SR);R=random.Random(11);PC=dict(C=0,D=2,E=4,F=5,G=7,A=9,B=11)
def load(f,mx=7.):
    x,sr=sf.read(f,dtype='float32',always_2d=True,stop=int(mx*48000));x=x[:,:2] if x.shape[1]>1 else np.repeat(x,2,1)
    if sr!=SR: x=signal.resample_poly(x,SR//math.gcd(SR,sr),sr//math.gcd(SR,sr),axis=0).astype(np.float32)
    m=np.abs(x).max(1);pk=m.max()+1e-9;i=int(np.argmax(m>pk*.03));x=x[max(0,i-60):];return x
def f0(x):
    m=x.mean(1);a=int(.25*SR);m=m[a:a+16384] if len(m)>a+16384 else m[len(m)//6:len(m)//6+16384]
    if len(m)<2048: return 0
    m=(m-m.mean())*np.hanning(len(m));F=np.fft.rfft(m,65536);ac=np.fft.irfft(np.abs(F)**2)[:4000];w=np.fft.irfft(np.abs(np.fft.rfft(np.hanning(len(m)),65536))**2)[:4000];ac=ac/(w+1e-9);lo=14;k=lo+int(np.argmax(ac[lo:3000]))
    pk=ac[lo:3000].max()
    for j in range(lo+1,3000):
        if ac[j]>.88*pk and ac[j]>=ac[j-1] and ac[j]>=ac[j+1]: k=j;break
    a_,b_,c_=ac[k-1],ac[k],ac[k+1];d=.5*(a_-c_)/(a_-2*b_+c_+1e-12);return SR/(k+d)
class Inst:
    def __init__(s,pat,sus,mx=7.,names=None,octv=None):
        s.sus=sus;s.S=[];raw=[]
        for f in sorted(glob.glob(V+pat)):
            n=os.path.basename(f);m=re.search(r'_([A-G]#?)(-?\d)_',n.replace('.wav','_'))
            if m: nom=PC[m[1][0]]+(1 if '#' in m[1] else 0)+12*(int(m[2])+1)
            else: continue
            v=re.search(r'_v(\d)',n);v=int(v[1]) if v else(3 if re.search('_f|_ff',n) else 1);raw.append([f,nom,v])
        # the octave names differ from maker to maker: listen to three samples
        D=[]
        for f,nom,v in raw[::max(1,len(raw)//9)]:
            q=f0(load(f,2));D.append(69+12*math.log2(q/440)-nom if q>0 else 0)
        o=int(round(np.median(D)/12))*12 if octv is None else octv;s.o=o;lv=sorted(set(v for _,_,v in raw));s.lv=lv
        for f,nom,v in raw: s.S.append(dict(f=f,m=nom+o,v=lv.index(v)/max(1,len(lv)-1) if len(lv)>1 else .6,x=None,mx=mx))
        s.rr={}
    def pick(s,m,v,shift=0):
        ks=sorted(set(a['m'] for a in s.S),key=lambda k:abs(k-m));k=ks[min(shift,len(ks)-1)] if shift and len(ks)>1 and abs(ks[1]-m)<5 else ks[0];L=[a for a in s.S if a['m']==k];b=min(abs(a['v']-v) for a in L);L=[a for a in L if abs(a['v']-v)<=b+.01];i=s.rr.get((k,b),R.randrange(9));s.rr[(k,b)]=i+1;a=L[i%len(L)]
        if a['x'] is None:
            x=load(a['f'],a['mx']);q=f0(x);d=69+12*math.log2(q/440)-a['m'] if q>0 else 0;a['c']=d if abs(d)<.6 else 0
            e=np.sqrt(signal.lfilter([.002],[1,-.998],(x**2).mean(1)));p=e.max()+1e-9;a['at']=min(.13,int(np.argmax(e>p*.55))/SR);r=np.sqrt((x[int(a['at']*SR):int((a['at']+.8)*SR)]**2).mean())+1e-9;a['x']=x/r*.09 if s.sus else x/(np.abs(x).max()+1e-9)*.5
        return a
def note(bus,I,t,d,m,v,g=1.,pan=0.,rel=.25,shift=0,det=0.,atk=.004,swell=0.,align=1.):
    a=I.pick(m,v,shift);x=a['x'];r=2**((m-a['m']-a['c']+det)/12);t=t-(a['at']/r*.8 if I.sus else a['at']*.6)*align;i0=int(t*SR)
    n=int((d+rel)*SR)
    if i0<0: n+=i0;i0=0
    n=min(n,len(bus)-i0)
    if n<200: return
    need=n*r+4
    if need>len(x):
        if I.sus: # loop the steady middle with a crossfade
            A=int(len(x)*.30);Bk=int(len(x)*.80);c=min(12000,(Bk-A)//3);seg=x[A:Bk];y=[x[:Bk]];k=np.linspace(0,1,c)[:,None].astype(np.float32);L=len(y[0]);out=np.zeros((int(need)+Bk,2),np.float32);out[:Bk]=x[:Bk];p=Bk
            while p<need+10:
                e=min(len(seg),len(out)-(p-c));out[p-c:p]=out[p-c:p]*np.sqrt(1-k)+seg[:c]*np.sqrt(k);out[p:p-c+e]=seg[c:e];p=p-c+len(seg)
            x=out
        else: n=min(n,int((len(x)-4)/r))
    pos=np.arange(n)*r;y=np.stack([np.interp(pos,np.arange(len(x)),x[:,c]) for c in(0,1)],1).astype(np.float32) if n<len(x)*4 else None
    e=np.ones(n,np.float32);k=max(2,int(atk*SR));e[:k]=np.linspace(0,1,k);q=min(n,int(rel*SR));e[-q:]*=(.5+.5*np.cos(np.linspace(0,math.pi,q)))
    if swell: e*=np.linspace(1-swell,1+swell*.5,n)**1.2
    G=g*(max(.05,v)**1.5);bus[i0:i0+n]+=y*e[:,None]*G*np.float32([math.cos((pan+1)*math.pi/4)*1.41,math.sin((pan+1)*math.pi/4)*1.41])
def score():
    g={'__name__':'x'};src=open(B+'tr/score.py').read();src=src[:src.index('for stem,L in T.items()')];exec(src,g);return g
def section(bus,I,n,t,d,m,v,g,pan,rel,spread=.12,**k): # several players of one recorded instrument
    for j in range(n): note(bus,I,t+R.uniform(-.006,.014)*(j>0),d,m,v,g/math.sqrt(n)*1.15,pan+(j-(n-1)/2)*spread,rel,shift=j%2,det=(0,.055,-.05,.09)[j%4],**k)
def save(n,b): sf.write(B+'tr/snd/bus_%s.wav'%n,b,SR,subtype='FLOAT');print(n,'peak %.2f rms %.3f'%(np.abs(b).max(),np.sqrt((b**2).mean())),flush=True)
if __name__=='__main__':
    what=sys.argv[1];bus=np.zeros((LEN,2),np.float32)
    if what=='strings':
        T=score()['T'];Vs=Inst('Strings/Violin Section/susVib/*.wav',1);As=Inst('Strings/Viola Section/susvib/*.wav',1);Cs=Inst('Strings/Cello Section/susvib/*.wav',1);Bs=Inst('Strings/Solo Contrabass/SusVib/*.wav',1);Vp=Inst('Strings/Violin Section/Spic/*.wav',0,1.2);Ap=Inst('Strings/Viola Section/spic/*.wav',0,1.2);Cp=Inst('Strings/Cello Section/spic/*.wav',0,1.2);Bp=Inst('Strings/Solo Contrabass/Spic/*.wav',0,1.2);Vt=Inst('Strings/Violin Section/Trem/*.wav',1);Ct=Inst('Strings/Cello Section/trem/*.wav',1);So=Inst('Strings/Solo Violin/Arco Vib/*.wav',1)
        print({k:(I.o,min(a['m'] for a in I.S),max(a['m'] for a in I.S),I.lv) for k,I in dict(Vs=Vs,As=As,Cs=Cs,Bs=Bs,Vp=Vp,Ap=Ap,Cp=Cp,Bp=Bp,Vt=Vt,Ct=Ct,So=So).items()},flush=True)
        for b,l,m,v,ch in T['strings']:
            t=b/2;d=l/2;v/=127
            if ch in(0,1):
                L=.35 if d>1 else .2
                if m>=67: section(bus,Vs,2,t,d,m,v,1.,-.45,L);m>=76 or section(bus,As,1,t,d,m,v,.5,.15,L)
                elif m>=55: section(bus,Vs if ch==0 else As,1,t,d,m,v,.85,-.3 if ch==0 else .15,L);section(bus,Cs,1,t,d,m,v,.6,.4,L)
                elif m>=36: section(bus,Cs,2,t,d,m,v,.95,.4,L);m<44 and section(bus,Bs,2,t,d,m,v,.7,.55,L)
                else: section(bus,Bs,2,t,d,m,v,1.,.5,L)
            elif ch==2:
                I=Cp if m<55 else Ap if m<67 else Vp;note(bus,I,t+R.uniform(-.004,.006),max(d,.3),m,v,1.15,.35 if I is Cp else .1 if I is Ap else -.4,.16)
                if m<48: note(bus,Bp,t,max(d,.3),m,v,.8,.5,.16)
                else: note(bus,Vp if m>=55 else Ap,t+R.uniform(-.004,.008),max(d,.3),m if m>=55 else m+12,v,.6,-.35,.14)
            elif ch==3: section(bus,Vt if m>=55 else Ct,2 if m>=55 else 1,t,d,m,v,.95,-.3 if m>=55 else .35,.3)
            elif ch==4: section(bus,Cs,1,t,d,m if m>=36 else m+12,v,.9,.35,.4);section(bus,Bs,3,t,d,m if m<48 else m-12,v,1.1,.45,.4)
            elif ch==5: note(bus,So,t,d,m,v,1.25,-.12,.5,atk=.04,swell=.3)
    if what=='brass':
        T=score()['T'];H=Inst('Brass/F Horn/sus/*.wav',1);Hs=Inst('Brass/F Horn/stac/*.wav',0,1.5);Tb=Inst('Brass/Tenor Trombone/sus/*.wav',1);Ts=Inst('Brass/Tenor Trombone/stac/*.wav',0,1.5);Tp=Inst('Brass/Trumpet/sus/*.wav',1);Tps=Inst('Brass/Trumpet/stac/*.wav',0,1.5);Tu=Inst('Brass/Tuba/sus/*.wav',1);Tus=Inst('Brass/Tuba/stac/*.wav',0,1.5)
        print({k:(I.o,min(a['m'] for a in I.S),max(a['m'] for a in I.S),I.lv) for k,I in dict(H=H,Hs=Hs,Tb=Tb,Ts=Ts,Tp=Tp,Tps=Tps,Tu=Tu,Tus=Tus).items()},flush=True)
        for b,l,m,v,ch in T['brass']:
            t=b/2;d=l/2;v/=127;st=d<.32
            if ch==0: section(bus,H,4,t,d,m if m<78 else m-12,v,1.25,-.25,.3,swell=.12);v>.75 and m<74 and section(bus,Tb,2,t,d,m-12 if m>64 else m,v,.7,.3,.3)
            elif ch==1:
                if st: section(bus,Ts if m<62 else Tps,2,t,.35,m,v,1.2,.25 if m<62 else .05,.2);section(bus,Hs,2,t,.35,m if m<77 else m-12,v,1.,-.3,.2)
                elif m>=62: section(bus,Tp,2,t,d,m,v,.7,.05,.3);section(bus,H,2,t,d,m if m<77 else m-12,v,.8,-.3,.3)
                else: section(bus,Tb,3,t,d,m,v,1.,.28,.3);section(bus,H,2,t,d,m,v,.7,-.3,.3)
            elif ch in(2,4): section(bus,Tu,2,t,d,m if m>=29 else m+12,v,1.2,.3,.35);section(bus,Tb,2,t,d,m+12 if m<40 else m,v,.9,.3,.3)
            elif ch==3: section(bus,Tp,3,t,d,m if m<82 else m-12,v,1.05,.08,.3,swell=.1)
    if what=='keys':
        T=score()['T'];Ha=Inst('Strings/Harp/*.wav',0,6.);Pn=Inst('Strings/Harp/*.wav',0,6.,octv=Ha.o);Pn.S=[dict(f=f,m=21+2*int(re.search(r'_(\d+)\.wav',f)[1]),v=.6,x=None,mx=7.) for f in sorted(glob.glob(V+'Keys/Upright Piano/Player_dyn2_rr1_*.wav')) or sorted(glob.glob(V+'Keys/Upright Piano/Player_dyn1_rr1_*.wav'))]
        D=[]
        for a in Pn.S[8:30:4]: q=f0(load(a['f'],3));D.append(round(69+12*math.log2(q/440)-a['m'],2) if q else None)
        print('harp',Ha.o,'piano',len(Pn.S),D,flush=True)
        for b,l,m,v,ch in T['keys']:
            if ch==1: note(bus,Ha,b/2+R.uniform(0,.008),max(2.,l/2+1.4),m,v/127,1.5,.35,.9)
            if ch==0: note(bus,Pn,b/2+R.uniform(0,.006),l/2+1.6,m,v/127,1.6,-.1,1.1)
    if what=='perc':
        Q=V+'VSCO 1 Percussion/drums/';X=lambda p:[load(f,6.) for f in sorted(glob.glob(p))];nz=lambda L:[x/(np.abs(x).max()+1e-9)*.7 for x in L]
        BD=nz(X(Q+'bass/bdrum_fff_*.wav')+X(Q+'bass/bdrum3_fff_1.wav')+X(Q+'bass/bdrum_ff_1.wav'));TA=nz(X(Q+'other/ethnic/giant/mallet/*_ff_*.wav')+X(Q+'other/ethnic/giant/mallet/*_f_*.wav'));TK=nz(X(Q+'other/ethnic/giant/sticks/*f_*.wav')) or TA;TE=nz(X(Q+'tenor/tenor_lower/tenor_fff_*.wav')+X(Q+'tenor/tenor_lower/tenor_ff_*.wav'));TM=nz(X(Q+'tenor/tenor_lower/tenor_mf_*.wav'));CR=nz(X(V+'VSCO 1 Percussion/varMetal/Cymbals/clash/crash_hit_fff*.wav'));SW=nz(X(V+'VSCO 1 Percussion/varMetal/Cymbals/susp/*cresc*.wav'));GO=nz(X(V+'VSCO 1 Percussion/varMetal/Gong/gong/hit_full*.mp3'))
        TI=[]
        for f in sorted(glob.glob(V+'Percussion/Timpani/Timpani*_Hit_v*.wav')): x=load(f,4.);y=x[int(.08*SR):int(.9*SR)].mean(1);F=np.abs(np.fft.rfft(y*np.hanning(len(y)),2**18));fr=np.fft.rfftfreq(2**18,1/SR);F[(fr<55)|(fr>230)]=0;m=69+12*math.log2(fr[int(np.argmax(F))]/440);TI.append((m,int(re.search(r'_v(\d)',f)[1]),x/(np.abs(x).max()+1e-9)*.7))
        print(len(BD),len(TA),len(TK),len(TE),len(CR),len(SW),len(GO),sorted(set(round(m,1) for m,_,_ in TI)),flush=True)
        def hit(x,t,g,r=1.,pan=0.,cut=None):
            n=int((len(x)-3)/r);n=n if cut is None else min(n,int(cut*SR));i=int(t*SR);n=min(n,LEN-i)
            if n<50 or i<0: return
            p=np.arange(n)*r;y=np.stack([np.interp(p,np.arange(len(x)),x[:,c]) for c in(0,1)],1);k=min(n,2400);y[-k:]*=np.linspace(1,0,k)[:,None];bus[i:i+n]+=(y*g*np.float32([math.cos((pan+1)*math.pi/4)*1.41,math.sin((pan+1)*math.pi/4)*1.41])).astype(np.float32)
        def sub(t,g,f=52,d=1.5): # a low body under the skins
            n=int(d*SR);u=np.arange(n)/SR;y=np.sin(2*np.pi*np.cumsum(f*.62+f*.9*np.exp(-u/.045))/SR)*np.exp(-u/(d*.27))*g;i=int(t*SR);bus[i:i+n]+=np.tanh(y*1.4)[:LEN-i,None].astype(np.float32)*.7
        def taiko(t,v=1.,low=1.,n=4):
            for j in range(n): hit(R.choice(TA),t+R.uniform(0,.014),v*.42,low*R.uniform(.80,.98),(j-(n-1)/2)*.42)
            hit(R.choice(BD),t,v*.4,low*.95,0);sub(t,v*.26,54,.9)
        def mega(t,v=1.): 
            for j in range(5): hit(R.choice(TA),t+R.uniform(0,.018),v*.5,R.uniform(.62,.80),(j-2)*.35)
            for j in range(3): hit(R.choice(BD),t+R.uniform(0,.01),v*.62,R.uniform(.66,.92),(j-1)*.4)
            sub(t,v*.62,46,3.);hit(R.choice(CR),t,v*.42,.92,.2)
        def tom(t,v,p): hit(R.choice(TE),t+R.uniform(-.003,.005),v*.42,p*R.uniform(.98,1.02),(p-1)*1.6)
        def timp(t,m,v): q=min(TI,key=lambda a:abs(a[0]-m)+(0 if a[1]>=3 else 3));hit(q[2],t,v*.8,2**((m-q[0])/12),.15)
        def swell(t,g=.6,d=3.): # a cymbal that grows and ends at t
            x=R.choice(SW) if SW else CR[0][::-1];e=int(np.argmax(np.abs(x).max(1)));hit(x[max(0,e-int(d*SR)):e+4000],t-min(e,int(d*SR))/SR,g,1.,-.2);hit(R.choice(CR)[::-1][-int(1.6*SR):],t-1.6,g*.55,1.,.3)
        sc=score();T=sc['T']
        for b,l,m,v,ch in T['keys']:
            if ch==7: timp(b/2,m if m>=38 else m+12,(v/127)**1.3)
        # A-D
        swell(6,.18,2.5);hit(GO[0],8,.25,.8);swell(16,.4);mega(16,.35);hit(GO[0],16,.35,.9);swell(24,.35)
        for k in range(8): sub(24+k,.18+.03*k,48,.7);sub(24+k+.28,.13+.02*k,44,.6) # a heart
        mega(24,.55);swell(29.35,.7);mega(29.35,1.);hit(GO[-1],29.35,.8,.7)
        # E: the war
        for k in range(4):
            b=32+k*2;mega(b,.62 if k else .9);[taiko(b+x,v) for x,v in((.375,.55),(.75,.75),(1.,.8),(1.25,.5),(1.5,.95),(1.75,.8))];[tom(b+x*.125,.5+.3*(x%4==0),(1.25,1.,.85,1.1)[x%4]) for x in range(16)]
        mega(34.9,.6);mega(35.25,.65);mega(35.7,.85);mega(38.98,1.15);hit(GO[-1],38.98,.8,.8);[taiko(39.3+i*.1,.5+.1*i,1.2-.05*i) for i in range(7)];swell(40,.6,1.5)
        # F: seven lights go out
        for k in range(7): hit(BD[0],40.5+k*.5,.34,.62);sub(40.5+k*.5,.4,42,1.1)
        hit(GO[0],44,.5,.6);sub(45.6,.5,40,2.4)
        for k in range(12): sub(46.5+k*1.,.16+.008*k,46,.7);sub(46.78+k*1.,.11+.006*k,43,.6)
        mega(54,.4)
        for i in range(24): taiko(56+i*.125,.12+.032*i,1.25-.012*i,2)
        swell(59,.85,3.)
        # I: the realms, half time and huge
        mega(60,1.35);hit(GO[-1],60,.9,.75)
        for k in range(11):
            b=60+k*2;k and mega(b,.75);[taiko(b+x,v) for x,v in((.75,.6),(1.,.95),(1.5,.55),(1.75,.75))];[tom(b+x*.25+.125,.28+.2*(k/10),1.2) for x in range(8)];k%4==3 and swell(b+2,.5,1.8)
            if k>=5: [tom(b+x*.125,.3+.25*(x%4==0),(1.3,1.,1.1,.9)[x%4]) for x in range(16)]
        [taiko(81+i*.125,.6+.05*i,1.2-.05*i) for i in range(8)];swell(82,.8,2.)
        # J: the fight
        for k in range(13):
            b=82+k*2;mega(b,.9 if k%2==0 else .7);[taiko(b+x,v) for x,v in((.375,.75),(.75,.95),(1.,.85),(1.375,.75),(1.625,.9))];[tom(b+x*.125,.5+.35*(x%3==0),(1.3,1.12,.95,.85)[(x//2)%4]) for x in range(16)]
            if k%4==3: [tom(b+1.5+x*.0625,.6+.05*x,1.35-.06*x) for x in range(8)];swell(b+2,.55,1.6);hit(R.choice(CR),b+2,.3,1.05,.4)
        [taiko(107+i*.0833,.6+.05*i,1.25-.04*i) for i in range(12)];swell(108,.95,2.6)
        # K: the last halo
        mega(108,1.4);hit(GO[-1],108,.9,.85)
        for k in range(7):
            b=108+k*2;k and mega(b,1.);[taiko(b+x,v) for x,v in((.5,.7),(.75,.95),(1.,1.05),(1.25,.7),(1.5,.95),(1.75,.95))];[tom(b+x*.125,.5+.35*(x%4==0),(1.25,1.,.88,1.1)[x%4]) for x in range(16)];hit(R.choice(CR),b,.34,1.,-.3)
        swell(122,.8,2.);mega(122,.9)
        for k in range(3): b=122+k*2;k and mega(b,.6);[taiko(b+x,.55+.1*k) for x in(.75,1.,1.5,1.75)]
        [taiko(126.5+i*.0833,.4+.07*i,1.3-.04*i) for i in range(9)];swell(127.3,.8,2.)
        mega(128,1.6);mega(128.02,.8);hit(GO[-1],128,1.,.8);hit(CR[0],128,.6,.9);sub(132,.3,38,3.)
    if what=='synth':
        from scipy.signal import butter,sosfilt
        def saw(f,n,det=(0,)): 
            t=np.arange(n)/SR;return sum(2*((t*f*2**(d/1200)+k*.37)%1)-1 for k,d in enumerate(det))/len(det)
        def lp(x,f0_,f1,q=2,block=512): # a filter that opens or closes
            o=np.zeros_like(x);zi=None;n=len(x)
            for i in range(0,n,block):
                f=f0_*(f1/f0_)**(i/n);so=butter(2,min(f,20000)/(SR/2),output='sos')
                if zi is None: zi=np.zeros((so.shape[0],2))
                o[i:i+block],zi=sosfilt(so,x[i:i+block],zi=zi)
            return o
        def add(t,L_,R_,g): i=int(t*SR);n=min(len(L_),LEN-i);bus[i:i+n,0]+=(L_[:n]*g).astype(np.float32);bus[i:i+n,1]+=(R_[:n]*g).astype(np.float32)
        def braam(t,m,d=2.6,g=.5): # the giant horn of the cinema
            n=int(d*SR);u=np.arange(n)/SR;f=440*2**((m-69)/12);o=[]
            for s_ in(0,1):
                x=saw(f,n,(-9,0,8,3+s_*4))+.8*saw(f*2,n,(-6,7,2-s_*5))+.45*saw(f*3,n,(4,-4))+.7*np.sin(2*np.pi*f*u);x=lp(np.tanh(x*2.2),2600,170);e=np.minimum(1,u/.02)*np.exp(-u/(d*.36))*(1+.25*np.sin(2*np.pi*31*u)*np.exp(-u*3));o.append(np.tanh(x*e*1.5))
            add(t,o[0],o[1],g)
        def pulse(t,m,g,d=.22):
            n=int(d*SR);u=np.arange(n)/SR;f=440*2**((m-69)/12);x=np.tanh(1.8*(saw(f,n,(-7,0,8))+.6*saw(f*2.003,n,(0,)))) ;x=lp(x,1500,140)*np.minimum(1,u/.003)*np.exp(-u/(d*.45));add(t,x,np.roll(x,60),g)
        def riser(t0,t1,g=.4,top=7000):
            n=int((t1-t0)*SR);u=np.linspace(0,1,n);r=np.random.default_rng(int(t0));o=[]
            for s_ in(0,1): x=lp(r.standard_normal(n)*.5,200,top)+.35*lp(saw(110,n,(0,7,-6)),300,5000)*u;ph=2*np.pi*np.cumsum(110*2**(u*2.6))/SR;x=x+.3*np.sin(ph)+.2*np.sin(ph*1.5);o.append(x*u**2.2*(1-.25*(np.sin(2*np.pi*np.cumsum(4+u*14)/SR)>0)))
            k=int(.02*SR)
            for x in o: x[-k:]*=np.linspace(1,0,k)
            add(t0,o[0],o[1],g)
        def drone(t0,t1,m,g):
            n=int((t1-t0)*SR);u=np.linspace(0,1,n);f=440*2**((m-69)/12);e=np.minimum(1,u*6)*np.minimum(1,(1-u)*5)
            L_=lp(saw(f,n,(-5,4,0)),180,320)*e;R_=lp(saw(f,n,(-3,6,1)),180,320)*e;add(t0,L_,R_,g)
        def down(t,g=.5,d=3.): n=int(d*SR);u=np.arange(n)/SR;x=np.sin(2*np.pi*np.cumsum(30+70*np.exp(-u*1.6))/SR)*np.exp(-u/(d*.4));add(t,x,x,g)
        drone(0,16,38,.10);drone(24,32,38,.20);drone(44,59,26,.34);drone(46,59,38,.16)
        for t,m,g in((24,26,.45),(29.35,27,.75),(32,26,.6),(34,22,.45),(36,31,.45),(38.98,26,.8),(54,26,.5),(60,26,1.),(64,29,.55),(68,26,.6),(72,31,.5),(76,26,.65),(80,29,.5),(82,26,.8),(90,26,.65),(98,31,.65),(102,24,.6),(108,28,1.05),(112,31,.7),(116,28,.8),(120,23,.8),(122,26,.6),(128,26,1.15)): braam(t,m,3.2 if g>.7 else 2.2,g*.42)
        riser(12,16,.16);riser(26,29.3,.3);riser(30.4,32.4,.2);riser(37,38.95,.34);riser(53,59.02,.55,9000);riser(79,82,.35);riser(104.5,108,.5,9000);riser(119.5,122,.3);riser(125,127.35,.42)
        for t,g in((16,.3),(29.35,.7),(38.98,.7),(44,.5),(60,1.),(82,.7),(108,1.),(128,1.2)): down(t,g*.5)
        sc=score()
        for k in range(8): [pulse(56+0*k,38,0)]
        for i in range(48): pulse(47+i*.25,38,.05+.10*(i/48)**1.5,.16)
        for k,c in enumerate(sc['J']): r=sc['root'](c,2);[pulse(82+k*2+x*.125,r-(12 if x%8==0 else 0)+(12 if x%8 in(3,6) else 0),.15*(1.25 if x%4==0 else .8)) for x in range(16)]
        for k,c in enumerate(sc['KH']): r=sc['root'](c,2);[pulse(108+k*2+x*.125,r-(12 if x%4==0 else 0),.15*(1.25 if x%4==0 else .8)) for x in range(16)]
        for k in range(6,11): c=sc['HA'][k%8];r=sc['root'](c,2);[pulse(60+k*2+x*.125,r,.10*(1.3 if x%4==0 else .7)) for x in range(16)]
    save(what,bus)
