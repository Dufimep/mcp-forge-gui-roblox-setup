# the edit: film.py [a:b] [still list] -> film.mp4.  Few words that say what the player does, the logo at the end
import sys,json,os,subprocess,cv2,numpy as np
from concurrent.futures import ProcessPoolExecutor
S='/tmp/claude-0/s/451803826324/scratchpad/';TB=S+'tb/';sys.path.insert(0,S+'pg');sys.path.insert(0,TB);import mix
cv2.setNumThreads(1)
def lib():
    src=open(S+'pg/post2.py').read();i=src.index('def words');ns={};exec("import cv2,numpy as np\nfrom PIL import Image,ImageDraw,ImageFont\nF='%sttl/font/'\n"%S+src[i:src.index('def embers')],ns);return ns
L=json.load(open(TB+'cut.json'));H=json.load(open(TB+'hits.json')) if os.path.exists(TB+'hits.json') else {}
TL=[];ST={};KICK=[]
for n,a,k in L:
    ST[n]=len(TL)
    for f,p in H.get(n,[]):
        if a<=f<a+k: KICK.append((len(TL)+f-a,p))
    TL+=[(n,a+i) for i in range(k)]
N=len(TL);W,Hh=1920,1080
CAP=[('hub',2,33,'Earn Chi every second'),('f1',2,58,'Travel through fifteen realms'),('g1',3,57,'Your guardian fights beside you'),('g4',4,45,'Charge up its ultimate'),('g6',3,81,'Learn techniques of seven elements'),('b1',3,93,'Bond with spirit beasts'),('s1',3,33,'Call a giant summon'),('p3',3,69,'Fight bosses with your party'),('d1',3,45,'Duel other players')]
NS=lib();_c={}
def cap(t):
    if t not in _c:
        s=58;_c[t]=NS['words'](W,170,[(t.upper(),s,W//2,85,'Cinzel.ttf',((1,1,1),(1.,.90,.66)),5)]).astype(np.float32)
    return _c[t]
def over(b,o,al,x=0,y=0):
    h,w=o.shape[:2];r=b[y:y+h,x:x+w];a=o[...,3:]*al;b[y:y+h,x:x+w]=r*(1-a)+o[...,:3]*a
def frame(i):
    n,f=TL[i];b=mix.one(n,f,1280,720).astype(np.float32)/255
    # a short camera shake and push on the blows
    e=sum(p*np.exp(-(i-k)/2.6) for k,p in KICK if 0<=i-k<12);r=np.random.default_rng(i);z=1.012+.022*e;dx,dy=r.uniform(-1,1,2)*9*e
    M=np.float32([[z,0,W/2*(1-z)+dx],[0,z,Hh/2*(1-z)+dy]]);b=cv2.warpAffine(b,M,(W,Hh),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
    b=np.clip((b-.5)*1.05+.5+.004,0,1);g=b.mean(-1,keepdims=True);b=g+(b-g)*1.05
    v=1-.16*np.clip((np.hypot(*(np.mgrid[0:Hh,0:W][::-1]/np.float32([W,Hh])[:,None,None]-.5))-.38)/.34,0,1)**2;b=b*v[...,None]
    for sh,a,z1,t in CAP:
        s=ST[sh]+a;q=i-s;d=z1-a
        if 0<=q<=d: al=min(1,(q+1)/5,(d-q+1)/5);sh_=np.clip((np.arange(Hh)-820)/200,0,1)[:,None,None]*.42*al;b=b*(1-sh_);over(b,cap(t),al,0,868+int(8*(1-min(1,(q+1)/6))**2*3))
    if n=='end':
        q=i-ST['end'];u=min(1,(q+1)/7);k=1+.10*(1-u)**3+.0004*q;lg=cv2.imread(S+'ttl/logo_two_gold.png',-1)[...,[2,1,0,3]].astype(np.float32)/255;w=int(1240*k)//2*2;h=int(w*660/1800)//2*2;lg=cv2.resize(lg,(w,h),interpolation=cv2.INTER_AREA)
        yy,xx=np.mgrid[0:Hh,0:W].astype(np.float32);d=np.exp(-(((xx-W/2)/820)**2+((yy-390)/330)**2)**1.3)[...,None];b=b*(1-.62*d*u);over(b,lg,u,(W-w)//2,390-h//2)
        fl=np.exp(-q/3.2)*.85;b=b+(1-b)*fl
        if N-i<=14: b=b*((N-1-i)/14)
    elif i<0: pass
    if i==ST['g1']: b=b+(1-b)*.55
    elif i==ST['g1']+1: b=b+(1-b)*.25
    return (np.clip(b,0,1)*255+.5).astype(np.uint8)
if __name__=='__main__':
    if len(sys.argv)>2: cv2.imwrite(TB+'still.jpg',np.vstack([np.hstack([cv2.resize(frame(int(j))[...,::-1],(800,450),interpolation=cv2.INTER_AREA) for j in r.split(',')]) for r in sys.argv[2].split('/')]),[1,90]);sys.exit()
    a,b=map(int,(sys.argv[1] if len(sys.argv)>1 else '0:%d'%N).split(':'));b=min(b,N)
    p=subprocess.Popen(['ffmpeg','-y','-v','error','-f','rawvideo','-pix_fmt','rgb24','-s','1920x1080','-r','24','-i','-','-c:v','libx264','-preset','medium','-crf','15','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-vf','scale=out_color_matrix=bt709:out_range=tv',TB+'part_%04d.mp4'%a],stdin=subprocess.PIPE)
    for i in range(a,b): p.stdin.write(frame(i).tobytes())
    p.stdin.close();p.wait();print(a,b,'ok')
