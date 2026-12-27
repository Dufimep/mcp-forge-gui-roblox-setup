local a, b = tonumber(SimArgs[2] or 1), tonumber(SimArgs[3] or 99)
adm("chi", "1000000") adm("noCooldown") Sim.run(1.2) adm("dummies") Sim.run(0.5)
for i = a, math.min(b, #C.Summons) do
	local d = C.Summons[i]
	reset() adm("summonNow", d.id) Sim.run(8)
	local n, rows, sum = tally("Summon")
	local alive = me:GetAttribute("SummonUntil") ~= nil
	Sim.run(6)
	check(d.id .. " (" .. tostring(d.attack) .. ")", n > 1 and alive and me:GetAttribute("SummonUntil") == nil, string.format("hits %d rows %d dmg %.3g", n, rows, sum))
end
-- Z with no summon equipped, then a real one hatched and equipped
reset() key("Z") Sim.run(0.5)
check("Z without a summon refuses", me:GetAttribute("SummonUntil") == nil, table.concat(Sim.toasts, " / "))
if a == 1 then
	dbg("coins", 1e6) Sim.run(1)
	local ok, m = req("Hatch", "bamboo", 1) Sim.run(5)
	check("hatch", ok, m) local ok2, m2 = req("EquipBest") Sim.run(1.5)
	check("equip best", ok2 ~= false and #State.data.equipped >= 1, tostring(m2) .. " equipped " .. #State.data.equipped)
	reset() me:SetAttribute("SummonAt", nil) key("Z") Sim.run(3)
	check("Z calls the giant", me:GetAttribute("SummonUntil") ~= nil, tally("Summon"))
end
finish("summons")
