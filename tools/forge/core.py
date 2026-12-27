"""Mesh workshop on top of Blender (bpy). Space: the game's own: x right, y up, front is -z, studs.
A Piece is a coloured mesh; a Figure hangs pieces on named joints and exports one mesh per joint and material."""
import bpy,bmesh,math,random
import numpy as np
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
from mathutils.geometry import tessellate_polygon
pi=math.pi
def rgb(*c): return tuple(x/255 for x in (c if len(c)==3 else c[0]))
def mix(a,b,t): return tuple(x+(y-x)*t for x,y in zip(a,b))
def dark(c,k=.45): return mix(c,(.10,.08,.17),k)
def light(c,k=.4): return mix(c,(1,1,1),k)
def V3(*p): return np.array(p,float)
def rotm(x=0,y=0,z=0): # degrees, same order as fromEulerAnglesYXZ
    x,y,z=map(math.radians,(x,y,z));cx,sx,cy,sy,cz,sz=math.cos(x),math.sin(x),math.cos(y),math.sin(y),math.cos(z),math.sin(z)
    return np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])@np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])

class Piece:
    R=None;tag=None # where a loose piece is rooted and what it is (hair, cloth, flame...): soft.py hangs those on their own joints
    def __init__(s,V,F,col=(.7,.7,.7),mat='solid',sharp=38):
        s.V=np.array(V,float).reshape(-1,3);s.F=[tuple(f) for f in F];s.mat=mat;s.sharp=sharp
        s.C=np.tile(np.array(col,float),(len(s.V),1)) if not callable(col) else np.array([col(p) for p in s.V],float);s.K=np.ones(len(s.F))
    def copy(s):
        p=Piece.__new__(Piece);p.V=s.V.copy();p.F=list(s.F);p.C=s.C.copy();p.K=s.K.copy();p.mat=s.mat;p.sharp=s.sharp;p.R=None if s.R is None else s.R.copy();p.tag=s.tag;return p
    def soft(s,tag,R=None):
        s.tag=tag
        if R is not None: s.R=np.array(R,float)
        return s
    def move(s,x=0,y=0,z=0):
        d=np.array([x,y,z]);s.V=s.V+d
        if s.R is not None: s.R=s.R+d
        return s
    def rot(s,x=0,y=0,z=0,at=(0,0,0)): a=np.array(at,float);m=rotm(x,y,z).T;s.V=(s.V-a)@m+a;s.R=None if s.R is None else (s.R-a)@m+a;return s
    def scale(s,x,y=None,z=None,at=(0,0,0)):
        a=np.array(at,float);k=np.array([x,x if y is None else y,x if z is None else z]);s.V=(s.V-a)*k+a;s.R=None if s.R is None else (s.R-a)*k+a
        if k.prod()<0: s.F=[f[::-1] for f in s.F]
        return s
    def mirror(s): p=s.copy();return p.scale(-1,1,1)
    def warp(s,fn): s.V=np.array([fn(p) for p in s.V],float);s.R=None if s.R is None else np.array(fn(s.R),float);return s
    def paint(s,fn): s.C=np.array([fn(p,c) for p,c in zip(s.V,s.C)],float);return s
    def shade(s,axis=1,lo=.75,hi=1.1): # a gradient along an axis of the piece
        a=s.V[:,axis];t=(a-a.min())/max(1e-6,np.ptp(a));s.C=np.clip(s.C*(lo+(hi-lo)*t)[:,None],0,1);return s
    def __add__(s,o):
        n=len(s.V);p=s.copy();p.V=np.vstack([s.V,o.V]);p.C=np.vstack([s.C,o.C]);p.F=s.F+[tuple(i+n for i in f) for f in o.F];p.K=np.concatenate([s.K,o.K]);return p
    def bm(s):
        b=bmesh.new();l=b.verts.layers.float_color.new('c');k=b.faces.layers.float.new('k')
        vs=[b.verts.new(v) for v in s.V]
        for v,c in zip(vs,s.C): v[l]=(*c,1)
        for f,q in zip(s.F,s.K):
            try: b.faces.new([vs[i] for i in f])[k]=q
            except ValueError: pass
        return b
    def back(s,b):
        b.verts.index_update();l=b.verts.layers.float_color['c'];k=b.faces.layers.float['k']
        s.V=np.array([v.co[:] for v in b.verts],float).reshape(-1,3);s.C=np.array([v[l][:3] for v in b.verts],float).reshape(-1,3)
        s.F=[tuple(v.index for v in f.verts) for f in b.faces];s.K=np.array([f[k] for f in b.faces]);b.free();return s
    def fix(s):
        b=s.bm();bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-4);bmesh.ops.recalc_face_normals(b,faces=b.faces);return s.back(b)
    def bevel(s,w=.05,ang=32,hi=1.35,seg=1): # chamfers the hard edges and paints them lighter, as a painter would
        b=s.bm();bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-4);bmesh.ops.recalc_face_normals(b,faces=b.faces)
        ed=[e for e in b.edges if len(e.link_faces)==2 and e.calc_face_angle(0)>math.radians(ang)]
        k=b.faces.layers.float['k']
        r=bmesh.ops.bevel(b,geom=ed,offset=w,offset_type='OFFSET',segments=seg,profile=.6,affect='EDGES',clamp_overlap=True,loop_slide=True)
        for f in r['faces']: f[k]=hi
        return s.back(b)
    def subdiv(s,n=1):
        me=bpy.data.meshes.new('s');me.from_pydata(s.V.tolist(),[],s.F);o=bpy.data.objects.new('s',me);bpy.context.collection.objects.link(o)
        m=o.modifiers.new('s','SUBSURF');m.levels=n;m.render_levels=n
        e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();V=[v.co[:] for v in e.vertices];F=[tuple(p.vertices) for p in e.polygons];c=s.C.mean(0)
        bpy.data.objects.remove(o);p=Piece(V,F,tuple(c),s.mat,s.sharp);s.__dict__.update(p.__dict__);return s
    def decimate(s,tris):
        me=bpy.data.meshes.new('d');me.from_pydata(s.V.tolist(),[],s.F);o=bpy.data.objects.new('d',me);bpy.context.collection.objects.link(o)
        n=sum(len(f)-2 for f in s.F);m=o.modifiers.new('d','DECIMATE');m.ratio=min(1,tris/n);m.use_collapse_triangulate=True
        e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();V=[v.co[:] for v in e.vertices];F=[tuple(p.vertices) for p in e.polygons];c=s.C.mean(0)
        bpy.data.objects.remove(o);p=Piece(V,F,tuple(c),s.mat,s.sharp);s.__dict__.update(p.__dict__);return s

# curves ------------------------------------------------------------------------------------------------------
def spline(pts,per=5):
    p=np.array(pts,float);n=len(p)
    if n<3: return np.array([p[0]+(p[-1]-p[0])*i/per for i in range(per+1)])
    out=[]
    for i in range(n-1):
        a,b,c,d=p[max(0,i-1)],p[i],p[i+1],p[min(n-1,i+2)]
        if i==0:a=2*b-c
        if i==n-2:d=2*c-b
        for j in range(per):
            t=j/per;out.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    out.append(p[-1]);return np.array(out)
def along(vals,n): # smooth values along n+1 samples
    v=np.array([(x,x) if np.isscalar(x) else x for x in vals],float);x=np.linspace(0,1,len(v));t=np.linspace(0,1,n+1)
    if len(v)<3: return np.stack([np.interp(t,x,v[:,i]) for i in range(v.shape[1])],1)
    s=spline(v,24);xs=np.linspace(0,1,len(s));return np.maximum(0,np.stack([np.interp(t,xs,s[:,i]) for i in range(v.shape[1])],1))
def ring(sides,e=2.0,rot=0): # superellipse: 2 round, 4 soft box, 1.2 diamond
    a=np.arange(sides)/sides*2*pi+rot;c,s=np.cos(a),np.sin(a);return np.stack([np.sign(c)*abs(c)**(2/e),np.sign(s)*abs(s)**(2/e)],1)
DIAMOND=np.array([(1,0),(.18,.8),(-.72,.55),(-1,0),(-.72,-.55),(.18,-.8)]) # a blade: edge at +x, thick spine
def loft(pts,rad,col=(.7,.7,.7),sides=8,per=4,e=2.0,sec=None,up=(0,0,1),twist=0,mat='solid',caps=True,sharp=38,tip=None):
    """a tube through pts; rad: list of r or (rx,ry); sec: a section outline; up: where the section's y points at the start"""
    c=spline(pts,per);n=len(c)-1;r=along(rad,n);sec=ring(sides,e) if sec is None else np.array(sec,float);m=len(sec)
    T=np.gradient(c,axis=0);T/=np.linalg.norm(T,axis=1)[:,None]+1e-9
    u=np.array(up,float);u=u-T[0]*u.dot(T[0])
    if np.linalg.norm(u)<1e-3: u=np.cross(T[0],[1,0,0])
    u/=np.linalg.norm(u);V=[];C=[]
    base=np.array(col,float);end=np.array(tip if tip else col,float)
    for i in range(n+1):
        if i: u=u-T[i]*u.dot(T[i]);u/=np.linalg.norm(u)+1e-9
        a=math.radians(twist)*i/n;s=np.cross(u,T[i]);x=s*math.cos(a)+u*math.sin(a);y=-s*math.sin(a)+u*math.cos(a)
        for q in sec: V.append(c[i]+x*q[0]*r[i,0]+y*q[1]*r[i,1]);C.append(base+(end-base)*(i/n))
    F=[]
    for i in range(n):
        for j in range(m): a,b=i*m+j,i*m+(j+1)%m;F.append((a,b,b+m,a+m))
    if caps: F.append(tuple(range(m-1,-1,-1)));F.append(tuple(n*m+j for j in range(m)))
    p=Piece(V,F,mat=mat,sharp=sharp);p.C=np.array(C);p.R=np.array(c[0]);return p.fix()
def horn(pts,r,col,tip=None,sides=6,**k): return loft(pts,[r,r*.78,r*.45,.012] if np.isscalar(r) else r,col,sides=sides,tip=tip,**k)
def lathe(prof,col=(.7,.7,.7),sides=20,mat='solid',sx=1,sz=1,sharp=38,a0=0,wave=None): # prof: (radius, y)
    V=[];m=len(prof)
    for i in range(sides):
        a=a0+i/sides*2*pi
        for r,y in prof: k=wave(a,y) if wave else 1;V.append((math.cos(a)*r*sx*k,y,math.sin(a)*r*sz*k))
    F=[(i*m+j,i*m+j+1,((i+1)%sides)*m+j+1,((i+1)%sides)*m+j) for i in range(sides) for j in range(m-1)]
    p=Piece(V,F,col,mat,sharp)
    for j,(r,y) in ((0,prof[0]),(m-1,prof[-1])):
        if r>1e-3: p.F.append(tuple(i*m+j for i in range(sides)));p.K=np.ones(len(p.F))
    return p.fix()
def sheet(fn,nu,nv,thick=.12,col=(.7,.7,.7),mat='solid',sharp=38,rim=1.38): # a bent plate: fn(u,v)->point, u and v in 0..1
    P=np.array([[fn(i/nu,j/nv) for j in range(nv+1)] for i in range(nu+1)],float)
    du=np.gradient(P,axis=0);dv=np.gradient(P,axis=1);N=np.cross(du,dv);N/=np.linalg.norm(N,axis=2)[...,None]+1e-9
    o=(N*(P-P.reshape(-1,3).mean(0))).sum(2).mean();flat=abs(o)<.05*np.ptp(P.reshape(-1,3),axis=0).max();N=-N if o<0 else N # the hollow side is the inside
    m=nv+1;A=P.reshape(-1,3);B=(P-N*thick).reshape(-1,3);n=len(A);idx=lambda i,j:i*m+j
    F=[(idx(i,j),idx(i+1,j),idx(i+1,j+1),idx(i,j+1)) for i in range(nu) for j in range(nv)]
    F+=[tuple(k+n for k in f[::-1]) for f in F]
    edge=[idx(i,0) for i in range(nu)]+[idx(nu,j) for j in range(nv)]+[idx(i,nv) for i in range(nu,0,-1)]+[idx(0,j) for j in range(nv,0,-1)]
    q=len(F)
    for a,b in zip(edge,edge[1:]+edge[:1]): F.append((a,a+n,b+n,b))
    p=Piece(np.vstack([A,B]),F,col,mat,sharp);p.K[q:]=rim;p.K[q//2:q]=1 if flat else .62;return p.fix() # bright rim, dark inside
def slab(outline,depth,col=(.7,.7,.7),mat='solid',ridge=0,sharp=30,hole=None): # a flat shape in the xy plane; ridge: how much the middle stands out
    o=np.array(outline,float);n=len(o);c=o.mean(0) if hole is None else np.array(hole,float)
    V=[(x,y,-depth/2) for x,y in o]+[(x,y,depth/2) for x,y in o];F=[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    if ridge: V+=[(c[0],c[1],-depth/2-ridge),(c[0],c[1],depth/2+ridge)];F+=[(2*n,(i+1)%n,i) for i in range(n)]+[(2*n+1,i+n,(i+1)%n+n) for i in range(n)]
    else: F+=[tuple(range(n-1,-1,-1)),tuple(range(n,2*n))]
    return Piece(V,F,col,mat,sharp).fix()
def block(x,y,z,col=(.7,.7,.7),taper=1,mat='solid',bev=.08,**k):
    p=slab([(-x/2,-y/2),(x/2,-y/2),(x/2*taper,y/2),(-x/2*taper,y/2)],z,col,mat);return p.bevel(bev,**k) if bev else p
# organic bodies: capsules and ellipsoids melted together -------------------------------------------------------
class Clay:
    def __init__(s): s.it=[]
    def ball(s,c,r,rot=(0,0,0),k=.4): s.it.append(('e',np.array(c,float),np.array([r]*3 if np.isscalar(r) else r,float),rotm(*rot),k));return s
    def limb(s,a,b,r0,r1,k=.35): s.it.append(('c',np.array(a,float),np.array(b,float),(r0,r1),k));return s
    def path(s,pts,rs,k=.35,per=3):
        c=spline(pts,per);r=along(rs,len(c)-1)[:,0]
        for i in range(len(c)-1): s.limb(c[i],c[i+1],r[i],r[i+1],k)
        return s
    def cut(s,c,r,rot=(0,0,0),k=.2): s.it.append(('x',np.array(c,float),np.array([r]*3 if np.isscalar(r) else r,float),rotm(*rot),k));return s
    def field(s,X):
        d=None
        for it in s.it:
            if it[0]=='c':
                _,a,b,(r0,r1),k=it;ab=b-a;t=np.clip(((X-a)@ab)/max(1e-9,ab@ab),0,1);q=np.linalg.norm(X-a-t[...,None]*ab,axis=-1)-(r0+(r1-r0)*t)
            else:
                _,c,r,R,k=it;L=(X-c)@R;n=np.linalg.norm(L/r,axis=-1);g=np.linalg.norm(L/(r*r),axis=-1)+1e-9;q=n*(n-1)/g
            if d is None: d=q;continue
            if it[0]=='x': h=np.clip(.5-.5*(d+q)/k,0,1);d=d+(-q-d)*h+k*h*(1-h)
            else: h=np.clip(.5+.5*(q-d)/k,0,1);d=q+(d-q)*h-k*h*(1-h)
        return d
    def mesh(s,tris=900,res=58,col=(.7,.7,.7),sharp=42,half=False,smooth=1):
        from skimage.measure import marching_cubes
        lo=np.min([np.minimum(i[1],i[2])-max(i[3]) if i[0]=='c' else i[1]-max(i[2]) for i in s.it if i[0]!='x'],0)
        hi=np.max([np.maximum(i[1],i[2])+max(i[3]) if i[0]=='c' else i[1]+max(i[2]) for i in s.it if i[0]!='x'],0);pad=.10*(hi-lo).max()+.01;lo,hi=lo-pad,hi+pad
        h=(hi-lo).max()/res
        ax=[np.arange(lo[i],hi[i]+h,h) for i in range(3)];X=np.stack(np.meshgrid(*ax,indexing='ij'),-1)
        V,F,_,_=marching_cubes(s.field(X),0,spacing=(h,h,h));p=Piece(V+lo,[tuple(map(int,f)) for f in F],(.7,.7,.7),sharp=sharp)
        p.decimate(tris).fix();p.C=np.array([col(v) for v in p.V]) if callable(col) else np.tile(np.array(col,float),(len(p.V),1));return p

# figures -------------------------------------------------------------------------------------------------------
class Figure:
    def __init__(s,name,height=None): s.name=name;s.height=height;s.J={'Root':((0,0,0),None)};s.P=[]
    def joint(s,n,pos,parent='Root'): s.J[n]=(tuple(map(float,pos)),parent);return n
    def add(s,joint,*ps,name=None,t=0,color=None):
        for p in ps: s.P.append(dict(j=joint,p=p,name=name,t=t,color=color))
        return s
    def pair(s,jr,jl,*ps,**k):
        for p in ps: s.add(jr,p,**k);s.add(jl,p.mirror(),**k)
        return s
    def bake(s,ao=.55,rays=20,reach=2.6,floor=.86):
        """soft shadows between the parts and a gradient from the feet up, into the colours"""
        rnd=random.Random(4);sol=[q for q in s.P if q['p'].mat=='solid']
        if not sol: return s
        V=[];F=[]
        for q in sol:
            n=len(V);V+=[tuple(v) for v in q['p'].V];F+=[tuple(i+n for i in f) for f in q['p'].F]
        T=BVHTree.FromPolygons(V,F,epsilon=0);lo=min(v[1] for v in V);hi=max(v[1] for v in V)
        D=[]
        while len(D)<rays:
            d=Vector((rnd.uniform(-1,1),rnd.uniform(-1,1),rnd.uniform(-1,1)))
            if .1<d.length<1: D.append(d.normalized())
        for q in sol:
            p=q['p'];N=np.zeros_like(p.V)
            for f in p.F:
                a,b,c=p.V[f[0]],p.V[f[1]],p.V[f[2]];m=np.cross(b-a,c-a)
                for i in f: N[i]+=m
            for i,v in enumerate(p.V):
                n=Vector(N[i]);
                if n.length<1e-9: continue
                n.normalize();o=Vector(v)+n*.04;hit=0;tot=0
                for d in D:
                    w=d.dot(n)
                    if w<0: d=-d;w=-w
                    r=T.ray_cast(o,d,reach);tot+=w
                    if r[0] is not None: hit+=w*(1-r[3]/reach)**.6
                k=(1-ao*min(1,1.5*hit/max(tot,1e-9)))*(floor+(1.06-floor)*(v[1]-lo)/max(.01,hi-lo));p.C[i]=np.clip(p.C[i]*k,0,1)
        return s
    def groups(s):
        g={}
        for q in s.P:
            p=q['p'];c=None if p.mat=='solid' else tuple(round(x,3) for x in (q['color'] or p.C.mean(0)))
            g.setdefault((q['j'],p.mat,q['name'],q['t'],c),[]).append(p)
        return g
    def tris(s): return sum(len(f)-2 for q in s.P for f in q['p'].F)

def lit(mat,n): # glowing things are not lit by the game: their form is painted in
    d=max(0,-.35*n[0]+.80*n[1]-.48*n[2]);b=max(0,.5*n[0]-.1*n[1]+.8*n[2]);k=dict(bone=.50+.56*d+.16*b,spirit=.70+.36*d,glow=.80+.24*d)[mat];return min(1,k)
def corners(p): # triangles with their own normals (smooth inside p.sharp degrees) and colours
    V=p.V;tri=[];fi=[]
    if not p.F: return []
    for i,f in enumerate(p.F):
        if len(f)<5:
            for k in range(1,len(f)-1): tri.append((f[0],f[k],f[k+1]));fi.append(i)
        else: # hollow outlines too
            n=np.zeros(3)
            for a,b in zip(f,f[1:]+f[:1]): n+=np.cross(V[a],V[b])
            for t in tessellate_polygon([[Vector(V[k]) for k in f]]):
                t=tuple(f[k] for k in t);m=np.cross(V[t[1]]-V[t[0]],V[t[2]]-V[t[0]]);tri.append(t if m@n>=0 else t[::-1]);fi.append(i)
    tri=np.array(tri);N=np.cross(V[tri[:,1]]-V[tri[:,0]],V[tri[:,2]]-V[tri[:,0]]);A=np.linalg.norm(N,axis=1);keep=A>1e-9;tri,N,A,fi=tri[keep],N[keep],A[keep],np.array(fi)[keep]
    U=N/A[:,None];by={}
    for t,(a,b,c) in enumerate(tri):
        for i in(a,b,c): by.setdefault(i,[]).append(t)
    cs=math.cos(math.radians(p.sharp));out=[];y0=V[:,1].min();yr=np.ptp(V[:,1])+1e-6
    for t,f in enumerate(tri):
        for i in f:
            q=by[i];d=U[q]@U[t];m=(N[q]*(d>cs)[:,None]).sum(0);m/=np.linalg.norm(m)+1e-12
            out.append((tuple(np.round(V[i],3)),tuple(np.round(m,2)),tuple(np.round(np.clip(p.C[i]*p.K[fi[t]],0,1),2)) if p.mat=='solid' else (round(lit(p.mat,m)*(.72+.28*(V[i][1]-y0)/yr if p.mat=='bone' else 1),2),)*3))
    return out
def weld(cs): # corners -> unique vertices and an index list
    ix={};v=[];f=[]
    for c in cs:
        if c not in ix: ix[c]=len(v);v.append(c)
        f.append(ix[c])
    return v,f
def export(fig):
    out=dict(name=fig.name,height=fig.height,joints=[dict(n=n,p=p,u=u) for n,(p,u) in fig.J.items()],meshes=[])
    for (j,mat,name,t,col),ps in fig.groups().items():
        cs=[c for p in ps for c in corners(p)]
        P=np.array([c[0] for c in cs]);mid=(P.min(0)+P.max(0))/2
        v,f=weld([(tuple(np.round(np.array(a)-mid,3)),b,c) for a,b,c in cs])
        out['meshes'].append(dict(j=j,m=mat,name=name,t=t,col=col,mid=mid.round(4).tolist(),size=(P.max(0)-P.min(0)).round(4).tolist(),v=[[*a,*b,*c] for a,b,c in v],f=f))
    return out
