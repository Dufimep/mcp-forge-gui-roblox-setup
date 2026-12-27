local T = require(root.Services.TitanService)
local kind = SimArgs[2] or "hydra"
adm("chi", 1e6) adm("god") Sim.run(1) req("Vote", kind) dbg("titan", 1) Sim.run(2)
check("join phase", workspace:GetAttribute("TitanState") == "join", workspace:GetAttribute("TitanState"))
local ok, m = req("JoinTitan") check("join", ok ~= false, m) dbg("titan", 1) Sim.run(4)
check("fight", workspace:GetAttribute("TitanState") == "fight" and T.IsFighter(me), workspace:GetAttribute("TitanState"))
local tt = T.Target(me) check("boss is a target", tt ~= nil)
if tt then
	reset() me.Character:PivotTo(CFrame.new(tt.pos.X, tt.pos.Y + 4, tt.pos.Z + (tt.radius or 10) + 4)) local hp = tt.hp
	for _ = 1, 30 do Sim.mouse() Sim.run(0.4) Sim.mouse(true) Sim.run(0.1) end key("E") Sim.run(3)
	check("boss takes damage", tt.hp < hp, string.format("%.3g > %.3g", hp, tt.hp)) say("  boss acts:", Sim.kinds.TitanAct, "rank:", Sim.kinds.TitanRank)
	dbg("ult") Sim.run(0.2) key("R") Sim.run(9)
	for n = 2, 3 do Sim.run(5) local ok2, m2 = adm("bossPhase") check("phase " .. n, ok2 ~= false and T.Brain().phase == n, m2) end
	for n in pairs(T.Brain().def.phases) do assert(T.Brain().def.phases[n].name) end
	Sim.run(4) dbg("titan", 1) for _ = 1, 40 do if workspace:GetAttribute("TitanState") ~= "fight" then break end me.Character:PivotTo(CFrame.new(tt.pos.X, tt.pos.Y + 4, tt.pos.Z + (tt.radius or 10) + 4)) Sim.mouse() Sim.run(0.4) Sim.mouse(true) Sim.run(0.1) end
	check("boss falls", workspace:GetAttribute("TitanState") == "after", workspace:GetAttribute("TitanState")) check("relics won", Data.Get(me).relics > 0, Data.Get(me).relics)
	Sim.run(24) check("back to the countdown", workspace:GetAttribute("TitanState") == "countdown") check("home again", not T.IsFighter(me))
end
finish("titan " .. kind)
