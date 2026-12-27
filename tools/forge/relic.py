"""Pictures of things as a painter of an RPG would light them: steel, old gold, leather, wood, cut stones; a warm light from the upper
left, a cold one behind, darkness round it. Nothing smooth and round without a scratch. Shapes come as Pieces (core.py).
relic.shoot({name: pieces}, out dir, px)"""
import sys,os,math;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
import bpy
A=np.array
def mt(kind,*ps): # what a piece is made of
    o=[]
    for p in ps:
        if isinstance(p,(list,tuple)): o+=mt(kind,*p)
        elif p is not None: p.m=kind;o.append(p)
    return o
def flat(L):
    o=[]
    for p in L:
        if p is None: continue
        o+=flat(p) if isinstance(p,(list,tuple)) else [p]
    return o
def guess(p): # a piece that does not say what it is: from its colour
    c=p.C.mean(0);mx,mn=c.max(),c.min();s=(mx-mn)/max(mx,1e-4)
    if p.mat=='glow': return 'glow'
    if c[0]>c[1]>c[2] and c[0]>.55 and c[1]/c[0]>.52 and s>.42 and c[1]<.9*c[0]+.02 and c[2]<.5: return 'gold'
    if s<.26 and .30<mx<.93: return 'steel'
    if c[0]>c[1]>c[2] and mx<.72 and s>.34: return 'leather' if mx<.45 else 'wood'
    if c[0]>.8 and c[1]>.74 and s<.4: return 'parch'
    return 'lacquer'
_M={}
def material(kind,glow=1.0):
    key=(kind,glow)
    if key in _M: return _M[key]
    m=bpy.data.materials.new(kind);m.use_nodes=True;T=m.node_tree;N=T.nodes;N.clear();lk=T.links.new
    def nd(t,**k):
        n=N.new(t)
        for a,b in k.items(): setattr(n,a,b)
        return n
    def val(n,i,v): n.inputs[i].default_value=v;return n
    def math_(op,a,b,clamp=True):
        n=nd('ShaderNodeMath',operation=op,use_clamp=clamp)
        for i,q in enumerate((a,b)):
            if isinstance(q,(int,float)): n.inputs[i].default_value=q
            else: lk(q,n.inputs[i])
        return n.outputs[0]
    def mixc(f,a,b,mode='MIX'):
        n=nd('ShaderNodeMix',data_type='RGBA',blend_type=mode)
        for i,q in((0,f),(6,a),(7,b)):
            if isinstance(q,(int,float,tuple)): n.inputs[i].default_value=q if not isinstance(q,tuple) else (*q[:3],1)
            else: lk(q,n.inputs[i])
        return n.outputs[2]
    out=nd('ShaderNodeOutputMaterial');P=nd('ShaderNodeBsdfPrincipled');lk(P.outputs[0],out.inputs[0]);col=nd('ShaderNodeVertexColor',layer_name='c').outputs[0]
    tc=nd('ShaderNodeTexCoord').outputs['Object']
    if kind in('gem','glow','glass','fire'): gg=nd('ShaderNodeGamma');lk(col,gg.inputs[0]);gg.inputs[1].default_value=1.75 if kind in('glow','fire') else 1.45;col=gg.outputs[0]
    def noise(s,d=5,r=.6,stretch=None):
        n=val(val(val(nd('ShaderNodeTexNoise'),'Scale',s),'Detail',d),'Roughness',r)
        if stretch: mp=nd('ShaderNodeMapping');mp.inputs['Scale'].default_value=stretch;lk(tc,mp.inputs[0]);lk(mp.outputs[0],n.inputs['Vector'])
        else: lk(tc,n.inputs['Vector'])
        return n.outputs[0]
    def ramp(x,a,b): n=nd('ShaderNodeMapRange');lk(x,n.inputs[0]);n.inputs[1].default_value=a;n.inputs[2].default_value=b;return n.outputs[0]
    # worn edges: where the rounded normal leaves the true one. Dirt: where little light gets in
    bev=val(nd('ShaderNodeBevel',samples=6),'Radius',.012);geo=nd('ShaderNodeNewGeometry');dot=nd('ShaderNodeVectorMath',operation='DOT_PRODUCT');lk(bev.outputs[0],dot.inputs[0]);lk(geo.outputs['Normal'],dot.inputs[1]);n1=noise(7);n2=noise(34)
    edge=ramp(dot.outputs['Value'],.985,.80);edge=math_('MULTIPLY',edge,ramp(n2,.25,.55))
    ao=val(nd('ShaderNodeAmbientOcclusion',samples=6),'Distance',.09);dirt=ramp(ao.outputs['AO'],.86,.30);dirt=math_('MULTIPLY',dirt,ramp(n1,.15,.55))
    bump=val(val(nd('ShaderNodeBump'),'Strength',.25),'Distance',.012);lk(bev.outputs[0],bump.inputs['Normal'])
    def base(c,r): (lk(c,P.inputs['Base Color']) if not isinstance(c,tuple) else val(P,'Base Color',(*c,1)));(lk(r,P.inputs['Roughness']) if not isinstance(r,(int,float)) else val(P,'Roughness',r))
    if kind in('steel','gold','bronze','iron','metal'):
        lo,mid,hi,r0,r1=dict(steel=((.035,.032,.034),(.50,.53,.58),(1,1,1),.20,.42),gold=((.07,.022,.006),(.78,.47,.13),(1,.86,.5),.20,.40),bronze=((.05,.028,.014),(.42,.23,.10),(.95,.68,.36),.28,.5),iron=((.012,.011,.012),(.115,.115,.125),(.72,.74,.78),.30,.55),metal=((.02,.015,.015),(.9,.9,.9),(1,.97,.92),.24,.46))[kind]
        tint=mixc(.0 if kind=='gold' else .42,mid,mixc(1,col,mid,'MULTIPLY') if kind!='gold' else mid) if kind!='steel' else mixc(.62,mid,mixc(.35,col,(.6,.6,.62)))
        if kind=='metal': tint=mixc(.12,col,(.8,.8,.8))
        c=mixc(ramp(n1,.30,.72),mixc(.45,tint,lo),tint);c=mixc(math_('MULTIPLY',dirt,.92),c,lo);c=mixc(edge,c,hi);r=math_('ADD',math_('MULTIPLY',n1,r1-r0+.12),r0-.08);r=math_('SUBTRACT',r,math_('MULTIPLY',edge,.16));base(c,r);val(P,'Metallic',1.0)
        s=noise(60,3,.7,(9,.5,9)) if kind=='steel' else noise(16,4,.6);lk(s,bump.inputs['Height']);bump.inputs['Strength'].default_value=.10 if kind=='steel' else .30
    elif kind=='gem':
        lw=val(nd('ShaderNodeLayerWeight'),'Blend',.45);f=lw.outputs['Facing'];c=mixc(ramp(f,.05,.8),mixc(.05,col,(1,1,1)),mixc(.80,col,(.0,.0,.01)));base(c,.05);val(P,'Coat Weight',1);val(P,'Coat Roughness',.02);val(P,'IOR',1.9);lk(col,P.inputs['Emission Color']);lk(math_('MULTIPLY',ramp(f,.65,.0),.42,False),P.inputs['Emission Strength'])
    elif kind=='glow':
        lw=val(nd('ShaderNodeLayerWeight'),'Blend',.5);f=lw.outputs['Facing'];lk(mixc(ramp(f,.55,.0),col,mixc(.16,col,(1,1,1))),P.inputs['Emission Color']);val(P,'Emission Strength',.80*glow);base((0,0,0),.6)
    elif kind=='fire': # thin at its rim, torn by a noise that runs upwards, hottest where it is thick
        lw=val(nd('ShaderNodeLayerWeight'),'Blend',.5);f=lw.outputs['Facing'];n=noise(3.2,4,.55,(2.2,2.2,.8));d=math_('MULTIPLY',ramp(f,.92,.30),ramp(n,.22,.52));e=nd('ShaderNodeEmission');lk(mixc(ramp(d,.55,1.0),mixc(.25,col,(0,0,0)),mixc(.22,col,(1,1,.9))),e.inputs[0]);e.inputs[1].default_value=.62*glow
        tr=nd('ShaderNodeBsdfTransparent');ms=nd('ShaderNodeMixShader');lk(d,ms.inputs[0]);lk(tr.outputs[0],ms.inputs[1]);lk(e.outputs[0],ms.inputs[2]);lk(ms.outputs[0],out.inputs[0]);_M[key]=m;return m
    elif kind=='glass':
        lw=val(nd('ShaderNodeLayerWeight'),'Blend',.35);f=lw.outputs['Facing'];base(mixc(ramp(f,.2,.95),mixc(.55,col,(0,0,.01)),mixc(.25,col,(1,1,1))),.04);val(P,'Coat Weight',1);val(P,'IOR',1.6);lk(col,P.inputs['Emission Color']);lk(math_('MULTIPLY',ramp(f,.8,.1),.30,False),P.inputs['Emission Strength'])
    else:
        r,st,sc,k=dict(leather=(.55,.5,28,.55),wood=(.55,.35,10,.6),lacquer=(.30,.10,20,.35),cloth=(.85,.3,60,.45),parch=(.8,.25,14,.5),bone=(.5,.3,18,.5),stone=(.8,.7,12,.6),fur=(.85,.8,30,.5),jade=(.18,.05,8,.3),enamel=(.14,.04,14,.3),pearl=(.16,.02,6,.05),wax=(.35,.15,9,.35),sand=(.8,.6,60,.45),void=(.25,.05,8,.5),mask=(.30,.10,9,.35),horn=(.28,.08,14,.4))[kind]
        n=noise(sc,6,.65,(5,.7,5) if kind=='wood' else (9,9,2.2) if kind=='fur' else None);c=mixc(ramp(n,.28,.74),mixc(k+.15,col,mixc(.85,col,(.01,.006,.006))),col);c=mixc(dirt,c,mixc(.88,col,(.008,.005,.005)));c=mixc(math_('MULTIPLY',edge,.55 if kind!='cloth' else .15),c,mixc(.5,col,(1,.95,.86)));base(c,r);lk(n,bump.inputs['Height']);bump.inputs['Strength'].default_value=st
        if kind in('lacquer','jade','enamel','pearl','wax','mask'): val(P,'Coat Weight',.7);val(P,'Coat Roughness',.08)
        if kind=='jade': val(P,'Subsurface Weight',.35);val(P,'Subsurface Scale',.05);P.inputs['Subsurface Radius'].default_value=(.4,1,.6)
        if kind=='cloth': val(P,'Sheen Weight',.4)
    lk(bump.outputs[0],P.inputs['Normal']);_M[key]=m;return m
G=lambda p:(p[0],-p[2],p[1])
def build(ps,ox=0,oy=0,name='x'):
    for p in ps:
        if not len(p.F): continue
        me=bpy.data.meshes.new(name);me.from_pydata([G(v) for v in p.V],[],[tuple(f) for f in p.F]);me.validate();me.update()
        at=me.color_attributes.new('c','FLOAT_COLOR','POINT')
        if len(me.vertices)==len(p.C): at.data.foreach_set('color',[x for c in p.C for x in (*[max(0,min(1,y))**2.2 for y in c],1)])
        o=bpy.data.objects.new(name,me);me.materials.append(material(getattr(p,'m',None) or guess(p)));bpy.context.collection.objects.link(o);o.location=(ox,0,oy)
        for f in me.polygons: f.use_smooth=True
        try: me.set_sharp_from_angle(angle=math.radians(min(p.sharp,60)))
        except Exception: pass
def stage(px,samples=40,warm=(1,.86,.66),cold=(.42,.62,1),fire=(1,.36,.10)):
    _M.clear();bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.samples=samples;S.cycles.use_denoising=True;S.cycles.device='CPU';S.cycles.max_bounces=5
    S.view_settings.view_transform='AgX';S.view_settings.look='AgX - High Contrast';S.view_settings.exposure=.55;S.render.film_transparent=True;S.render.image_settings.color_mode='RGBA';S.render.image_settings.color_depth='16'
    w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;N=w.node_tree.nodes;bg=N['Background'];g=N.new('ShaderNodeTexGradient');t=N.new('ShaderNodeTexCoord');mp=N.new('ShaderNodeMapping');r=N.new('ShaderNodeValToRGB');mp.inputs['Rotation'].default_value=(0,math.radians(-90),0);mp.inputs['Location'].default_value=(.5,0,0);mp.inputs['Scale'].default_value=(.5,.5,.5)
    L=w.node_tree.links.new;L(t.outputs['Generated'],mp.inputs[0]);L(mp.outputs[0],g.inputs[0]);L(g.outputs[0],r.inputs[0]);L(r.outputs[0],bg.inputs[0]);r.color_ramp.elements[0].color=(.05,.022,.012,1);r.color_ramp.elements[1].color=(.10,.13,.19,1);bg.inputs[1].default_value=.55
    def area(at,to,size,e,c,sy=None):
        l=bpy.data.lights.new('a','AREA');l.energy=e;l.color=c;l.size=size;l.shape='RECTANGLE';l.size_y=sy or size;o=bpy.data.objects.new('a',l);o.location=at;d=Vector(to)-Vector(at);o.rotation_euler=d.to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(o)
    area((-1.5,-1.7,1.7),(0,0,0),.9,46,warm);area((-.35,-2.6,.35),(0,0,0),.35,7,(1,.95,.9),2.4);area((-.9,-3.4,1.5),(0,0,0),2.6,20,(1,.90,.78),1.5);area((1.7,1.1,.9),(0,0,0),.5,60,cold,1.8);area((-1.6,1.2,-.3),(0,0,0),.35,26,cold,1.6);area((.5,-1.2,-1.9),(0,0,0),1.1,11,fire)
    c=bpy.data.cameras.new('c');c.type='ORTHO';c.ortho_scale=1.16;o=bpy.data.objects.new('c',c);o.location=(0,-6,0);o.rotation_euler=(math.radians(90),0,0);bpy.context.collection.objects.link(o);S.camera=o
    S.render.resolution_x=S.render.resolution_y=px;S.render.threads_mode='FIXED';S.render.threads=int(os.environ.get('TH','2'));return S
def pose(ps,ry=-16,rx=-8,rz=0,fit=1.0):
    ps=[p.copy() if not hasattr(p,'m') else _cp(p) for p in flat(ps)]
    for p in ps: p.rot(0,ry,0).rot(0,0,rz).rot(rx,0,0)
    V=np.vstack([p.V for p in ps]);lo,hi=V.min(0),V.max(0);m=(lo+hi)/2;k=fit/max(hi[0]-lo[0],hi[1]-lo[1])
    for p in ps: p.V=(p.V-m)*k
    return ps
def _cp(p): q=p.copy();q.m=p.m;q.metal=getattr(p,'metal',False);return q
def rich(raw,c,w=.72): # light from the film-like picture, hue from the plain one (the film pales whatever glows)
    import cv2;f=raw[:-4]+'_n.png'
    if not os.path.exists(f): return c
    n=cv2.imread(f,-1).astype(np.float32)[...,:3]/65535;L=A([.10,.62,.28]);l=(c*L).sum(-1,keepdims=True);q=np.clip(n*l/np.maximum((n*L).sum(-1,keepdims=True),.004),0,1.6);q=np.clip(q,0,1);s=(n.max(-1,keepdims=True)-n.min(-1,keepdims=True));w=w+(1-w)*np.clip(s*1.6,0,1);return np.clip(c+(q-c)*w,0,1)
def finish(raw,px=128): # a painter's last hand: richer, crisper, the light of glowing things spills, a thin dark line round it
    import cv2
    a=cv2.imread(raw,-1).astype(np.float32)/65535;k=a[...,3:];c=a[...,:3];n=a.shape[0];c=rich(raw,c);g=c.mean(-1,keepdims=True);c=g+(c-g)*1.10;c=np.clip(c,0,1);c=c*c*(3-2*c)*.42+c*.58
    b=cv2.GaussianBlur(c*k,(0,0),n/90);c=np.clip(c+(c-b/np.maximum(cv2.GaussianBlur(k,(0,0),n/90)[...,None],.05))*.55*k,0,1)
    hot=np.clip(c.max(-1,keepdims=True)-.80,0,1)*5*np.clip((c.max(-1,keepdims=True)-c.min(-1,keepdims=True))*2.2,0,1);sp=cv2.GaussianBlur(c*k*hot,(0,0),n/28)*.55
    pm=np.clip(c+sp,0,1)*k;ink=cv2.GaussianBlur(cv2.dilate(k[...,0],cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(max(3,n//42)|1,)*2)),(0,0),n/170);ink=np.maximum(ink*.86,k[...,0]);sh=cv2.GaussianBlur(k[...,0],(0,0),n/26)*.42;al=np.maximum(ink,sh)
    o=np.dstack([pm+A([.012,.010,.012])*(1-k)*al[...,None]+sp*(1-k)*.9,np.clip(np.maximum(al,sp.max(-1)*1.0),0,1)]);o=cv2.resize(o.astype(np.float32),(px,px),interpolation=cv2.INTER_AREA);o[...,:3]/=np.maximum(o[...,3:],1e-3);return np.clip(o*255+.5,0,255).astype(np.uint8)
def shoot(things,out,px=128,raw=320,samples=40):
    import cv2;os.makedirs(out,exist_ok=True)
    for n,(ps,kw) in things.items():
        S=stage(raw,samples);build(pose(ps,**kw));f=f'{out}/_{n}.png';S.render.filepath=f
        try: bpy.ops.render.render(write_still=True);S.view_settings.look='None';S.view_settings.view_transform='Khronos PBR Neutral';S.view_settings.exposure=-.2;bpy.data.images['Render Result'].save_render(f[:-4]+'_n.png',scene=S);cv2.imwrite(f'{out}/{n}.png',finish(f,px))
        except Exception as e: print('BAD',n,e,flush=True)
        if not os.environ.get('RAW'): [os.remove(q) for q in(f,f[:-4]+'_n.png') if os.path.exists(q)]
