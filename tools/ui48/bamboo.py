import numpy as np,wave,os,subprocess,sys
sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/');import pick
S=pick.S;R=44100;V=S+'snd_web/vcsl/r/Idiophones/Struck Idiophones/';O='/home/user/mcp-forge-gui-roblox-setup/assets/ui_sounds/'
def rd(f):
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',V+f,'-ac','1','-ar',str(R),'-f','f32le','-'],capture_output=True).stdout,np.float32).astype(float);k=np.argmax(np.abs(x)>np.abs(x).max()*.05);x=x[max(0,k-40):k+R];return x/np.abs(x).max()
SKIN=rd('Woodblock/wood_click_pp_rr1.wav');SKIN2=rd('Woodblock/wood_click_mp.wav');HI=rd('Slit Drum/LogDrumHi_MedM_v1_rr1_Sum.wav');LO=rd('Slit Drum/LogDrumLo_MedM_v1_rr1_Sum.wav')
at=lambda x,p:np.interp(np.arange(0,len(x)-1,p),np.arange(len(x)),x) # the recording, played faster or slower
def tok(p,skin,body,b,s=SKIN,B=HI,dry=.11): # the hit on the outside and the hollow inside, both real
    n=int(.34*R);y=np.zeros(n);a=at(s,skin*p)[:n];y[:len(a)]+=a;c=at(B,body*p)[:n];y[:len(c)]+=c*b;t=np.arange(n)/R;return y*np.exp(-t/dry)
def row(*hits):
    n=int((hits[-1][0]+.36)*R);y=np.zeros(n)
    for t,x,v in hits: k=int(t*R);y[k:k+len(x)]+=x*v
    return y
E=lambda p,s=SKIN:tok(p,.62,2.5,.75,s)
F=lambda p,s=SKIN:tok(p,.44,1.75,1.0,s,dry=.15)
def kit(T): return dict(press=row((0,T(1),1)),menu=row((0,T(.84),.8),(.085,T(1.12),1)),page=row((0,T(.75),.7),(.07,T(.94),.8),(.14,T(1.19),1)),tab=row((0,T(1.19),1)),card=row((0,T(1.34),1)),guard=row((0,T(.75),1),(.12,T(1.0,SKIN2),.9)),close=row((0,T(1.0),.8),(.085,T(.75),1)))
for k,T in(('E',E),('F',F)):
    os.makedirs(O+k,exist_ok=True)
    for n,x in kit(T).items():
        x=x/np.abs(x).max()*.8;x[-900:]*=np.linspace(1,0,900);w=wave.open(O+f'{k}/{n}.wav','wb');w.setparams((1,2,R,0,'NONE',''));w.writeframes((x*32767).astype('<i2').tobytes());w.close()
