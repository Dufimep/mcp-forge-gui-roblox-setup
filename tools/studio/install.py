# install the prepared build only on top of my own old build, only in edit mode
import json,subprocess,sys
from prof import tool
from lu import lu
x=tool('session_info',{});d=json.loads(x[x.index('{'):]);print(d['pid'],d['mode'],d['title'],d['instances'],flush=True)
if d['mode']!='edit': sys.exit('NOT IN EDIT MODE')
r=lu('''local out={} for _,s in ipairs({game:GetService("ServerScriptService"),game:GetService("ServerStorage"),game:GetService("ReplicatedStorage"),game:GetService("StarterPlayer"),game:GetService("ReplicatedFirst"),workspace}) do for _,d in ipairs(s:GetDescendants()) do if d:IsA("LuaSourceContainer") then local src=d.Source local h=0 for i=1,#src do h=(h*31+string.byte(src,i))%1000000007 end out[#out+1]=d.Name.." "..#src.." "..h end end end return table.concat(out,"\\n")''')[0]
a=sorted(r.split('\n'));rd=lambda f:sorted(' '.join(l.split()) for l in open(f) if not l.startswith('TOTAL'))
if a==rd('new_scripts.txt'): sys.exit('ALREADY NEWEST')
if a not in (rd('base_old.txt'),rd('base_20.txt'),rd('base_21.txt'),rd('base_30.txt'),rd('base_31.txt'),rd('base_31b.txt'),rd('base_31c.txt'),rd('base_32.txt'),rd('base_33a.txt'),rd('base_33b.txt'),rd('base_33c.txt'),rd('base_33d.txt'),rd('base_40a.txt'),rd('base_40b.txt'),rd('base_40c.txt'),rd('base_40d.txt'),rd('base_44d.txt'),rd('base_41.txt'),rd('base_42a.txt'),rd('base_42b.txt'),rd('base_42c.txt'),rd('base_42d.txt'),rd('base_42e.txt'),rd('base_42f.txt'),rd('base_43a.txt'),rd('base_43b.txt'),rd('base_43d.txt'),rd('base_50f.txt')): sys.exit('SCRIPTS CHANGED BY SOMEONE: '+str([l for l in a if l not in rd('base_30.txt')][:8]))
print('an earlier build of mine, untouched',flush=True)
for c in (['golive.py'],['check_live.py','staging'],['swap.py'],['check_live.py','live'],['studio_paths.py'],['diffn.py']):
    if subprocess.run([sys.executable,'-u']+c).returncode: sys.exit('stopped at '+c[0])
print('INSTALLED')
