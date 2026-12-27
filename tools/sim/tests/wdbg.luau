-- wdbg <kind> <blow> [move]: the grip frame by frame
local Gear, BM, CA, Mv = require(root.Client.Gear), require(root.Client.BodyMoves), require(root.Client.CharAnim), require(root.Shared.Moves)
local Cos = require(root.Client.Cosmetics) local char = me.Character local kind, blow = SimArgs[2], tonumber(SimArgs[3])
adm("chi", "10") Sim.run(1) me:SetAttribute("Weapon", kind .. ".o9:1") Sim.run(1)
local w = char.ForgedWeapon.PrimaryPart.Wear local kit = BM.Arms[kind]
local JOINT = { RightHand = "RightWrist", LeftHand = "LeftWrist", UpperTorso = "Waist", LowerTorso = "Root" }
local function v(x) return string.format("%6.2f %6.2f %6.2f", x.X, x.Y, x.Z) end
local hrp = char.HumanoidRootPart
for k = blow - 1, blow do if k > 0 then
	local m = Mv.Strike("monk", 5, k, C.Strike.cooldown) Cos.Strike(me, char, m, "monk", Mv.Strike("monk", 5, k % 5 + 1, C.Strike.cooldown))
	for f = 1, math.floor(m.cd * 60) do Sim.run(1 / 60, nil, 1 / 60)
		if k == blow or f > m.cd * 60 - 3 then
			local g = CA.Raw(char) local cf = CA.At(char, JOINT[w.Part0.Name]) * w.C0
			print(kit.blows[k], f, w.Part0.Name, string.format("grip %5.0f %5.0f %5.0f w%.2f", g.x, g.y, g.z, g.w), "two", string.format("%.2f", CA.TwoHands(char)), "at", v(hrp.CFrame:PointToObjectSpace(cf.Position)), "dir", v(hrp.CFrame:VectorToObjectSpace(cf.UpVector)), "wrist", v(hrp.CFrame:PointToObjectSpace(CA.At(char, (kit.side or "Right") .. "Wrist").Position)))
		end end end end

if blow == 0 then local log, last, v1 = {}, nil, nil local seen = {}
	for i, n in kit.idle do kit.idle[1] = n for f = 1, 14 * 60 do Sim.run(1 / 60, nil, 1 / 60)
		local g = CA.Raw(char) local cf = CA.At(char, JOINT[w.Part0.Name]) * w.C0 local tip = cf * Vector3.new(0, kit.long * 0.75, 0) local j = 0 if last then local d = tip - last if v1 then j = (d - v1).Magnitude end v1 = d end last = tip
		table.insert(log, string.format("%s %d %s grip %5.0f %5.0f %5.0f w%.2f two %.2f dir %s j %.2f", n, f, w.Part0.Name, g.x or 0, g.y or 0, g.z or 0, g.w or 0, CA.TwoHands(char), v(hrp.CFrame:VectorToObjectSpace(cf.UpVector)), j))
		if j > 1.9 then for q = #log - 2, #log do if q > 0 and not seen[q] then seen[q] = true print(log[q]) end end end
	end end end
