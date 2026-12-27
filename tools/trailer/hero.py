# the hero of the trailer: white hair, black clothes, a long blue scarf. Built from soft blocks, like a Roblox body.
from lib import *
import bmesh
C=dict(cloth=(.035,.036,.05),skin=(.62,.40,.27),hair=(.86,.88,.95),wrap=(.45,.42,.38),blue=(.02,.12,.55),steel=(.6,.65,.75),gold=(.8,.5,.12),dark=(.012,.012,.02),plate=(.10,.11,.15))
def mt(n,rough=.6,metal=0,glow=0):
    M=bpy.data.materials.new('h_'+n);M.use_nodes=True;b=M.node_tree.nodes['Principled BSDF'];c=C[n] if n in C else (1,1,1);b.inputs['Base Color'].default_value=(*c,1);b.inputs['Roughness'].default_value=rough;b.inputs['Metallic'].default_value=metal
    if glow: b.inputs['Emission Color'].default_value=(.35,.75,1,1);b.inputs['Emission Strength'].default_value=glow
    if FOG: foggy(M)
    return M
class Hero:
    def __init__(s,sc,scale=1):
        s.sc=sc;s.r=bpy.data.objects.new('hero',None);sc.collection.objects.link(s.r);s.o=[];s.m=dict(cloth=mt('cloth',.75),skin=mt('skin',.5),hair=mt('hair',.45),wrap=mt('wrap',.8),blue=mt('blue',.7),steel=mt('steel',.25,1),gold=mt('gold',.35,1),dark=mt('dark',.5),plate=mt('plate',.3,.8),eye=mt('eye',.5,0,14));s.scarf=[]
    def box(s,size,M,m,bev=.09,taper=1):
        b=bmesh.new();bmesh.ops.create_cube(b,size=1)
        for v in b.verts:
            k=taper if v.co.z<0 else 1;v.co=Vector((v.co.x*size[0]*k,v.co.y*size[1]*k,v.co.z*size[2]))
        bmesh.ops.bevel(b,geom=b.edges[:]+b.verts[:],offset=min(bev,min(size)*.45),segments=3,affect='EDGES',profile=.6);me=bpy.data.meshes.new('b');b.to_mesh(me);b.free()
        for p in me.polygons: p.use_smooth=True
        me.materials.append(s.m[m]);o=bpy.data.objects.new('b',me);o.parent=s.r;o.matrix_local=M;s.sc.collection.objects.link(o);s.o.append(o);return o
    def limb(s,a,b,w,d,m,over=.12,taper=.86):
        a,b=Vector(a),Vector(b);v=b-a;z=(-v).normalized();f=Vector((0,1,0)) if abs(z.y)<.9 else Vector((0,0,1));x=f.cross(z).normalized();y=z.cross(x);M=Matrix((x,y,z)).transposed().to_4x4();M.translation=(a+b)/2;return s.box((w,d,v.length+over),M,m,taper=taper)
    def mesh(s,V,F,m,smooth=True):
        me=bpy.data.meshes.new('q');me.from_pydata([tuple(v) for v in V],[],F);me.materials.append(s.m[m]);o=bpy.data.objects.new('q',me);o.parent=s.r;s.sc.collection.objects.link(o)
        if smooth:
            for p in me.polygons: p.use_smooth=True
        s.o.append(o);return o
    def spike(s,a,b,w,m,n=5):
        a,b=Vector(a),Vector(b);z=(b-a).normalized();x=z.cross(Vector((.3,.2,1))).normalized();y=z.cross(x);V=[a+(x*math.cos(i*math.tau/n)+y*math.sin(i*math.tau/n)*.6)*w for i in range(n)];mid=a.lerp(b,.55)+Vector((0,0,w*.35));V+=[mid+(x*math.cos(i*math.tau/n)+y*math.sin(i*math.tau/n)*.6)*w*.7 for i in range(n)]+[b];F=[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]+[(n+i,n+(i+1)%n,2*n) for i in range(n)];return s.mesh(V,F,m)
    def head(s,p,pitch=0,yaw=0):
        n=len(s.o);R=Matrix.Translation(Vector(p))@Matrix.Rotation(yaw,4,'Z')@Matrix.Rotation(pitch,4,'X')
        s.box((1.12,1.08,1.14),R@Matrix.Translation((0,0,.55)),'skin',.34);s.box((1.17,1.13,.56),R@Matrix.Translation((0,0,.29)),'dark',.24)
        for x in(-.24,.24): s.box((.2,.05,.11),R@Matrix.Translation((x,.545,.68)),'eye',.03)
        s.box((1.22,.98,.95),R@Matrix.Translation((0,-.14,.78)),'hair',.36);s.box((1.2,.5,.8),R@Matrix.Translation((0,-.42,.45)),'hair',.24)
        rnd=__import__('random').Random(4)
        for i in range(74):
            a=rnd.uniform(0,math.tau);e=rnd.uniform(-.55,1.45);d=Vector((math.cos(a)*math.cos(e),math.sin(a)*math.cos(e),math.sin(e)))
            if d.y>.3 and e<.62: continue
            c=Vector((0,-.02,.66));q=c+Vector((d.x*.56,d.y*.55,d.z*.5));t=q+d*rnd.uniform(.28,.55)+Vector((0,-.18,-.12 if e<.5 else .1));s.spike(R@q,R@t,rnd.uniform(.17,.25),'hair')
        for x in(-.42,-.2,.03,.26,.45): s.spike(R@Vector((x,.42,1.12)),R@Vector((x*1.05+.05,.66,.80-abs(x)*.2)),.15,'hair')
        return R
    def cloth(s,anchor,width,length,seg,fn,m='blue',torn=True,cols=7):
        'a strip that is recomputed every frame: fn(v along, u across, t) -> place'
        rnd=__import__('random').Random(int(length*100));cut=[1-(rnd.uniform(0,.26) if torn else 0) for _ in range(cols+1)];V=[(0,0,0)]*((seg+1)*(cols+1));F=[(j*(cols+1)+i,j*(cols+1)+i+1,(j+1)*(cols+1)+i+1,(j+1)*(cols+1)+i) for j in range(seg) for i in range(cols)];o=s.mesh(V,F,m);s.scarf.append((o,seg,cols,cut,fn))
    def tick(s,t):
        for o,seg,cols,cut,fn in s.scarf:
            co=[]
            for j in range(seg+1):
                for i in range(cols+1): co+=list(fn(j/seg*cut[i],i/cols-.5,t))
            o.data.vertices.foreach_set('co',co);o.data.update()
def sword(s,H,M,long=4.4):
    'a straight blade, point down along -z of M'
    w=.21;V=[M@Vector(v) for v in((-w,0,0),(0,-.06,0),(w,0,0),(0,.06,0),(-w*.86,0,-long+.5),(0,-.05,-long+.4),(w*.86,0,-long+.5),(0,.05,-long+.4),(0,0,-long))];H.mesh(V,[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,8),(5,6,8),(6,7,8),(7,4,8)],'steel',False)
    H.box((1.15,.22,.16),M@Matrix.Translation((0,0,.05)),'gold',.05);H.box((.2,.2,1.25),M@Matrix.Translation((0,0,.75)),'dark',.06);H.box((.3,.3,.24),M@Matrix.Translation((0,0,1.45)),'gold',.08)
def torso(H,hip,chest,lean):
    H.limb(chest,hip,1.75,1.0,'cloth',.3,.8);d=(Vector(chest)-Vector(hip)).normalized();c=Vector(chest);H.limb(c+d*.12,c-d*.95,1.85,1.12,'plate',0,.86);H.limb(Vector(hip)+d*.28,Vector(hip)-d*.05,1.6,1.06,'wrap',0,1)
    for x in(-1,1): H.box((.75,.95,.42),Matrix.Translation(c+Vector((x*1.12,0,.02)))@Matrix.Rotation(x*.35,4,'Y'),'plate',.16)
def kneel(sc,at,yaw,scale=1):
    H=Hero(sc);hip=Vector((0,-.35,1.55));ch=Vector((0,.22,3.25));torso(H,hip,ch,0)
    H.limb((-.45,-.2,1.5),(-.55,1.35,1.95),.78,.8,'cloth');H.limb((-.55,1.35,1.95),(-.55,1.2,.25),.68,.7,'wrap');H.box((.75,1.25,.42),Matrix.Translation((-.55,1.45,.2)),'dark',.14)
    H.limb((.45,-.2,1.45),(.6,.75,.35),.78,.8,'cloth');H.limb((.6,.75,.32),(.6,-1.05,.3),.66,.62,'wrap');H.box((.7,.45,.95),Matrix.Translation((.6,-1.25,.45)),'dark',.14)
    hl=Vector((0,2.05,3.05));sh=Matrix.Translation((0,2.05,2.35))@Matrix.Rotation(.05,4,'X');sword(sc,H,sh,2.75)
    for x in(-1,1): e=Vector((x*1.28,1.15,2.35));H.limb(ch+Vector((x*1.05,0,-.1)),e,.6,.62,'cloth');H.limb(e,hl+Vector((x*.1,-.05,.12*x)),.5,.52,'wrap')
    H.head(ch+Vector((0,.2,.2)),-.5);nk=ch+Vector((0,-.05,.28));wrapscarf(H,nk);w=Vector((-.9,-.65,.15))
    for k,(q,l) in enumerate(((-.35,7.2),(.3,5.6))): H.cloth(None,1,l,16,tail(nk+Vector((q,-.55,.05)),Vector((-.72+.3*k,-.75,.02+.16*k)),l,.95,k*1.7))
    H.cloth(None,1,2.2,8,lambda v,u,t:Vector((u*1.5*(1+.25*v),-.72-.35*v-.25*v*math.sin(t*2+u*3),1.75-1.6*v+.05*math.sin(t*3+v*4+u*5))),'blue')
    fin(H,at,yaw,scale);return H.tick
def tail(a,d,l,w,ph):
    d=d.normalized();sd=d.cross(Vector((0,0,1))).normalized();up=sd.cross(d)
    def f(v,u,t):
        s=v*l;am=.10+.62*v;y=math.sin(t*3.1-v*6.2+ph)*am+math.sin(t*5.3-v*10+ph*2)*am*.35;return a+d*s+up*(y*.75-.32*v*v*l*.35)+sd*(math.sin(t*2.3-v*4+ph)*am*.8)+(up*math.cos(.4+.5*math.sin(t*2-v*5))+sd*math.sin(.4+v))*u*w*(1-.25*v)
    return f
def wrapscarf(H,p):
    for i,(r,z) in enumerate(((.98,.0),(.9,.2),(.8,.36))):
        n=22;V=[];F=[]
        for k in range(n):
            a=k*math.tau/n
            for j in range(8): b=j*math.tau/8;rr=.19+.02*math.sin(a*5+i);V.append(p+Vector((math.cos(a)*(r+rr*math.cos(b))*.92,math.sin(a)*(r+rr*math.cos(b))*.86+.06,z-.12+rr*math.sin(b)*.8+.07*math.sin(a*2+i))))
        for k in range(n):
            for j in range(8): F.append((k*8+j,((k+1)%n)*8+j,((k+1)%n)*8+(j+1)%8,k*8+(j+1)%8))
        H.mesh(V,F,'blue')
def fin(H,at,yaw,scale): H.r.matrix_world=Matrix.Translation(at)@Matrix.Rotation(yaw,4,'Z')@Matrix.Scale(scale,4);H.tick(0)
def stand(sc,at,yaw,scale=1):
    H=Hero(sc);hip=Vector((0,0,2.35));ch=Vector((0,.05,4.1));torso(H,hip,ch,0)
    for x,y in((-1,.25),(1,-.3)): k=Vector((x*.62,y+.12,1.3));H.limb((x*.45,0,2.3),k,.8,.82,'cloth');H.limb(k,(x*.75,y,.3),.7,.7,'wrap');H.box((.75,1.2,.42),Matrix.Translation((x*.77,y+.2,.2)),'dark',.14)
    e=Vector((-1.5,-.15,2.9));H.limb(ch+Vector((-1.05,0,-.1)),e,.6,.62,'cloth');H.limb(e,(-1.55,.35,1.95),.5,.52,'wrap')
    e=Vector((1.55,-.1,2.95));hd=Vector((1.75,.45,2.1));H.limb(ch+Vector((1.05,0,-.1)),e,.6,.62,'cloth');H.limb(e,hd,.5,.52,'wrap');sword(sc,H,Matrix.Translation(hd)@Matrix.Rotation(-1.0,4,'X')@Matrix.Rotation(.35,4,'Y')@Matrix.Rotation(math.pi/2,4,'Z')@Matrix.Translation((0,0,-.7)),4.3)
    H.head(ch+Vector((0,.02,.25)),.06);nk=ch+Vector((0,-.05,.28));wrapscarf(H,nk)
    for k,(q,l) in enumerate(((-.35,8),(.3,6.2))): H.cloth(None,1,l,18,tail(nk+Vector((q,-.55,.05)),Vector((-1.0+.15*k,-.55,.10+.12*k)),l,1.0,k*1.7))
    H.cloth(None,1,2.4,8,lambda v,u,t:Vector((u*1.7*(1+.3*v)-.4*v*v,-.6-.5*v-.3*v*math.sin(t*2+u*3),2.55-1.9*v+.06*math.sin(t*3+v*4+u*5))),'blue')
    fin(H,at,yaw,scale);return H.tick
if __name__=='__main__':
    s=scene(900,500,24,16);sky(s,(.05,.06,.09),(.3,.32,.36),.8);bpy.ops.mesh.primitive_plane_add(size=400);bpy.context.object.data.materials.append(mt('wrap',.9))
    kneel(s,Vector((-4,0,0)),.5)(.7);stand(s,Vector((4,0,0)),2.7)(.7);light(s,'SUN',(-20,-20,18),(0,0,0),(1,.85,.7),5,.02);light(s,'AREA',(0,16,8),(0,0,3),(.7,.8,1),900,8)
    c=camera(s,42);aim(c,(0,17,4.4),(0,0,2.7));s.render.filepath=S+'tr/out/hero.exr';bpy.ops.render.render(write_still=True)
