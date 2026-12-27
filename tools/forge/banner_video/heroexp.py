# the player's body from the trailer -> plain meshes in the axes of each body part, for the game-like renderer
import sys,json;S='/tmp/claude-0/s/451803826324/scratchpad/';sys.path.insert(0,S+'tr');from lib import *
import hero
s=scene(64,64,24,1);src=open(S+'tr/play.py').read();a=src.index("HS={}");b=src.index("def cloth(");exec(src[a:b]);BI=B.inverted()
out={}
for w in(1,2):
    dress(w);H=HS[w];D={}
    for n,L in H.at.items():
        g={}
        for o in L:
            l=o['loc'];M=BI@Matrix((l[0:4],l[4:8],l[8:12],l[12:16]));N=M.to_3x3().inverted().transposed();me=o.data;me.calc_loop_triangles();m=me.materials[0];q=m.node_tree.nodes['Principled BSDF'].inputs;c=list(q['Base Color'].default_value)[:3];kind='eye' if q['Emission Strength'].default_value>1 else 'metal' if q['Metallic'].default_value>.5 else 'body'
            if kind=='eye': c=[.55,.9,1.]
            G=g.setdefault(kind,dict(p=[],n=[],c=[]))
            nor=me.corner_normals
            for t in me.loop_triangles:
                for li in t.loops: v=M@me.vertices[me.loops[li].vertex_index].co;k=(N@Vector(nor[li].vector)).normalized();G['p']+=[round(x,3) for x in v];G['n']+=[round(x,2) for x in k];G['c']+=[round(x,3) for x in c]
        D[n]=g
    c=H.m['blue'].node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value;D['_tail']=[round(x,3) for x in c[:3]];out[w]=D
json.dump(out,open(S+'view/heroes.json','w'));print({w:{n:{k:len(g['p'])//9 for k,g in v.items()} for n,v in D.items() if n!='_tail'} for w,D in out.items()})
