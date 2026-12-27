# the game's own models in Blender: parts as the place file (or the simulator) has them -> objects with cinematic materials
import bpy,json,math,os,sys
import numpy as np
from mathutils import Matrix,Vector,Color
S='/tmp/claude-0/s/451803826324/scratchpad/'
B=Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1))) # Roblox y-up -> Blender z-up
def P(x,y,z): return Vector((x,-z,y))
def lin(c): return tuple((x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4) for x in c)
_mesh={};_mat={}
def mesh(h):
    if h in _mesh: return _mesh[h]
    if h.startswith('Mesh:'):
        d=json.load(open(S+'view/mesh/'+h[5:]+'.json'));V=np.array(d['v'],dtype=np.float32);v=V[:,:3]/1000/np.array(d['s'],dtype=np.float32);f=np.array(d['f'],dtype=np.int32).reshape(-1,3)
        # weld corners back together so that light runs smoothly where the normals say so
        m=bpy.data.meshes.new(h);m.from_pydata(v.tolist(),[],f.tolist());m.validate()
        a=m.color_attributes.new('Col','FLOAT_COLOR','POINT');c=np.ones((len(v),4),np.float32);c[:,:3]=np.vectorize(lambda x:x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4)(np.clip(V[:,6:9]/100,0,1));m.update();a=m.color_attributes['Col'];assert len(a.data)==len(v),(h,len(a.data),len(v));a.data.foreach_set('color',np.ascontiguousarray(c,dtype=np.float32).ravel())
        n=V[:,3:6]*np.array(d['s'],dtype=np.float32);n/=np.maximum(1e-6,np.linalg.norm(n,axis=1,keepdims=True))
        m.normals_split_custom_set_from_vertices(n.tolist())
    else:
        import bmesh
        bm=bmesh.new()
        if h in('Ball','Sphere','Head'): bmesh.ops.create_uvsphere(bm,u_segments=32,v_segments=20,radius=.5)
        elif h=='Cylinder':
            bmesh.ops.create_cone(bm,cap_ends=True,segments=48,radius1=.5,radius2=.5,depth=1);bmesh.ops.rotate(bm,verts=bm.verts,matrix=Matrix.Rotation(math.pi/2,3,'Y'))
        elif h in('Wedge','CornerWedge'):
            q=[(-.5,-.5,-.5),(.5,-.5,-.5),(-.5,-.5,.5),(.5,-.5,.5),(-.5,.5,.5),(.5,.5,.5)];vs=[bm.verts.new(x) for x in q]
            for f in((0,1,3,2),(2,3,5,4),(0,4,5,1),(0,2,4),(1,5,3)): bm.faces.new([vs[i] for i in f])
        elif h=='Cone': bmesh.ops.create_cone(bm,cap_ends=True,segments=24,radius1=.5,radius2=0,depth=1);bmesh.ops.rotate(bm,verts=bm.verts,matrix=Matrix.Rotation(-math.pi/2,3,'X'))
        else: bmesh.ops.create_cube(bm,size=1)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces);m=bpy.data.meshes.new(h);bm.to_mesh(m);bm.free()
        if h in('Ball','Sphere','Head','Cylinder'):
            for p in m.polygons: p.use_smooth=True
        a=m.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',[1.0]*(len(m.vertices)*4))
    _mesh[h]=m;return m
LOOK={'rough':.55,'glow':6.0}
METAL={'DiamondPlate':(.9,.35),'Metal':(.9,.3),'CorrodedMetal':(.7,.6)}
STONE={'Cobblestone','Rock','Basalt','Slate','Limestone','Marble','Ground','Sand','Grass','Snow','Glacier'}
def mat(k,m,t,extra=''):
    key=(tuple(round(x,2) for x in k),m if m in('Neon','Glass','ForceField') or m in METAL or m in STONE else '',round(t,1),extra)
    if key in _mat: return _mat[key]
    M=bpy.data.materials.new('m%d'%len(_mat));M.use_nodes=True;N=M.node_tree.nodes;L=M.node_tree.links;b=N['Principled BSDF'];c=lin(k)
    at=N.new('ShaderNodeAttribute');at.attribute_name='Col';mx=N.new('ShaderNodeMix');mx.data_type='RGBA';mx.blend_type='MULTIPLY';mx.inputs[0].default_value=1;mx.inputs[6].default_value=(*c,1);L.new(at.outputs['Color'],mx.inputs[7]);col=mx.outputs[2]
    if m=='Neon':
        L.new(col,b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=LOOK['glow'];b.inputs['Base Color'].default_value=(0,0,0,1)
    else:
        if m in STONE: # a little grain, and bumps that catch the low light
            tc=N.new('ShaderNodeTexCoord');geo=N.new('ShaderNodeNewGeometry');no=N.new('ShaderNodeTexNoise');no.inputs['Scale'].default_value=.55 if m in('Grass','Snow','Sand','Ground') else .35;no.inputs['Detail'].default_value=8;L.new(geo.outputs['Position'],no.inputs['Vector'])
            r=N.new('ShaderNodeMapRange');r.inputs['From Min'].default_value=.3;r.inputs['From Max'].default_value=.7;r.inputs['To Min'].default_value=.62;r.inputs['To Max'].default_value=1.18;L.new(no.outputs[0],r.inputs['Value'])
            m2=N.new('ShaderNodeVectorMath');m2.operation='SCALE';L.new(col,m2.inputs[0]);L.new(r.outputs[0],m2.inputs['Scale']);col=m2.outputs[0]
            bp=N.new('ShaderNodeBump');bp.inputs['Strength'].default_value=.55;bp.inputs['Distance'].default_value=.6;L.new(no.outputs[0],bp.inputs['Height']);L.new(bp.outputs[0],b.inputs['Normal'])
            b.inputs['Roughness'].default_value=.35 if m in('Marble','Glacier') else .9
        else: b.inputs['Roughness'].default_value=METAL.get(m,(0,LOOK['rough']))[1];b.inputs['Metallic'].default_value=METAL.get(m,(0,0))[0]
        L.new(col,b.inputs['Base Color'])
        if extra=='armour': b.inputs['Metallic'].default_value=.55;b.inputs['Roughness'].default_value=.33
    if m=='ForceField':
        for l in list(L): L.remove(l) if l.to_node==N['Material Output'] else None
        e=N.new('ShaderNodeEmission');e.inputs[0].default_value=(*c,1);e.inputs[1].default_value=1.5;tr=N.new('ShaderNodeBsdfTransparent');lw=N.new('ShaderNodeLayerWeight');lw.inputs[0].default_value=.25;ms=N.new('ShaderNodeMixShader');L.new(lw.outputs['Facing'],ms.inputs[0]);L.new(tr.outputs[0],ms.inputs[1]);L.new(e.outputs[0],ms.inputs[2]);L.new(ms.outputs[0],N['Material Output'].inputs['Surface'])
    elif t>.02: b.inputs['Alpha'].default_value=1-t
    if FOG: foggy(M)
    _mat[key]=M;return M
FOG={}
def setfog(col,dens,start=0,glow=None,sun=(0,0,0),hd=0,h0=0):
    'col: colour of the far air; glow: its colour toward the sun; hd: extra thickness below h0'
    FOG.clear();g=bpy.data.node_groups.new('Air','ShaderNodeTree');g.interface.new_socket('S',in_out='INPUT',socket_type='NodeSocketShader');g.interface.new_socket('S',in_out='OUTPUT',socket_type='NodeSocketShader');N=g.nodes;L=g.links;i=N.new('NodeGroupInput');o=N.new('NodeGroupOutput');cd=N.new('ShaderNodeCameraData');lp=N.new('ShaderNodeLightPath');geo=N.new('ShaderNodeNewGeometry')
    def m(op,a,b=None,c=None):
        q=N.new('ShaderNodeMath');q.operation=op
        for j,v in enumerate((a,b,c)):
            if v is None: continue
            if isinstance(v,(int,float)): q.inputs[j].default_value=v
            else: L.new(v,q.inputs[j])
        return q.outputs[0]
    d=m('MAXIMUM',m('SUBTRACT',cd.outputs['View Distance'],start),0);sx=N.new('ShaderNodeSeparateXYZ');L.new(geo.outputs['Position'],sx.inputs[0]);thick=m('ADD',dens,m('MULTIPLY',hd,m('MAXIMUM',m('MINIMUM',m('DIVIDE',m('SUBTRACT',h0,sx.outputs[2]),20),1),0)))
    f=m('MULTIPLY',m('SUBTRACT',1,m('EXPONENT',m('MULTIPLY',m('MULTIPLY',d,thick),-1))),lp.outputs['Is Camera Ray'])
    sd=Vector(sun);sd=sd.normalized() if sd.length>0 else sd;dt=N.new('ShaderNodeVectorMath');dt.operation='DOT_PRODUCT';L.new(geo.outputs['Incoming'],dt.inputs[0]);dt.inputs[1].default_value=-sd;w=m('POWER',m('MAXIMUM',dt.outputs['Value'],0),6)
    mx=N.new('ShaderNodeMix');mx.data_type='RGBA';mx.inputs[6].default_value=(*col,1);mx.inputs[7].default_value=(*(glow or col),1);L.new(w,mx.inputs[0]);e=N.new('ShaderNodeEmission');L.new(mx.outputs[2],e.inputs[0]);ms=N.new('ShaderNodeMixShader');L.new(f,ms.inputs[0]);L.new(i.outputs[0],ms.inputs[1]);L.new(e.outputs[0],ms.inputs[2]);L.new(ms.outputs[0],o.inputs[0]);FOG['g']=g;FOG.update(col=col,glow=glow or col,sun=sd)
def foggy(M):
    N=M.node_tree.nodes;L=M.node_tree.links;o=N['Material Output'];l=o.inputs['Surface'].links[0];src=l.from_socket;L.remove(l);q=N.new('ShaderNodeGroup');q.node_tree=FOG['g'];L.new(src,q.inputs[0]);L.new(q.outputs[0],o.inputs['Surface'])
def cf(c,s=(1,1,1),o=(0,0,0)):
    return Matrix(((c[3]*s[0],c[4]*s[1],c[5]*s[2],c[0]+o[0]),(c[6]*s[0],c[7]*s[1],c[8]*s[2],c[1]+o[1]),(c[9]*s[0],c[10]*s[1],c[11]*s[2],c[2]+o[2]),(0,0,0,1)))
_n=[0]
def put(parts,coll=None,parent=None,extra='',keep=None):
    out=[];coll=coll or bpy.context.scene.collection
    for p in parts:
        if keep and not keep(p): continue
        me=mesh(p['h']);M=mat(p['k'],p['m'],p['t'],extra);key=(me.name,M.name)
        k2='%s~%s'%key;m2=bpy.data.meshes.get(k2)
        if not m2: m2=me.copy();m2.name=k2;m2.materials.clear();m2.materials.append(M)
        o=bpy.data.objects.new('p%d'%_n[0],m2);_n[0]+=1;o.matrix_world=B@cf(p['c'],p['s'])
        if parent: o.parent=parent
        coll.objects.link(o);out.append(o)
    return out
def scene(w=1920,h=804,fps=24,samples=24):
    bpy.ops.wm.read_factory_settings(use_empty=True);_mesh.clear();_mat.clear();FOG.clear()
    s=bpy.context.scene;s.render.resolution_x,s.render.resolution_y=w,h;s.render.fps=fps;s.render.engine='CYCLES';c=s.cycles;c.device='CPU';c.samples=samples;c.use_adaptive_sampling=True;c.adaptive_threshold=.08;c.use_denoising=True;c.denoiser='OPENIMAGEDENOISE';c.denoising_quality='FAST';c.max_bounces=4;c.diffuse_bounces=1;c.glossy_bounces=2;c.transmission_bounces=2;c.transparent_max_bounces=12;c.volume_bounces=0;c.caustics_reflective=c.caustics_refractive=False;c.use_fast_gi=False
    s.render.use_persistent_data=True;s.view_settings.view_transform='Standard';s.render.image_settings.file_format='OPEN_EXR';s.render.image_settings.color_depth='16';s.render.image_settings.exr_codec='ZIP';s.world=bpy.data.worlds.new('W');s.world.use_nodes=True
    return s
def camera(s,lens=35,fstop=0,focus=None):
    c=bpy.data.cameras.new('C');c.lens=lens;c.clip_end=20000;o=bpy.data.objects.new('C',c);s.collection.objects.link(o);s.camera=o
    if fstop: c.dof.use_dof=True;c.dof.aperture_fstop=fstop;c.dof.focus_distance=focus or 10
    return o
def aim(o,eye,to,roll=0):
    e,t=Vector(eye),Vector(to);q=(t-e).to_track_quat('-Z','Y');o.matrix_world=Matrix.Translation(e)@q.to_matrix().to_4x4()@Matrix.Rotation(roll,4,'Z')
def light(s,kind,loc,to,col,e,size=1,**k):
    l=bpy.data.lights.new('L',kind);l.color=col;l.energy=e
    if kind=='AREA': l.size=size
    elif kind=='SUN': l.angle=size
    elif kind=='SPOT': l.shadow_soft_size=size;l.spot_size=k.get('cone',.8);l.spot_blend=.6
    else: l.shadow_soft_size=size
    o=bpy.data.objects.new('L',l);s.collection.objects.link(o);aim(o,loc,to);return o
def fog(s,dens=.004,col=(1,1,1),size=2000,aniso=.4,center=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=size,location=center);o=bpy.context.object;M=bpy.data.materials.new('fog');M.use_nodes=True;N=M.node_tree.nodes;N.clear();v=N.new('ShaderNodeVolumeScatter');v.inputs['Density'].default_value=dens;v.inputs['Color'].default_value=(*col,1);v.inputs['Anisotropy'].default_value=aniso;ou=N.new('ShaderNodeOutputMaterial');M.node_tree.links.new(v.outputs[0],ou.inputs['Volume']);o.data.materials.append(M);return o
def sky(s,top,low,strength=1,power=.6):
    N=s.world.node_tree.nodes;L=s.world.node_tree.links;N.clear();g=N.new('ShaderNodeTexCoord');sx=N.new('ShaderNodeSeparateXYZ');L.new(g.outputs['Generated'],sx.inputs[0]);r=N.new('ShaderNodeValToRGB');r.color_ramp.elements[0].color=(*low,1);r.color_ramp.elements[1].color=(*top,1);r.color_ramp.elements[0].position=.0;r.color_ramp.elements[1].position=power;L.new(sx.outputs[2],r.inputs[0]);b=N.new('ShaderNodeBackground');b.inputs[1].default_value=strength;L.new(r.outputs[0],b.inputs[0]);o=N.new('ShaderNodeOutputWorld');L.new(b.outputs[0],o.inputs[0]);return b,r
def air(s,top,mid,sunc=None,sund=None,strength=1,disc=0):
    'the sky: mid at the horizon (as the far air), top overhead, a glow and a disc where the sun stands'
    N=s.world.node_tree.nodes;L=s.world.node_tree.links;N.clear();tc=N.new('ShaderNodeTexCoord');sx=N.new('ShaderNodeSeparateXYZ');L.new(tc.outputs['Generated'],sx.inputs[0]);r=N.new('ShaderNodeValToRGB');e=r.color_ramp.elements;e[0].color=(*mid,1);e[1].color=(*top,1);e[0].position=.02;e[1].position=.55;L.new(sx.outputs[2],r.inputs[0]);col=r.outputs[0]
    if sund is not None:
        d=Vector(sund).normalized();dt=N.new('ShaderNodeVectorMath');dt.operation='DOT_PRODUCT';nn=N.new('ShaderNodeVectorMath');nn.operation='NORMALIZE';L.new(tc.outputs['Generated'],nn.inputs[0]);L.new(nn.outputs[0],dt.inputs[0]);dt.inputs[1].default_value=d
        for pw,k in ((6,1),(60,1.4)):
            m=N.new('ShaderNodeMath');m.operation='POWER';mm=N.new('ShaderNodeMath');mm.operation='MAXIMUM';L.new(dt.outputs['Value'],mm.inputs[0]);mm.inputs[1].default_value=0;L.new(mm.outputs[0],m.inputs[0]);m.inputs[1].default_value=pw;a=N.new('ShaderNodeMix');a.data_type='RGBA';a.blend_type='ADD' if pw>6 else 'MIX';L.new(m.outputs[0],a.inputs[0]);L.new(col,a.inputs[6]);a.inputs[7].default_value=(*[x*k for x in sunc],1);col=a.outputs[2]
        if disc:
            m=N.new('ShaderNodeMapRange');m.interpolation_type='SMOOTHSTEP';m.inputs['From Min'].default_value=math.cos(disc*1.03);m.inputs['From Max'].default_value=math.cos(disc*.97);L.new(dt.outputs['Value'],m.inputs['Value']);a=N.new('ShaderNodeMix');a.data_type='RGBA';L.new(m.outputs[0],a.inputs[0]);L.new(col,a.inputs[6]);a.inputs[7].default_value=(*[x*9 for x in sunc],1);col=a.outputs[2]
    b=N.new('ShaderNodeBackground');b.inputs[1].default_value=strength;L.new(col,b.inputs[0]);o=N.new('ShaderNodeOutputWorld');L.new(b.outputs[0],o.inputs[0])
DATA=None
def data():
    global DATA
    if DATA is None: DATA=json.load(open(S+'tr/data.json'))
    return DATA
def fig(folder,name): return next(x for x in data()['figs'][folder] if x['name']==name)
