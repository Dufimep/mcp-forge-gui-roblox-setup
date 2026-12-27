# release poster: still.py <out.exr> <w> <h> <samples> <shot> [pct]
import sys,pickle,os,math,json;F='/home/user/guardian-rising/tools/forge';sys.path.insert(0,F);D='/tmp/claude-0/s/451803826324/scratchpad/rel/'
import bpy,numpy as np;from mathutils import Matrix,Vector;import soft;from core import corners
out,w,h,sp,shot=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]),sys.argv[5];pct=int(sys.argv[6]) if len(sys.argv)>6 else 100
C=json.load(open(D+'shots.json'))[shot]
bpy.ops.wm.read_factory_settings(use_empty=True);s=bpy.context.scene;r=s.render;r.engine='CYCLES';c=s.cycles;c.device='CPU';c.samples=sp;c.use_adaptive_sampling=True;c.adaptive_threshold=.05;c.use_denoising=True;c.max_bounces=5
r.resolution_x,r.resolution_y,r.resolution_percentage=w,h,pct;r.film_transparent=True;r.image_settings.file_format='OPEN_EXR';r.image_settings.color_mode='RGBA';r.image_settings.color_depth='16';r.threads_mode='FIXED';r.threads=int(os.environ.get('TH','4'));s.view_settings.view_transform='Standard'
W=bpy.data.worlds.new('w');s.world=W;W.use_nodes=True;N=W.node_tree.nodes;L=W.node_tree.links
# what the metal mirrors: a bright sky above, warm horizon, cool ground
tc=N.new('ShaderNodeTexCoord');sx=N.new('ShaderNodeSeparateXYZ');L.new(tc.outputs['Generated'],sx.inputs[0]);mr=N.new('ShaderNodeMapRange');mr.inputs['From Min'].default_value=-1;L.new(sx.outputs[2],mr.inputs['Value']);cr=N.new('ShaderNodeValToRGB');e=cr.color_ramp.elements;e[0].color=(.05,.05,.14,1);e[1].color=(.30,.48,1.0,1)
for p,k in((.46,(.10,.09,.22,1)),(.52,(1.2,.72,.36,1)),(.62,(.62,.62,.95,1))): q=e.new(p);q.color=k
L.new(mr.outputs[0],cr.inputs[0]);L.new(cr.outputs[0],N['Background'].inputs[0]);N['Background'].inputs[1].default_value=C.get('world',.55)
mats={}
def material(kind,col,t,gl=None):
    k=(kind,tuple(col or (1,1,1)),t,gl)
    if k in mats: return mats[k]
    m=bpy.data.materials.new('m');m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links;b=n['Principled BSDF'];a=n.new('ShaderNodeVertexColor');a.layer_name='c'
    if kind=='solid' or kind not in('glow','neon','hot'):
        l.new(a.outputs[0],b.inputs['Base Color']);g=n.new('ShaderNodeVertexColor');g.layer_name='g';sp_=n.new('ShaderNodeSeparateColor');l.new(g.outputs[0],sp_.inputs[0]);l.new(sp_.outputs[0],b.inputs['Metallic']);l.new(sp_.outputs[1],b.inputs['Roughness'])
    else:
        b.inputs['Base Color'].default_value=(0,0,0,1);x=n.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=1;x.inputs[6].default_value=(*[y**2.2 for y in (col or (1,1,1))],1);l.new(a.outputs[0],x.inputs[7]);l.new(x.outputs[2],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=gl or C.get('glow',3.2)
    if t: b.inputs['Alpha'].default_value=1-t
    mats[k]=m;return m
def put(o):
    f=pickle.load(open(D+o['id']+'.pkl','rb'));f=soft.posed(f,o.get('pose',{}));B={}
    for q in f.P:
        p=q['p'];cs=corners(p)
        if not cs: continue
        P_=np.array([k[0] for k in cs],np.float64).reshape(-1,3);N_=np.array([k[1] for k in cs],np.float64).reshape(-1,3);K=np.array([k[2] for k in cs],np.float64).reshape(-1,3)
        # gold and steel are metal, cloth, skin and hair are not
        R_,G_,B_=K.T;mx=K.max(1);mn=K.min(1);sat=(mx-mn)/np.maximum(mx,1e-3);gold=(R_>.42)&(R_>=G_)&(G_>B_*1.15)&(sat>.28);steel=(sat<.35)&(mx>.16)&(mx<.75);head=q['j'] in('Head',) or q['j'].startswith(('Lock','Drape','Skirt','Cape'))
        me=np.where(gold,.85,np.where(steel,.55,.12)) if not head else np.where(gold&(q['j']!='Head'),.8,0.);ro=np.where(me>.5,.30,.52) if not head else np.where(me>.5,.32,.6)
        if q['j']=='Head' and p.mat=='solid' and o['id'][0]!='c':
            y=K.mean(1);sk=(sat<.16)&(y>.62);K=np.where(sk[:,None],K*np.array([.90,.80,.76]),K);ha=(R_>=G_)&(G_>B_)&(sat>=.16)&(mx>.35);K=np.where(ha[:,None],np.clip(y[:,None]+(K-y[:,None])*1.7,0,1)*np.array([.95,.86,.74]),K)
        gl=1.0 if q['j']=='Head' and p.mat!='solid' and o['id'][0]=='s' else None
        B.setdefault((p.mat,q.get('color') if p.mat!='solid' else None,q.get('t') or 0,gl),[]).append((P_,N_,K,np.stack([me,ro,me*0],1)))
    M=Matrix.Translation(o['at'])@Matrix.Rotation(math.radians(o.get('yaw',0)),4,'Z')@Matrix.Scale(o.get('k',1),4)
    for (mt,col,t,gl),L_ in B.items():
        P_,N_,K,E_=(np.concatenate([x[i] for x in L_]) for i in range(4));n=len(P_);me=bpy.data.meshes.new('x');G=lambda a:np.stack([a[:,0],-a[:,2],a[:,1]],1)
        me.from_pydata(G(P_).tolist(),[],np.arange(n).reshape(-1,3).tolist());me.normals_split_custom_set(G(N_).tolist())
        for nm,A in(('c',np.clip(K,0,1)**2.2),('g',E_)): at=me.color_attributes.new(nm,'FLOAT_COLOR','POINT');at.data.foreach_set('color',np.concatenate([A,np.ones((n,1))],1).astype(np.float32).ravel())
        ob=bpy.data.objects.new('x',me);me.materials.append(material(mt,col,t,gl));ob.matrix_world=M;s.collection.objects.link(ob)
for o in C['figs']: put(o)
def aim(o,eye,to,roll=0): e,t=Vector(eye),Vector(to);o.matrix_world=Matrix.Translation(e)@(t-e).to_track_quat('-Z','Y').to_matrix().to_4x4()@Matrix.Rotation(math.radians(roll),4,'Z')
for a,b,k,en,sz in C['lights']:
    l=bpy.data.lights.new('L','AREA');l.color=k;l.energy=en;l.size=sz;o=bpy.data.objects.new('L',l);s.collection.objects.link(o);aim(o,a,b)
cm=bpy.data.cameras.new('C');cm.lens=C['lens'];cm.shift_y=C.get('shift',0);co=bpy.data.objects.new('C',cm);s.collection.objects.link(co);s.camera=co;aim(co,C['eye'],C['to'],C.get('roll',0))

if os.environ.get('BOX'): x0,x1,y0,y1=(float(v) for v in os.environ['BOX'].split(','));r.use_border=True;r.use_crop_to_border=True;r.border_min_x,r.border_max_x,r.border_min_y,r.border_max_y=x0,x1,y0,y1
r.filepath=out;bpy.ops.render.render(write_still=True)
