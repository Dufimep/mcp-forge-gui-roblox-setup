adm("chi", "1000000") adm("noCooldown") Sim.run(1.2) adm("dummies") Sim.run(0.5)
for _, d in ipairs(C.Beasts) do
	adm("tryBeast", d.id) Sim.run(0.8) adm("fillUlt") Sim.run(0.3) reset()
	key("F") Sim.run(1)
	local on = me:GetAttribute("BeastUntil") ~= nil
	for _ = 1, 4 do Sim.mouse() Sim.run(0.3) Sim.mouse(true) Sim.run(0.15) end
	local claws = tally("Beast") + tally("BM1")
	key("E") Sim.run(1.2) key("Q") Sim.run(2.4)
	local kinds = {} for _, h in ipairs(Sim.lastHits) do kinds[h[1]] = (kinds[h[1]] or 0) + 1 end
	local s = "" for k, v in pairs(kinds) do s ..= k .. ":" .. v .. " " end
	Sim.run(8)
	check(d.id, on and #Sim.lastHits > 3 and me:GetAttribute("BeastUntil") == nil, "hits " .. s .. " ended=" .. tostring(me:GetAttribute("BeastUntil") == nil))
end
-- without a beast F must refuse kindly
adm("tryBeast", "") Sim.run(1)
finish("beasts")
