import sys;sys.path.insert(0,'.')
import soft,view,guardians,beasts,folk,math
def get(i): f=guardians.build(i) if i in guardians.ALL else (beasts.ALL.get(i) or folk.ALL[i])();f.bake();return soft.rig(f)
S=lambda f,k:{j:v for j in f.J for a,v in k.items() if j==a or (a.endswith('*') and j.startswith(a[:-1]))}
out=[]
for i in sys.argv[2].split(','):
    f=get(i);A={}
    for j in f.J:
        if j.startswith('Spine') or j.startswith('Neck'): n=int(j.split('_')[1]);A[j]=(6*math.sin(n*1.1),9*math.sin(n*.9+1),0)
    A.update(S(f,{'LegFR':(38,0,0),'ShinFR':(-46,0,0),'LegFL':(-30,0,0),'ShinFL':(-10,0,0),'LegBR':(-34,0,0),'ShinBR':(38,0,0),'LegBL':(30,0,0),'ShinBL':(12,0,0),'Hip':(-7,0,0),'Tail*':(-14,16,0),'WingR':(0,0,-28),'WingL':(0,0,28),'WingRTip':(0,0,-30),'WingLTip':(0,0,30),'Jaw':(-26,0,0),'Ear*':(-24,0,0),'Hair*':(-18,0,8),'Plume*':(-16,0,0),'Cloth*':(-20,0,0),'Skirt_F':(14,0,0),'Skirt_B':(-18,0,0),'Skirt_R':(0,0,12),'Skirt_L':(0,0,-12),'Sleeve*':(-16,0,0),'Fea*':(-14,0,0)}))
    if 'Hand' in f.J: A.update(ArmR=(96,-40,0),ForeR=(14,0,0),Hand=(-150,0,0),ArmL=(40,0,-24),ForeL=(66,0,0),Body=(-8,-18,0),Head=(0,14,0))
    elif 'ArmR' in f.J: A.update(ArmR=(70,0,10),ForeR=(50,0,0),ArmL=(-30,0,-20),ForeL=(40,0,0))
    out+=[f,soft.posed(f,A)]
view.shot(out,sys.argv[1],angles=(int(sys.argv[3]) if len(sys.argv)>3 else 34,),size=(420,400),samples=10,cols=4)
