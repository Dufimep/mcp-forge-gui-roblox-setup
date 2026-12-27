import sys;from comp import *
w,h,k=[int(x) for x in sys.argv[1:4]];R=[]
for n in sys.argv[4:]:
    r=[]
    for i in range(k):
        a=load(T+'out/st/%s_%d.exr'%(n,i));f=fxload(T+'out/st/%s_%d.bin'%(n,i),w,h);x=(finish(merge(a,f),(w,h),**shots.S[n].get('grade',{}))*255).astype(np.uint8);x=np.ascontiguousarray(x);cv2.putText(x,n+' %d'%i,(6,14),0,.4,(255,255,0),1);r.append(x)
    R.append(np.hstack(r))
save(T+'out/strip_%s.png'%sys.argv[4],np.vstack(R).astype(np.float32)/255)
