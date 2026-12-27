# turns the cut-outs into gold and red paper: tone steps, engraved lines, neon marks; and the threads of two figures
import cv2,numpy as np,glob,json,os
M='/tmp/claude-0/s/451803826324/scratchpad/tr/mur/'
hx=lambda s:np.float32([int(s[i:i+2],16) for i in(1,3,5)])
PAL=dict(gold=(['#1d0c04','#54290a','#a3621a','#e0a23c','#f7d27a'],'#fff0bd','#fffbe6'),red=(['#080103','#220508','#520a10','#9a1717','#d2361c'],'#ff8a3a','#ffe9a0'),dark=(['#050304','#0b0608','#150a0c','#241012','#3a1716'],'#8a4a2a','#ffb35a'))
for f in sorted(glob.glob(M+'*_n.png')):
    n=os.path.basename(f)[:-6];N=cv2.imread(f,-1);C=cv2.imread(f.replace('_n.','_c.'),-1);al=N[...,3].astype(np.float32)/255;nn=N[...,2::-1].astype(np.float32)/255*2-1;c=C[...,2::-1].astype(np.float32)/255
    if n in('kneel','stand'): c[:]=.35
    lum=(c@np.float32([.3,.59,.11]));L=np.float32([-.45,.62,.64]);d=np.clip((nn@L)*.5+.5,0,1);t=np.clip(d*.72+lum**.6*.38-.08,0,1);t=cv2.bilateralFilter(t.astype(np.float32),7,.2,5);q=np.clip((t*5).astype(int),0,4)
    b=cv2.GaussianBlur(nn,(0,0),.8);e=np.zeros(al.shape,np.float32)
    for k in range(3): e=np.maximum(e,cv2.magnitude(cv2.Sobel(b[...,k],-1,1,0),cv2.Sobel(b[...,k],-1,0,1)))
    g=cv2.magnitude(cv2.Sobel(cv2.GaussianBlur(lum,(0,0),.9),-1,1,0),cv2.Sobel(cv2.GaussianBlur(lum,(0,0),.9),-1,0,1));ea=cv2.magnitude(cv2.Sobel(al,-1,1,0),cv2.Sobel(al,-1,0,1));line=np.clip(np.maximum(np.maximum((e-1.1)/1.3,(g-.7)/.9),ea*.5),0,1)
    neon=((c.min(-1)>.93)&(al>.9)).astype(np.float32);neon=cv2.GaussianBlur(neon,(0,0),.8) if n not in('isle0',) else neon*0
    if n in('kneel','stand','pagoda','volcano','gate','castle','keep','pyramid','tower') or n.startswith('isle'): neon*=0
    if n=='mammoth' or n=='wolf' or n=='boneking' : neon*=.7
    for pal,(st,ln,ne) in PAL.items():
        P=np.stack([hx(x) for x in st]);x=P[q];h=np.linspace(1.12,.55,al.shape[0],dtype=np.float32)[:,None,None];x=x*h;x=x*(1-line[...,None])+hx(ln)*line[...,None];x=x*(1-neon[...,None])+hx(ne)*neon[...,None];cv2.imwrite(M+'%s.%s.png'%(n,pal),np.dstack([np.clip(x,0,255)[...,::-1],al*255]).astype(np.uint8))
    if n in('eclipse','celestial','varekh5'):
        m=(np.maximum(line,(ea>1).astype(np.float32))>.45).astype(np.uint8);H,W=m.shape;m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((3,3),np.uint8));cs,_=cv2.findContours(m,cv2.RETR_LIST,cv2.CHAIN_APPROX_NONE);out=[]
        for k in cs:
            if len(k)<40: continue
            a=cv2.approxPolyDP(k,1.3,False)[:,0,:];ln=float(np.sqrt((np.diff(a,axis=0)**2).sum(1)).sum());out.append((ln,a.tolist()))
        out.sort(key=lambda x:-x[0]);out=out[:420];json.dump(dict(w=W,h=H,lines=[a for _,a in out]),open(M+n+'.threads.json','w'));print(n,len(out),sum(l for l,_ in out))
