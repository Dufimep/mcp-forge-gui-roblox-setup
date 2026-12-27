# the awakening: a field of swords in the mist, a kneeling ninja, and the guardian that rises out of the smoke behind them
import sys,time,random;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from lib import *
import hero,bmesh
from mathutils import noise
E=lambda u:max(0,min(1,u))**2*(3-2*max(0,min(1,u)))
def ground(s):
    b=bmesh.new();bmesh.ops.create_grid(b,x_segments=170,y_segments=170,size=90)
    for v in b.verts:
        r=math.hypot(v.co.x,v.co.y);n=noise.fractal(v.co*.09,1,2.1,5)*1.5+noise.fractal(v.co*.5,1,2,3)*.22;v.co.z=n*min(1,max(0,(r-2.5)/9))+max(0,r-34)*.05*(1+noise.noise(v.co*.05))-(.05 if r<3 else 0)
    me=bpy.data.meshes.new('g');b.to_mesh(me);b.free();o=bpy.data.objects.new('g',me);s.collection.objects.link(o);a=me.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',[1.0]*(len(me.vertices)*4));me.materials.append(mat((.27,.27,.29),'Rock',0));return o
def rocks(s,rnd):
    for i in range(26):
        a=rnd.uniform(0,math.tau);r=rnd.uniform(15,46);sc=rnd.uniform(.7,3.2)*(1+r/40);b=bmesh.new();bmesh.ops.create_icosphere(b,subdivisions=3,radius=1);sd=Vector((i*7.1,0,0))
        for v in b.verts: v.co*=1+.55*noise.fractal(v.co*1.1+sd,1,2,4)
        me=bpy.data.meshes.new('r');b.to_mesh(me);b.free();me.color_attributes.new('Col','FLOAT_COLOR','POINT').data.foreach_set('color',[1.0]*(len(me.vertices)*4));me.materials.append(mat((.2,.2,.22),'Rock',0));o=bpy.data.objects.new('r',me);o.matrix_world=Matrix.Translation((math.cos(a)*r,math.sin(a)*r,-.2))@Matrix.Diagonal((sc,sc*.8,sc*rnd.uniform(.6,2.1),1));s.collection.objects.link(o)
def swords(s,rnd,H):
    for i in range(60):
        a=rnd.uniform(0,math.tau);r=rnd.uniform(6.5,38)
        if abs(math.cos(a)*r)<4 and math.sin(a)*r>0 : r+=9
        if any((Vector((math.cos(a)*r,math.sin(a)*r))-Vector(q)).length<5.5 for q in((-13,33),(-8,26),(10.5,7.2),(7.5,6.4),(-2,20),(0,23),(-9,29))): continue
        z=noise.fractal(Vector((math.cos(a)*r,math.sin(a)*r,0))*.09,1,2.1,5)*1.5;k=rnd.uniform(1.1,1.9);M=Matrix.Translation((math.cos(a)*r,math.sin(a)*r,z+2.3*k))@Matrix.Rotation(rnd.uniform(-.38,.38),4,'X')@Matrix.Rotation(rnd.uniform(-.38,.38),4,'Y')@Matrix.Rotation(rnd.uniform(0,3),4,'Z')@Matrix.Scale(k,4);hero.sword(s,H,M,3.6)
class Ghost:
    def __init__(g,s,name,h,at,folder='Guardians'):
        f=fig(folder,name);b=f['base'];k=h/f['h'];M=Matrix.Translation(at)@Matrix.Scale(k,4)@Matrix.Translation(-P(*b));g.m=bpy.data.materials.new('ghost');g.m.use_nodes=True;g.m.surface_render_method='BLENDED';N=g.m.node_tree.nodes;L=g.m.node_tree.links;N.clear()
        def m(op,a,b=None,c=None):
            q=N.new('ShaderNodeMath');q.operation=op
            for j,v in enumerate((a,b,c)):
                if v is None: continue
                if isinstance(v,(int,float)): q.inputs[j].default_value=v
                else: L.new(v,q.inputs[j])
            return q.outputs[0]
        ge=N.new('ShaderNodeNewGeometry');sx=N.new('ShaderNodeSeparateXYZ');L.new(ge.outputs['Position'],sx.inputs[0]);mp=N.new('ShaderNodeMapping');mp.inputs['Scale'].default_value=(1/h*5,1/h*5,1/h*1.7);L.new(ge.outputs['Position'],mp.inputs[0]);n=N.new('ShaderNodeTexNoise');n.noise_dimensions='4D';n.inputs['Detail'].default_value=6;n.inputs['Distortion'].default_value=1.6;n.inputs['Scale'].default_value=1.5;L.new(mp.outputs[0],n.inputs['Vector']);g.map,g.n=mp,n
        lw=N.new('ShaderNodeLayerWeight');lw.inputs[0].default_value=.35;edge=m('POWER',lw.outputs['Facing'],1.5);wisp=N.new('ShaderNodeMapRange');wisp.interpolation_type='SMOOTHSTEP';wisp.inputs['From Min'].default_value=.38;wisp.inputs['From Max'].default_value=.66;L.new(n.outputs[0],wisp.inputs['Value']);hi=m('DIVIDE',m('SUBTRACT',sx.outputs[2],at[2]),h);g.top=N.new('ShaderNodeValue');g.k=N.new('ShaderNodeValue');rise=N.new('ShaderNodeMapRange');rise.interpolation_type='SMOOTHSTEP';L.new(m('ADD',hi,m('MULTIPLY',m('SUBTRACT',n.outputs[0],.5),.55)),rise.inputs['Value']);L.new(g.top.outputs[0],rise.inputs['From Max']);L.new(m('SUBTRACT',g.top.outputs[0],.22),rise.inputs['From Min']);rise.inputs['To Min'].default_value=1;rise.inputs['To Max'].default_value=0
        low=N.new('ShaderNodeMapRange');low.interpolation_type='SMOOTHSTEP';low.inputs['From Min'].default_value=.02;low.inputs['From Max'].default_value=.45;low.inputs['To Min'].default_value=.12;L.new(hi,low.inputs['Value'])
        body=m('ADD',.80,m('MULTIPLY',wisp.outputs[0],.2));al=m('MINIMUM',m('MULTIPLY',m('MULTIPLY',m('MULTIPLY',body,rise.outputs[0]),low.outputs[0]),g.k.outputs[0]),.97)
        nd=N.new('ShaderNodeVectorMath');nd.operation='DOT_PRODUCT';L.new(ge.outputs['Normal'],nd.inputs[0]);nd.inputs[1].default_value=Vector((-.55,.35,.75)).normalized();form=m('POWER',m('MULTIPLY',m('ADD',nd.outputs['Value'],1),.5),2.2);br=m('ADD',.035,m('ADD',m('MULTIPLY',m('POWER',lw.outputs['Facing'],2.2),1.15),m('MULTIPLY',form,.42)));br=m('MULTIPLY',br,m('ADD',.45,m('MULTIPLY',wisp.outputs[0],.95)))
        g.e=N.new('ShaderNodeEmission');g.e.inputs[0].default_value=(.80,.90,1,1);g.gl=N.new('ShaderNodeValue');L.new(m('MULTIPLY',br,g.gl.outputs[0]),g.e.inputs[1]);t=N.new('ShaderNodeBsdfTransparent');mx=N.new('ShaderNodeMixShader');L.new(al,mx.inputs[0]);L.new(t.outputs[0],mx.inputs[1]);L.new(g.e.outputs[0],mx.inputs[2]);o=N.new('ShaderNodeOutputMaterial');L.new(mx.outputs[0],o.inputs['Surface'])
        g.eye=bpy.data.materials.new('geye');g.eye.use_nodes=True;Q=g.eye.node_tree.nodes;R=g.eye.node_tree.links;Q.clear();g.ee=Q.new('ShaderNodeEmission');g.ee.inputs[0].default_value=(.22,.55,1,1);tt=Q.new('ShaderNodeBsdfTransparent');g.em=Q.new('ShaderNodeMixShader');R.new(tt.outputs[0],g.em.inputs[1]);R.new(g.ee.outputs[0],g.em.inputs[2]);oo=Q.new('ShaderNodeOutputMaterial');R.new(g.em.outputs[0],oo.inputs['Surface']);g.o=[]
        for p in f['parts']:
            if p['m']=='ForceField': continue
            for o in put([p]):
                me=o.data.copy();me.materials.clear();me.materials.append(g.m);me.materials.append(g.eye);W=o.matrix_world;hit=[q.index for q in me.polygons if p['m']=='Neon' and (lambda c:abs(c.x)<.8 and c.y>.8 and 11.5<c.z<12.05)(W@q.center)] if name=='eclipse' else [];o.data=me
                for q in hit: me.polygons[q].material_index=1
                o.matrix_world=M@o.matrix_world;o.visible_shadow=False;g.o.append((o,o.matrix_world.copy(),p))
        g.at=Vector(at);g.h=h;g.M=M
    def set(g,t,top,k,eye=0,glow=1.15):
        g.map.inputs['Location'].default_value=(0,0,-t*.35);g.n.inputs['W'].default_value=t*.16;g.top.outputs[0].default_value=top;g.k.outputs[0].default_value=k;g.gl.outputs[0].default_value=glow;g.ee.inputs[1].default_value=eye;g.em.inputs[0].default_value=min(1,eye)
GH='Guardians/eclipse'
SH=dict(m1=(4,30),m2=(3,40),m3=(3.5,25),m4=(2,50),m5=(1.5,38))
def build(k,w,h,sp):
    rnd=random.Random(11);s=scene(w,h,24,sp);sd=Vector((.10,-1,.20));setfog((.055,.06,.075),.0125,6,(.27,.29,.33),sd,.02,3.5);air(s,(.012,.014,.02),(.055,.06,.075),(.27,.29,.33),sd,1);s.cycles.transparent_max_bounces=40;ground(s);rocks(s,rnd);HS=hero.Hero(s);swords(s,rnd,HS);HS.r.matrix_world=Matrix()
    light(s,'SUN',sd*100,(0,0,0),(.92,.95,1),3.4,.05);light(s,'AREA',(-9,14,7),(0,0,2.5),(.75,.85,1),420,7);T=hero.kneel(s,Vector((0,0,.02)),0);g=Ghost(s,GH.split('/')[1],25,Vector((0,-13,-2.5)),GH.split('/')[0]);return s,T,g
def shot(k,u,sec):
    e=E(u)
    if k=='m1': return ((-13+5*u,33-7*u,3.2),(0,0,5.2),0),(.0,0,0,1)
    if k=='m2': return ((10.5-3*u,7.2-.8*u,1.5+.4*u),(-.5,-.3,3.5),0),(.0,0,0,1)
    if k=='m3': return ((-2.5+2*u,19+4*u,.9+.6*u),(0,-6,6.6+4.4*e),0),(-.05+1.35*e,min(1,u*2),0,1.15)
    if k=='m4': return ((1.6-.7*u,-1-2.6*u,17.6),(0,-13,18.9),.05-.05*u),(1.6,1,11*E((u-.35)*5),1.05)
    if k=='m5': return ((-2.2+.6*u,8.6-2.2*u,2.9),(0,0,4.4+.6*u),0),(1.6,1,9,1.25)
if __name__=='__main__':
    k=sys.argv[1];w,h,sp=[int(x) for x in sys.argv[3:6]]
    if len(sys.argv)>6: GH=sys.argv[6]
    sec,lens=SH[k];tot=int(sec*12)+2;s,T,g=build(k,w,h,sp);cam=camera(s,lens);fr=[int(float(sys.argv[2])*tot)] if '.' in sys.argv[2] else list(range(tot));os.makedirs(S+'tr/f/'+k,exist_ok=True);t0=time.time();base=dict(m1=0,m2=4,m3=7,m4=10.5,m5=12.5)[k]
    for i in fr:
        out=S+'tr/f/%s/%04d.exr'%(k,i) if len(fr)>1 else S+'tr/out/%s%s.exr'%(k,'_'+GH.split('/')[1] if len(sys.argv)>6 else '')
        if len(fr)>1 and os.path.exists(out): continue
        u=i/(tot-1);(e,to,ro),q=shot(k,u,sec);aim(cam,e,to,ro);T(base+i/12);T.__self__.m['eye'].node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=26*E((u-.3)*4) if k=='m5' else 0;g.set(base+i/12,*q);s.render.filepath=out;bpy.ops.render.render(write_still=True)
    print(k,len(fr),'frames',round(time.time()-t0,1),'s')
