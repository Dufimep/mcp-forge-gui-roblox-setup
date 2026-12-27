-- everything that lies on the ground lies ON the ground: not at the height of a head, not under the paving.
-- ground [strikes|techs a b|ults a b|beasts|marks]
local Fx = require(root.Client.Fx)
workspace:SetAttribute("TrueRay", 0)
local what, a, b = SimArgs[2] or "strikes", tonumber(SimArgs[3] or 1), tonumber(SimArgs[4] or 99)
local M, Moves = require(root.Client.StrikeFx), require(root.Shared.Moves)
adm("chi", "1000000") adm("noCooldown") Sim.run(1.2) adm("stage", "4") Sim.run(0.4)
local spots = { arena = C.StageCenter(1), lord = C.StageCenter(3), hub = Vector3.new(0, 0, 58) }
-- the height of the floor you see at a place: the topmost of paving, stone and paint
local function seen(p)
	local hit = workspace:Raycast(p + Vector3.new(0, 6, 0), Vector3.new(0, -40, 0), { FilterDescendantsInstances = { me.Character, workspace.ClientFx, workspace:FindFirstChild("Live") } })
	return hit and hit.Position.Y
end
local tag = ""
local high, low, n = {}, {}, 0
-- a cut that leans must not run into the floor: it would end there in a straight line, as if torn off
local torn, cuts = {}, 0
local function lean(p)
	local up = p.CFrame.UpVector.Y
	local k = math.sqrt(math.max(0, 1 - up * up))
	if k < 0.03 or k > 0.75 or p.Size.X < 8 then return end
	local g = p:FindFirstChildWhichIsA("SurfaceGui") local im = g and g:FindFirstChildWhichIsA("ImageLabel")
	if not im or im.ImageTransparency > 0.8 then return end
	local f = seen(p.CFrame.Position)
	if f then
		cuts += 1
		local r = p.Size.X / 2 * 0.83
		local deep = f - (p.CFrame.Position.Y - r * k)
		if deep > 0.12 * r then torn[tag] = math.max(torn[tag] or 0, deep) end
	end
end
local none = {}
local function look()
	for _, p in workspace.ClientFx:GetChildren() do
		if p:IsA("BasePart") and p.CFrame.Position.Y > -900 and p.Size.Y < 0.06 then lean(p) end
		if p:IsA("BasePart") and p.CFrame.Position.Y > -900 and p.CFrame.UpVector.Y > 0.995 and p.Size.Y < 0.06 then
			local up, on
			for _, g in p:GetChildren() do if g:IsA("SurfaceGui") then if tostring(g.Face):find("Bottom") then up = g else on = g end end end
			if up and on and not up.Enabled then
				local im = on:FindFirstChildWhichIsA("ImageLabel")
				if im and im.ImageTransparency < 0.95 then
					local at = p.CFrame.Position
					local f = seen(at)
					if f then
						n += 1
						local d = at.Y - f
						if d < 0.1 then low[tag] = math.min(low[tag] or 9, d) elseif d > 3.2 then high[tag] = math.max(high[tag] or 0, d) end
					end
				end
			end
		end
	end
end
local function go(seconds) for _ = 1, math.ceil(seconds / 0.1) do Sim.run(0.1) look() end end
local function stand(name)
	local c = spots[name]
	local y = seen(c + Vector3.new(0, 4, 0)) or c.Y
	Sim.home = CFrame.new(c.X, y + 3, c.Z) me.Character:PivotTo(Sim.home) Sim.run(0.3) me.Character:PivotTo(Sim.home)
	return y
end
local hrp = me.Character:FindFirstChild("HumanoidRootPart")
if what == "strikes" then
	for _, place in { "arena", "hub" } do
		stand(place)
		for i, g in C.Guardians do
			tag = place .. " " .. g.id
			for step = 1, 5 do me.Character:PivotTo(Sim.home) if pcall(M.Play, me, hrp, g, Vector3.new(0, 0, -1), 4, step) then go(0.4) else none[g.id] = true end end
		end
	end
elseif what == "marks" then
	-- the floor is found under the fighter, not on the fighter's head: standing, in a jump, on every island
	local off = {}
	for i in C.Stages do
		local c = C.StageCenter(i)
		for _ = 1, 40 do me.Character:PivotTo(CFrame.new(c + Vector3.new(0, 4, 0))) Sim.run(0.1) local f = workspace.Map.Stages:FindFirstChild("Stage" .. i) if f and f:FindFirstChild("Ground") and f:FindFirstChild("Arena") then break end end workspace:SetAttribute("TrueRay", i) -- far islands are put away until you come
		for _, up in { 0, 7 } do
			local y = seen(c + Vector3.new(0, 4, 0)) if not y then table.insert(off, i .. " has no floor") break end me.Character:PivotTo(CFrame.new(c.X, y + 3 + up, c.Z)) Sim.run(0.05) me.Character:PivotTo(CFrame.new(c.X, y + 3 + up, c.Z))
			local d = Fx.Ground(hrp.Position).Y - y if math.abs(d) > 0.05 then table.insert(off, i .. ":" .. string.format("%.2f", d)) end
		end
	end
	check("feet of every effect stand on the floor of all " .. #C.Stages .. " islands", #off == 0, table.concat(off, " "))
	me.Character:PivotTo(CFrame.new(spots.arena + Vector3.new(0, 4, 0))) Sim.run(0.8) workspace:SetAttribute("TrueRay", 99)
	for _, place in { "arena", "lord" } do
		stand(place) local c = spots[place]
		for _, el in { "bolt", "meteor", "star", "beam", "pillar" } do tag = place .. " element " .. el Fx.Element[el](c + Vector3.new(8, 0, 0), 6, Color3.new(1, 0.8, 0.5), Color3.new(1, 0.3, 0.2)) go(0.9) end
		tag = place .. " warning" Fx.Telegraph({ pos = c + Vector3.new(6, 0, 4), radius = 9, time = 0.8 }) go(1.6)
		for _, style in { "fire", "ice", "bolt", "wave", "stone", "wind", "void", "petal", "blood", "body" } do tag = place .. " blow " .. style require(root.Client.Epic).Blow(c + Vector3.new(0, 0, -14), { style = style, c1 = Color3.new(1, 0.9, 0.6), c2 = Color3.new(1, 0.3, 0.1), r = 12, power = 3, mine = true }) go(0.9) end
		tag = place .. " column" Fx.Column(hrp, Color3.new(1, 1, 1), Color3.new(1, 0.5, 0.2), true) go(0.8)
	end
end
if what == "techs" or what == "ults" or what == "beasts" then
	-- on a real arena floor, with straw foes standing the way foes stand there
	local place = "arena"
	stand(place) Sim.run(0.5)
	local function ring() if me:GetAttribute("Dummies") then adm("dummies") Sim.run(0.3) end adm("dummies") Sim.run(0.4) me.Character:PivotTo(Sim.home) end
	local all = what == "techs" and C.Techniques or what == "ults" and C.Guardians or C.Beasts
	for i = a, math.min(b, #all) do
		local x = all[i]
		tag = x.id me.Character:PivotTo(Sim.home)
		if what == "techs" then
			if not x.swap then adm("tryTech", "E:" .. x.id) for _ = 1, 20 do if State.data.techSlots.E == x.id then break end Sim.run(0.15) end end
			ring() key(x.swap and "C" or "E") go((x.charge or 0) + (x.dot and 5 or 3.4))
		elseif what == "ults" then
			adm("try", x.id) Sim.run(0.5) ring() adm("fillUlt") Sim.run(0.3) key("R") go(8)
		else
			adm("tryBeast", x.id) Sim.run(0.6) ring() adm("fillUlt") Sim.run(0.3) key("F") go(4)
			for _, k in { "E", "Q" } do key(k) go(2.5) end key("F") Sim.run(1.5)
		end
	end
end
local function list(t) local o = {} for k, v in t do table.insert(o, string.format("%s %.2f", k, v)) end table.sort(o) return #o .. ": " .. table.concat(o, ", ") end
say("ground sprites looked at", n, "without strikes of their own here:", (function() local o = "" for k in none do o ..= k .. " " end return o end)())
check("something lies on the ground", n > 50, n)
check("nothing of the ground hangs in the air", next(high) == nil, list(high))
check("nothing of the ground is under the floor", next(low) == nil, list(low))
say("leaning cuts looked at", cuts) check("no leaning cut runs into the floor", next(torn) == nil, list(torn))
finish("ground " .. what)
