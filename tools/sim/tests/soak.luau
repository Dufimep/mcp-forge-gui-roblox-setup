-- leaks: the same things again and again must not pile up instances
adm("chi", "1000000") adm("noCooldown") adm("techs") Sim.run(1.2) adm("dummies") Sim.run(0.5)
local function total() return #workspace:GetDescendants() + #game:GetService("Lighting"):GetDescendants() + #me.PlayerGui:GetDescendants() end
local ids = { "gust_barrage", "flame_dragon", "heaven_bolt", "tidal_serpent", "boulder_crash", "void_rift", "mirror_clones", "hundred_palm" }
local marks = {}
for round = 1, 5 do
	for _, id in ipairs(ids) do adm("tryTech", "E:" .. id) Sim.run(0.8) reset() key("E") Sim.run(2.5) end
	adm("fillUlt") Sim.run(0.2) key("R") Sim.run(9) adm("tryBeast", "fox") Sim.run(0.5) adm("fillUlt") Sim.run(0.2) key("F") Sim.run(12) adm("summonNow", "koi") Sim.run(14)
	marks[round] = total()
end
check("instances level off", marks[5] - marks[3] < 150, table.concat(marks, " > "))
finish("soak")
