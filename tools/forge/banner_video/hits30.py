import numpy as np,glob,json
TB='/tmp/claude-0/s/451803826324/scratchpad/tb/';o={}
for n,a,k in json.load(open(TB+'cut.json')):
    F=sorted(glob.glob(TB+'x/%s/*.bin'%n))
    if not F: continue
    e=[];ix=[int(f[-8:-4]) for f in F]
    for f in F: x=np.fromfile(f,np.float16).reshape(720,1280,4)[::10,::10,:3].astype(np.float32);e.append(float(np.minimum(np.nan_to_num(x),3).mean()))
    e=np.array(e);d=np.diff(e,prepend=e[0]*.5);th=max(.03,d.max()*.28);H=[]
    for i in np.argsort(-d):
        if d[i]<th or len(H)>5: break
        if all(abs(ix[i]-j)>4 for j,_ in H): H.append((ix[i],round(float(d[i]/d.max()),2)))
    o[n]=sorted(H);print(n,'mean %.2f'%e.mean(),o[n])
json.dump(o,open(TB+'hits.json','w'))
