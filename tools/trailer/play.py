# a recorded moment of the game, rendered in Blender inside a realm.  play.py <shot> <all | u | a:b> w h spp
import sys,time;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from lib import *
import world,hero,shots
name=sys.argv[1];SH=shots.S[name];w,h,sp=[int(x) for x in sys.argv[3:6]];R=json.load(open(S+'tr/rec/%s.json'%SH.get('rec',name)));FR=R['frames'];n=len(FR)
for F in FR:
    for q in('parts','who','lights'): F[q]=list(F[q]) if isinstance(F[q],list) else []
BARE=SH.get('bare')
if BARE:
    s=scene(w,h,24,sp);air(s,*BARE[:2]);c=Vector((0,1,44));d=Vector(R['dir']);gy=1;W=Matrix()
else:
    sys.argv.append('-noboss');s,c,d,r,sd=world.build(SH['realm'],w,h,sp)
    dg=bpy.context.evaluated_depsgraph_get();gy=None
    from mathutils import Euler
    at=c+d*SH.get('off',0);hit=s.ray_cast(dg,P(at.x,c.y+14,at.z),Vector((0,0,-1)));gy=hit[1].z if hit[0] else c.y
    rd=Vector(R['dir']);yaw=math.atan2(d.x,d.z)-math.atan2(rd.x,rd.z)
    m0=Vector(R['frames'][0]['me']);ground=shots.GROUND
    W=Matrix.Translation(Vector((at.x,gy,at.z)))@Matrix.Rotation(yaw,4,'Y')@Matrix.Translation(-Vector((m0.x,ground,m0.z)))
BW=B@W;BI=B.inverted()
key=SH.get('key',(1,.93,.85));me0=BW@Vector(FR[0]['me'])
rim=light(s,'AREA',(0,0,0),(0,0,-1),key,SH.get('rim',2600),12);fill=light(s,'AREA',(0,0,0),(0,0,-1),(.6,.72,1),SH.get('fill',500),16)
PL=[light(s,'POINT',(0,0,-500),(0,0,-600),(1,1,1),0,1.2) for _ in range(6)]
cam=camera(s,30);cam.data.sensor_fit='VERTICAL'
# ---- the hero wears the parts of the player's body
HS={}
def dress(w):
    H=hero.Hero(s);HS[w]=H;H.at={}
    if w==2:
        for k,c in(('blue',(.50,.015,.02)),('hair',(.03,.02,.025)),('cloth',(.10,.02,.03))): H.m[k].node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(*c,1)
    def grab(name,fn): k=len(H.o);fn();H.at[name]=H.o[k:]
    I4=Matrix()
    def bx(sz,m,off=(0,0,0),bev=.12): return lambda:H.box(sz,Matrix.Translation(off),m,bev)
    def up(): H.box((1.85,1.0,1.65),I4,'cloth',.16);H.box((1.95,1.12,.95),Matrix.Translation((0,0,.32)),'plate',.18);[H.box((.72,.98,.42),Matrix.Translation((x*1.18,0,.72))@Matrix.Rotation(x*.3,4,'Y'),'plate',.16) for x in(-1,1)]
    def low(): H.box((1.9,1.08,.6),I4,'wrap',.12)
    grab('UpperTorso',up);grab('LowerTorso',low)
    for a in('Right','Left'):
        grab(a+'UpperArm',bx((.74,.78,1.25),'cloth'));grab(a+'LowerArm',bx((.68,.7,1.05),'wrap'));grab(a+'Hand',bx((.66,.7,.5),'skin'))
        grab(a+'UpperLeg',bx((.86,.88,1.3),'cloth'));grab(a+'LowerLeg',bx((.78,.8,1.2),'wrap'));grab(a+'Foot',bx((.84,1.25,.42),'dark',(0,.14,0)))
    grab('Head',lambda:H.head((0,0,-.62)))
    grab('_scarf',lambda:hero.wrapscarf(H,Vector((0,0,.78))))
    for l in H.at.values():
        for o in l: o['loc']=[x for row in o.matrix_local for x in row];o.parent=None
    H.tails=[]
    for k,(q,L,N) in enumerate(((-.35,5.5,14),(.35,4.2,12))):
        V=[(0,0,0)]*((N+1)*4);F=[(j*4+i,j*4+i+1,j*4+i+5,j*4+i+4) for j in range(N) for i in range(3)];o=H.mesh(V,F,'blue');o.parent=None;H.tails.append(dict(o=o,q=q,seg=L/N,n=N,p=None,ph=k*2.1))
def cloth(H,t,dt):
    neck,back,right=H.neck
    for T in H.tails:
        a=neck+right*T['q']+back*.45
        if T['p'] is None: T['p']=[a+(back*.9+Vector((0,0,.15)))*T['seg']*i for i in range(T['n']+1)]
        p=T['p'];p[0]=a
        for i in range(1,T['n']+1):
            u=i/T['n'];p[i]=p[i]+(back*5.5+right*(1.5+3.2*math.sin(t*5.2-u*5+T['ph']))+Vector((0,0,-1.6+3.4*math.sin(t*6.7-u*7+T['ph']))))*dt*(.4+u);v=p[i]-p[i-1];p[i]=p[i-1]+(v.normalized() if v.length>1e-4 else back)*T['seg']
        co=[]
        for i in range(T['n']+1):
            dr=(p[min(i+1,T['n'])]-p[max(i-1,0)]).normalized();sd=dr.cross(Vector((0,0,1)));sd=sd.normalized() if sd.length>.05 else right;up=sd.cross(dr);tw=.5+.6*math.sin(t*3-i*.5+T['ph']);wd=.46*(1-.45*(i/T['n'])**2)
            for j in range(4): x=(j/1.5-1);co+=list(p[i]+(up*math.cos(tw)+sd*math.sin(tw))*x*wd+dr*(.25*(j%2) if i==T['n'] else 0))
        T['o'].data.vertices.foreach_set('co',co);T['o'].data.update()
POOL={}
def solids(F,skip=None):
    use={}
    for p in F['parts']+F['who']:
        if p.get('n') and p['n']!='HumanoidRootPart':
            w=p.get('w',1)
            if w not in HS: dress(w)
            H=HS[w]
            if p['n'] in H.at:
                M=BW@cf(p['c'])@BI
                for o in H.at[p['n']]:
                    l=o['loc'];o.matrix_world=M@Matrix((l[0:4],l[4:8],l[8:12],l[12:16]))
                if p['n']=='UpperTorso': 
                    for o in H.at['_scarf']: l=o['loc'];o.matrix_world=M@Matrix((l[0:4],l[4:8],l[8:12],l[12:16]))
                    q=M.to_3x3();H.neck=(M@Vector((0,0,.85)),-(q@Vector((0,1,0))).normalized(),(q@Vector((1,0,0))).normalized())
            continue
        if not shots.body(p) or skip and skip(p): continue
        k=(p['h'],tuple(p['k']),p['m'],p['t'] if p['t']>.02 else 0);L=POOL.setdefault(k,[]);i=use.get(k,0);use[k]=i+1
        if i>=len(L): L+=put([dict(p,t=k[3])],extra='act')
        o=L[i];o.matrix_world=BW@cf(p['c'],p['s'])
        if o.hide_render: o.hide_render=False
    for k,L in POOL.items():
        for o in L[use.get(k,0):]:
            if not o.hide_render: o.hide_render=True
    for w,H in HS.items():
        seen=any(p.get('n')=='Head' and p.get('w',1)==w for p in F['who'])
        for l in list(H.at.values())+[[T['o'] for T in H.tails]]:
            for o in l:
                if o.hide_render==seen: o.hide_render=not seen
def frame(i,draw=True):
    F=FR[i];solids(F,SH.get('skip'))
    for H in HS.values():
        if hasattr(H,'neck'): cloth(H,F['t'],1/24)
    if not draw: return
    C,fov=shots.camera(name,R,i);M=BW@cf(C)@BI;cam.matrix_world=M@Matrix.Rotation(math.pi/2,4,'X');cam.data.angle_y=fov # a Blender camera looks along its -Z
    e=M.translation;f=(M.to_3x3()@Vector((0,1,0)));me=BW@Vector(F['me']) if not SH.get('lit') else e+f*SH['lit']
    aim(rim,me-Vector((f.x,f.y,0)).normalized()*-26+Vector((0,0,24)),me+Vector((0,0,4)));aim(fill,e+Vector((0,0,8)),me+Vector((0,0,4)))
    ls=sorted(F['lights'],key=lambda x:-x['b']*x['r'])
    for j,o in enumerate(PL):
        if j<len(ls): x=ls[j];o.location=BW@Vector(x['p']);o.data.color=lin([min(1,q) for q in x['k']]);o.data.energy=min(6000,x['b']*x['r']*x['r']*SH.get('lamp',1.6))
        else: o.data.energy=0
if __name__=='__main__':
    a=sys.argv[2];STRIP=',' in a;fr=[int(float(x)*(n-1)) for x in a.split(',')] if STRIP else [int(float(a)*(n-1))] if '.' in a else list(range(n)) if a=='all' else list(range(*[int(x) for x in a.split(':')]));out=S+'tr/f/%s/'%name;os.makedirs(out,exist_ok=True);t0=time.time()
    for i in range(max(fr)+1):
        if (len(fr)==1 or STRIP) and not any(0<=q-i<=8 for q in fr): continue
        p=S+'tr/out/st/%s_%d.exr'%(name,fr.index(i) if i in fr else 0) if STRIP else out+'%04d.exr'%i if len(fr)>1 else S+'tr/out/%s.exr'%name;do=i in fr and not (len(fr)>1 and not STRIP and os.path.exists(p));frame(i,do)
        if do: s.render.filepath=p;bpy.ops.render.render(write_still=True)
    print(name,len(fr),'frames of',n,round(time.time()-t0,1),'s')
