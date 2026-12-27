"""A quick look at the mesh films: bladesee.py out.png [name:hex[:pitch]] ...   one row per film, one cell per frame (painter's order, glow added)"""
import sys,json,os,numpy as np,cv2
OUT=os.environ.get('FORGE_OUT','/tmp/claude-0/s/451803826324/scratchpad/m3/out')
def cell(e,fr,hue,pitch,Z=230,yaw=.5,zoom=None):
    M=[m for m in e['meshes'] if m['name'][:-1]==str(fr)];allv=np.concatenate([np.array(m['v'])[:,:3]/1000+m['mid'] for m in e['meshes']]);c=(allv.min(0)+allv.max(0))/2;R=np.linalg.norm(allv-c,axis=1).max()
    cy,sy,cp,sp=np.cos(yaw),np.sin(yaw),np.cos(pitch),np.sin(pitch);A=np.array([[1,0,0],[0,cp,-sp],[0,sp,cp]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])
    hue=np.array(hue,float);col={'c':hue*.12+255*.88,'b':hue,'e':hue*.16+np.array([8,5,16])*.7};T=[]
    for m in M:
        v=(np.array(m['v'])[:,:3]/1000+m['mid']-c)@A.T;f=np.array(m['f']).reshape(-1,3);p=v[f];n=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);k=n[:,2]>0
        for t in p[k]: T.append((t[:,2].mean(),t,m['name'][-1]))
    im=np.zeros((Z*2,Z*2,3),np.uint8);im[:]=(74,60,52);cv2.rectangle(im,(0,int(Z*1.2)),(2*Z,2*Z),(66,84,70),-1);T.sort(key=lambda t:t[0]);g=np.zeros_like(im);s=Z*.93/R*1.25
    for z,t,l in T:
        q=np.round(np.stack([Z+t[:,0]*s,Z-t[:,1]*s],1)*8).astype(np.int32);cv2.fillConvexPoly(im,q,col[l][::-1].tolist(),cv2.LINE_8,3)
        cv2.fillConvexPoly(g,q,(col[l][::-1] if l!='e' else np.zeros(3)).tolist(),cv2.LINE_8,3)
    im=im.astype(float)+cv2.GaussianBlur(g.astype(float),(0,0),18)*.55;return cv2.resize(np.clip(im,0,255).astype(np.uint8),(Z,Z),interpolation=cv2.INTER_AREA)
rows=[]
for a in sys.argv[2:]:
    p=a.split(':');e=json.load(open(f'{OUT}/Vfx.{p[0]}.json'));h=p[1] if len(p)>1 else '8a4bff';hue=[int(h[i:i+2],16) for i in(0,2,4)];n=max(int(m['name'][:-1]) for m in e['meshes']);r=[cell(e,i+1,hue,float(p[2]) if len(p)>2 else .42) for i in range(n)]
    while len(r)<9: r.append(np.zeros_like(r[0]))
    r=np.concatenate(r,1);cv2.putText(r,p[0],(6,20),0,.6,(255,255,255),1,cv2.LINE_AA);rows.append(r)
cv2.imwrite(sys.argv[1],np.concatenate(rows,0))
