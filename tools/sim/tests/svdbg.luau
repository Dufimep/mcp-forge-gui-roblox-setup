-- where the guardian stands during his bearer's techniques: svdbg <form> <slot>
local form, slot = SimArgs[2] or "4", SimArgs[3] or "E"
Sim.home = CFrame.new(0, me.Character:GetPivot().Position.Y, 44) * CFrame.Angles(0, math.pi, 0) me.Character:PivotTo(Sim.home)
adm("chi", "1000000") adm("noCooldown") Sim.run(1) adm("try", "salvation") adm("stage", form) Sim.run(1.4)
local C = require(root.Client.Cosmetics)
Sim.key(slot)
for i = 1, 24 do
	Sim.run(0.2)
	local g = C.Guardian(me)
	local hrp = me.Character.HumanoidRootPart
	local d = hrp.CFrame:PointToObjectSpace(g.pos)
	print(string.format("%.1f fight %.2f alpha %.2f arms %.2f act %s right %.1f up %.1f back %.1f  him y %.1f h %.1f", i * 0.2, g.fight or -1, g.alpha, g.arms or -1, tostring(g.act ~= nil), d.X, d.Y, d.Z, hrp.Position.Y, g.h))
end
