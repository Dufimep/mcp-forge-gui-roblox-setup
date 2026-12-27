local roblox=require("@lune/roblox") local fs=require("@lune/fs") local p=require("@lune/process")
local g=roblox.deserializePlace(fs.readFile(p.args[1]))
local m={}
for _,s in ipairs({"Workspace","ServerStorage","ReplicatedStorage","ServerScriptService","StarterPlayer","StarterGui","StarterPack","ReplicatedFirst","Lighting","SoundService"}) do
 local function go(o,path) for _,c in ipairs(o:GetChildren()) do local q=path.."/"..c.Name..":"..c.ClassName m[q]=(m[q] or 0)+1 go(c,q) end end
 local ok,sv=pcall(function() return g:GetService(s) end) if ok and sv then go(sv,s) end end
for k,v in pairs(m) do print(k.."\t"..v) end
