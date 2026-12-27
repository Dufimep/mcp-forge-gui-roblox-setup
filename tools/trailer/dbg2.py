import bpy,json,numpy as np
S='/tmp/claude-0/s/451803826324/scratchpad/'
d=json.load(open(S+'view/mesh/76102833761529.json'));V=np.array(d['v'],dtype=np.float32);f=np.array(d['f'],dtype=np.int32).reshape(-1,3)
m=bpy.data.meshes.new('x');m.from_pydata((V[:,:3]/1000).tolist(),[],f.tolist());print(len(m.vertices),len(V),V.shape,flush=True)
print('validate',m.validate(verbose=False),flush=True)
c=np.ones((len(V),4),np.float32);print('a',flush=True);m.color_attributes.new('Col','FLOAT_COLOR','POINT');print('b',flush=True);m.color_attributes['Col'].data.foreach_set('color',c.ravel().tolist());print('c',flush=True)
x=np.vectorize(lambda x:x)(V[:,6:9]);print('d',flush=True)
