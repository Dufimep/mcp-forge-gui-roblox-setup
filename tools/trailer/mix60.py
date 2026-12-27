import json,re
T='/tmp/claude-0/s/451803826324/scratchpad/tr/'
src=open(T+'mix.py').read();A0,B0=src.split('# the voice\n');A0=A0.replace("sf.write(D+'music.wav'","0 and sf.write(D+'music.wav'")
exec(A0)
C=json.load(open(T+'cut60.json'));LONGMUS=mus.copy();sfx=rd('sfx.wav')*auto([(0,-3),(24,-5),(31,-5),(39.9,-4),(40,-5),(46,-3),(59.9,-3),(60,-4),(81.9,-5),(82,-6.5),(108,-6),(121.9,-5),(127.9,-4),(128,-3.5),(138,-3)])
N=int(C['len']*SR);t=np.arange(N)/SR
def lay(out,x,at,a,b,fi,fo,tail,pre=0.):
    i0=int((a-pre)*SR);i1=int(b*SR);e=int(tail*SR);s=x[i0:i1+e].copy();n=len(s);g=np.ones(n);k=int(fi*SR)
    if k: g[:k]=np.sin(np.linspace(0,np.pi/2,k))
    k=n-(i1-i0) if e else 0
    if k: g[-k:]*=np.cos(np.linspace(0,np.pi/2,k))**2*10**(-4/20*np.linspace(0,1,k))
    k=int(fo*SR)
    if k: g[-k:]*=np.linspace(1,0,k)
    j=int(round((at-pre)*SR));s=s*g[:,None];q=max(0,-j);s=s[q:];j=max(0,j);s=s[:N-j];out[j:j+len(s)]+=s
mus=np.zeros((N,2));sx0=np.zeros((N,2))
for at,a,b,fi,tail in((0,50,66,.25,.16),(16,82,104,.004,.16),(38,108,119.5,.004,0),(50,128,137.5,.0,0)): lay(mus,LONGMUS,at,a,b,fi,.1 if b==119.5 else 0,tail,.004 if at in(16,38,50) else 0)
L=C['cut']
for i,(at,n,_,tl) in enumerate(L):
    if n=='BLACK': continue
    end=L[i+1][0] if i+1<len(L) else C['len'];lay(sx0,sfx,at,tl,min(137.9,tl+end-at),.03 if at not in(0,10,16,38,50) else .0,.0,0 if n=='k2' else .35,.02 if at else 0)
sx0*=(1-(1-10**(-34/20))*np.clip((t-49.5)/.10,0,1)*np.clip((49.99-t)/.006,0,1))[:,None]
fade=np.clip((C['len']-t)/1.6,0,1)[:,None]
B1=re.sub(r"\nVO=\[.*?\]\n","\nVO=[(.35,37.62,39.61),(7,40.54,42.39),(12.2,43.45,46.05),(29.15,50.66,51.77),(39,52.70,55.04),(44.95,55.73,57.58),(52,58.51,60.37)]\n",B0,count=1)
B1=re.sub(r"\nsx=\(rd.*?;V=V\*1\.22\n","\nsx=sx0;V=V*1.22\n",B1,count=1);B1=B1.split("Q=[(0,8)")[0].split("if len(sys.argv)>1: sf.write")[0]
exec(B1)
f=limit(out*.86*fade,.82);sf.write(T+'snd/final60.wav',f,SR,subtype='PCM_16')
lv=[20*np.log10(np.sqrt((f[k*SR:(k+1)*SR]**2).mean())+1e-9) for k in range(59)];print(' '.join('%d'%x for x in lv))
e=np.abs(f).max(1)
for at in(10,16,38,50): print(at,'before %.2f after %.2f'%(e[int((at-.12)*SR):int((at-.02)*SR)].max(),e[int(at*SR):int((at+.15)*SR)].max()))
d=np.abs(np.diff(f,axis=0)).max(1);print('largest step',d.max().round(3),'at',(d.argmax()/SR).round(3))
