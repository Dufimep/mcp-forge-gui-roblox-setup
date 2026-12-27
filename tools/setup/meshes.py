# every mesh of the models (scratch m3/out) as view/mesh/<id>.json, the way tools/forge/pack.py writes them, for the screen pictures
import glob,json,os
S='/tmp/claude-0/s/451803826324/scratchpad/'; M=json.load(open('/home/user/guardian-rising/tools/forge/manifest.json'))
R=lambda l:[round(x,3) for x in l]; os.makedirs(S+'view/mesh',exist_ok=True); n=0
for p in glob.glob(S+'m3/out/*.json'):
    for m in json.load(open(p))['meshes']:
        json.dump(dict(s=[max(.001,x) for x in R(m['size'])],v=m['v'],f=m['f']),open(f"{S}view/mesh/{M.get(m['key']) or 'k'+m['key']}.json",'w'),separators=(',',':')); n+=1
print('meshes',n)
