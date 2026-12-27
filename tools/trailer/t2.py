import sys,time;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from lib import *
w,h,sp,out,eng=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),sys.argv[4],sys.argv[5]
s=scene(w,h,24,sp);f=fig('Guardians','varekh5');o=put(f['parts'])
if eng=='EE': s.render.engine='BLENDER_EEVEE';s.eevee.taa_render_samples=sp;s.eevee.use_raytracing=False
sky(s,(.01,.012,.03),(.16,.07,.05),.5)
bpy.ops.mesh.primitive_plane_add(size=4000,location=(0,0,-3));g=bpy.context.object;g.data.materials.append(mat((.12,.12,.15),'Slate',0));a=g.data.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',[1.0]*16)
m=Vector((0,-2,9));light(s,'SUN',(3,-20,12),(0,0,0),(1,.6,.35),5,.05);light(s,'AREA',(-14,22,16),m,(.65,.75,1),6000,10);light(s,'AREA',(16,14,2),m,(1,.45,.3),2500,8)
c=camera(s,38);aim(c,(7,42,1),(0,0,10));s.view_layers[0].use_pass_z=True
s.render.filepath=out;t=time.time();bpy.ops.render.render(write_still=True);print(eng,'render',time.time()-t);t=time.time();aim(c,(7.4,42,1),(0,0,10));bpy.ops.render.render(write_still=True);print(eng,'second',time.time()-t)
