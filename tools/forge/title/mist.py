# banks of cloud for the foot of the title picture: mist.py
import sys;sys.path.insert(0,'/home/user/guardian-rising/tools/forge');sys.argv=['x'];from skies import *
from PIL import Image
def bank(name,az0,az1,lo,hi,dark,mid,light,rim,out,sun=(0,24),fade=.45):
    al,L,R=heap(name,float(sun[0]),sun[1]);W=2048;H=int(W*(hi-lo)/(az1-az0));e=hi-(np.arange(H)+.5)/H*(hi-lo);a=az0+(np.arange(W)+.5)/W*(az1-az0);az,el=np.meshgrid(a,e);az,el=az.astype(F),el.astype(F)
    l=strip(L,az,el);A=sm(.3,.8,strip(al,az,el));r=strip(R,az,el);v=(el-lo)/(hi-lo);col=mix(mix(dark,mid,sm(.05,.5,l)),light,sm(.45,.95,l));col=1-(1-col)*(1-rim*np.clip(r,0,1)[...,None]*.8);col=mix(dark*.75,col,sm(.0,fade,v))
    A=np.maximum(A,1-sm(.10,.36,v+fbm(np.stack([az*.06,el*.12,az*0]).astype(F),4)*.10));im=Image.fromarray((np.dstack([np.clip(col,0,1),np.clip(A,0,1)])*255+.5).astype('uint8'));im=im.resize((1024,H//2),Image.LANCZOS);im.save(out);print(out,im.size)
bank('low',88,200,-4,14.5,c('2a1246'),c('b04a72'),c('ffb878'),c('ffe4a8'),'mist_b.png',(140,16))
bank('low',212,330,-4,13.5,c('1a0b34'),c('74306a'),c('ffa066'),c('ffd890'),'mist_a.png',(275,16))
