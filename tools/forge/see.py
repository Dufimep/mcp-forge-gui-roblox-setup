import sys,time,importlib,traceback;sys.path.insert(0,'.')
import view
mod=importlib.import_module(sys.argv[1]);ids=sys.argv[3].split(',');ang=tuple(int(a) for a in (sys.argv[4] if len(sys.argv)>4 else '32').split(','));t=time.time();figs=[]
for i in ids:
    try: f=mod.ALL[i]() if isinstance(mod.ALL,dict) else mod.build(i);f.bake();figs.append(f)
    except Exception: print('!!',i,traceback.format_exc()[-600:])
print({f.name:(f.tris(),len(f.groups())) for f in figs},round(time.time()-t,1))
w,h=(int(x) for x in (sys.argv[6] if len(sys.argv)>6 else '440x400').split('x'));view.shot(figs,sys.argv[2],angles=ang,size=(w,h),samples=10,cols=int(sys.argv[5]) if len(sys.argv)>5 else None);print(round(time.time()-t,1))
