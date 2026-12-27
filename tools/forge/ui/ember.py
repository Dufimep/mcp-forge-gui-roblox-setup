"""The look of the interface: near-black panels, hairlines of gold light, a glow under what can be pressed. Nothing round and shiny,
no ornaments: lines, light and letters. Everything is computed (no pictures of others). Writes $S/ui/<name>.png and the lettering."""
import numpy as np,cv2,sys,math,json,os
S='/tmp/claude-0/s/451803826324/scratchpad';OUT=S+'/ui/';FONT=S+'/view/fonts/Cinzel.ttf';A=np.array
GOLD=A([232,190,112.]);HOT=A([255,244,214.]);DIM=A([132,114,84.]);BLACK=A([11,10,10.]);W1=A([255,255,255.])
SS=3;rng=np.random.default_rng(11)
class Pic:
    """premultiplied, SS times as large; light adds without darkening (straight alpha at the end)"""
    def __init__(s,w,h): s.w,s.h=w,h;s.c=np.zeros((h*SS,w*SS,3),np.float32);s.a=np.zeros((h*SS,w*SS),np.float32);y,x=np.mgrid[0:h*SS,0:w*SS].astype(np.float32);s.x,s.y=(x+.5)/SS,(y+.5)/SS
    def over(s,col,m): m=np.clip(m,0,1);s.c=s.c*(1-m)[...,None]+A(col,np.float32)*m[...,None] if np.ndim(col)==1 else s.c*(1-m)[...,None]+col*m[...,None];s.a=s.a*(1-m)+m
    def light(s,col,m): # as in a room: brightens what is there, and is seen by itself where nothing is
        m=np.clip(m,0,1);s.c=s.c+(A(col,np.float32)-s.c*0.6)*m[...,None]*np.where(s.a[...,None]>.001,1,1);s.a=np.maximum(s.a,m)+0*(m);s.c=np.minimum(s.c,255)
    def done(s):
        c=cv2.resize(s.c,(s.w,s.h),interpolation=cv2.INTER_AREA);a=cv2.resize(s.a,(s.w,s.h),interpolation=cv2.INTER_AREA);rgb=np.where(a[...,None]>1/255,c/np.maximum(a[...,None],1/255),c);return np.dstack([np.clip(rgb,0,255),np.clip(a,0,1)*255]).astype(np.uint8)
    # distances ---------------------------------------------------------------------------------------------------------
    def box(s,x0,y0,x1,y1,r=0): qx=np.abs(s.x-(x0+x1)/2)-(x1-x0)/2+r;qy=np.abs(s.y-(y0+y1)/2)-(y1-y0)/2+r;return np.hypot(np.maximum(qx,0),np.maximum(qy,0))+np.minimum(np.maximum(qx,qy),0)-r
    def seg(s,x0,y0,x1,y1): dx,dy=x1-x0,y1-y0;t=np.clip(((s.x-x0)*dx+(s.y-y0)*dy)/(dx*dx+dy*dy+1e-6),0,1);return np.hypot(s.x-x0-t*dx,s.y-y0-t*dy),t
    def poly(s,P): m=np.zeros((s.h*SS,s.w*SS),np.uint8);cv2.fillPoly(m,[np.round(A(P,float)*SS*16).astype(np.int32)],255,cv2.LINE_AA,4);return m.astype(np.float32)/255
E1=lambda d,w=.5: np.clip(.5-d*w*2*0+(.5-.0)*0+(-d)*1.0+.0,0,1) # one pixel of softness
def edge(d,w): return np.clip(w/2+.5-np.abs(d),0,1)
def fade(t,a,b): return np.clip(t/a,0,1)*np.clip((1-t)/b,0,1) # along a line
def smooth(x): x=np.clip(x,0,1);return x*x*(3-2*x)
def noise(h,w,s,o=5,seed=3):
    g=np.random.default_rng(seed);r=np.zeros((h,w),np.float32);a=1
    for i in range(o):
        n=max(2,int(w/s*2**i)),max(2,int(h/s*2**i));r+=a*cv2.resize(g.random((n[1],n[0]),np.float32),(w,h),interpolation=cv2.INTER_CUBIC);a*=.5
    r-=r.min();return r/r.max()
def hair(p,x0,y0,x1,y1,w=1.4,col=GOLD,al=1.,a=.12,b=.12,glow=0): # a line that comes out of nothing and goes back into it
    d,t=p.seg(x0,y0,x1,y1);f=smooth(fade(t,a,b)) if a>0 or b>0 else 1
    if glow: p.light(col,np.exp(-(d/glow)**2)*f*al*.42)
    p.light(col,edge(d,w)*f*al)
def diamond(p,x,y,r,col=GOLD,al=1.): d=(np.abs(p.x-x)+np.abs(p.y-y)-r)*.707;p.light(col,np.clip(.5-d,0,1)*al)
# pieces ---------------------------------------------------------------------------------------------------------------
def back(): # warm smoke in the dark, a glow behind the title, a fire far below to the right
    W,H=1024,632;y,x=np.mgrid[0:H,0:W].astype(np.float32);u,v=x/W,y/H;n=noise(H,W,420,6,5);m=noise(H,W,150,5,9);c=np.zeros((H,W,3),np.float32)+A([13,11.5,11.])
    c+=smooth((n-.42)*2.2)[...,None]*A([15,10.5,7.])*(.55+.6*m)[...,None]
    c+=np.exp(-((u-.93)/.34)**2-((v-1.02)/.42)**2)[...,None]*A([44,19,8.])*(.35+.9*n)[...,None]+np.exp(-((u-.04)/.30)**2-(v/.17)**2)[...,None]*A([52,41,14.])*(.6+.5*m)[...,None]
    c+=np.exp(-((u-.5)/.6)**2-((v-.5)/.5)**2)[...,None]*A([6,5,4.]);c*=(1-.35*smooth((np.hypot(u-.5,v-.5)-.42)*2.2))[...,None];c+=rng.random((H,W,1))*1.5-.4
    return np.dstack([np.clip(c,0,255),np.full((H,W),255.)]).astype(np.uint8)
def window(): # its edge: a hairline, brighter where the light runs along the top and the bottom; a bracket in two corners
    N=560;E=44;p=Pic(N,N);d=p.box(E,E,N-E,N-E,3);p.over([0,0,0],np.exp(-(np.maximum(d,0)/15)**2)*.62*(d>0));t=(p.x-E)/(N-2*E);s=(p.y-E)/(N-2*E)
    p.light(DIM,edge(d,1.5)*.62);p.light(GOLD,edge(d,2.2)*np.where((s<.02)|(s>.98),smooth(fade(np.clip(t,0,1),.35,.35)),0)*.95)
    for x0,y0,sx,sy,k in((N-E-8,E+8,-1,1,30),(E+8,N-E-8,1,-1,20)):
        q=p.poly([(x0,y0),(x0+sx*k,y0),(x0+sx*(k-5),y0+sy*4),(x0+sx*11,y0+sy*4),(x0+sx*4,y0+sy*11),(x0+sx*4,y0+sy*(k-5)),(x0,y0+sy*k)]);p.light(GOLD,q*(.9 if k==30 else .55))
    return p.done()
def dash(): # broken lines beside an edge
    p=Pic(480,24);hair(p,96,7,300,7,1.2,GOLD,.55,.3,.3);hair(p,20,14,210,14,1.2,GOLD,.8,.4,.15);hair(p,214,14,460,14,1.2,DIM,.8,.1,.5);hair(p,250,20,380,20,1,DIM,.55,.4,.4);return p.done()
def line(): # light in one line (white: it takes a colour); the bright middle and its breath
    p=Pic(512,64);t=np.abs(p.x-256)/256;f=smooth(1-t);d=np.abs(p.y-32);p.light(W1,np.exp(-(d/(3+12*f))**2)*f**1.6*.38);p.light(W1,np.clip(.5+1.1*(.25+f)-d,0,1)*f**.7);return p.done()
def bloom(): # what lights up under a button
    p=Pic(256,128);t=np.abs(p.x-128)/128;u=np.clip((116-p.y)/104,0,1);f=smooth(1-t);p.light(W1,np.where(p.y<=116,np.exp(-(u*2.2/(.18+f))**2),np.exp(-((p.y-116)/3.4)**2))*f*.92);return p.done()
def face(): # the light of a button, white: it takes the colour. Strongest along its lower edge
    p=Pic(240,96);t=np.clip(p.x/240,0,1);f=smooth(fade(t,.22,.22));v=np.clip((p.y-6)/82,0,1);p.over(W1*.92,np.where((p.y>6)&(p.y<88),(.05+.40*v**2.3),0)*(.12+.88*f)*np.clip(fade(t,.015,.015),0,1))
    d=np.abs(p.y-88);p.light(W1,np.exp(-(d/5)**2)*f*.6);p.light(W1,np.clip(1.7-d,0,1)*smooth(fade(t,.12,.12)));return p.done()
def rim(): # the plate under it: dark glass that thins out to the sides, two thin strokes above
    p=Pic(240,96);t=p.x/240;f=smooth(fade(t,.10,.10));p.over(A([13,12,11.]),np.where((p.y>6)&(p.y<88),1,0)*(.30+.48*f));hair(p,18,6.5,150,6.5,1.2,W1*.8,.40,.3,.3);hair(p,112,6.5,222,6.5,1.2,W1*.8,.24,.4,.4);return p.done()
def tab():
    p=Pic(200,72);t=p.x/200;f=smooth(fade(t,.25,.25));d=np.abs(p.y-64);v=np.clip((p.y-14)/50,0,1);p.over(W1,np.where((p.y>14)&(p.y<64),.02+.30*v**2.6,0)*f);p.light(W1,np.exp(-(d/5)**2)*f*.5);p.light(W1,np.clip(1.5-d,0,1)*smooth(fade(t,.2,.2)));return p.done()
def slot(): # a thing lies here (white and grey: it takes a colour). Corner marks, light from below
    N=128;p=Pic(N,N);d=p.box(4,4,N-4,N-4,3);v=np.clip((p.y-4)/120,0,1);i=np.clip(.5-d,0,1);p.over(W1*1,i*0);g=(26+92*v**2.4)[...,None]*A([1,1,1.05]);p.over(g.astype(np.float32),i*.94);p.light(W1*.95,edge(d+.5,1.3)*.52)
    for sx in(1,-1):
        for sy in(1,-1):
            x,y=(5,N-5)[sx<0],(5,N-5)[sy<0];hair(p,x,y,x+sx*15,y,2.4,W1,1,0,0);hair(p,x,y,x,y+sy*15,2.4,W1,1,0,0)
    return p.done()
def pick(): # what you look at
    N=160;p=Pic(N,N);d=p.box(14,14,N-14,N-14,3);p.light(GOLD,np.exp(-(np.abs(d)/6.5)**2)*.55);p.light(HOT,edge(d,2)*.95)
    for sx in(1,-1):
        for sy in(1,-1):
            x,y=(12,N-12)[sx<0],(12,N-12)[sy<0];hair(p,x,y,x+sx*20,y,3.4,HOT,1,0,0);hair(p,x,y,x,y+sy*20,3.4,HOT,1,0,0)
    return p.done()
def panel(): # a field: darker glass, a hairline above, a bright tick where it ends
    N=160;p=Pic(N,N);d=p.box(5,5,N-5,N-5,2);i=np.clip(.5-d,0,1);v=(p.y-5)/150;p.over(np.dstack([20-8*v,18.5-8*v,18-7*v]).astype(np.float32),i*.72);t=(p.x-5)/150;p.light(DIM,edge(d,1.3)*.40);hair(p,8,5,N-40,5,1.3,DIM,.8,.02,.4)
    q=p.poly([(N-24,4),(N-4,4),(N-4,26),(N-6.6,26),(N-6.6,11),(N-13,6.6),(N-24,6.6)]);p.light(A([214,196,160.]),q*.85);return p.done()
def close_(): # a plain X on a breath of red
    N=112;p=Pic(N,N);r=np.hypot(p.x-56,p.y-56);p.light(A([150,20,20.]),np.exp(-(r/34)**2)*.85)
    for x0,x1,w in((38,72,8.4),(74,40,3.6)):
        p.over(W1*.98,p.poly([(x0-w/2,36),(x0+w/2+1,36),(x1+w/2,76),(x1-w/2-1,76)]))
    for x,y in((38,36),(74,36),(39,76),(72,76)): p.over(W1*.98,np.clip(.5-p.box(x-8.5,y-1.3,x+8.5,y+1.3,1),0,1))
    return p.done()
def tag():
    p=Pic(64,64);r=np.hypot(p.x-32,p.y-32);p.over(BLACK,np.clip(26-r,0,1)*.9);p.light(GOLD,edge(r-25.4,1.6)*.95);p.light(DIM,edge(r-21.6,1)*.6);return p.done()
def rule(): # under a heading: strong on the left, gone on the right
    p=Pic(480,24);d,t=p.seg(4,12,476,12);p.light(GOLD,np.exp(-(d/4)**2)*np.exp(-(t/.16)**2)*.5);p.light(GOLD,edge(d,1.5)*(1-t)**1.3);return p.done()
def track():
    p=Pic(160,48);i=np.clip(.5-p.box(3,5,157,43,2),0,1);p.over(A([10,9,9.]),i*.78);hair(p,3,5,157,5,1.3,DIM,.55,.2,.35);hair(p,3,43,157,43,1.5,GOLD,.75,.02,.5);p.light(GOLD,np.clip(.5-p.box(2,5,4.6,43),0,1)*.95);return p.done()
def blade(): # life and spirit: a seal for the level, two slim openings cut off at a slant
    W,H=900,240;p=Pic(W,H);cx,cy=108,118
    def bar(x0,y0,x1,y1,sl,pad):
        hole=p.poly([(x0,y0),(x1,y0),(x1-sl,y1),(x0,y1)]);out=p.poly([(x0-pad,y0-pad),(x1+pad*2.2,y0-pad),(x1-sl+pad*1.6,y1+pad),(x0-pad,y1+pad)]);cover=p.poly([(x0-7,y0-6),(x1+8,y0-6),(x1+8,y1+6),(x0-7,y1+6)]);return hole,np.maximum(out,cover*0),cover
    for x0,y0,x1,y1,sl in((150,76,742,115,22),(150,127,662,153,15)):
        h,o,c=bar(x0,y0,x1,y1,sl,6);corner=p.poly([(x1+8,y0-6),(x1+8,y1+6),(x1-sl-3,y1+6),(x1+3,y0-6)]);p.over(BLACK,np.clip(np.maximum(o,corner*0)-h,0,1)*.96)
        k=(cv2.GaussianBlur(h,(0,0),SS*.8)>.02).astype(np.float32)*(1-h);k=cv2.GaussianBlur(k,(0,0),SS*.35);t=np.clip((p.x-x0)/(x1-x0),0,1);p.light(GOLD,k*(.95-.45*t)*(1-h))
    hair(p,744,62,872,62,1.8,GOLD,.9,.02,.7);hair(p,240,68,760,68,1.4,GOLD,.55,.5,.3);hair(p,664,164,830,164,1.8,GOLD,.75,.02,.7);hair(p,170,170,560,170,1.3,DIM,.8,.2,.5);diamond(p,752,62,4.6,HOT);diamond(p,672,164,3.8,HOT,.9)
    r=np.hypot(p.x-cx,p.y-cy);p.over([0,0,0],np.exp(-(np.maximum(r-72,0)/9)**2)*.5);p.over(A([16,14,13.]),np.clip(75-r,0,1));p.light(A([90,62,20.]),np.exp(-((p.y-178)/46)**2-((p.x-cx)/52)**2)*np.clip(70-r,0,1)*.55)
    p.light(GOLD,edge(r-73,2.6));p.light(GOLD,np.exp(-((r-73)/5)**2)*.3);p.light(DIM,edge(r-64,1.3)*.9);an=np.degrees(np.arctan2(p.y-cy,p.x-cx));q=np.abs((an+7.5)%15-7.5)*np.pi/180*r;p.light(DIM,np.clip(1.1-q,0,1)*np.clip(3.5-np.abs(r-68.5),0,1)*.9)
    for a in(0,90,180,270): diamond(p,cx+math.cos(math.radians(a))*73,cy+math.sin(math.radians(a))*73,7,HOT)
    return p.done()
def ring(): # round a thumb's button
    N=216;p=Pic(N,N);c=N/2;r=np.hypot(p.x-c,p.y-c);an=np.degrees(np.arctan2(p.y-c,p.x-c));p.over([0,0,0],np.exp(-((r-99)/6)**2)*.45);k=.62+.38*np.cos(np.radians((an+90)*2));p.light(GOLD,edge(r-98,2.4)*k);p.light(GOLD,np.exp(-((r-98)/5)**2)*.22*k);p.light(DIM,edge(r-90,1.2)*.75)
    for a in(0,90,180,270): diamond(p,c+math.cos(math.radians(a))*98,c+math.sin(math.radians(a))*98,5.5,HOT)
    return p.done()
def aura(): # behind a figure: a pillar of warm light and smoke
    N=388;p=Pic(N,N);n=cv2.resize(noise(N,N,150,5,21),(N*SS,N*SS));u=(p.x-N/2)/(N/2);v=p.y/N;f=np.exp(-(u/(.34+.30*v))**2)*smooth(v*1.7)*smooth((1-v)*7);p.light(W1,f*(.30+.75*n)*.62);return p.done()
def spark(): # the star that opens a window
    N=160;p=Pic(N,N);c=N/2;x,y=np.abs(p.x-c),np.abs(p.y-c);r=np.hypot(x,y);s=np.maximum(np.exp(-(y/(1.2+3.2*np.clip(1-x/76,0,1)**2))**2)*np.clip(1-x/76,0,1)**1.7,np.exp(-(x/(1.2+3.2*np.clip(1-y/76,0,1)**2))**2)*np.clip(1-y/76,0,1)**1.7);p.light(W1,s);p.light(W1,np.exp(-(r/15)**2)*.8);p.light(W1,np.exp(-(r/44)**2)*.22);return p.done()
def mote(): p=Pic(32,32);r=np.hypot(p.x-16,p.y-16);p.light(W1,np.clip(4.4-r,0,1));p.light(W1,np.exp(-(r/6.5)**2)*.6);return p.done()
PIECES=dict(back=back,window=window,dash=dash,line=line,bloom=bloom,face=face,rim=rim,tab=tab,slot=slot,pick=pick,panel=panel,close=close_,tag=tag,rule=rule,track=track,blade=blade,ring=ring,aura=aura,spark=spark,mote=mote)
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    for n in sys.argv[1:] or list(PIECES): cv2.imwrite(OUT+n+'.png',cv2.cvtColor(PIECES[n](),cv2.COLOR_RGBA2BGRA))
