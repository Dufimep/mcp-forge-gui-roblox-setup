-- wdbg2 <kind>: the way home of a forged weapon, frame by frame (only where it is not smooth)
local Gear, BM, CA, Mv = require(root.Client.Gear), require(root.Client.BodyMoves), require(root.Client.CharAnim), require(root.Shared.Moves)
local Cos = require(root.Client.Cosmetics) local char = me.Character local kind = SimArgs[2] adm("chi", "10") Sim.run(1)
local JOINT = { RightHand = "RightWrist", LeftHand = "LeftWrist", UpperTorso = "Waist", LowerTorso = "Root" }
me:SetAttribute("Weapon", kind .. ".o9:1") Sim.run(1)
local w = char.ForgedWeapon.PrimaryPart.Wear local kit = BM.Arms[kind]
for k = 1, 5 do local m = Mv.Strike("monk", 5, k, C.Strike.cooldown) Cos.Strike(me, char, m, "monk", Mv.Strike("monk", 5, k % 5 + 1, C.Strike.cooldown)) Sim.run(m.cd, nil, 1 / 60) end
local last, v1
for f = 1, 240 do Sim.run(1 / 60, nil, 1 / 60) local m = CA.At(char, JOINT[w.Part0.Name]) local tip = (m * w.C0) * Vector3.new(0, kit.long * 0.75, 0)
	if SimArgs[4] and f >= tonumber(SimArgs[4]) and f <= tonumber(SimArgs[4]) + 30 then local function a(n) local x = CA.At(char, n) if not x then return '-' end local r = char.HumanoidRootPart.CFrame:ToObjectSpace(x) local p, y, q = r:ToEulerAnglesYXZ() return string.format('%s %.0f %.0f %.0f @%.1f %.1f %.1f', n, math.deg(p), math.deg(y), math.deg(q), r.X, r.Y, r.Z) end local g = m * w.C0 say(f, a('Root'), a('Waist'), a('RightWrist'), string.format('grip %.1f %.1f %.1f', (g.Position - char.HumanoidRootPart.Position).X, (g.Position - char.HumanoidRootPart.Position).Y, (g.Position - char.HumanoidRootPart.Position).Z)) end
	if last then local v = tip - last if v1 then local j = (v - v1).Magnitude if j > 0.35 * (tonumber(SimArgs[3]) or 1) then say(f, w.Part0.Name, string.format("jerk %.2f speed %.2f  tip %.1f %.1f %.1f", j, v.Magnitude, (tip - char.HumanoidRootPart.Position).X, (tip - char.HumanoidRootPart.Position).Y, (tip - char.HumanoidRootPart.Position).Z)) end end v1 = v end last = tip end
finish("wdbg2")
