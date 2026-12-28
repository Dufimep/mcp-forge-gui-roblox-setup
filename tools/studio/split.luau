-- cut the finished place into small self-contained models for Studio
local roblox=require("@lune/roblox") local fs=require("@lune/fs") local serde=require("@lune/serde")
local g=roblox.deserializePlace(fs.readFile("/home/user/guardian-rising/GuardianRising.rbxl"))
local list,n={},0
local function emit(path,items)
	if #items==0 then return end
	local b=roblox.serializeModel(items)
	if #b>90000 and #items>1 then local h=#items//2 emit(path,table.move(items,1,h,1,{})) emit(path,table.move(items,h+1,#items,1,{})) return end
	n+=1 fs.writeFile("live/"..n..".rbxm",b) local c=0 for _,i in ipairs(items) do c+=1+#i:GetDescendants() end table.insert(list,{file=n,path=path,items=#items,count=c,bytes=#b})
end
local function folder(path,f) emit(path,f:GetChildren()) end
local W,RS,SS=g:GetService("Workspace"),g:GetService("ReplicatedStorage"),g:GetService("ServerStorage")
for _,c in ipairs(W.Map:GetChildren()) do if c.ClassName=="Folder" and #c:GetChildren()>0 then folder("Workspace/Map/"..c.Name,c) else emit("Workspace/Map",{c}) end end
for _,c in ipairs(RS.Assets:GetChildren()) do folder("ReplicatedStorage/Assets/"..c.Name,c) end
folder("ReplicatedStorage/Shared",RS.Shared) folder("ReplicatedStorage/Remotes",RS.Remotes)
folder("ServerStorage/Kit",SS.Kit) folder("ServerStorage/Tools",SS.Tools)
folder("ServerScriptService",g:GetService("ServerScriptService"))
folder("ReplicatedFirst",g:GetService("ReplicatedFirst"))
folder("StarterPlayer/StarterPlayerScripts",g:GetService("StarterPlayer").StarterPlayerScripts)
folder("Lighting",g:GetService("Lighting"))
for _,s in ipairs({W,RS,SS}) do local t={} for _,c in ipairs(s:GetChildren()) do table.insert(t,c.Name..":"..c.ClassName) end print(s.Name,table.concat(t," ")) end
local folders={} for _,c in ipairs(W.Map:GetChildren()) do if c.ClassName=="Folder" then table.insert(folders,"Workspace/Map/"..c.Name) end end for _,c in ipairs(RS.Assets:GetChildren()) do table.insert(folders,"ReplicatedStorage/Assets/"..c.Name) end
fs.writeFile("live/list.json",serde.encode("json",{list=list,folders=folders}))
local tot,cnt=0,0 for _,l in ipairs(list) do tot+=l.bytes cnt+=l.count end print(#list,tot,cnt)
