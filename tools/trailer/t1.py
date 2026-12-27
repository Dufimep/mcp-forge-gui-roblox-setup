import sys,time;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
from lib import *
w,h,sp,out=int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]
s=scene(w,h,24,sp);f=fig('Guardians','varekh5');b=f['base'];H=f['h'];print('H',H,b)
t=time.time();o=put(f['parts']);print('put',len(o),time.time()-t)
from mathutils import Vector
V=[o_.matrix_world@Vector(c) for o_ in o for c in o_.bound_box];lo=Vector([min(v[i] for v in V) for i in range(3)]);hi=Vector([max(v[i] for v in V) for i in range(3)]);print(lo,hi)
mid=(lo+hi)/2;S_=hi.z-lo.z
sky(s,(.02,.02,.05),(.10,.05,.07),.6)
bpy.ops.mesh.primitive_plane_add(size=4000,location=(0,0,lo.z));g=bpy.context.object;M=mat((.12,.12,.15),'Slate',0);g.data.materials.append(M);a=g.data.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',[1.0]*16)
light(s,'SPOT',mid+Vector((S_*.2,S_*2.2,S_*1.6)),mid,(1,.55,.3),4e5*(S_/10)**2,2,cone=1.2)
light(s,'AREA',mid+Vector((-S_*1.2,-S_*1.2,S_*.9)),mid,(.6,.7,1),4e3*(S_/10)**2,S_)
fog(s,.012*10/S_,(.9,.9,1),S_*30,center=mid)
c=camera(s,40);aim(c,mid+Vector((S_*.35,-S_*2.1,-S_*.25)),mid+Vector((0,0,S_*.08)))
s.render.filepath=out;t=time.time();bpy.ops.render.render(write_still=True);print('render',time.time()-t)
