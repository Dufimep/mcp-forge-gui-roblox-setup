local SS=game:GetService("ServerStorage")
local bk=SS:FindFirstChild("Backup_BeforeGuardianRising") or Instance.new("Folder")
bk.Name="Backup_BeforeGuardianRising" bk.Parent=SS
local moved={}
local function keep(o) if o then moved[#moved+1]=o:GetFullName() o.Parent=bk end end
keep(workspace:FindFirstChild("Baseplate"))
keep(workspace:FindFirstChild("AuroraBowDisplay"))
keep(game:GetService("StarterPack"):FindFirstChild("Aurora Bow"))
keep(game:GetService("ReplicatedStorage"):FindFirstChild("AuroraBow"))
keep(game:GetService("Lighting"):FindFirstChild("AuroraBloom"))
return moved
