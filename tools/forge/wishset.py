"""Solid pieces of the draw at the Spirit Gate (Assets.Fx, one stud across, pulled to size by the game): the whirlpool and its
foam, a pillar and the steps of the hall."""
from land import *
W=(1,1,1)
DEEP=.26 # how far the middle hangs down, for a pool one across
def fall(r): r=max(r,.018);return -DEEP*(1/(1+(r/.075)**1.35)) # height of the water, r 0 .. .5
def piece(v,f,cols=None,**k):
    p=Piece(v,f,W,**k)
    if cols is not None: p.C=np.array(cols,float)
    return p
def whole(name,*ps): # as unit(), but one measure for all three directions: the parts have to fit each other
    f=kit(name,1);f.folder='Fx';f.add('Body',*ps);return f
def pool():
    nr,na=34,56;v=[];f=[];cs=[]
    for i in range(nr):
        t=i/(nr-1);r=.012+.488*t**1.6
        for j in range(na):
            a=j/na*2*pi;arm=math.sin(5*(a+2.1*math.log(r+.03))+.6*math.sin(3*a));y=fall(r)+.0055*arm*min(1,r/.12)*(1-.6*t);v.append((r*math.cos(a)*100,y*100,r*math.sin(a)*100));k=.34+.40*min(1,(-fall(r)/DEEP)*1.5)+.16*max(0,arm)*(1-t*.5);cs.append((k*.82,k*.92,k))
    for i in range(nr-1):
        for j in range(na): a,b=i*na+j,i*na+(j+1)%na;f.append((b,b+na,a+na,a))
    return whole('pool',piece(v,f,cs,sharp=80))
def strand(seed,n,r0,r1,turns,wide,lift):
    rn=random.Random(seed);P=[]
    for i in range(n):
        a0=rn.uniform(0,2*pi);ra=rn.uniform(*r0);rb=min(.5,ra*rn.uniform(*r1));tt=rn.uniform(*turns);w=rn.uniform(*wide);m=16;v=[];f=[]
        for k in range(m+1):
            t=k/m;r=rb*(ra/rb)**t;a=a0+tt*t+.10*math.sin(t*9+i);ww=w*(r/.25)**.75*math.sin(pi*min(1,max(0,t)))**.7*(.7+.5*math.sin(t*13+i*2))
            for s in(-1,1): q=r+s*ww*.5;v.append((q*math.cos(a)*100,(fall(q)+lift)*100,q*math.sin(a)*100))
        for k in range(m): j=2*k;f+=[(j,j+1,j+3,j+2)]
        P.append(piece(v,f,sharp=80))
    return P
def foam1(): return whole('foam1',*strand(3,46,(.02,.10),(3.0,6.5),(2.2,4.2),(.006,.016),.007))
def foam2(): return whole('foam2',*strand(11,60,(.05,.24),(1.5,3.2),(1.0,2.4),(.004,.030),.009))
def hallpillar(): # ten high
    f=kit('hallpillar',1);f.folder='Fx';P=[lathe([(1.35,0),(1.35,.35),(1.15,.5),(1.15,.72),(.92,.95)],W,16,sharp=20),lathe([(.74,.9),(.70,5),(.70,9.0)],(.86,.86,.9),24,wave=lambda a,y:1-.10*(math.cos(a*8)>.15),sharp=30),lathe([(.80,8.9),(1.0,9.1),(.86,9.3),(1.25,9.75),(1.45,10)],W,16,sharp=20)]
    f.add('Body',*P);return f
def hallsteps():
    f=kit('hallsteps',1);f.folder='Fx';f.add('Body',*[lathe([(5-k*.62,k*.3),(5-k*.62,k*.3+.22),(4.92-k*.62,k*.3+.3),(0,k*.3+.3)],[(.62,.62,.72),(.78,.78,.88),W][k],48,sharp=20) for k in range(3)]);return f
ALL=dict(pool=pool,foam1=foam1,foam2=foam2,hallpillar=hallpillar,hallsteps=hallsteps)
