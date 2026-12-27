"""The interface's own icons, drawn the way an anime cel is: blocks of colour with cool shadows, ink lines of uneven weight.
The things themselves are modelled in tools/forge/icons3d.py; here they are only looked at (cel.js) and drawn over.
  cel.py geo         writes the shapes     cel.py ink   draws them from what cel.js saw and fills the sheet
  names behind it: only these"""
import sys,os,json
S='/tmp/claude-0/s/451803826324/scratchpad';D=S+'/cel/'
L="Guardians Awaken Bag Realms Techniques Beasts Summons Forge Quests Daily Gifts Summon Status Rebirth Party Store Settings Codes Crown Coin Pearl Chi Lock Check Star Duel Medal Season Sword Shield Wing Heart Home Fire Water Chest".split()
if sys.argv[1]=='geo':
    sys.path.insert(0,'/home/user/guardian-rising/tools/forge');A=sys.argv;sys.argv=['x','none'];import icons3d as I;from core import corners;import numpy as np
    own=dict(Status=I.ICON['Necklace'],Crown=I.ICON['Crown'],Wing=I.ICON['Speed'],Shield=I.ICON['Shield'],Sword=lambda:I.tilt(I.sword(I.rgb(190,214,250),I.GO,.42,2.9),-42),Summon=lambda:[I.star(4,1.5,.42,I.YE,.36,.26,.05),*[I.loft([(x,y,0),(x-.9,y-.75,0),(x-1.9,y-1.2,0)],[.2,.13,.02],c,sides=12) for x,y,c in((-.15,-.05,I.OR),(-.35,-.5,I.PK),(.2,-.45,I.VI))]])
    # two are the game's own figures: file, turn, tilt, the part of the height that is shown, tint of what is grey
    MODEL=dict(Beasts=('Ult.dragonhead',-27,-16,(0,1),(.28,.86,.66)),Summons=('Summons.koi',-58,-34,(0,1),None));GAIN=2.5
    def model(n):
        file,yaw,pitch,(lo,hi),tint=MODEL[n];P_,N_,C_,K_=[],[],[],[];a,b=np.radians(yaw),np.radians(pitch);A=np.array([[1,0,0],[0,np.cos(b),-np.sin(b)],[0,np.sin(b),np.cos(b)]])@np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]])
        for i,m in enumerate(json.load(open(S+'/m3/out/'+file+'.json'))['meshes']):
            v=np.array([x[:9] for x in m['v']],float);t=np.array(m['f']).reshape(-1);p=(v[:,:3]/1000+m['mid'])@A.T;q=v[:,3:6]@A.T;q/=np.linalg.norm(q,axis=1,keepdims=True)+1e-6;c=np.clip(v[:,6:9]/255,0,1)
            if m.get('col'): c=c*0+np.array(m['col'])/255 if max(m['col'])>1 else c*0+np.array(m['col'])
            if not tint: c=np.clip(c*GAIN,0,1)
            else:
                g=(c.max(1)-c.min(1)<.12)&(m['m']=='solid');c[g]=np.clip(c[g].mean(1,keepdims=True)*2.5,0,1)*np.array(tint)
                if m['m']!='solid': c=c*0+np.array([1,.84,.30])
            P_.append(p[t]);N_.append(q[t]);C_.append(c[t]);K_+=[(i+1)*2+(m['m']!='solid')]*len(t)
        P_=np.vstack(P_);l,h=P_.min(0),P_.max(0);P_=(P_-(l+h)/2)/max(h[0]-l[0],h[1]-l[1]);r=lambda x,k:[round(float(e),k) for e in np.vstack(x).ravel()] if isinstance(x,list) else [round(float(e),k) for e in x.ravel()]
        json.dump(dict(p=r(P_,4),n=r(N_,3),c=r(C_,3),k=K_),open(D+n+'.json','w'))
    if len(A)>2: # only these, into the list that is already there
        [model(n) for n in A[2:]];json.dump(A[2:],open(D+'list.json','w'));sys.exit()
    out=[]
    for n in L:
        if n in MODEL: model(n);out.append(n);continue
        if n in own: I.ICON[n]=own[n]
        f=I.posed(n);P_,N_,C_,K_=[],[],[],[]
        for i,q in enumerate(f.P):
            for v,nn,c in corners(q['p']): P_+=[round(float(x),4) for x in v];N_+=[round(float(x),3) for x in nn];C_+=[round(float(x),3) for x in c];K_.append((i+1)*2+(q['p'].mat!='solid'))
        json.dump(dict(p=P_,n=N_,c=C_,k=K_),open(D+n+'.json','w'));out.append(n)
    json.dump(out,open(D+'list.json','w'));print(len(out))
else:
    import numpy as np,cv2
    from scipy.ndimage import distance_transform_edt as edt
    R=np.random.default_rng(5);Q=1024
    def noise(s,k=1.): n=cv2.GaussianBlur(R.normal(size=(Q//4,Q//4)).astype(np.float32),(0,0),s/4);n=(n-n.mean())/n.std();return cv2.resize(n,(Q,Q),interpolation=cv2.INTER_CUBIC)*k
    st=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
    def draw(n):
        rd=lambda s:cv2.imread(f'{D}{n}_{s}.png').astype(np.float32)[...,::-1]/255
        c,nm,dp=rd('c'),rd('n')*2-1,rd('d');a=(dp[...,2]>.5).astype(np.float32);k=np.round(dp[...,0]*255)+0*a;glow=dp[...,2]>.9;dz=dp[...,1]
        nm/=np.linalg.norm(nm,axis=-1,keepdims=True)+1e-6;l=np.array([-.42,.68,.60]);l=l/np.linalg.norm(l);d=(nm*l).sum(-1)+noise(26,.045)+noise(7,.018)
        d=cv2.GaussianBlur(d,(0,0),2.2)
        mx,mn=c.max(-1),c.min(-1);sat=(mx-mn)/np.maximum(mx,1e-3);h=cv2.cvtColor(c,cv2.COLOR_RGB2HSV);metal=((h[...,0]>28)&(h[...,0]<52)&(sat>.45))|((sat<.32)&(mx<.93)&(mx>.35))
        h[...,1]=np.clip(h[...,1]*1.16,0,1);h[...,2]=np.clip(h[...,2]*1.06,0,1);c=cv2.cvtColor(h,cv2.COLOR_HSV2RGB)
        cool=np.array([.66,.52,.86]);sh=c*cool+np.array([.03,.0,.07]);deep=sh*np.array([.70,.62,.84])+np.array([.02,0,.06]);lit=1-(1-c)*np.array([.52,.60,.80])
        t=st(.10,.17,d)[...,None];o=sh*(1-t)+c*t;t=st(-.46,-.38,d)[...,None];o=deep*(1-t)+o*t;t=st(.82,.87,d)[...,None];o=o*(1-t)+lit*t
        hv=l+np.array([0,0,1]);hv/=np.linalg.norm(hv);s=(nm*hv).sum(-1)+noise(12,.004);g=np.where(metal,st(.955,.968,s),st(.982,.989,s))[...,None]*np.array([1,1,.96]);o=o*(1-g*.92)+g*.92
        # metal also throws back a band of sky from below
        b=(np.where(metal,st(.30,.36,-nm[...,1])*(1-st(.62,.68,-nm[...,1])),0)*.42)[...,None];o=o*(1-b)+np.array([.62,.86,1.])*b
        rim=(st(.62,.70,1-nm[...,2])*st(.05,.2,nm[...,0]-nm[...,1]*.4))[...,None]*.5;o=o*(1-rim)+(1-(1-c)*np.array([.75,.5,.25]))*rim
        o=np.where(glow[...,None],1-(1-c)*.35,o)
        # ink: between things, over folds, and round the whole, thicker on the side away from the light
        kk=cv2.morphologyEx(k,cv2.MORPH_GRADIENT,np.ones((3,3)))>0;fold=np.abs(cv2.Laplacian(cv2.GaussianBlur(dz,(0,0),1),cv2.CV_32F,ksize=3))>.035;nn=sum(cv2.morphologyEx(cv2.GaussianBlur(nm[...,i].astype(np.float32),(0,0),1.2),cv2.MORPH_GRADIENT,np.ones((3,3))) for i in range(3))>.62
        e=((kk|fold|nn)&(a>0)).astype(np.uint8);num,lab,sts,_=cv2.connectedComponentsWithStats(e,connectivity=8);e=np.isin(lab,[i for i in range(1,num) if sts[i,4]>90])
        w=3.4+noise(40,1.1);ln=1-st(w-1.2,w+1.2,edt(~e));inkc=np.minimum(sh*.42+np.array([.05,.02,.13]),.42);o=o*(1-ln[...,None]*.9)+inkc*ln[...,None]*.9
        g_=np.stack(np.gradient(cv2.GaussianBlur(a,(0,0),14)),-1);dirn=(g_[...,0]*.7+g_[...,1]*.5);dirn/=np.abs(dirn).max()+1e-6
        w=12+noise(44,2.0)-dirn*7;dist=edt(a<.5);al=1-st(w-1.3,w+1.3,dist);base=cv2.GaussianBlur((sh*a[...,None]).astype(np.float32),(0,0),14)/np.maximum(cv2.GaussianBlur(a,(0,0),14)[...,None],.05);ol=np.clip(base*.30+np.array([.07,.03,.17]),0,.4)
        A=np.maximum(al,a)[...,None];o=o*a[...,None]+ol*(1-a[...,None]);return np.dstack([np.clip(o,0,1)*A,A]).astype(np.float32)
    C=170;sheet=np.zeros((1024,1024,4),np.float32)
    if len(sys.argv)>2: sheet=cv2.imread('/home/user/guardian-rising/assets/sprites/vfx_cel.png',-1).astype(np.float32)[...,[2,1,0,3]]/255;sheet[...,:3]*=sheet[...,3:]
    for i,n in enumerate(L):
        if len(sys.argv)>2 and n not in sys.argv[2:]: continue
        f=draw(n);f=cv2.resize(f,(C,C),interpolation=cv2.INTER_AREA);y,x=i//6*C,i%6*C;sheet[y:y+C,x:x+C]=f
    rgb_=sheet[...,:3]/np.maximum(sheet[...,3:],1e-3);al=sheet[...,3]
    m=(al>.02).astype(np.uint8);bg=cv2.inpaint((np.clip(rgb_,0,1)*255).astype(np.uint8),1-m,4,cv2.INPAINT_TELEA) if 0 else (np.where(m[...,None]>0,rgb_,.15)*255).astype(np.uint8)
    out=np.dstack([bg[...,::-1],(al*255+.5).astype(np.uint8)]);cv2.imwrite(S+'/view/spr/vfx_cel.png',out);cv2.imwrite('/home/user/guardian-rising/assets/sprites/vfx_cel.png',out)
    b=np.zeros((1024,1024,3),np.float32)+np.array([.95,.72,.42])[None,None];cv2.imwrite(S+'/r3.png',((b*(1-al[...,None])+rgb_[...,::-1]*al[...,None])*255).astype(np.uint8));json.dump(L,open(D+'cells.json','w'))
