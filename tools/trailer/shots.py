# the gameplay shots: what is recorded, where it is staged, how the camera moves
import math
GROUND=1.0
E=lambda u:(lambda u:u*u*(3-2*u))(max(0,min(1,u)))
def body(p): # what Blender draws; the rest (veils, shells, sprites) is drawn by the effects pass
    return p['m'] not in('ForceField','Glass') and (p['t']<=.02 or p['h'].startswith('Mesh') and p['t']<.75)
def lerp(a,b,u): return [x+(y-x)*u for x,y in zip(a,b)]
def look(e,t,roll=0):
    'a Roblox CFrame (12 numbers) at e looking at t'
    z=[a-b for a,b in zip(e,t)];l=math.sqrt(sum(x*x for x in z));z=[x/l for x in z];x=[z[2],0,-z[0]];l=math.hypot(x[0],x[2]) or 1;x=[v/l for v in x];y=[z[1]*x[2]-z[2]*x[1],z[2]*x[0]-z[0]*x[2],z[0]*x[1]-z[1]*x[0]]
    c,s=math.cos(roll),math.sin(roll);X=[a*c+b*s for a,b in zip(x,y)];Y=[b*c-a*s for a,b in zip(x,y)]
    return [*e,X[0],Y[0],z[0],X[1],Y[1],z[1],X[2],Y[2],z[2]]
def camera(name,R,i):
    SH=S[name];F=R['frames'][i];n=len(R['frames']);u=i/max(1,n-1);t=F['t']-R['base']
    if SH.get('cam')=='own': return F['cam'],math.radians(F['fov'])
    d=R['dir'];r=[-d[2],0,d[0]];m=R['frames'][0]['me'];o=[m[0],GROUND,m[2]]
    if SH.get('follow'): o=[o[0]+(F['me'][0]-m[0])*SH['follow'],GROUND,o[2]+(F['me'][2]-m[2])*SH['follow']]
    g=lambda q:[o[k]+d[k]*q[0]+(q[1] if k==1 else 0)+r[k]*q[2] for k in range(3)] # (ahead, up, to the right)
    K=SH['cam'];w=(E if SH.get('ease') else (lambda x:x))(u);e=lerp(K[0],K[1],w);q=lerp(K[2],K[3],w);fov=SH.get('fov',48)
    if isinstance(fov,(tuple,list)): fov=fov[0]+(fov[1]-fov[0])*w
    sh=0
    for at,pw in SH.get('shake',()):
        if t>=at: sh+=pw*math.exp(-(t-at)*6)
    q=[q[0],q[1]+sh*math.sin(t*71)*.8,q[2]+sh*math.sin(t*93+1)*.8];e=[e[0],e[1]+sh*.3*math.sin(t*83),e[2]+sh*.3*math.sin(t*61)]
    return look(g(e),g(q),SH.get('roll',0)+sh*.02*math.sin(t*77)),math.radians(fov)
S={}
def shot(name,kind,id,t0,t1,realm,cam,**k): S[name]=dict(rec=name,kind=kind,id=id,t0=t0,t1=t1,realm=realm,cam=cam,**k)
shot('g1','st','monk_5_5',.04,1.54,'bamboo',((19,2.2,15),(15,3,12),(3,6.4,0),(3,6,0)),fov=(56,50),shake=((.45,1.2),),mob='onigrunt')
shot('g2','st','storm_5_3',.04,1.54,'storm',((6,2.5,-24),(9,4,-21),(5,7.5,0),(6,6.5,0)),fov=54,shake=((.4,1.2),),mob='eel')
shot('g3','st','crimson_5_5',.04,1.54,'blood',((14,3.4,24),(10,2.4,20),(4,8.6,0),(4,7.4,0)),fov=54,shake=((.45,1.3),),mob='shade')
shot('g4','ult','solar_5',.5,3.0,'celestial',((34,4,-22),(44,9,-28),(4,13,0),(8,19,0)),fov=58,shake=((1.5,2),),mob='cloudmonk')
shot('g5','tech','grand_spiral',.1,1.6,'bamboo',((9,3,20),(6,2.4,17),(6,5,0),(7,5.4,0)),fov=54,shake=((.45,1.2),),mob='kappa',with_='fan')
shot('g6','tech','flame_dragon',.25,1.75,'ember',((30,3,-15),(24,4,-19),(9,6,0),(11,6.5,0)),fov=54,shake=((.6,1),),mob='onigrunt',with_='ember')
shot('g7','tech','eclipse_flame',.3,1.3,'moon',((8,3,-21),(12,3,-19),(8,5.5,0),(10,6,0)),fov=54,mob='specter',with_='reaper')
shot('g8','tech','gravity_star',.9,2.9,'void',((22,2.6,24),(28,3.5,27),(10,11,0),(12,16,0)),fov=60,mob='maw',with_='lunar')
shot('b1','bm','dragon_E',.05,1.55,'dune',((26,4,-26),(22,3,-30),(6,9,0),(9,9,0)),fov=56,mob='scarab')
shot('b2','bm','phoenix_E',.05,1.55,'astral',((24,3,24),(30,5,22),(5,9,0),(9,11,0)),fov=56,mob='comet')
shot('b3','bm','wolf_E',.2,1.2,'frost',((22,2.6,-20),(18,2.4,-23),(5,7,0),(8,7,0)),fov=56,mob='yeti')
shot('s1','summon','komainu',.6,2.1,'moon',((17,2.6,-17),(12,3,-15),(3,7,0),(3,8,0)),fov=56,with_='lunar',mob='tanuki')
B0=((-19,1.7,9),(-15,1.5,7),(24,8,-1),(24,9,-1))
shot('p1','boss','pharaoh_meteor_3',1.4,2.9,'dune',B0,fov=42)
shot('p2','boss','leviathan_breath_3',.4,1.9,'abyss',B0,fov=42)
shot('p3','boss','hydra_breath_3',.4,1.9,'grave',((-22,1.7,11),(-17,1.5,9),(44,15,-1),(44,17,-1)),fov=46)
shot('p4','boss','voidking_dive_5',.3,1.8,'void',B0,fov=42)
shot('p5','boss','furnace_triple_4',1.4,2.9,'iron',B0,fov=50,shake=((2.0,1.5),))
shot('da','ult','wyrm_5',.3,2.8,'celestial',B0)
shot('db','ult','crimson_5',.3,2.8,'celestial',B0)
shot('dc','st','wyrm_5_5',.04,1.54,'celestial',B0)
shot('dd','st','eclipse_5_5',.04,1.54,'celestial',B0)
D1=((13,2.6,34),(13,2.2,27),(13,8.5,0),(13,8.5,0))
shot('d1','merge','da:db:26',.3,2.8,'celestial',D1,fov=54)
shot('d2','merge','dc:dd:26',.04,1.54,'celestial',D1,fov=54)
shot('k1','rise','5',.7,3.2,None,'own',bare=((0,0,0),(.004,.001,.002)),rim=1400,fill=60,with_='varekh')
shot('k2','ult','varekh_5',1.6,7.9,None,'own',bare=((0,0,0),(.004,.001,.002)),rim=1400,fill=60)
shot('k3','wish','limited_3',3.0,4.5,None,'own',bare=((0,0,0),(0,0,0)),rim=0,fill=0,noplate=1)
shot('k4','wish','limited_3',14.75,15.75,None,'own',bare=((0,0,0),(.01,.005,.02)),rim=5000,fill=2500,lit=26,lamp=4)
