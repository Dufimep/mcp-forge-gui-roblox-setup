local a, b = tonumber(SimArgs[2] or 1), tonumber(SimArgs[3] or 99)
if SimArgs[4] == "low" then req("Setting", "lowVfx", true) end adm("chi", "1000000") adm("noCooldown") Sim.run(1.2) adm("dummies") adm("stage", "5") Sim.run(0.5)
local L = game:GetService("Lighting")
for i = a, math.min(b, #C.Guardians) do
	local g = C.Guardians[i]
	adm("try", g.id) Sim.run(0.6) adm("fillUlt") Sim.run(0.3)
	reset() Sim.frameMax = 0
	local look, lo, top = L.Brightness, 99, 0
	local full = me:GetAttribute("Ult")
	key("R")
	for _ = 1, 30 do Sim.run(0.3) top = math.max(top, count()) lo = math.min(lo, L.Brightness) end
	local n, rows, sum = tally("R")
	local by = {}
	for _, h in ipairs(Sim.lastHits) do if h[1] == "R" then for _, x in ipairs(h[2]) do by[x.id] = (by[x.id] or 0) + x.dmg / (x.crit and C.Crit.mult or 1) end end end
	local best = 0 for _, v in pairs(by) do best = math.max(best, v) end
	local ratio = best / (math.max(1, State.data.chi) * F.ultFactor(g))
	check(g.id, full >= 100 and me:GetAttribute("Ult") < 60 and n > 0 and ratio > 0.6 and math.abs(L.Brightness - look) < 0.05 and lo < look * 0.8,
		string.format("hits %d rows %d best/expected %.2f parts +%d light %.2f>%.2f>%.2f worst %.0f ms", n, rows, ratio, top, look, lo, L.Brightness, Sim.frameMax * 1000))
end
finish("ults")
