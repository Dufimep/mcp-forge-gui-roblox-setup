local Cos = require(root.Client.Cosmetics) workspace:SetAttribute("TrueRay", 1)
adm("chi", "10") adm("try", "caldrith") adm("stage", "3") Sim.run(3)
local g = Cos.Figure(me) g.mind.next = 1e9 g.act = nil Sim.run(1) local m = SimArgs[2] local n = tonumber(SimArgs[3]) or 40 local from = tonumber(SimArgs[4]) or 1
if SimArgs[5] then Cos.Act(me, SimArgs[5], 1) Sim.run(Cos.Acts[SimArgs[5]].len + 0.8) end
Cos.Act(me, m, 1)
local last for i = 1, n do Sim.run(1 / 60, nil, 1 / 60) if i < from then continue end local j, s = g.rig.joints.Hand, g.rig.stand local a = g.rig.joints.ArmR
	local h = g.rig:at("Hand") local c = j.w.C0.Rotation local q = 0 if last then local _, z = (last:Inverse() * c):ToAxisAngle() q = math.deg(math.abs(z)) end last = c say(string.format("turn %3.0f az %4.0f off %4.0f %s ", q, s.az or 0, s.off or 0, tostring(s.sweep)) .. string.format("%2d hand %4.0f %4.0f %4.0f arm %4.0f %4.0f %4.0f fore %4.0f dir %.2f %.2f %.2f handY %.1f tip %.2f sag %.2f %s", i, j.x, j.y, j.z, a.x, a.y, a.z, g.rig.joints.ForeR.x, h.UpVector.X, h.UpVector.Y, h.UpVector.Z, h.Position.Y - (g.walk.goal or 0), (g.rig.cf * s.tip).Y - (g.walk.goal or 0), s.sag, tostring(s.down))) end
finish("kdbg")
