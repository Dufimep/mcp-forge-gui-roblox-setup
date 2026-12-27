import sys;sys.argv=['x'];exec(open('/tmp/claude-0/s/451803826324/scratchpad/tr/comp2.py').read().split("for n in sys.argv[1:]:")[0])
F=sorted(glob.glob(T+'f/m4/*.exr'));tot=48;P={}
def pic(i):
    if i not in P: P[i]=finish(load(F[i]),**GR['m4'])
    return P[i]
R=[]
for i in(22,23,24):
    p=i/(tot-1)*(len(F)-1);a=int(p);u=p-a;A,B=pic(a),pic(a+1)
    # the movement comes from a pair with the same light: before the eyes open, or after
    f1=flow(pic(7),pic(8));f2=flow(pic(12),pic(13));k=(a-7)/5;f=cv2.GaussianBlur(f1*(1-k)+f2*k,(0,0),25)
    x=np.clip(warp(A,f,-u)*(1-u)+warp(B,-f,-(1-u))*u,0,1);out('m4',i,x);print(i,a,round(u,2),'move',np.abs(f).mean().round(2))
I=[cv2.resize(cv2.imread(T+'c/m4/%04d.jpg'%i)[150:750,250:1700],(960,398),interpolation=cv2.INTER_AREA) for i in(17,18,19,20,21,22)]
cv2.imwrite(T+'out/s2.jpg',np.vstack([np.hstack(I[i:i+2]) for i in(0,2,4)]),[1,92])
