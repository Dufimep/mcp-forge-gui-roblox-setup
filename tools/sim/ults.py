import sys;sys.path.insert(0,'/home/user/guardian-rising/tools/sim')
from sim import *
a,b=int(sys.argv[1]),int(sys.argv[2])
show(run('''
local root=game:GetService("ServerStorage").SimRun local State=require(root.Client.State) local C=require(root.Shared.Config)
local me=Sim.me local function adm(c,v) return Sim.go(function() return State.Request("Admin",c,v) end,2,3) end
if not me:GetAttribute("NoCooldown") then adm("noCooldown") end
local L=game:GetService("Lighting") local out={}
local function count() return #workspace.ClientFx:GetDescendants()+#workspace.Live:GetDescendants() end
adm("stage","5")
for i=%d,%d do local g=C.Guardians[i] if g then
 adm("try",g.id) Sim.run(.6) adm("fillUlt") Sim.run(.3) me.Character:PivotTo(Sim.home) Sim.lastHits={} Sim.toasts={} Sim.frameMax=0 Sim.frameSum=0 Sim.frames=0
 local before,top=count(),0 local look=L.Brightness local lo=99 local full=me:GetAttribute("Ult")
 Sim.key("R") Sim.run(.1) Sim.key("R",true) for k=1,30 do Sim.run(.3) top=math.max(top,count()) lo=math.min(lo,L.Brightness) end
 local n,rows,sum=0,0,0 for _,h in ipairs(Sim.lastHits) do if h[1]=="R" then n+=1 for _,x in ipairs(h[2]) do rows+=1 sum+=x.dmg end end end
 table.insert(out,string.format("%%-10s bar %%s->%%s hits %%d rows %%d dmg %%.3g parts +%%d left +%%d light %%.2f>%%.2f>%%.2f frame avg %%.0f max %%.0fms cam %%s %%s",g.id,tostring(full),tostring(me:GetAttribute("Ult")),n,rows,sum,top-before,count()-before,look,lo,L.Brightness,Sim.frameSum/Sim.frames*1000,Sim.frameMax*1000,tostring(workspace.CurrentCamera.CameraType.Name),table.concat(Sim.toasts," / ")))
end end return out,Sim.report(true)'''%(a,b),55))
