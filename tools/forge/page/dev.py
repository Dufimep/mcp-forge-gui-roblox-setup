# develops the picture: tone, light spilling over its own edges; keeps the clear background
import sys,os;os.environ['OPENCV_IO_ENABLE_OPENEXR']='1'
import cv2,numpy as np,OpenEXR
def load(p):
    ch=OpenEXR.File(p).channels()
    if 'RGBA' in ch: return np.asarray(ch['RGBA'].pixels).astype('f4')
    return np.dstack([np.asarray(ch[k].pixels).astype('f4') for k in 'RGBA'])
from PIL import Image
i=load(sys.argv[1]);a=np.clip(i[...,3],0,1);c=i[...,:3]  # premultiplied, linear
n=c.shape[0];b=np.maximum(c-1.0,0)*np.array([1,.8,.55],'f4');g=sum(cv2.GaussianBlur(b,(0,0),n*k)*w for k,w in((.003,.5),(.012,.3),(.04,.17)))
u=c/np.maximum(a,1e-3)[...,None];u=np.clip(u,0,8);t=1-np.exp(-u*1.25);t=t**(1/2.2);h=np.clip((u.max(-1,keepdims=True)-1.3)/3.5,0,1);red=np.clip((u[...,:1]-u[...,1:2]*3)*9,0,1);t=t*(1-h*(1-red)*.75)+np.array([1,.93,.66],'f4')*h*(1-red)*.75;l=t.mean(-1,keepdims=True);t=np.clip(l+(t-l)*1.2,0,1);t=np.clip((t-.5)*1.22+.47,0,1)
n2=c.shape[1];Y,X=np.mgrid[:n,:n2]/np.array([n-1,n2-1]).reshape(2,1,1);e=np.minimum.reduce([X,1-X,Y,1-Y]);e=np.clip(e/.09,0,1);e=(e*e*(3-2*e))[...,None];gl=(1-np.exp(-g*1.4))**(1/1.9)*e;ga=gl.max(-1);A=1-(1-a)*(1-ga);C=(t*a[...,None]+gl*(1-a[...,None]*t))/np.maximum(A,1e-3)[...,None]
o=np.dstack([np.clip(C,0,1),A]);Image.fromarray((o*255+.5).astype('uint8')).save(sys.argv[2])
