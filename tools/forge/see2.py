import sys,time,json;sys.path.insert(0,'.')
import view,soft,caldrith as C,varekh as K
# see2.py out ids angles cols size [pose json file]
ids=sys.argv[2].split(',');ang=tuple(int(a) for a in sys.argv[3].split(','));figs=[]
A=json.load(open(sys.argv[6])) if len(sys.argv)>6 else None
for i in ids:
    f=(C.ALL.get(i) or C.PROPS.get(i) or K.ALL.get(i))();f.bake();(C.even(f) if i in C.ALL or i.startswith('tidecape') else 0);print(i,f.tris(),len(f.groups()))
    if A: f=soft.posed(f,A)
    figs.append(f)
w,h=(int(x) for x in sys.argv[5].split('x'));view.shot(figs,sys.argv[1],angles=ang,size=(w,h),samples=8,cols=int(sys.argv[4]))
