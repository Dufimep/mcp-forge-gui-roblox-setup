"""Pictures of figures with Cycles: view.shot([figure...], out, angles=[...])"""
import bpy,math
import numpy as np
from mathutils import Vector
from core import corners
def material(kind,col,t):
    m=bpy.data.materials.new('m');m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links;b=[x for x in n if x.type=='BSDF_PRINCIPLED'][0]
    if kind=='solid':
        a=n.new('ShaderNodeVertexColor');a.layer_name='c';l.new(a.outputs[0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.55
    else:
        c=tuple(x**2.2 for x in col);b.inputs['Base Color'].default_value=(0,0,0,1);a=n.new('ShaderNodeVertexColor');a.layer_name='c';x=n.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=1;x.inputs[6].default_value=(*c,1);l.new(a.outputs[0],x.inputs[7]);l.new(x.outputs[2],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=1.0
        if t: b.inputs['Alpha'].default_value=1-t
    return m
def shot(figs,out,angles=(28,),size=(420,520),gap=1.12,samples=20,pitch=6,bg=(.42,.52,.66),height=None,cols=None,clear=False):
    bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.samples=samples;S.cycles.use_denoising=True;S.cycles.device='CPU'
    S.view_settings.view_transform='Standard';w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(*bg,1);w.node_tree.nodes['Background'].inputs[1].default_value=.75
    G=lambda p:(p[0],-p[2],p[1])
    cells=[(f,a) for f in figs for a in angles];cols=cols or len(cells);rows=math.ceil(len(cells)/cols);H=height or max((max(q['p'].V[:,1].max() for q in f.P)-min(q['p'].V[:,1].min() for q in f.P)) for f in figs)*gap;W=H*size[0]/size[1]
    for i,(f,a) in enumerate(cells):
        lo=min(q['p'].V[:,1].min() for q in f.P);hi=max(q['p'].V[:,1].max() for q in f.P);ox=(i%cols)*W;oy=-(i//cols)*H
        r=math.radians(a+180);c,s=math.cos(r),math.sin(r)
        for (j,mat,name,t,col),ps in f.groups().items():
            for p in ps:
                cs=corners(p)
                if not cs: print('empty piece',f.name,j);continue
                me=bpy.data.meshes.new('x');P=np.array([k[0] for k in cs]);
                R=lambda q:(q[0]*c+q[2]*s,q[1],-q[0]*s+q[2]*c)
                me.from_pydata([G(R(q-np.array([0,(lo+hi)/2,0]))) for q in P],[],[(k,k+1,k+2) for k in range(0,len(P),3)])
                me.normals_split_custom_set([Vector(G(R(k[1]))) for k in cs]) if hasattr(me,'normals_split_custom_set') else None
                at=me.color_attributes.new('c','FLOAT_COLOR','POINT');at.data.foreach_set('color',[x for k in cs for x in (*[y**2.2 for y in k[2]],1)])
                o=bpy.data.objects.new('x',me);me.materials.append(material(mat,col or (1,1,1),t));o.location=(ox,0,oy);S.collection.objects.link(o)
    cam=bpy.data.cameras.new('c');cam.type='ORTHO';cam.ortho_scale=max(W*cols,H*rows);co=bpy.data.objects.new('c',cam);S.collection.objects.link(co);S.camera=co
    cx=W*(cols-1)/2;cy=-H*(rows-1)/2;d=80;co.location=(cx,-d,cy+d*math.tan(math.radians(pitch)));co.rotation_euler=(math.radians(90-pitch),0,0)
    for e,rx,rz,cc in((3.2,48,-38,(1,.95,.88)),(1.1,60,120,(.6,.75,1)),(1.6,-50,170,(.8,.85,1))):
        L=bpy.data.lights.new('l','SUN');L.energy=e;L.angle=.12;L.color=cc;o=bpy.data.objects.new('l',L);o.rotation_euler=(math.radians(rx),0,math.radians(rz));S.collection.objects.link(o)
    if clear: S.render.film_transparent=True;S.render.image_settings.color_mode='RGBA'
    S.render.threads_mode='FIXED';S.render.threads=int(__import__('os').environ.get('TH','0')) or 2;S.render.resolution_x=int(size[0]*cols);S.render.resolution_y=int(size[1]*rows);S.render.filepath=out;S.render.image_settings.file_format='PNG'
    bpy.ops.render.render(write_still=True)
