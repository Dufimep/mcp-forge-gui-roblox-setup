"""The painted pieces onto two sheets of 1024, and where each one lies -> Shared/Icons.luau (between the marks)"""
import cv2,numpy as np,re,os,json
S='/tmp/claude-0/s/451803826324/scratchpad';U=S+'/ui/';H='/home/user/guardian-rising/'
# piece: sheet, x, y, slice (left, top, right, bottom; none: drawn as it is), size of its corners in the game, how far it reaches out
P=dict(window=(1,0,0,(204,204,204,204),.5,22),slot=(1,562,0,(34,34,34,34),.5,3),pick=(1,692,0,(66,66,66,66),.5,10),panel=(1,854,0,(34,34,34,34),.55,4),
 face=(1,562,164,(42,42,42,42),.5,0),rim=(1,562,262,(42,42,42,42),.5,0),tab=(1,804,164,(37,35,37,35),.5,0),close=(1,804,262,None,.5,0),tag=(1,918,262,None,.5,0),foot=(1,562,376,None,.5,0),track=(1,864,376,(24,22,24,22),.5,2),
 blade=(1,0,562,None,.5,0),crest=(1,0,804,None,.5,0),rule=(1,522,804,None,.5,0),
 back=(2,0,0,None,1,0),aura=(2,0,634,None,1,0),ring=(2,390,634,None,.5,0))
A={1:np.zeros((1024,1024,4),np.uint8),2:np.zeros((1024,1024,4),np.uint8)};used={1:np.zeros((1024,1024),bool),2:np.zeros((1024,1024),bool)};L=[]
for n,(s,x,y,sl,k,out) in P.items():
    a=cv2.imread(U+n+'.png',-1);h,w=a.shape[:2];assert x+w<=1024 and y+h<=1024 and not used[s][y:y+h,x:x+w].any(),n;used[s][y:y+h,x:x+w]=True;A[s][y:y+h,x:x+w]=a
    L.append('\t%s = { s = "carved%d", at = Vector2.new(%d, %d), size = Vector2.new(%d, %d), k = %g, out = %g%s },'%(n,s,x,y,w,h,k,out,', cut = Rect.new(%d, %d, %d, %d)'%(sl[0],sl[1],w-sl[2],h-sl[3]) if sl else ''))
ids=json.load(open(S+'/view/spr/ids.json'))
for s in(1,2):
    # colour under the clear pixels, or a light seam shows when the picture is drawn small
    a=A[s].astype(np.float32);k=(a[...,3:]>8).astype(np.float32);c=cv2.blur(a[...,:3]*k,(9,9));w=cv2.blur(k[...,0],(9,9))[...,None];a[...,:3]=np.where(k>0,a[...,:3],c/np.maximum(w,1e-3));A[s]=np.clip(a,0,255).astype(np.uint8)
    cv2.imwrite(U+f'carved{s}.png',A[s]);cv2.imwrite(S+f'/view/spr/vfx_carved{s}.png',A[s]);ids[str(9400000202+s)]=f'carved{s}'
json.dump(ids,open(S+'/view/spr/ids.json','w'))
f=H+'src/ReplicatedStorage/Shared/Icons.luau';t=open(f).read();a,b='-- [carved]\n','-- [/carved]\n'
body=a+'''-- Frames, buttons and tiles: night lacquer, clouds, champagne gold and jade, drawn for this game (tools/forge/ui/soft.py). Two sheets.
-- cut: what may stretch (nine slices); k: the size its corners are drawn in; out: how far it reaches over the edge of its frame
Icons.Sheets.carved1, Icons.Sheets.carved2 = Icons.Sheets.carved1 or id("9400000203"), Icons.Sheets.carved2 or id("9400000204")
Icons.Carved = {
'''+'\n'.join(L)+'\n}\n'+b
t=t[:t.index(a)]+body+t[t.index(b)+len(b):] if a in t else t.replace('\nreturn Icons',body+'\nreturn Icons');open(f,'w').write(t);print('ok')
