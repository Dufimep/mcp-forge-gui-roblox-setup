import sys;sys.path.insert(0,'/home/user/guardian-rising/tools/sim')
from sim import *
show(run('''
local root=game:GetService("ServerStorage").SimRun
local State=require(root.Client.State) local out={}
out.started=root.ClientMain:GetAttribute("Started") out.data=State.data~=nil out.chi=State.data and State.data.chi
local g={} for _,s in ipairs(Sim.me.PlayerGui:GetChildren()) do g[s.Name]=#s:GetDescendants() end out.gui=g
out.attrs=Sim.me:GetAttributes() out.sent=Sim.sent out.debug=Sim.named.StudioDebug~=nil
out.disk=Sim.disk.GuardianRising_Profiles_v1 and next(Sim.disk.GuardianRising_Profiles_v1)
return out'''))
