"""Spirit beasts, summons and mobs on four legs, on wings and without legs: sculpted bodies on the old joints."""
import json
from kit import *
from kit import _tag
J={(e['folder'],e['name']):e for e in json.load(open('/tmp/claude-0/s/451803826324/scratchpad/m3/figs.json'))}
def fig(folder,name):
    e=J[folder,name];f=Figure(name,e['attrs']['Height']);f.folder=folder
    for j in e['joints']:
        if j['n']!='Root': f.joint(j['n'],[round(x,4) for x in j['p']],j.get('u') or 'Root')
    return f
class at: # a joint's place, with x mirrored on demand
    def __init__(s,f,n): s.p=np.array(f.J[n][0])
    def __call__(s,x=0,y=0,z=0): return tuple(s.p+np.array([x,y,z]))
def hit(clay,o,d,far=14): # where a ray from outside meets the sculpture: point and normal
    o,d=np.array(o,float),np.array(d,float);d/=np.linalg.norm(d);t=np.linspace(0,far,1400);v=clay.field(o+t[:,None]*d);i=np.argmax(v<0)
    if v[i]>=0: i=np.argmin(v)
    p=o+t[i]*d;e=.03;n=np.array([clay.field((p+np.eye(3)[k]*e)[None])[0]-clay.field((p-np.eye(3)[k]*e)[None])[0] for k in range(3)]);return p,n/(np.linalg.norm(n)+1e-9)
def aim(p,at,n,roll=0,up=(0,1,0)): # turns a piece that looks to -z towards n
    z=-np.array(n,float);z/=np.linalg.norm(z);x=np.cross(np.array(up,float),z);x/=np.linalg.norm(x)+1e-9;y=np.cross(z,x);p.rot(0,0,roll);p.V=p.V@np.stack([x,y,z])+np.array(at);return p
def almond(w,h,slant=.25,n=7): return [(-w+2*w*i/n,h*math.sin(pi*i/n)**.8+slant*h*(2*i/n-1)) for i in range(n+1)]+[(w-2*w*i/n,-h*.72*math.sin(pi*i/n)**.8+slant*h*(1-2*i/n)) for i in range(1,n)]
def eye(f,clay,o,d,w,h,iris,joint='Head',roll=0,rim=INK,pupil='slit',slant=.35,glow=True,white=None,out=.02):
    """one eye on the right side and its mirror on the left; o,d: a ray that finds the skin"""
    p,n=hit(clay,o,d);P=[aim(slab(almond(w*1.28,h*1.36,slant),.10,rim,ridge=.05),p+n*out,n,roll)]
    if white: P.append(aim(slab(almond(w,h,slant),.08,white,ridge=.05),p+n*(out+.05),n,roll));P.append(aim(slab(ring(10)*[w*.55,h*.92],.08,iris,'glow' if glow else 'solid',ridge=.04),p+n*(out+.09),n,roll))
    else: P.append(aim(slab(almond(w,h,slant),.08,iris,'glow' if glow else 'solid',ridge=.06),p+n*(out+.06),n,roll))
    if pupil=='slit': P.append(aim(slab([(-w*.13,0),(0,-h*.72),(w*.13,0),(0,h*.8)],.08,INK),p+n*(out+.13),n,roll))
    elif pupil=='round': P.append(aim(slab(ring(8)*[w*.34,h*.6],.08,INK),p+n*(out+.14),n,roll))
    if pupil: P.append(aim(slab(ring(6)*[w*.13,h*.17],.05,WHITE),p+n*(out+.19)+np.array([w*.16,h*.3,0]),n,roll))
    x0=f.J[joint][0][0];f.add(joint,*[q for p in P for q in(p,p.copy().move(-x0).scale(-1,1,1).move(x0))],color=iris if glow else None)
def cone(base,tip,r,col,c2=None,bend=(0,0,0),sides=6,mat='solid',flat=1): b,t=np.array(base,float),np.array(tip,float);return loft([b,(b+t)/2+np.array(bend),t],[(r,r*flat),(r*.68,r*.68*flat),(.012,.012)],col,sides=sides,tip=c2,mat=mat,sharp=30)
def ear(base,h,w,col,inner,lean=12,back=10,turn=18,mat_in='solid',curl_=.18): # a pointed ear cupped to the front
    n=6;V=[];F=[]
    for i in range(n+1):
        t=i/n;k=w*(1-t**1.7)*(.82+.6*t*(1-t));z=curl_*h*t*t
        for x,d in((-k,0),(-k*.55,.16*w+.05),(0,.42*w*(1-t)+.05),(k*.55,.16*w+.05),(k,0),(0,.10*w)): V.append((x,t*h,z+d))
    F=[(i*6+j,i*6+(j+1)%6,(i+1)*6+(j+1)%6,(i+1)*6+j) for i in range(n) for j in range(6)]+[tuple(range(6))[::-1],tuple(n*6+j for j in range(6))]
    p=Piece(V,F,col,sharp=30).fix();q=slab([(-w*.6,h*.06),(w*.6,h*.06),(w*.42,h*.5),(0,h*.86),(-w*.42,h*.5)],.05,inner,mat_in).warp(lambda v:(v[0],v[1],v[2]+curl_*h*(v[1]/h)**2+.02))
    return [k.rot(back,-turn,-lean).move(*base) for k in(p,q)]
def tuft(pts,w,c,c2=None,flat=.5,**k): return loft(pts,[(w*q,w*q*flat) for q in(.6,1,.62,.01)],c,sides=6,e=1.5,per=3,tip=c2,sharp=30,**k)
ear=_tag(ear,'ear',lambda p,base,*a,**k:base);tuft=_tag(tuft,'tuft')
def paw(c,x,y,z,r,claw=None,toes=3,front=1): # toes in front of a foot
    o=[]
    for i in range(toes):
        a=(i-(toes-1)/2)*.62;c.limb((x+a*r*.55,y+r*.18,z-r*.2),(x+a*r*1.15,y+r*.02,z-r*1.15),r*.46,r*.42,r*.22)
        if claw: o.append(cone((x+a*r*1.2,y+r*.05,z-r*1.42),(x+a*r*1.35,y-r*.28,z-r*1.95),r*.17,claw,sides=5))
    return o
def legs(f,o,H,W,zf,zb,w,cols,claw=INK,hoof=None,tris=230):
    top,low,foot=cols
    for id,z,rear in(('LegFR',zf,0),('LegBR',zb,1)):
        x=f.J[id][0][0];c=Clay();g=.28*w*2
        if not rear: P=[(x-.1,H-.05,z+.1),(x+.06,H*.62,z+.34*w),(x+.02,H*.34,z-.02),(x,H*.13,z-.06)];R=[w*1.35,w*.92,w*.62,w*.62]
        else: P=[(x-.1,H-.05,z-.05),(x+.12,H*.64,z-.62*w),(x+.06,H*.36,z+.72*w),(x,H*.13,z+.12)];R=[w*1.62,w*1.02,w*.6,w*.6]
        for a,b,r0,r1 in zip(P,P[1:],R,R[1:]): c.limb(a,b,r0,r1,w*.5)
        fz=P[-1][2];claws=[]
        if hoof: c.limb((x,H*.13,fz),(x,w*.5,fz-.1),w*.6,w*.62,w*.3);claws=[lathe([(w*.62,w*.85),(w*.78,w*.4),(w*.98,-.02),(0,-.02)],hoof,8,sz=1.15).move(x,0,fz-.12).bevel(.04),slab([(-.04,0),(.04,0),(.02,w*.8)],.1,INK).move(x,0,fz-.12-w*1.08)]
        else: c.limb((x,H*.13,fz),(x,w*.42,fz-w*.35),w*.62,w*.6,w*.3);claws=paw(c,x,w*.42,fz-w*.35,w*.92,claw)
        hh=H*.5;p=c.mesh(tris,30,lambda v:foot if v[1]<H*.30 else (low if v[1]<H*.40 else top))
        f.pair(id,id[:-1]+'L',p,*claws)
        if o.get('sock'): f.pair(id,id[:-1]+'L',*[tuft([(x+math.sin(a)*w*.5,H*.42,P[2][2]-math.cos(a)*w*.5),(x+math.sin(a)*w*1.0,H*.36,P[2][2]-math.cos(a)*w*1.0+.1),(x+math.sin(a)*w*1.25,H*.46,P[2][2]-math.cos(a)*w*1.2+.35)],w*.42,o['sock'],mat=o.get('sockmat','glow'),up=(math.sin(a),0,-math.cos(a))) for a in(.9,2.2,3.4,4.7)],color=o['sock'])
def body(f,o,top,belly,neck=None,tris=1100,line=.12,patch=None):
    L,H,W=o['len'],o['high'],o['wide'];h=f.J['Head'][0];c=Clay()
    c.ball((0,H+.12*W,-L*.24),(W*.52,W*.60,L*.27)).ball((0,H-.02*W,L*.05),(W*.43,W*.46,L*.30),k=W*.3).ball((0,H+.06*W,L*.32),(W*.48,W*.52,L*.20),k=W*.3)
    nk=o.get('neckw',.36)*W;c.path([(0,H+.25*W,-L*.30),(0,(H+h[1])/2+.25,(-L*.36+h[2])/2-.12),(0,h[1]+.05,h[2]+.05)],[nk*1.45,nk*1.1,nk*.95],W*.25)
    if o.get('bulk'): c.ball((0,H+.5*W,-L*.2),(W*.42,W*.34,L*.2),k=W*.3)
    def col(v):
        if patch:
            q=patch(v)
            if q: return q
        b=H-W*line-(0 if v[2]>-L*.3 else (-(v[2]+L*.3))*1.55)
        front=v[2]<-L*.30 and v[1]<h[1]-.1 and v[2]<(-L*.40+(v[1]-H)*(h[2]+L*.40)/max(.5,h[1]-H))-.30*W*.5
        return belly if v[1]<H-W*line-.25*W*.5 or front else top
    p=c.mesh(tris,52,col);f.add('Body',p);return c
def canine(f,o,top,mask,sn=1.15,iris=None,mark=None,tris=760,jawc=None,slim=1.0,teeth=True):
    j=at(f,'Head');s=o['head']*.5;c=Clay();sl=slim
    c.ball(j(0,.2,-.45),(s*.86*sl,s*.78,s*.92)).ball(j(0,.42,-.45-s*.35),(s*.62*sl,s*.42,s*.55),k=s*.3) # skull, brow
    c.path([j(0,.1,-.5-s*.6),j(0,-.02,-.5-s*1.25*sn),j(0,-.12,-.5-s*1.95*sn)],[s*.52*sl,s*.34*sl,s*.22*sl],s*.4).ball(j(0,-.02,-.5-s*2.05*sn),(s*.2,s*.18,s*.18),k=s*.14)
    c.ball(j(s*.55*sl,-.12,-.45-s*.25),(s*.36,s*.42,s*.5),k=s*.35).ball(j(-s*.55*sl,-.12,-.45-s*.25),(s*.36,s*.42,s*.5),k=s*.35)
    y0=j()[1];z0=j()[2]
    def col(v):
        x,y,z=abs(v[0]),v[1]-y0,-(v[2]-z0+.45)/s # z grows to the nose
        if y<.06*s+.30*s*max(0,1-z)*(x/s) or (z>.9 and y<.05): return mask
        if mark and x<.13*s*(1.6-abs(z-.4)) and y>.3*s and z<1.1: return mark
        return top
    f.add('Head',c.mesh(tris,50,col),Clay().ball(j(0,.06,-.5-s*2.2*sn),(s*.17,s*.13,s*.13)).mesh(60,16,INK))
    eye(f,c,j(s*.62*sl,.30*s,-.45-s*3),(-.10,0,1),s*.24,s*.15,iris,roll=o.get('slant',14),pupil=o.get('pupil','slit'))
    jw=at(f,'Jaw');f.add('Jaw',Clay().path([jw(0,.02,.25),jw(0,-.08,-s*.55*sn),jw(0,-.10,-s*1.12*sn)],[s*.32,s*.22,s*.13],s*.2).mesh(130,26,jawc or mask))
    f.add('Jaw',slab([(-s*.14,0),(s*.14,0),(s*.08,s*.9*sn),(-s*.08,s*.9*sn)],.06,rgb(226,90,110)).rot(-86,0,0).move(*jw(0,s*.13,0)))
    if teeth:
        for k,zz in((1,1.72),(.7,1.38)): f.pair('Head','Head',cone(j(s*.17,-.14-s*.05,-.5-s*zz*sn),j(s*.18,-.14-s*.05-s*.34*k,-.5-s*(zz+.03)*sn),s*.075,BONE,sides=5))
        f.pair('Jaw','Jaw',cone(jw(s*.13,-.02,-s*1.0*sn),jw(s*.15,s*.26,-s*1.04*sn),s*.06,BONE,sides=5))
    return c,j,s
def cheeks(f,j,s,c1,c2,n=3,big=1): 
    for i in range(n): f.pair('Head','Head',tuft([j(s*.62,.10-i*s*.26,-.35),j(s*(1.05-.1*i),-.05-i*s*.36,.05*s),j(s*(1.35-.22*i)*big,-.05-i*s*.62,.45*s)],s*(.30-.03*i),c1,c2,up=(1,0,0)))
def mane(f,pts,n,w,L,c1,c2,mat='spirit',spread=.5,rows=(-1,0,1),joint='Body',lift=1.0,back=1.0,t=.1): # flames or fur standing along a line
    P=spline(pts,8);T=np.gradient(P,axis=0)
    for i in range(n):
        k=i/max(1,n-1)*(len(P)-1);a=int(k);p=P[a];q=T[a]/np.linalg.norm(T[a]);up=np.array([0,1,0.])-q*q[1]
        if np.linalg.norm(up)<.3: up=np.array([0,0,1.])
        up/=np.linalg.norm(up)
        for r in rows:
            s=np.array([1,0,0.])*r;l=L*(1-.32*i/n)*(1-.22*abs(r))*(1+.16*((i*7+r*3)%3-1));d=up*lift+s*spread;d/=np.linalg.norm(d);bk=q*back
            b=p+s*w*.75;pt=[b-d*.15,b+d*l*.42+bk*l*.22,b+d*l*.8+bk*l*.34,b+d*l*.92+bk*l*.95];c=c1 if (i+r)%2==0 else c2
            if mat=='solid': f.add(joint,tuft(pt,w,c,light(c,.25),up=q))
            else: f.add(joint,flame(pt,w,c,flat=.42,mat=mat,up=q,shape=(.6,1,.72,.42,.01),per=3),name='Spirit',t=t,color=c)
def fluffy(f,id,pts,w,c1,c2,tip='glow',rings=(.35,.9,1.15,1.2,.85,.02),lock_=4): # a full brush tail with a burning end
    P=spline(pts,6);n=len(P);cut=int(n*.62);p=loft(pts,[w*k for k in rings],c1,sides=9,per=6,e=2,tip=None,sharp=50)
    y=p.V;C=[]
    d=np.linalg.norm(p.V[:,None]-P[None],axis=2).argmin(1);p.C=np.array([c2 if k>cut else (mix(c1,c2,.5) if k==cut else c1) for k in d]);f.add(id,p)
    T=np.gradient(P,axis=0)
    for i in range(lock_*3):
        a=min(n-3,int(n*(.30+.55*i/(lock_*3))));q=T[a]/np.linalg.norm(T[a]);u=np.cross(q,[1,0,0.]);u/=np.linalg.norm(u);v=np.cross(q,u);g=i*2.4;d_=u*math.cos(g)+v*math.sin(g);r=w*np.interp(a/n,np.linspace(0,1,len(rings)),rings)
        f.add(id,tuft([P[a]+d_*r*.7,P[a]+d_*r*1.25+q*w*.7,P[a]+d_*r*1.3+q*w*1.7],w*.42,c2 if a>cut else c1,light(c2,.3) if a>cut else c2,up=d_))
    e=P[-1];q=T[-1]/np.linalg.norm(T[-1])
    for k in range(5): g=k/5*2*pi;s=np.array([math.cos(g),0,math.sin(g)]);f.add(id,flame([e-q*w*1.5+s*w*.5,e+s*w*.95+q*w*.2,e+s*w*.55+q*w*1.4,e+s*w*.9+q*w*(2.4+.5*(k%2))],w*.55,c2,mat='spirit',up=s,per=3),name='Spirit',t=.1,color=light(c2,.25) if k%2 else c2)
def tailpts(f,id,k=0,sc=1): p=at(f,id);return [p(0,0,-.3),p(k*.7*sc,.55*sc,1.3*sc),p(k*1.7*sc,2.0*sc,2.5*sc),p(k*2.3*sc,3.9*sc,2.6*sc),p(k*2.35*sc,5.3*sc,1.9*sc)]
def glyphs(f,c,pts,col,w=.16,joint='Body'): # glowing marks lying on the skin: each a list of rays (o,d)
    for rays in pts:
        P=[];N=[]
        for o,d in rays: p,n=hit(c,o,d);P.append(p+n*.03);N.append(n)
        f.pair(joint,joint,loft(P,[(w*.3,.05),(w,.07),(w*.8,.07),(.02,.03)],col,sides=4,mat='glow',per=3,up=N[0]),color=col)
def stripes(f,c,o,col,n=4,w=.17,a=.55,y0=.55,y1=-.18): L,H,W=o['len'],o['high'],o['wide'];glyphs(f,c,[[((6,H+W*(y0+(y1-y0)*t),-L*.18+i*L*.52/max(1,n-1)+.55*t*a+.25*math.sin(t*3)),(-1,0,0)) for t in(0,.35,.7,1)] for i in range(n)],col,w)

# --- four legs -------------------------------------------------------------------------------------------------------
def foxlike(f,o,top,belly,glow,glow2,leg,tails,mask,mark,iris):
    H,L,W=o['high'],o['len'],o['wide'];c=body(f,o,top,belly);legs(f,o,H,W,0,0,W*.17,(top,leg,leg))if 0 else legs(f,o,H,W,f.J['LegFR'][0][2],f.J['LegBR'][0][2],W*.17,(top,leg,leg))
    hc,j,s=canine(f,o,top,mask,1.12,iris,mark,slim=.92);cheeks(f,j,s,top,mask,3,1.15)
    f.pair('Head','Head',*ear(j(s*.55,s*.62,-.25),s*1.55,s*.44,top,glow,lean=16,back=4,mat_in='glow'),color=glow)
    f.pair('Head','Head',tuft([j(s*.45,s*.55,-.45),j(s*.5,s*1.0,-.75),j(s*.42,s*1.35,-.6)],s*.16,mask,WHITE))
    for i in range(5): a=(i-2)*.42;f.add('Body',tuft([(math.sin(a)*W*.3,H+W*.42,-L*.44),(math.sin(a)*W*.55,H+W*.05,-L*.60),(math.sin(a)*W*.50,H-W*.34,-L*.60+.1*abs(i-2))],W*.21,belly,WHITE,up=(math.sin(a),0,-1)))
    h=f.J['Head'][0];mane(f,[(0,h[1]+s*.8,h[2]+.1),(0,h[1]+.3,h[2]+1.0),(0,H+W*.55,-L*.2),(0,H+W*.42,L*.12)],5,.42,1.7,glow,glow2,spread=.55)
    for i,k in enumerate(tails): fluffy(f,'Tail'+('' if i==0 else str(i+1)),tailpts(f,'Tail',k,1.0 if abs(k)<1.5 else .94),o['tailW']*.5,top,glow)
    return hc,j,s,c
def fox():
    f=fig('Beasts','fox');o=dict(len=6.4,high=4.4,wide=2.6,head=2.7,tailW=1.6,sock=rgb(255,150,50));G=rgb(255,150,50);hc,j,s,c=foxlike(f,o,rgb(252,238,218),WHITE,G,rgb(255,214,120),rgb(120,50,40),(-1,0,1),WHITE,rgb(226,74,36),rgb(255,160,40))
    stripes(f,c,o,G,3,.15);f.pair('Head','Head',*[aim(slab(almond(s*.26,s*.05,.5),.05,rgb(226,74,36)),*hit(hc,j(s*.66,-.06*s-.13*s*i,-.45-s*3),(-.1,0,1)),0) for i in(0,1)]);return f
def matriarch():
    f=fig('Enemies','matriarch');o=dict(len=6.4,high=4.4,wide=2.7,head=2.8,tailW=1.45,sock=rgb(214,130,255));G=rgb(214,130,255);hc,j,s,c=foxlike(f,o,rgb(238,226,255),WHITE,G,rgb(150,230,255),rgb(104,62,156),(-1.6,-.8,0,.8,1.6),WHITE,rgb(180,40,110),rgb(255,90,170))
    stripes(f,c,o,G,4);f.add('Head',*[p.rot(-16,0,0).move(*j(0,s*.95,-.75)) for p in halo((0,0,0),.42,GOLD,rays=7,ray=.55,w=.12,mat='solid')],gem(j(0,s*.88,-.95),.24,rgb(150,230,255)),color=rgb(150,230,255))
    f.add('Body',*beads(12,W_(o)*.66,W_(o)*.62,(0,4.4+1.05,-6.4*.40),.30,[rgb(200,50,90),GOLD,rgb(250,240,250)],drop=.55));f.pair('Head','Head',loft([j(s*.9,s*.4,-.1),j(s*1.15,-s*.5,.05),j(s*1.05,-s*1.5,.1)],[(.1,.03),(.17,.03),(.13,.02)],rgb(200,50,90),sides=4));return f
def W_(o): return o['wide']
def wolf():
    f=fig('Beasts','wolf');T=rgb(74,90,140);B=rgb(206,220,246);G=rgb(170,216,255);o=dict(len=7.2,high=4.4,wide=3,head=2.9,slant=20,bulk=1);c=body(f,o,T,B);legs(f,o,4.4,3,f.J['LegFR'][0][2],f.J['LegBR'][0][2],.56,(T,T,B),claw=rgb(230,240,255))
    hc,j,s=canine(f,o,T,B,1.12,rgb(255,236,110),dark(T,.35),slim=1.0);cheeks(f,j,s,T,B,4,1.25);f.pair('Head','Head',*ear(j(s*.52,s*.62,-.2),s*1.05,s*.42,T,dark(T),lean=14,back=8))
    f.pair('Head','Head',tuft([j(s*.2,s*.52,-.45-s*.9),j(s*.62,s*.62,-.5-s*.6),j(s*1.0,s*.98,-.3)],s*.14,B))
    h=f.J['Head'][0];ln=[(0,h[1]+s*.7,h[2]),(0,h[1]+.5,h[2]+1.1),(0,4.4+2.0,-1.8),(0,4.4+1.45,.4),(0,4.4+1.3,2.4)]
    mane(f,ln,7,.62,1.9,T,dark(T,.3),mat='solid',spread=.8,back=1.3);mane(f,ln,5,.36,2.5,G,rgb(80,130,255),spread=.25,rows=(0,),back=.7)
    for i in range(7): a=(i-3)*.36;f.add('Body',tuft([(math.sin(a)*1.0,5.7,-3.1),(math.sin(a)*1.9,4.7,-4.1+.25*abs(i-3)),(math.sin(a)*1.7,3.3,-4.0+.3*abs(i-3))],.62,B if i%2 else light(T,.3),WHITE,up=(math.sin(a),0,-1)))
    fluffy(f,'Tail',[(x*.6,y*.9+.3,z*1.06) for x,y,z in tailpts(f,'Tail',.35)],.95,T,B);glyphs(f,c,[[((6,4.4+1.5-t*1.9+(.5 if k%2 else 0),-.9+i*1.35+(.35 if k%2 else -.25)),(-1,0,0)) for k,t in enumerate((0,.4,.6,1))] for i in range(3)],G,.17);return f
def bear():
    f=fig('Beasts','bear');T=rgb(222,238,250);B=WHITE;I=rgb(110,200,250);o=dict(len=7.4,high=4.8,wide=4.6,head=3.4,neckw=.32,bulk=1,sock=I,sockmat='solid');c=body(f,o,T,rgb(190,216,238),line=.2,tris=1200);legs(f,o,4.8,4.6,f.J['LegFR'][0][2],f.J['LegBR'][0][2],.92,(T,T,rgb(190,216,238)),claw=rgb(70,130,190))
    j=at(f,'Head');s=1.7;h=Clay().ball(j(0,.25,-.45),(s*.98,s*.86,s*.92)).ball(j(0,.55,-.95),(s*.7,s*.42,s*.55),k=s*.3).path([j(0,.05,-1.2),j(0,-.12,-2.0),j(0,-.2,-2.75)],[s*.56,s*.42,s*.33],s*.4).ball(j(s*.6,-.15,-.5),(s*.44,s*.5,s*.5),k=s*.3).ball(j(-s*.6,-.15,-.5),(s*.44,s*.5,s*.5),k=s*.3)
    f.add('Head',h.mesh(820,50,lambda v:B if v[2]<j()[2]-1.55 and v[1]<j()[1]+.35 else T),Clay().ball(j(0,.12,-3.18),(s*.24,s*.17,s*.16)).mesh(60,16,INK));eye(f,h,j(s*.52,.5,-5),(-.05,0,1),.3,.17,rgb(60,170,255),roll=16,pupil='round')
    f.pair('Head','Head',Clay().ball(j(1.2,1.35,-.1),(.52,.55,.3),(0,-20,-20)).cut(j(1.24,1.4,-.42),(.3,.34,.2),(0,-20,-20),.1).mesh(110,20,lambda v:T));jw=at(f,'Jaw');f.add('Jaw',Clay().path([jw(0,.05,.2),jw(0,-.05,-.8),jw(0,-.08,-1.45)],[.6,.48,.34],.3).mesh(130,24,B))
    f.pair('Head','Head',cone(j(.36,-.45,-2.7),j(.38,-1.05,-2.75),.13,BONE,sides=5),cone(j(.5,-.4,-2.1),j(.52,-.75,-2.1),.1,BONE,sides=5));f.pair('Jaw','Jaw',cone(jw(.28,.1,-1.4),jw(.32,.62,-1.45),.11,BONE,sides=5));cheeks(f,j,s,T,I,3,1.05)
    for i,(x,y,z,r,l,ax,az) in enumerate(((0,7.0,-1.6,.62,2.9,16,0),(1.0,6.8,-.9,.5,2.2,18,-24),(-1.0,6.8,-.7,.52,2.4,18,22),(.4,6.7,.4,.45,2.0,26,-10),(-.6,6.6,1.3,.4,1.7,34,14),(1.2,6.4,1.0,.36,1.5,30,-34),(0,6.4,2.2,.34,1.4,42,0),(-1.7,6.2,.1,.34,1.4,20,46))):
        q=lathe([(0,l),(r*.62,l*.72),(r,l*.18),(r*.8,-.5)],light(I,.35) if i%2 else I,5,sharp=8,a0=i).shade(1,.72,1.3);f.add('Body',q.rot(ax,0,az).move(x,y,z));
    f.add('Body',*[lathe([(0,1.5),(.17,1.0),(.24,.2),(.1,-.3)],rgb(190,240,255),4,mat='glow').rot(20+9*i,0,-30+20*i).move(-.55+.4*i,6.9-.15*i,-1.1+.9*i) for i in range(4)],color=rgb(190,240,255))
    for i in range(7): a=(i-3)*.38;f.add('Body',tuft([(math.sin(a)*1.5,6.0,-3.0),(math.sin(a)*2.4,4.9,-4.1+.3*abs(i-3)),(math.sin(a)*2.1,3.4,-4.1+.3*abs(i-3))],.75,B if i%2 else T,I,up=(math.sin(a),0,-1)))
    p=at(f,'Tail');f.add('Tail',Clay().ball(p(0,.1,.35),(.6,.6,.7)).mesh(90,18,T),*[tuft([p(math.sin(k)*.3,.1+math.cos(k)*.3,.6),p(math.sin(k)*.55,.2+math.cos(k)*.5,1.2),p(math.sin(k)*.4,.5+math.cos(k)*.4,1.8)],.3,T,I) for k in(0,2.1,4.2)]);return f
def turtle(f,o,top,belly,shell,plate,glow,spikes,moss=None,claw=BONE,iris=None):
    H,L,W=o['high'],o['len'],o['wide'];o={**o,'neckw':.26};c=body(f,o,top,belly,tris=800,line=.05);legs(f,o,H,W,f.J['LegFR'][0][2],f.J['LegBR'][0][2],W*.23,(top,top,dark(top,.2)),claw=claw)
    sx,sz=W*.86,L*.54;y0=H+W*.02;hh=W*.80
    def dom(a,t): r=math.cos(t*pi/2);return np.array([math.sin(a)*sx*r,y0+hh*math.sin(t*pi/2)**.9,-math.cos(a)*sz*r+.35])
    f.add('Body',tube(lambda a,t:tuple(dom(a,t*.97)),20,6,shell),tube(lambda a,t:(math.sin(a)*sx*lerpk([(0,.9),(.3,1.12),(.6,1.14),(1,.97)],t)*(1+.05*math.cos(a*9)),y0-.35+.62*t,-math.cos(a)*sz*lerpk([(0,.9),(.3,1.12),(.6,1.14),(1,.97)],t)*(1+.05*math.cos(a*9))+.35),36,4,plate,sharp=24))
    # horny plates, each a raised hexagon with a glowing seam underneath
    cells=[(0,.98,.0)]+[(k*pi/3+pi/6,.60,0) for k in range(6)]+[(k*2*pi/11,.24,1) for k in range(11)]
    for k,(a,t,row) in enumerate(cells):
        p=dom(a,t);e=.02;n=np.cross(dom(a+e,t)-dom(a-e,t),dom(a,min(1,t+e))-dom(a,t-e)) if t<.95 else np.array([0,1,0.]);n/=np.linalg.norm(n);n=n if n.dot(p-np.array([0,y0,.35]))>0 else -n
        r=W*(.31 if row==0 else .22);hx=[(math.cos(i/6*2*pi)*r,math.sin(i/6*2*pi)*r*(1 if row==0 else 1.12)) for i in range(6)];q=slab(hx,.34,mix(shell,plate,.35+.25*(k%3)),ridge=.16 if spikes<2 else .1).bevel(.09,hi=1.45);f.add('Body',aim(q,p+n*.05,n,30))
        if spikes and (row==0 or k%2): 
            l=(1.5 if k==0 else 1.15 if row==0 else .7)*spikes;f.add('Body',cone(p+n*.1,p+n*l+np.array([0,.15,.35])*l,r*.52,plate,glow,sides=5,bend=n*.05))
    f.add('Body',*[loft([dom(a,t)*[1.015,1.0,1.015] for t in(.02,.25,.45,.8)],[(.12,.07)]*3,glow,sides=4,mat='glow',per=2) for a in np.arange(6)*pi/3],color=glow)
    j=at(f,'Head');s=o['head']*.5;h=Clay().ball(j(0,.15,-.4),(s*.78,s*.66,s*.92)).path([j(0,.12,-.6),j(0,-.02,-.6-s*.8),j(0,-.18,-.6-s*1.45)],[s*.56,s*.42,s*.2],s*.4).ball(j(s*.42,s*.42,-.75),(s*.24,s*.2,s*.42),(0,-14,0),k=s*.2).ball(j(-s*.42,s*.42,-.75),(s*.24,s*.2,s*.42),(0,14,0),k=s*.2)
    f.add('Head',h.mesh(620,44,lambda v:belly if v[1]<j()[1]-.05*s and v[2]<j()[2]-.2 else top),cone(j(0,.05,-.55-s*1.25),j(0,-s*.5,-.6-s*1.72),s*.2,plate,sides=6,bend=(0,.14*s,-.12*s)));eye(f,h,j(s*2.4,s*.28,-.62-s*.95),(-1,-.08,.42),s*.22,s*.15,iris or glow,roll=8)
    for i in range(4): f.pair('Head','Head',cone(j(s*(.25+.22*i),s*(.55-.16*i),-.05),j(s*(.38+.42*i),s*(1.15-.36*i),.95*s),s*.18,plate,glow,sides=5))
    jw=at(f,'Jaw');f.add('Jaw',Clay().path([jw(0,0,.25),jw(0,-.06,-s*.6),jw(0,-.05,-s*1.05)],[s*.36,s*.28,s*.14],s*.2).mesh(110,22,belly))
    p=at(f,'Tail');f.add('Tail',loft([p(0,0,-.3),p(0,-.1,1.1),p(0,.3,2.3),p(0,1.1,3.0)],[W*.17,W*.12,W*.07,.02],top,tip=plate),*[cone(p(0,.12-.04*i+.12*i*i*.5,.4+.62*i),p(0,.75-.05*i+.12*i*i*.5,.85+.62*i),.2,plate,glow,sides=5) for i in range(4)]);return c,dom
def tortoise():
    f=fig('Beasts','tortoise');G=rgb(130,240,214);c,dom=turtle(f,dict(len=7.6,high=3.4,wide=4,head=2.8),rgb(40,116,126),rgb(150,220,200),rgb(22,58,88),rgb(52,132,150),G,1.25)
    for k,(a,t,l) in enumerate(((.5,.42,2.0),(2.4,.5,2.3),(3.6,.38,1.7),(5.5,.46,2.1))): # coral
        p=dom(a,t);C_=rgb(255,130,130) if k%2 else rgb(255,190,120)
        for b in range(4): g=b*1.6+k;f.add('Body',loft([p,p+[.2*math.cos(g),l*.5,.2*math.sin(g)],p+[.7*math.cos(g),l*(.8+.1*b),.7*math.sin(g)]],[.2,.15,.09],C_,sides=5,per=2,tip=light(C_)))
    return f
def moss():
    f=fig('Summons','moss');G=rgb(190,240,120);c,dom=turtle(f,dict(len=5.4,high=2.4,wide=3,head=2.4),rgb(110,160,86),rgb(230,226,170),rgb(96,84,66),rgb(134,120,92),G,0)
    M=[rgb(90,150,60),rgb(120,180,76),rgb(70,124,52)]
    for k in range(9): a=k*2.4;t=.35+.6*(k/9);p=dom(a,t);f.add('Body',rock(.55+.12*(k%3),M[k%3],k,sq=(1.2,.5,1.2),jag=.2).move(*p))
    p=dom(0,1);f.add('Body',loft([p,p+[.15,.9,.05],p+[-.1,1.7,.2]],[.26,.2,.14],WOOD,sides=6),*[rock(.85-.14*k,M[(k+1)%3],20+k,sq=(1.25,.75,1.25),jag=.22).move(*(p+[(-.6,.55,.0,-.1)[k],(1.8,1.9,2.35,1.6)[k],(.1,.3,.1,-.6)[k]])) for k in range(4)])
    for k in range(4): a=1+k*1.55;p=dom(a,.3);f.add('Body',loft([p,p+[0,.42,0]],[.09,.07],rgb(250,240,220),sides=5,per=1),lathe([(0,.3),(.2,.22),(.32,0),(.1,-.02)],rgb(232,80,70),8).move(*(p+[0,.42,0])))
    return f
def hornedhead(f,o,top,belly,glow,horn,iris,antler,trisk=800,scale_=1,whisk=True): # a dragon-horse
    j=at(f,'Head');s=o['head']*.5;h=Clay().ball(j(0,.2,-.4),(s*.74,s*.74,s*.9)).path([j(0,.18,-.6),j(0,.0,-.55-s*1.0),j(0,-.12,-.55-s*1.7)],[s*.55,s*.38,s*.34],s*.4).ball(j(s*.2,.06,-.6-s*1.85),(s*.19,s*.17,s*.24),k=s*.14).ball(j(-s*.2,.06,-.6-s*1.85),(s*.19,s*.17,s*.24),k=s*.14).ball(j(s*.42,s*.48,-.55-s*.25),(s*.24,s*.17,s*.44),(0,-16,12),k=s*.16).ball(j(-s*.42,s*.48,-.55-s*.25),(s*.24,s*.17,s*.44),(0,16,-12),k=s*.16).ball(j(s*.5,-s*.12,-.4),(s*.3,s*.42,s*.46),k=s*.3).ball(j(-s*.5,-s*.12,-.4),(s*.3,s*.42,s*.46),k=s*.3)
    y0,z0=j()[1],j()[2];f.add('Head',h.mesh(trisk,50,lambda v:belly if v[1]<y0-.02 and v[2]<z0-.45 else top),*[Clay().ball(j(q*s*.2,.08,-.6-s*2.05),(s*.08,s*.06,s*.07)).mesh(30,10,INK) for q in(-1,1)])
    eye(f,h,j(s*2.2,s*.24,-.65-s*.95),(-1,-.05,.62),s*.24,s*.15,iris,roll=12);jw=at(f,'Jaw');f.add('Jaw',Clay().path([jw(0,.02,.2),jw(0,-.08,-s*.7),jw(0,-.08,-s*1.25)],[s*.34,s*.28,s*.2],s*.2).mesh(130,24,belly))
    f.pair('Head','Head',cone(j(s*.24,-.2,-.6-s*1.75),j(s*.26,-.2-s*.4,-.62-s*1.78),s*.08,BONE,sides=5),cone(j(s*.3,-.18,-.6-s*1.3),j(s*.32,-.18-s*.26,-.6-s*1.3),s*.06,BONE,sides=5));f.pair('Jaw','Jaw',cone(jw(s*.18,.05,-s*1.2),jw(s*.2,s*.3,-s*1.24),s*.06,BONE,sides=5),tuft([jw(0,-.2,-s*.8),jw(.1,-.7*s,-s*.7),jw(.16,-1.3*s,-s*.35)],s*.2,glow))
    f.pair('Head','Head',*ear(j(s*.68,s*.42,-.15),s*.8,s*.26,top,belly,lean=58,back=14))
    for a in antler: f.pair('Head','Head',loft([j(*(np.array(q)*s)) for q in a[0]],[(r*s) for r in a[1]],horn,sides=6,tip=glow,e=1.7))
    if whisk: f.pair('Head','Head',loft([j(s*.36,.0,-.6-s*1.7),j(s*1.0,.25*s,-.7-s*2.0),j(s*1.5,-.2*s,-.4-s*1.6),j(s*2.1,.15*s,-.2-s*1.0)],[.09*s,.07*s,.05*s,.01],glow,sides=4,mat='glow'),color=glow)
    return h,j,s
def scaleflank(f,c,o,col,rows=4,cols=8,w=.3): # raised scales along the sides
    L,H,W=o['len'],o['high'],o['wide']
    for r in range(rows):
        for k in range(cols):
            z=-L*.34+(k+.5*(r%2))*L*.66/cols;p,n=hit(c,(6,H+W*(.42-.24*r),z),(-1,0,0));f.pair('Body','Body',aim(slab([(-w,.1),(0,w*.55),(w,.1),(w*.7,-w*.75),(0,-w*1.15),(-w*.7,-w*.75)],.08,mix(col,WHITE,.16*((r+k)%3)),ridge=.06),p+n*.02,n,0))
def qilin():
    f=fig('Beasts','qilin');T=rgb(104,82,206);B=rgb(255,236,164);G=rgb(255,240,130);P=rgb(140,116,255);o=dict(len=6.6,high=5.2,wide=2.6,head=2.6,neckw=.34,sock=G);c=body(f,o,T,B,line=.18);legs(f,o,5.2,2.6,f.J['LegFR'][0][2],f.J['LegBR'][0][2],.42,(T,T,dark(T,.35)),hoof=GOLD);scaleflank(f,c,o,light(T,.12),4,8,.34)
    hh,j,s=hornedhead(f,o,T,B,G,GOLD,rgb(255,250,160),[([(.36,.68,.0),(.72,1.5,.55),(.66,2.4,1.0),(1.0,3.1,1.3)],[.2,.17,.12,.02]),([(.68,1.45,.5),(1.25,1.95,.3),(1.45,2.6,.4)],[.13,.09,.02]),([(.68,2.2,.9),(.3,2.8,1.3),(.35,3.3,1.7)],[.1,.07,.02])])
    h=f.J['Head'][0];mane(f,[(0,h[1]+s*.85,h[2]+.1),(0,h[1]+.2,h[2]+1.2),(0,5.2+1.6,-1.6),(0,5.2+1.2,.8),(0,5.2+1.2,2.6)],9,.42,2.1,G,P,spread=.5,back=1.1)
    fluffy(f,'Tail',tailpts(f,'Tail',.3,1.05),.62,T,G);glyphs(f,c,[[((6,5.2+.3+q*.4,-1.9+.9*k+q*.3),(-1,0,0)) for k in range(4)] for q in(0,)],G,.12);return f
def cub():
    f=fig('Summons','cub');T=rgb(64,180,136);B=rgb(240,255,226);G=rgb(255,226,120);o=dict(len=4.4,high=2.7,wide=2.4,head=2.8,neckw=.36,sock=G);c=body(f,o,T,B,line=.16,tris=800);legs(f,o,2.7,2.4,f.J['LegFR'][0][2],f.J['LegBR'][0][2],.42,(T,T,B),hoof=GOLD,tris=180);scaleflank(f,c,o,light(T,.15),3,6,.3)
    hh,j,s=hornedhead(f,o,T,B,G,GOLD,rgb(255,214,80),[([(.0,.72,-.35),(.0,1.3,-.55),(.0,2.0,-.45)],[.18,.12,.01])],650,whisk=False);h=f.J['Head'][0];mane(f,[(0,h[1]+s*.85,h[2]+.2),(0,h[1]+.2,h[2]+1.1),(0,4.1,-.6),(0,3.8,1.2)],6,.4,1.5,G,rgb(255,246,190),spread=.6);fluffy(f,'Tail',[(x,y*.8+.6,z*.85) for x,y,z in tailpts(f,'Tail',.2,.8)],.5,T,G);return f
def baku():
    f=fig('Beasts','baku');T=rgb(142,84,196);B=rgb(255,206,232);G=rgb(255,190,226);D=rgb(84,44,136);o=dict(len=6.8,high=4.4,wide=3.8,head=3,neckw=.30);c=body(f,o,T,B,line=.12,patch=lambda v:D if .2<(v[2]+20)%1.7<.62 and v[1]>4.4+.2 and v[2]>-1.6 else None);legs(f,o,4.4,3.8,f.J['LegFR'][0][2],f.J['LegBR'][0][2],.72,(T,D,D),claw=GOLD)
    j=at(f,'Head');s=1.5;h=Clay().ball(j(0,.3,-.45),(s*.86,s*.86,s*.92)).ball(j(0,.78,-.85),(s*.55,s*.4,s*.5),k=.4).path([j(0,.0,-1.3),j(0,-.35,-2.3),j(0,-1.5,-3.0),j(0,-2.5,-2.9),j(0,-2.95,-3.5),j(0,-2.6,-4.0)],[.78,.56,.44,.36,.31,.27],.5).ball(j(s*.55,-.2,-.6),(.62,.66,.7),k=.4).ball(j(-s*.55,-.2,-.6),(.62,.66,.7),k=.4)
    f.add('Head',h.mesh(1000,56,lambda v:B if v[1]<j()[1]-.15 and v[2]>j()[2]-1.9 else (D if v[2]<j()[2]-1.7 and int((v[1]+20)*2.6)%2==0 else T)));eye(f,h,j(s*.55,.45,-5),(-.02,0,1),.3,.19,rgb(255,210,90),roll=12);jw=at(f,'Jaw');f.add('Jaw',Clay().path([jw(0,0,.2),jw(0,-.12,-.6),jw(0,-.1,-1.0)],[.5,.42,.28],.3).mesh(120,22,B))
    f.pair('Head','Head',loft([j(.55,-.35,-1.6),j(.85,-.75,-2.5),j(1.0,-.35,-3.3),j(.95,.4,-3.7)],[.22,.2,.14,.02],BONE,sides=7,tip=WHITE),sheet(lambda u,v:tuple(np.array(j(1.1,.9,.0))+np.array([v*(1.5-.5*abs(u-.4)),.35*v-1.9*u*v+.4*(1-u)*v,.35*v+.5*v*v])),5,4,.12,T),loft([j(.5,1.3,-.5),j(.9,2.1,-.3),j(.85,2.9,.1)],[.24,.17,.02],GOLD,sides=6))
    f.pair('Head','Head',*[curl(j(.62+.2*k,1.3-.3*k,.1+.3*k),.42,.2,G,1.3,-1.4) for k in range(3)])
    h_=f.J['Head'][0];
    for i in range(6): # rolling dream clouds for a mane
        t=i/5;y=h_[1]+1.0-t*(h_[1]-4.4-1.9);z=h_[2]+.5+t*5.2
        for q in(-1,1): f.add('Body',curl((q*.55,y+.45,z),.62-.05*i,.27,G if (i+q)%2 else rgb(255,232,246),1.35,1.6 if q>0 else 1.5,s=q,mat='spirit').rot(0,q*28,0,at=(0,y,z)),name='Spirit',t=.1,color=G if (i+q)%2 else rgb(255,232,246))
    f.add('Body',*[slab([(math.sin(k/10*2*pi)*(.34 if k%2 else .14),math.cos(k/10*2*pi)*(.34 if k%2 else .14)) for k in range(10)],.1,rgb(255,240,170),'glow',ridge=.05).move(0,0,0) for _ in range(0)])
    for q,(y,z) in enumerate(((5.0,.4),(4.7,1.9),(5.4,2.6),(4.9,-1.2))): p,n=hit(c,(6,y,z),(-1,0,0));f.pair('Body','Body',aim(slab([(math.sin(k/10*2*pi)*(.4 if k%2==0 else .17),math.cos(k/10*2*pi)*(.4 if k%2==0 else .17)) for k in range(10)],.08,rgb(255,236,150),'glow',ridge=.06),p+n*.04,n,q*20),color=rgb(255,236,150))
    fluffy(f,'Tail',tailpts(f,'Tail',.2,.9),.55,T,G);return f
def salamander():
    f=fig('Summons','salamander');T=rgb(240,96,44);B=rgb(255,226,150);G=rgb(255,220,90);D=rgb(150,40,40);o=dict(len=5.6,high=1.9,wide=2.3,head=2.8,neckw=.42);c=body(f,o,T,B,line=.08,tris=800,patch=lambda v:D if v[1]>1.9+.45 and (v[2]*1.4+math.sin(v[0]*3)*.4)%1.5<.55 else None);legs(f,o,1.9,2.3,f.J['LegFR'][0][2],f.J['LegBR'][0][2],.40,(T,T,D),claw=None,tris=170)
    j=at(f,'Head');s=1.4;h=Clay().ball(j(0,.1,-.5),(s*.95,s*.56,s*.9)).ball(j(0,-.05,-1.5),(s*.78,s*.36,s*.72),k=.5).ball(j(.85,.5,-.75),(.42,.42,.46),k=.22).ball(j(-.85,.5,-.75),(.42,.42,.46),k=.22)
    f.add('Head',h.mesh(620,46,lambda v:B if v[1]<j()[1]-.12 else (D if v[1]>j()[1]+.35 and abs(v[0])<.35 else T)));eye(f,h,j(3,.6,-1.6),(-1,-.05,.45),.30,.26,G,pupil='slit',slant=.1);jw=at(f,'Jaw');f.add('Jaw',Clay().ball(jw(0,.08,-.5),(1.05,.2,.95)).mesh(120,24,B))
    f.pair('Head','Head',*[flame([j(1.0,.05-.2*i,-.0),j(1.7+.1*i,.45-.35*i,.35),j(2.3,.3-.5*i,.9),j(2.9-.2*i,.8-.75*i,1.3)],.3,G,rgb(255,120,40),mat='spirit',up=(0,1,0),per=3) for i in range(3)],name='Spirit',t=.05,color=G)
    mane(f,[(0,3.0,-2.4),(0,2.95,-1.0),(0,2.9,.6),(0,2.7,2.2)],7,.38,1.5,G,rgb(255,150,50),spread=.45,rows=(-.6,.6),back=1.0)
    p=at(f,'Tail');pt=[p(0,0,-.4),p(.3,-.1,1.4),p(-.3,.7,2.7),p(.1,2.4,3.3),p(0,3.9,2.7)];f.add('Tail',loft(pt,[.72,.58,.42,.3,.16],T,sides=8,tip=D,per=5))
    e=np.array(pt[-1]);f.add('Tail',lathe([(.0,.75),(.5,.68),(.62,.45),(.78,.1),(.78,-.45),(.6,-.8),(.0,-.88)],rgb(255,206,90),8,mat='glow').move(*(e+[0,.75,-.1])),color=rgb(255,206,90));f.add('Tail',*[lathe([(.68,.1),(.84,.02),(.84,-.1),(.68,-.16)],D,8).move(*(e+[0,.75+dy,-.1])) for dy in(-.65,-.05,.5)],lathe([(0,.5),(.5,.2),(.9,-.05),(.86,-.18)],D,8).move(*(e+[0,1.35,-.1])));return f
def lion(folder,name,o,stone,lightc,glow,base=None):
    f=fig(folder,name);H,L,W=o['high'],o['len'],o['wide'];c=body(f,o,stone,lightc,tris=820);legs(f,o,H,W,f.J['LegFR'][0][2],f.J['LegBR'][0][2],W*.215,(stone,stone,lightc),claw=dark(stone,.4),tris=200)
    j=at(f,'Head');s=o['head']*.5;h=Clay().ball(j(0,.2,-.4),(s*.86,s*.8,s*.84)).ball(j(0,-.02*s,-.4-s*.85),(s*.60,s*.38,s*.46),k=s*.3).ball(j(s*.4,s*.44,-.4-s*.62),(s*.34,s*.17,s*.26),(0,-10,18),k=s*.14).ball(j(-s*.4,s*.44,-.4-s*.62),(s*.34,s*.17,s*.26),(0,10,-18),k=s*.14).ball(j(s*.27,.1*s,-.4-s*1.18),(s*.26,s*.19,s*.2),k=s*.12).ball(j(-s*.27,.1*s,-.4-s*1.18),(s*.26,s*.19,s*.2),k=s*.12).ball(j(0,.24*s,-.4-s*1.24),(s*.18,s*.15,s*.16),k=s*.1)
    f.add('Head',h.mesh(760,48,lambda v:lightc if v[1]<j()[1]-.02*s and v[2]<j()[2]-.6 else stone));eye(f,h,j(s*.42,s*.24,-.4-s*4),(-.04,0,1),s*.22,s*.15,glow,roll=14,pupil='round')
    jw=at(f,'Jaw');f.add('Jaw',Clay().path([jw(0,.05,.25),jw(0,-.1,-s*.45),jw(0,-.06,-s*.8)],[s*.46,s*.4,s*.28],s*.2).mesh(130,24,lightc));f.pair('Head','Head',cone(j(s*.36,-.16*s,-.4-s*1.12),j(s*.38,-.62*s,-.42-s*1.14),s*.09,BONE,sides=5));f.pair('Jaw','Jaw',cone(jw(s*.27,.12*s,-s*.8),jw(s*.29,.52*s,-s*.82),s*.08,BONE,sides=5));f.add('Head',*[block(s*.14,s*.14,s*.08,BONE,bev=0).move(*j(x*s,-.27*s,-.4-s*1.2)) for x in(-.18,0,.18)])
    # a mane of carved curls
    for r,(R,n,z) in enumerate(((.98,9,-.35),(1.22,10,.15),(1.18,8,.75))):
        for i in range(n):
            a=(i+.5*(r%2))/n*2*pi
            if math.cos(a)<-.82: continue
            q=(math.sin(a)*s*R,math.cos(a)*s*R*.95+.1);f.add('Head' if r<2 else 'Body',curl((0,0,0),s*.33,s*.135,lightc if (i+r)%2 else mix(stone,lightc,.35),1.25,a+1.2,s=1 if q[0]>0 else -1,flat=.85).rot(0,-math.degrees(math.atan2(q[0],2.2*s))*.8,0).move(*j(q[0],q[1],z*s)))
    f.pair('Head','Head',*ear(j(s*.72,s*.62,-.3),s*.55,s*.28,stone,lightc,lean=60,back=0))
    f.add('Body',rope((0,H+W*.38,-L*.36),W*.52,W*.40,.16,rgb(196,50,50)),lathe([(0,.36),(.28,.24),(.36,0),(.3,-.24),(0,-.3)],GOLD,10).move(0,H+W*.05,-L*.36-W*.52),gem((0,H+W*.05,-L*.36-W*.52-.32),.13,glow),color=glow)
    p=at(f,'Tail')
    for i in range(5): a=(i-2)*.5;f.add('Tail',curl((0,0,0),.55*s,.2*s,lightc if i%2 else stone,1.2,2.2,s=1 if i%2 else -1,flat=.8).move(0,.9*s,0).rot(0,0,-math.degrees(a)).move(*p(0,.2*s,.25)),flame([p(math.sin(a)*.4,.6*s,.3),p(math.sin(a)*1.0*s,1.5*s,.55),p(math.sin(a)*1.25*s,2.4*s,.5),p(math.sin(a)*1.0*s,3.3*s-.3*abs(i-2),.8)],.32*s,glow,mat='spirit',per=3),name='Spirit' if 0 else None,color=glow)
    stripes(f,c,o,glow,2,.12);return f
def komainu(): return lion('Summons','komainu',dict(len=5,high=3.2,wide=3,head=3.2,neckw=.4),rgb(134,144,154),rgb(206,214,216),rgb(120,230,200))
def statue(): return lion('Enemies','statue',dict(len=4.6,high=2.9,wide=2.9,head=3,neckw=.4),rgb(190,176,150),rgb(236,228,208),rgb(255,206,100))
def stag():
    f=fig('Summons','stag');T=rgb(226,150,150);B=WHITE;G=rgb(255,130,180);o=dict(len=5,high=4.2,wide=2.2,head=2.1,neckw=.33);c=body(f,o,T,B,line=.12,tris=820);legs(f,o,4.2,2.2,f.J['LegFR'][0][2],f.J['LegBR'][0][2],.30,(T,B,rgb(130,70,90)),hoof=rgb(90,46,70),tris=180)
    j=at(f,'Head');s=1.05;h=Clay().ball(j(0,.15,-.35),(s*.62,s*.62,s*.82)).path([j(0,.1,-.5),j(0,-.05,-1.4),j(0,-.12,-2.0)],[s*.5,s*.32,s*.24],s*.4);f.add('Head',h.mesh(460,42,lambda v:B if v[1]<j()[1]-.08 else T),Clay().ball(j(0,.0,-2.24),(.17,.13,.12)).mesh(40,12,INK));eye(f,h,j(3,.32,-1.3),(-1,-.02,.5),.24,.2,rgb(150,40,90),pupil='round',glow=False,slant=.15)
    jw=at(f,'Jaw');f.add('Jaw',Clay().path([jw(0,.02,.2),jw(0,-.03,-.8)],[.26,.15],.2).mesh(70,16,B));f.pair('Head','Head',*ear(j(.5,.5,-.1),1.0,.3,T,rgb(255,214,224),lean=62,back=10))
    A=[[(.3,.6,.0),(.8,1.5,.5),(1.5,2.6,.35),(1.4,4.0,-.1),(1.7,4.9,-.3)],[(.85,1.6,.5),(1.1,2.2,-.2),(1.0,2.9,-.7)],[(1.4,2.5,.35),(2.2,3.1,.4),(2.6,4.0,.3)],[(1.45,3.4,.1),(.8,4.0,.2),(.7,4.8,.1)]]
    f.pair('Head','Head',*[loft([j(*q) for q in a],[.17,.14,.1,.03] if i==0 else [.11,.08,.03],rgb(150,96,86),sides=6) for i,a in enumerate(A)])
    P=[rgb(255,166,200),rgb(255,206,224),rgb(255,130,180)]
    for k,(x,y,z,r) in enumerate(((1.7,4.9,-.3,.8),(1.0,2.95,-.7,.6),(2.6,4.05,.3,.7),(.7,4.85,.1,.62),(1.5,3.0,.3,.55),(1.42,4.1,-.1,.6))): # blossoms on every tip
        f.pair('Head','Head',*[leaf(r*.72,r*.36,P[(k+q)%3],bend=.45,ridge=.05).rot(38,0,0).rot(0,0,q*72).rot(0,-20+30*(k%3-1),0).move(*j(x,y,z)) for q in range(5)],*[leaf(r*.6,r*.34,P[(k+1+q)%3],bend=.45,ridge=.05).rot(38,0,0).rot(0,0,q*72+30).rot(0,160,0).move(*j(x,y,z+.05)) for q in range(4)])
    for i in range(6): a=(i-2.5)*.36;f.add('Body',tuft([(math.sin(a)*.6,5.4,-2.3),(math.sin(a)*1.1,4.6,-3.0),(math.sin(a)*.95,3.5,-2.95)],.36,B,rgb(255,214,226),up=(math.sin(a),0,-1)))
    p=at(f,'Tail');f.add('Tail',*[tuft([p(q*.15,0,-.1),p(q*.35,.5,.5),p(q*.3,1.2,.7)],.3,B if q==0 else T,P[0]) for q in(-1,0,1)]);f.pair('Body','Body',*[aim(slab(ring(7)*[.14,.18],.05,WHITE),*hit(c,(5,4.4+.35*(k%3)+.2,-.6+.42*k),(-1,0,0))) for k in range(7)]);return f

# --- long bodies -------------------------------------------------------------------------------------------------------
def snake(f,pts,rad,top,belly,sides=10,per=7,ch=.12,flat=.94,joint='Body'):
    c=spline(pts,per);n=len(c)-1;r=along(rad,n)[:,0];T=np.gradient(c,axis=0);T/=np.linalg.norm(T,axis=1)[:,None];V=[];C=[];F=[];K=[];B=[]
    for i in range(n+1):
        g=np.array([0,-1,0.])*(1-abs(T[i][1])**3)+np.array([0,0,-1.])*abs(T[i][1])**1.5;b=g-T[i]*g.dot(T[i]);b/=np.linalg.norm(b);B.append(b);s=np.cross(b,T[i])
        for j in range(sides): a=j/sides*2*pi;k=1 if math.cos(a)>.75 else 1.0;V.append(c[i]+(b*math.cos(a)*flat+s*math.sin(a))*r[i]);C.append(belly if math.cos(a)>.55 else top)
    for i in range(n):
        for j in range(sides): a,b_=i*sides+j,i*sides+(j+1)%sides;F.append((a,b_,b_+sides,a+sides));K.append((1-ch if i%2 else 1+ch*.6) if math.cos((j+.5)/sides*2*pi)>.5 else (1+ch if (i+j)%2 else 1-ch))
    F+=[tuple(range(sides-1,-1,-1)),tuple(n*sides+j for j in range(sides))];K+=[1,1]
    p=Piece(V,F,sharp=60);p.C=np.array(C);p.K=np.array(K);f.add(joint,p);f.__dict__.setdefault('spines',[]).append(dict(joint=joint,c=c,r=r,T=T,sides=sides,piece=p));return c,T,np.array(B),r
def fins(f,c,T,B,r,i0,i1,step,L,w,col,mat='spirit',joint='Body',lean=.8,cols=None,t=.05):
    for q,i in enumerate(range(i0,i1,step)):
        d=-B[i];l=L*(.6+.4*math.sin(pi*(i-i0)/max(1,i1-i0)))*(1+.18*(q%2));b=c[i]+d*r[i]*.75;k=(cols or [col])[q%len(cols or [col])];pt=[b,b+d*l*.5-T[i]*l*.2*lean,b+d*l*.85-T[i]*l*.6*lean,b+d*l*.95-T[i]*l*1.1*lean]
        if mat=='solid': f.add(joint,tuft(pt,w,k,light(k),up=np.cross(T[i],d)))
        else: f.add(joint,flame(pt,w,k,flat=.4,mat=mat,up=np.cross(T[i],d),per=3,shape=(.7,1,.7,.4,.01)),name='Spirit' if mat=='spirit' else None,t=t if mat=='spirit' else 0,color=k)
def dragonhead(f,s,top,belly,glow,horn,iris,tris=900,jn='Head',jaw='Jaw',manes=8,whisk=True,horns=True):
    j=at(f,jn);x0=j()[0];both=lambda n,*ps,**k:f.add(n,*[q for p in ps for q in(p,p.copy().move(-x0).scale(-1,1,1).move(x0))],**k)
    h=Clay().ball(j(0,.12*s,-.1*s),(s*.72,s*.6,s*.8)).path([j(0,.1*s,-.5*s),j(0,.02*s,-1.4*s),j(0,.02*s,-2.2*s)],[s*.52,s*.40,s*.34],s*.35).ball(j(s*.24,.24*s,-2.25*s),(s*.22,s*.19,s*.28),k=s*.12).ball(j(-s*.24,.24*s,-2.25*s),(s*.22,s*.19,s*.28),k=s*.12).ball(j(s*.42,s*.46,-.55*s),(s*.24,s*.17,s*.52),(6,-16,12),k=s*.16).ball(j(-s*.42,s*.46,-.55*s),(s*.24,s*.17,s*.52),(6,16,-12),k=s*.16).ball(j(s*.52,-.08*s,-.15*s),(s*.34,s*.4,s*.55),k=s*.3).ball(j(-s*.52,-.08*s,-.15*s),(s*.34,s*.4,s*.55),k=s*.3)
    y0,z0=j()[1],j()[2];f.add(jn,h.mesh(tris,54,lambda v:belly if v[1]<y0-.10*s and v[2]<z0-.2*s else (light(top,.18) if v[1]>y0+.32*s and v[2]<z0-.9*s else top)),*[Clay().ball(j(q*s*.24,.27*s,-2.5*s),(s*.08,s*.07,s*.07)).mesh(30,10,INK) for q in(-1,1)])
    eye(f,h,j(s*2.6,s*.22,-1.15*s),(-1,-.02,.42),s*.26,s*.16,iris,joint=jn,roll=10)
    if jaw:
        w=at(f,jaw);dz=w()[2]-z0;f.add(jaw,Clay().path([w(0,0,.3*s),w(0,-.1*s,-.8*s),w(0,-.06*s,-1.65*s-dz-.0)],[s*.36,s*.32,s*.22],s*.2).mesh(170,28,belly),slab([(-s*.17,0),(s*.17,0),(s*.12,s*1.2),(0,s*1.45),(-s*.12,s*1.2)],.08*s,rgb(230,80,110)).rot(-88,0,0).move(*w(0,.2*s,0)))
        both(jaw,cone(w(s*.17,.05*s,-1.5*s-dz),w(s*.19,.42*s,-1.55*s-dz),s*.08,BONE,sides=5),*[cone(w(s*.25,.1*s,-(.5+.3*k)*s-dz),w(s*.26,.3*s,-(.5+.3*k)*s-dz),s*.055,BONE,sides=4,) for k in range(3)])
        both(jaw,tuft([w(s*.1,-.25*s,-1.0*s),w(s*.18,-.8*s,-.9*s),w(s*.12,-1.4*s,-.5*s)],s*.17,glow))
    both(jn,cone(j(s*.27,-.2*s,-2.2*s),j(s*.30,-.72*s,-2.25*s),s*.095,BONE,sides=5),*[cone(j(s*.36,-.2*s,-(1.1+.32*k)*s),j(s*.37,-.44*s,-(1.1+.32*k)*s),s*.06,BONE,sides=4) for k in range(3)])
    if horns: both(jn,loft([j(s*.36,.5*s,-.1*s),j(s*.72,1.05*s,.45*s),j(s*.66,1.75*s,.95*s),j(s*1.0,2.3*s,1.45*s)],[s*.2,s*.17,s*.11,.015],horn,sides=7,tip=light(horn,.4)),loft([j(s*.72,1.1*s,.48*s),j(s*1.2,1.4*s,.35*s),j(s*1.35,1.9*s,.4*s)],[s*.12,s*.08,.015],horn,sides=6))
    if whisk: both(jn,loft([j(s*.38,.12*s,-2.2*s),j(s*1.05,.45*s,-2.5*s),j(s*1.6,-.1*s,-2.0*s),j(s*2.4,.35*s,-1.4*s)],[.09*s,.07*s,.05*s,.01],glow,sides=4,mat='glow'),color=glow)
    for i in range(manes):
        a=(i/(manes-1)-.5)*3.9 if manes>1 else 0;d=np.array([math.sin(a),math.cos(a)*.95,0]);b=np.array(j(0,0,.35*s));l=s*(1.55+.35*(i%2));pt=[b+d*s*.45,b+d*s*.95+[0,0,.45*s],b+d*l*1.05+[0,0,1.0*s],b+d*l*1.25+[0,0,1.9*s]];f.add(jn,flame(pt,s*.30,glow,flat=.4,mat='spirit',up=d,per=3,shape=(.6,1,.75,.4,.01)),name='Spirit',t=.05,color=glow if i%2 else light(glow,.4))
    return h,j
COIL=[(4.5,.8,4.5),(-.5,.9,6),(-4.4,1,3.2),(-4.2,1.1,-1.4),(-.4,1.3,-3),(3.2,1.7,-1),(3.4,2.9,2.4),(.4,4.2,3.6),(-1.8,6.1,2),(-1,8,.2),(0,9.6,-1)]
def dragon():
    f=fig('Beasts','dragon');T=rgb(36,146,96);B=rgb(236,250,196);G=rgb(190,255,206);c,Tn,Bn,r=snake(f,[(6.2,.7,2.2)]+COIL,[.12,.6,1.0,1.25,1.35,1.4,1.4,1.38,1.3,1.2,1.1,1.0],T,B);n=len(c);fins(f,c,Tn,Bn,r,6,n-4,4,1.5,.42,G,cols=[G,rgb(120,230,160)])
    dragonhead(f,1.62,T,B,G,GOLD,rgb(255,220,90),1000)
    for i,sd in((int(n*.42),1),(int(n*.42),-1),(int(n*.78),1),(int(n*.78),-1)): # clawed limbs with flame at the elbow
        s_=np.cross(Bn[i],Tn[i])*sd;p=c[i]+s_*r[i]*.8+Bn[i]*.2;q=p+s_*1.3+np.array([0,.15,-.3]);h=q+s_*.35+np.array([0,-.35,-1.25]);cl=Clay().limb(p,q,.55,.34).limb(q,h,.34,.24).ball(h,.34);f.add('Body',cl.mesh(170,26,T),*[cone(h+np.array([math.cos(k)*.12,.05,-.15]),h+np.array([math.cos(k)*.6,-.25+.2*math.sin(k),-.75]),.13,GOLD,sides=5) for k in(0,1.05,2.1,3.14)]);f.add('Body',flame([q,q+s_*.5+[0,.6,.4],q+s_*.4+[0,1.0,1.1],q+s_*.9+[0,1.5,1.7]],.32,G,mat='spirit',per=3),name='Spirit',t=.05,color=G)
    e=c[0];
    for k in range(5): a=(k-2)*.4;f.add('Body',flame([e+[-.4,0,.3],e+[.6,.3+a*.8,-.4],e+[1.3,.7+a*1.4,-1.0],e+[1.7,1.3+a*2.0,-1.9]],.36,G,mat='spirit',per=3),name='Spirit',t=.05,color=G if k%2 else rgb(120,230,160))
    f.add('Body',Clay().ball((0,2.3,-2.7),.001).it and lathe([(0,.62),(.44,.44),(.62,0),(.44,-.44),(0,-.62)],rgb(255,250,210),12,mat='glow',sharp=60).move(-2.6,8.3,-2.6),color=rgb(255,250,210));return f
def serpent():
    f=fig('Beasts','serpent');T=rgb(48,24,92);B=rgb(150,96,214);G=rgb(214,146,255);P=rgb(255,110,220);c,Tn,Bn,r=snake(f,[(6.2,.6,2.2)]+COIL,[.08,.5,.9,1.2,1.32,1.35,1.35,1.32,1.22,1.12,1.05,.95],T,B);n=len(c)
    j=at(f,'Head');s=1.6 # a cobra's hood
    def hood(u,v): x=(u-.5)*2;w=2.55*math.sin(min(1,v*1.25)*pi*.72+.35)*(1-.25*v);return j(x*w,1.5-4.6*v,.55+.62*abs(x)**2*-1.0+.55*math.cos(x*1.2)+.35*v)
    f.add('Head',sheet(hood,12,9,.32,T).paint(lambda v,c_:mix(c_,B,max(0,1-abs(abs(v[0])-.0)/1.0)*.55)),*[loft([np.array(hood(.5+q*(.12+.36*k),.06+.02*i))*1 for k in np.linspace(0,1,5)],[.05,.1,.04],GOLD,sides=4,per=2) for q in(-1,1) for i in(0,)])
    f.pair('Head','Head',slab(almond(.62,.5,.1),.12,G,'glow',ridge=.05).rot(0,16,-12).move(*j(1.22,-.55,.42)),color=G);f.pair('Head','Head',slab(ring(8)*[.2,.3],.12,P,'glow').rot(0,16,-12).move(*j(1.2,-.55,.32)),color=P)
    h=Clay().ball(j(0,.12*s,-.25*s),(s*.68,s*.5,s*.75)).path([j(0,.08*s,-.6*s),j(0,.0,-1.3*s),j(0,-.05*s,-1.75*s)],[s*.5,s*.42,s*.3],s*.35).ball(j(s*.4,s*.38,-.7*s),(s*.2,s*.14,s*.42),(8,-14,14),k=s*.14).ball(j(-s*.4,s*.38,-.7*s),(s*.2,s*.14,s*.42),(8,14,-14),k=s*.14)
    y0,z0=j()[1],j()[2];f.add('Head',h.mesh(760,50,lambda v:B if v[1]<y0-.12*s else (light(T,.18) if abs(v[0])<.22*s and v[1]>y0+.2*s else T)));eye(f,h,j(s*2.4,s*.16,-1.25*s),(-1,-.02,.5),s*.25,s*.15,P,roll=14);w=at(f,'Jaw');f.add('Jaw',Clay().path([w(0,0,.3),w(0,-.1,-.9),w(0,-.06,-1.7)],[.55,.5,.3],.3).mesh(150,26,B),loft([w(0,.15,-.6),w(0,.2,-1.9),w(0,-.1,-2.6)],[(.12,.04),(.09,.03),(.07,.03)],P,sides=4,mat='glow'),*[loft([w(0,-.05,-2.5),w(q*.18,-.05,-2.9),w(q*.4,.1,-3.2)],[.06,.05,.01],P,sides=4,mat='glow',per=2) for q in(-1,1)],color=P)
    f.pair('Head','Head',loft([j(s*.28,-.18*s,-1.65*s),j(s*.32,-.62*s,-1.75*s),j(s*.28,-1.0*s,-1.6*s)],[s*.12,s*.08,.01],WHITE,sides=6),loft([j(s*.42,.42*s,-.2*s),j(s*.8,1.0*s,.2*s),j(s*.7,1.75*s,.15*s)],[s*.17,s*.12,.012],GOLD,sides=6))
    f.add('Head',gem(j(0,.62*s,-.72*s),.3,G),color=G);fins(f,c,Tn,Bn,r,8,n-10,5,1.25,.34,G,cols=[G,P])
    for i in range(10,n-6,3): # void stars on the flanks
        for q in(-1,1): s_=np.cross(Bn[i],Tn[i])*q;k=c[i]+(s_*.92-Bn[i]*.4)*r[i]*1.0;f.add('Body',aim(slab([(math.sin(a/8*2*pi)*(.26 if a%2==0 else .08),math.cos(a/8*2*pi)*(.26 if a%2==0 else .08)) for a in range(8)],.07,G,'glow'),k,s_*.92-Bn[i]*.4,i*17),color=G)
    return f
def koi():
    f=fig('Summons','koi');T=rgb(44,54,104);B=rgb(244,244,252);G=rgb(170,214,255);R=rgb(230,70,66);j=at(f,'Head')
    pts=[(.9,2.5,4.7),(.55,2.5,3.2),(.1,2.6,1.4),(-.15,2.75,-.2),(0,2.8,-1.8)];c=Clay().path(pts,[.25,.62,1.05,1.32,1.18],.5,5);pat=lambda v:B if v[1]<2.35 else (R if math.sin(v[2]*1.9+1)+math.sin(v[0]*2.4+v[2])*.7>.75 else (B if math.sin(v[2]*1.3)>.55 else T))
    f.add('Body',c.mesh(800,50,pat));h=Clay().ball(j(0,.05,-.4),(1.12,1.05,1.25)).ball(j(0,-.1,-1.45),(.72,.62,.7),k=.5).ball(j(0,-.05,-2.05),(.42,.36,.3),k=.2);f.add('Head',h.mesh(500,42,lambda v:B if v[1]<j()[1]-.1 else (R if v[0]**2+(v[2]-j()[2]+.5)**2<.5 else T if v[2]>j()[2]-.9 else B)));eye(f,h,j(4,.3,-1.0),(-1,0,.12),.3,.3,rgb(255,226,120),pupil='round',slant=0);w=at(f,'Jaw');f.add('Jaw',Clay().ball(w(0,-.02,-.55),(.42,.18,.55)).mesh(70,16,B))
    f.pair('Head','Head',loft([j(.45,-.25,-1.9),j(.95,-.6,-2.2),j(1.4,-.4,-1.7),j(1.9,-.8,-1.3)],[.08,.06,.04,.01],G,sides=4))
    def fin(base,ax,L,n=5,sp=.5,col=G,rx=0,ry=0): return [feather(L*(1-.13*abs(i-(n-1)/2)),.42,col,WHITE,bend=.5).rot(0,0,(i-(n-1)/2)*sp*30).rot(*ax).move(*base) for i in range(n)]
    f.pair('Body','Body',*fin((1.0,2.2,-.4),(70,0,-110),2.6),*fin((.75,2.0,1.6),(60,0,-130),1.6,3));f.add('Body',*fin((0,3.75,.4),(38,0,0),2.0,4,.55),*[q.rot(0,90,0,at=(.9,2.5,4.6)) if 0 else q for q in fin((.95,2.5,4.5),(80,0,0),3.4,7,.62)],*[p.rot(0,0,90,at=(.95,2.5,4.5)) for p in fin((.95,2.5,4.5),(80,0,0),3.2,5,.55)])
    f.add('Body',*[Clay().limb((q*1.5,1.5,-.6+2*i),(q*1.9,1.4,.4+2*i),.0001,.0001) and flame([(q*1.2,1.6,-1+1.6*i),(q*1.9,1.35,0+1.6*i),(q*1.5,1.6,1.1+1.6*i),(q*2.1,1.3,2.1+1.6*i)],.3,G,mat='spirit',per=3) for q in(-1,1) for i in(0,1)],name='Spirit',t=.25,color=G);return f
def eel():
    f=fig('Enemies','eel');T=rgb(40,80,166);B=rgb(190,226,255);G=rgb(255,240,110);c,Tn,Bn,r=snake(f,[(1.9,.35,2.2),(.4,.5,2.6),(-.8,.6,1.4),(-.2,1,.2),(.75,2,.1),(.2,3.2,-.3)],[.05,.32,.46,.55,.6,.56],T,B,8,6);n=len(c);fins(f,c,Tn,Bn,r,2,n-3,3,.75,.22,G,cols=[G,rgb(255,250,190)])
    j=at(f,'Head');s=.95;h=Clay().ball(j(0,.1,-.15),(.72,.62,.8)).path([j(0,.05,-.4),j(0,-.02,-1.0),j(0,-.05,-1.4)],[.56,.44,.3],.3);f.add('Head',h.mesh(420,40,lambda v:B if v[1]<j()[1]-.12 else T));eye(f,h,j(3,.25,-1.0),(-1,0,.45),.24,.2,G,pupil='slit');w=at(f,'Jaw');f.add('Jaw',Clay().path([w(0,0,.15),w(0,-.05,-.7)],[.4,.26],.2).mesh(90,18,B));f.pair('Head','Head',*[cone(j(.22,-.2,-1.1+.28*k),j(.23,-.48,-1.12+.28*k),.06,WHITE,sides=4) for k in range(3)],sheet(lambda u,v:j(.62+v*(1.1-.7*abs(u-.4)),.45-1.0*u+.35*v,.1+.45*v),4,3,.07,G),*[loft([j(.65,.45-1.0*u,.1),j(1.7-.7*abs(u-.4),.8-1.0*u,.55)],[.05,.02],T,sides=4,per=2) for u in(0,.5,1)])
    f.add('Head',*[loft([j(q*.25,.55,-.4),j(q*.5,1.15,-.5),j(q*.35,1.5,-.9)],[.07,.05,.03],T,sides=5) for q in(-1,1)]);f.pair('Head','Head',lathe([(0,.2),(.14,.13),(.2,0),(.14,-.13),(0,-.2)],G,8,mat='glow').move(*j(.35,1.52,-.95)),color=G);return f
def centipede():
    f=fig('Enemies','centipede');T=rgb(116,34,40);D=rgb(56,18,30);A=rgb(255,170,80);G=rgb(255,130,40);P=spline([(3.4,.8,4.6),(.4,.9,5.2),(-2.6,1.0,3.8),(-3.2,1.1,1),(-1,1.4,-.8),(1.2,2.3,-.4),(1.2,4.2,.6),(.2,6,.2),(0,7.4,-.8)],6);d=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]);N=17;S=np.linspace(0,d[-1],N+1);C=np.stack([np.interp(S,d,P[:,k]) for k in range(3)],1)
    for i in range(N):
        a,b=C[i],C[i+1];m=(a+b)/2;t=(b-a)/np.linalg.norm(b-a);g=np.array([0,-1,0.])*(1-abs(t[1])**3)+np.array([0,0,-1.])*abs(t[1])**1.5;u=-(g-t*g.dot(t));u/=np.linalg.norm(u);s=np.cross(u,t);k=.62+.42*math.sin(min(1,i/N*1.25+.1)*pi/2);l=np.linalg.norm(b-a)
        M=lambda p:tuple(m+s*p[0]*k+u*p[1]*k+t*p[2]) # an armoured ring: a pointed back plate over a belly plate
        plate=sheet(lambda u_,v:(math.sin((u_-.5)*3.3)*(1.12+.1*v),math.cos((u_-.5)*3.3)*(.92+.12*(1-v))+.16*gauss(u_,.5,.09),(-.5+1.25*(1-v))*l*(1)+.0),9,2,.14,T if i%2 else mix(T,D,.25)).warp(M);f.add('Body',plate,Clay().ball((0,0,0),(.86,.7,l*.62)).mesh(90,18,A if i%2 else dark(A,.12)).warp(M))
        f.add('Body',Piece(slab([(-.12,-.5*l),(.12,-.5*l),(0,.5*l)],.1,G,'glow').rot(90,0,0).move(0,1.04,0).V,slab([(-.12,-.5*l),(.12,-.5*l),(0,.5*l)],.1,G).F,G,'glow').warp(M),color=G)
        for q in(-1,1): h=m+s*q*k*.9-u*.25*k;kn=h+s*q*1.05*k+u*.35*k-t*.2;ft=kn+s*q*.55*k-u*1.0*k-t*.45;f.add('Body',loft([h,kn,ft],[.2*k,.15*k,.015],A,sides=5,per=3,tip=G))
    f.spines=[dict(joint='Body',c=C,r=np.full(N+1,.8),T=np.gradient(C,axis=0),sides=0,piece=None)]
    j=at(f,'Head');s=1.25;h=Clay().ball(j(0,.15,-.2),(s*.92,s*.62,s*.95)).ball(j(0,.0,-1.0),(s*.62,s*.42,s*.5),k=.4).ball(j(.55,.5,-.7),(.34,.24,.42),k=.2).ball(j(-.55,.5,-.7),(.34,.24,.42),k=.2);f.add('Head',h.mesh(520,44,T));eye(f,h,j(.62,.38,-5),(-.02,0,1),.32,.2,rgb(255,224,90),roll=20)
    f.pair('Head','Head',loft([j(.75,-.2,-1.1),j(1.5,-.45,-1.9),j(1.05,-.6,-2.8),j(.25,-.6,-3.0)],[.32,.28,.18,.015],A,sides=7,tip=G),loft([j(.4,.7,-.9),j(1.1,2.0,-1.8),j(2.3,2.7,-1.4),j(3.4,2.2,-.2)],[.13,.1,.07,.02],D,sides=5,tip=G),*[cone(j(.35+.4*k,.72-.18*k,-.1),j(.55+.65*k,1.6-.35*k,.8),.22,D,G,sides=5) for k in range(3)]);w=at(f,'Jaw');f.add('Jaw',Clay().ball(w(0,-.1,-.3),(.62,.26,.62)).mesh(90,18,D),*[cone(w(q*.3,.05,-.75),w(q*.2,.05,-1.25),.1,BONE,sides=5) for q in(-1,1)])
    e=C[0];f.add('Body',*[loft([e,e+[1.0,.2,q*.7-.2],e+[1.9,1.0,q*.5-.5]],[.2,.14,.015],A,sides=5,tip=G) for q in(-1,1)]);return f

# --- birds -------------------------------------------------------------------------------------------------------------
def bird(folder,name,top,belly,w1,w2,glow,beak,iris,hook=.45,beakL=1.6,crest=None,matw='solid',tailstyle='fan',neckw=1.0,prim=9,legc=None,facec=None,longneck=0,thick=1.0):
    f=fig(folder,name);b=at(f,'Body');j=at(f,'Head');H=4.6;hc=np.array([0,7.75+longneck,-2.45]);c=Clay().ball((0,H+.05,-.35),(1.42*thick,1.6*thick,2.0),(14,0,0)).ball((0,H-.05,1.1),(.95,.95,1.3),k=.6);nk=Clay().path([(0,H+1.0,-1.2),(0,H+2.1,-2.0),tuple(hc+[0,-.3,.25])],[1.12*neckw,.80*neckw,.66*neckw],.4)
    f.add('Body',c.mesh(560,42,lambda v:belly if v[1]<H-.15-(v[2]+.4)*.25 or (v[2]<-1.75) else top));f.add('Head',nk.mesh(260,34,lambda v:belly if v[2]<np.interp(v[1],[5.4,7.8],[-1.75,-2.75]) else top))
    for i in range(7): a=(i-3)*.42;f.add('Body',tuft([(math.sin(a)*.8,H+1.1,-1.75+.1*abs(i-3)),(math.sin(a)*1.45,H+.2,-2.45+.25*abs(i-3)),(math.sin(a)*1.25,H-.9,-2.25+.25*abs(i-3))],.44,belly if i%2 else light(top,.2),glow if i%2 else None,up=(math.sin(a),0,-1)))
    h=Clay().ball(tuple(hc),(.92,.86,1.05)).ball(tuple(hc+[0,.12,-.72]),(.56,.48,.5),k=.35).ball(tuple(hc+[.48,.42,-.5]),(.24,.16,.46),(0,-10,16),k=.14).ball(tuple(hc+[-.48,.42,-.5]),(.24,.16,.46),(0,10,-16),k=.14);f.add('Head',h.mesh(420,40,lambda v:(facec or top) if v[2]<hc[2]-.45 and v[1]<hc[1]+.42 else top))
    z=hc[2]-.95;f.add('Head',loft([tuple(hc+[0,.02,-.75]),(0,hc[1]+.02,z-beakL*.55),(0,hc[1]-.12-hook*.4,z-beakL*.95),(0,hc[1]-.2-hook,z-beakL*.98)],[(.46,.40),(.34,.32),(.18,.2),(.015,.015)],beak,sides=7,tip=dark(beak,.3)));w=at(f,'Jaw');f.add('Jaw',loft([(0,hc[1]-.22,hc[2]-.7),(0,hc[1]-.30,z-beakL*.4),(0,hc[1]-.36,z-beakL*.78)],[(.36,.18),(.26,.14),(.02,.02)],dark(beak,.22),sides=6))
    eye(f,h,(4,hc[1]+.24,hc[2]-.75),(-1,0,.32),.25,.17,iris,roll=10,pupil='round')
    # wings: a sculpted arm and three layers of feathers
    P=spline([(1.0,5.5,-.3),(3.5,7.2,-.4),(6.3,8.2,.2)],8);arm=loft([(1.0,5.4,-.2),(2.2,6.5,-.5),(3.6,7.25,-.45),(5.2,7.95,-.1),(6.6,8.35,.3)],[(.72,.42),(.62,.4),(.5,.34),(.34,.24),(.05,.05)],top,sides=8,up=(0,0,1));W=[arm]
    G=[]
    for i in range(prim+5):
        k=i/(prim+4);p=P[int(k*(len(P)-1))];ang=188-104*k**1.35;l=2.5+2.9*math.sin(min(1,k*1.15)*pi*.62)**1.2
        fe=feather(l,.50+.06*math.sin(k*pi),w1 if i%2 else w2,glow,bend=.16).rot(0,0,-ang).move(p[0],p[1]-.1,p[2]+.10+.035*(i%2));(G if matw!='solid' and i%2==0 else W).append(fe)
    for i in range(9): k=i/8*.92;p=P[int(k*(len(P)-1))];W.append(feather(1.5+.5*math.sin(k*pi),.42,mix(top,w1,.35),w1,bend=.1).rot(0,0,-(190-92*k)).move(p[0],p[1]+.05,p[2]-.14))
    for i in range(7): k=.05+i/6*.8;p=P[int(k*(len(P)-1))];W.append(feather(.85,.36,light(top,.12),top,bend=.1).rot(0,0,-(188-80*k)).move(p[0],p[1]+.12,p[2]-.34))
    f.pair('WingR','WingL',*W)
    if G:
        for p in G: p.mat='glow'
        f.pair('WingR','WingL',*G,color=glow)
    lx=.8;L_=Clay().ball((lx,3.35,.35),(.55,.8,.62)).limb((lx,2.9,.35),(lx,1.7,.6),.36,.17).limb((lx,1.7,.6),(lx,.4,.2),.17,.15);f.pair('LegBR','LegBL',L_.mesh(200,30,lambda v:top if v[1]>2.0 else (legc or beak)),*[loft([(lx,.42,.2),(lx+math.sin(a)*.5,.36,.2-math.cos(a)*.55),(lx+math.sin(a)*.95,.1,.2-math.cos(a)*1.05)],[.16,.13,.02],legc or beak,sides=5,tip=INK) for a in(-.55,0,.55,pi)])
    T=at(f,'Tail')
    if tailstyle=='fan': f.add('Tail',*[feather(3.7-.22*abs(i),.5,w1 if i%2 else top,glow,bend=.25).rot(76-3*abs(i),0,0).rot(0,i*13,0).move(i*.13,4.75-.05*abs(i),1.7) for i in range(-3,4)])
    elif tailstyle=='flow':
        for i in range(-2,3):
            pt=[(i*.2,4.8,1.6),(i*.75,4.7,3.4),(i*1.35,5.3-.2*abs(i),5.0),(i*1.75,6.6-.5*abs(i),6.0)];f.add('Tail',loft(pt,[(.22,.09),(.42,.1),(.36,.09),(.2,.06)],top,sides=6,up=(0,1,0),tip=w1,per=5));e=np.array(pt[-1]);f.add('Tail',*[feather(1.5,.42,w1,glow,bend=.3).rot(30,0,0).rot(0,0,-i*12+q*34).move(*e) for q in(-1,0,1)]);f.add('Tail',slab(almond(.34,.3,0),.1,glow,'glow',ridge=.05).rot(-20,0,90).move(*(e+[0,.65,.35])),color=glow)
            for q in range(3): m=np.array(spline(pt,5)[4+4*q]);f.add('Tail',flame([m,m+[q%2-.5,.5,.4],m+[(q%2-.5)*1.2,.9,1.1],m+[(q%2-.5)*.9,1.4,1.7]],.24,glow,mat='glow',per=3),color=glow)
    if crest=='flame': 
        for i in range(-2,3): f.add('Head',flame([hc+[i*.2,.55,-.1],hc+[i*.42,1.3-.1*abs(i),.25],hc+[i*.6,2.1-.25*abs(i),.7],hc+[i*.55,2.9-.4*abs(i),1.5]],.3,glow,mat='glow',per=3),color=glow if i%2 else light(glow))
    elif crest=='sweep': f.add('Head',*[tuft([hc+[i*.2,.6,.0],hc+[i*.35,1.0,.7],hc+[i*.5,1.15-.1*abs(i),1.8]],.27,w1 if i%2 else top,glow) for i in range(-2,3)])
    elif crest=='cap': f.add('Head',Clay().ball(tuple(hc+[0,.55,-.05]),(.62,.42,.8)).mesh(110,20,glow))
    return f,hc
def phoenix():
    f,hc=bird('Beasts','phoenix',rgb(214,40,40),rgb(255,186,70),rgb(255,110,40),rgb(236,60,44),rgb(255,226,120),rgb(255,200,80),rgb(255,240,150),.45,1.5,'flame','glow','flow');mane(f,[(0,6.9,-1.0),(0,6.2,-.1),(0,5.9,1.0)],4,.4,1.5,rgb(255,150,50),rgb(255,226,120),spread=.6,t=0);return f
def crane():
    R=rgb(230,60,60);f,hc=bird('Summons','crane',WHITE,rgb(246,240,240),rgb(250,246,244),WHITE,R,rgb(240,150,60),rgb(255,120,60),.05,2.5,'cap','solid','fan',.72,legc=rgb(80,70,90),facec=rgb(40,40,60))
    f.pair('WingR','WingL',*[slab([(0,.0),(.34,.0),(.17,.55)],.06,R).rot(0,0,-(150-60*k)).move(1.8+4.2*k,5.7+2.1*k,-.62) for k in(0,.33,.66,1)]);return f
def hawk():
    G=rgb(255,236,120);f,hc=bird('Summons','hawk',rgb(48,82,164),rgb(232,240,255),rgb(80,130,226),rgb(56,96,190),G,rgb(255,200,74),G,.55,1.25,'sweep','solid','fan',1.1);f.pair('WingR','WingL',*[loft([(2.4+1.7*i,6.5+.85*i,-.72),(2.9+1.7*i,6.3+.8*i,-.75),(2.7+1.7*i,5.9+.8*i,-.7),(3.3+1.7*i,5.3+.8*i,-.6)],[(.05,.03),(.13,.04),(.12,.04),(.01,.01)],G,sides=4,mat='glow',per=2) for i in range(3)],color=G);return f
def crow():
    G=rgb(190,140,255);f,hc=bird('Summons','crow',rgb(36,28,58),rgb(74,54,110),rgb(56,42,90),rgb(34,26,56),G,rgb(236,184,74),rgb(255,80,80),.25,2.0,'sweep','solid','fan',1.0)
    f.add('Head',lathe([(.42,0),(.5,.1),(.38,.55),(0,.7)],rgb(200,44,52),6,sharp=20).rot(-12,0,0).move(*(hc+[0,.78,-.35])),*[loft([hc+[q*.4,.75,-.35],hc+[q*.85,-.1,-.2],hc+[q*.75,-.9,.1]],[.04,.04,.04],rgb(240,220,160),sides=4,per=2) for q in(-1,1)],*beads(9,.98,.95,(0,6.6,-1.95),.2,[rgb(200,44,52),GOLD],drop=.25));return f
def stormtengu():
    G=rgb(255,236,110);R=rgb(214,60,64);T=rgb(48,58,128);f,hc=bird('Enemies','stormtengu',T,rgb(190,206,250),rgb(76,96,190),rgb(52,64,140),G,rgb(222,74,64),G,.7,1.9,'sweep','solid','fan',1.15,thick=1.12)
    f.add('Head',lathe([(.5,0),(.62,.12),(.46,.7),(0,.9)],INK,6,sharp=20).rot(-14,0,0).move(*(hc+[0,.8,-.4])).bevel(.04),*[tuft([hc+[q*.35,.35,-.95],hc+[q*.9,.65,-.8],hc+[q*1.5,1.25,-.2]],.2,WHITE) for q in(-1,1)])
    f.add('Body',rope((0,4.2,.35),1.55,1.75,.24,rgb(236,222,176)),*[sheet(lambda u,v,a=a:(math.sin(a+(u-.5)*.62)*(1.6+.5*v),4.1-1.9*v,.35-math.cos(a+(u-.5)*.62)*(1.75+.5*v)),2,3,.09,R if k%2 else dark(R,.25)) for k,a in enumerate(np.arange(8)/8*2*pi)],sheet(lambda u,v:((u-.5)*2.6,6.0-1.9*v,-2.0-.35*math.cos((u-.5)*2.4)-.25*math.sin(v*pi)),6,4,.1,R),gem((0,5.0,-2.72),.34,G),color=G)
    f.pair('Body','Body',*[slab([(-.35,0),(.05,0),(-.08,-.5),(.3,-.5),(-.25,-1.5),(-.05,-.8),(-.4,-.8)],.07,WHITE).rot(0,a,0).move(.9,4.0,-1.55) for a in(-24,)]);return f
ALL=dict(fox=fox,wolf=wolf,bear=bear,tortoise=tortoise,qilin=qilin,dragon=dragon,phoenix=phoenix,serpent=serpent,baku=baku,crane=crane,koi=koi,moss=moss,salamander=salamander,komainu=komainu,hawk=hawk,crow=crow,stag=stag,cub=cub,eel=eel,statue=statue,centipede=centipede,stormtengu=stormtengu,matriarch=matriarch)
