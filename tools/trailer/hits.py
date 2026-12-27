import numpy as np,glob,json
T='/tmp/claude-0/s/451803826324/scratchpad/tr/';o={}
for n in 'g1 g2 g3 g4 g5 g6 g7 g8 b1 b2 b3 s1 p2 p3 p4 p5 k1 k2 k3 k4 d1'.split():
    e=[]
    for f in sorted(glob.glob(T+'fx/%s/*.bin'%n)):
        a=np.fromfile(f,np.float16).reshape(502,1200,4)[::8,::8,:3].astype(np.float32);e.append(float(np.minimum(np.nan_to_num(a),3).mean()))
    e=np.array(e);d=np.diff(e,prepend=e[0]);th=max(.03,d.max()*.28);H=[]
    for i in np.argsort(-d):
        if d[i]<th or len(H)>(14 if n=='k2' else 5): break
        if all(abs(i-j)>4 for j,_ in H): H.append((int(i),round(float(d[i]/d.max()),2)))
    o[n]=sorted(H);print(n,len(e),'mean %.2f'%e.mean(),o[n])
json.dump(o,open(T+'hits.json','w'))
