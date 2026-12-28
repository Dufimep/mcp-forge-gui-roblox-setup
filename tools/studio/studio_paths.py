from lu import lu
code='''local m={}
for _,s in ipairs({"Workspace","ServerStorage","ReplicatedStorage","ServerScriptService","StarterPlayer","StarterGui","StarterPack","ReplicatedFirst","Lighting","SoundService"}) do
 local function go(o,path) for _,c in ipairs(o:GetChildren()) do local q=path.."/"..c.Name..":"..c.ClassName m[q]=(m[q] or 0)+1 go(c,q) end end go(game:GetService(s),s) end
local t={} for k,v in pairs(m) do t[#t+1]=k.."\\t"..v end table.sort(t) return #t, table.concat(t,"\\n",%d,math.min(#t,%d))'''
out=[];i=1
while True:
    n,s=lu(code%(i,i+899));out+=s.split('\n');i+=900
    if i>n:break
open('studio_paths.txt','w').write('\n'.join(out)+'\n');print(n,len(out))
