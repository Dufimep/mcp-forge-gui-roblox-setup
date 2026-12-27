# gold.py astro|evo|gods|card <u | all> w h spp fps
import sys,time,random;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from lib import *
import bmesh,hero
E=lambda u:(lambda u:u*u*(3-2*u))(max(0,min(1,u)))
def out(u): return 1-(1-max(0,min(1,u)))**3
def gold(name='gold',col=(1,.58,.16),dark=(.10,.035,.008),rough=.26,pattern=True):
    M=bpy.data.materials.new(name);M.use_nodes=True;N=M.node_tree.nodes;L=M.node_tree.links;b=N['Principled BSDF'];b.inputs['Metallic'].default_value=1;b.inputs['Roughness'].default_value=rough;b.inputs['Base Color'].default_value=(*col,1)
    if pattern:
        a=N.new('ShaderNodeAttribute');a.attribute_name='Col';bw=N.new('ShaderNodeRGBToBW');L.new(a.outputs['Color'],bw.inputs[0]);r=N.new('ShaderNodeValToRGB');r.color_ramp.elements[0].color=(*[d+(c-d)*.35 for c,d in zip(col,dark)],1);r.color_ramp.elements[1].color=(*col,1);r.color_ramp.elements[0].position=.02;r.color_ramp.elements[1].position=.35;L.new(bw.outputs[0],r.inputs[0]);L.new(r.outputs[0],b.inputs['Base Color'])
    return M
def glow(col,k):
    M=bpy.data.materials.new('glow');M.use_nodes=True;N=M.node_tree.nodes;L=M.node_tree.links;N.clear();e=N.new('ShaderNodeEmission');e.inputs[0].default_value=(*col,1);e.inputs[1].default_value=k;o=N.new('ShaderNodeOutputMaterial');L.new(e.outputs[0],o.inputs[0]);return M,e
def ob(s,bm,M,par=None,smooth=True):
    me=bpy.data.meshes.new('m');bm.to_mesh(me);bm.free();me.materials.append(M)
    if smooth:
        for p in me.polygons: p.use_smooth=True
    o=bpy.data.objects.new('m',me);s.collection.objects.link(o);o.parent=par;return o
def ring(s,r,w,h,M,par,teeth=0,seg=160,tl=.5):
    'a flat ring with a bevelled edge, and teeth'
    b=bmesh.new();pr=[(-w,-h*.6),(-w*.8,h),(w*.8,h),(w,-h*.6),(w*.8,-h),(-w*.8,-h)];V=[]
    for i in range(seg):
        a=i*math.tau/seg;V.append([b.verts.new(((r+x)*math.cos(a),(r+x)*math.sin(a),z)) for x,z in pr])
    for i in range(seg):
        for j in range(6): b.faces.new((V[i][j],V[(i+1)%seg][j],V[(i+1)%seg][(j+1)%6],V[i][(j+1)%6]))
    for i in range(teeth):
        a=i*math.tau/teeth;big=1.8 if i%(max(1,teeth//12))==0 else 1;q=math.tau/teeth*.26;P_=[(r+w*.9,a-q),(r+w*.9,a+q),(r+w+tl*big,a)];f=[b.verts.new((x*math.cos(t),x*math.sin(t),z)) for z in(-h*.5,h*.5) for x,t in P_];b.faces.new(f[3:]);b.faces.new(f[2::-1]);[b.faces.new((f[j],f[(j+1)%3],f[(j+1)%3+3],f[j+3])) for j in range(3)]
    return ob(s,b,M,par,False)
def empty(s,par=None): o=bpy.data.objects.new('e',None);s.collection.objects.link(o);o.parent=par;return o
def statue(s,folder,name,h,M,par,mat4,over=True):
    f=fig(folder,name);k=h/f['h'];g=empty(s,par);g.matrix_local=mat4@Matrix.Scale(k,4)
    for o in put([p for p in f['parts'] if p['m']!='ForceField']):
        if over: me=o.data.copy();me.materials.clear();me.materials.append(M);o.data=me
        o.parent=g
    return g
def studio(s,lv=1.,warm=(1,.72,.38)):
    'something for the gold to mirror: a dark room with soft boxes'
    N=s.world.node_tree.nodes;L=s.world.node_tree.links;N.clear();tc=N.new('ShaderNodeTexCoord');sx=N.new('ShaderNodeSeparateXYZ');L.new(tc.outputs['Generated'],sx.inputs[0]);w=N.new('ShaderNodeTexWave');w.inputs['Scale'].default_value=1.3;w.inputs['Distortion'].default_value=3;L.new(tc.outputs['Generated'],w.inputs[0]);r=N.new('ShaderNodeValToRGB');r.color_ramp.elements[0].position=.55;r.color_ramp.elements[0].color=(.006,.003,.001,1);r.color_ramp.elements[1].position=.98;r.color_ramp.elements[1].color=(*[x*1.6 for x in warm],1);L.new(w.outputs[0],r.inputs[0]);lp=N.new('ShaderNodeLightPath');b1=N.new('ShaderNodeBackground');L.new(r.outputs[0],b1.inputs[0]);b1.inputs[1].default_value=lv;b2=N.new('ShaderNodeBackground');b2.inputs[0].default_value=(.0035,.0018,.0009,1);m=N.new('ShaderNodeMixShader');L.new(lp.outputs['Is Camera Ray'],m.inputs[0]);L.new(b1.outputs[0],m.inputs[1]);L.new(b2.outputs[0],m.inputs[2]);o=N.new('ShaderNodeOutputWorld');L.new(m.outputs[0],o.inputs[0])
def astro(w,h,sp):
    s=scene(w,h,24,sp);studio(s,1.1);M=gold();M2=gold('g2',(.95,.42,.10),rough=.36,pattern=False);M3=gold('g3',(1,.66,.25),rough=.18,pattern=False);root=empty(s)
    R=[]
    for r,wd,t,m,tl in((10.5,.55,72,M2,.42),(8.3,.16,0,M3,0),(6.6,.42,48,M3,.38),(4.7,.13,0,M2,0),(3.2,.3,24,M3,.7)): R.append(ring(s,r,wd,.14,m,root,t,tl=tl))
    G=[]
    for r,tx in((3.9,1.1),(5.6,.65),(7.4,-.8)): g=empty(s,root);o=ring(s,r,.07,.07,M3,g,36,tl=.16);G.append((g,tx))
    gm,ge=glow((1,.62,.22),9);b=bmesh.new();bmesh.ops.create_icosphere(b,subdivisions=4,radius=1.15);sun=ob(s,b,gm,root);b=bmesh.new();bmesh.ops.create_circle(b,segments=6,radius=.1)
    dial=empty(s,root);names=['eclipse','lunar','storm','celestial','crimson','solar','kirin','monk']
    H=hero.Hero(s)
    for i,n in enumerate(names):
        a=i*math.tau/8;p=Vector((math.cos(a),math.sin(a),0));yaw=a-math.pi/2 # their faces look outward
        statue(s,'Guardians',n,3.3,M,dial,Matrix.Translation(p*9.2+Vector((0,0,.45)))@Matrix.Rotation(yaw,4,'Z'))
        b=bmesh.new();bmesh.ops.create_cone(b,cap_ends=True,segments=40,radius1=1.15,radius2=1.0,depth=.5);o=ob(s,b,M2,dial);o.matrix_local=Matrix.Translation(p*9.2+Vector((0,0,.2)))
        # a small soul before each of them
        g=empty(s,dial);g.matrix_local=Matrix.Translation(p*11.1+Vector((0,0,.15)))@Matrix.Rotation(yaw,4,'Z')@Matrix.Scale(.2,4)
        for sz,at in(((1.9,1,1.8),(0,0,3)),((.8,.9,2.1),(-.5,0,1.05)),((.8,.9,2.1),(.5,0,1.05)),((.7,.8,2),(-1.35,0,3)),((.7,.8,2),(1.35,0,3)),((1.2,1.15,1.2),(0,0,4.6))):
            b=bmesh.new();bmesh.ops.create_cube(b,size=1);[setattr(v,'co',Vector((v.co.x*sz[0],v.co.y*sz[1],v.co.z*sz[2]))+Vector(at)) for v in b.verts];bmesh.ops.bevel(b,geom=b.edges[:],offset=.12,segments=2,affect='EDGES');ob(s,b,M3,g)
    # threads: from the sun to every guardian
    tm,te=glow((1,.72,.32),3);TH=[]
    for i in range(8):
        cu=bpy.data.curves.new('t','CURVE');cu.dimensions='3D';cu.bevel_depth=.022;sp_=cu.splines.new('POLY');sp_.points.add(39);cu.materials.append(tm);o=bpy.data.objects.new('t',cu);s.collection.objects.link(o);o.parent=dial;TH.append((i,cu))
    light(s,'POINT',(0,0,.6),(0,0,0),(1,.6,.22),1500,1.1);light(s,'AREA',(-14,-20,16),(0,0,0),(1,.78,.5),2600,9);light(s,'AREA',(18,12,9),(0,0,0),(1,.5,.2),1500,8);light(s,'AREA',(0,0,26),(0,0,0),(1,.85,.6),700,12)
    cam=camera(s,34,1.6,9)
    def fr(u,t):
        for k,o in enumerate(R): o.rotation_euler=(0,0,t*(.32,-.5,.24,.9,-.6)[k])
        for g,tx in G: g.rotation_euler=(tx+t*.22,t*.33*(1 if tx>0 else -1),t*.2)
        dial.rotation_euler=(0,0,-.42-t*.17);ge.inputs[1].default_value=9+2*math.sin(t*5)
        for i,cu in TH:
            a=i*math.tau/8;gw=E((u-.02*i)*2.2+.2);pts=cu.splines[0].points
            for j,p in enumerate(pts): q=j/39*gw;r=1.1+q*7.3;p.co=(math.cos(a)*r+math.sin(q*9+t*3+i)*.14*math.sin(q*math.pi),math.sin(a)*r+math.cos(q*8+t*2.6+i)*.14*math.sin(q*math.pi),.5+math.sin(q*math.pi)*1.8+q*1.6+math.sin(q*12+t*4)*.07,1)
        e=E(u);ang=-1.02+.75*e;rr=16.6+9.5*out(u*1.05-.15 if u>.15 else 0);z=1.9+15*E((u-.18)*1.25);eye=Vector((math.cos(ang)*rr,math.sin(ang)*rr,z));to=Vector((math.cos(ang)*7.5*(1-e),math.sin(ang)*7.5*(1-e),1.9*(1-e)));aim(cam,eye,to,.09*(1-e));cam.data.dof.focus_distance=(eye-to).length-(1.8 if u<.3 else 0);cam.data.dof.aperture_fstop=1.2+6*e
    return s,fr,5
def evo(w,h,sp):
    s=scene(w,h,24,sp);air(s,(.004,.001,.002),(.02,.004,.003),(.32,.05,.012),(0,-1,.12),1);F=[]
    b=bmesh.new();bmesh.ops.create_grid(b,x_segments=1,y_segments=1,size=300);M=bpy.data.materials.new('fl');M.use_nodes=True;q=M.node_tree.nodes['Principled BSDF'];q.inputs['Base Color'].default_value=(.02,.008,.008,1);q.inputs['Roughness'].default_value=.22;ob(s,b,M)
    for i in range(1,6): F.append(statue(s,'Guardians','varekh%d'%i,14,None,None,Matrix.Translation((0,0,.1)),False))
    hm,he=glow((1,.42,.08),14);rg=empty(s);hal=ring(s,7.2,.11,.1,hm,rg,40,tl=1.1);rg.matrix_local=Matrix.Translation((0,-5,10.4))@Matrix.Rotation(math.pi/2,4,'X')
    k1=light(s,'AREA',(-16,16,20),(0,0,8),(1,.72,.5),15000,8);light(s,'AREA',(17,-13,16),(0,0,8),(1,.16,.06),9000,7);light(s,'AREA',(-17,-13,14),(0,0,8),(1,.42,.1),7000,7);light(s,'AREA',(4,26,3),(0,0,8),(.5,.55,1),900,10);cam=camera(s,40)
    def fr(u,t):
        k=min(4,int(u*5));v=u*5-k
        for i,g in enumerate(F):
            for o in g.children: o.hide_render=i!=k
        sg=1 if k%2 else -1;a=math.pi/2+sg*(.42-.30*v);r=(33-7*out(v))*(1.0+.06*k);aim(cam,(math.cos(a)*r,math.sin(a)*r,4.2+1.0*k*.5),(0,0,(9.6,9.4,8.9,9.0,8.7)[k]),sg*(.10-.07*v));hal.rotation_euler=(0,0,t*1.2);he.inputs[1].default_value=(3+k*4)*(1+1.6*max(0,1-v*4));rg.scale=[.55+.13*k]*3;k1.data.energy=15000*(1+1.6*max(0,1-v*5))
    return s,fr,3
def gods(w,h,sp):
    s=scene(w,h,24,sp);sd=(.0,-1,.5);setfog((.02,.010,.02),.0035,10,(.4,.17,.05),sd,0,0);air(s,(.006,.003,.01),(.03,.012,.02),(.4,.17,.05),sd,1);G=[]
    for n,x,y,h_,yw in(('voidking',0,-6,30,0),('pharaoh',-21,3,21,-.2),('boneking',21,3,22,.2),('count',-39,0,24,-.35),('leviathan',40,-3,26,.35)): G.append((statue(s,'Enemies',n,h_,None,None,Matrix.Identity(4),False),Vector((x,y,-6)),yw,h_))
    hm,he=glow((1,.55,.16),20);rg=empty(s);hal=ring(s,17,.35,.3,hm,rg,48,tl=3.2);rg.matrix_local=Matrix.Translation((0,-46,46))@Matrix.Rotation(math.pi/2-.25,4,'X')
    sun=light(s,'AREA',(0,14,60),(0,0,10),(1,.66,.28),20000,16);light(s,'AREA',(0,-44,44),(0,0,10),(1,.5,.16),30000,14);light(s,'AREA',(0,55,10),(0,0,12),(.45,.5,1),4200,20);cam=camera(s,30)
    def fr(u,t):
        for i,(g,at,yw,h_) in enumerate(G):
            q=E((u-.06*i)*1.7);g.matrix_world=Matrix.Translation(at+Vector((0,0,math.sin(t*1.5+i)*.2)))@Matrix.Rotation(yw,4,'Z')@Matrix.Rotation(.30*q,4,'X')@Matrix.Scale(h_/fig('Enemies',('voidking','pharaoh','boneking','count','leviathan')[i])['h'],4)
        hal.rotation_euler=(0,0,t*.5);he.inputs[1].default_value=2+9*E(u);sun.data.energy=6000+60000*E(u);aim(cam,(-9+11*u,78-12*u,7+2*u),(0,-6,16+5*E(u)))
    return s,fr,2.5
CARDS=[('eclipse',(.45,.12,.75),(1,.7,.3)),('crimson',(.6,.02,.06),(1,.3,.35)),('storm',(.05,.12,.5),(1,.9,.3)),('solar',(.7,.3,.02),(1,.85,.4)),('wyrm',(.05,.3,.6),(.6,.9,1)),('lunar',(.2,.12,.5),(.8,.75,1)),('reaper',(.02,.35,.28),(.4,1,.85)),('asura',(.55,.08,.02),(1,.6,.25)),('varekh5',(.35,.03,.01),(1,.5,.12))]
if __name__=='__main__':
    m,a=sys.argv[1],sys.argv[2];w,h,sp=[int(x) for x in sys.argv[3:6]];FPS=int(sys.argv[6]) if len(sys.argv)>6 else 12;t0=time.time()
    if m=='card':
        for i,(n,c,k) in enumerate(CARDS):
            if a!='all' and int(a)!=i: continue
            s=scene(w,h,24,sp);air(s,tuple(x*.12 for x in c),tuple(x*.5 for x in c),tuple(min(1,x*1.6) for x in c),(0,-1,.25),1);statue(s,'Guardians',n,14,None,None,Matrix.Rotation(.28 if i%2 else -.28,4,'Z'),False);light(s,'AREA',(-14,18,20),(0,0,9),(1,.95,.88),5200,6);light(s,'AREA',(15,-13,15),(0,0,9),k,11000,6);light(s,'AREA',(-16,-13,12),(0,0,9),c,9000,6);cam=camera(s,60);aim(cam,(0,34,8.6),(0,0,9.6));s.render.filepath=S+'tr/f/card/%d.exr'%i;bpy.ops.render.render(write_still=True)
        print('cards',round(time.time()-t0,1));sys.exit()
    s,fr,sec=globals()[m](w,h,sp);tot=int(round(sec*FPS))+(0 if m=='evo' else 1);L=[int(float(a.split(',')[0])*(tot-1))] if a!='all' else list(range(tot));os.makedirs(S+'tr/f/'+m,exist_ok=True)
    if ',' in a: L=[int(float(x)*(tot-1)) for x in a.split(',')]
    for j,i in enumerate(L):
        p=S+'tr/f/%s/%04d.exr'%(m,i) if a=='all' else S+'tr/out/%s_%d.exr'%(m,j)
        if a=='all' and os.path.exists(p): continue
        fr(i/(tot-1) if m!='evo' else (i+.5)/tot,i/FPS);s.render.filepath=p;bpy.ops.render.render(write_still=True)
    print(m,len(L),'frames',round(time.time()-t0,1),'s')
