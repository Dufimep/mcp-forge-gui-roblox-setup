# edit.py sheet <t,t,...> out.jpg | part <first frame> <last frame> out.mp4 : the cut
import sys,os,json,cv2,numpy as np,subprocess
T='/tmp/claude-0/s/451803826324/scratchpad/tr/';FPS=24
C6=json.load(open(T+'cut60.json'));SEQ=[[n,t,a0,a0+int(round((C6['cut'][i+1][0]-t)*24))] for i,(t,n,a0,_) in enumerate(C6['cut'][:-1])];HI=json.load(open(T+'hits.json'))
CUT=[(0,'M',0),(11,'c/astro',0),(16,'M',0),(46,'c/m1',0),(50,'c/m2',0),(53,'c/m3',0),(56.5,'c/m4',0),(58.5,'c/m5',0),(60,'c/w1',0),(63.5,'c/w2',0),(66,'c/w3',0),(68.5,'c/w4',0),(70.5,'c/w5',0),(73,'c/w6',0),(75.5,'c/w7',0),(77.5,'c/w8',0),(79.5,'c/w9',0)]+[(t,'c/'+n,a) for n,t,a,b in SEQ if n not in('k2',)]+[(110.5,'c/evo',0),(113.5,'c/k2',10),(119.5,'c/gods',0),(122,'F',0),(138.1,'F',0)]
CUT.sort(key=lambda x:x[0]);KICK=[]
for n,t,a,b in SEQ:
    for f,p in HI.get(n,[]):
        if a<=f<b: KICK.append((int(round(t*FPS))+f-a,p,n))
IMP=[k for k,p,n in KICK if n=='k2' and p>.8]
BIGK=[(int(x*FPS),p) for x,p in((10,1.),(12,.35),(13,.35),(14,.35),(15,.45),(40.5,.4),(41.1,.4),(41.7,.4),(42.3,.45),(42.9,.6))]
def rd(p):
    x=cv2.imread(p)
    if x is None: x=np.zeros((804,1920,3),np.uint8);cv2.putText(x,os.path.relpath(p,T),(60,420),0,1.4,(60,60,200),3);MISS.append(p)
    return x
MISS=[]
def base(i):
    t,n,a0,tl=[c for c in C6['cut'] if round(c[0]*FPS)<=i][-1];j=i-int(round(t*FPS))
    if n=='BLACK': return np.zeros((804,1920,3),np.uint8)
    if n=='FULL': return rd(T+'f/full/%05d.jpg'%(int(round(tl*FPS))+j))
    return rd(T+'c/%s/%04d.jpg'%(n,a0+j))
def kick(x,i): # the camera is struck: a short zoom, a shiver, colours pulled apart
    z=0;sh=0;ab=0
    for k,p in[(k,p) for k,p,_ in KICK]+BIGK:
        d=i-k
        if 0<=d<9: e=p*np.exp(-d*.42);z+=.055*e;sh+=11*e;ab+=5*e if d<4 else 0
    if z<.002: return x
    z=1+min(z,.10);sh=min(sh,16);M=np.float32([[z,0,960*(1-z)+sh*np.sin(i*2.9)],[0,z,402*(1-z)+sh*.7*np.cos(i*3.7)]]);y=cv2.warpAffine(x,M,(1920,804),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
    a=int(round(min(ab,6)))
    if a: y[:,a:,2]=y[:,:-a,2].copy();y[:,:-a,0]=y[:,a:,0].copy()
    return y
def impact(x,d): # the drawn frames of a great blow: ink, paper and one red
    g=cv2.GaussianBlur(cv2.cvtColor(x,cv2.COLOR_BGR2GRAY),(0,0),1.6).astype(np.float32);t=np.percentile(g,62);m=np.clip((g-t)/9+.5,0,1);m=m if d%2==0 else 1-m;yy,xx=np.mgrid[0:804,0:1920].astype(np.float32);an=np.arctan2(yy-402,xx-960);r=np.hypot(yy-402,xx-960);l=(np.sin(an*61+d*2)+np.sin(an*97+d))*.5;ln=np.clip((l-.55)*8,0,1)*np.clip((r-430)/220,0,1);m=np.abs(m-ln);ink=np.float32([12,8,14]);pap=np.float32([238,246,252]) if d%2==0 else np.float32([52,34,224]);return (ink*(1-m[...,None])+pap*m[...,None]).astype(np.uint8)
def frame(i):
    x=base(i)
    for k in IMP:
        if 0<=i-k<4: x=impact(base(min(i+2,k+3)),(i-k)//2)
    x=kick(x,i);y=np.zeros((1080,1920,3),np.uint8);y[138:942]=x;p=T+'f/over60/%05d.png'%i
    if os.path.exists(p): o=cv2.imread(p,-1).astype(np.float32);a=o[...,3:]/255;y=(y*(1-a)+o[...,:3]*a+.5).clip(0,255).astype(np.uint8)
    return y
if sys.argv[1]=='sheet':
    I=[]
    for t in sys.argv[2].split(','): a=cv2.resize(frame(int(round(float(t)*FPS))),(640,360),interpolation=cv2.INTER_AREA);cv2.putText(a,t,(6,18),0,.55,(0,255,255),1);I.append(a)
    while len(I)%3: I.append(I[0]*0)
    cv2.imwrite(sys.argv[3],np.vstack([np.hstack(I[i:i+3]) for i in range(0,len(I),3)]),[1,88])
else:
    a,b,o=int(sys.argv[2]),int(sys.argv[3]),sys.argv[4];cv2.setNumThreads(1);P=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgr24','-s','1920x1080','-r',str(FPS),'-i','-','-vf','scale=out_color_matrix=bt709:out_range=tv,format=yuv420p','-c:v','libx264','-preset',os.environ.get('PRE','medium'),'-crf',os.environ.get('CRF','17'),'-tune','animation','-g','48','-threads','2','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-color_range','tv',o],stdin=subprocess.PIPE)
    for i in range(a,b): P.stdin.write((frame(i)*min(1,max(0,(1428-i)/20))).astype(np.uint8).tobytes())
    P.stdin.close();P.wait();print(o,b-a,'missing',len(set(MISS)),sorted(set(MISS))[:3])
