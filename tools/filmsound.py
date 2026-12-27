"""filmsound.py <film dir> <from> <seconds> <out.wav>: the sounds a film asked for (c.json: sounds), mixed from the game's own two sound files.
A line that is spoken (vo_...) pushes the rest back, as Client.Sound does. What the game takes from Roblox's library is not on this machine and is left out."""
import sys,json,re,os,subprocess,numpy as np
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));d,t0,L,out=sys.argv[1],float(sys.argv[2]),float(sys.argv[3]),sys.argv[4];SR=44100
C,LEAD={},{}
for lua,ogg in (('SoundPack','GuardianRisingAudio.ogg'),('SoundPack2','GuardianRisingAudio2.ogg')):
    s=open(R+'/src/ReplicatedStorage/Shared/%s.luau'%lua).read();x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',R+'/'+ogg,'-ar',str(SR),'-ac','2','-f','f32le','-'],capture_output=True,check=True).stdout,np.float32).reshape(-1,2)
    if 'lead = {' in s: LEAD.update({k:float(v) for k,v in re.findall(r'(\w+) = ([\d.]+)',s.split('lead = {')[1])})
    for m in re.finditer(r'^\t(\w+) = \{ ([\d.]+), ([\d.]+)',s,re.M):
        y=x[int(float(m[2])*SR):int((float(m[2])+float(m[3]))*SR)];k=m[1]
        if k in LEAD and not k.startswith('vo_'): c=int(LEAD[k]*SR);C[k+'_in']=y[:c+int(.03*SR)];y=y[c:]
        C[k]=y
o=np.zeros((int((L+4)*SR),2),np.float32);say=o.copy();talk=np.ones(len(o));miss=set();n=0;last={}
J=json.load(open(d+'/c.json')).get('sounds',[])
GAP=dict(click=.04,slam=.05,swing=.04,hit=.05,crit=.06)
for t,name,p,v,sec in J:
    vo=name.startswith('vo_')
    if name not in C: miss.add(name);continue
    if t-last.get(name,-9)<GAP.get(name,.05): continue
    last[name]=t;x=C[name];p=min(2.2,max(.4,p));i=np.arange(0,len(x)-1,p);y=np.stack([np.interp(i,np.arange(len(x)),x[:,c]) for c in (0,1)],1)*v
    if sec and not vo: y=y[:int(sec*SR)]
    f=min(len(y),int(.03*SR));y[len(y)-f:]*=np.linspace(1,0,f)[:,None];s=int((t-t0)*SR)
    if vo: a=max(0,s+int(LEAD.get(name,0)*SR));talk[a:max(a,s+int(sec*SR))]=.25
    if s<0: y=y[-s:];s=0
    y=y[:max(0,len(o)-s)];(say if vo else o)[s:s+len(y)]+=y;n+=1
k=int(.09*SR);talk=np.convolve(np.pad(talk,k,mode='edge'),np.ones(2*k+1)/(2*k+1),'valid')
o=(o*talk[:,None]*.95+say*1.05)[:int(L*SR)];g=np.abs(o).max() or 1
o=np.tanh(o*1.1)*.92;f=int(.12*SR);o[-f:]*=np.linspace(1,0,f)[:,None]
subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','2','-i','-',out],input=o.astype(np.float32).tobytes(),check=True)
print(os.path.basename(d.rstrip('/')),n,'sounds, peak %.2f'%g,'not known: '+' '.join(sorted(miss)) if miss else '')
