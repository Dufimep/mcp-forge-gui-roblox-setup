# puts a poster together: sky, models with their glow, ground haze, embers, words.  post2.py <name> <out> [w h]
import sys,math,numpy as np,cv2
from PIL import Image,ImageDraw,ImageFont,ImageFilter
D='/tmp/claude-0/s/451803826324/scratchpad/';P=D+'pg/';F=D+'ttl/font/'
rd=lambda p:np.asarray(Image.open(p).convert('RGBA'),np.float32)/255
def over(b,l):
    a=l[...,3:];return b*(1-a)+l[...,:3]*a
def words(w,h,items):
    'gold words with a dark edge and a soft shadow: (text, size, x, y, font, colours, tracking)'
    L=np.zeros((h,w,4),np.float32)
    for t,s,x,y,f,(c1,c2),tr in items:
        fo=ImageFont.truetype(F+f,s)
        try: fo.set_variation_by_axes([900])
        except Exception: pass
        W=sum(fo.getlength(c)+tr for c in t)-tr;m=Image.new('L',(w,h));d=ImageDraw.Draw(m);cx=x-W/2
        for c in t: d.text((cx,y),c,font=fo,fill=255,anchor='lm');cx+=fo.getlength(c)+tr
        a=np.asarray(m,np.float32)/255;k=max(2,s//22)
        ed=cv2.dilate(a,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*k+1,2*k+1)));sh=cv2.GaussianBlur(cv2.dilate(a,np.ones((k*2+1,k*2+1))),(0,0),s*.16)
        yy=np.clip((np.arange(h)-(y-s*.38))/(s*.76),0,1)[:,None,None];col=np.float32(c1)*(1-yy)+np.float32(c2)*yy;col=col+np.float32([1,1,1])*(.35*np.exp(-((yy-.42)/.07)**2))
        for al,cc in((np.clip(sh*.95,0,1),np.float32([.05,.01,.08])),(ed,np.float32([.13,.03,.10])),(a,np.clip(col,0,1))):
            A=al[...,None];o=A+L[...,3:]*(1-A);L[...,:3]=(cc*A+L[...,:3]*L[...,3:]*(1-A))/np.maximum(o,1e-4);L[...,3:]=o
    return L
GOLD=((1.,.95,.66),(1.,.60,.16));ICE=((1,1,1),(.72,.84,1));PINK=((1,.93,1),(1,.50,.92))
def embers(w,h,n,col,seed,y0=0.,big=1.):
    r=np.random.default_rng(seed);L=np.zeros((h,w),np.float32)
    for i in range(n):
        x,y,s=r.uniform(0,w),h*(y0+(1-y0)*r.uniform(0,1)**.7),r.uniform(1.,3.4)*big*h/1080;cv2.circle(L,(int(x*8),int(y*8)),int(s*8),float(r.uniform(.4,1)),-1,cv2.LINE_AA,3)
    return (np.clip(L+cv2.GaussianBlur(L,(0,0),7*h/1080)*2.2,0,1.4)[...,None])*np.float32(col)
def haze(w,h,y0,y1,col,k):
    y=np.clip((np.arange(h)/h-y0)/(y1-y0),0,1);y=(y*y*(3-2*y))[:,None,None]*k;return lambda b:b*(1-y)+np.float32(col)*y
def rays(w,h,cx,cy,col,k,n=22,seed=3):
    yy,xx=np.mgrid[:h,:w].astype(np.float32);a=np.arctan2(yy-cy*h,xx-cx*w);r=np.hypot(xx-cx*w,yy-cy*h)/h;g=np.random.default_rng(seed);z=np.zeros((h,w),np.float32)
    for i in range(n):
        c,wd=g.uniform(-math.pi,math.pi),g.uniform(.015,.07);q=np.abs((a-c+math.pi)%(2*math.pi)-math.pi);z+=np.exp(-(q/wd)**2)*g.uniform(.3,1)
    return (np.clip(z,0,1.4)*np.exp(-r*1.5)*k)[...,None]*np.float32(col)
def rim(b,l,col,k,s):
    'light from behind wraps a little around the models'
    a=cv2.GaussianBlur(l[...,3],(0,0),s);return b+(np.clip(a-.0,0,1)*(1-l[...,3])*k)[...,None]*np.float32(col)
def grade(x,sat=1.12,con=1.08,vig=.28):
    y=(x*[.3,.59,.11]).sum(-1,keepdims=True);x=y+(x-y)*sat;x=(x-.48)*con+.48;h,w=x.shape[:2];yy,xx=np.mgrid[:h,:w].astype(np.float32);r=np.hypot((xx/w-.5)*1.05,(yy/h-.5)*.9)*2;return np.clip(x*(1-vig*np.clip(r-.4,0,1)**1.5)[...,None],0,1)
def tint(b,mul,lift=0): return np.clip(b*np.float32(mul)+lift,0,1)
def place(l,w,h,scale=1.,dx=0,dy=0):
    M=np.float32([[scale*w/l.shape[1],0,w*(1-scale)/2+dx*w],[0,scale*h/l.shape[0],h*(1-scale)/2+dy*h]]);p=l.copy();p[...,:3]*=p[...,3:];p=cv2.warpAffine(p,M,(w,h),flags=cv2.INTER_AREA if scale*w<l.shape[1] else cv2.INTER_LANCZOS4);p=np.clip(p,0,1);p[...,:3]/=np.maximum(p[...,3:],1e-3);p[...,:3]=np.clip(p[...,:3],0,1);return p
def fit(b,w,h): return cv2.resize(b,(w,h),interpolation=cv2.INTER_AREA)
if __name__=='__main__':
    n,out=sys.argv[1],sys.argv[2];w,h=(1024,1024) if n=='icon' else (1920,1080)
    C='Cinzel.ttf'
    def quiet(e,M,k=.9): return e*(1-k*cv2.GaussianBlur(M[...,3:],(0,0),2)[...,None])
    if n=='realms':
        R=['ma_bamboo','ma_ember','ma_frost','ma_abyss','mb_blood','mb_astral','mb_void'];X=[(.50),(.52),(.49),(.50),(.555),(.62),(.60)];k=len(R);sl=150;x=np.zeros((h,w,3),np.float32);S=4
        yy,xx=np.mgrid[:h,:w].astype(np.float32);t=(xx+(yy/h-.5)*sl+sl*.5)/((w+sl)/k);g=np.zeros((h,w),np.float32)
        for i,(q,cx) in enumerate(zip(R,X)):
            I=rd(P+q+'.png')[...,:3];mid=(i+.5)*(w+sl)/k-sl/2-sl*0;sh=int(mid-cx*w);J=np.roll(I,sh,1);m=np.clip(np.minimum(t-i,i+1-t)*(w+sl)/k,0,1)
            m=((t>=i)&(t<i+1)).astype(np.float32);x+=J*m[...,None]
        d=np.abs(t-np.round(t))*(w+sl)/k;ln=np.clip(4.5-d,0,1)*((t>.5)&(t<k-.5));x=x*(1-np.clip(1-d/26,0,1)[...,None]*.35*((t>.5)&(t<k-.5))[...,None]);x=x*(1-ln[...,None])+np.float32([1,.88,.55])*ln[...,None]
        x=grade(np.clip(x*1.04,0,1),1.14,1.10,.26);x=haze(w,h,.60,.93,(.07,.03,.14),.88)(x);x=x+embers(w,h,60,(1,.8,.45),9,.3)
        x=over(x,words(w,h,[('15 REALMS',128,w/2,h*.795,C,GOLD,10),('45 ISLANDS TO CONQUER',46,w/2,h*.895,C,ICE,5)]))
        Image.fromarray((np.clip(x,0,1)*255+.5).astype(np.uint8)).save(out);sys.exit()
    if n=='tarung':
        x=rd(P+'mo_b3.png')[...,:3];x=haze(w,h,.62,.97,(.03,.05,.16),.90)(x);x=grade(x,1.08,1.05,.2)
        x=over(x,words(w,h,[('12 SPIRIT BEASTS',112,w/2,h*.815,C,GOLD,8),('BOND WITH ONE AND LET IT LOOSE',44,w/2,h*.905,C,ICE,5)]));Image.fromarray((np.clip(x,0,1)*255+.5).astype(np.uint8)).save(out);sys.exit()
    B=fit(rd(P+'bg_%s.png'%n)[...,:3],w,h);M=place(rd(P+n+'.png'),w,h,*{'all':(1.0,0,-.035),'party':(1.,0,-.004),'grow':(1.,0,-.03),'key':(1.,0,0)}.get(n,(1.,0,0)))
    if n=='icon':
        B=tint(cv2.GaussianBlur(B,(0,0),3),(.62,.50,.80));B=B+rays(w,h,.5,.36,(1,.62,.28),.9,30);x=over(rim(B,M,(1,.62,.25),.55,26),M);x=x+quiet(embers(w,h,46,(1,.62,.2),4,0,1.5),M,1.);x=grade(x,1.2,1.14,.34)
    elif n=='all':
        B=tint(cv2.GaussianBlur(B,(0,0),2.2),(.66,.52,.86),-.02);B=B+rays(w,h,.5,.34,(1,.8,.5),.65,28);x=over(rim(B,M,(1,.75,.4),.35,22),M);x=haze(w,h,.66,1.0,(.17,.06,.26),.96)(x);x=x+quiet(embers(w,h,90,(1,.7,.3),4,.2),M,.5);x=grade(x)
        x=over(x,words(w,h,[('22 GUARDIANS',118,w/2,h*.800,C,GOLD,8),('WHICH ONE RISES BEHIND YOU?',46,w/2,h*.895,C,ICE,5)]))
    elif n=='party':
        B=tint(cv2.GaussianBlur(B,(0,0),2),(.80,.66,.96),-.05);B=B+rays(w,h,.5,.32,(1,.8,.55),.45,24);x=over(rim(B,M,(1,.8,.5),.25,20),M);x=haze(w,h,.70,.98,(.15,.06,.26),.93)(x);x=x+quiet(embers(w,h,70,(1,.7,.3),6,.2),M,.6);x=grade(x)
        x=over(x,words(w,h,[('RISE TOGETHER',112,w/2,h*.815,C,GOLD,8),('PARTIES OF THREE  -  DUELS  -  WORLD BOSSES',42,w/2,h*.905,C,ICE,4)]))
    elif n=='grow':
        q=int(w*.42);t=M[:,:q,:3].mean(-1,keepdims=True);t=np.clip((t-.62)/.36,0,1)**4;M[:,:q,:3]=np.float32([.86,.34,.05])*(1-t)+np.float32([1.,.93,.60])*t
        B=tint(cv2.GaussianBlur(B,(0,0),2),(.78,.60,.84),-.04);x=over(rim(B,M,(1,.8,.5),.25,20),M);x=haze(w,h,.70,.98,(.20,.06,.24),.93)(x);x=x+quiet(embers(w,h,70,(1,.7,.3),6,.2),M,.6);x=grade(x)
        x=over(x,words(w,h,[('+1 CHI EVERY SECOND',104,w/2,h*.815,C,GOLD,6),('YOUR GUARDIAN GROWS WITH YOU',46,w/2,h*.905,C,ICE,5)]))
    elif n=='boss':
        B=tint(cv2.GaussianBlur(B,(0,0),2),(.86,.80,.92),-.02);x=over(rim(B,M,(1,.3,.9),.35,22),M);x=haze(w,h,.72,1.0,(.10,.02,.18),.90)(x);x=x+quiet(embers(w,h,80,(1,.4,.95),6,.1),M,.5);x=grade(x)
        x=over(x,words(w,h,[('17 BOSSES',118,w*.30,h*.800,C,PINK,8),('UP TO FIVE PHASES',46,w*.30,h*.895,C,ICE,5)]))
    elif n=='key':
        B=tint(cv2.GaussianBlur(B,(0,0),1.6),(.92,.80,.98),-.02);B=B+rays(w,h,.5,.30,(1,.72,.35),.8,30);x=over(rim(B,M,(1,.62,.25),.45,26),M);x=haze(w,h,.52,.95,(.16,.05,.24),.90)(x);x=x+quiet(embers(w,h,90,(1,.65,.25),4,.1),M,.7);x=grade(x,1.14,1.1,.3)
        L=np.zeros((h,w,4),np.float32);g=Image.open(D+'ttl/logo_two_gold.png').convert('RGBA');W=960;g=g.resize((W,int(W*g.height/g.width)),1);can=Image.new('RGBA',(w,h));can.alpha_composite(g,((w-W)//2,int(h*.735-g.height/2)));q=np.asarray(can,np.float32)/255
        a=q[...,3];x=x*(1-.62*np.clip(cv2.GaussianBlur(a,(0,0),30)*1.5,0,1))[...,None];x=over(x,q);x=over(x,words(w,h,[('BY COGITANS GAMEDEV',34,w/2,h*.945,C,ICE,7)]))
    Image.fromarray((np.clip(x,0,1)*255+.5).astype(np.uint8)).save(out)
