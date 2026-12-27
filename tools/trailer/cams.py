import sys,json;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
import shots
n=sys.argv[1];SH=shots.S[n];R=json.load(open('/tmp/claude-0/s/451803826324/scratchpad/tr/rec/%s.json'%SH.get('rec',n)))
print(json.dumps(dict(rec=SH.get('rec',n),floor=shots.GROUND,nofloor=bool(SH.get('bare')),cams=[shots.camera(n,R,i) for i in range(len(R['frames']))])))
