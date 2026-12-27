import sys,glob;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from post import *
out,c,wd=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]);F=sys.argv[4:];I=[]
for f in F:
    if f.endswith('exr'): a=load(f);x=finish(a,(wd,wd*a.shape[0]//a.shape[1]))
    else: x=cv2.imread(f)[...,::-1].astype(np.float32)/255;x=cv2.resize(x,(wd,wd*x.shape[0]//x.shape[1]),interpolation=cv2.INTER_AREA)
    x=np.ascontiguousarray((x*255).astype(np.uint8));cv2.putText(x,f.split('/')[-1][:-4],(6,16),0,.45,(255,255,0),1);I.append(x.astype(np.float32)/255)
h=I[0].shape[0];s=np.zeros((h*-(-len(I)//c),wd*c,3),np.float32)
for i,x in enumerate(I): s[i//c*h:i//c*h+x.shape[0],i%c*wd:i%c*wd+wd]=x[:h]
save(out,s)
