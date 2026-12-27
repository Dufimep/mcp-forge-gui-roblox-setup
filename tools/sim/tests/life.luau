local St = require(root.Services.StageService)
local d = Data.Get(me)
-- an enemy run without god mode: get knocked out, choose, respawn
dbg("best", 6) Sim.run(1.2) req("Travel", 3) Sim.run(1)
local i = 7 local center, dir = C.StageCenter(i), C.StageDir(i) me.Character:PivotTo(CFrame.new(center + Vector3.new(0, 4, 0))) reset() me.Character:PivotTo(CFrame.new(center + Vector3.new(0, 4, 0)))
local hum = me.Character.Humanoid local low = hum.Health
for _ = 1, 80 do Sim.run(0.5) low = math.min(low, hum.Health) if (Sim.kinds.KnockOut or 0) > 0 then break end end
check("foes hurt you", (Sim.kinds.Hurt or 0) > 0, "hurt " .. tostring(Sim.kinds.Hurt) .. " lowest health " .. low) check("knocked out", (Sim.kinds.KnockOut or 0) == 1)
local ok, m = req("KnockChoice", "hub") if ok == false then ok, m = req("KnockChoice", "claim") end say("  choice:", ok, m) Sim.run(12) check("back on your feet", me.Character ~= nil and me.Character.Humanoid.Health > 0, me.Character.Humanoid.Health) check("no run left", not St.InRun(me))
-- a new body: guardian, animations and combat keep working
adm("chi", "1000000") adm("dummies") Sim.spawnChar(me, Vector3.new(0, 4, 30)) Sim.run(2.5) adm("dummies") adm("dummies") Sim.run(1) reset()
for _ = 1, 4 do Sim.mouse() Sim.run(0.45) Sim.mouse(true) Sim.run(0.1) end key("E") Sim.run(3) say("  after respawn hits:", tally(), "dummies", #St.Targets(me))
check("combat works after a respawn", tally() > 0 or #St.Targets(me) == 0)
-- dying in the middle of things
adm("tryBeast", "fox") Sim.run(0.8) adm("fillUlt") Sim.run(0.2) key("F") Sim.run(1) Sim.spawnChar(me, Vector3.new(0, 4, 30)) Sim.run(3) check("Beast Mode ends with the body", me:GetAttribute("BeastUntil") == nil)
adm("fillUlt") Sim.run(0.3) key("R") Sim.run(1.2) Sim.spawnChar(me, Vector3.new(0, 4, 30)) Sim.run(9) local L = game:GetService("Lighting") check("light comes back after dying mid-ultimate", L.Brightness > 1.9, L.Brightness) check("camera comes back", workspace.CurrentCamera.CameraType.Name ~= "Scriptable", workspace.CurrentCamera.CameraType.Name)
key("E") Sim.run(0.15) Sim.spawnChar(me, Vector3.new(0, 4, 30)) Sim.run(4) check("light comes back after dying mid-technique", L.Brightness > 1.9, L.Brightness)
finish("life")
