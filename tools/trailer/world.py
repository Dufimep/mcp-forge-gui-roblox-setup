# the realms: world.py <name> <mode still|f0:f1> [w h spp]
import sys,time,random;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from lib import *
I=json.load(open(S+'tr/info.json'))
ORD=['bamboo','ember','storm','moon','celestial','frost','abyss','dune','fungal','iron','blood','prism','grave','astral','void']
c255=lambda *c:lin([x/255 for x in c])
# far air, toward the sun, overhead, sun colour, sun strength, elevation, how far to the side the sun stands, boss, scale
K=dict(
hub=(c255(240,190,170),c255(255,214,150),c255(70,110,190),(1,.72,.45),6,16,-25,None,1),
bamboo=(c255(170,205,165),c255(255,240,180),c255(80,150,170),(1,.9,.62),6,24,-22,'onichief',5),
ember=(c255(150,50,28),c255(255,120,40),c255(50,16,26),(1,.45,.16),5,9,14,'centipede',4),
storm=(c255(84,104,140),c255(170,200,235),c255(24,32,60),(.7,.84,1),4,30,20,'stormtengu',4),
moon=(c255(86,60,140),c255(210,180,255),c255(16,12,44),(.78,.7,1),4,20,-16,'matriarch',4),
celestial=(c255(250,205,140),c255(255,236,190),c255(120,150,210),(1,.8,.5),6,14,12,'sentinel',5),
frost=(c255(150,185,215),c255(255,226,200),c255(50,86,140),(1,.82,.66),5,10,-18,'mammoth',5),
abyss=(c255(8,66,84),c255(60,200,200),c255(2,14,34),(.4,1,.95),4,50,10,'leviathan',5),
dune=(c255(240,170,96),c255(255,214,130),c255(110,90,110),(1,.72,.38),7,12,18,'pharaoh',4),
fungal=(c255(26,58,66),c255(110,240,200),c255(10,14,34),(.55,1,.85),3,40,-16,'matron',4),
iron=(c255(96,58,42),c255(255,150,70),c255(26,22,34),(1,.6,.32),5,14,-20,'furnace',5),
blood=(c255(90,10,20),c255(255,60,50),c255(14,2,10),(1,.25,.2),5,17,9,'count',4),
prism=(c255(90,60,140),c255(255,190,255),c255(20,16,54),(1,.8,1),4,34,18,'drake',4),
grave=(c255(40,66,62),c255(150,255,205),c255(8,16,22),(.6,1,.82),3,18,-12,'boneking',4),
astral=(c255(40,46,110),c255(180,200,255),c255(4,6,26),(.8,.86,1),4,26,14,'roc',5),
void=(c255(44,14,76),c255(200,90,255),c255(4,0,14),(.75,.4,1),4,20,-8,'voidking',5))
BOSS=[];BOSS_AT=[None]
def clouds(s,y,a,g,c):
    'a sea of cloud under the islands'
    for k in range(3):
        bpy.ops.mesh.primitive_plane_add(size=3000,location=P(c.x,y-k*9,c.z));o=bpy.context.object;M=bpy.data.materials.new('cl%d'%k);M.use_nodes=True;N=M.node_tree.nodes;L=M.node_tree.links;N.clear();ge=N.new('ShaderNodeNewGeometry');n=N.new('ShaderNodeTexNoise');n.noise_dimensions='4D';n.inputs['W'].default_value=k*3.1;n.inputs['Scale'].default_value=.011;n.inputs['Detail'].default_value=5;L.new(ge.outputs['Position'],n.inputs['Vector']);r=N.new('ShaderNodeMapRange');r.interpolation_type='SMOOTHSTEP';r.inputs['From Min'].default_value=.44;r.inputs['From Max'].default_value=.68;r.inputs['To Max'].default_value=.62;L.new(n.outputs[0],r.inputs['Value']);e=N.new('ShaderNodeEmission');e.inputs[0].default_value=(*[min(1,(x*.6+w*.55)) for x,w in zip(a,g)],1);t=N.new('ShaderNodeBsdfTransparent');m=N.new('ShaderNodeMixShader');L.new(r.outputs[0],m.inputs[0]);L.new(t.outputs[0],m.inputs[1]);L.new(e.outputs[0],m.inputs[2]);ou=N.new('ShaderNodeOutputMaterial');L.new(m.outputs[0],ou.inputs['Surface']);foggy2(M,ou);o.data.materials.append(M);CL.append(n)
CL=[]
def foggy2(M,ou): pass
def build(name,w,h,sp):
    air_,glow,top,sc,ss,el,side,boss,bs=K[name];s=scene(w,h,24,sp)
    if name=='hub': c=Vector((0,0,0));d=Vector((0,0,-1));n=0
    else: q=I['stages'][ORD.index(name)*3];c=Vector(q[:3]);d=Vector(q[3:])
    r=d.cross(Vector((0,1,0)));a=math.radians(side);e=math.radians(el);sd=(d*math.cos(a)+r*math.sin(a))*math.cos(e)+Vector((0,1,0))*math.sin(e);bsd=P(*sd)
    far=230 if name!='hub' else 260
    air_=tuple(x*.62 for x in air_);glow=tuple(x*.62 for x in glow);top=tuple(x*.7 for x in top);setfog(air_,.0023 if name in('hub','bamboo','celestial','dune') else .0031,30,glow,bsd,.0,0);air(s,top,air_,glow,bsd,1,.045 if name in('ember','dune','hub','celestial','frost') else .075 if name in('blood','moon','grave') else 0)
    parts=[p for p in data()['map'] if (lambda v:-90<v.dot(d)<760 and abs(v.dot(r))<460)(Vector(p['c'][:3])-c)] if name!='hub' else [p for p in data()['map'] if p['c'][2]>-420 and abs(p['c'][0])<420]
    put(parts,keep=lambda p:p['m']!='ForceField')
    light(s,'SUN',bsd*100,(0,0,0),sc,ss,.03)
    clouds(s,c.y-34,air_,glow,c)
    s['boss']=0;BOSS.clear()
    if boss and '-noboss' not in sys.argv:
        f=fig('Enemies',boss);b=f['base'];at=c+d*(300)+r*(40 if side<0 else -46);yaw=math.atan2(-d.x,-d.z) # facing us: its -Z looks along -d
        M=Matrix.Translation(P(at.x,c.y-20,at.z))@Matrix.Rotation(math.atan2(d.x,d.z),4,'Z')@Matrix.Scale(bs*31/max(1,f['h']),4)@Matrix.Translation(-P(*b))
        for o in put(f['parts'],extra='boss'): o.matrix_world=M@o.matrix_world;BOSS.append((o,o.matrix_world.copy()))
        BOSS_AT[:]=[P(at.x,c.y,at.z)]
    return s,c,d,r,bsd

E=lambda u:u*u*(3-2*u)
# shot: realm, seconds, lens, eye(u) and target(u) as (along the road, up, to the side)
SH=dict(
w1=('hub',3.5,26,lambda u:((-92+20*u),3+30*E(u),-26+10*u),lambda u:(40,13+4*u,-4)),
w2=('bamboo',2.5,28,lambda u:(-40+10*u,4.5,-22+15*u),lambda u:(120,20,6)),
w3=('storm',2.5,30,lambda u:(-60+34*u,5+4*u,12-3*u),lambda u:(150,30,2)),
w4=('ember',2,24,lambda u:(-46+10*u,3.4,20-12*u),lambda u:(90,22,-2)),
w5=('frost',2.5,30,lambda u:(-70+16*u,26-15*E(u),-16),lambda u:(130,26,8)),
w6=('abyss',2.5,30,lambda u:(-46+12*u,6,-12+5*u),lambda u:(150,36+10*u,-18)),
w7=('blood',2,32,lambda u:(-50+22*u,4+2*u,10),lambda u:(140,26,-4)),
w8=('astral',2.5,27,lambda u:(-58+12*u,4+13*E(u),-14+6*u),lambda u:(150,36,-10)),
w9=('void',3,34,lambda u:(-58+17*u,5.5,3.5),lambda u:(120,29,4)))
if __name__=='__main__':
    k=sys.argv[1];w,h,sp=[int(x) for x in sys.argv[3:6]];n,sec,lens,ey,tg=SH[k];FPS=int(sys.argv[6]) if len(sys.argv)>6 else 12;tot=int(sec*FPS)+2;s,c,d,r,sd=build(n,w,h,sp);cam=camera(s,lens)
    if k=='w9':
        import hero;H=hero.stand(s,P(*(c+d*12+r*3.4+Vector((0,.25,0)))),math.atan2(-d.x,d.z)+math.pi,1.35)
    fr=[int(float(sys.argv[2])*tot)] if '.' in sys.argv[2] else [i for i in range(tot) if i%int(sys.argv[2].split('/')[1])==int(sys.argv[2].split('/')[0])]
    os.makedirs(S+'tr/f/'+k,exist_ok=True);t0=time.time()
    from post import *
    for i in fr:
        out=S+'tr/f/%s/%04d.exr'%(k,i) if len(fr)>1 else S+'tr/out/%s.exr'%k
        if len(fr)>1 and os.path.exists(out): continue
        u=i/(tot-1);g=lambda q:P(*(c+d*q[0]+Vector((0,q[1],0))+r*q[2]));aim(cam,g(ey(u)),g(tg(u)))
        rise=(1-E(min(1,u*1.3)))*(-46 if k=='w6' else 0)+math.sin(i/FPS*1.1)*1.6;M=Matrix.Translation((0,0,rise))@(Matrix.Translation(BOSS_AT[0])@Matrix.Rotation(math.sin(i/FPS*.8)*.02,4,'X')@Matrix.Translation(-BOSS_AT[0]) if BOSS_AT[0] else Matrix())
        for o,m in BOSS: o.matrix_world=M@m
        for x in CL: x.inputs['W'].default_value+=0
        if k=='w9': H(i/FPS)
        s.render.filepath=out;bpy.ops.render.render(write_still=True)
    print(k,len(fr),'frames',round(time.time()-t0,1),'s')
