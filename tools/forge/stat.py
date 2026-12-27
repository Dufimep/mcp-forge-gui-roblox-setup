import sys,time,traceback;sys.path.insert(0,'.')
import soft,importlib;from core import *
T=[0,0,0,0]
for m in sys.argv[1].split(','):
    M=importlib.import_module(m)
    for i in (sys.argv[2].split(',') if len(sys.argv)>2 else (M.ALL if isinstance(M.ALL,dict) else M.ALL)):
        try:
            f=M.ALL[i]() if isinstance(M.ALL,dict) else M.build(i);a=len(f.groups());n0=len(f.J);t0=f.tris();soft.rig(f);g=f.groups();h=len({k[:4] for k in g});T[0]+=len(g);T[1]+=h;T[2]+=f.tris();T[3]+=1
            print(f"{f.name:12s} joints {n0}->{len(f.J)}  meshes {a}->{len(g)} (merged colours {h})  tris {t0}->{f.tris()}",' '.join(k for k in list(f.J)[n0:]))
        except Exception: print('!!',i,traceback.format_exc()[-700:])
print(T)
