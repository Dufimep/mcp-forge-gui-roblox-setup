"""The arena floor of every realm, laid stone by stone and drawn from above: assets/floors/<realm>.png, 1024 x 1024, 64 studs across.
floors.py [realm,realm...]   (needs the python with playwright; draws an SVG and weathers it)"""
import math,random,sys,os,io
from math import pi,cos,sin
H='/home/user/guardian-rising/';C=512;U=16 # sixteen pixels to a stud
hx=lambda c:'#%02x%02x%02x'%tuple(max(0,min(255,int(x+.5))) for x in c)
mix=lambda a,b,t:tuple(x+(y-x)*t for x,y in zip(a,b));W=(255,255,255);K=(24,18,40)
P=lambda r,a:(C+r*U*sin(a),C-r*U*cos(a)) # studs from the middle, clockwise from the top
class Art:
    def __init__(s,seed=1): s.o=[];s.r=random.Random(seed)
    def poly(s,pts,f,st=None,w=0,op=1,cls=''): s.o.append('<path d="M'+'L'.join('%.1f %.1f'%p for p in pts)+f'Z" fill="{hx(f) if f else "none"}"'+(f' stroke="{hx(st)}" stroke-width="{w}" stroke-linejoin="round"' if st else '')+(f' opacity="{op}"' if op<1 else '')+f'{cls}/>')
    def path(s,d,f=None,st=None,w=0,op=1): s.o.append(f'<path d="{d}" fill="{hx(f) if f else "none"}"'+(f' stroke="{hx(st)}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"' if st else '')+(f' opacity="{op}"' if op<1 else '')+'/>')
    def ring(s,r0,r1,f): s.o.append(f'<circle cx="{C}" cy="{C}" r="{(r0+r1)/2*U:.1f}" fill="none" stroke="{hx(f)}" stroke-width="{(r1-r0)*U:.1f}"/>')
    def disc(s,r,f,at=(0,0),st=None,w=0): x,y=P(*at);s.o.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r*U:.1f}" fill="{hx(f)}"'+(f' stroke="{hx(st)}" stroke-width="{w}"' if st else '')+'/>')
    def tile(s,pts,c,var=.10,edge=1): # one stone: its own tone, light on the edge towards the top left, shade on the other
        c=mix(c,W if s.r.random()<.5 else K,s.r.uniform(0,var));cx=sum(p[0] for p in pts)/len(pts);cy=sum(p[1] for p in pts)/len(pts)
        q=[(x+(cx-x)*min(.4,2.2/max(1,math.hypot(cx-x,cy-y))),y+(cy-y)*min(.4,2.2/max(1,math.hypot(cx-x,cy-y)))) for x,y in pts];s.poly(q,c)
        if edge:
            for a,b in zip(q,q[1:]+q[:1]):
                n=(b[1]-a[1],a[0]-b[0]);l=math.hypot(*n) or 1;m=((a[0]+b[0])/2-cx,(a[1]+b[1])/2-cy);sg=1 if n[0]*m[0]+n[1]*m[1]>0 else -1;k=sg*(-.6*n[0]-.8*n[1])/l
                s.o.append(f'<path d="M{a[0]:.1f} {a[1]:.1f}L{b[0]:.1f} {b[1]:.1f}" stroke="{hx(mix(c,W,.45) if k>0 else mix(c,K,.5))}" stroke-width="2.6" stroke-linecap="round" opacity="{abs(k)*.75:.2f}"/>')
    def arc(s,r0,r1,a0,a1,c,n=None,**k): n=n or max(2,int((a1-a0)*r1/1.1));s.tile([P(r1,a0+(a1-a0)*i/n) for i in range(n+1)]+[P(r0,a1-(a1-a0)*i/n) for i in range(n+1)],c,**k)
    def course(s,r0,r1,n,cols,off=0,**k): # a ring of n stones
        for i in range(n): s.arc(r0,r1,(i+off)/n*2*pi,(i+1+off)/n*2*pi,cols[i%len(cols)],**k)
    def around(s,n,fn,off=0):
        for i in range(n): fn((i+off)/n*2*pi,i)
    def leaf(s,a,r0,r1,w,c,c2=None,bend=0,vein=True): # pointed on both ends, along a ray
        n=9;m=lambda t,q:P(r0+(r1-r0)*t,a+bend*t+q*w*sin(pi*t**.8)/(r0+(r1-r0)*t+.4));L=[m(i/n,-1) for i in range(n+1)];R=[m(i/n,1) for i in range(n+1)];M=[m(i/n,0) for i in range(n+1)]
        s.poly(L+M[::-1],c,mix(c,K,.5),1.5);s.poly(R+M[::-1],c2 or mix(c,K,.18),mix(c,K,.5),1.5)
        if vein: s.path('M'+'L'.join('%.1f %.1f'%p for p in M),None,mix(c,W,.5),2,.7)
    def star(s,n,r0,r1,c,off=0,c2=None,line=None): # facets, half light, half shade
        for i in range(n):
            a=(i+off)/n*2*pi;t,l,r=P(r1,a),P(r0,a-pi/n),P(r0,a+pi/n);o=(C,C);s.poly([o,l,t],c,line or mix(c,K,.45),2);s.poly([o,t,r],c2 or mix(c,K,.28),line or mix(c,K,.45),2)
    def spiral(s,n,r0,r1,turn,w,c,op=1):
        for i in range(n):
            a=i/n*2*pi;m=16;L=[];R=[]
            for k in range(m+1): t=k/m;r=r0+(r1-r0)*t;q=a+turn*t;h=w*sin(pi*min(1,t*.9+.05))/max(r,1);L.append(P(r,q-h));R.append(P(r,q+h))
            s.poly(L+R[::-1],c,mix(c,K,.4),1.5,op)
    def gem(s,r,a,w,h,c): s.poly([P(r+h,a),P(r,a+w/r),P(r,a)],mix(c,K,.12));s.poly([P(r+h,a),P(r,a),P(r,a-w/r)],mix(c,W,.45));s.poly([P(r-h,a),P(r,a+w/r),P(r,a)],mix(c,K,.42));s.poly([P(r-h,a),P(r,a),P(r,a-w/r)],c)
    def wave(s,r,amp,n,w,c,op=1): s.path('M'+'L'.join('%.1f %.1f'%P(r+amp*sin(n*k/240*2*pi),k/240*2*pi) for k in range(241))+'Z',None,c,w,op)
def frame(s,stone,trim,accent,n=48): # what every ring shares: a kerb, two courses of paving, a fine inlay
    s.disc(32,mix(stone,K,.62));s.course(30.4,31.9,n,[mix(stone,K,.22),mix(stone,K,.32)]);s.ring(29.7,30.3,trim);s.ring(29.85,30.1,mix(trim,W,.45))
def paving(s,r0,r1,rows,cols,n0): # broken courses that stay about as wide as they are deep
    for k in range(rows): a=r0+(r1-r0)*k/rows;b=r0+(r1-r0)*(k+1)/rows;s.course(a,b,max(6,int(n0*(a+b)/2/((r0+r1)/2))),[cols[(k+q)%len(cols)] for q in range(len(cols))],off=k*.5)
G=(255,206,92)
def bamboo(s):
    st,mo,le,l2=(196,188,160),(150,176,122),(86,158,78),(190,216,112);frame(s,st,le,G);paving(s,21,29.6,3,[st,mix(st,mo,.35),st,mix(st,mo,.15)],40);s.ring(20.2,20.9,(96,122,74));s.disc(20.2,mix(mo,K,.35));paving(s,8,20,4,[mix(st,W,.25),mix(st,mo,.2)],34)
    s.around(8,lambda a,i:s.leaf(a,8.6,20,2.5,le,mix(le,l2,.35),.35));s.around(8,lambda a,i:s.leaf(a,8.6,16,1.5,l2,None,-.3),.5)
    s.around(16,lambda a,i:s.leaf(a,22,28.6,.9,mix(le,l2,(i%2)*.6),None,.16),.25);s.ring(7.6,8.4,G);s.disc(7.6,(70,120,72));s.around(12,lambda a,i:s.leaf(a,1.2,7,1.25,l2 if i%2 else mix(l2,W,.4)));s.disc(1.5,G,st=(150,110,40),w=3)
def ember(s):
    st,d,f,y=(108,80,84),(70,50,58),(255,110,36),(255,206,96);frame(s,st,f,y);s.disc(29.7,(210,70,24))
    s.around(24,lambda a,i:[s.tile([P(29.4,a+.012),P(29.4,a+2*pi/24-.012),P(22.4+s.r.uniform(-.8,.8),a+2*pi/24-.02),P(23+s.r.uniform(-.8,.8),a+.02)],d if i%2 else st),s.tile([P(22.0,a+.02),P(21.6,a+2*pi/24-.02),P(15.8+s.r.uniform(-.7,.7),a+2*pi/24-.03),P(16+s.r.uniform(-.7,.7),a+.03)],st if i%3 else mix(st,W,.12))])
    s.disc(15.4,(236,96,30));s.disc(14.9,(96,42,40));s.spiral(9,3.2,15,1.0,2.5,f);s.spiral(9,3.2,13,1.0,1.2,y);s.star(8,3.4,7.6,(255,150,50),0,(210,70,30));s.star(8,1.8,4.2,y,.5,(255,170,60));s.disc(1.3,(255,246,206))
def storm(s):
    st,b,n,w=(206,204,196),(72,126,196),(38,66,122),(240,248,255);frame(s,st,b,w);s.disc(29.7,n)
    for row in range(5): # scales of the sea
        r=29.2-row*2.3;m=30
        for i in range(m):
            a=(i+.5*(row%2))/m*2*pi
            for q,c in((1.55,w),(1.3,b),(.9,w),(.65,mix(b,W,.35)),(.3,w)): x,y=P(r-.6,a);R=q*U*r/21;s.o.append(f'<path d="M{x-R:.1f} {y:.1f}A{R:.1f} {R:.1f} 0 0 1 {x+R:.1f} {y:.1f}Z" fill="{hx(c)}" transform="rotate({math.degrees(a):.1f} {x:.1f} {y:.1f})"/>')
    s.ring(17.6,18.6,mix(st,K,.2));s.disc(17.7,st);paving(s,11,17.4,2,[st,mix(st,b,.18)],28);s.disc(11,mix(n,K,.1));s.spiral(5,1.2,11,2.4,2.1,b);s.spiral(5,1.2,11,2.4,.8,w)
    B=[(-1.6,7.6),(2.6,7.6),(.6,2.0),(3.6,2.0),(-2.2,-8.2),(-.5,-1.2),(-3.4,-1.2)];s.poly([(C+x*U,C-y*U) for x,y in B],(255,226,110),(150,100,30),6);s.poly([(C+x*U*.62+3,C-y*U*.62) for x,y in B],(255,250,214))
def moon(s):
    st,v,d,y=(204,200,230),(140,112,206),(60,46,110),(255,238,180);frame(s,st,v,y);paving(s,23.4,29.6,2,[st,mix(st,v,.22)],44);s.disc(23.4,d);s.ring(22.7,23.3,y)
    def phase(a,i):
        r=2.1;x,y0=P(19.4,a);s.disc(r,(40,30,82),(19.4,a),st=y,w=3);k=(i-6)/6;R=r*U*.88;f=1-abs(k)
        if i==0: return
        sw=1 if k<0 else 0;s.path(f'M{x:.1f} {y0-R:.1f}A{R:.1f} {R:.1f} 0 0 {1 if k>0 else 0} {x:.1f} {y0+R:.1f}A{max(1,R*abs(1-2*f)):.1f} {R:.1f} 0 0 {(0 if f<.5 else 1) if k<0 else (1 if f<.5 else 0)} {x:.1f} {y0-R:.1f}Z',y)
    s.around(12,phase);s.ring(15.6,16.1,y);s.disc(15.6,mix(d,v,.35));s.around(24,lambda a,i:s.poly([P(15.4,a-.04),P(15.4,a+.04),P(12.4 if i%2 else 11.2,a)],mix(v,W,.35)));s.disc(10.6,st);s.disc(9.9,(74,58,136))
    s.disc(8.6,y);s.o.append(f'<circle cx="{C+44}" cy="{C-30}" r="{7.4*U:.0f}" fill="{hx((74,58,136))}"/>');[s.star_at(r,a,q,(255,250,226)) for r,a,q in((4.6,.9,1.5),(6.6,.35,.8),(6.0,1.6,.9),(2.2,2.0,.7))];s.around(40,lambda a,i:s.disc(.16,y,(25.0 if i%2 else 28.0,a)))
def star_at(s,r,a,q,c): x,y=P(r,a);s.poly([(x+(q if k%2==0 else q*.34)*U*sin(k*pi/4),y-(q if k%2==0 else q*.34)*U*cos(k*pi/4)) for k in range(8)],c)
Art.star_at=star_at
def celestial(s):
    st,g,b=(248,240,224),(236,178,72),(126,186,232);frame(s,st,g,W);paving(s,22.6,29.6,2,[st,mix(st,g,.16)],40);s.around(16,lambda a,i:s.gem(26.1,a,1.0,1.7,g if i%2 else b));s.ring(21.7,22.6,g);s.disc(21.7,mix(b,W,.15));
    s.around(32,lambda a,i:s.poly([P(9,a-.07),P(21.4 if i%2==0 else 18.2,a),P(9,a+.07)],G if i%2==0 else (255,250,236),(190,130,50),1.5));s.around(8,lambda a,i:[s.disc(q,(255,255,255),(16.2+dr,a+da)) for q,dr,da in((1.5,0,0),(1.1,-.4,.09),(1.1,-.4,-.09),(.8,-.6,.155),(.8,-.6,-.155))],.5)
    s.disc(9.8,g);s.disc(9.1,st);s.around(8,lambda a,i:s.leaf(a,1.8,8.8,1.9,(255,255,255),(236,226,206)));s.around(8,lambda a,i:s.leaf(a,1.8,6.4,1.1,G,(232,170,70)),.5);s.disc(2.0,G,st=(180,120,40),w=4);s.disc(1.1,(255,250,226))
def frost(s):
    st,i1,i2=(222,236,248),(130,190,236),(72,126,190);frame(s,st,i1,W);s.disc(29.7,i2);
    s.around(18,lambda a,i:[s.tile([P(29.5,a+.01),P(29.5,a+pi/9-.01),P(23.6,a+pi/18+.09),P(22.6,a+pi/18-.09)],mix(st,i1,.1*(i%3))),s.tile([P(29.0,a+.002),P(22.8,a+pi/18-.11),P(20.8,a),P(22.8,a-pi/18+.11)],mix(i1,W,.35 if i%2 else .5))]);s.ring(19.6,20.4,W);s.disc(19.6,(60,108,176));paving(s,12.5,19.4,2,[(96,152,212),(84,138,200),(110,166,222)],26);s.disc(12.5,(66,116,184))
    def arm(a,i):
        L=lambda r0,a0,r1,a1,w,c:s.path('M%.1f %.1fL%.1f %.1f'%(*P(r0,a0),*P(r1,a1)),None,c,w)
        for c,e in(((36,78,146),9),(W,0)):
            L(0,a,18.4,a,13+e,c)
            for r,q in((6,3.2),(10,4.4),(14,3.0)):
                for sg in(-1,1): x=r+q*.75;L(r,a,x,a+sg*q*.72/x,9+e,c)
    for k in(0,1): s.around(6,arm);break
    s.star(6,2.0,4.6,(214,240,255),.5,(150,206,244));s.star(6,1.0,2.4,W,0,(206,234,255));s.around(6,lambda a,i:s.gem(16.6,a,1.1,2.0,(150,220,255)),.5)
def abyss(s):
    st,t,d,c=(150,186,190),(70,196,196),(24,70,104),(255,150,150);frame(s,st,t,W);paving(s,24.4,29.6,2,[st,mix(st,t,.25)],44);s.disc(24.4,d)
    for k in range(5): s.wave(23.2-k*1.15,.5,24-k,7-k*.6,mix(t,d if k%2 else W,.25))
    s.ring(16.9,17.7,(236,206,140));s.disc(17.0,(34,104,132));s.around(13,lambda a,i:[s.leaf(a,2.4,16.4,2.7,mix(c,W,.25+.25*(i%2)),mix(c,W,.02+.2*(i%2)),vein=True)]);s.disc(5.4,(236,206,140));s.disc(4.8,(30,92,120));s.spiral(3,.3,4.8,3.4,.62,(150,244,236));s.disc(1.5,(240,255,250),st=(110,200,200),w=4);s.around(26,lambda a,i:s.disc(.42,(214,255,250) if i%2 else (120,226,220),(27,a)))
def dune(s):
    st,d,l,t=(238,208,150),(206,160,96),(40,92,186),(56,176,168);frame(s,st,l,G);paving(s,24.8,29.6,2,[st,mix(st,d,.4)],44);s.ring(24.0,24.8,G);s.disc(24.0,l)
    s.around(36,lambda a,i:s.poly([P(23.8,a-.085),P(23.8,a+.085),P(20.4,a)],st if i%2 else (226,110,70)));s.ring(19.4,20.2,G);s.disc(19.4,mix(st,W,.2));s.around(16,lambda a,i:s.leaf(a,8,19,2.2,l if i%2 else t,mix(l if i%2 else t,K,.25)));s.around(16,lambda a,i:s.leaf(a,8,15,1.2,st,d),.5);s.disc(9.2,G);s.disc(8.6,l)
    e=lambda k:'M%.1f %.1fQ%.1f %.1f %.1f %.1fQ%.1f %.1f %.1f %.1fZ'%(C-7.6*U*k,C,C,C-8.6*U*k,C+7.6*U*k,C,C,C+7.0*U*k,C-7.6*U*k,C);s.path(e(1),(250,240,214),(30,40,80),8);s.disc(3.1,t,st=(24,60,90),w=6);s.disc(1.5,(20,24,50));s.disc(.55,W,(1.2,-.7));s.path('M%.1f %.1fQ%.1f %.1f %.1f %.1f'%(C-7.8*U,C-3.4*U,C,C-10.4*U,C+7.8*U,C-3.4*U),None,G,12)
def fungal(s):
    st,p,g,y=(128,116,160),(150,86,206),(120,246,204),(255,236,150);frame(s,st,g,W);s.disc(29.7,(52,42,84));rn=s.r
    for i in range(70): # round stepping stones in moss
        a=i*2.39996;r=29.0-(i/70)**.9*9.0;s.disc(1.35+rn.uniform(-.25,.3),mix(st,p if i%3 else (90,150,150),rn.uniform(.05,.35)),(r-.6,a),st=(36,28,62),w=5)
    s.ring(18.6,19.3,g);s.disc(18.6,(70,48,120));s.around(12,lambda a,i:[s.leaf(a,4,18.2,2.7,p if i%2 else (92,120,220),mix(p if i%2 else (92,120,220),K,.24)),s.disc(.55,g,(13.4,a)),s.disc(.38,g,(10.8,a+.05)),s.disc(.38,g,(10.8,a-.05)),s.disc(.3,y,(15.6,a))]);s.disc(6.4,(226,214,232));s.around(28,lambda a,i:s.path('M%.1f %.1fL%.1f %.1f'%(*P(2.2,a),*P(6.2,a)),None,(168,150,190),3));s.disc(2.6,g,st=(50,130,120),w=5);s.star_at(0,0,2.0,(240,255,246))
def iron(s):
    st,d,b,f=(126,124,146),(78,74,96),(214,152,84),(255,150,60);s.disc(32,(40,36,52));n=36;s.around(n,lambda a,i:s.tile([P(31.9,a-.045),P(31.9,a+.045),P(29.4,a+.06),P(29.4,a-.06)],b));s.disc(30.0,mix(b,K,.15));s.disc(29.0,d);s.course(21.6,28.6,12,[st,mix(st,K,.12)]);s.around(48,lambda a,i:s.disc(.32,mix(b,W,.2),(27.6 if i%2 else 22.6,a),st=(60,44,40),w=2))
    s.disc(21.4,(48,42,58));s.around(40,lambda a,i:s.poly([P(21.0,a),P(21.0,a+pi/40),P(18.8,a+pi/40+.07),P(18.8,a+.07)],(255,190,60) if i%1==0 else d));s.disc(18.6,st);s.disc(17.9,(52,46,64));s.course(9.8,17.4,8,[mix(st,W,.12),mix(st,b,.2)]);s.around(8,lambda a,i:s.disc(1.4,f,(13.6,a),st=(80,50,40),w=6),.5);s.around(8,lambda a,i:s.disc(.6,(255,226,150),(13.6,a)),.5)
    s.around(12,lambda a,i:s.poly([P(9.6,a-.13),P(9.6,a+.13),P(7,a+.2),P(7,a-.2)],b));s.disc(8.0,b,st=(90,60,40),w=5);s.disc(5.8,(60,50,64));s.star(8,2.2,5.4,(230,170,100),0,(160,104,62));s.disc(1.7,f);s.disc(.9,(255,240,190))
def blood(s):
    st,r,d,p=(134,112,138),(190,34,58),(46,30,54),(255,120,110);frame(s,st,r,p);paving(s,23.8,29.6,2,[st,mix(st,K,.15),mix(st,r,.14)],40);s.around(20,lambda a,i:s.poly([P(29.4,a),P(26.4,a+.05),P(24.2,a),P(26.4,a-.05)],r,(80,14,34),2));s.ring(23.0,23.8,d);s.disc(23.0,(62,40,70))
    cs=[(206,40,66),(236,104,70),(150,40,110),(214,60,90)]
    def rose(a,i): s.arc(15.4,22.4,a+.03,a+pi/8-.03,cs[i%4]);x,y=P(15.4,a+pi/16);s.disc(1.9,cs[(i+1)%4],(14.0,a+pi/16),st=d,w=7)
    s.around(16,rose);s.ring(11.4,12.2,st);s.disc(11.4,d);s.around(8,lambda a,i:s.leaf(a,3.0,11.0,2.6,r,(130,18,44)));s.around(8,lambda a,i:s.leaf(a,2,8,1.3,(255,130,110),(214,60,70)),.5);s.disc(3.4,d);s.star(4,1.2,3.2,(255,214,190),0,(226,120,110))
def prism(s):
    cs=[(150,232,246),(250,170,226),(200,170,250),(252,232,164),(170,240,206),(168,190,252)];st=(224,214,246);frame(s,st,(170,130,236),W);s.disc(29.7,(120,96,190));R=[29.5,24,18.4,12.8,7.4,0];n=18
    for k in range(5):
        m=[24,20,16,12,8][k]
        for i in range(m):
            a0,a1,h=i/m*2*pi,(i+1)/m*2*pi,(i+.5)/m*2*pi;o,q=R[k],R[k+1];c=cs[(i*2+k)%6];e=cs[(i*2+k+3)%6]
            s.tile([P(o,a0),P(o,a1),P(q+.2,h)] if q else [P(o,a0),P(o,a1),(C,C)],mix(c,W,.12),.16)
            if q: s.tile([P(q+.2,h),P(o,a1),P(q+.2,h+2*pi/m)],mix(e,(120,96,190),.16),.16)
    s.star(8,2.4,6.8,(255,250,255),0,(206,190,246));s.star(8,1.3,3.2,(150,240,255),.5,(110,190,240))
def grave(s):
    st,g,d,b=(148,156,152),(120,246,190),(52,62,64),(232,226,206);frame(s,st,mix(st,K,.35),g);paving(s,21.6,29.6,3,[st,mix(st,(110,140,110),.3),mix(st,K,.12)],38);s.ring(20.8,21.6,d);s.disc(20.8,(66,80,80));s.around(20,lambda a,i:s.path('M%.1f %.1fQ%.1f %.1f %.1f %.1f'%(*P(11,a),*P(16,a+.12),*P(20.2,a)),None,b,15));s.around(20,lambda a,i:s.disc(.62,b,(20.0,a)))
    s.disc(11.6,b);s.disc(10.9,(40,54,56));s.around(12,lambda a,i:s.leaf(a,7.6,10.6,.9,g,(60,170,130)));
    s.path(f'M{C-88} {C-20}C{C-96} {C-128} {C+96} {C-128} {C+88} {C-20}C{C+90} {C+22} {C+62} {C+30} {C+50} {C+44}L{C+46} {C+92}L{C-46} {C+92}L{C-50} {C+44}C{C-62} {C+30} {C-90} {C+22} {C-88} {C-20}Z',b,(96,92,84),5)
    for x in(-38,38): s.o.append(f'<ellipse cx="{C+x}" cy="{C-8}" rx="23" ry="27" fill="#24383a"/><ellipse cx="{C+x}" cy="{C-6}" rx="11" ry="14" fill="{hx(g)}"/>')
    s.poly([(C,C+22),(C-11,C+46),(C+11,C+46)],(36,56,58));[s.path(f'M{C+x} {C+62}L{C+x} {C+92}',None,(96,92,84),4) for x in(-27,-9,9,27)]
def astral(s):
    n,g,w,c=(34,42,116),(255,216,120),(226,232,255),(140,206,255);st=(196,204,240);frame(s,st,g,W);paving(s,25.6,29.6,1,[st,mix(st,c,.25)],36);s.disc(25.6,n);rn=s.r;s.ring(24.7,25.4,g)
    for i in range(90): s.disc(rn.choice((.07,.1,.16)),w,(rn.uniform(8,24),rn.uniform(0,2*pi)))
    for r in(22.2,17.4,12.6): s.path(f'M{C-r*U:.0f} {C}A{r*U:.0f} {r*U:.0f} 0 1 1 {C+r*U:.0f} {C}A{r*U:.0f} {r*U:.0f} 0 1 1 {C-r*U:.0f} {C}Z',None,g,3,.75)
    for r,a,q,col in((22.2,.7,1.5,c),(22.2,3.7,1.1,(255,160,130)),(17.4,2.2,1.8,(200,160,255)),(17.4,5.2,1.0,(150,240,190)),(12.6,4.3,1.2,(255,190,110)),(12.6,1.2,.8,w)): s.disc(q,col,(r,a),st=mix(col,K,.45),w=5);s.disc(q*.4,mix(col,W,.6),(r+q*.35,a-.02))
    for con in([(20,-.5),(18.6,-.2),(20.6,.1),(17.8,.35),(15,.2)],[(19.6,2.9),(21,3.2),(18.6,3.4),(15.4,3.2)],[(20.4,4.3),(18.8,4.6),(20.6,4.9),(15.2,4.8)]):
        s.path('M'+'L'.join('%.1f %.1f'%P(*p) for p in con),None,c,2.5,.8);[s.star_at(*p,.75,W) for p in con]
    s.disc(9.0,g);s.disc(8.4,(60,74,180));s.star(8,3.0,8.0,g,0,(214,150,60));s.star(8,2.0,5.0,w,.5,c);s.disc(1.5,(255,250,226))
def void(s):
    st,d,v,c=(92,76,128),(38,26,64),(214,96,255),(120,226,255);frame(s,st,v,W);s.disc(29.7,(120,40,180));rn=s.r
    for k,(o,q,m) in enumerate(((29.4,23.4,18),(23.0,17.6,15),(17.2,12.4,12))): # shards that no longer meet
        for i in range(m): a=(i+.5*k)/m*2*pi;e=2*pi/m;j=lambda x:rn.uniform(-x,x);s.tile([P(o+j(.2),a+.02+j(.02)),P(o+j(.2),a+e-.02+j(.02)),P(q+j(.6),a+e-.03+.10+j(.03)),P(q+j(.6),a+.03+.10+j(.03))],mix(st,d,rn.uniform(0,.6)))
    s.disc(12.0,(24,14,44));s.spiral(9,2,12,1.5,1.5,v);s.spiral(9,3,11,1.5,.5,(250,206,255));e=lambda k,h:'M%.1f %.1fQ%.1f %.1f %.1f %.1fQ%.1f %.1f %.1f %.1fZ'%(C-7.4*U*k,C,C,C-h*U*k,C+7.4*U*k,C,C,C+h*U*k,C-7.4*U*k,C);s.path(e(1.12,9),(30,14,54),v,7);s.path(e(.94,8.2),(240,190,255));s.disc(3.3,v,st=(90,20,140),w=6);s.path(f'M{C} {C-50}Q{C+20} {C} {C} {C+50}Q{C-20} {C} {C} {C-50}Z',(22,10,40));s.disc(.45,W,(1.6,-.6))
ALL=['bamboo','ember','storm','moon','celestial','frost','abyss','dune','fungal','iron','blood','prism','grave','astral','void']
def weather(png): # worn and dusty: broad stains, fine grain, a soft shadow along the kerb; a clean round edge
    import numpy as np;from PIL import Image,ImageFilter
    im=np.asarray(Image.open(io.BytesIO(png)).convert('RGB').resize((1024,1024),Image.LANCZOS)).astype(float);g=np.random.default_rng(3);f=np.zeros((1024,1024))
    for k,a in((6,.5),(14,.3),(40,.2)): n=Image.fromarray((g.random((k,k))*255).astype('uint8')).resize((1024,1024),Image.BICUBIC);f+=(np.asarray(n)/255-.5)*a
    gr=np.asarray(Image.fromarray((g.random((512,512))*255).astype('uint8')).resize((1024,1024),Image.BILINEAR))/255-.5
    y,x=np.mgrid[:1024,:1024];r=np.hypot(x-511.5,y-511.5)/16;k=1+f*.34+gr*.07;k*=1-.16*np.clip((r-26)/6,0,1);im=np.clip(im*k[...,None],0,255);a=np.clip((31.9-r)*16,0,1)*255
    return Image.fromarray(np.dstack([im,a]).astype('uint8'),'RGBA')
SHOT="const{chromium}=require('playwright'),fs=require('fs');(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:1024,height:1024},deviceScaleFactor:2});for(const f of process.argv.slice(1)){await p.setContent(fs.readFileSync(f,'utf8'));await p.screenshot({path:f+'.png'})}await b.close()})()"
if __name__=='__main__':
    import subprocess,tempfile;ids=sys.argv[1].split(',') if len(sys.argv)>1 else ALL;D=tempfile.mkdtemp(dir=os.environ.get('TMP_FLOORS','/tmp/claude-0/s/451803826324/scratchpad'));F=[]
    for i in ids: s=Art(ALL.index(i)+3);globals()[i](s);F.append(f'{D}/{i}.html');open(F[-1],'w').write(f'<body style="margin:0;background:#000"><svg width="1024" height="1024" viewBox="0 0 1024 1024">{"".join(s.o)}</svg>')
    subprocess.run(['node','-e',SHOT,*F],check=True)
    for i,f in zip(ids,F): im=weather(open(f+'.png','rb').read());o=H+f'assets/floors/{i}.png';im.save(o);print(i,os.path.getsize(o)//1024,'KB')
