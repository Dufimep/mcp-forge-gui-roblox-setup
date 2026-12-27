-- the sculpted guardians stand there in the flesh: at rest, in a fight and in their great scenes nothing solid lets light through
-- (a mesh that is even a little see-through shows the hair at the back of the head over the face, and costs far more to draw)
local Cos = require(root.Client.Cosmetics)
local function glass(rig) local n, all = 0, 0 for _, it in ipairs(rig.parts) do if it.t == 0 then all += 1 if it.p.Transparency > 0 and it.p.Transparency < 1 then n += 1 end end end return n, all end
adm("chi", "1000000") adm("noCooldown") Sim.run(1) adm("dummies") adm("god") Sim.run(1)
for _, id in ipairs({ "varekh", "caldrith", "salvation" }) do
	adm("try", id) Sim.run(1)
	for _, stage in ipairs({ 1, 3, 5 }) do
		adm("stage", tostring(stage)) Sim.run(9)
		local g = Cos.Figure(me) local n, all = glass(g.rig) check(id .. " " .. stage .. ": whole at rest", all > 8 and n == 0, n .. " of " .. all)
		if g.rig.def.beside then
			for _ = 1, 4 do Sim.mouse() Sim.run(0.05) Sim.mouse(true) Sim.run(0.45) end local worst = 0 for _ = 1, 6 do Sim.mouse() Sim.run(0.05) Sim.mouse(true) Sim.run(0.25) worst = math.max(worst, (glass(Cos.Figure(me).rig))) end
			check(id .. " " .. stage .. ": whole in a fight", worst == 0, worst)
		end
	end
end
finish("flesh")
