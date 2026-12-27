# the guardian of the title picture in layers, so that it can move: layers.py <body|wl|wr|halo|cube> <size> <samples>
import sys,math,os,json;D=os.path.dirname(os.path.abspath(__file__))+'/';sys.path.insert(0,D+'../tr');A=sys.argv[:];sys.argv=['gold.py'];from gold import *
from bpy_extras.object_utils import world_to_camera_view as wv
what,n,sp=A[1],int(A[2]),int(A[3])
s=scene(n,n,24,sp);s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA';s.render.threads_mode='FIXED';s.render.threads=4
air(s,(.02,.012,.06),(.10,.03,.10),(.9,.34,.10),(0,-1,.15),1)
P=[p for p in fig('Guardians','varekh5')['parts'] if p['m']!='ForceField'];g=empty(s);O=put(P)
def kind(p):
    x,y,z=p['c'][:3];red=p['m']=='Neon' and p['k'][1]<.2
    if y>12.2 and z>2: return 'halo'
    if x<-9: return 'wl'
    if z>2 and x>5: return 'wr'
    if (abs(x)>=4 and (abs(x) in(5.6,6.9,4.4,4) or x==5.9)): return 'cube'
    return 'body'
for o,p in zip(O,P): o['k']=kind(p);o.visible_camera=o['k']==what
light(s,'AREA',(-13,20,17),(0,0,9.5),(1,.88,.78),8200,5);light(s,'AREA',(12,18,3),(0,0,8),(.46,.34,1),1700,10)
light(s,'AREA',(16,-13,17),(0,0,9),(1,.52,.16),30000,5);light(s,'AREA',(-16,-13,17),(0,0,9),(1,.46,.14),30000,5);light(s,'AREA',(0,-16,22),(0,0,10),(1,.72,.34),9000,8)
cam=camera(s,40.5);aim(cam,(0,36,6.4),(0,0,10.6));bpy.context.view_layer.update()
q=lambda v:[round(c,4) for c in (lambda w:(w.x,1-w.y))(wv(s,cam,Vector(v)))]
if what=='halo':
    h=next(o for o in O if o['k']=='halo').matrix_world.translation.copy();a=q(h);r=q(h+Vector((8.6,0,0)));print('HALO',a,'r',abs(r[0]-a[0]));cam.data.lens=36/19*abs(36-h.y);aim(cam,(0,36,h.z),(0,h.y,h.z))
if what in('wl','wr'):
    x=1.9*(1 if what=='wl' else -1);print('PIVOT',what,[ (o.matrix_world.translation[:]) for o in O if o['k']==what][:1],q((2.2,-1.6,8.9)),q((-2.2,-1.6,8.9)))
if what=='cube':
    c=[o for o in O if o['k']=='cube'];print('CUBES',[(q(o.matrix_world.translation),round(o.dimensions.x,2)) for o in c][::2]);b=c[2].matrix_world.translation.copy()
    for o in c: o.visible_camera=(o.matrix_world.translation-b).length<.2
    cam.data.lens=36/3.4*12;aim(cam,(0+b.x,b.y+12,b.z+1.5),b)
s.render.filepath=D+what+'.exr';bpy.ops.render.render(write_still=True)
