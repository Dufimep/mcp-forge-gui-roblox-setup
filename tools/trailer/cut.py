# cut-outs for the mural: the game's own figures seen flat, as normals (shape) and colours (pattern)
import sys,time;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from lib import *
import hero
def pas(name,kind):
    M=bpy.data.materials.get(name)
    if M: return M
    M=bpy.data.materials.new(name);M.use_nodes=True;N=M.node_tree.nodes;L=M.node_tree.links;N.clear();e=N.new('ShaderNodeEmission');o=N.new('ShaderNodeOutputMaterial');L.new(e.outputs[0],o.inputs[0])
    if kind=='n': g=N.new('ShaderNodeNewGeometry');v=N.new('ShaderNodeVectorTransform');v.vector_type='NORMAL';v.convert_to='CAMERA';L.new(g.outputs['Normal'],v.inputs[0]);m=N.new('ShaderNodeVectorMath');m.operation='MULTIPLY_ADD';m.inputs[1].default_value=(.5,.5,.5);m.inputs[2].default_value=(.5,.5,.5);L.new(v.outputs[0],m.inputs[0]);L.new(m.outputs[0],e.inputs[0])
    else: a=N.new('ShaderNodeAttribute');a.attribute_name='Col';L.new(a.outputs['Color'],e.inputs[0])
    return M
s=scene(100,100,24,4);s.cycles.use_denoising=False;s.render.film_transparent=True;s.world.node_tree.nodes['Background'].inputs[1].default_value=0;s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA';s.render.image_settings.color_depth='8';s.view_settings.view_transform='Raw'
c=camera(s,50);c.data.type='ORTHO';VL=s.view_layers[0]
def shoot(name,H,yaw=.35,pitch=.06,crop=None):
    obs=[o for o in s.objects if o.type=='MESH' and not o.hide_render];lo=[1e9]*3;hi=[-1e9]*3;bpy.context.view_layer.update()
    d=Vector((math.sin(yaw)*math.cos(pitch),math.cos(yaw)*math.cos(pitch),math.sin(pitch)));aim(c,d*400,(0,0,0));I=c.matrix_world.inverted()
    for o in obs:
        for q in o.bound_box:
            v=I@o.matrix_world@Vector(q)
            for k in range(3): lo[k]=min(lo[k],v[k]);hi[k]=max(hi[k],v[k])
    w,h=hi[0]-lo[0],hi[1]-lo[1];cx,cy=(hi[0]+lo[0])/2,(hi[1]+lo[1])/2;R=c.matrix_world.to_3x3();c.matrix_world.translation=d*(400+hi[2]+400)+R@Vector((cx,cy,0));m=1.03;s.render.resolution_y=H;s.render.resolution_x=int(H*w/h);c.data.ortho_scale=max(w,h)*m
    for k in 'nc': VL.material_override=pas('pass_'+k,k);s.render.filepath=S+'tr/mur/%s_%s.png'%(name,k);bpy.ops.render.render(write_still=True)
def clear():
    for o in list(s.objects):
        if o.type in('MESH','EMPTY'): bpy.data.objects.remove(o)
J=dict(a=[('Guardians',g,900) for g in('eclipse','celestial','storm','monk','asura','kirin','solar','lunar','crimson','varekh5')],b=[('Enemies',g,820) for g in('voidking','boneking','hydra','leviathan','pharaoh','count','onichief','furnace','mammoth','stormtengu')],c=[('Enemies',g,360) for g in('onigrunt','boneguard','knight','gargoyle','golem','mummy','shade','yeti','specter','myconid')]+[('Beasts',g,620) for g in('wolf','dragon','phoenix')])
if sys.argv[1] in J:
    for f,n,H in J[sys.argv[1]]:
        t=time.time();clear();q=fig(f,n);put([p for p in q['parts'] if p['m']!='ForceField']);shoot(n,H,.35 if n!='varekh5' else .0);print(n,round(time.time()-t,1),flush=True)
if sys.argv[1]=='d':
    clear();hero.kneel(s,Vector((0,0,0)),0)(.7);shoot('kneel',760,.75);clear();hero.stand(s,Vector((0,0,0)),0)(.7);shoot('stand',620,math.pi-.2)
    I=json.load(open(S+'tr/info.json'))['stages']
    for k in(0,3,12,15,21,42):
        clear();q=I[k];C=Vector(q[:3]);D=Vector(q[3:]);
        put([p for p in data()['map'] if (Vector(p['c'][:3])-C).length<92 and p['m']!='ForceField' and p['h'].startswith('Mesh') ]);R=D.cross(Vector((0,1,0)));b=P(*R);shoot('isle%d'%k,520,math.atan2(b.x,b.y),.05);print('isle',k,flush=True)

if sys.argv[1]=='e':
    I=json.load(open(S+'tr/info.json'))['stages']
    for n,k,x,z in(('pagoda',0,137,-197),('volcano',3,-170,-165),('gate',12,78,-190),('castle',15,-60,-215),('keep',30,122,-160),('pyramid',21,-136,-198),('tower',27,-160,-151)):
        clear();q=I[k];C=Vector((q[0]+x,q[1]+20,q[2]+z));put([p for p in data()['map'] if (Vector(p['c'][:3])-C).length<62 and p['m']!='ForceField' and p['h'].startswith('Mesh') and max(p['s'])<90]);shoot(n,700,.5,.05);print(n,flush=True)
