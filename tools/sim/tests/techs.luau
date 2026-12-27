local a, b = tonumber(SimArgs[2] or 1), tonumber(SimArgs[3] or 99)
if SimArgs[4] == "low" then req("Setting", "lowVfx", true) end adm("chi", "1000000") adm("noCooldown") Sim.run(1.2) adm("dummies") Sim.run(0.5)
for i = a, math.min(b, #C.Techniques) do
	local t = C.Techniques[i]
	if not t.swap then
		adm("tryTech", "E:" .. t.id)
		for _ = 1, 20 do if State.data.techSlots.E == t.id then break end Sim.run(0.15) end
	end
	adm("dummies") adm("dummies") Sim.run(0.3)
	reset()
	local before, top, e0 = count(), 0, 0
	local L = game:GetService("Lighting") local dark = L.Brightness local look = dark
	Sim.frameMax = 0
	key(t.swap and "C" or "E")
	local need = (t.charge or 0) + (t.dot and 7 or t.clones and 9 or 4.2)
	for _ = 1, math.ceil(need / 0.3) do Sim.run(0.3) top = math.max(top, count()) dark = math.min(dark, L.Brightness) end
	if t.buff then for _ = 1, 6 do Sim.mouse() Sim.run(0.25) Sim.mouse(true) end Sim.run(1) end
	local n, rows, sum = tally(t.id ~= "" and "Tech" or nil)
	-- expected: Chi x factor (single target); at least that much must land on the best-hit dummy
	local by = {}
	for _, h in ipairs(Sim.lastHits) do if h[1] == "Tech" then for _, x in ipairs(h[2]) do by[x.id] = (by[x.id] or 0) + x.dmg / (x.crit and C.Crit.mult or 1) end end end
	local best = 0 for _, v in pairs(by) do best = math.max(best, v) end
	local want = math.max(1, State.data.chi) * (t.factor or 0)
	local ratio = want > 0 and best / want or 0
	local okHit = t.swap or t.buff or (n > 0 and (ratio > 0.6 or t.chain or t.clones) and ratio < 2.2)
	check("a dusk, no night, for " .. t.id, t.swap or dark < look * 0.9 and dark > look * 0.7, string.format("%.2f > %.2f", look, dark)) check("  day returns", math.abs(L.Brightness - look) < 0.1, L.Brightness)
	check(t.id, okHit, string.format("hits %d rows %d best/expected %.2f light %.2f>%.2f effect parts +%d worst frame %.0f ms %s", n, rows, ratio, look, dark, top - before, Sim.frameMax * 1000, table.concat(Sim.toasts, " / ")))
end
finish("techs")
