import json,sys
# takes the warning marks off the floor
p=sys.argv[1];d=json.load(open(p));n=0
def flat(q): a=sorted(q['s']);return a[0]<.9 and a[2]>5 and not q['h'].startswith('Mesh') and q['c'][1]<2.6 and not q.get('n')
for F in d['frames']:
    for k in('parts','who'):
        if isinstance(F[k],list): m=len(F[k]);F[k]=[q for q in F[k] if not flat(q)];n+=m-len(F[k])
    if isinstance(F['guis'],list): m=len(F['guis']);F['guis']=[g for g in F['guis'] if not (g['top'] and g['s'][0]>9 and g['c'][1]<4)];n+=m-len(F['guis'])
json.dump(d,open(p,'w'));print('taken off',n)
