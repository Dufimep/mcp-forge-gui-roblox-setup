"""Every sound the game asks for has a mix in Shared/Sounds.luau, every mix uses recordings that exist, and no recording is left over."""
import re,glob
R='/home/user/guardian-rising/src/'; B=open(R+'ReplicatedStorage/Shared/Sounds.luau').read()
lib=set(re.findall(r'(\w+) = \{ (?:\d+|"[^"]+"), [\d.]+ \}',B[:B.index('local Fx')])); used=set(re.findall(r'\{ "(\w+)", [\d.]+, [\d.]+',B))
fx=set(re.findall(r'^\t(\w+) = \{ \{ "',B,re.M)); body=B[B.index('local STRIKES'):B.index('local BEASTS')]; G=re.findall(r'^\t(\w+) = \{ \{ \{',body,re.M)
beasts=re.findall(r'^\t(\w+) = \{$',B[B.index('local BEASTS'):],re.M); touch=set(re.findall(r'(\w+) = \{ "\w+", ',B[B.index('local TOUCH'):B.index('S.Fx = Fx')]))
have=fx|{p+g for g in G for p in('st_','fin_')}|{f'bs_{b}_{m}' for b in beasts for m in('up','M1','E','Q')}|{'touch_'+t for t in touch}
C=open(R+'ReplicatedStorage/Shared/Config.luau').read(); want={}
for f in glob.glob(R+'**/*.luau',recursive=True):
    t=open(f).read()
    for n in re.findall(r'(?:Sound\.Play|x\.sound)\("(\w+)"',t)+re.findall(r'U\.sound\((?:\{[^}]*\}|[\w.]+), "(\w+)"',t): want.setdefault(n,f.split('/')[-1])
for p in('cast_','st_','fin_','bs_','touch_'): want.pop(p,None)
T=open(R+'ReplicatedStorage/Shared/Techniques.luau').read()
for i,e in re.findall(r'id = "(\w+)", name = "[^"]+", desc = "[^"]*", element = "(\w+)"',T): want[i]='tech'; want['cast_'+e]='element'
for g in re.findall(r'\{ id = "(\w+)", name = "[^"]+", rarity',C): want['st_'+g]=want['fin_'+g]='guardian'
for b in re.findall(r'\{ id = "(\w+)", name = "[^"]+", mult = [\d.]+, (?:cost|relics)',C):
    for m in('up','M1','E','Q'): want[f'bs_{b}_{m}']='beast'
for t in re.findall(r'fx = "(\w+)"',C): want['touch_'+t]='touch'
print('asked for',len(want),'| mixes',len(have),'| missing:',sorted(set(want)-have),'| never asked for:',sorted(n for n in have-set(want) if not re.search(r'_[234]$',n)))
print('recordings',len(lib),'| unknown:',sorted(used-lib),'| never used:',sorted(lib-used))
