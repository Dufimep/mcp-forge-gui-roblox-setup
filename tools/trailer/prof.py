import sys,time,os;T='/tmp/claude-0/s/451803826324/scratchpad/tr/';sys.path.insert(0,T);sys.argv=['play.py','g1','all','1200','502','5']
src=open(T+'play.py').read();exec(compile(src[:src.index("if __name__=='__main__'")],'play','exec'),globals())
c=s.cycles;[frame(i,False) for i in range(8)];s.render.image_settings.compression=0 if hasattr(s.render.image_settings,'compression') else 0
def go(tag,i=9,**k):
    for a,v in k.items(): setattr(c,a,v)
    t=time.time();frame(i,True);t1=time.time();s.render.filepath=T+'out/prof_%s.exr'%tag;bpy.ops.render.render(write_still=True);print(tag,'frame %.1f render %.1f'%(t1-t,time.time()-t1),flush=True)
print('lights',sum(o.type=='LIGHT' for o in s.objects),'meshes',sum(o.type=='MESH' for o in s.objects),flush=True)
go('first');go('base',10);go('nodenoise',11,use_denoising=False);go('b2',12,use_denoising=True,max_bounces=2,glossy_bounces=1,transparent_max_bounces=6);go('b1',13,max_bounces=1,diffuse_bounces=0,glossy_bounces=1);go('spp3',14,samples=3);go('spp3b',15,max_bounces=2,diffuse_bounces=1)
