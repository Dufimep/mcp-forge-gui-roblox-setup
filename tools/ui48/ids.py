"""Uploads the pictures of the new look (after the user's yes) and puts their real ids in place of the local ones 999000111 to 117. Can be run again: tools/cloudpics.json remembers what is up.
ids.py go   |   ids.py   (says only what is still local)"""
import sys,os,json,glob
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/';sys.path.insert(0,R+'tools');import cloudpics as C
P={'999000111':'sprites/vfx_gicons','999000112':'sprites/vfx_brushes','999000113':'sprites/vfx_cel','999000115':'sprites/vfx_cuts','999000116':'sprites/vfx_shade','999000117':'floors/plaza'}
F=glob.glob(R+'src/**/*.luau',recursive=True)+[R+'assets/sprites/ids.json']
for old,p in P.items():
    if sys.argv[1:]==['go']:
        k,v=C.send(R+f'assets/{p}.png');print(p,v)
        if not isinstance(v,int): sys.exit('stopped')
        C.DONE[k]=v;json.dump(C.DONE,open(C.J,'w'))
        for f in F:
            s=open(f).read()
            if old in s: open(f,'w').write(s.replace(old,str(v)))
    print(old,sum(old in open(f).read() for f in F),'files still local')
