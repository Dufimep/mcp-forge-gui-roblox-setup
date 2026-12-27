# "Now... rise": he lifts his head and both eyes catch fire.  m5.py <all|u,u> w h spp
import sys;A=sys.argv[1:];sys.argv=['mist.py']
sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr')
import mist,hero,math,os
from mist import *
HD={}
old=hero.Hero.head
def head(s,p,pitch=0,yaw=0):
    n=len(s.o);R=old(s,p,0,yaw);p=Vector(p);e=bpy.data.objects.new('hd',None);s.sc.collection.objects.link(e);e.parent=s.r;e.location=p;L=s.o[n:]
    for o in L:
        if o.data.materials[0]==s.m['eye']: o.hide_render=True
        m=o.matrix_basis.copy();o.parent=e;o.matrix_basis=Matrix.Translation(-p)@m
    for x in(-1,1): # narrow, slanting eyes
        V=[(x*.075,.585,.600),(x*.22,.578,.665),(x*.415,.545,.755),(x*.375,.55,.625),(x*.20,.575,.565)];o=s.mesh(V,[(0,1,2,3,4) if x>0 else (4,3,2,1,0)],'eye',False);o.parent=e
    HD['e']=e;return R
hero.Hero.head=head
w,h,sp=[int(x) for x in A[1:4]];s,T,g=mist.build('m5',w,h,sp);H=T.__self__;cam=camera(s,58);sec=1.5;FPS=12;tot=int(sec*FPS)+2
H.m['skin'].node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.16,.10,.075,1);em=H.m['eye'].node_tree.nodes['Principled BSDF'];em.inputs['Emission Color'].default_value=(.45,.85,1,1)
la=light(s,'POINT',(0,1.6,4.25),(0,0,0),(.4,.8,1),0,.15);light(s,'AREA',(5,3.5,7),(0,.4,4.2),(.8,.88,1),80,2.5);light(s,'AREA',(-5,-2,6.5),(0,.2,4.2),(.75,.85,1),210,2.5)
out=S+'tr/f/m5x/';os.makedirs(out,exist_ok=True);fr=[int(float(x)*(tot-1)) for x in A[0].split(',')] if A[0]!='all' else range(1,18)
for j,i in enumerate(fr):
    u=i/35;v=E((u-.0)*2.1);HD['e'].rotation_euler=(-.62+.70*v,0,.0);aim(cam,(1.75-1.15*E(u),7.6-1.9*E(u),4.62-.16*u),(-.12,.7,4.12+.10*v),-.05+.05*u);T(12.5+u*(tot-1)/FPS)
    k=E((u-.35)*7)*(1+.6*math.exp(-max(0,u-.45)*12)*(u>.40));em.inputs['Emission Strength'].default_value=15*k;la.data.energy=16*k;g.set(12.5+u*(tot-1)/FPS,1.6,1,9,1.2);s.render.filepath=out+'%04d.exr'%i if A[0]=='all' else S+'tr/out/m5_%d.exr'%j;bpy.ops.render.render(write_still=True)
print('m5',len(fr))
