# bakes the three sculpted guardians once: figs.py <id>
import sys,pickle,os;F='/home/user/guardian-rising/tools/forge';sys.path.insert(0,F);os.chdir(F)
import soft,salv,caldrith,varekh
i=sys.argv[1];m={'s':salv,'c':caldrith,'v':varekh}[i[0]];f=m.ALL[i]();f.bake(rays=14)
if hasattr(m,'even'): m.even(f)
pickle.dump(f,open('/tmp/claude-0/s/451803826324/scratchpad/rel/%s.pkl'%i,'wb'));print(i,f.tris(),len(f.P),{(q.get('mat'),q['p'].mat) for q in f.P},f.P[0].keys())
