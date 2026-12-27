"""Two patches of painted grass, about 11 studs wide: blades (white to grey, so an island can tint them) and flowers. Written as
offline meshes and as the kit models meadow and blooms of the example (ModelData5); for the real game they go up like the other meshes."""
import json,math,random
S='/tmp/claude-0/s/451803826324/scratchpad/'
def blades(seed,n,r0,h0):
    rn=random.Random(seed);V=[];F=[]
    for i in range(n):
        clump=i//6;c=random.Random(seed*99+clump);a=c.uniform(0,6.283);r=r0*math.sqrt(c.random());x=math.cos(a)*r+rn.gauss(0,.42);z=math.sin(a)*r+rn.gauss(0,.42)
        q=rn.uniform(0,6.283);h=h0*rn.uniform(.55,1.25)*(1-.35*r/r0);w=rn.uniform(.17,.3);b=h*rn.uniform(.25,.65);dx,dz=math.cos(q),math.sin(q);sx,sz=-dz*w,dx*w;k=len(V);t=rn.uniform(.86,1.05)
        for px,py,pz,l in((x+sx,-.1,z+sz,.62),(x-sx,-.1,z-sz,.62),(x+sx*.8+dx*b*.3,h*.55,z+sz*.8+dz*b*.3,.84),(x-sx*.8+dx*b*.3,h*.55,z-sz*.8+dz*b*.3,.84),(x+dx*b,h,z+dz*b,1.0)): V.append((px,py,pz,dx*.25,.95,dz*.25,min(1,l*t),min(1,l*t),min(1,l*t)))
        for f in((0,1,2),(1,3,2),(2,3,4)): F+=[f,f[::-1]]  # seen from both sides
        F=F
    return V,[k+0 for k in range(0)],F
def field(seed,n,r0,h0): # indices per blade
    V,_,F=blades(seed,n,r0,h0);out=[]
    for i in range(n):
        for f in F[i*6:i*6+6]: out+=[i*5+j for j in f]
    return V,out
def blooms(seed,n,r0):
    rn=random.Random(seed);V=[];F=[]
    for i in range(n):
        a=rn.uniform(0,6.283);r=r0*math.sqrt(rn.random());x,z=math.cos(a)*r,math.sin(a)*r;h=rn.uniform(1.1,2.0);q=rn.uniform(.34,.55);t=rn.uniform(0,6);k=len(V);tx,tz=rn.uniform(-.3,.3),rn.uniform(-.3,.3)
        V.append((x,h-.05,z,0,1,0,1,.86,.45))
        for j in range(10):
            e=t+j*math.pi/5;d=q*(1 if j%2==0 else .42);px,pz=math.cos(e)*d,math.sin(e)*d;V.append((x+px,h+.06+px*tx+pz*tz,z+pz,0,1,0,1,1,1) if j%2==0 else (x+px,h+px*tx+pz*tz,z+pz,0,1,0,.8,.76,.84))
        for j in range(10): b=(k,k+1+j,k+1+(j+1)%10);F+=[*b,*b[::-1]]
    return V,F
def put(name,V,F):
    lo=[min(v[i] for v in V) for i in range(3)];hi=[max(v[i] for v in V) for i in range(3)];m=[(a+b)/2 for a,b in zip(lo,hi)];s=[round(b-a,3) for a,b in zip(lo,hi)]
    json.dump(dict(s=s,v=[[round((v[i]-m[i])*1000) for i in range(3)]+[round(x*100) for x in v[3:6]]+[round(x*100) for x in v[6:]] for v in V],f=F),open(S+f'view/mesh/{name}.json','w'),separators=(',',':'));print(name,len(F)//3,'triangles')
    return dict(j='Body',m='solid',n='Blade' if 'grass' in name else 'Bloom',t=0,p=[round(x,3) for x in m],s=s,id=name)
G=put('localgrass',*field(3,120,6.0,2.1));B=put('localbloom',*blooms(5,12,5.2))
J=[dict(n='Body',p=[0,0,0],u='Root')];A=[dict(name='meadow',folder='Kit',height=2,joints=J,meshes=[G]),dict(name='blooms',folder='Kit',height=2,joints=J,meshes=[B])]
open('/home/user/guardian-rising/src/ServerStorage/Tools/ModelData5.luau','w').write('-- ServerStorage.Tools.ModelData5 (ModuleScript)\n-- Made by tools/ui48/w/meadow.py: grass and flowers\nreturn [==['+json.dumps(A,separators=(',',':'))+']==]\n')
