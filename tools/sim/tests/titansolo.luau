-- how long one player needs for the world boss: titansolo <kind> <guardian index> <awaken> <techs 0-3> <chi>
local T = require(root.Services.TitanService)
local kind, g, lv, nt, chi = SimArgs[2] or "hydra", tonumber(SimArgs[3] or 5), tonumber(SimArgs[4] or 4), tonumber(SimArgs[5] or 3), tonumber(SimArgs[6] or 1e6)
local d = Data.Get(me) d.guardianTier = g d.guardian = C.Guardians[g].id d.awaken[d.guardian] = lv d.rebirths = 6 adm("chi", chi)
for i, id in ipairs({ "gust_barrage", "ember_volley", "thunder_palm" }) do if i <= nt then d.techs[id] = true d.techSlots[({ "E", "Q", "T" })[i]] = id end end
Sim.run(1) req("Vote", kind) dbg("titan", 1) Sim.run(2) req("JoinTitan") dbg("titan", 1) Sim.run(4) adm("god")
local t0, last = Sim.now(), 1
local first = Data.Get(me).chi
while workspace:GetAttribute("TitanState") == "fight" and Sim.now() - t0 < 260 do
	local tt = T.Target(me) if tt then me.Character:PivotTo(CFrame.new(tt.pos.X, tt.pos.Y + 4, tt.pos.Z + (tt.radius or 10) + 4)) end
	Sim.mouse() Sim.run(0.25) Sim.mouse(true) for i, k in ipairs({ "E", "Q", "T" }) do if i <= nt then Sim.key(k) Sim.run(0.05) Sim.key(k, true) end end Sim.key("R") Sim.run(0.05) Sim.key("R", true)
	local h = workspace:GetAttribute("TitanHp") or 0 if math.floor((Sim.now() - t0) / 40) ~= last then last = math.floor((Sim.now() - t0) / 40) say(string.format("  %3.0fs hp %.2f phase %s", Sim.now() - t0, h, T.Brain() and T.Brain().phase or "-")) end
end
say(kind, "guardian", g, "+" .. lv, "techs", nt, workspace:GetAttribute("TitanWon") and "WON" or "LOST", string.format("%.0fs", Sim.now() - t0), "relics", Data.Get(me).relics)
finish("titansolo")
