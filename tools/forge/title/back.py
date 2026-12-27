# the sky of the title picture: back.py <out> <height>
import sys;sys.path.insert(0,'/home/user/guardian-rising/tools/forge');A=sys.argv[:];sys.argv=['x'];from skies import *
from PIL import Image
def title(s):
    su=(0,19);s.grad((-90,c('1c1038')),(-3,c('ff9a4c')),(3,c('ff8a4e')),(10,c('e84e62')),(19,c('9a2f7e')),(29,c('4a1f72')),(44,c('1a1044')),(90,c('0e0a30')))
    s.stars(1400,91,20,.8,.03);s.glow(su,c('ff7a34'),26,.75);s.glow(su,c('ffd890'),11,.95);s.rays(su,c('ffb070'),.6,22,5,46);s.cirrus(c('ff7a7c'),.4,1.2,17,.9,12,.12)
    s.heaps('tower',su,c('3a1c5c'),c('b8446e'),c('ffc27e'),c('ffe6a8'),0,1,(c('ff8e58'),6),-4,scale=.72)
    def a(): q=Sil(191);q.ridge(peaks(83,-3,9,2.8,1.5));return q
    def b():
        q=Sil(192);q.ridge(hills(86,-4,4,3.4))
        for z,e,w,n in((-41,.4,1.1,5),(-25,.2,.8,4),(24,.3,.9,4),(38,.4,1.2,5)): q.poly(z,e,tower(1,w,n))
        for z,e,w in((-33,13,2.6),(35,15,2.9),(-47,23,2.0),(49,24,1.8)):
            q.poly(z,e,isle(w));q.poly(z,e+.1*w,tower(.62*w,.2*w,4)) if w>2.2 else None
        return q
    s.land(once('t1',a),c('5a2a70'),c('ff8a60'),(-3,8),c('d8607a'),.6,-1,3);s.land(once('t2',b),c('2c1650'),c('d8586c'),(-3,4),c('ff9a66'),.3,1,6)
    s.sea(c('38184e'),c('b84468'),c('ffc078'),c('ff9a58'),su,57,1.0,c('1e0f3a'),(-1,-9),1.2)
out,h=A[1],int(A[2]);w=h*16//9;hf=math.radians(82);t=math.tan(hf/2);pit=math.radians(11)
u=((np.arange(w)+.5)/w*2-1)*t;v=(1-(np.arange(h)+.5)/h*2)*t*h/w;u,v=np.meshgrid(u,v);U=np.array([0,math.cos(pit),math.sin(pit)]);Fw=np.array([0,math.sin(pit),-math.cos(pit)])
d=np.stack([u,v*U[1]+Fw[1],v*U[2]+Fw[2]]).astype(F);d/=np.sqrt((d*d).sum(0))
s=Sky(d,None);title(s);Image.fromarray(s.fin()).resize((h*2//3*16//9,h*2//3),Image.LANCZOS).save(out,quality=95)
