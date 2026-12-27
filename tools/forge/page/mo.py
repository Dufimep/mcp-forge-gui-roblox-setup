# plate + the game's own effects -> picture: mo.py <shot> <out>
import sys;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/tr');from comp import *
n,o=sys.argv[1:3];SH=shots.S[n];kw=dict(SH.get('grade',{}));kw.update(con=1.12,sat=1.14,vig=.3,bloom=.32)
for k in list(kw):
    if k not in finish.__code__.co_varnames: kw.pop(k)
save(o,finish(merge(load(T+'out/st/%s_0.exr'%n),fxload(T+'out/st/%s_0.bin'%n,1920,1080),1.22),size=(1920,1080),**kw))
