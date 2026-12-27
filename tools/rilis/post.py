# puts the release poster together: post.py wide|tall <models.png> <out>
import sys;sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad/pg');from post2 import *
R='/tmp/claude-0/s/451803826324/scratchpad/rel/';n,mp,out=sys.argv[1:4];w,h=(1920,1080) if n=='wide' else (1080,1920);wide=n=='wide'
b=rd(R+('bg_dawn.png' if wide else 'bg_tall.png'))[...,:3];b=cv2.resize(b,(w,h),interpolation=cv2.INTER_AREA);b=cv2.GaussianBlur(b,(0,0),1.6);M=place(rd(mp),w,h)
yy,xx=np.mgrid[:h,:w].astype(np.float32);cx,cy=.5,(.20 if wide else .30);r=np.hypot(xx-cx*w,(yy-cy*h))/max(w,h)
b=b*np.float32([.80,.90,1.06]);b=b+(np.exp(-(r/.12)**2)*.34+np.exp(-(r/.34)**2)*.26)[...,None]*np.float32([1,.86,.58]);b=b+rays(w,h,cx,cy,(1,.92,.70),.42,26,5);b=np.clip(b,0,1.15)
x=over(rim(b,M,(1,.88,.60),.26,16),M)
def quiet(e,k=.8): return e*(1-k*cv2.GaussianBlur(M[...,3:],(0,0),2)[...,None])
# mist over the water, then deep blue under the words
Y0,Y1=(.60,.90) if wide else (.60,.80);x=haze(w,h,Y0,Y1,(.07,.11,.36),.93)(x)
x=x+quiet(embers(w,h,80,(1,.82,.45),8,.15),.6);x=grade(np.clip(x,0,1.2),1.10,1.07,.20)
def logo(x,W,cx,cy):
    L=rd('/home/user/guardian-rising/assets/title/logo.png');L=L[:int(L.shape[0]*.83)];hh=int(L.shape[0]*W/L.shape[1]);p=L.copy();p[...,:3]*=p[...,3:];p=cv2.resize(p,(W,hh),interpolation=cv2.INTER_AREA if W<L.shape[1] else cv2.INTER_CUBIC);p=np.clip(p,0,1)
    y,xx_=int(cy-hh/2),int(cx-W/2);a=np.zeros((h,w,4),np.float32);a[y:y+hh,xx_:xx_+W]=p;g=cv2.GaussianBlur(a[...,3],(0,0),16)[...,None]*.55
    x=x*(1-g)+np.float32([.04,.03,.14])*g;return x*(1-a[...,3:])+a[...,:3]
C='Cinzel.ttf';HOT=((1,1,1),(.66,.86,1.))
if wide:
    x=logo(x,640,w/2,h*.655);T=[('OUT NOW',190,w/2,h*.835,C,HOT,14),('PLAY FREE ON ROBLOX',46,w/2,h*.945,C,GOLD,7)]
else:
    x=logo(x,860,w/2,h*.715);T=[('OUT NOW',160,w/2,h*.832,C,HOT,8),('PLAY FREE ON ROBLOX',52,w/2,h*.905,C,GOLD,5)]
l=words(w,h,T);g=cv2.GaussianBlur(l[...,3],(0,0),24)[...,None]*.5;x=x+g*np.float32([.10,.30,.75])*.8;x=over(x,l)
Image.fromarray((np.clip(x,0,1)*255+.5).astype(np.uint8)).save(out)
