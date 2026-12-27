-- wield [first] [last]: every kind of forged weapon in the hand. It obeys the hand, both hands hold it where they should, no end of it
-- goes into the ground, nothing jumps; it goes home by itself, is played with when nothing happens, and walking stops that
local Gear, BM, CA, Forge, Mv = require(root.Client.Gear), require(root.Client.BodyMoves), require(root.Client.CharAnim), require(root.Shared.Forge), require(root.Shared.Moves)
local Cos = require(root.Client.Cosmetics)
local char = me.Character
local from, to = tonumber(SimArgs[2]) or 1, tonumber(SimArgs[3]) or 99
adm("chi", "10") Sim.run(1)
local JOINT = { RightHand = "RightWrist", LeftHand = "LeftWrist", UpperTorso = "Waist", LowerTorso = "Root" }
local function pose(w) local m = CA.At(char, JOINT[w.Part0.Name]) return m and m * w.C0 end
local floor = char.HumanoidRootPart.Position.Y - char.Humanoid.HipHeight - char.HumanoidRootPart.Size.Y * 0.5
local kinds = {} for k in BM.Arms do table.insert(kinds, k) end table.sort(kinds)
local missing = {}
for _, k in Forge.Kinds do if k.slot == "weapon" and not BM.Arms[k.id] then table.insert(missing, k.id) end end
for k, a in BM.Arms do for _, l in { a.blows, a.idle } do for _, n in l do if not BM.Moves[n] then table.insert(missing, k .. ":" .. n) end end end if #a.blows ~= 5 then table.insert(missing, k .. " blows") end if not BM.Stances["w_" .. k] then table.insert(missing, k .. " guard") end end
check("every kind has a guard, five blows and something to do", #missing == 0, table.concat(missing, ", "))
for i, kind in kinds do
	if i < from or i > to then continue end
	me:SetAttribute("Weapon", kind .. ".o9:1") Sim.run(1)
	local p = char:FindFirstChild("ForgedWeapon")
	if not p or Gear.Kind(char) ~= kind then check(kind .. " is worn", false, tostring(Gear.Kind(char))) continue end
	local w = p.PrimaryPart.Wear local kit = BM.Arms[kind] local side = kit.side or "Right" local other = side == "Right" and "Left" or "Right"
	local _, size = p:GetBoundingBox()
	local s = { low = 0, off = 0, two = 0, twoN = 0, twoBad = 0, jerk = 0, home = 0, inhand = 0, n = 0 } local who = {}
	local last, v1, clock
	local function look(what, tag)
		local cf = pose(w) if not cf then return end
		local tip, butt = cf * Vector3.new(0, kit.long * 0.75, 0), cf * Vector3.new(0, -kit.long * 0.2, 0)
		local held = w.Part0.Name == side .. "Hand" s.n += 1 if held then s.inhand += 1 end
		local wr = CA.At(char, side .. "Wrist") local q = cf:PointToObjectSpace(wr.Position + wr.UpVector * -0.12) local d = (q - Vector3.new(0, kit.near and math.clamp(q.Y, -1.95, 1.95) or 0, 0)).Magnitude if held and d > s.off then s.off = d end
		if what == "blow" and held then
			local lo = floor - math.min(tip.Y, butt.Y) if lo > s.low then s.low = lo who.low = tag end
			local k = CA.TwoHands(char)
			if k > 0.98 then local h = CA.At(char, other .. "Wrist").Position local q2 = cf:PointToObjectSpace(h) local g = (q2 - Vector3.new(0, kit.near and math.clamp(q2.Y, q.Y + kit.near - 0.35, q.Y + kit.second + 0.35) or kit.second, 0)).Magnitude s.twoN += 1 if g > 0.45 then s.twoBad += 1 end if g > s.two then s.two = g who.two = tag end end
		end
		if last then local v = tip - last if v1 then local j = (v - v1).Magnitude if what == "home" then s.home = math.max(s.home, j) else if j > s.jerk then s.jerk = j who.jerk = tag end if what == 'idle' and j > 1.1 and #who < 9 then table.insert(who, string.format('%s=%.1f', tag, j)) end end end v1 = v end
		last = tip
	end
	for k = 1, 5 do
		local m = Mv.Strike("monk", 5, k, C.Strike.cooldown) Cos.Strike(me, char, m, "monk", Mv.Strike("monk", 5, k % 5 + 1, C.Strike.cooldown))
		for f = 1, math.floor(m.cd * 60) do Sim.run(1 / 60, nil, 1 / 60) look("blow", kit.blows[k] .. " f" .. f) end
	end
	for f = 1, 240 do Sim.run(1 / 60, nil, 1 / 60) look("home") end
	local back = w.Part0.Name
	-- nothing happens for a while
	local out, again, waited, playJerk = false, false, 0, s.jerk s.jerk = 0
	for f = 1, 30 * 60 do Sim.run(1 / 60, nil, 1 / 60) look("idle", (CA.Moving(char) and "m" or "s") .. f) if w.Part0.Name == side .. "Hand" and not out then out = true waited = f / 60 end if out and w.Part0.Name == back then again = true break end end
	local ok = string.match(back, "Torso") ~= nil and s.inhand > 60 and s.low < 0.6 and s.off < 0.3 and s.twoBad <= s.twoN * 0.1 and out and again and s.home < 0.45 * kit.long and s.jerk < 0.55 * kit.long
	check(string.format("%-10s", kind), ok, string.format("long %.1f  home %s  deepest %.2f %s  off the palm %.2f  other hand off %.2f %s (%d/%d)  jerk %.2f %s  going home %.2f  plays after %.0fs (again home %s) jerk %.2f %s", size.Magnitude > 0 and kit.long or 0, back, s.low, who.low or "", s.off, s.two, who.two or "", s.twoBad, s.twoN, playJerk, "", s.home, waited, tostring(again), s.jerk, ""))
end
finish("wield")
