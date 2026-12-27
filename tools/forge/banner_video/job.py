# job.py <shot...>: where a recorded fight stands on its island and what the camera does -> tb/j/<shot>.json
import sys,json,math,os,numpy as np
S='/tmp/claude-0/s/451803826324/scratchpad/';sys.path.insert(0,S+'tr');sys.path.insert(0,S+'tb');import shots
WF={n:f for f,ns in dict(hub='hub bamboo storm ember',blood='blood celestial dune frost',abyss='abyss grave void iron',moon='moon astral fungal prism').items() for n in ns.split()};_w={}
def world(n):
    if n not in _w: _w[n]=next(f for f in json.load(open(S+'tb/w/%s.json'%WF[n]))['frames'] if f['name']==n)
    return _w[n]
def floor(F):
    c=F['at'];q=[d for d in F['decals'] if math.hypot(d['c'][0]-c[0],d['c'][2]-c[2])<6 and d['s'][0]>20];return max(d['c'][1] for d in q) if q else c[1]
def T(x,y,z): M=np.eye(4);M[:3,3]=x,y,z;return M
def ry(a): c,s=math.cos(a),math.sin(a);return np.array([[c,0,s,0],[0,1,0,0],[-s,0,c,0],[0,0,0,1.]])
TW=dict(b2=dict(cam=((22,11,27),(27,13,24),(6,9.5,2),(8,10.5,2)),fov=58),g4=dict(turn=180,cam=((27,3.4,-17),(31,7,-20),(4,12,0),(7,17,0)),fov=66),g8=dict(fill=1.5),g3=dict(fill=1.4),p4=dict(fill=1.5),g7=dict(fill=1.5),d1=dict(turn=0,realm='storm',cam=((13,3.2,42),(13,3.6,36),(13,9,0),(13,9.5,0)),fov=56),g6=dict(fill=1.3),g2=dict(fill=1.2),p3=dict(fill=1.2))
def fight(name,realm=None,off=0,rec=None):
    tw=TW.get(name,{});realm=realm or tw.get('realm')
    if 'cam' in TW.get(name,{}): shots.S[name].update(cam=TW[name]['cam'],fov=TW[name].get('fov',54))
    SH=shots.S[name];realm=realm or SH['realm'];F=world(realm);c,d=F['at'],F['dir'];gy=floor(F);R=json.load(open(S+'tb/rec/%s.json'%(rec or name)));m=R['frames'][0]['me'];rd=R['dir'];yaw=math.atan2(d[0],d[2])-math.atan2(rd[0],rd[2])+math.radians(tw.get('turn',0));at=[c[k]+d[k]*off for k in range(3)]
    W=T(at[0],gy,at[2])@ry(yaw)@T(-m[0],-shots.GROUND,-m[2]);cams=[]
    for i in range(len(R['frames'])): C,fov=shots.camera(name,R,i);cams.append([C,fov])
    mid=(W@np.array([*m,1]))[:3].tolist();return dict(name=name,world=realm,file=WF[realm],rec=rec or name,W=W.flatten().tolist(),cams=cams,opt=dict(mid=mid,shade=70,fill=tw.get('fill',.95)))
FLY=dict( # over the islands: world, seconds, lens, eye(u) and target(u) as (along the road, up, to the side)
 hub=('hub',1.5,62,lambda u:(-84+26*u,7.5+1.5*u,-20+9*u),lambda u:(0,17+2*u,2)),
 f1=('frost',.8334,58,lambda u:(-62+14*u,17+4*u,-15+5*u),lambda u:(60,14+3*u,4)),
 f2=('astral',.8334,58,lambda u:(-60+14*u,15+5*u,14-5*u),lambda u:(60,20+3*u,-4)),
 f3=('blood',.8334,58,lambda u:(-62+14*u,16+4*u,-14+5*u),lambda u:(60,16+3*u,6)),
 f4=('abyss',.8334,58,lambda u:(-60+14*u,15+4*u,14-5*u),lambda u:(60,14+3*u,-4)),
 end=('hub',5,56,lambda u:(-150+10*u,64+4*u,-60+10*u),lambda u:(0,52+6*u,10)))
def fly(k):
    n,sec,fov,ey,tg=FLY[k];F=world(n);c,d=(F['at'],F['dir']) if F.get('at') else ([0,4,0],[0,0,-1]);r=[-d[2],0,d[0]];N=int(round(sec*24));e=lambda u:u*u*(3-2*u)*.4+u*.6
    g=lambda q:[c[i]+d[i]*q[0]+(q[1] if i==1 else 0)+r[i]*q[2] for i in range(3)];cams=[[shots.look(g(ey(e(i/(N-1)))),g(tg(e(i/(N-1))))),math.radians(fov)] for i in range(N)]
    return dict(name=k,world=n,file=WF[n],W=np.eye(4).flatten().tolist(),cams=cams,free=1,opt=dict(shade=150,fill=.35))
if __name__=='__main__':
    os.makedirs(S+'tb/j',exist_ok=True)
    for a in sys.argv[1:]: n,_,r=a.partition('@');J=fly(n) if n in FLY else fight(n,r or None);json.dump(J,open(S+'tb/j/%s.json'%n,'w'));print(n,J['world'],len(J['cams']))
