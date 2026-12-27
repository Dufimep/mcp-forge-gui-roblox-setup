"""The shade of leaves on the ground: soft clumps with light coming through, white with alpha, 512."""
import numpy as np,cv2;r=np.random.default_rng(8);N=1024;a=np.zeros((N,N),np.float32)
for c in range(46): # clumps on boughs
    t=r.uniform(0,6.28);d=390*np.sqrt(r.random());x,y=512+np.cos(t)*d,512+np.sin(t)*d;q=r.uniform(0,6.28)
    for i in range(26):
        u=r.normal(0,46);v=r.normal(0,30);p=(int(x+u*np.cos(q)-v*np.sin(q)),int(y+u*np.sin(q)+v*np.cos(q)));cv2.ellipse(a,p,(int(r.uniform(16,34)),int(r.uniform(6,12))),float(np.degrees(q)+r.uniform(-70,70)),0,360,1,-1,cv2.LINE_AA)
a=cv2.GaussianBlur(a,(0,0),5);y,x=np.mgrid[:N,:N];d=np.hypot(x-511.5,y-511.5)/512;a*=np.clip((1-d)/.22,0,1);a=cv2.resize(a,(512,512),interpolation=cv2.INTER_AREA)
cv2.imwrite('/home/user/guardian-rising/assets/sprites/vfx_shade.png',np.dstack([np.full((512,512,3),255,np.uint8),(a*255).astype(np.uint8)]))
