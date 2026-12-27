local roblox=require("@lune/roblox") local fs=require("@lune/fs") local p=require("@lune/process") local net=require("@lune/serde")
local g=roblox.deserializePlace(fs.readFile(p.args[1])) local want={} for i=2,#p.args do want[p.args[i]]=true end local out={}
for _,d in ipairs(g:GetDescendants()) do if d:IsA("LuaSourceContainer") and want[d.Name] then local path={} local a=d while a and a~=g do table.insert(path,1,a.Name) a=a.Parent end out[#out+1]={path=path,class=d.ClassName,src=d.Source} end end
fs.writeFile("patch.json",net.encode("json",out)) print(#out)
