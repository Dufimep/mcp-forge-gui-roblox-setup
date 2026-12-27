"""The example film: the screens in use over the improved world, a fight, then the world before and after; with the sounds of the screens.
Reads view/reelA|B (reel.sh), view/fly_walk|fly_fightb (fly.sh), gA_*.png and gB_*.png (map.sh, 1266x585). Writes preview/ui-animasi.mp4"""
import cv2,numpy as np,glob,json,subprocess,sys,wave
S='/tmp/claude-0/s/451803826324/scratchpad/';O='/home/user/guardian-rising/';W,H,FPS=1266,584,30
im=lambda f:cv2.imread(f)[:H,:W]
class Loop: # a filmed place, fifteen pictures a second, there and back
    def __init__(s,d): s.f=sorted(glob.glob(S+f'view/{d}/f_*.png'));s.c={};print(d,len(s.f))
    def one(s,i):
        n=len(s.f);i%=2*n-2;i=min(i,2*n-2-i)
        if i not in s.c:
            if len(s.c)>8: s.c.pop(next(iter(s.c)))
            s.c[i]=im(s.f[i])
        return s.c[i]
    def at(s,t): a=int(t*15);k=t*15-a;return cv2.addWeighted(s.one(a),1-k,s.one(a+1),k,0) if k>.01 else s.one(a)
def over(b,f):
    u=cv2.imread(f,cv2.IMREAD_UNCHANGED)[:H,:W].astype(np.float32);b=b.astype(np.float32)
    if u.shape[2]<4: return u
    a=u[...,3:]/255;return b*(1-a)+u[...,:3]*a
def tap(o,x,y,k): # where the thumb lands
    if 0<=k<1: c=o.copy();cv2.circle(c,(x,y),int(16+22*k),(255,255,255),-1 if k<.35 else 3,cv2.LINE_AA);o=cv2.addWeighted(c,.5*(1-k),o,1-.5*(1-k),0)
    return o
log=[l.split() for l in json.load(open(S+'view/reelA2/log.json')) if ' tap ' in ' '+l]
TAP=[(int(l[1]),round(int(l[2])*1.5),round(int(l[3])*1.5),l[4]) for l in log]
fa,fb=[sorted(glob.glob(S+f'view/{d}/f[0-9]*.png')) for d in('reelA2','reelB')];print(len(fa),len(fb),TAP)
hub,isle=Loop('fly_walk'),Loop('fly_fightb');snd=[]
ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-crf','19','-preset','medium','-pix_fmt','yuv420p',S+'reel_v.mp4'],stdin=subprocess.PIPE)
n=0;last=None
def out(o):
    global n,last;last=np.clip(o,0,255).astype(np.uint8);ff.stdin.write(last.tobytes());n+=1
menu=[t for t in TAP if t[3]=='menu'][0][0];shut=[t[0] for t in TAP if t[3]=='close' and t[0]>menu][0]
for t in TAP: snd.append((t[0]/FPS,t[3]))
for i,f in enumerate(fa):
    k=np.clip((i-menu)/9,0,1)*(1-np.clip((i-shut)/9,0,1));b=hub.at(i/FPS)
    if k>0: b=cv2.GaussianBlur(b,(0,0),.1+7*k)
    o=over(b,f)
    for t,x,y,_ in TAP: o=tap(o.astype(np.float32),x,y,(i-t+4)/11)
    out(o)
for t,k in((58,'boss'),(109,'hit'),(201,'hit'),(207,'beat'),(231,'beat'),(246,'heal')): snd.append(((n+t)/FPS,k))
prev=last.astype(np.float32)
for i,f in enumerate(fb): o=over(isle.at(i/FPS),f);out(prev*(1-i/10)+o*(i/10) if i<10 else o)
# before and after: a stroke of the brush wipes the old look away
br=cv2.imread(O+'assets/sprites/vfx_brush.png',cv2.IMREAD_UNCHANGED)
yy,xx=np.mgrid[:H,:W].astype(np.float32)
from PIL import Image,ImageDraw,ImageFont
font=ImageFont.truetype(S+'view/node_modules/@fontsource/nunito/files/nunito-latin-800-normal.woff',30)
def label(o,s,c):
    p=Image.fromarray(np.clip(o,0,255).astype(np.uint8)[...,::-1]);d=ImageDraw.Draw(p);w=d.textlength(s,font=font);d.rounded_rectangle((28,H-74,28+w+40,H-26),24,fill=c);d.text((48,H-50),s,font=font,fill=(255,255,255),anchor='lm');return np.asarray(p)[...,::-1].astype(np.float32)
places=['walk','lawn','bamboo','ember'] # frost and moon only as they become: the offline picture bleaches the old ones more than the game may do
for q,pl in enumerate(places):
    A,B=im(S+f'gA_{pl}.png'),im(S+f'gB_{pl}.png');N=84;prev=last.astype(np.float32);snd.append(((n+24)/FPS,'menu'))
    for i in range(N):
        z=1+.05*i/N;M=cv2.getRotationMatrix2D((W/2,H*.55),0,z);a,b=[cv2.warpAffine(v,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE).astype(np.float32) for v in(A,B)]
        k=np.clip((i-22)/26,0,1);k=k*k*(3-2*k);e=k*(W+200)-100;far=e-xx+(yy-H/2)*.25;m=np.clip(far+.5,0,1)[...,None]
        edge=np.clip(3.5-np.abs(far),0,1)[...,None]
        o=a*(1-m)+b*m;o=o*(1-edge)+255*edge;o=label(o,'Sekarang',(92,84,120)) if k<.5 else label(o,'Versi baru',(250,96,92))
        out(prev*(1-i/8)+o*(i/8) if i<8 else o)
for pl in('moon','frost'):
    B=im(S+f'gB_{pl}.png');prev=last.astype(np.float32)
    for i in range(54): z=1+.05*i/54;b=label(cv2.warpAffine(B,cv2.getRotationMatrix2D((W/2,H*.55),0,z),(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE).astype(np.float32),'Versi baru',(250,96,92));out(prev*(1-i/8)+b*(i/8) if i<8 else b)
ff.stdin.close();ff.wait()
R=44100;mix=np.zeros((int(n/FPS*R)+R,2))
def rd(p): w=wave.open(p);return np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768
last_t={}
for j,(t,k) in enumerate(sorted(snd)):
    x=rd(O+'assets/ui_sounds/E/%s.wav'%(k if k in('press','menu','page','tab','card','guard','close') else 'press'));p=1+.05*np.sin(j*2.1);x=np.interp(np.arange(0,len(x)-1,p),np.arange(len(x)),x);a=int(t*R);x=x[:len(mix)-a];mix[a:a+len(x)]+=x[:,None]*.95
g=np.random.default_rng(4);f=np.fft.rfftfreq(len(mix),1/R);air=[np.fft.irfft(np.fft.rfft(g.standard_normal(len(mix)))*np.exp(-((np.log2(np.maximum(f,20)/420))/1.1)**2),len(mix)) for _ in(0,1)] # a little wind, or the pauses are dead
t=np.arange(len(mix))/R;air=np.stack(air,1);mix+=air/air.std()*.0045*(1+.5*np.sin(t*.7)*np.sin(t*.31+1))[:,None]
L=int(n/FPS*R);mix=np.tanh(mix[:L]);mix[-R//2:]*=np.linspace(1,0,R//2)[:,None]
w=wave.open(S+'reel_a.wav','wb');w.setparams((2,2,R,0,'NONE',''));w.writeframes((mix*32000).astype('<i2').tobytes());w.close()
subprocess.run(['ffmpeg','-y','-v','error','-i',S+'reel_v.mp4','-i',S+'reel_a.wav','-c:v','copy','-c:a','aac','-b:a','160k','-movflags','+faststart',O+'preview/ui-animasi.mp4'],check=True);print(n,'frames',round(n/FPS,1),'s')
