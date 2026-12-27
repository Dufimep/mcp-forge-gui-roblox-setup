import sys,time;sys.path.insert(0,'.')
from core import *;from kit import *;from weapons import *;import view,guardians
ids=sys.argv[2].split(',');t=time.time();figs=[guardians.build(i) for i in ids]
for f in figs: f.bake()
print({f.name:(f.tris(),len(f.groups())) for f in figs},round(time.time()-t,1))
if len(sys.argv)>3 and sys.argv[3]=='head':
    for f in figs: f.P=[q for q in f.P if q['j'] in('Head',)]
view.shot(figs,sys.argv[1],angles=tuple(int(a) for a in (sys.argv[4] if len(sys.argv)>4 else '24,205').split(',')),size=(360,470) if len(figs)>2 else (520,640),samples=10,height=None,cols=int(sys.argv[5]) if len(sys.argv)>5 else None);print(round(time.time()-t,1))
