# posters from the game's own models, on a clear background: still.py <name> <w> <h> <samples>
import sys,math,os;D='/tmp/claude-0/s/451803826324/scratchpad/pg/';sys.path.insert(0,D+'../tr');A=sys.argv[:];sys.argv=['x'];from gold import *
import hero
name,w,h,sp=A[1],int(A[2]),int(A[3]),int(A[4]);s=scene(w,h,24,sp);s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA';s.render.threads_mode='FIXED';s.render.threads=4
def G(n,x=0,y=0,z=0,yaw=0,h=14,folder='Guardians'): return statue(s,folder,n,h,None,None,Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(yaw),4,'Z'),False)
def L(a,b,c,e,r=6): return light(s,'AREA',a,b,c,e,r)
_H=hero.Hero;COL=[None,None]
def _new(sc):
    H=_H(sc)
    for k,c in(('blue',COL[0]),('hair',COL[1])):
        if c: H.m[k]=H.m[k].copy() if hasattr(H.m[k],'copy') else H.m[k];H.m[k].node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(*c,1)
    return H
hero.Hero=_new
def who(x,y,z,yaw,k=1.,blue=None,hair=None): COL[:]=[blue,hair];hero.stand(s,Vector((x,y,z)),math.radians(yaw),k)(.7)
def warm(k=1.,to=(0,0,8)): # the sun behind, a soft face light, cool from below
    L((-14,24,20),to,(1,.90,.80),9000*k,6);L((14,20,3),to,(.45,.36,1),2200*k,10);L((20,-16,20),to,(1,.55,.2),30000*k,6);L((-20,-16,20),to,(1,.48,.18),30000*k,6);L((0,-18,26),to,(1,.75,.4),12000*k,9)
air(s,(.03,.02,.08),(.12,.05,.14),(.9,.4,.15),(0,-1,.15),1);cam=camera(s,40)
if name=='icon': G('varekh5');warm(.95,(0,0,12));L((-6,30,14),(0,0,12.5),(1,.95,.9),2600,4);cam.data.lens=96;aim(cam,(6,34,9.5),(.1,0,12.35),math.radians(-5))
elif name=='all':
    for n,x,y,z,yw,hh in(('eclipse',0,0,0,0,17.5),('crimson',9.3,1.5,-.5,-8,14.5),('storm',-9.3,1.5,-.5,8,14.5),('ember',18,3,-1,-14,14),('tide',-18,3,-1,14,14),('solar',6,-8,3.6,-4,15),('lunar',-6.2,-8,3.6,4,15),('jade',14.6,-6,2.4,-10,14),('bloom',-14.6,-6,2.4,10,14),('asura',24,-6,2,-18,15),('wyrm',-24,-6,2,18,15)): G(n,x,y,z,yw,hh)
    warm(1.5,(0,0,9));L((0,44,16),(0,0,8),(1,.95,.9),14000,14);cam.data.lens=33;aim(cam,(0,46,5.5),(0,0,8.6))
elif name=='party':
    for n,x,yw in(('ember',12.8,-10),('storm',0,0),('bloom',-12.8,10)): G(n,x,-5,1.5,yw,15.5 if n!='storm' else 17.5)
    for x,yw,b,hc in((9.4,-10,(.55,.02,.02),(.02,.015,.02)),(0,0,None,None),(-9.4,10,(.50,.03,.22),(.30,.06,.02))): who(x,13 if x else 15,0,yw,1.15,b,hc)
    warm(1.2,(0,0,8));L((0,40,12),(0,10,4),(1,.95,.9),11000,12);cam.data.lens=38;aim(cam,(0,42,4.4),(0,0,8.2))
elif name=='grow':
    G('ribcage',19.5,5,.5,-10,8,'GuardianStages');G('skeleton',10.2,2,.5,-6,11.5,'GuardianStages');G('monk',-1.5,0,0,0,15);G('celestial',-16.5,-3,0,8,20.5)
    warm(1.3,(0,0,8));L((0,44,14),(0,0,7),(1,.95,.9),12000,14);cam.data.lens=34;aim(cam,(0,46,5),(1.5,0,8.8))
elif name=='boss':
    G('voidking',-6,-24,0,-6,36,'Enemies');who(9,14,0,196,1.3)
    L((0,-50,40),(0,-20,14),(1,.2,.75),110000,16);L((34,0,26),(0,-20,16),(.55,.3,1),60000,12);L((-34,4,14),(-4,-20,14),(1,.35,.5),40000,12);L((-10,34,22),(-6,-20,20),(.8,.7,1),34000,16);L((22,12,18),(14,10,8),(.7,.8,1),6000,5);L((0,2,10),(11,12,5),(1,.3,.85),7000,4)
    cam.data.lens=27;aim(cam,(2,32,2.6),(-.5,-10,13.4))
elif name=='key': G('varekh5',0,0,2.5,0,17);warm(1.1,(0,0,12));L((-6,34,18),(0,0,11),(1,.95,.9),6000,8);cam.data.lens=41;aim(cam,(3.5,40,3.6),(0,0,11.9),math.radians(-2))
s.render.filepath=D+name+'.exr';bpy.ops.render.render(write_still=True)
