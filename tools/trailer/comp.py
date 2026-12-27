# plate + effects -> picture.  comp.py <shot> <w h of effects> [u]
import sys,os,glob;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from post import *
import shots
T='/tmp/claude-0/s/451803826324/scratchpad/tr/'
def fxload(p,w,h): return np.frombuffer(open(p,'rb').read(),np.float16).reshape(h,w,4)[::-1].astype(np.float32)
def merge(a,f,gain=1.5,floor=.0):
    H,W=a.shape[:2]
    if f.shape[:2]!=(H,W): f=cv2.resize(f,(W,H),interpolation=cv2.INTER_AREA if f.shape[1]>W else cv2.INTER_CUBIC)
    f=np.maximum(np.nan_to_num(f),0);al=np.clip(f[...,3:4],0,1);return a[...,:3]*(1-al)+np.minimum(f[...,:3],24)*gain
if __name__=='__main__':
    n,w,h=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]);SH=shots.S[n];kw=dict(SH.get('grade',{}))
    if len(sys.argv)>4: L=[(T+'out/%s.exr'%n,sorted(glob.glob(T+'fx/%s/*.bin'%n)),T+'out/%s_c.png'%n)]
