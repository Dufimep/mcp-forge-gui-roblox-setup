"""The pieces of ember.py onto two sheets, the lettering onto a third, and where everything lies -> Shared/Icons.luau"""
import cv2,numpy as np,re,json,sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter
S='/tmp/claude-0/s/451803826324/scratchpad';U=S+'/ui/';H='/home/user/guardian-rising/'
# piece: sheet, x, y, slice, size of its corners in the game, how far it reaches out
P=dict(window=(1,0,0,(204,204,204,204),.5,22),slot=(1,562,0,(34,34,34,34),.42,1),pick=(1,692,0,(50,50,50,50),.42,5),panel=(1,854,0,(34,34,34,34),.55,2),
 face=(1,562,164,(90,30,90,20),.5,0),rim=(1,562,262,(90,30,90,20),.5,0),tab=(1,804,164,(70,30,70,14),.5,0),close=(1,804,262,None,.5,0),tag=(1,918,262,None,.5,0),track=(1,864,376,(40,16,60,14),.5,1),
 blade=(1,0,562,None,.5,0),dash=(1,0,804,None,.5,0),rule=(1,0,830,None,.5,0),
 back=(2,0,0,None,1,0),aura=(2,0,634,None,1,0),ring=(2,390,634,None,.5,0),bloom=(2,608,634,None,1,0),spark=(2,864,634,None,1,0),mote=(2,866,796,None,1,0),line=(2,390,852,None,1,0))
A={1:np.zeros((1024,1024,4),np.uint8),2:np.zeros((1024,1024,4),np.uint8)};used={k:np.zeros((1024,1024),bool) for k in A};L=[]
for n,(s,x,y,sl,k,out) in P.items():
    a=cv2.imread(U+n+'.png',-1);h,w=a.shape[:2];assert x+w<=1024 and y+h<=1024 and not used[s][y:y+h,x:x+w].any(),n;used[s][y:y+h,x:x+w]=True;A[s][y:y+h,x:x+w]=a
    L.append('\t%s = { s = "carved%d", at = Vector2.new(%d, %d), size = Vector2.new(%d, %d), k = %g, out = %g%s },'%(n,s,x,y,w,h,k,out,', cut = Rect.new(%d, %d, %d, %d)'%(sl[0],sl[1],w-sl[2],h-sl[3]) if sl else ''))
# lettering: the names of the windows and a few big words, cut in stone, lit in gold
WORDS=['Admin','Duel','Menu','Guardians','Awaken','Beasts','Realms','Rebirth','Titles','Summons','Scroll','Spirit Fuser','Quests','Daily Rewards','Free Gifts','Codes','Settings','Welcome Back!','Techniques','Eye Shrine','Status','Season','Store','Spirit Gate','Pearl Shop','Forging Place','Party','Trade','Objectives','Rewards','Recipes','Equipment']
BIG=['Claimed','Forged','Traded','Victory','Defeated','Awakened','Unlocked']
def word(t,big):
    K=2;a,b=(58*K,47*K) if big else (40*K,31*K);fa,fb=[ImageFont.truetype(U+'../view/fonts/Cinzel.ttf',s) for s in(a,b)]
    for f in(fa,fb): f.set_variation_by_axes([700 if not big else 600])
    tr=(9 if big else 1.2)*K;x=0;G=[]
    for w in t.upper().split(' '):
        for i,c in enumerate(w): f=fa if i==0 else fb;G.append((c,f,x));x+=f.getlength(c)+tr
        x+=fb.size*.30
    W=int(x-fb.size*.30-tr);m=(20 if big else 11)*K;hh=int(a*.98)+2*m;im=Image.new('L',(W+2*m,hh),0);d=ImageDraw.Draw(im);base=m+int(a*.84)
    for c,f,cx in G: d.text((m+cx,base),c,font=f,fill=255,anchor='ls')
    k=np.asarray(im,np.float32)/255;y=np.linspace(0,1,hh)[:,None,None];top=m/hh;v=np.clip((y-top)/(1-2*top),0,1);col=np.array([255,253,246.])*(1-v)+np.array([226,190,122.])*v
    s=(9 if big else 5)*K;g=cv2.GaussianBlur(k,(0,0),s);g2=cv2.GaussianBlur(k,(0,0),s*.35);sh=cv2.GaussianBlur(np.roll(k,2*K,0),(0,0),2*K)
    al=np.clip(g*.62+g2*.30,0,.62);c=np.broadcast_to(np.array([226,164,64.]),(*k.shape,3)).copy();a0=np.clip(sh*.5,0,1);out_a=al+a0*(1-al)*.6;c=c*(al/np.maximum(out_a,1e-3))[...,None];out_a=np.clip(out_a,0,1)
    aa=k+out_a*(1-k);cc=(col*k[...,None]+c*(out_a*(1-k))[...,None])/np.maximum(aa,1e-3)[...,None];r=np.dstack([cc,aa*255]);pm=r.copy();pm[...,:3]*=r[...,3:]/255;pm=cv2.resize(pm.astype(np.float32),(pm.shape[1]//K,pm.shape[0]//K),interpolation=cv2.INTER_AREA);pm[...,:3]/=np.maximum(pm[...,3:],1)/255;return np.clip(pm,0,255).astype(np.uint8)
T=np.zeros((1024,1024,4),np.uint8);x=y=row=0;WL=[]
for t,big in[(t,True) for t in BIG]+[(t,False) for t in WORDS]:
    a=word(t,big);h,w=a.shape[:2]
    if x+w>1024 or (WL and row and h<row*.8 and x): x,y,row=(0,y+row+2,0) if x+w>1024 else (x,y,row)
    assert y+h<=1024,t;T[y:y+h,x:x+w]=a;WL.append('\t["%s"] = { Vector2.new(%d, %d), Vector2.new(%d, %d) },'%(t,x,y,w,h));x+=w+2;row=max(row,h)
A['w']=cv2.cvtColor(T,cv2.COLOR_RGBA2BGRA);print('lettering down to',y+row)
ids=json.load(open(S+'/view/spr/ids.json'))
for s,name,num in((1,'carved1',115673488280970),(2,'carved2',95379843731412),('w','words',123050243625770)): # colour under the clear pixels, or a seam shows when it is drawn small
    a=A[s].astype(np.float32);k=(a[...,3:]>6).astype(np.float32);c=cv2.blur(a[...,:3]*k,(9,9));w=cv2.blur(k[...,0],(9,9))[...,None];a[...,:3]=np.where(k>0,a[...,:3],c/np.maximum(w,1e-3));a=np.clip(a,0,255).astype(np.uint8);cv2.imwrite(U+name+'_v2.png',a);cv2.imwrite(S+f'/view/spr/vfx_{name}.png',a);ids[str(num)]=name
json.dump(ids,open(S+'/view/spr/ids.json','w'))
f=H+'src/ReplicatedStorage/Shared/Icons.luau';t=open(f).read();a,b='-- [carved]\n','-- [/carved]\n'
body=a+'''-- The parts of the interface, near-black glass with hairlines of gold light (tools/forge/ui/ember.py), and its lettering.
-- cut: what may stretch (nine slices); k: the size its corners are drawn in; out: how far it reaches over the edge of its frame
Icons.Sheets.carved1, Icons.Sheets.carved2, Icons.Sheets.words = id("115673488280970"), id("95379843731412"), id("123050243625770")
Icons.Carved = {
'''+'\n'.join(L)+'\n}\n-- words as pictures: where, how large (drawn at twice the size they have in a window)\nIcons.Words = {\n'+'\n'.join(WL)+'\n}\n'+b
t=t[:t.index(a)]+body+t[t.index(b)+len(b):];open(f,'w').write(t);print('ok',len(WL))
