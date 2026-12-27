"""Turns a stiff figure into one that can move: knees, elbows, hips, two-part tails, wing tips, spines, and loose hair,
ears, cloth and flames on joints of their own. Names tell the game how each one moves (Client/Alive.luau):
 Shin*, Fore*, Hip, *Tip, Spine_n, and loose ones Kind_Where: Hair Ear Cloth Skirt Sleeve Plume Fea."""
from core import *
def _cut(p,at,n,o,fill=True,shrink=.17):
    """the part of p on the far side of a plane, with a rounded end that reaches o into the other part"""
    b=p.bm();at=Vector(at);n=Vector(n).normalized();g=lambda:list(b.verts)+list(b.edges)+list(b.faces)
    bmesh.ops.bisect_plane(b,geom=g(),plane_co=at,plane_no=n)
    bmesh.ops.bisect_plane(b,geom=g(),plane_co=at-n*o,plane_no=n,clear_inner=True)
    b.verts.ensure_lookup_table()
    if not b.verts: b.free();return None
    k=b.faces.layers.float['k'];old=set(b.faces)
    if fill:
        bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0)
        for f in b.faces:
            if f not in old: f[k]=.7
    ring=[v for v in b.verts if abs((v.co-at).dot(n))<1e-3];c=sum((v.co for v in ring),Vector())/max(1,len(ring))
    for v in b.verts:
        d=(v.co-at).dot(n)
        if d<-1e-3 and ring: q=v.co-c;q=q-n*q.dot(n);v.co-=q*shrink*min(1,-d/o)**1.4
    r=Piece.__new__(Piece);r.mat=p.mat;r.sharp=p.sharp;r.R=p.R;r.tag=p.tag;return r.back(b)
def split(f,j,new,at,n,o,parent=None,pivot=None,far=None):
    """cuts everything on joint j by a plane; what lies beyond hangs on a new joint"""
    at=np.array(at,float);n=np.array(n,float);n/=np.linalg.norm(n);f.joint(new,pivot if pivot is not None else at,parent or j);out=[];moved=0
    for q in f.P:
        if q['j']!=j: out.append(q);continue
        p=q['p'];d=(p.V-at)@n;root=(p.R-at)@n if p.R is not None and p.tag else None
        if root is not None: far_=root>0
        elif d.min()>-o*.6: far_=True
        elif d.max()<o*.6: far_=False
        else: far_=None
        if far_ is None:
            a,b=_cut(p,at,-n,o),_cut(p,at,n,o)
            if a is not None and len(a.F): out.append({**q,'p':a})
            if b is not None and len(b.F): out.append({**q,'p':b,'j':new});moved+=1
        else: out.append({**q,'j':new} if far_ else q);moved+=far_
    f.P=out
    if not moved: del f.J[new];return False
    for k,(p,u) in list(f.J.items()): # joints that sit beyond the cut follow it
        if u==j and k!=new and (np.array(p)-at)@n>0 and far!=False: f.J[k]=(p,new)
    return True
def limb(f,j,new,frac=.5,o=.30,name=None): # a bend half way down a limb
    P=[q['p'] for q in f.P if q['j']==j and q['p'].mat=='solid']
    if not P: return
    main=max(P,key=lambda p:len(p.F));piv=np.array(f.J[j][0]);d=np.linalg.norm(main.V-piv,axis=1);end=main.V[d>np.quantile(d,.93)].mean(0);ax=end-piv;L=np.linalg.norm(ax)
    if L<1.1: return
    n=ax/L;t=(main.V-piv)@n;near=main.V[abs(t-L*frac)<L*.12];mid=near.mean(0) if len(near) else piv+n*L*frac;r=np.linalg.norm(near-mid,axis=1).mean() if len(near) else .3
    split(f,j,new,mid,n,max(.12,r*o*2),pivot=mid)
def spine(f,s,n): # a snake: one joint per stretch of its back
    c,r,sides,j=s['c'],s['r'],s['sides'],s['joint'];m=len(c)-1;cut=[round(m*k/n) for k in range(n+1)];pre=s.get('name','Spine');names=[]
    for k in range(n): nm=f'{pre}_{k+1}';f.joint(nm,c[cut[k]],names[-1] if names else j);names.append(nm)
    out=[]
    for q in f.P:
        if q['j']!=j: out.append(q);continue
        p=q['p']
        if p is s['piece']: # rings -> one tube per stretch, each reaching a little into the next
            V=p.V;q0=len(V)//sides
            for k in range(n):
                a,b=cut[k],cut[k+1];rows=list(range(a,b+1));vs=[];C=[]
                pre_=[] if k==0 else [a-.9];post=[] if k==n-1 else [b+.9]
                for i in pre_+rows+post:
                    i0=int(math.floor(i));t=i-i0;R=V[i0*sides:(i0+1)*sides]*(1-t)+(V[(i0+1)*sides:(i0+2)*sides]*t if t else 0);cc=p.C[i0*sides:(i0+1)*sides]
                    if t: R=R.mean(0)+(R-R.mean(0))*.86
                    vs.append(R);C.append(cc)
                N=len(vs);F=[];K=[]
                for i in range(N-1):
                    src=min(m-1,max(0,(pre_+rows+post)[i].__floor__() if hasattr((pre_+rows+post)[i],'__floor__') else int((pre_+rows+post)[i])))
                    for w in range(sides): F.append((i*sides+w,i*sides+(w+1)%sides,(i+1)*sides+(w+1)%sides,(i+1)*sides+w));K.append(p.K[src*sides+w])
                F+=[tuple(range(sides-1,-1,-1)),tuple((N-1)*sides+w for w in range(sides))];K+=[.8,.8]
                x=Piece(np.vstack(vs),F,sharp=p.sharp);x.C=np.vstack(C);x.K=np.array(K);out.append({**q,'p':x,'j':names[k]})
        else:
            m_=p.R if p.R is not None else (p.V.min(0)+p.V.max(0))/2;i=np.linalg.norm(c-m_,axis=1).argmin();k=next(k for k in range(n) if i<=cut[k+1]);out.append({**q,'j':names[k]})
    f.P=out
    for k,(p,u) in list(f.J.items()):
        if u==j and k not in names and not k.startswith(('Neck','Spine')) and np.linalg.norm(c-np.array(p),axis=1).min()<=min(np.linalg.norm(t['c']-np.array(p),axis=1).min() for t in f.spines)+1e-6: i=np.linalg.norm(c-np.array(p),axis=1).argmin();f.J[k]=(p,names[next(w for w in range(n) if i<=cut[w+1])])
KIND=dict(hair='Hair',tuft='Hair',ear='Ear',cloth='Cloth',skirt='Skirt',sleeve='Sleeve',flame='Plume',feather='Fea')
def loose(f,least=.95):
    """hair, ears, cloth and flames: neighbours share a joint"""
    G={}
    for q in f.P:
        p=q['p'];j=q['j'];k=KIND.get(p.tag)
        if not k or p.R is None or j.startswith(('Wing','Tail','Leg','Shin','Hand')) or j.startswith(('Arm','Fore')) and k not in('Sleeve','Plume'): continue
        L=np.linalg.norm(p.V-p.R,axis=1).max()
        if L<least*(1 if k!='Ear' else .6) or k=='Hair' and not j.startswith('Head') and L<2.3: continue
        c=np.array(f.J[j][0]);d=p.R-c;tip=p.V[np.linalg.norm(p.V-p.R,axis=1).argmax()]-c;x=d[0]*.6+tip[0]*.4;w=.42 if k!='Skirt' else .9
        side='M' if abs(x)<w and k not in('Ear',) else ('R' if x>0 else 'L')
        if k=='Skirt' or k=='Cloth': side=side if side!='M' else ('F' if d[2]<0 else 'B')
        elif j.startswith('Head') and side=='M': side='F' if d[2]<-.75 else 'M'
        if k=='Plume' and (j.startswith(('Spine','Neck','Hip')) or j.startswith('Head') and len(getattr(f,'spines',[]))>1): side='M'
        G.setdefault((j,k,side),[]).append(q)
    names={}
    for (j,k,side),qs in sorted(G.items(),key=lambda e:str(e[0])):
        base=f'{k}_{side}';nm=base if base not in names else f'{base}{j.replace("_","")}';names[nm]=1;R=np.array([q['p'].R for q in qs]);f.joint(nm,R.mean(0),j)
        for q in qs: q['j']=nm
def rig(f):
    """everything a figure needs to look alive; call after bake()"""
    J=f.J;kind=getattr(f,'folder','Guardians')
    if kind in('Ult','Scrolls'): return f
    for k,s in enumerate(getattr(f,'spines',[])):
        if len(f.spines)>1: s['name']='Neck'+chr(65+k)
        L=np.linalg.norm(np.diff(s['c'],axis=0),axis=1).sum();spine(f,s,getattr(f,'joints_per_spine',None) or (3 if len(f.spines)>1 else max(4,min(9,round(L/2.6)))))
    if 'LegFR' in J: # four legs: hips, knees
        z=(J['LegFR'][0][2]+J['LegBR'][0][2])/2+.15;y=J['LegBR'][0][1];b=J['Body'][0]
        split(f,'Body','Hip',(b[0],y,z),(0,0,1),.42,pivot=(0,y,z),far=None)
        for k in('LegBR','LegBL'):
            if 'Hip' in J: J[k]=(J[k][0],'Hip')
        for q in('FR','FL','BR','BL'): limb(f,'Leg'+q,'Shin'+q,.52)
    elif 'LegBR' in J and J['LegBR'][0][1]>2.4 and kind!='Guardians':
        for q in('BR','BL'): limb(f,'Leg'+q,'Shin'+q,.5)
    for s in 'RL':
        if 'Arm'+s in J and 'Fore'+s not in J: limb(f,'Arm'+s,'Fore'+s,.5)
        w='Wing'+s
        if w in J: # the outer half of a wing lags behind the inner one
            V=np.vstack([q['p'].V for q in f.P if q['j']==w]);x0=J[w][0][0];far=(V[:,0]-x0)*(1 if s=='R' else -1);X=far.max();sg=1 if s=='R' else -1;k=V[abs(far-X*.46)<X*.08];top=k[k[:,1]>np.quantile(k[:,1],.8)].mean(0)
            split(f,w,w+'Tip',(x0+sg*X*.46,top[1],top[2]),(sg,.25,0),X*.05,pivot=(x0+sg*X*.46,top[1],top[2]))
    for t in [k for k in J if re_tail(k)]:
        V=[q['p'] for q in f.P if q['j']==t]
        if not V: continue
        main=max(V,key=lambda p:np.ptp(p.V,axis=0).max()*len(p.F)**.3);piv=np.array(J[t][0]);d=np.linalg.norm(np.vstack([p.V for p in V])-piv,axis=1);L=d.max()
        if L<2.2: continue
        for p in [main]:
            r=np.linalg.norm(p.V-piv,axis=1);near=p.V[abs(r-L*.42)<L*.09];fr=p.V[abs(r-L*.62)<L*.12]
            if len(near)<4 or len(fr)<4: continue
            a=near.mean(0);n=fr.mean(0)-a;w=np.linalg.norm(near-a,axis=1).mean();split(f,t,t+'Tip',a,n,max(.12,w*.42),pivot=a)
    loose(f);return f
def sway(f): return f # the world kit names its own moving parts (Sway, Swirl, Lamp1, Bell, Orb1 ...)
def re_tail(k): return k.startswith('Tail') and not k.endswith('Tip')

def posed(f,A):
    """a copy of the figure with its joints turned, as the game does it: A = {joint:(x,y,z) degrees}"""
    g=Figure(f.name,f.height);g.J=dict(f.J);M={}
    def m(j):
        if j is None or j not in f.J: return np.eye(3),np.zeros(3)
        if j not in M:
            p,u=f.J[j];R,t=m(u);p=np.array(p);q=R@p+t;a=R@rotm(*A.get(j,(0,0,0)));M[j]=(a,q-a@p)
        return M[j]
    for q in f.P: R,t=m(q['j']);p=q['p'].copy();p.V=p.V@R.T+t;g.P.append({**q,'p':p})
    return g
