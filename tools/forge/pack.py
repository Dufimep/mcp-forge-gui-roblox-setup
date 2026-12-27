"""out/*.json + manifest.json -> src/ServerStorage/Tools/ModelData.luau (what the game needs) and view/mesh/<id>.json (offline pictures)"""
import json,glob,os,sys
S='/tmp/claude-0/s/451803826324/scratchpad';H='/home/user/guardian-rising/';M=json.load(open(H+'tools/forge/manifest.json'));V=S+'/view/mesh';os.makedirs(V,exist_ok=True)
LATE='--final' in sys.argv # what a figure looks like until its own meshes are uploaded: another figure, in its colours
STAND={'Enemies':dict(yeti='statue',frostowl='kappa',crab='tanuki',jelly='lantern',mummy='paperdoll',scarab='tanuki',myconid='umbrella',moth='wisp',automaton='statue',boiler='lantern',gargoyle='cloudmonk',knight='onigrunt',golem='statue',gecko='kappa',boneguard='onigrunt',specter='wisp',stareye='lantern',comet='wisp',shade='cloudmonk',maw='wisp',mammoth='matriarch',leviathan='centipede',pharaoh='sentinel',matron='mountain',furnace='sentinel',count='onichief',drake='matriarch',boneking='onichief',roc='stormtengu',voidking='sentinel'),
'Guardians':dict(reaper='tengu',fan='bloom',prism='celestial',crimson='asura',wyrm='kirin',chrono='solar',eclipse='celestial'),'Beasts':dict(tiger='wolf',starroc='phoenix',prismdrake='dragon'),'Scrolls':dict(abyss='storm',void='celestial'),
'Summons':dict(moonjelly='koi',pearlcrab='moss',goldscarab='moss',snowowl='hawk',sporeling='kodama',lunarmoth='crow',prismgecko='salamander',stareyeling='bat',crystalling='komainu',pocketvoid='bat',gearling='daruma',yetikin='panda',phantom='bat',stardancer='rabbit',drakeling='chick'),
'Kit':{k+n:k+o for k in('tree_','land_') for n,o in dict(frost='moon',abyss='storm',dune='celestial',fungal='moon',iron='ember',blood='ember',prism='moon',grave='storm',astral='celestial',void='moon').items()}}
R=lambda l,n=3:[round(x,n) for x in l];A=[];miss=0;nt=nv=0
for p in sorted(glob.glob(S+'/m3/out/*.json')):
    e=json.load(open(p));L=[]
    for m in e['meshes']:
        i=str(M.get(m['key']) or 'k'+m['key']);miss+=m['key'] not in M;d=dict(j=m['j'],m=m['m'],n=m['name'] or 'P',t=m['t'],p=R(m['mid']),s=[max(.001,x) for x in R(m['size'])],id=i)
        if m['m']!='solid' and m.get('col'): d['c']=R(m['col'])
        L.append(d);f=f'{V}/{i}.json';nt+=len(m['f'])//3;nv+=1
        if not os.path.exists(f): json.dump(dict(s=d['s'],v=m['v'],f=m['f']),open(f,'w'),separators=(',',':'))
    P={j['n']:j for j in e['joints']};Q=[]
    def put(j):
        if j['n'] in Q: return
        if j['u'] and j['u']!='Root': put(P[j['u']])
        Q.append(j['n'])
    for j in e['joints']: put(j)
    e['joints']=[P[n] for n in Q]
    A.append(dict(name=e['name'],folder=e['folder'],height=e['height'],joints=[dict(n=j['n'],p=R(j['p']),u=j['u'] or 'Root') for j in e['joints'] if j['n']!='Root'],meshes=L))
if '--have' in sys.argv: A=[a for a in A if not any(m['id'].startswith('k') for m in a['meshes']) or (a['folder'],a['name']) in {(k['folder'],k['name']) for k in json.load(open(H+'tools/forge/keep.json'))}];miss=0 # leaves out what is not uploaded: the game does without it
KEEP={(a['folder'],a['name']):a for a in json.load(open(H+'tools/forge/keep.json'))};A=[KEEP.get((a['folder'],a['name']),a) for a in A] # these stay as they were first sculpted
if LATE:
    ok={(a['folder'],a['name']):a for a in A if not any(m['id'].startswith('k') for m in a['meshes'])};late=[]
    for a in A:
        if (a['folder'],a['name']) in ok: continue
        b=ok[(a['folder'],STAND[a['folder']][a['name']])];a['joints'],a['meshes']=b['joints'],b['meshes'];late.append(a['name'])
    print('stand-ins for',len(late),*late[:8]);miss=0
nt0=0;B=[[]];z=0 # a script may not hold more than 200,000 characters: a new one is begun whenever one is full
for a in A:
    n=len(json.dumps(a,separators=(',',':')))+1
    if z+n>185000: B.append([]);z=0
    B[-1].append(a);z+=n
for q,b in enumerate(B):
    t=json.dumps(b,separators=(',',':'));assert ']==]' not in t and len(t)<195000,len(t);nt0+=len(t);N='ModelData'+(str(q+1) if q else '')
    open(H+f'src/ServerStorage/Tools/{N}.luau','w').write(f'-- ServerStorage.Tools.{N} (ModuleScript)\n-- Sculpted models: joints, meshes, sizes and mesh ids. Written by tools/forge/pack.py; read by Models.\nreturn [==['+t+']==]\n')
print('figures',len(A),'meshes',nv,'triangles',nt,'not uploaded yet',miss,'KB',nt0//1000)
if miss and '--final' in sys.argv: sys.exit('some meshes have no id yet')
