# cuts the layers and writes where they belong: cut.py
import json;from PIL import Image,ImageFilter;import numpy as np,math
O='/home/user/guardian-rising/assets/title/';N=1536;L={}
def sv(i,n): i.save(O+n+'.png',optimize=True);print(n,i.size)
for src,n in(('body','guardian'),('wr','wing_l'),('wl','wing_r')):
    i=Image.open(src+'.png');a,b,c,d=i.getbbox();a,b,c,d=max(0,a-4),max(0,b-4),min(N,c+4),min(N,d+4);j=i.crop((a,b,c,d));L[n]=[round(v/N,4) for v in(a,b,c-a,d-b)]
    if j.height>1024: j=j.resize((j.width*1024//j.height,1024),Image.LANCZOS)
    sv(j,n)
sv(Image.open('halo.png').resize((896,896),Image.LANCZOS),'halo');sv(Image.open('cube.png').resize((160,160),Image.LANCZOS),'cube')
for m,n in(('gold','logo'),('white','shine')):
    i=Image.open(f'logo_two_{m}.png');print(i.getbbox());i=i.resize((1024,1024*i.height//i.width),Image.LANCZOS);sv(i,n)
for m in'ab': sv(Image.open(f'mist_{m}.png'),'mist_'+m)
Image.open('b1.png').convert('RGB').resize((1024,576),Image.LANCZOS).save(O+'back.jpg',quality=93,subsampling=0)
# rays that turn behind the halo
n=768;y,x=(np.mgrid[:n,:n]+.5)/n*2-1;r=np.hypot(x,y);a=np.arctan2(y,x);rn=np.random.default_rng(5);v=0
for k in(7,11,17,29): v=v+np.cos(a*k+rn.uniform(0,6.3))*(7/k)**.4
v=np.clip((v/2.2-.1)*1.5,0,1)**1.3;f=np.clip((1-r)/.8,0,1)**1.5*np.clip((r-.05)/.2,0,1);g=np.exp(-(r/.33)**2)*.55*np.clip((1-r)/.3,0,1);al=np.clip(v*f*.8+g,0,1);c=np.array([255,214,150])*(1-r[...,None]*.0)+0;c=np.stack([np.full_like(r,255),222-60*np.clip(r,0,1),160-90*np.clip(r,0,1)],-1)
sv(Image.fromarray(np.dstack([c,al*255]).astype('uint8')),'rays')
print(json.dumps(L))
