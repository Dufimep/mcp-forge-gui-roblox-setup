adm("dummies") Sim.run(0.5) reset()
-- strike combo
for _ = 1, 6 do Sim.mouse() Sim.run(0.45) Sim.mouse(true) Sim.run(0.1) end
check("M1 strikes", tally("M1") >= 4, tally("M1"))
-- shield
key("V", 0.5) Sim.run(0.1)
check("V tap raises and drops the shield", me:GetAttribute("Shielding") == nil and me:GetAttribute("ShieldAt") ~= nil)
Sim.run(C.Shield.cooldown + 0.5)
Sim.key("V") Sim.run(0.4)
check("V held shields", me:GetAttribute("Shielding") ~= nil)
local S = require(root.Services.CombatService)
local cut = S.Guard(me, 100)
check("shield cuts damage", cut < 100, cut)
Sim.run(C.Shield.seconds + 1) check("shield runs out", me:GetAttribute("Shielding") == nil) Sim.key("V", true)
-- log swap
local p0 = me.Character:GetPivot().Position
reset() key("C") Sim.run(1)
check("C log swap moves you", (me.Character:GetPivot().Position - Sim.home.Position).Magnitude > 5, (me.Character:GetPivot().Position - Sim.home.Position).Magnitude)
check("swap effect sent", (Sim.kinds.Swap or 0) == 1)
-- cooldowns: hammering E only casts once per cooldown
reset() Sim.run(6) reset()
for _ = 1, 20 do key("E", 0.05) Sim.run(0.05) end
check("E respects its cooldown", (Sim.kinds.Tech or 0) == 1, Sim.kinds.Tech)
-- R and F without a full bar
reset() dbg("ult") Sim.run(0.2) local u = me:GetAttribute("Ult") key("R") Sim.run(9)
check("R spends the bar", u >= 100 and me:GetAttribute("Ult") < 60) reset() key("R") Sim.run(1)
check("R needs a full bar", (Sim.kinds.Ult or 0) == 0) key("F") Sim.run(1) check("F needs a full bar", me:GetAttribute("BeastUntil") == nil)
finish("moves")
