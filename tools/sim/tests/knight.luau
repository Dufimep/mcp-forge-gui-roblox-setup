-- the guardian who walks: his soles on the ground, the point of his sword on it when he drags it and never through it, no
-- jerks, his head where something is to be seen; every deed and every strike of all five forms; and he answers a touch
local CA, Cos, Life, BM = require(root.Client.CharAnim), require(root.Client.Cosmetics), require(root.Client.Life), require(root.Client.BodyMoves)
workspace:SetAttribute("TrueRay", 1)
local char, hrp = me.Character, me.Character.HumanoidRootPart
local WHO = SimArgs[3] == "salvation" and "salvation" or "caldrith" adm("chi", "10") adm("try", WHO) Sim.run(1)
local Fx_ = require(root.Client.Fx) me.Character:PivotTo(CFrame.new(0, me.Character:GetPivot().Position.Y, 44)) Sim.run(0.5)
local y0 = hrp.Position.Y local ground = y0 - 3
local pos, yaw, vy = hrp.Position, 0, 0
local function finite(rig) for n, j in rig.joints do for _, v in { j.w.C0:GetComponents() } do if v ~= v or math.abs(v) > 400 then return n end end end end
local function under(rig) local p = rig.cf.Position local hit = Fx_.Floor(Vector3.new(p.X, y0, p.Z), 5, 30) return hit and hit.Position.Y or ground end
local function soles(rig) local low = 99 if not (rig.joints.Tail and rig.joints.ShinBR) then return 0 end for _, s in { "ShinBR", "ShinBL" } do local cf = rig:at(s) local u = rig.height / 14 local j = rig.joints
	local rest = j.Tail.c0.Position.Y + j["LegB" .. string.sub(s, 6)].c0.Position.Y + j[s].c0.Position.Y
	for _, z in { -0.75, 0.45 } do low = math.min(low, (cf * Vector3.new(0, -rest, z * u)).Y) end end return (low - under(rig)) / (rig.height / 14) end
local function go(seconds, speed, o)
	o = o or {} local r = { low = 9, high = -9, tipLow = 9, tipHigh = -9, jerk = 0, who = "", down = 0, n = 0 } local last, lastV = {}, {}
	for f = 1, math.floor(seconds * 60) do
		local dt = 1 / 60 yaw += (o.turn or 0) * dt if o.jump and f == 1 then vy = 50 end if vy ~= 0 or pos.Y > y0 then vy -= 196 * dt end
		local way = CFrame.Angles(0, yaw, 0).LookVector pos += way * speed * dt + Vector3.new(0, vy * dt, 0) if pos.Y <= y0 then pos = Vector3.new(pos.X, y0, pos.Z) vy = math.max(vy, 0) end
		char:PivotTo(CFrame.new(pos) * CFrame.Angles(0, yaw, 0)) hrp.AssemblyLinearVelocity = way * speed + Vector3.new(0, vy, 0)
		workspace.CurrentCamera.CFrame = CFrame.lookAt(pos + CFrame.Angles(0, yaw, 0) * Vector3.new(0, 7, 14), pos)
		if Cos.Figure(me) and Cos.Figure(me).mind and not o.free then Cos.Figure(me).mind.next = 1e9 end Sim.run(dt, nil, dt)
		local g = Cos.Figure(me) if not g then return r end local rig = g.rig r.g = g r.broke = r.broke or finite(rig)
		if f > (o.skip or 12) then
			local fl = under(rig) if r.fl ~= fl then r.fl, r.flAt = fl, r.flAt and f or -99 end if f - r.flAt < 45 then last, lastV = {}, {} continue end -- a step in the paving: he needs a moment
			local u, s = rig.height / 14, soles(rig) r.low, r.high = math.min(r.low, s), math.max(r.high, s) if s == r.high then r.highAt = f / 60 end r.n += 1
			local st = rig.stand if st and st.tip then local t = ((rig.cf * st.tip).Y - under(rig)) / u r.tipLow, r.tipHigh = math.min(r.tipLow, t), math.max(r.tipHigh, t) if st.down then r.down += 1 end end
			for n, j in rig.joints do if not string.find(n, "Drape") and not string.find(n, "Orb") and n ~= "Halo" then local c = j.w.C0.Rotation if last[n] then local _, a = (last[n]:Inverse() * c):ToAxisAngle() a = math.deg(math.abs(a)) if a > 180 then a = 360 - a end
				if lastV[n] then local k = math.abs(a - lastV[n]) if k > r.jerk then r.jerk, r.who = k, string.format("%s %.2f s", n, f / 60) end end lastV[n] = a end last[n] = c end end
		end
	end
	return r
end
local bad, sunk, jerk, through = {}, {}, {}, {}
local function look(id, r, o)
	o = o or {} if r.broke then table.insert(bad, id .. " " .. r.broke) end if not r.g then table.insert(bad, id .. " no figure") return end
	if r.low < -0.25 or not o.air and r.high > (o.high or 0.35) then table.insert(sunk, string.format("%s %.2f..%.2f (%.2f s)", id, r.low, r.high, r.highAt or 0)) end
	if r.tipLow < -0.35 and not o.plant then table.insert(through, string.format("%s %.2f", id, r.tipLow)) end
	if r.jerk > (o.jerk or 26) then table.insert(jerk, string.format("%s %.0f %s", id, r.jerk, r.who)) end
	if SimArgs[3] == "all" or not o.quiet then say(string.format("%s: soles %.2f..%.2f, tip %.2f..%.2f (down %d%%), jerk %.0f (%s)", id, r.low, r.high, r.tipLow, r.tipHigh, r.n > 0 and 100 * r.down / r.n or 0, r.jerk, r.who)) end
end
local part = tonumber(SimArgs[2])
if part ~= 6 then for form = part or 1, part or 5 do
	adm("stage", tostring(form)) go(1.2, 0) Cos.Figure(me).mind.next = 1e9
	for _, c in { { "idle", 1, 0 }, { "walk", 1.5, 7 }, { "run", 6, 20 }, { "fast", 1.5, 28 }, { "stop", 1, 0 }, { "turn", 1, 20, { turn = 2.6 } } } do local g = Cos.Figure(me) if g then g.mind.next = 1e9 end look("form " .. form .. " " .. c[1], go(c[2], c[3], c[4]), { quiet = form ~= (part or 3), high = c[3] >= 20 and 1.8 or nil, jerk = c[1] == "run" and 60 or nil }) end -- in the long run he may heave the sword onto his shoulder: as quick as a deed
	look("form " .. form .. " jump", go(1.2, 20, { jump = true, skip = 1 }), { air = true, quiet = form ~= (part or 3) })
	for _, m in WHO == "salvation" and (form == 3 and { "sv_cut", "sv_part", "sv_sweep", "sv_shear", "sv_snip", "sv_lance", "sv_wheel", "sv_vault", "sv_dance", "sv_bow", "sv_twirl", "sv_lookback", "sv_watch", "sv_enter" } or { "sv_vault", "sv_dance", "sv_lookback" }) or form == 3 and { "cd_cutR", "cd_cutL", "cd_heave", "cd_lunge", "cd_wheel", "cd_somer", "cd_somer2", "cd_rise", "cd_backcut", "cd_rest", "cd_salute", "cd_growl", "cd_twitch", "cd_lookback" } or { "cd_somer", "cd_rest" } do
		go(0.8, 0) local a = Cos.Acts[m] if not a then table.insert(bad, "no act " .. m) continue end Cos.Act(me, m, 1) look("form " .. form .. " " .. m, go(a.len + 0.5, 0, { skip = 1 }), { air = true, plant = a.plant, jerk = a.calm and 26 or 60, quiet = form ~= (part or 3) })
	end
end end
check("every figure sound", #bad == 0, table.concat(bad, ", ")) check("his soles are on the ground", #sunk == 0, table.concat(sunk, ", ")) check("the sword never goes through the floor", #through == 0, table.concat(through, ", ")) check("nothing jerks", #jerk == 0, table.concat(jerk, ", "))
if part and part ~= 6 then return finish("knight") end
-- strikes come out of the bearer's own list
local miss = {} for form = 1, 5 do for _, s in BM.Styles["caldrith" .. form] do local n = s and BM.Moves[s] and Cos.Acts[s] and s if not (n and string.sub(n, 1, 3) == "cd_") then table.insert(miss, form .. " " .. tostring(s)) end end end
check("a strike for every strike", #miss == 0, table.concat(miss, ", "))
-- touched, he answers; the head of any guardian follows what there is to see
local t = {} for _, id in { "caldrith", "monk", "asura" } do
	adm("try", id) go(1.5, 0) local g = Cos.Figure(me) g.act = nil Cos.Tell(me, "tap") if not (g.act and g.act.calm) then table.insert(t, id) end go(2, 0)
	g.act, g.mind.next, g.mind.what, g.mind.look = nil, 1e9, "you", 1e9 local r = go(1, 0) if not g.rig.eyes then table.insert(t, id .. " eyes") end
end
check("they answer a touch and look", #t == 0, table.concat(t, ", "))
-- left alone, they find something to do
adm("stage", "4") go(1.5, 0) local g = Cos.Figure(me) g.act = nil g.mind.next = 0 g.mind.foe = nil go(0.5, 0, { free = true }) check("left alone, it finds something to do", g.act ~= nil and g.act.calm == true)
finish("knight")
