# Cross-check names between files: module members, service calls, Fx kinds, Request actions, icons, attributes.
import re,pathlib,collections
R=pathlib.Path('/home/user/guardian-rising/src'); F={p.stem:p for p in R.rglob('*.luau')}
T={k:re.sub(r'--[^\n]*','',p.read_text()) for k,p in F.items()}
defs=collections.defaultdict(set)
for k,t in T.items():
    # requires: local X = require(... .Name)
    for var,mod in re.findall(r'local (\w+) = require\([^)\n]*?[.:(](?:WaitForChild\(")?(\w+)"?\)*',t):
        if mod in T:
            for m in re.findall(r'\b(?:function )?%s[.:](\w+)\s*(?:=[^=]|\()'%re.escape(var),t):
                pass
    m=re.findall(r'^return (\w+)\s*$',t,re.M); own=m[-1] if m else None
    if own:
        for a in re.findall(r'(?:function )%s[.:](\w+)'%own,t): defs[k].add(a)
        for a in re.findall(r'\b%s\.(\w+)\s*='%own,t): defs[k].add(a)
        for l in re.findall(r'^\s*(%s\.\w+(?:\s*,\s*%s\.\w+)*)\s*='%(own,own),t,re.M): defs[k]|=set(re.findall(r'\.(\w+)',l))
        tb=re.search(r'local %s = \{(.*?)\n?\}'%own,t,re.S)
        if tb: defs[k]|=set(re.findall(r'(\w+)\s*=',tb.group(1)))
# members added from outside
use=collections.defaultdict(list)
for k,t in T.items():
    for var,mod in re.findall(r'local (\w+) = require\([^\n]*?(\w+)"?\)+(?::Clone\(\))?\)*\s*$',t,re.M):
        if mod in T:
            defs[mod]|=set(re.findall(r'function %s[.:](\w+)'%var,t))|set(re.findall(r'\b%s\.(\w+)\s*=[^=]'%var,t))
            for m in re.finditer(r'(?<![\w.])%s[.:](\w+)'%var,t): use[mod].append((m.group(1),k,t[:m.start()].count('\n')+1))
bad=0
for mod,l in use.items():
    seen=set()
    for name,k,ln in l:
        if name not in defs[mod] and (name,k) not in seen: seen.add((name,k)); print('MISSING %s.%s used in %s:%d'%(mod,name,k,ln)); bad+=1
# services
names=dict(re.findall(r'(\w+)\s*=\s*require\([^\n]*?(\w+Service|HitKit)\b',T['Main']))
if not names: names={m[:-7]:m for m in T if m.endswith('Service')}; names['Hit']='HitKit'
print('services',names)
for k,t in T.items():
    seen=set()
    for m in re.finditer(r'(?<!\w)S\.(\w+)[.:](\w+)',t):
        a,b=m.groups()
        if a=='Session': continue
        mod=names.get(a)
        if not mod: 
            if a not in seen: seen.add(a); print('NO SERVICE S.%s in %s'%(a,k))
        elif b not in defs[mod] and (a,b) not in seen: seen.add((a,b)); print('MISSING S.%s.%s used in %s:%d'%(a,b,k,t[:m.start()].count('\n')+1))
srv=' '.join(t for k,t in T.items() if 'ServerScriptService' in str(F[k])); cl=' '.join(t for k,t in T.items() if 'StarterPlayer' in str(F[k]))
fx=set(re.findall(r'Fx(?:All|Near|Around)?\(\s*(?:[\w.]+,\s*)*"(\w+)"',srv))|set(re.findall(r'(?:FireClient|FireAllClients)\([^"\n]*"(\w+)"',srv))
on=set(re.findall(r'On\("Fx:(\w+)"',cl))
print('Fx sent, no literal handler:',sorted(fx-on)); print('Fx handled, never sent literally:',sorted(on-fx))
req=set(re.findall(r'Request\("(\w+)"',cl)); hand=set(re.findall(r'\b(?:H|Handlers|handlers)\.(\w+)',T['Main']))|set(re.findall(r'^\s*(\w+)\s*=\s*function\(player',T['Main'],re.M))
print('Requests without handler:',sorted(req-hand)); print('Handlers never requested:',sorted(hand-req))
emit=set(re.findall(r'State\.Emit\("(\w+)"',cl)); lis=set(re.findall(r'State\.On\("(\w+)"',cl))
print('Listened, never emitted:',sorted(lis-emit)); print('Emitted, nobody listens:',sorted(emit-lis))
adm=set(re.findall(r'Request\("Admin",\s*"(\w+)"',cl)); print('admin commands literal:',sorted(adm-set(re.findall(r'\b(\w+)\b',T['AdminService']))))
vfx=set(re.findall(r'(\w+) = id\(',T['Icons'])); print('sprites used but missing:',sorted({s for s in re.findall(r'\bV(?:fx)?\.(\w+)',cl) if s not in vfx}))
print('attributes read, never set:',sorted(set(re.findall(r'GetAttribute\("(\w+)"',srv+cl))-set(re.findall(r'SetAttribute\("(\w+)"',srv+cl+' '.join(T.values())))))
