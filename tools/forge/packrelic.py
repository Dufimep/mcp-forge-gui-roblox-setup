"""Lays the rendered pictures (relics.py, one file each) on the four sheets of 8 x 8 cells the game reads; names and order come from
Shared/Icons.luau. packrelic.py <folder of pictures> <out folder>"""
import sys,os,re,numpy as np
from PIL import Image
src,out=sys.argv[1:3];H=os.path.dirname(os.path.abspath(__file__));t=open(H+'/../../src/ReplicatedStorage/Shared/Icons.luau').read();b=t[t.index('for key, names in pairs({\n\tkit1'):];b=b[:b.index('}) do')]
os.makedirs(out,exist_ok=True);miss=[]
def light(c):
    """Small pictures on a dark ground: the dark ones are lifted until they read, the bright ones stay; edges crisper."""
    import cv2;r=c[...,:3].astype(np.float32)/255;a=c[...,3]>140
    if a.sum()<50: return c
    y=r@np.array([.3,.55,.15],np.float32);m=float(np.mean(y[a]));g=np.clip(np.log(.40)/np.log(max(m,.02)),.5,1.) if m<.40 else 1.
    k=np.power(np.maximum(y,1e-4),g)/np.maximum(y,1e-4);r=r*np.minimum(k,2.6)[...,None]
    # (what is lifted keeps its colour)
    y2=(r@np.array([.3,.55,.15],np.float32))[...,None];r=y2+(r-y2)*(1+.25*(1-g))
    b=cv2.GaussianBlur(r,(0,0),1.1);r=r+(r-b)*.55
    c=c.copy();c[...,:3]=np.clip(r*255,0,255).astype(np.uint8);return c
for i,(k,l) in enumerate(re.findall(r'(\w+) = \{([^}]*)\}',b)):
    s=np.zeros((1024,1024,4),np.uint8)
    for j,n in enumerate(re.findall(r'"([^"]+)"',l)):
        f=f'{src}/{n}.png'
        if not os.path.exists(f): miss.append(n);continue
        a=Image.open(f).convert('RGBA');a=a if a.size==(128,128) else a.resize((128,128),Image.LANCZOS);y,x=j//8*128,j%8*128;c=light(np.array(a));c[[0,-1]]=0;c[:,[0,-1]]=0;s[y:y+128,x:x+128]=c
    # colour under the clear part, so that the game's filter finds no dark seam
    import cv2;m=(s[...,3]>8).astype(np.uint8);bl=cv2.blur(s[...,:3].astype(np.float32)*m[...,None],(9,9))/np.maximum(cv2.blur(m.astype(np.float32),(9,9)),1e-3)[...,None];s[...,:3]=np.where(m[...,None]>0,s[...,:3],np.clip(bl,0,255)).astype(np.uint8)
    Image.fromarray(s).save(f'{out}/icon{i+1}_v2.png');Image.fromarray(s).save(f'{out}/../view/spr/vfx_icon{i+1}.png')
print('missing',miss)
