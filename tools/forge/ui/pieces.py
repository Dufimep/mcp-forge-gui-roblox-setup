import sys;sys.path.insert(0,__file__.rsplit('/',1)[0])
from carve import *
def corners(P,W,H): return P+flipx(P,W/2)+flipy(P,H/2)+flipy(flipx(P,W/2),H/2)
def window(): # the frame of a window, cut into nine; the middle is empty. 560 square, corners of 200, the edge lies 44 in
    N=560;E=44;a=Art(N,N,3)
    # the shade behind the rails
    ring=a.mask([rect(E-2,E-2,N-E+2,N-E+2,10)],[rect(E+22,E+22,N-E-22,N-E-22,4)]);a.over(np.array([6,7,13],float),cv2.GaussianBlur(ring,(0,0),9*SS)/255*.7)
    a.relief(a.mask([rect(E,E,N-E,N-E,16)],[rect(E+13,E+13,N-E-13,N-E-13,10)]),'steel',5.5,rough=.55)
    a.relief(a.mask([rect(E+15,E+15,N-E-15,N-E-15,9)],[rect(E+18.4,E+18.4,N-E-18.4,N-E-18.4,7)]),'gold',1.6,rough=.2,shadow=4,ink=1)
    # what grows on a corner: long blades along both edges, a horn outwards, two curls
    half=[stroke(bez((60,46),(104,24),(150,40),(196,43)),leaf(9.5,.30)),stroke(bez((66,60),(104,70),(134,62),(158,55)),leaf(6,.3)),stroke(bez((50,52),(72,14),(104,18),(118,4)),horn(8.5,.75))]
    P=half+swap(half);P+=[stroke(bez((62,62),(38,36),(26,30),(5,6)),leaf(11,.34))]
    K=[stroke(scroll(66,72,12,8,-1,34),wire(2.1))];K+=swap(K)
    a.relief(a.mask(corners(K,N,N)),'gold',2.2,rough=.25,shadow=4,ink=1.2)
    for q in P: a.relief(a.mask(corners([q],N,N)),'steel',14,rough=.45,shadow=5)
    for x in(54,N-54):
        for y in(54,N-54): a.gem(x,y,13,13)
    return a.done()
def mask_(a,cx,cy,k,eyes=(150,255,222),horns=True): # the guardian's mask: brow, cheeks, jaw, great horns. No skull
    M=lambda L:[[(cx+x*k,cy+y*k) for x,y in p] for p in L]+[[(cx-x*k,cy+y*k) for x,y in p] for p in L]
    B=lambda *p,w,at=.35,h=False:stroke(bez(*p),(horn if h else leaf)(w,.8 if h else at))
    if horns:
        a.relief(a.mask(M([B((14,-34),(58,-40),(92,-66),(84,-128),w=15,h=True)])),'steel',26,rough=.4,shadow=7)
        a.relief(a.mask(M([B((20,-22),(66,-18),(104,-28),(126,-62),w=9,h=True)])),'gold',14,rough=.3)
    a.relief(a.mask(M([B((30,6),(58,6),(70,-4),(78,-20),w=9,h=True),B((26,30),(50,38),(60,34),(72,24),w=8,h=True)])),'steel',12,rough=.4)
    face=[(0,-46),(20,-38),(34,-16),(36,8),(28,34),(13,56),(0,64)]
    a.relief(a.mask([[(cx+x*k,cy+y*k) for x,y in face]+[(cx-x*k,cy+y*k) for x,y in face[::-1]]]),'steel',18,rough=.35,shadow=8)
    a.relief(a.mask(M([[(0,-12),(8,-20),(33,-26),(37,-14),(14,-7),(5,2),(0,4)]])),'gold',6,rough=.25,shadow=3)
    e=a.mask(M([[(9,4),(29,-7),(28,1),(14,8)]]));a.fill(e,(8,8,14));a.glow(e,eyes,5*k,.9);a.fill(e,eyes)
    a.relief(a.mask(M([[(0,10),(5,18),(7,26),(0,31)]])),'steel',5,rough=.2,shadow=2,ink=1.2)
    a.relief(a.mask(M([[(8,34),(24,24),(25,30),(12,42),(0,45),(0,38)]])),'dark',4,rough=.2,shadow=2,ink=1.2)
    a.relief(a.mask(M([[(9,37),(14,34),(12,49)],[(16,33),(20,30),(18,40)]])),'white',3,rough=.1,shadow=1,ink=1)
    a.gem(cx,cy-32*k,6.5*k,9*k,ring=2.4*k)
def crest(): # sits on the upper edge, the title under it
    a=Art(520,190,5);cx=260
    L=[stroke(bez((36,20),(90,60),(150,44),(214,10)),leaf(8,.3))]
    side=lambda P:[np.asarray(p) for p in P]+flipx(P,cx)
    a.relief(a.mask(side([stroke(scroll(238,158,13,186,1,30),wire(2.1)),stroke(scroll(150,162,10,186,1,24),wire(1.9))])),'gold',2.4,rough=.25,shadow=4,ink=1.2)
    for p,w,at in(([(236,150),(170,176),(100,168),(8,164)],10,.25),([(230,136),(176,150),(128,132),(92,112)],9,.3),([(226,124),(190,128),(160,106),(146,78)],8,.32)): a.relief(a.mask(side([stroke(bez(*p),leaf(w,at))])),'steel',14,rough=.45,shadow=5)
    mask_(a,cx,118,.92);return a.done()
def foot(): # the lower edge's stone
    a=Art(300,90,6);cx=150;side=lambda P:[np.asarray(p) for p in P]+flipx(P,cx)
    a.relief(a.mask(side([stroke(scroll(140,50,10,178,-1,24),wire(1.9))])),'gold',2.2,rough=.25,shadow=4,ink=1.2)
    for p,w in(([(138,42),(100,24),(60,30),(6,40)],8),([(140,54),(118,74),(96,74),(76,66)],7)): a.relief(a.mask(side([stroke(bez(*p),leaf(w,.28))])),'steel',12,rough=.45,shadow=5)
    a.gem(cx,46,17,24,ring=4);return a.done()
def button(): # tinted in the game: its face. Then the metal that holds it
    W,H=240,96;a=Art(W,H,8);m=a.mask([rect(8,8,W-8,H-8,9)]);n=noise(a.H,a.W,60*SS,21);st=noise(a.H//6,a.W,14*SS,33);st=cv2.resize(st,(a.W,a.H));y=np.linspace(0,1,a.H)[:,None]
    v=.60+.20*(1-y)+.42*(n-.5)+.22*(st-.5);cr=np.abs(noise(a.H,a.W,40*SS,55)-.5);v+=.20*np.clip(1-cr/.012,0,1)-.10*np.clip(1-np.abs(cr-.02)/.012,0,1);v=np.clip(v,.12,1)
    d=cv2.distanceTransform((m>127).astype(np.uint8),cv2.DIST_L2,5)/SS;v*=.55+.45*np.clip(d/13,0,1);a.over(np.repeat((v*255)[...,None],3,2),m/255.);face=a.done()
    a=Art(W,H,9);a.relief(a.mask([rect(6,6,W-6,H-6,11)],[rect(11.5,11.5,W-11.5,H-11.5,8)]),'white',2.8,rough=.3,shadow=5)
    C=[[(2,4),(12,1),(30,7),(20,14),(15,20),(8,30),(1,13)]]
    a.relief(a.mask(corners(C,W,H)),'gold',5,rough=.35,shadow=4)
    a.relief(a.mask([[(W/2-20,8.5),(W/2,1.5),(W/2+20,8.5),(W/2,15)],[(W/2-20,H-8.5),(W/2,H-1.5),(W/2+20,H-8.5),(W/2,H-15)]]) if 0 else a.mask([[(0,0),(1,0),(1,1)]]),'gold',4,shadow=0,ink=0)
    return face,a.done()
def slot(): # a tile, tinted: dark face and light edge in one, white stays the edge's colour
    W=128;a=Art(W,W,12);m=a.mask([rect(7,7,W-7,W-7,13)]);y,x=np.mgrid[0:a.H,0:a.W]/a.H;r=np.hypot(x-.5,y-.62);v=.13+.34*np.clip(1-r/.72,0,1)**1.6+.10*(a.n-.5)+.05*(a.f-.5)
    a.over(np.repeat((np.clip(v,0,1)*255)[...,None],3,2),m/255.)
    a.relief(a.mask([rect(5,5,W-5,W-5,14)],[rect(11,11,W-11,W-11,10.5)]),'white',3,rough=.4,shadow=4,ink=1.6)
    a.fill(a.mask([rect(15,15,W-15,W-15,8)],[rect(16.6,16.6,W-16.6,W-16.6,7.2)]),(255,255,255),.42)
    C=[[(1,3),(9,1),(22,6),(13,13),(6,22),(1,9)]]
    a.relief(a.mask(corners(C,W,W)),'white',4,rough=.3,shadow=3);return a.done()
def pick(): # laid over the tile that is looked at
    W=160;a=Art(W,W,13);m=a.mask([rect(17,17,W-17,W-17,15)],[rect(22,22,W-22,W-22,12)]);a.glow(m,(255,236,190),6,1);a.relief(m,'gold',2.4,rough=.1,shadow=0)
    C=[stroke(bez((22,22),(34,4),(48,14),(62,16)),leaf(5,.3))];C+=swap(C);a.relief(a.mask(corners(C,W,W)),'gold',7,rough=.2,shadow=3)
    for x in(22,W-22):
        for y in(22,W-22): a.gem(x,y,6,6,ring=2)
    return a.done()
def panel(): # a field inside a window: thin steel, notched corners with a rivet
    W=160;a=Art(W,W,14);o=lambda e,c:[(e+c,e),(W-e-c,e),(W-e-c,e+c*.0),(W-e,e+c),(W-e,W-e-c),(W-e-c,W-e),(e+c,W-e),(e,W-e-c),(e,e+c)]
    m=a.mask([rect(8,8,W-8,W-8,14)]);a.over(np.array([9,10,17],float),m/255.*.80)
    a.relief(a.mask([rect(6,6,W-6,W-6,15)],[rect(9.6,9.6,W-9.6,W-9.6,13)]),'steel',1.9,rough=.3,shadow=4,ink=1.2,dim=.86)
    C=[stroke(bez((12,30),(5,10),(10,5),(30,12)),leaf(3.4,.5))]
    a.relief(a.mask(corners(C,W,W)),'gold',4,rough=.2,shadow=3,ink=1.2)
    for x in(13,W-13):
        for y in(13,W-13): a.gem(x,y,3.4,3.4,ring=1.5)
    return a.done()
def tab(): # a strip of old bronze, tinted
    W,H=200,72;a=Art(W,H,15);p=[(10,6),(W-10,6),(W-4,16),(W-8,H/2),(W-4,H-16),(W-10,H-6),(10,H-6),(4,H-16),(8,H/2),(4,16)]
    m=a.mask([p]);y=np.linspace(0,1,a.H)[:,None];n=noise(a.H,a.W,50*SS,77);v=np.clip(.72-.24*y+.44*(n-.5),0,1);a.relief(m,'white',4,rough=.8,shadow=4)
    q=a.mask([[(14,11),(W-14,11),(W-10,18),(W-13,H/2),(W-10,H-18),(W-14,H-11),(14,H-11),(10,H-18),(13,H/2),(10,18)]]);a.over(np.repeat((v*230)[...,None],3,2),q/255.*.9);return a.done()
def close_():
    a=Art(112,112,16);c=56;P=lambda r:[(c,c-r),(c+r,c),(c,c+r),(c-r,c)];h=[stroke(bez((c+18,c-34),(c+30,c-46),(c+38,c-42),(c+50,c-52)),leaf(4.5,.3))];h+=flipx(h,c);h+=flipy(h,c);a.relief(a.mask(h),'gold',5,rough=.2,shadow=3)
    a.relief(a.mask([P(50)],[P(39)]),'steel',5.5,rough=.4,shadow=5);m=a.mask([P(39)]);y,x=np.mgrid[0:a.H,0:a.W]/a.H;v=np.clip(1-np.hypot(x-.5,y-.42)*2,0,1)[...,None];a.over(np.array([32,14,26],float)+v*np.array([120,34,52],float),m/255.)
    X=[stroke([(c-13,c-13),(c+13,c+13)],lambda t:3.6),stroke([(c+13,c-13),(c-13,c+13)],lambda t:3.6)];a.relief(a.mask(X),'white',3,rough=.1,shadow=3,ink=1.4);return a.done()
def tag(): # the little lozenge for a key or a number
    a=Art(64,64,17);c=32;P=lambda r:[(c,c-r),(c+r,c),(c,c+r),(c-r,c)];a.relief(a.mask([P(29)],[P(21.5)]),'steel',3.6,rough=.3,shadow=4);a.over(np.array([12,13,21],float),a.mask([P(22)])/255.);return a.done()
def rule(): # under a title
    a=Art(480,40,18);c=240;L=[stroke(bez((c-20,20),(c-90,13),(c-160,20),(c-234,20)),leaf(3.4,.16)),stroke(scroll(c-16,20,8,180,1,16),wire(1.6))];L+=flipx(L,c);a.relief(a.mask(L),'gold',3,rough=.2,shadow=3,ink=1.2);a.gem(c,20,9,12,ring=2.4);return a.done()
def track(): # a bar's bed
    W,H=160,48;a=Art(W,H,19);a.relief(a.mask([[(4,H/2),(16,6),(W-16,6),(W-4,H/2),(W-16,H-6),(16,H-6)]],[[(12,H/2),(20,12),(W-20,12),(W-12,H/2),(W-20,H-12),(20,H-12)]]),'steel',3,rough=.35,shadow=4);m=a.mask([[(12,H/2),(20,12),(W-20,12),(W-12,H/2),(W-20,H-12),(20,H-12)]]);b=Art(W,H,19);b.over(np.array([10,10,17],float),m/255.*.9);b.over(a.c,a.a);return b.done()
def blade(): # the bars of life and spirit: the mask, and a long blade that holds them. Openings are empty: the game fills them from behind
    W,H=900,240;a=Art(W,H,20);bx=170
    back=[(bx-20,64),(700,64),(768,58),(826,38),(888,4),(868,58),(838,98),(800,130),(742,156),(660,166),(bx-20,166)]
    holes=[[(bx+14,76),(716,76),(748,73),(722,116),(bx+14,116)],[(bx+14,125),(668,125),(640,153),(bx+14,153)]]
    a.relief(a.mask([back],holes),'steel',9,rough=.55,shadow=7)
    a.relief(a.mask([stroke(bez((740,156),(806,158),(850,130),(880,102)),horn(6,.8)),stroke(bez((560,164),(620,174),(670,178),(716,196)),horn(7,.7)),stroke(bez((470,66),(560,60),(620,50),(668,28)),horn(7,.7)),stroke(bez((250,164),(320,176),(390,174),(450,190)),horn(7,.7))]),'steel',10,rough=.4)
    a.relief(a.mask([stroke([(bx+4,120.5),(722,120.5)],lambda t:2.2)]),'gold',2.2,rough=.1,shadow=2,ink=1)
    a.relief(a.mask([stroke(scroll(196,168,12,14,1,30),wire(2)),stroke(scroll(196,62,12,-14,-1,30),wire(2))]),'gold',2.2,rough=.2,shadow=3,ink=1.2)
    circ=lambda r:[(108+math.cos(i/48*2*math.pi)*r,122+math.sin(i/48*2*math.pi)*r) for i in range(48)]
    a.relief(a.mask([circ(68)],[circ(57)]),'steel',5.5,rough=.4,shadow=7);b=a.mask([circ(57)]);y,x=np.mgrid[0:a.H,0:a.W]/SS;v=np.clip(1-np.hypot(x-108,y-104)/64,0,1)[...,None];a.over(np.array([10,12,20],float)+v*np.array([42,58,78],float),b/255.)
    mask_(a,108,127,.98);a.gem(772,96,9,15,ring=2.8);return a.done()
def ring(): # round a thumb's button
    W=216;a=Art(W,W,26);c=W/2;circ=lambda r:[(c+math.cos(i/72*2*math.pi)*r,c+math.sin(i/72*2*math.pi)*r) for i in range(72)]
    a.relief(a.mask([circ(98)],[circ(88)]),'steel',5,rough=.45,shadow=5);a.relief(a.mask([circ(87)],[circ(84.6)]),'gold',1.3,rough=.1,shadow=2,ink=.8)
    P=[]
    for k in range(4):
        q=[stroke(bez((c-4,12),(c+18,5),(c+36,10),(c+54,24)),leaf(5.2,.3)),stroke(bez((c+4,12),(c-18,5),(c-36,10),(c-54,24)),leaf(5.2,.3))];t=k*math.pi/2;P+=[np.stack([c+(z[:,0]-c)*math.cos(t)-(z[:,1]-c)*math.sin(t),c+(z[:,0]-c)*math.sin(t)+(z[:,1]-c)*math.cos(t)],1) for z in q]
    a.relief(a.mask(P),'steel',7,rough=.3,shadow=3)
    for x,y in((c,13),(c,W-13),(13,c),(W-13,c)): a.gem(x,y,7,7,ring=2.2)
    return a.done()
def back(): # what lies behind everything in a window: ink and smoke, worn lacquer, a faint wheel
    W,H=1024,632;y,x=np.mgrid[0:H,0:W].astype(np.float32);n=noise(H,W,240,3);m=noise(H,W,90,5);f=noise(H,W,7,9);wx=cv2.remap(m,(x+90*(n-.5)).astype(np.float32),(y+150*(m-.5)).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
    v=.075+.20*np.clip(wx-.42,0,1)+.05*(f-.5);c=np.stack([v*150+6,v*176+8,v*226+14],-1)
    br=np.clip(np.abs(noise(H,W,150,31)-.5),0,1);c+=(np.clip(1-br/.006,0,1)*(n>.45)*13)[...,None]
    r=np.hypot(x-W*.27,y-H*.46);a=np.arctan2(y-H*.46,x-W*.27);w=np.zeros((H,W),np.float32)
    for R,t in((236,2.2),(222,.9),(168,1.4),(92,1)): w+=np.exp(-((r-R)/t)**2)
    w+=np.exp(-((r-195)/11)**2)*(np.cos(a*24)>.72)*.8+((r>92)&(r<168))*np.exp(-(np.sin(a*6)*r/3)**2)*.7
    c+=w[...,None]*np.array([26,44,52])*(.4+.6*m[...,None]);g=1-.55*np.clip(np.hypot((x-W/2)/(W/2),(y-H/2)/(H/2))-.45,0,1);return np.dstack([np.clip(c*g[...,None],0,255),np.full((H,W),255.)]).astype(np.uint8)
def aura(): # the fire of a spirit behind whoever stands there: this game's own drawn flames, laid over each other; white, coloured in the game
    N=388;K=3;M=N*K;C=np.zeros((M,M),np.float32);A=C.copy();fr=[]
    for k in(2,3):
        f=cv2.imread(S+f'/view/spr/vfx_film_hq_flame_{k}.png',-1).astype(np.float32)/255;h=f.shape[0]//2
        for i in range(4): c=f[i//2*h:i//2*h+h,i%2*h:i%2*h+h];fr.append((c[...,0]*c[...,3],c[...,3]))
    # which drawing, x and foot, width and height, lean, mirrored, how bright
    L=[(1,.27,.86,.62,.98,-15,0,.34),(5,.73,.86,.62,.98,15,1,.34),(3,.50,.80,.86,1.24,0,0,.40),(0,.20,.95,.52,.74,-20,0,.62),(4,.80,.95,.52,.74,20,1,.62),(2,.37,.93,.64,1.02,-7,1,.70),(6,.63,.93,.64,1.02,7,0,.70),(5,.50,.98,.80,.92,0,0,.92)]
    for q,x,y,w,hh,rot,mi,br in L:
        c,al=fr[q];h=c.shape[0];sx=w*M*1.55/h*(-1 if mi else 1);sy=hh*M*1.12/h;t=math.radians(rot);R=np.array([[math.cos(t)*sx,-math.sin(t)*sy],[math.sin(t)*sx,math.cos(t)*sy]]);o=np.array([x*M,y*M])-R@np.array([h/2,h*.90]);T=np.hstack([R,o[:,None]]).astype(np.float32)
        c,al=[cv2.warpAffine(z,T,(M,M),flags=cv2.INTER_CUBIC) for z in(c,al)];al=np.clip(al,0,1);v=np.clip(c/np.maximum(al,1e-3),0,1);inner=(v>.8).astype(np.uint8);D=cv2.distanceTransform(inner,cv2.DIST_L2,5)/K;v=np.where(v>.8,br*(.30+.70*np.exp(-D/3.4)),br*v*.62);al=cv2.GaussianBlur(al,(0,0),.8)*.96;C=v*al+C*(1-al);A=al+A*(1-al)
    Y,X=np.mgrid[0:M,0:M]/M;fade=np.clip((.99-Y)/.20,0,1)*np.clip(Y/.04,0,1)*np.clip(np.minimum(X,1-X)/.06,0,1);g=cv2.GaussianBlur(A,(0,0),30)*.30;C=C+.8*g*(1-A);A=np.maximum(A,g+A*(1-g));o=cv2.resize(np.dstack([C*fade,A*fade]),(N,N),interpolation=cv2.INTER_AREA);q=np.clip(o[...,0]/np.maximum(o[...,1],1e-4),0,1)*255;return np.dstack([q,q,q,np.clip(o[...,1],0,1)*255]).astype(np.uint8)
PIECES=dict(back=back,aura=aura,window=window,crest=crest,foot=foot,slot=slot,pick=pick,panel=panel,tab=tab,close=close_,tag=tag,rule=rule,track=track,blade=blade,ring=ring)
if __name__=='__main__':
    want=sys.argv[1:] or list(PIECES)+['button']
    for n in want:
        r=button() if n=='button' else PIECES[n]()
        for k,im in((n,r),) if not isinstance(r,tuple) else (('face',r[0]),('rim',r[1])): cv2.imwrite(OUT+k+'.png',cv2.cvtColor(im,cv2.COLOR_RGBA2BGRA))
