# sends only the scripts that changed; works while the window is hidden (nothing in it waits). Edit mode only, on top of my own build only.
import json,base64,sys
from prof import tool
from lu import lu
x=tool('session_info',{});d=json.loads(x[x.index('{'):]);print(d['mode'],d['title'],d['instances'],flush=True)
if d['mode']!='edit': sys.exit('NOT IN EDIT MODE')
H='local function h(src) local h=0 for i=1,#src do h=(h*31+string.byte(src,i))%1000000007 end return h end '
r=lu(H+'local out={} for _,n in ipairs({"ServerScriptService","ServerStorage","ReplicatedStorage","StarterPlayer","ReplicatedFirst","Workspace"}) do for _,d in ipairs(game:GetService(n):GetDescendants()) do if d:IsA("LuaSourceContainer") and not d:FindFirstAncestor("GR_Staging") then out[#out+1]=d.Name.." "..#d.Source.." "..h(d.Source) end end end return table.concat(out,"\\n")')[0]
a=sorted(r.split('\n'));rd=lambda f:sorted(' '.join(l.split()) for l in open(f) if not l.startswith('TOTAL'))
new,base=rd('new_scripts.txt'),rd(sys.argv[1])
if a==new: print('ALREADY NEWEST')
elif any(l not in base and l not in new for l in a): sys.exit('SCRIPTS CHANGED BY SOMEONE '+str([l for l in a if l not in base and l not in new][:8]))
else:
    for s in json.load(open('patch.json')):
        b=base64.b64encode(s['src'].encode()).decode()
        r=lu(H+'''local at=game for i,n in ipairs(game:GetService("HttpService"):JSONDecode([==[%s]==])) do local c=i==1 and game:GetService(n) or at:FindFirstChild(n) if not c then c=Instance.new("%s") c.Name=n c.Parent=at end at=c end
local src=buffer.tostring(game:GetService("EncodingService"):Base64Decode(buffer.fromstring("%s"))) at.Source=src return at:GetFullName(),#at.Source,h(at.Source)'''%(json.dumps(s['path']),s['class'],b))
        print(r,flush=True)
print(lu('local o=game:GetService("ServerStorage"):FindFirstChild("GR_Staging") if o then o:Destroy() return "staging gone" end return "no staging"'))
