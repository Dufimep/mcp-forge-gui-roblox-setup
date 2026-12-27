import sys,os;sys.path.insert(0,'.')
import view,numpy as np,salvwear as W,salv as C
from kit import *
# see4.py out names(a+b joined) angles cols size : figures of salvwear, joined with +; "+man" adds a plain head and hands of the player
def man(f):
    f.add('Head',lathe([(0,1.5),(.9,1.42),(1.35,1.1),(1.5,.4),(1.5,-.5),(1.3,-1.15),(.8,-1.45),(0,-1.5)],rgb(236,200,170),18,sharp=80).move(0,11.5,0),lathe([(.7,.6),(.7,-.4)],rgb(236,200,170),12).move(0,10,0))
    for s in(1,-1): f.add('Head',slab([(-.12,.24),(.12,.24),(.12,-.24),(-.12,-.24)],.06,rgb(30,26,30)).move(s*.5,11.62,-1.5))
    f.add('Head',slab([(-.35,.05),(.35,.05),(.2,-.12),(-.2,-.12)],.05,rgb(120,60,60)).move(0,10.98,-1.46))
figs=[]
for q in sys.argv[2].split(','):
    F=None
    for n in q.split('+'):
        if n=='man': man(F);continue
        g=W.ALL[n]();print(n,g.tris(),len(g.groups()))
        if F is None: F=g
        else: F.P+=g.P
    F.bake(rays=8);C.even(F);figs.append(F)
w,h=(int(x) for x in sys.argv[5].split('x'));view.shot(figs,sys.argv[1],angles=tuple(int(a) for a in sys.argv[3].split(',')),size=(w,h),samples=6,cols=int(sys.argv[4]),gap=float(os.environ.get('GAP','1.12')))
