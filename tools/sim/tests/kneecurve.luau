-- prints a knee, hip and foot over a stretch of running: kneecurve <carriage> <speed> <from> <to>
local CA, G = require(root.Client.CharAnim), require(root.Client.Gait)
local char, hrp = me.Character, me.Character.HumanoidRootPart local J = {} for _, p in char:GetDescendants() do if p:IsA("Motor6D") then J[p.Name] = p end end
require(root.Client.Cosmetics).Hide(me, 9999) adm("chi", "10") Sim.run(1) CA.Carry(char, SimArgs[2]) Sim.run(0.5)
local pos = hrp.Position local v = tonumber(SimArgs[3]) local a, b = tonumber(SimArgs[4]), tonumber(SimArgs[5])
local last = {}
local way = CFrame.Angles(0, tonumber(SimArgs[6] or 0) * math.pi / 180, 0).LookVector
for f = 1, b do pos += way * v / 60 char:PivotTo(CFrame.new(pos)) hrp.AssemblyLinearVelocity = way * v Sim.run(1 / 60, nil, 1 / 60)
	if f >= a then local t = {} local g = CA.Gait(char)
		for _, n in { "RightKnee", "RightHip", "RightAnkle" } do local x = math.deg((J[n].Transform:ToEulerAnglesYXZ())) table.insert(t, string.format("%s %6.1f (%5.1f)", string.sub(n, 6), x, last[n] and x - last[n] or 0)) last[n] = x end
		for _, n in { "RightHip", "RightKnee" } do local q = g.num[n] table.insert(t, string.format("%s=(%.0f %.0f %.0f)", n, q[1], q[2], q[3])) end local q = g.num.Root table.insert(t, string.format("Root=(%.0f %.0f %.0f) y %.2f", q[1], q[2], q[3], g.off.Y))
		local L = g and g.legs.Right say(f, table.concat(t, "  "), L and string.format("lift %.2f  ", L.lift or 0) or "", (function() local s = "" if L then for k, x in L do if type(x) == "number" then s ..= string.format("%s=%.2f ", k, x) elseif typeof(x) == "Vector3" then s ..= string.format("%s=(%.2f %.2f %.2f) ", k, x.X, x.Y, x.Z) end end end return s end)())
	end
end
finish("kneecurve")
