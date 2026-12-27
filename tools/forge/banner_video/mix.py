# island picture + the game's effects -> frame.  mix.py <shot> <w h of effects> <out dir or sheet> [i,i,...]
import sys,os,glob,cv2,numpy as np
TB='/tmp/claude-0/s/451803826324/scratchpad/tb/'
def lin(x): return np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
def enc(x): return np.where(x<=.0031308,x*12.92,1.055*np.power(np.maximum(x,1e-6),1/2.4)-.055)
def one(n,i,w,h,gain=1.15,bloom=.30):
    p=cv2.imread(TB+'p/%s/%04d.jpg'%(n,i))[...,::-1].astype(np.float32)/255;x=lin(p);q=TB+'x/%s/%04d.bin'%(n,i)
    if os.path.exists(q):
        f=np.frombuffer(open(q,'rb').read(),np.float16).reshape(h,w,4)[::-1].astype(np.float32);H,W=x.shape[:2]
        if (W,H)!=(w,h): f=cv2.resize(f,(W,H),interpolation=cv2.INTER_CUBIC if W>w else cv2.INTER_AREA)
        f=np.maximum(np.nan_to_num(f),0);a=np.clip(f[...,3:4],0,1);e=np.minimum(f[...,:3],16)*gain;k=cv2.resize(e,(W//4,H//4),interpolation=cv2.INTER_AREA);k=np.minimum(np.maximum(k-.55,0),6);g=cv2.GaussianBlur(k,(0,0),W/420)*.5+cv2.GaussianBlur(k,(0,0),W/130)*.3
        x=x*(1-a)+e+cv2.resize(g,(W,H))*bloom*2
    l=x.max(-1,keepdims=True);t=np.where(l>.72,.72+.28*(1-np.exp(-(l-.72)/.55)),l);x=x*(t/np.maximum(l,1e-4));over=np.clip((l-1.1)/5,0,.75);x=x*(1-over)+t*over
    return (np.clip(enc(x),0,1)*255+.5).astype(np.uint8)
if __name__=='__main__':
    w,h=int(sys.argv[2]),int(sys.argv[3]);n=sys.argv[1]
    cv2.imwrite(sys.argv[4],np.hstack([one(n,int(i),w,h)[...,::-1] for i in sys.argv[5].split(',')]),[1,90])
