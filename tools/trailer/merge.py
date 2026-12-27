# two recordings face to face: merge.py out A B distance
import json,sys
o,a,b,D=sys.argv[1],*sys.argv[2:4],float(sys.argv[4]);A=json.load(open('rec/%s.json'%a));B=json.load(open('rec/%s.json'%b));cx,cz=A['frames'][0]['me'][0],A['frames'][0]['me'][2]+D/2
L=lambda x:x if isinstance(x,list) else []
P=lambda p:[2*cx-p[0],p[1],2*cz-p[2]]
def C(c): return P(c[:3])+[-c[3],-c[4],-c[5],c[6],c[7],c[8],-c[9],-c[10],-c[11]]
def mine(F): return [p for p in L(F['who']) if p.get('n')]
n=min(len(A['frames']),len(B['frames']))
for i in range(n):
    F,G=A['frames'][i],B['frames'][i]
    F['who']=mine(F)+[dict(p,c=C(p['c']),w=2) for p in mine(G)];F['parts']=L(F['parts'])+[dict(p,c=C(p['c'])) for p in L(G['parts'])]
    F['guis']=L(F['guis'])+[dict(g,c=C(g['c'])) for g in L(G['guis'])];F['lights']=L(F['lights'])+[dict(l,p=P(l['p'])) for l in L(G['lights'])]
    F['beams']=L(F['beams'])+[dict(x,a=P(x['a']),b=P(x['b'])) for x in L(G['beams'])];F['trails']=L(F['trails'])+[dict(x,pts=[[t,P(p)] for t,p in x['pts']]) for x in L(G['trails'])]
A['frames']=A['frames'][:n];A['emits']=L(A['emits'])+[dict(e,p=P(e['p']),c=C(e['c'])) for e in L(B['emits'])];json.dump(A,open('rec/%s.json'%o,'w'));print(o,n)
