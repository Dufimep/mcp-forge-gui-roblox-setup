# EXR (linear) -> finished picture: bloom, light shafts, tone curve, grade, vignette
import OpenEXR,numpy as np,cv2
def load(p):
    c=OpenEXR.File(p).channels()
    a=c['RGBA'].pixels if 'RGBA' in c else c['RGB'].pixels if 'RGB' in c else np.stack([c[k].pixels for k in 'RGB'],-1)
    return a.astype(np.float32)
def curve(x): # filmic: soft shoulder, a little toe
    a,b,c,d,e=2.51,.03,2.43,.59,.14;x=np.maximum(x*.72,0);return np.clip((x*(a*x+b))/(x*(c*x+d)+e),0,1)
def shafts(b,xy,steps=24,length=.55,decay=.93):
    h,w=b.shape[:2];out=np.zeros_like(b);k=1.;tot=0
    for i in range(steps):
        s=1-length*i/steps;M=np.float32([[1/s if s else 1,0,xy[0]*w*(1-1/s)],[0,1/s,xy[1]*h*(1-1/s)]]);out+=cv2.warpAffine(b,M,(w,h),flags=cv2.INTER_LINEAR)*k;tot+=k;k*=decay
    return out/tot
def finish(a,size=(1920,804),bloom=.35,thr=1.,rays=None,ray=.0,expo=1.,sat=1.08,tint=(1,1,1),lift=(0,0,0),vig=.32,con=1.06):
    x=a[...,:3]*expo;h,w=x.shape[:2];sm=cv2.resize(x,(w//4,h//4),interpolation=cv2.INTER_AREA);l=sm.max(-1,keepdims=True);br=sm*np.clip((l-thr)/np.maximum(l,1e-4),0,1);br=np.minimum(br,12)
    g=sum(cv2.GaussianBlur(br,(0,0),s)*k for s,k in((3,.45),(10,.35),(34,.3)));g=cv2.resize(g,(w,h),interpolation=cv2.INTER_LINEAR);x=x+g*bloom*2
    if rays is not None and ray>0: r=shafts(np.minimum(sm*np.clip((l-.5)/np.maximum(l,1e-4),0,1),4),rays);r=cv2.GaussianBlur(r,(0,0),2);x=x+cv2.resize(r,(w,h))*ray
    x=curve(x);x=np.where(x<=.0031308,x*12.92,1.055*np.power(np.maximum(x,1e-6),1/2.4)-.055).astype(np.float32)
    if (w,h)!=size:
        x=np.clip(cv2.resize(x,size,interpolation=cv2.INTER_LANCZOS4 if size[0]>w else cv2.INTER_AREA),0,1)
        if size[0]>w: x=np.clip(x+(x-cv2.GaussianBlur(x,(0,0),1.1))*.45,0,1)
    y=(x*[.3,.59,.11]).sum(-1,keepdims=True);x=y+(x-y)*sat;x=x*np.float32(tint)+np.float32(lift)*(1-x);x=(x-.45)*con+.45
    H,W=x.shape[:2];yy,xx=np.mgrid[0:H,0:W].astype(np.float32);r=np.sqrt(((xx/W-.5)*1.05)**2+((yy/H-.5)*.8)**2)*2;x=x*(1-vig*np.clip(r-.35,0,1)**1.6)[...,None]
    return np.clip(x,0,1).astype(np.float32)
def save(p,x): cv2.imwrite(p,(np.clip(x,0,1)[...,::-1]*255+.5).astype(np.uint8))
