import sys;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from lib import *
if sys.argv[1]=='1': s=scene()
hs=[p['h'] for p in data()['map'] if p['h'].startswith('Mesh:')][:3]
if sys.argv[1]=='1' and sys.argv[2]=='1': setfog((1,1,1),.01)
for h in hs:
    d=json.load(open(S+'view/mesh/'+h[5:]+'.json'));print(h,len(d['v']),len(d['f']),d['s'],max(d['f']) if not isinstance(d['f'][0],list) else 'nested',flush=True);mesh(h);print('ok',flush=True)
