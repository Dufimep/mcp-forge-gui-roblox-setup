import sys,json;sys.path.insert(0,'.')
import view,soft,salv as C
# see3.py out ids angles cols size [head]
figs=[]
for i in sys.argv[2].split(','):
    f=(C.ALL.get(i) or C.PROPS.get(i))();f.bake(rays=10);C.even(f);print(i,f.tris(),len(f.groups()))
    if len(sys.argv)>6:
        import numpy as np
        top=f.J['Head'][0][1]
        f.P=[q for q in f.P if q['p'].V[:,1].max()>top-float(sys.argv[6]) and q['j']!='Hand' and not q['j'].startswith('Fore')]
        for q in f.P:
            p=q['p'];keep=[i for i,F in enumerate(p.F) if max(p.V[list(F)][:,1])>top-float(sys.argv[6])];p.F=[p.F[i] for i in keep];p.K=np.array([p.K[i] for i in keep]) if len(p.K)==len(p.F) or True else p.K
        f.P=[q for q in f.P if q['p'].F]
    figs.append(f)
w,h=(int(x) for x in sys.argv[5].split('x'));view.shot(figs,sys.argv[1],angles=tuple(int(a) for a in sys.argv[3].split(',')),size=(w,h),samples=8,cols=int(sys.argv[4]),gap=float(__import__('os').environ.get('GAP','1.12')))
