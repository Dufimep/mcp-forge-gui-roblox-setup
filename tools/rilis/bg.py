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
def dawn(s):
    su=(0,17);s.grad((-90,c('2a5fa8')),(-3,c('ffd9a6')),(2,c('ffdcae')),(8,c('ffd0b4')),(15,c('c9cdf2')),(25,c('7db4f4')),(42,c('3f86ea')),(90,c('1d55c4')))
    s.glow(su,c('ffb25e'),24,.55);s.glow(su,c('fff3cf'),12,1.0);s.rays(su,c('fff0c8'),.55,24,5,48);s.cirrus(c('ffffff'),.5,1.2,17,.9,14,.12)
    s.heaps('tower',su,c('6d86c8'),c('b9b4e6'),c('fff1dc'),c('ffffff'),0,1,(c('ffd9b0'),6),-4,scale=.72)
    def b():
        q=Sil(192);q.ridge(hills(86,-4,3.4,3.4))
        for z,e,w,n in((-41,.4,1.1,5),(-25,.2,.8,4),(24,.3,.9,4),(38,.4,1.2,5)): q.poly(z,e,tower(1,w,n))
        for z,e,w in((-31,15,2.6),(33,17,2.9),(-44,26,2.0),(46,27,1.8)):
            q.poly(z,e,isle(w));q.poly(z,e+.1*w,tower(.62*w,.2*w,4)) if w>2.2 else None
        return q
    s.land(once('d2',b),c('5f7cc0'),c('ffcf9e'),(-3,4),c('ffe2bd'),.35,1,6)
    s.sea(c('4f8fdc'),c('a9cdf5'),c('fff0cc'),c('ffe0b0'),su,57,1.0,c('3b6fc2'),(-1,-9),1.2)
SKIES['dawn']=dawn
SKIES['title']=title
out,nm,az,el,fov,w,h=A[1],A[2],math.radians(float(A[3])),math.radians(float(A[4])),float(A[5]),int(A[6]),int(A[7]);k=float(A[8]) if len(A)>8 else 1;W2,H2=int(w*k),int(h*k);t=math.tan(math.radians(fov)/2)
u=((np.arange(W2)+.5)/W2*2-1)*t;v=(1-(np.arange(H2)+.5)/H2*2)*t*H2/W2;u,v=np.meshgrid(u,v);Fw=np.array([math.sin(az)*math.cos(el),math.sin(el),-math.cos(az)*math.cos(el)]);R_=np.array([math.cos(az),0,math.sin(az)]);U=np.cross(R_,Fw)
d=np.stack([R_[i]*u+U[i]*v+Fw[i] for i in range(3)]).astype(F);d/=np.sqrt((d*d).sum(0));s=Sky(d,None);SKIES[nm](s);Image.fromarray(s.fin()).resize((w,h),Image.LANCZOS).save(out)
