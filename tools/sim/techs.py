import sys;sys.path.insert(0,'/home/user/guardian-rising/tools/sim')
from sim import *
a,b=int(sys.argv[1]),int(sys.argv[2])
show(run('''
local root=game:GetService("ServerStorage").SimRun local State=require(root.Client.State) local C=require(root.Shared.Config)
local me=Sim.me local function adm(c,v) return Sim.go(function() return State.Request("Admin",c,v) end,2,3) end
if not me:GetAttribute("NoCooldown") then adm("noCooldown") end
if not Sim.dummiesOn then Sim.dummiesOn=true Sim.r1=tostring(adm("dummies")) end
local hits={} if not Sim.hook then Sim.hook=true Sim.remotes.Fx.OnClientEvent:Connect(function(k,...) local a={...} if k=="Hits" then Sim.lastHits=Sim.lastHits or {} table.insert(Sim.lastHits,a) elseif k=="Toast" then Sim.toasts=Sim.toasts or {} table.insert(Sim.toasts,a[1]) end end) end
local out={}
local function count() return #workspace.ClientFx:GetDescendants()+#workspace.Live:GetDescendants() end
for i=%d,%d do local t=C.Techniques[i] if t then
 if not t.swap then adm("tryTech","E:"..t.id) for k=1,20 do if State.data.techSlots.E==t.id then break end Sim.run(.15) end if State.data.techSlots.E~=t.id then table.insert(out,"SLOT NOT SET "..t.id) end end
 Sim.UIS.last=Enum.UserInputType.Touch Sim.me.Character:PivotTo(Sim.home or Sim.me.Character:GetPivot()) Sim.home=Sim.home or Sim.me.Character:GetPivot()
 Sim.lastHits={} Sim.toasts={} local before=count() local top=before Sim.frameMax=0
 local e0=0 for _ in pairs(Sim.errors) do e0+=1 end
 Sim.key(t.swap and "C" or "E") Sim.run(.1) Sim.key(t.swap and "C" or "E",true)
 local need=(t.charge or 0)+4.2 for k=1,math.ceil(need/.3) do Sim.run(.3) top=math.max(top,count()) end
 if t.buff then for k=1,6 do Sim.mouse() Sim.run(.25) Sim.mouse(true) end Sim.run(1) end
 local n,sum,rows=0,0,0 for _,h in ipairs(Sim.lastHits) do local r=h[2] if type(r)=="table" then for _,x in pairs(r) do if type(x)=="table" then rows+=1 sum+=(x.dmg or x.d or x[2] or 0) end end end n+=1 end
 local e1=0 for _ in pairs(Sim.errors) do e1+=1 end
 table.insert(out,string.format("%%-16s hits %%d rows %%d dmg %%.3g parts +%%d left +%%d worst frame %%dms newErr %%d %%s",t.id,n,rows,sum,top-before,count()-before,Sim.frameMax*1000,e1-e0,table.concat(Sim.toasts," / ")))
end end
return out, Sim.r1, Sim.report(true)'''%(a,b),55))
