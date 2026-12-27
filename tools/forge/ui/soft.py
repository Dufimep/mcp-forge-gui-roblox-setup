"""The look of the interface: night lacquer, clouds, champagne gold and jade. Everything round and quiet: no spikes, no bare metal.
Same pieces and sizes as pieces.py (its carved steel was too hard and too sharp). Writes $S/ui/<name>.png"""
import sys;sys.path.insert(0,__file__.rsplit('/',1)[0])
from carve import *
import pieces as old
GOLD=((250,226,172),(198,152,92));NIGHT=((38,48,78),(17,20,38));TEAL=((70,142,146),(26,54,82));JADE=((168,244,216),(58,162,142));RED=((214,110,122),(134,48,72))
def circ(cx,cy,r,n=72): return [(cx+math.cos(i/n*2*math.pi)*r,cy+math.sin(i/n*2*math.pi)*r) for i in range(n)]
def rr(x0,y0,x1,y1,r,n=16): # a rectangle with round corners
    r=min(r,(x1-x0)/2,(y1-y0)/2);o=[]
    for cx,cy,a in((x1-r,y0+r,-90),(x1-r,y1-r,0),(x0+r,y1-r,90),(x0+r,y0+r,180)):
        for i in range(n+1): t=math.radians(a+90*i/n);o.append((cx+math.cos(t)*r,cy+math.sin(t)*r))
    return o
def cap(c,w): # a line of even width with round ends
    c=np.asarray(c,float);return [stroke(c,lambda t:w),circ(*c[0],w,20),circ(*c[-1],w,20)]
def spiral(cx,cy,r,turn=1,a=200,n=60): # the curl inside a cloud
    return np.array([(cx+math.cos(math.radians(a+turn*430*i/n))*r*(1-.80*(i/n)**.9),cy+math.sin(math.radians(a+turn*430*i/n))*r*(1-.80*(i/n)**.9)) for i in range(n+1)])
class Soft(Art):
    def satin(s,m,col,lo=None,hi=None,light=.35,dark=.30,edge=3,shadow=0,al=1.):
        """even colour from top to bottom, a breath of light along its upper edge, a shade along the lower one"""
        k=m/255.;ys=np.where(m.max(1)>0)[0];y0=ys[0] if lo is None else lo*SS;y1=ys[-1] if hi is None else hi*SS;t=np.clip((np.arange(s.H)-y0)/max(1,y1-y0),0,1)[:,None,None];c=np.array(col[0],float)*(1-t)+np.array(col[1],float)*t;c=np.broadcast_to(c,(s.H,s.W,3)).copy()
        g=cv2.GaussianBlur(k.astype(np.float32),(0,0),edge*SS/2);gy=(np.roll(g,-int(edge*SS*.6),0)-np.roll(g,int(edge*SS*.6),0))
        c=c+np.clip(gy,0,1)[...,None]*light*(255-c)*1.3;c=c*(1-np.clip(-gy,0,1)[...,None]*dark)
        if shadow: s.over(np.array([4,5,14],float),cv2.GaussianBlur(np.roll(k,int(shadow*SS*.45),0).astype(np.float32),(0,0),shadow*SS/2.4)*.55*al)
        s.over(np.clip(c,0,255),k*al)
    def ring(s,outer,inner,col=GOLD,**k): s.satin(s.mask([outer],[inner]),col,**k)
    def lines(s,L,w,col=GOLD,**k):
        m=np.zeros((s.H,s.W),np.uint8)
        for c in L:
            for p in cap(c,w): m=np.maximum(m,s.mask([p]))
        s.satin(m,col,**{**dict(light=.25,dark=.15,edge=1.5),**k})
    def cloud(s,L,col=TEAL,w=1.9,shadow=5): # lobes (x, y, r, turn), from the back to the front; each a disc of lacquer with a golden rim and a curl
        for x,y,r,t in L:
            s.satin(s.mask([circ(x,y,r)]),GOLD,shadow=shadow,edge=2);s.satin(s.mask([circ(x,y,r-w)]),col,edge=max(2,r*.3),light=.30,dark=.35)
            if r>8: s.lines([spiral(x,y,r*.66,t,200 if t>0 else -20)],max(.8,w*.52),al=.92)
    def pearl(s,x,y,r,col=JADE,rim=2):
        if rim: s.satin(s.mask([circ(x,y,r+rim)]),GOLD,shadow=4,edge=2)
        m=s.mask([circ(x,y,r)]);s.satin(m,col,edge=r*.5,light=.4,dark=.3);h=s.mask([circ(x-r*.28,y-r*.34,r*.26,24)]);s.over(np.array([255,255,255],float),cv2.GaussianBlur(h.astype(np.float32)/255,(0,0),max(.4,r*.05)*SS)*.8)
    def flame(s,cx,cy,k,col=((255,255,250),(190,246,226))): # a will-o'-the-wisp: a round drop whose tip curls over
        P=np.vstack([bez((0,34),(-34,34),(-38,-4),(-14,-22)),bez((-14,-22),(0,-34),(2,-46),(-6,-58)),bez((-6,-58),(22,-50),(26,-30),(16,-14)),bez((16,-14),(40,4),(32,34),(0,34))]);m=s.mask([P*k+[cx,cy+8*k]]);m=cv2.GaussianBlur(m,(0,0),1.6*k*SS);m=np.clip((m.astype(np.float32)-100)*4.6,0,255).astype(np.uint8)
        s.glow(m,(130,246,212),9*k,.85);s.satin(m,col,edge=6*k,light=.5,dark=.22);q=s.mask([circ(cx-1*k,cy+22*k,11*k)]);s.over(np.array([116,222,196],float),cv2.GaussianBlur(q.astype(np.float32)/255,(0,0),3*k*SS)*.75)
def four(L,W,H): return [q for x,y,r,t in L for q in((x,y,r,t),(W-x,y,r,-t),(x,H-y,r,-t),(W-x,H-y,r,t))]
def two(L,W): return [q for x,y,r,t in L for q in((x,y,r,t),(W-x,y,r,-t))]
def window():
    N=560;E=44;R=48;a=Soft(N,N,3);sq=lambda i:rr(E+i,E+i,N-E-i,N-E-i,R-i)
    m=a.mask([sq(-1)],[sq(24)]);a.over(np.array([6,8,18],float),cv2.GaussianBlur(m.astype(np.float32)/255,(0,0),9*SS)*.6)
    a.satin(a.mask([sq(0)],[sq(11)]),NIGHT,lo=44,hi=516,edge=5);a.ring(sq(0),sq(2.6),edge=2,lo=44,hi=516);a.ring(sq(9.6),sq(11),edge=1,al=.75,lo=44,hi=516)
    L=[bez((128,E+20),(150,E+22),(168,E+20),(186,E+16)),bez((124,E+28),(136,E+31),(146,E+31),(156,E+28))];L+=[c[:,::-1] for c in L];a.lines(corners(L),1.1,al=.7)
    a.cloud(four([(118,49,10,-1),(49,118,10,1),(98,50,15,-1),(50,98,15,1),(74,66,17,1),(66,74,17,-1),(60,60,26,1)],N,N))
    return a.done()
def corners(P,W=560,H=560): return P+flipx(P,W/2)+flipy(P,H/2)+flipy(flipx(P,W/2),H/2)
def crest():
    W,H=520,190;a=Soft(W,H,9);c=W/2
    a.lines([bez((20,146),(70,156),(120,152),(168,140)),bez((W-20,146),(W-70,156),(W-120,152),(W-168,140)),bez((66,163),(104,170),(136,166),(170,156)),bez((W-66,163),(W-104,170),(W-136,166),(W-170,156))],1.5)
    a.cloud(two([(84,140,13,-1),(110,128,19,-1),(142,136,18,1),(146,108,22,-1),(180,122,27,1),(196,150,20,-1)],W),w=2.4)
    a.satin(a.mask([circ(c,92,68)]),GOLD,shadow=9,edge=4);a.satin(a.mask([circ(c,92,64)]),NIGHT,edge=12);a.ring(circ(c,92,58),circ(c,92,56.8),al=.7);a.satin(a.mask([circ(c,92,55)]),((66,150,146),(22,46,72)),edge=16);a.flame(c,90,.88)
    a.cloud(two([(c-34,156,14,1)],W)+[(c,160,19,1)],w=2.4);return a.done()
def foot():
    W,H=300,90;a=Soft(W,H,5);a.lines([bez((14,40),(50,50),(84,48),(108,42)),bez((W-14,40),(W-50,50),(W-84,48),(W-108,42))],1.4);a.cloud(two([(100,42,11,-1),(118,46,16,1)],W),w=2.2);a.pearl(150,45,20,rim=3);return a.done()
def slot(): # white and grey: takes the colour of what lies in it
    N=128;a=Soft(N,N,2);q=lambda i:rr(3+i,3+i,N-3-i,N-3-i,24-i);W=((255,255,255),(196,196,206))
    a.satin(a.mask([q(0)]),W,edge=3);a.satin(a.mask([q(3.2)]),((44,45,54),(78,80,94)),edge=8,light=.10,dark=.2);y,x=np.mgrid[0:a.H,0:a.W]/SS;g=np.exp(-((x-64)**2+(y-104)**2)/2600);a.over(np.array([190,190,202],float),g*.42*(a.mask([q(3.2)])/255.));a.ring(q(7),q(8.2),W,edge=1,al=.30);return a.done()
def pick(): # what you look at: a soft golden line with a glow, a pearl on each side
    N=160;a=Soft(N,N,2);q=lambda i:rr(13+i,13+i,N-13-i,N-13-i,30-i);m=a.mask([q(0)],[q(4)]);a.over(np.array([255,214,140],float),cv2.GaussianBlur(m.astype(np.float32)/255,(0,0),5*SS)*.95);a.satin(m,((255,240,200),(236,186,112)),edge=2)
    for x in(23,137):
        for y in(23,137): a.pearl(x,y,5,rim=1.8)
    return a.done()
def panel():
    N=160;a=Soft(N,N,4);q=lambda i:rr(4+i,4+i,N-4-i,N-4-i,26-i);a.satin(a.mask([q(0)]),((20,25,44),(13,16,31)),edge=4,light=.05,al=.86);a.ring(q(0),q(1.8),((112,136,170),(66,82,118)),edge=1,al=.75);return a.done()
def tab():
    a=Soft(200,72,6);q=lambda i:rr(4+i,4+i,196-i,68-i,32-i);a.satin(a.mask([q(0)]),((255,255,255),(200,200,208)),shadow=3,edge=2);a.satin(a.mask([q(2.6)]),((226,226,232),(158,158,170)),edge=6);return a.done()
def button():
    W,H=240,96;f=Soft(W,H,8);q=lambda i:rr(6+i,6+i,W-6-i,H-6-i,34-i);f.satin(f.mask([q(0)]),((236,236,240),(138,138,154)),edge=9,light=.55,dark=.35);m=f.mask([rr(20,11,W-20,40,16)]);f.over(np.array([255,255,255],float),cv2.GaussianBlur(m.astype(np.float32)/255,(0,0),3*SS)*np.linspace(1,0,f.H)[:,None]**1.5*.20)
    r=Soft(W,H,8);m=r.mask([q(-1)],[q(3)]);r.over(np.array([4,5,14],float),cv2.GaussianBlur(np.roll(r.mask([q(-1)]),2*SS,0).astype(np.float32)/255,(0,0),2.4*SS)*.5*(1-r.mask([q(1)])/255.));r.satin(m,GOLD,edge=2);r.ring(q(6.6),q(7.8),al=.45,edge=1);return f.done(),r.done()
def close_():
    N=112;a=Soft(N,N,4);a.satin(a.mask([circ(56,56,40)]),GOLD,shadow=6,edge=3);a.satin(a.mask([circ(56,56,36.6)]),RED,edge=11);a.ring(circ(56,56,32),circ(56,56,31),al=.5);a.lines([[(44,44),(68,68)],[(68,44),(44,68)]],3.6,((255,248,236),(255,232,214)));return a.done()
def tag(): a=Soft(64,64,4);a.satin(a.mask([circ(32,32,26)]),GOLD,shadow=4,edge=2);a.satin(a.mask([circ(32,32,23.4)]),NIGHT,edge=6);return a.done()
def rule():
    W,H=480,40;a=Soft(W,H,4);m=a.mask([rr(20,18.8,W-20,21.2,1.2)]);x=np.abs(np.arange(a.W)/a.W*2-1);a.satin((m*np.clip((1-x)*1.7,0,1)[None]).astype(np.uint8),GOLD,edge=1);a.lines([spiral(214,20,7,-1,-10),spiral(266,20,7,1,190)],1.2);a.pearl(240,20,7,rim=2);return a.done()
def track():
    a=Soft(160,48,3);q=lambda i:rr(3+i,3+i,157-i,45-i,21-i);a.satin(a.mask([q(0)]),((196,176,140),(120,100,84)),shadow=3,edge=2);a.satin(a.mask([q(2)]),((12,14,28),(24,28,48)),edge=5,light=.04,dark=0);return a.done()
def blade(): # the bars of life and spirit at the top of the screen: a moon with the wisp, two round tubes, a cloud where they end
    W,H=900,240;a=Soft(W,H,20);h1,h2=rr(150,76,742,115,20),rr(150,127,662,153,13);b1,b2=rr(100,66,754,125,29),rr(100,118,674,163,22)
    body=np.maximum(a.mask([b1]),a.mask([b2]));hole=np.maximum(a.mask([h1]),a.mask([h2]));m=np.minimum(body,255-hole);a.satin(m,GOLD,shadow=0,edge=2)
    b1,b2=rr(103,69,751,122,26),rr(103,121,671,160,19);i=np.minimum(np.maximum(a.mask([b1]),a.mask([b2])),255-cv2.dilate(hole,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(5*SS//2*2+1,)*2)));a.satin(i,((52,64,100),(24,29,54)),edge=3)
    a.lines([bez((770,132),(806,140),(842,136),(872,124)),bez((694,152),(726,160),(762,158),(790,150))],1.6)
    a.cloud([(792,112,15,1),(776,86,16,-1),(754,108,23,1),(716,150,12,-1),(690,142,17,1)],w=2.4)
    a.cloud([(34,166,15,-1),(56,182,19,1),(172,180,13,1),(152,188,16,-1)],w=2.4)
    a.satin(a.mask([circ(108,118,74)]),GOLD,shadow=10,edge=4);a.satin(a.mask([circ(108,118,70)]),NIGHT,edge=12);a.ring(circ(108,118,63),circ(108,118,61.6),al=.7);a.satin(a.mask([circ(108,118,60)]),((66,150,146),(22,46,72)),edge=18);a.flame(108,116,.98);return a.done()
def ring(): # round a thumb's button
    W=216;c=W/2;a=Soft(W,W,26);a.ring(circ(c,c,99),circ(c,c,95),((236,214,168),(156,122,84)),shadow=4,edge=2);a.ring(circ(c,c,90),circ(c,c,88.8),al=.45)
    for x,y in((c,c-97),(c,c+97),(c-97,c),(c+97,c)): a.pearl(x,y,4.6,rim=1.8)
    return a.done()
def back(): # a night sky of lacquer: mist below, a pale moon, clouds hardly seen
    W,H=1024,632;y,x=np.mgrid[0:H,0:W].astype(np.float32);t=(y/H)[...,None];c=np.array([17,22,44],float)*(1-t)+np.array([14,27,44],float)*t;m=noise(H,W,260,5)[...,None];c=c+m*np.array([9,17,25])*(.3+t);mx,my=W*.27,H*.44;r=np.hypot(x-mx,y-my)[...,None];c+=np.exp(-(r/300)**2)*np.array([13,34,42])+np.clip((168-r)/4,0,1)*np.array([8,17,20])*(.5+.5*m)
    a=Soft(W,H,3);L=[]
    for bx,by,k in((120,500,1.5),(330,560,1.2),(640,540,1.7),(900,470,1.4),(800,120,1.),(500,90,.8),(60,150,.9)):
        for dx,dy,q,s in((-62,16,20,-1),(66,14,22,1),(-30,2,28,-1),(34,-2,30,1),(2,-14,34,1)): L.append(spiral(bx+dx*k,by+dy*k,q*k,s,200 if s>0 else -20))
        L+=[bez((bx-150*k,by+34*k),(bx-60*k,by+44*k),(bx+40*k,by+42*k),(bx+160*k,by+30*k))]
    q=np.zeros((a.H,a.W),np.uint8)
    for l in L: q=np.maximum(q,a.mask([stroke(l,lambda t:1.1)]))
    q=cv2.resize(q,(W,H),interpolation=cv2.INTER_AREA)[...,None]/255.;c+=q*np.array([20,38,44])*(.35+.65*m);g=1-.42*np.clip(np.hypot((x-W/2)/(W/2),(y-H/2)/(H/2))-.45,0,1)[...,None];c+=rng.random((H,W,1))*1.6;return np.dstack([np.clip(c*g,0,255),np.full((H,W),255.)]).astype(np.uint8)
PIECES=dict(back=back,aura=old.aura,window=window,crest=crest,foot=foot,slot=slot,pick=pick,panel=panel,tab=tab,button=button,close=close_,tag=tag,rule=rule,track=track,blade=blade,ring=ring)
if __name__=='__main__':
    for n in sys.argv[1:] or list(PIECES):
        r=PIECES[n]()
        for k,im in((n,r),) if not isinstance(r,tuple) else (('face',r[0]),('rim',r[1])): cv2.imwrite(OUT+k+'.png',cv2.cvtColor(im,cv2.COLOR_RGBA2BGRA))
