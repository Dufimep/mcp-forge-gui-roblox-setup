local roblox=require("@lune/roblox") local fs=require("@lune/fs") local p=require("@lune/process")
local g=roblox.deserializePlace(fs.readFile(p.args[1]))
local n=0
for _,d in ipairs(g:GetDescendants()) do n+=1 if d:IsA("LuaSourceContainer") then local s=d.Source local h=0 for i=1,#s do h=(h*31+string.byte(s,i))%1000000007 end print(d.Name,#s,h) end end
print("TOTAL",n)
