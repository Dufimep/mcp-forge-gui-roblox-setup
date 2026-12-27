import sys;from lu import lu
where=sys.argv[1]
r=lu('''local st=%s
local out={}
local roots=st and {game:GetService("ServerStorage").GR_Staging} or {game:GetService("ServerScriptService"),game:GetService("ServerStorage"),game:GetService("ReplicatedStorage"),game:GetService("StarterPlayer"),game:GetService("ReplicatedFirst"),workspace}
for _,s in ipairs(roots) do for _,d in ipairs(s:GetDescendants()) do if d:IsA("LuaSourceContainer") then local src=d.Source local h=0 for i=1,#src do h=(h*31+string.byte(src,i))%%1000000007 end out[#out+1]=d.Name.." "..#src.." "..h end end end
return table.concat(out,"\\n")'''%('true' if where=='staging' else 'false'))[0]
a=sorted(r.split('\n'));b=sorted(' '.join(l.split()) for l in open('new_scripts.txt') if not l.startswith('TOTAL'))
print('scripts in Studio',len(a),'in file',len(b),'same',a==b,[x for x in a if x not in b][:5])
