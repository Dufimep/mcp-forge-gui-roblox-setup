import sys;sys.path.insert(0,'/home/user/guardian-rising/tools')
from lu import lu
import push
assert push.mode()=='edit'
print(lu('''local SS=game:GetService("ServerStorage") local st=SS.GR_Staging
pcall(function() game:GetService("ChangeHistoryService"):SetWaypoint("Before Guardian Rising update") end)
local function swap(from,to,keep)
	for _,c in ipairs(from:GetChildren()) do
		local o=to:FindFirstChild(c.Name)
		if c:IsA("Folder") and o and o:IsA("Folder") and keep and keep[c.Name] then swap(c,o) else if o then for _,x in ipairs(to:GetChildren()) do if x.Name==c.Name and not x:GetAttribute("GR_new") then x:Destroy() end end end end
	end
end
-- whole folders of my own earlier build are replaced; nothing else is touched
local function put(folder,parent) local o=parent:FindFirstChild(folder.Name) if o then o:Destroy() end folder.Parent=parent end
put(st.Workspace.Map,workspace)
local RS=game:GetService("ReplicatedStorage") for _,n in ipairs({"Assets","Shared","Remotes"}) do put(st.ReplicatedStorage[n],RS) end
for _,n in ipairs({"Kit","Tools"}) do put(st.ServerStorage[n],SS) end
for _,c in ipairs(st.ServerScriptService:GetChildren()) do put(c,game:GetService("ServerScriptService")) end
for _,c in ipairs(st.ReplicatedFirst:GetChildren()) do put(c,game:GetService("ReplicatedFirst")) end
for _,c in ipairs(st.StarterPlayer.StarterPlayerScripts:GetChildren()) do put(c,game:GetService("StarterPlayer").StarterPlayerScripts) end
for _,c in ipairs(st.Lighting:GetChildren()) do put(c,game:GetService("Lighting")) end
local L=game:GetService("Lighting")
L.Brightness,L.EnvironmentDiffuseScale,L.EnvironmentSpecularScale,L.ExposureCompensation,L.GlobalShadows=2.05,0.8,0.5,0,true L.TimeOfDay="14:12:00"
pcall(function() workspace.StreamingEnabled=false end)
game:GetService("StarterGui").ScreenOrientation=Enum.ScreenOrientation.LandscapeSensor game:GetService("StarterPlayer").CameraMaxZoomDistance=60
local left=0 for _,d in ipairs(st:GetDescendants()) do if not d:IsA("Folder") then left+=1 end end
if left==0 then st:Destroy() end
pcall(function() game:GetService("ChangeHistoryService"):SetWaypoint("Guardian Rising update") end)
return left'''))
