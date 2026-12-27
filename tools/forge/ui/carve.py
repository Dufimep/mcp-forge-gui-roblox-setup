"""The carved look of the interface: shapes drawn here, turned into relief (distance to the edge = height), lit from the top left.
Writes sheets of 1024 px and the cells of every piece. Everything is drawn for this game."""
import numpy as np,cv2,math,sys,json,os
S=os.environ.get('S','/tmp/claude-0/s/451803826324/scratchpad');OUT=S+'/ui/';SS=3
rng=np.random.default_rng(4)
def ramp(*c): # stops of (t, r, g, b)
    t=[x[0] for x in c];return lambda v:np.stack([np.interp(v,t,[x[i] for x in c]) for i in(1,2,3)],-1)
MAT=dict(
 steel=ramp((0,14,15,24),(.3,40,43,58),(.52,86,92,112),(.72,146,154,174),(.88,214,220,232),(1,252,253,255)),
 dark=ramp((0,8,9,15),(.35,24,26,37),(.6,46,50,66),(.82,86,92,112),(1,164,172,192)),
 gold=ramp((0,38,22,14),(.3,104,66,34),(.55,178,128,62),(.76,232,190,108),(.92,255,236,180),(1,255,252,232)),
 white=ramp((0,96,96,104),(.4,164,164,170),(.7,220,220,224),(1,255,255,255)),
)
def noise(h,w,cell,seed=0): # soft clouds 0..1
    r=np.random.default_rng(seed);a=np.zeros((h,w),np.float32);k=1.;t=0
    while cell>=3:
        g=r.random((int(h/cell)+3,int(w/cell)+3)).astype(np.float32);a+=k*cv2.resize(g,(w+2*int(cell),h+2*int(cell)),interpolation=cv2.INTER_CUBIC)[int(cell/2):int(cell/2)+h,int(cell/2):int(cell/2)+w];t+=k;k*=.55;cell/=2
    a/=t;return np.clip((a-a.min())/(a.max()-a.min()),0,1)
class Art:
    def __init__(s,w,h,seed=1): s.w,s.h=w,h;s.W,s.H=w*SS,h*SS;s.c=np.zeros((s.H,s.W,3),np.float32);s.a=np.zeros((s.H,s.W),np.float32);s.n=noise(s.H,s.W,26*SS,seed);s.f=noise(s.H,s.W,5*SS,seed+7)
    def mask(s,polys,holes=()):
        m=np.zeros((s.H,s.W),np.uint8)
        for p in polys: cv2.fillPoly(m,[np.round(np.asarray(p,float)*SS*16).astype(np.int32)],255,cv2.LINE_AA,4)
        if len(holes):
            q=np.zeros_like(m)
            for p in holes: cv2.fillPoly(q,[np.round(np.asarray(p,float)*SS*16).astype(np.int32)],255,cv2.LINE_AA,4)
            m=np.minimum(m,255-q)
        return m
    def over(s,col,al):
        al=np.clip(al,0,1);A=al+s.a*(1-al);k=np.maximum(A,1e-6)[...,None];s.c=(col*al[...,None]+s.c*(s.a*(1-al))[...,None])/k;s.a=A
    def relief(s,m,mat='steel',b=6,round_=False,rough=.5,shadow=6,ink=1.6,flat=0,tint=None,grooves=None,dim=1.):
        """b: how far in from the edge the slope runs (design px); large = a ridge along the middle, like a blade"""
        d=cv2.distanceTransform((m>127).astype(np.uint8),cv2.DIST_L2,5)/SS;t=np.clip(d/b,0,1);h=(np.sin(t*np.pi/2) if round_ else t)*b
        if grooves is not None: h=h-cv2.GaussianBlur(grooves.astype(np.float32)/255,(0,0),.5*SS)*1.5
        h=cv2.GaussianBlur(h.astype(np.float32),(0,0),.55*SS)+rough*(s.f-.5)*.75+rough*(s.n-.5)*1.6
        gx=cv2.Sobel(h,cv2.CV_32F,1,0,ksize=3)/8*SS;gy=cv2.Sobel(h,cv2.CV_32F,0,1,ksize=3)/8*SS
        q=1/np.sqrt(gx*gx+gy*gy+1);nx,ny,nz=-gx*q,-gy*q,q
        l=nx*-.42+ny*-.72+nz*.55;v=np.clip(.40+.62*(l-.42),0,1);r=2*l*nz-.55;sp=np.clip(nx*-.36+ny*-.60+nz*.72,0,1)**26*.55
        v=np.clip(v+sp-.10*(s.n-.5)*rough*2,0,1)*dim
        c=MAT[mat](v) if isinstance(mat,str) else mat(v)
        if tint is not None: c=c*np.asarray(tint,float)/255
        big=cv2.GaussianBlur(cv2.dilate(m,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(int(2*ink*SS)|1,)*2)),(0,0),.4*SS)/255. if ink else m/255.
        if shadow: s.over(np.array([2,2,6],float),cv2.GaussianBlur(np.roll(big,(int(2*SS),int(1*SS)),(0,1)),(0,0),shadow*SS/2.2)*.55*(1 if s.a.max()>0 else .6))
        if ink: s.over(np.array([7,7,13],float),big)
        s.over(c,m/255.)
        return d
    def fill(s,m,col,al=1.): s.over(col if isinstance(col,np.ndarray) and col.ndim==3 else np.array(col,float),m/255.*al)
    def glow(s,m,col,r,al=.8): s.over(np.array(col,float),cv2.GaussianBlur(m,(0,0),r*SS)/255.*al)
    def gem(s,cx,cy,rx,ry,col=(104,240,204),sides=4,rim='gold',ring=3.2):
        """a cut stone in a bezel. White: tinted in the game"""
        P=lambda k,sc,o=0:[(cx+math.sin((i+o)/k*2*math.pi)*rx*sc,cy-math.cos((i+o)/k*2*math.pi)*ry*sc) for i in range(k)]
        if rim: s.relief(s.mask([P(sides,1+ring*1.9/min(rx,ry))]),rim,ring*.9,shadow=5)
        o,i=P(sides,1),P(sides,.46);col=np.array(col,float);L=(-.5,-.86)
        for k in range(sides):
            q=[o[k],o[(k+1)%sides],i[(k+1)%sides],i[k]];mx=sum(p[0] for p in q)/4-cx;my=sum(p[1] for p in q)/4-cy;d=(mx/rx*L[0]+my/ry*L[1])/max(.01,math.hypot(mx/rx,my/ry));s.fill(s.mask([q]),np.clip(col*(.55+.36*d)+max(0,d)*30,0,255))
        s.fill(s.mask([i]),np.clip(col*.96+18,0,255));s.fill(s.mask([[(cx-rx*.30,cy-ry*.26),(cx-rx*.02,cy-ry*.40),(cx+rx*.05,cy-ry*.22),(cx-rx*.18,cy-ry*.05)]]),(255,255,255),.85)
    def done(s,cut=None):
        a=cv2.resize(s.a,(s.w,s.h),interpolation=cv2.INTER_AREA);c=cv2.resize(s.c*s.a[...,None],(s.w,s.h),interpolation=cv2.INTER_AREA)/np.maximum(a,1e-4)[...,None]
        return np.dstack([np.clip(c,0,255),np.clip(a*255,0,255)]).astype(np.uint8)
# shapes ---------------------------------------------------------------------------------------------------------------------------
def bez(*p,n=40):
    p=[np.array(q,float) for q in p];o=[]
    for i in range(n+1):
        t=i/n;q=list(p)
        while len(q)>1: q=[a*(1-t)+b*t for a,b in zip(q,q[1:])]
        o.append(q[0])
    return np.array(o)
def stroke(c,w): # a line of changing width: w(t) = half width
    c=np.asarray(c,float);g=np.gradient(c,axis=0);g/=np.maximum(np.linalg.norm(g,axis=1),1e-6)[:,None];n=np.stack([-g[:,1],g[:,0]],1);t=np.linspace(0,1,len(c));k=np.array([w(x) for x in t])[:,None];return np.vstack([c+n*k,(c-n*k)[::-1]])
horn=lambda w0,p=.8:(lambda t:max(.05,w0*max(0,1-t)**p))
leaf=lambda w,at=.35:(lambda t:max(.05,w*(math.sin(math.pi*min(1,t/at)/2) if t<at else max(0,math.cos(math.pi*(t-at)/(1-at)/2))**.9)))
def curl(cx,cy,r0,r1,a0,a1,n=60): # a spiral, degrees, clockwise from the right
    o=[]
    for i in range(n+1): t=i/n;r=r0+(r1-r0)*t**.8;a=math.radians(a0+(a1-a0)*t);o.append((cx+math.cos(a)*r,cy+math.sin(a)*r))
    return np.array(o)
flipx=lambda P,x:[np.stack([2*x-np.asarray(p)[:,0],np.asarray(p)[:,1]],1) for p in P]
flipy=lambda P,y:[np.stack([np.asarray(p)[:,0],2*y-np.asarray(p)[:,1]],1) for p in P]
swap=lambda P:[np.asarray(p)[:,::-1] for p in P]
rect=lambda x0,y0,x1,y1,c=0:[(x0+c,y0),(x1-c,y0),(x1,y0+c),(x1,y1-c),(x1-c,y1),(x0+c,y1),(x0,y1-c),(x0,y0+c)] if c else [(x0,y0),(x1,y0),(x1,y1),(x0,y1)]

def scroll(x,y,r,a=0,flip=1,tail=30): # a scroll of gold wire: a tail that rolls up. (x, y): where the tail begins, a: its direction
    c=curl(0,0,r,r*.22,200,-250,70);c=np.vstack([bez((-r*.94-tail,r*1.1),(-r*1.3,r*.9),(-r*.99,r*.3),(-r*.94,-r*.34),n=24)[:-1],c]);c=c-c[0];c[:,1]*=flip;q=math.radians(a);return np.stack([x+c[:,0]*math.cos(q)-c[:,1]*math.sin(q),y+c[:,0]*math.sin(q)+c[:,1]*math.cos(q)],1)
wire=lambda w:(lambda t:w*(.35+.65*min(1,t*3))*(1 if t<.8 else 1+.9*math.sin((t-.8)/.2*math.pi/1.35)))
