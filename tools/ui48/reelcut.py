import cv2,numpy as np,glob,json,subprocess,sys
S='/tmp/claude-0/s/451803826324/scratchpad/'; W,H=1266,584
def bg(f,plate=None):
    i=cv2.imread(S+f)
    if plate:
        m=np.zeros(i.shape[:2],np.uint8); x0,y0,x1,y1=plate; m[y0:y1,x0:x1]=255; i=cv2.inpaint(i,m,5,cv2.INPAINT_TELEA)
    k=max(W/i.shape[1],H/i.shape[0])*1.0; i=cv2.resize(i,None,fx=k,fy=k,interpolation=cv2.INTER_LANCZOS4)
    x=(i.shape[1]-W)//2; return i[:H,x:x+W]
A,B=bg('l70/hub.png'),bg('l70/combo5_00.png',(486,68,574,102))
if len(sys.argv)>1: cv2.imwrite(S+'rb.png',np.hstack([A,B])); sys.exit()
soft=[cv2.GaussianBlur(A,(0,0),s) if s else A for s in np.linspace(0,11,12)]
ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r','30','-i','-','-c:v','libx264','-crf','17','-preset','medium','-pix_fmt','yuv420p','-movflags','+faststart','/home/user/guardian-rising/preview/ui-animasi.mp4'],stdin=subprocess.PIPE)
def over(b,f):
    u=cv2.imread(f,cv2.IMREAD_UNCHANGED)[:H,:W].astype(np.float32); a=u[...,3:]/255 if u.shape[2]==4 else np.float32(1); return (b*(1-a)+u[...,:3]*a)
def tap(o,x,y,k): # where the thumb lands
    if 0<=k<1:
        c=o.copy(); cv2.circle(c,(x,y),int(16+22*k),(255,255,255),-1 if k<.35 else 3,cv2.LINE_AA); o=cv2.addWeighted(c,.55*(1-k),o,1-.55*(1-k),0)
    return o
TAP=[(30,44,96),(81,167,212),(144,60,376),(192,60,306),(393,298,167),(429,1222,40)]
fa=sorted(glob.glob(S+'view/reelA/f*.png')); fb=sorted(glob.glob(S+'view/reelB/f*.png')); print(len(fa),len(fb))
last=None
for i,f in enumerate(fa):
    k=np.clip((i-30)/9,0,1) if i<429 else 1-np.clip((i-429)/9,0,1)
    o=over(soft[int(round(k*11))].astype(np.float32),f)
    for t,x,y in TAP: o=tap(o,x,y,(i-t+5)/10)
    ff.stdin.write(np.clip(o,0,255).astype(np.uint8).tobytes()); last=o
for i,f in enumerate(fb):
    o=over(B.astype(np.float32),f)
    if i<8: o=last*(1-i/8)+o*(i/8)
    ff.stdin.write(np.clip(o,0,255).astype(np.uint8).tobytes())
ff.stdin.close(); ff.wait()
