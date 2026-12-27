-- StarterPlayer.StarterPlayerScripts.Client.ForgeScene (ModuleScript)
-- The work in the smithy, done by hand: keep the fire right, pour, hammer in time, quench at the right heat. Then what it has
-- become steps into the light: scrap falls apart, a masterwork stands in a pillar of light. How well each step went is told to the
-- server, which decides what comes of it (ForgeService). Play(job) returns the id of the finished piece, or nil, and whether the
-- player wants to wear it or melt it at once ("wear", "melt").
-- Before that the player stands over the pot and chooses: Enter() opens the smithy, Pot(ores, heart) shows what has been thrown in,
-- Leave() goes home. Play() begins with the pot as it hangs there.
-- Built on the stage of the Spirit Gate (WishKit). Without the sculpted smithy (Assets.Smithy) the work stands in the dark.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Forge = require(ReplicatedStorage.Shared.Forge)
local Talismans = require(ReplicatedStorage.Shared.Talismans)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local Epic = require(script.Parent.Epic)
local Impact = require(script.Parent.Impact)
local Gear = require(script.Parent.Gear)
local W = require(script.Parent.WishKit)
local C, new = K.C, K.new
local V, WHITE, rnd = U.V, U.WHITE, U.rnd
local rgb, v3 = Color3.fromRGB, Vector3.new
local u2, MID = UDim2.new, Vector2.new(0.5, 0.5)

local Scene = {}
local HOME = CFrame.new(0, 3200, -2600)
local FIRE, HOT, CHERRY, COLD = rgb(255, 122, 36), rgb(255, 224, 150), rgb(214, 62, 30), rgb(96, 100, 120)
local STEEL = rgb(210, 220, 236)
local GOLD = rgb(255, 214, 130)
-- where each station stands: { x, y, z, turned }
local PLACE = {
	f_hall = { 0, 0, 0, 0 }, f_furnace = { 0, 0.6, 9.6, 0 }, f_crucible = { -7.4, 0.6, 3, -28 }, f_moulds = { -6.6, 0.6, -4.2, 14 },
	f_anvil = { 0.6, 0.6, -1.6, -12 }, f_quench = { 8, 0.6, -5, -20 }, f_brew = { 9.4, 0.6, 3.2, -42 }, f_rack = { -11.6, 0.6, 7.6, 38 },
}
local function at(x, y, z)
	return HOME * v3(x, y, z)
end
local function base(name)
	local p = PLACE[name]
	return HOME * CFrame.new(p[1], p[2], p[3]) * CFrame.Angles(0, math.rad(p[4]), 0)
end

-- where the pot hangs while it is filled and heated: over the fire, on two chains
local HANG = CFrame.new(0, 8.6, 2.2)
local EYE, SEE, FOV = v3(0, 17, -4), v3(0, 6.6, 2.6), 47

local live -- the smithy, while somebody is in it
local result -- what the server made of the last work: { id, q, before, made }

-- the heat of iron, 1 white-hot to 0 cold
local HEAT = { { 0, COLD }, { 0.18, rgb(120, 60, 60) }, { 0.4, CHERRY }, { 0.7, rgb(255, 136, 40) }, { 1, rgb(255, 236, 178) } }
local function heat(k)
	for i = 2, #HEAT do
		if k <= HEAT[i][1] then
			local a, b = HEAT[i - 1], HEAT[i]
			return a[2]:Lerp(b[2], math.clamp((k - a[1]) / (b[1] - a[1]), 0, 1))
		end
	end
	return HEAT[#HEAT][2]
end

-- The stage --------------------------------------------------------------------------------------------------------------
local function lamp(s, pos, color, range, bright)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.Position = true, false, false, false, 1, v3(0.2, 0.2, 0.2), pos
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, bright, false
	l.Parent = p
	p.Parent = s.model
	return l
end

-- Moves the parts of a sculpted station that belong to one joint, all about the joint.
local function joint(model, name)
	local list = {}
	for _, p in ipairs(model and model:GetChildren() or {}) do
		if p:IsA("BasePart") and p.Name == name then
			table.insert(list, { p = p, at = p:GetPivot() })
		end
	end
	return {
		list = list,
		put = function(before, after)
			for _, x in ipairs(list) do
				x.p:PivotTo((before or CFrame.identity) * x.at * (after or CFrame.identity))
			end
		end,
	}
end

-- The pot --------------------------------------------------------------------------------------------------------------------
-- cf: where its middle goes. s.rise 0..1: how high the metal stands in it (0: none)
local function movePot(s, cf)
	s.potCF = cf
	local move = cf * s.potHome:Inverse()
	s.pot.put(move)
	for _, x in ipairs(s.melts) do
		x.p.Transparency = s.rise > 0.02 and 0 or 1
		x.p:PivotTo(move * (x.at - v3(0, 1.5 * (1 - s.rise), 0)))
	end
	for i, c in ipairs(s.chains) do
		c:PivotTo(CFrame.new(cf * v3(i * 6.1 - 9.15, 0, 0)) * CFrame.Angles(0, 0, 0))
	end
	s.potL.Parent.Position = cf * v3(0, 3.4, -0.6)
end
-- where the i-th thing lies in the pot, seen from its middle: five round one, layer on layer
local function seat(i)
	local k, layer = (i - 1) % 6, (i - 1) // 6
	local a = math.rad(k * 72 + layer * 37)
	local r = k == 5 and 0 or 1.02 + 0.1 * layer
	return v3(math.cos(a) * r, -0.2 + 0.72 * layer + (k == 5 and 0.3 or 0), math.sin(a) * r)
end
-- An ore in the air or in the pot is its own picture, always turned to the eye.
local function lump(s, id, wait)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = "Lump", true, false, false, false, 1, v3(0.2, 0.2, 0.2)
	local b = new("BillboardGui", { Size = UDim2.fromScale(1.7, 1.7), LightInfluence = 0, Adornee = p, Enabled = false, Parent = p })
	local x = { id = id, p = p, b = b, im = K.icon(b, id, UDim2.fromScale(1, 1)), t = -(wait or 0), turn = rnd(-260, 260), tilt = rnd(-24, 24), side = rnd(-1.4, 1.4) }
	p.Parent = s.model
	return x
end
local FLY = 0.5
local function lumps(s, dt)
	for i = #s.lumps, 1, -1 do
		local x = s.lumps[i]
		x.t += dt
		if x.out then
			-- back to the shelf
			local k = math.min(1, x.t / 0.3)
			x.p.Position = x.out:Lerp(s.potCF * v3(-7, 4.5, -2), k * k)
			x.im.ImageTransparency = k * k
			if k >= 1 then
				x.p:Destroy()
				table.remove(s.lumps, i)
			end
		elseif x.t > 0 then
			x.b.Enabled = true
			local rest = s.potCF * (seat(x.seat) - v3(0, s.sink * 1.3, 0))
			if x.t < FLY then
				local k = x.t / FLY
				x.p.Position = W.bezier(s.potCF * v3(-7 + x.side, 3.4 + x.side, -2.5), s.potCF * v3(-3, 8.2, -1.6), rest, k)
				x.im.Rotation = x.tilt + x.turn * (1 - k)
			else
				if not x.landed then
					x.landed, x.im.Rotation = os.clock(), x.tilt
					s.dip = math.min(0.5, s.dip + 0.17)
					Sound.Play("forge_drop", 0.88 + math.min(x.seat, 14) * 0.022, 0.55)
					Fx.Burst(x.p.Position, { tex = V.glow, c1 = HOT, c2 = FIRE, size = 0.28, endSize = 0, speed = 8, life = 0.45, spread = 50, dir = v3(0, 1, 0), gravity = -26, count = s.low and 3 or 6 })
				end
				-- it settles with one small hop, and moves over when another one is taken out
				local since = os.clock() - x.landed
				local hop = since < 0.24 and math.sin(since / 0.24 * math.pi) * 0.22 or 0
				local now = x.p.Position
				x.p.Position = (since < 0.24 and rest or now:Lerp(rest, math.min(1, dt * 14))) + v3(0, hop, 0)
			end
			x.im.ImageColor3 = WHITE:Lerp(rgb(255, 128, 50), math.min(1, s.sink * 1.5))
			x.im.ImageTransparency = math.clamp(s.sink * 2.2 - 1.2, 0, 1)
		end
	end
end
-- What is in the pot is brought in line with the list { { id, how many }, ... } and the heart.
function Scene.Pot(ores, heart)
	local s = live
	if not s then
		return
	end
	local want = {}
	for _, x in ipairs(ores or {}) do
		want[x[1]] = x[2]
	end
	if heart then
		want[heart] = 1
	end
	for i = #s.lumps, 1, -1 do
		local x = s.lumps[i]
		if not x.out then
			if (want[x.id] or 0) > 0 then
				want[x.id] -= 1
			else
				x.out, x.t = x.p.Position, 0
				if not x.b.Enabled then
					x.t = 9
				end
			end
		end
	end
	local n = 0
	local function throw(id)
		for _ = 1, want[id] or 0 do
			table.insert(s.lumps, lump(s, id, n * 0.075))
			n += 1
		end
	end
	for _, x in ipairs(ores or {}) do
		throw(x[1])
	end
	if heart then
		throw(heart)
	end
	local i = 0
	for _, x in ipairs(s.lumps) do
		if not x.out then
			i += 1
			x.seat = i
		end
	end
	return n
end

local function build(s)
	W.stage(s, "forge")
	W.walls(s, HOME * CFrame.new(0, 40, 0), v3(90, 60, 90), rgb(20, 14, 20))
	s.st = {}
	local kit = ReplicatedStorage.Assets:FindFirstChild("Smithy")
	s.chains, s.lumps, s.rise, s.sink, s.dip = {}, {}, 0, 0, 0
	for i = 1, 2 do
		local src = kit and kit:FindFirstChild("f_chain")
		if src then
			s.chains[i] = src:Clone()
			s.chains[i].Parent = s.model
		end
	end
	for name in pairs(PLACE) do
		local src = kit and kit:FindFirstChild(name)
		if src then
			local m = src:Clone()
			m:PivotTo(base(name))
			m.Parent = s.model
			s.st[name] = m
		end
	end
	s.real = s.st.f_anvil ~= nil
	if not s.real then
		-- a floor, a block to work on
		W.solid(s, "disc", v3(0.6, 44, 44), HOME * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2), rgb(64, 54, 66))
		W.solid(s, "bar", v3(6, 4.9, 2.4), base("f_anvil") * CFrame.new(0, 2.5, 0), rgb(58, 60, 78))
	end
	-- what stands on the anvil and in the moulds before work begins is not ours
	for _, x in ipairs({ { "f_anvil", "Work" }, { "f_moulds", "Melt" }, { "f_moulds", "Cast" }, { "f_quench", "Rest" } }) do
		for _, p in ipairs(s.st[x[1]] and s.st[x[1]]:GetChildren() or {}) do
			if p.Name == x[2] or x[1] == "f_moulds" and p:IsA("BasePart") and p.Material == Enum.Material.Neon then
				p.Transparency = 1
			end
		end
	end
	s.bellow, s.pot, s.hammer = joint(s.st.f_furnace, "Bellow"), joint(s.st.f_crucible, "Pot"), joint(s.st.f_anvil, "Hammer")
	s.fires = {}
	for _, p in ipairs(s.st.f_furnace and s.st.f_furnace:GetChildren() or {}) do
		if p:IsA("BasePart") and p.Material == Enum.Material.Neon then
			table.insert(s.fires, { p = p, c = p.Color })
		end
	end
	s.melts = {}
	for i = #s.pot.list, 1, -1 do
		local x = s.pot.list[i]
		if x.p.Material == Enum.Material.Neon and x.p.Size.X > 1.4 then -- the metal in it, not the small lamp on its front
			table.insert(s.melts, table.remove(s.pot.list, i))
		end
	end
	s.potHome = base("f_crucible") * CFrame.new(0, 6.2, 0)
	s.fireL = lamp(s, at(0, 5, 3.6), FIRE, 34, 0.8)
	s.potL = lamp(s, at(-7.4, 10.5, 2.4), FIRE, 18, 0.2)
	s.workL = lamp(s, at(0.6, 8, -4.5), rgb(255, 190, 130), 22, 0.4)
	lamp(s, at(0, 15, -8), rgb(255, 214, 170), 46, 0.3)
	lamp(s, at(8, 6, -7), rgb(110, 220, 255), 16, 0.35)
	s.heat, s.shake = 0.35, 0
	movePot(s, HOME * HANG)

	-- the camera glides to where it is sent and never stands quite still
	s.eye, s.see, s.fovNow = EYE + v3(0, 1.5, -5), SEE, FOV + 5
	s.toEye, s.toSee, s.toFov, s.soft = EYE, SEE, FOV, 3
	s.nowEye, s.nowSee = s.eye, s.see
	W.shoot(s, function(t)
		local dt = math.min(0.05, s.dt or 1 / 60)
		local k = 1 - math.exp(-s.soft * dt)
		s.eye = s.eye:Lerp(s.toEye, k)
		s.see = s.see:Lerp(s.toSee, k)
		s.nowEye, s.nowSee = s.nowEye:Lerp(s.eye, k), s.nowSee:Lerp(s.see, k)
		s.fovNow += (s.toFov - s.fovNow) * k
		s.shake *= math.exp(-9 * dt)
		local sway = v3(math.sin(t * 0.63) * 0.16, math.sin(t * 0.81 + 1) * 0.1, 0)
		local jolt = v3(math.noise(t * 24, 1), math.noise(t * 24, 5), 0) * s.shake
		return CFrame.lookAt(HOME * (s.nowEye + sway + jolt), HOME * (s.nowSee + jolt * 0.6)), s.fovNow
	end)
	local spark = 0
	s.steps = {}
	s.step = function(dt)
		s.dt = dt
		-- the fire breathes; more when the bellows blow
		local f = s.heat * (0.9 + 0.1 * math.sin(s.t * 11) * math.sin(s.t * 7.3))
		s.fireL.Brightness = 0.3 + 1.3 * f
		for _, x in ipairs(s.fires) do
			x.p.Color = x.c:Lerp(rgb(120, 30, 14), math.clamp(0.55 - f, 0, 0.5)):Lerp(WHITE, math.clamp(f - 0.8, 0, 0.3))
		end
		spark += dt * (s.low and 2 or 5) * (0.4 + s.heat)
		while spark > 1 do
			spark -= 1
			Fx.Burst(at(rnd(-2.4, 2.4), 3, 6.2), { tex = V.glow, c1 = HOT, c2 = FIRE, size = 0.22, endSize = 0, speed = 5, life = 1.6, spread = 24, dir = v3(0, 1, -0.5), gravity = 1.5, drag = 0.6, count = 1 })
		end
		if s.hung then
			-- it hangs on its chains: it gives a little when something falls in, and is never quite still
			s.dip *= math.exp(-6 * dt)
			s.sag = (s.sag or 0) + (s.dip - (s.sag or 0)) * math.min(1, dt * 18)
			movePot(s, HOME * HANG * CFrame.new(math.sin(s.t * 0.9) * 0.05, -s.sag, 0) * CFrame.Angles(math.sin(s.t * 1.1) * 0.008, 0, math.sin(s.t * 0.9) * 0.012))
		end
		lumps(s, dt)
		for _, fn in ipairs(s.steps) do
			fn(dt)
		end
	end
	s.hung = true
end

-- the piece that is to be made
local function bring(s, job)
	-- the piece: its own model, red from the fire until it is quenched
	local m = Gear.Model(job.model)
	if m then
		local _, size = m:GetBoundingBox()
		s.long = job.slot == "crown" and 2.6 or 5.6
		m:ScaleTo(s.long / math.max(0.5, job.slot == "crown" and math.max(size.X, size.Z) or size.Y))
		local cf = m:GetBoundingBox()
		s.mid = m.PrimaryPart.CFrame:ToObjectSpace(cf) -- its middle, seen from the grip
		s.parts = {}
		for _, p in ipairs(m:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored = true
				if p.Transparency < 1 then
					table.insert(s.parts, { p = p, c = p.Color, m = p.Material, t = p.Transparency })
				end
			end
		end
		m.Parent = s.model
		s.piece = m
	end
	-- cf: where its middle goes. A weapon lies: tip to the right, flat side up; a crown stands.
	function s.put(cf)
		if s.piece then
			s.piece:PivotTo(cf * s.mid:Inverse())
		end
		s.pieceAt = cf
	end
	s.lie = job.slot == "crown" and CFrame.identity or CFrame.fromMatrix(Vector3.zero, v3(0, 1, 0), v3(1, 0, 0), v3(0, 0, -1))
	-- k: its heat (nil: as it will look for good), show 0..1
	function s.look(k, show)
		for _, x in ipairs(s.parts or {}) do
			x.p.Material = k and Enum.Material.Neon or x.m
			x.p.Color = k and heat(k) or x.c
			x.p.Transparency = 1 - (1 - (k and 0 or x.t)) * (show or 1)
		end
	end
	s.look(1, 0)
	s.put(base("f_anvil") * CFrame.new(0.2, 5.3, 0) * s.lie)
end
local function look(s, eye, see, fov, soft)
	s.toEye, s.toSee, s.toFov, s.soft = eye, see, fov, soft or 4
end
-- runs fn(t, dt) every frame until it returns true or HURRY is pressed
local function during(s, seconds, fn)
	local t, stop = 0, false
	local function each(dt)
		if not stop then
			t += dt
			stop = fn(t, dt) == true or t >= seconds
		end
	end
	table.insert(s.steps, each)
	while not stop and not s.skipped and s.model.Parent do
		task.wait()
	end
	table.remove(s.steps, table.find(s.steps, each))
	return t
end

-- What is written on the glass ------------------------------------------------------------------------------------------------
local STEPS = { { "Melt", "Crucible" }, { "Pour", "Mould" }, { "Hammer", "Hammer" }, { "Quench", "Quench" } }
-- the four steps at the top: done ones in the colour of how they went, the present one larger and gold
local function rail(s)
	local f = new("Frame", { Name = "Rail", BackgroundTransparency = 1, Size = UDim2.fromOffset(4 * 74, 66), Position = u2(0.5, 0, 0, 14), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 22, Parent = s.layer })
	local dots = {}
	for i, x in ipairs(STEPS) do
		local d = new("Frame", { Name = x[1], Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset((i - 0.5) * 74, 33), AnchorPoint = MID, ZIndex = 22, Parent = f })
		local card = K.card(d, C.grey)
		local ic = K.icon(d, x[2], UDim2.fromOffset(42, 42), UDim2.fromScale(0.5, 0.5), MID)
		ic.ZIndex = 23
		dots[i] = { d = d, card = card, ic = ic, k = new("UIScale", { Scale = 0.86, Parent = d }) }
	end
	return function(n, score)
		for i, x in ipairs(dots) do
			x.ic.ImageTransparency = i <= n and 0 or 0.5
			K.tween(x.k, 0.25, { Scale = i == n and 1.08 or 0.86 }, Enum.EasingStyle.Back)
			if i == n then
				x.card.set(C.gold)
			elseif score and i == n - 1 then
				-- how the last step went is a colour, no number
				x.card.set(score > 0.85 and rgb(255, 214, 110) or score > 0.6 and rgb(130, 220, 150) or score > 0.35 and rgb(150, 190, 255) or rgb(236, 100, 90))
			end
		end
	end
end
local function title(s, text, sub)
	local w = s.words
	local t = K.label(w, text, 42, u2(0, 0, 0, 88), u2(1, 0, 0, 48), WHITE, nil, 3)
	local b = K.label(w, sub, 21, u2(0, 0, 0, 134), u2(1, 0, 0, 28), rgb(255, 236, 200), nil, 2, K.Body)
	for _, x in ipairs({ t, b }) do
		x.ZIndex = 24
	end
	local k = new("UIScale", { Scale = 0.7, Parent = t })
	K.tween(k, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	return function()
		for _, x in ipairs({ t, b }) do
			local line = x:FindFirstChildOfClass("UIStroke")
			K.tween(x, 0.2, { TextTransparency = 1 })
			if line then
				K.tween(line, 0.2, { Transparency = 1 })
			end
		end
	end
end
-- a word that jumps up where something was done well or badly
local function word(s, text, color, pos)
	local l = K.label(s.words, text, 36, pos, UDim2.fromOffset(300, 46), color, nil, 3)
	l.AnchorPoint, l.ZIndex = MID, 30
	local k = new("UIScale", { Scale = 0.6, Parent = l })
	K.tween(k, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
	K.tween(l, 0.6, { Position = pos - UDim2.fromOffset(0, 46) }, Enum.EasingStyle.Quint)
	task.delay(0.35, function()
		K.tween(l, 0.25, { TextTransparency = 1 })
		K.tween(l:FindFirstChildOfClass("UIStroke"), 0.25, { Transparency = 1 })
		task.wait(0.3)
		l:Destroy()
	end)
end
-- A gauge standing at the right: a glass tube, a zone to stay in, a needle. set(needle, zone from, zone to, fill)
local function gauge(s, colors)
	local h = 300
	local f = K.field(new("Frame", { Name = "Gauge", Size = UDim2.fromOffset(66, h + 24), Position = u2(0.8, 0, 0.54, 0), AnchorPoint = MID, ZIndex = 24, Parent = s.words }))
	local tube = new("Frame", { BackgroundColor3 = WHITE, Size = UDim2.fromOffset(38, h), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, ZIndex = 25, Parent = f })
	K.corner(tube, 10)
	new("UIGradient", { Rotation = 90, Color = colors, Parent = tube })
	local cover = new("Frame", { BackgroundColor3 = C.deep, BackgroundTransparency = 0.12, Size = UDim2.fromScale(1, 0), ZIndex = 26, Parent = tube })
	K.corner(cover, 10)
	local zone = new("Frame", { Name = "Zone", BackgroundColor3 = WHITE, BackgroundTransparency = 0.72, Size = UDim2.fromOffset(52, 50), Position = u2(0.5, 0, 0, 0), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 27, Parent = tube })
	K.corner(zone, 8)
	local zl = K.stroke(zone, WHITE, 3)
	local needle = new("Frame", { Name = "Needle", BackgroundColor3 = WHITE, Size = UDim2.fromOffset(80, 9), AnchorPoint = MID, ZIndex = 29, Parent = tube })
	K.corner(needle, 4)
	K.stroke(needle, C.ink, 3)
	return function(v, a, b, filled, good)
		needle.Position = UDim2.fromScale(0.5, 1 - v)
		zone.Position, zone.Size = UDim2.fromScale(0.5, 1 - b), u2(0, 52, b - a, 0)
		cover.Size = UDim2.fromScale(1, filled and 1 - v or 0)
		zone.BackgroundTransparency = good and 0.45 or 0.75
		zl.Color = good and rgb(150, 255, 150) or WHITE
	end
end
local function ask(s, text)
	local b = new("Frame", { Name = "Ask", BackgroundColor3 = C.orange, Size = UDim2.fromOffset(260, 64), Position = u2(0.5, 0, 1, -26), AnchorPoint = Vector2.new(0.5, 1), ZIndex = 24, Parent = s.words })
	K.corner(b, 18)
	K.stroke(b, C.ink, 3)
	K.gradient(b, WHITE, rgb(205, 205, 215))
	K.label(b, text, 28, u2(), UDim2.fromScale(1, 1), WHITE, nil, 2.5).ZIndex = 25
	return b
end

-- 1. The ores go in, and the fire is kept where it belongs -------------------------------------------------------------------------
local function melt(s, job)
	if job.recipe then -- its own things go in now, not what was tried in the pot before: its own things go in now
		local list = {}
		for i, o in ipairs(job.ores or {}) do
			if i <= 4 then
				table.insert(list, { o.id, math.min(o.n, 4) })
			end
		end
		Scene.Pot({})
		during(s, 0.5, function() end)
		Scene.Pot(list)
		during(s, 0.7 + #s.lumps * 0.075, function() end)
	end
	look(s, v3(-1.2, 15, -6.4), v3(-0.4, 9, 2.6), 50, 2.6)
	during(s, 0.45, function() end)
	local hush = title(s, "Melt", "Hold to work the bellows. Keep the heat in the light")
	local set = gauge(s, ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 244, 214)), ColorSequenceKeypoint.new(0.3, rgb(255, 170, 60)), ColorSequenceKeypoint.new(0.65, rgb(190, 50, 26)), ColorSequenceKeypoint.new(1, rgb(44, 26, 40)) }))
	local hint = ask(s, "Hold")
	local v, speed, good, total, blow, breath = 0.3, 0, 0, 0, 0, 0
	local LAST = 5.2
	during(s, LAST, function(t, dt)
		local held = s.held
		speed += ((held and 1.15 or -0.95) - speed * 1.1) * dt * 2.1
		v = math.clamp(v + speed * dt, 0, 1)
		if v <= 0 or v >= 1 then
			speed *= 0.2
		end
		-- the light wanders, a little faster towards the end
		local mid = 0.6 + 0.16 * math.sin(t * 1.15 + 0.4) + 0.05 * math.sin(t * 2.7)
		local inside = math.abs(v - mid) < 0.125
		if t > 0.9 then
			total += dt
			good += inside and dt or math.max(0, 1 - (math.abs(v - mid) - 0.125) * 5) * 0.5 * dt
		end
		set(v, mid - 0.125, mid + 0.125, false, inside)
		s.heat = 0.25 + v * 0.85
		s.potL.Brightness = 0.2 + v * 0.9
		-- the ores glow, sink and become one
		s.sink = math.min(1, s.sink + dt * (0.1 + v * 0.3))
		s.rise = math.clamp((s.sink - 0.15) / 0.75, 0, 1)
		for _, x in ipairs(s.melts) do
			x.p.Color = heat(0.45 + v * 0.55)
		end
		-- the bellows go down while they are held and fill again
		blow += ((held and 1 or 0) - blow) * math.min(1, dt * 7)
		s.bellow.put(nil, CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(-13 * blow * (0.7 + 0.3 * math.sin(t * 9)))))
		breath -= dt
		if held and breath <= 0 then
			breath = 0.42
			Sound.Play("forge_bellow", 0.9 + v * 0.3, 0.4 + v * 0.2)
			Fx.Burst(at(0, 4, 6.5), { tex = V.flame, c1 = HOT, c2 = FIRE, c3 = rgb(120, 30, 20), size = 1.7, endSize = 0.4, speed = 9, life = 0.55, spread = 26, dir = v3(0, 0.7, -1), gravity = 7, count = 6 })
		end
		if hint and t > 2.2 then
			hint:Destroy()
			hint = nil
		end
	end)
	hush()
	-- whatever still swims is gone before it is poured
	s.sink, s.rise = 1, 1
	for _, x in ipairs(s.lumps) do
		x.p:Destroy()
	end
	table.clear(s.lumps)
	local score = s.skipped and 0.35 or math.clamp(good / math.max(0.1, total) * 1.08, 0, 1)
	W.words(s)
	return score
end

-- 2. The crucible comes over the mould and tips ---------------------------------------------------------------------------------------
local function pour(s, job)
	look(s, v3(-2.6, 11, -14), v3(-6.2, 7.4, -4.4), 52, 3.2)
	local table_ = base("f_moulds")
	local bed = table_ * CFrame.new(-0.4, 4.42, -1.35)
	s.put(bed * CFrame.new(0, -0.02, 0) * s.lie)
	local lip = table_ * v3(1.6, 6.4, -1.35)
	-- the pot is carried across on its chains
	s.hung = false
	local home = s.potCF
	local over = CFrame.new(lip) * CFrame.Angles(0, math.rad(14), 0) * CFrame.new(0, 0.77, 3.55)
	local function carry(k, tip)
		local cf = home:Lerp(over, k) + v3(0, math.sin(k * math.pi) * 1.4, 0)
		movePot(s, cf * CFrame.Angles(-tip, 0, math.sin(k * math.pi) * 0.12))
	end
	Sound.Play("forge_chain", 1, 0.5)
	during(s, 0.95, function(t)
		carry(U.smooth(t / 0.95), 0)
	end)
	local hush = title(s, "Pour", "Hold to pour, let go when the metal reaches the light")
	local set = gauge(s, ColorSequence.new(rgb(255, 236, 170), rgb(255, 120, 40)))
	local hint = ask(s, "Hold")
	local LOW, HIGH = 0.82, 0.93
	local v, flow, began, tip, idle, over_, splash = 0, 0, false, 0, 0, false, 0
	local stream = W.solid(s, "bar", v3(0.3, 1, 0.3), CFrame.new(lip), HOT, Enum.Material.Neon)
	stream.Transparency = 1
	during(s, 9, function(t, dt)
		local held = s.held and not over_
		if not began and t > 5 then
			held = true -- it will not wait for ever
		end
		began = began or held
		tip += ((held and 1 or 0) - tip) * math.min(1, dt * (held and 5 or 9))
		flow += ((held and 0.5 or 0) - flow) * math.min(1, dt * (held and 2.2 or 8))
		v = math.min(1.06, v + flow * dt)
		carry(1, math.rad(8 + 30 * tip))
		s.rise = math.clamp(1 - v * 0.9, 0.05, 1)
		local wide = flow * 1.1
		stream.Transparency = wide > 0.03 and 0 or 1
		local foot = bed * v3(2, 0, 0)
		stream.Size = v3(0.12 + wide, (lip - foot).Magnitude, 0.12 + wide)
		stream.CFrame = CFrame.lookAt((lip + foot) / 2, foot) * CFrame.Angles(math.pi / 2, 0, 0)
		stream.Color = heat(0.86 + 0.12 * math.sin(t * 30))
		set(math.min(v, 1), LOW, HIGH, true, v >= LOW and v <= HIGH)
		s.look(0.72 + 0.28 * math.min(1, flow * 3), math.clamp(v * 1.15, 0, 1))
		splash -= dt
		if wide > 0.1 and splash <= 0 then
			splash = 0.07
			Fx.Burst(foot, { tex = V.glow, c1 = HOT, c2 = FIRE, size = 0.3, endSize = 0, speed = 9, life = 0.5, spread = 60, dir = v3(0, 1, 0), gravity = -30, count = 3 })
		end
		if held and (s.poured or 0) < os.clock() then
			s.poured = os.clock() + 1.1
			Sound.Play("forge_pour", 0.9 + v * 0.25, 0.6, 1.2)
		end
		if v > 1.02 and not over_ then
			over_ = true
			Sound.Play("forge_spill", 1, 0.6)
			Fx.Burst(foot, { tex = V.glow, c1 = HOT, c2 = CHERRY, size = 0.5, endSize = 0, speed = 14, life = 0.8, spread = 80, dir = v3(0, 1, 0), gravity = -30, count = 26 })
			s.shake = 0.35
		end
		if began and not held and flow < 0.02 then
			idle += dt
		else
			idle = 0
		end
		-- a first drop is not a pour: with little in the mould it may be taken up again
		return idle > (v < 0.5 and 1.6 or 0.25)
	end)
	stream:Destroy()
	hush()
	if hint then
		hint:Destroy()
	end
	local score = s.skipped and 0.35 or v > 1.02 and 0.25 or v > HIGH and math.clamp(1 - (v - HIGH) * 6, 0.3, 1) or v < LOW and math.clamp(1 - (LOW - v) * 2.4, 0.05, 1) or 1
	if not s.skipped then
		word(s, score >= 1 and "Clean pour" or v > HIGH and "Too much" or v < LOW and "Too little" or "Good", score >= 1 and GOLD or score > 0.6 and C.ivory or rgb(236, 130, 110), UDim2.fromScale(0.5, 0.42))
	end
	Sound.Play("forge_chain", 1.1, 0.35)
	-- emptied, it goes back to its own frame and is out of the way
	s.rise = 0
	home = s.potHome
	during(s, 0.7, function(t)
		carry(1 - U.smooth(t / 0.7), math.rad(8 * (1 - t / 0.7)))
	end)
	movePot(s, s.potHome)
	W.words(s)
	return score
end

-- 3. The hammer: a ring closes, and the blow has to fall when it is shut -----------------------------------------------------------------
local BEAT = { 0.95, 1.6, 2.25, 2.65, 3.3, 3.7, 4.1, 4.9 } -- seconds; the last one is the big one
local function hammer(s, job)
	local block = base("f_anvil")
	local mid = block * CFrame.new(0.2, 5.34, 0)
	-- the bare iron, which becomes the piece blow by blow
	local bar = W.solid(s, "bar", v3(s.long and s.long * 0.8 or 4, 0.42, 0.7), mid, heat(1), Enum.Material.Neon)
	s.put(mid * s.lie)
	s.look(1, 0)
	look(s, v3(1.6, 9.6, -10.8), v3(0.7, 5.7, -1.4), 50, 3.4)
	local hush = title(s, "Hammer", "Strike when the ring closes")
	during(s, 0.5, function() end)
	local head = joint(s.st.f_anvil, "Hammer")
	-- where the hammer rests, raised, and down on the iron: its head is 4.4 up its handle
	local tool
	if #head.list == 0 then
		tool = W.solid(s, "bar", v3(1.1, 1.1, 2), mid, rgb(116, 120, 146))
	end
	local rings, done, sum, count = {}, 0, 0, #BEAT
	local cam = workspace.CurrentCamera
	local LEAD = 0.85
	local swing, side = 1, 0 -- 1 raised, 0 on the iron
	local struck = 0
	local gone = 0
	local function spot(i)
		return mid * v3((s.long or 5) * 0.36 * math.sin(i * 2.1) * (i == count and 0 or 1), 0.2, 0)
	end
	local function strike(i, q)
		local pos = spot(i)
		local big = i == count
		struck, side = 1, i
		done += 1
		sum += q * (big and 1.6 or 1)
		local r = rings[i]
		if r then
			r.f:Destroy()
			rings[i] = nil
		end
		local p2 = cam:WorldToViewportPoint(pos)
		local where = UDim2.fromScale(p2.X / cam.ViewportSize.X, p2.Y / cam.ViewportSize.Y - 0.1)
		if q > 0 then
			word(s, q >= 1 and "Perfect" or q > 0.5 and "Good" or "Off", q >= 1 and GOLD or q > 0.5 and rgb(170, 230, 180) or rgb(226, 160, 140), where)
			Sound.Play(big and q > 0.5 and "forge_last" or q >= 1 and "forge_perfect" or "forge_hit", 0.94 + i * 0.012, big and 1 or 0.5 + q * 0.35)
			local n = q >= 1 and 26 or 13
			Fx.Burst(pos, { tex = V.glow, c1 = WHITE, c2 = HOT, c3 = FIRE, size = 0.3, endSize = 0, speed = 24 + q * 12, life = 0.55, spread = 78, dir = v3(0, 1, -0.3), gravity = -42, drag = 1.4, count = n })
			Fx.Burst(pos, { tex = V.streak, c1 = HOT, c2 = FIRE, size = 0.6, endSize = 0.1, speed = 30, life = 0.28, spread = 80, dir = v3(0, 1, 0), gravity = -20, count = math.floor(n / 3) })
			Fx.Sprite(pos, V.gleam, HOT, 1, big and 9 or 4 + q * 2.4, 0.22, { alpha = 0.1 })
			Fx.Flat(CFrame.new(pos + v3(0, 0.1, 0)), V.ring, q >= 1 and GOLD or HOT, 0.6, big and 12 or 4.5 + q * 2, 0.35, { alpha = 0.35 })
			Fx.Flash(pos, FIRE, 14, 0.22)
			s.shake = big and 0.9 or 0.22 + q * 0.3
			if big and q > 0.5 then
				Epic.Punch(-7, 0.35)
				Epic.Lines(HOT, 0.35, 0.7)
			end
		else
			word(s, "Missed", rgb(226, 120, 104), where)
			Sound.Play("forge_miss", 1, 0.5)
		end
	end
	local tapsSeen = s.taps_
	during(s, BEAT[count] + 0.75, function(t, dt)
		-- the player's blow goes to the ring that is nearest to closing
		if s.taps_ ~= tapsSeen then
			tapsSeen = s.taps_
			local best, off
			for i, b in ipairs(BEAT) do
				if i > gone and (not off or math.abs(t - b) < off) then
					best, off = i, math.abs(t - b)
				end
			end
			if best and off < 0.32 then
				for i = gone + 1, best - 1 do
					strike(i, 0)
				end
				gone = best
				strike(best, off < 0.085 and 1 or off < 0.17 and 0.7 or 0.35)
			end
		end
		for i = gone + 1, count do
			local left = BEAT[i] - t
			if left < -0.2 then
				gone = i
				strike(i, 0)
			elseif left < LEAD and not rings[i] then
				local f = new("Frame", { Name = "Beat", BackgroundTransparency = 1, Size = UDim2.fromOffset(i == count and 118 or 88, i == count and 118 or 88), AnchorPoint = MID, ZIndex = 26, Parent = s.words })
				local core = new("Frame", { BackgroundColor3 = HOT, BackgroundTransparency = 0.78, Size = UDim2.fromScale(1, 1), ZIndex = 26, Parent = f })
				K.round(core)
				new("UIStroke", { Color = GOLD, Thickness = 4, Parent = core })
				local out = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, ZIndex = 27, Parent = f })
				new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = out })
				local line = new("UIStroke", { Color = WHITE, Thickness = 5, Parent = out })
				rings[i] = { f = f, out = out, line = line, core = core }
			end
			local r = rings[i]
			if r then
				local p2 = cam:WorldToViewportPoint(spot(i))
				r.f.Position = UDim2.fromScale(p2.X / cam.ViewportSize.X, p2.Y / cam.ViewportSize.Y)
				local k = math.clamp(left / LEAD, 0, 1)
				r.out.Size = UDim2.fromScale(1 + k * 1.9, 1 + k * 1.9)
				r.line.Transparency = math.clamp(k * 1.2 - 0.4, 0, 0.8)
				local shut = math.abs(left) < 0.085
				r.core.BackgroundTransparency = shut and 0.2 or 0.7
				r.line.Color = left < 0.17 and rgb(150, 255, 150) or WHITE -- now
			end
		end
		-- the hammer follows the blows: down in a blink, up again with weight
		struck = math.max(0, struck - dt / 0.34)
		local down = struck > 0.55 and 1 or struck / 0.55
		down = down * down * (3 - 2 * down)
		swing += ((1 - down) - swing) * math.min(1, dt * 26)
		local pos = spot(math.max(1, side))
		local goal = CFrame.new(pos) * CFrame.Angles(0, math.rad(-12), 0) * CFrame.new(0, 0.55, 0) * CFrame.Angles(math.rad(6 + 62 * swing), 0, math.rad(8 * swing)) * CFrame.new(0, 0.8 * swing, 0)
		if tool then
			tool.CFrame = goal
		else
			-- the sculpted one lies beside the anvil with its head up; its head is brought to the goal
			local at0 = head.list[1].at
			local headAt = at0:ToObjectSpace(block * CFrame.new(2.5, 2.4, -1.9) * CFrame.Angles(0, math.rad(30), 0) * CFrame.Angles(0, 0, math.rad(-16)) * CFrame.new(0, 4.4, 0))
			local want = goal * CFrame.Angles(math.rad(90), 0, 0) * headAt:Inverse()
			head.put(want * at0:Inverse())
		end
		-- iron grows cooler, and more and more itself
		local k = math.clamp(gone / count, 0, 1)
		s.form = (s.form or 0) + (k - (s.form or 0)) * math.min(1, dt * 6)
		local h = 1 - 0.28 * t / BEAT[count] + struck * 0.12
		bar.Color = heat(math.min(1, h))
		bar.Transparency = math.clamp(s.form * 1.35 - 0.1, 0, 1)
		bar.Size = v3((s.long or 5) * (0.8 + 0.15 * s.form), 0.42 - 0.26 * s.form, 0.7 + 0.25 * s.form - struck * 0.05)
		s.look(math.min(1, h), math.clamp(s.form * 1.3 - 0.12, 0, 1))
		s.workL.Brightness = 0.4 + struck * 1.1
	end)
	bar:Destroy()
	s.look(0.72, 1)
	hush()
	if tool then
		tool:Destroy()
	else
		during(s, 0.25, function(t)
			local x = head.list[1]
			head.put(x.p:GetPivot():Lerp(x.at, math.min(1, t * 8)) * x.at:Inverse())
		end)
		head.put()
	end
	W.words(s)
	return s.skipped and 0.35 or math.clamp(sum / (count + 0.6), 0, 1)
end

-- 4. Into the water, when the red is right --------------------------------------------------------------------------------------------------
local function quench(s, job)
	local bath = base("f_quench")
	local up, down = bath * CFrame.new(0, 5.1, 0), bath * CFrame.new(0, 2.7, 0)
	look(s, v3(8.6, 9.4, -14.2), v3(8, 5.4, -5), 48, 3.6)
	local from = s.pieceAt
	local hang = job.slot == "crown" and CFrame.identity or CFrame.Angles(0, 0, math.rad(-6))
	during(s, 0.75, function(t)
		local k = U.smooth(t / 0.75)
		s.put(from:Lerp(up * s.lie * hang, k) + v3(0, math.sin(k * math.pi) * 2.4, 0))
	end)
	local hush = title(s, "Quench", "Let it cool to cherry red, then tap")
	-- the colours of cooling iron, from left to right, and a mark that runs along them
	local f = K.field(new("Frame", { Name = "Heat", Size = UDim2.fromOffset(520, 62), Position = u2(0.5, 0, 1, -30), AnchorPoint = Vector2.new(0.5, 1), ZIndex = 24, Parent = s.words }))
	local tube = new("Frame", { BackgroundColor3 = WHITE, Size = u2(1, -24, 0, 36), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, ZIndex = 25, Parent = f })
	K.corner(tube, 10)
	local keys = {}
	for i = 0, 10 do
		keys[i + 1] = ColorSequenceKeypoint.new(i / 10, heat(1 - i / 10))
	end
	new("UIGradient", { Color = ColorSequence.new(keys), Parent = tube })
	local A, B = 0.36, 0.47 -- cherry
	local zone = new("Frame", { Name = "Zone", BackgroundColor3 = WHITE, BackgroundTransparency = 0.7, Size = u2(B - A, 0, 0, 48), Position = UDim2.fromScale(1 - B, 0.5), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 26, Parent = tube })
	K.corner(zone, 8)
	K.stroke(zone, WHITE, 3)
	local mark = new("Frame", { Name = "Needle", BackgroundColor3 = WHITE, Size = UDim2.fromOffset(9, 66), AnchorPoint = MID, Position = UDim2.fromScale(0, 0.5), ZIndex = 28, Parent = tube })
	K.corner(mark, 4)
	K.stroke(mark, C.ink, 3)
	local h, seen, hit = 0.95, s.taps_, nil
	during(s, 4, function(t, dt)
		h -= dt * (0.17 + 0.1 * t)
		mark.Position = UDim2.fromScale(1 - math.max(0, h), 0.5)
		s.look(math.max(0, h), 1)
		s.put(up * CFrame.new(0, math.sin(t * 2) * 0.08, 0) * s.lie * hang)
		s.workL.Parent.Position = up.Position + v3(0, 1, -2)
		s.workL.Color, s.workL.Brightness = heat(math.max(0, h)), 1.1 * math.max(0, h)
		if t < 0.25 then
			seen = s.taps_
		elseif s.taps_ ~= seen or h <= 0.02 then
			hit = h
			return true
		end
	end)
	hush()
	hit = hit or 0
	local mid = (A + B) / 2
	local score = s.skipped and 0.35 or hit >= A and hit <= B and 1 or math.clamp(1 - (math.abs(hit - mid) - 0.055) * 3.2, 0.05, 0.95)
	if not s.skipped then
		word(s, score >= 1 and "Cherry red" or hit > B and "Too hot" or "Too cold", score >= 1 and GOLD or C.ivory, UDim2.fromScale(0.5, 0.4))
	end
	-- down it goes
	local here, wet = s.pieceAt, false
	local top = bath * v3(0, 3.4, 0)
	during(s, 0.55, function(t)
		local k = math.min(1, t / 0.2)
		s.put(here:Lerp(down * s.lie * hang, k * k))
		if k >= 1 and not wet then
			wet = true
			Sound.Play("forge_quench", 1, 0.9)
			s.shake = 0.4
			Fx.Burst(top, { tex = V.smoke, c1 = rgb(236, 244, 255), c2 = rgb(170, 190, 214), size = 3.6, grow = 2.2, alpha = 0.35, speed = 14, life = 1.5, spread = 46, dir = v3(0, 1, 0), gravity = 6, drag = 2, count = 24, emit = 0.1 })
			Fx.Burst(top, { tex = V.glow, c1 = rgb(200, 246, 255), c2 = rgb(90, 200, 255), size = 0.5, endSize = 0, speed = 22, life = 0.7, spread = 50, dir = v3(0, 1, 0), gravity = -40, count = 26 })
			Fx.Flat(CFrame.new(top), V.ring, rgb(190, 246, 255), 1, 11, 0.6, { alpha = 0.3 })
		end
		if wet then
			s.look(math.max(0, 0.4 - (t - 0.2) * 1.4), 1)
		end
	end)
	return score
end

-- What became of it ------------------------------------------------------------------------------------------------------------------------
local LINE = 27
local ICON = { dmg = "Damage", chi = "Chi", strike = "Strike", tech = "Techniques", ult = "Ult", summon = "Summons", crit = "Crit", critdmg = "Critdmg", health = "Health", coins = "Coin", luck = "Luck", spirit = "Spirit", guard = "Guard", brk = "Break" }
local function plate(s, def, made, r, index, before)
	local w = W.words(s)
	local d = State.data
	local list = Forge.Lines(def, Forge.RealmOf(def, d), 0, made and made.q or result.q or Forge.Plain)
	local soul = def.soul and Talismans.SoulById[def.soul]
	local say = soul and soul.name .. ": " .. soul.text or index == 1 and "The mix or the hand was wrong. Melt it and try another way" or before and (before >= result.q and "The one you had was better and stays" or "Better than the one you had") or nil
	local y = 122 + #list * LINE
	local tall = y + (say and 52 or 8) + 78
	local f = K.field(new("Frame", { Name = "Result", Size = UDim2.fromOffset(384, tall), Position = u2(1, 420, 0.5, 6), AnchorPoint = Vector2.new(1, 0.5), ZIndex = 30, Parent = w }))
	local edge = f:FindFirstChildOfClass("UIStroke")
	edge.Color, edge.Thickness = r[3], 4
	K.tween(f, 0.35, { Position = u2(1, -34, 0.5, 6) }, Enum.EasingStyle.Quint)
	local LEFT = Enum.TextXAlignment.Left
	local rankL = K.label(f, r[2], index >= 7 and 46 or 40, u2(0, 24, 0, 10), u2(1, -40, 0, 50), r[3]:Lerp(WHITE, 0.15), LEFT, 3)
	local name = K.label(f, def.name, 24, u2(0, 24, 0, 58), u2(1, -40, 0, 30), C.ivory, LEFT, 2)
	local sub = K.label(f, def.made and def.name ~= def.sub and def.sub or def.made and "Your own work" or def.realm and Config.Zones[def.realm].name or "", 16, u2(0, 24, 0, 86), u2(1, -40, 0, 22), C.soft, LEFT, 0, K.Body)
	for _, t in ipairs({ rankL, name, sub }) do
		t.TextWrapped, t.ZIndex = false, 31
	end
	for i, l in ipairs(list) do
		local ic = K.icon(f, ICON[l[1]], UDim2.fromOffset(24, 24), u2(0, 24, 0, 116 + (i - 1) * LINE))
		local t = K.label(f, Talismans.Text(l[1], l[2]), 19, u2(0, 56, 0, 115 + (i - 1) * LINE), u2(1, -70, 0, LINE), i == 1 and C.gold or C.ivory, LEFT, 0, K.Body)
		ic.ZIndex, t.ZIndex, t.TextWrapped = 31, 31, false
		ic.ImageTransparency, t.TextTransparency = 1, 1
		task.delay(0.25 + i * 0.09, function()
			K.tween(ic, 0.25, { ImageTransparency = 0 })
			K.tween(t, 0.25, { TextTransparency = 0 })
		end)
	end
	if say then
		K.label(f, say, 16, u2(0, 24, 0, y), u2(1, -44, 0, 44), soul and soul.c or C.soft, LEFT, 0, K.Body).ZIndex = 31
	end
	-- what to do with it: worn at once, or put on the rack; scrap is best melted down again
	local bad = index <= 2 and result.made ~= nil
	local row = new("Frame", { Name = "Choice", BackgroundTransparency = 1, Size = UDim2.fromOffset(330, 62), Position = u2(0.5, 0, 1, -72), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 32, Parent = f })
	for i, x in ipairs({ bad and { "Melt it down", C.orange, "melt" } or { "Wear it", C.green, "wear" }, { "Keep it", C.blue, "keep" } }) do
		local b = K.button({ Parent = row, Size = UDim2.fromOffset(158, 58), Position = UDim2.fromOffset((i - 1) * 170, 0), Color = x[2], Text = x[1], TextSize = 22, OnClick = function()
			s.choice = x[3]
		end })
		b.frame.Name, b.frame.Visible = x[3], false
		task.delay(1, function()
			b.frame.Visible = true
			local k = b.frame:FindFirstChildOfClass("UIScale")
			k.Scale = 0.7
			K.tween(k, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end
end

local function reveal(s, job)
	local def = result.made and Forge.MadeDef(result.id, result.made) or Forge.ItemById[result.id] or job.model
	local r, index = Forge.Rank(result.q or Forge.Plain)
	local tone = index >= 4 and r[3] or rgb(170, 160, 160)
	local great, wonder = index >= 7, index >= 8
	W.flash(s, rgb(8, 5, 12), 1, 0.7)
	-- the smithy steps back; only the anvil and what lies on it are in the light
	s.steps = {}
	s.heat = 0.2
	local foot = v3(0.6, 0.7, -1.6)
	local stand = v3(0.6, great and 9.4 or 8.6, -1.6)
	s.eye, s.nowEye = v3(-0.2, 7.4, -16), v3(-0.2, 7.4, -16)
	s.see, s.nowSee = v3(0, 7.6, -1.6), v3(0, 7.6, -1.6)
	look(s, v3(-0.6, 8.8, -12.4), v3(-0.6, stand.Y - 0.3, -1.6), 50, 1.6)
	s.fovNow = 58
	s.workL.Parent.Position, s.workL.Color, s.workL.Brightness = at(0.6, 11, -7), WHITE, 0.6
	local turn, rise = 0, 0
	local lie = base("f_anvil") * CFrame.new(0.2, 5.34, 0) * s.lie
	local open = CFrame.new(HOME * stand) * CFrame.Angles(0, math.rad(200), 0)
	local dead = false
	s.put(lie)
	s.look(nil, 1)
	-- a dark shape against the light, until it is known what it is
	local function shadow(k)
		for _, x in ipairs(s.parts or {}) do
			x.p.Material = k > 0.5 and Enum.Material.SmoothPlastic or x.m
			x.p.Color = x.c:Lerp(rgb(10, 8, 16), k)
		end
	end
	shadow(1)
	Sound.Play("forge_rise", great and 0.85 or 1, 0.7)
	table.insert(s.steps, function(dt)
		if dead then
			return
		end
		turn += dt * (0.6 + 2.2 * (1 - rise))
		rise = math.min(1, rise + dt / 1.5)
		local k = U.smooth(rise)
		s.put(lie:Lerp(open * CFrame.Angles(0, turn, 0), k) + v3(0, math.sin(s.t * 1.7) * 0.12 * k, 0))
	end)
	U.gather(HOME * stand, 9, 1.4, { c1 = tone, c2 = WHITE })
	during(s, 1.5, function() end)
	s.skipped = false

	local pos, floor = HOME * stand, HOME * foot
	shadow(0)
	s.look(nil, 1)
	W.flash(s, tone:Lerp(WHITE, 0.5), index == 1 and 0.15 or 0.25 + index * 0.06, 0.4 + index * 0.05)
	if index == 1 then
		-- it cracks, and what is left falls on the anvil
		dead = true
		Sound.Play("forge_break", 0.9, 0.9)
		s.shake = 0.5
		Fx.Debris(pos, rgb(90, 86, 96), Enum.Material.Metal, 10, 0.5)
		Fx.Burst(pos, { tex = V.smoke, c1 = rgb(120, 110, 116), c2 = rgb(50, 44, 52), size = 2.4, grow = 2, alpha = 0.3, speed = 7, life = 1.4, spread = 180, gravity = 2, drag = 2, count = 16, emit = 0 })
		for _, x in ipairs(s.parts or {}) do
			x.p.Color = x.c:Lerp(rgb(70, 62, 66), 0.65)
		end
		local a = s.pieceAt
		local b = base("f_anvil") * CFrame.new(0.4, 5.6, 0) * CFrame.Angles(0, 0.5, 0.16) * s.lie
		table.insert(s.steps, function(dt)
			s.drop = math.min(1, (s.drop or 0) + dt / 0.42)
			local k = s.drop * s.drop
			s.put(a:Lerp(b, k))
			if s.drop >= 1 and not s.fell then
				s.fell = true
				Sound.Play("forge_miss", 0.7, 0.8)
				s.shake = 0.3
			end
		end)
	else
		Sound.Play(wonder and "forge_wonder" or great and "forge_great" or index >= 5 and "forge_fine" or "forge_plain", 1, 0.9)
		Fx.Sprite(pos, V.gleam, tone:Lerp(WHITE, 0.4), 2, 7 + index * 1.6, 0.5, { alpha = 0.05, z = -1 })
		if index >= 4 then
			Fx.Sprite(pos, V.rays, tone, 5, 11 + index, 2.6, { alpha = 0.45, spin = 30, hold = 0.4, z = -3 })
			Fx.Flat(CFrame.new(floor + v3(0, 0.2, 0)), V.ring, tone, 2, 10 + index * 2, 0.7, { alpha = 0.25 })
			Fx.Burst(pos, { tex = V.glow, c1 = WHITE, c2 = tone, size = 0.4, endSize = 0, speed = 12, life = 1.1, spread = 180, gravity = -6, drag = 2, count = 10 + index * 4 })
			s.shake = 0.1 + index * 0.05
		end
	end
	if great then
		-- a pillar of light: from the floor through the roof into the sky
		Impact.Show("burst", { at = pos, models = { s.piece }, c1 = tone, c2 = WHITE })
		Epic.Lines(tone, 0.8, 0.9)
		Epic.Punch(12, 0.6)
		if wonder then
			for _, n in ipairs({ "f_hall", "f_rack", "f_brew", "f_furnace", "f_crucible", "f_moulds", "f_quench" }) do
				if s.st[n] then
					s.st[n]:Destroy()
				end
			end
			look(s, v3(-1.4, 6.2, -20), v3(-1.4, 12.5, -1.6), 58, 1.2)
		else
			look(s, v3(-1.2, 7.4, -17), v3(-1.2, 10.4, -1.6), 54, 1.4)
		end
		local kinds = index == 9 and { rgb(255, 150, 200), rgb(150, 210, 255), rgb(255, 226, 150) } or { tone }
		local wide = index == 7 and 7 or index == 8 and 10 or 13
		local beat = 0
		local function column(first)
			for i, c in ipairs(kinds) do
				Fx.Shaft(floor, 90, wide * (1.1 - i * 0.16), first and 2.2 or 1.8, c, { alpha = first and 0.12 or 0.3, hold = 0.55, from = first and 0.1 or 0.9, z = -4 - i, hot = 0.7 })
			end
			Fx.Shaft(floor, 90, wide * 0.3, first and 2.2 or 1.8, WHITE, { alpha = 0.2, hold = 0.5, from = first and 0.1 or 0.9, z = -3 })
		end
		column(true)
		U.rising(floor, 9, 6, { c1 = tone, c2 = WHITE })
		for i = 0, 3 do
			Fx.After(i * 0.16, function()
				Fx.Flat(CFrame.new(floor + v3(0, 0.3 + i * 0.1, 0)), i % 2 == 0 and V.ring or V.ripple, i % 2 == 0 and tone or WHITE, 3, 26 + i * 9, 1, { alpha = 0.2 })
			end)
		end
		table.insert(s.steps, function(dt)
			beat += dt
			if beat > 1.1 then
				beat = 0
				column(false)
				Fx.Flat(CFrame.new(floor + v3(0, 0.3, 0)), V.ring, tone, 3, 24, 1.2, { alpha = 0.55 })
				Fx.Burst(pos, { tex = V.star, c1 = WHITE, c2 = tone, size = 0.7, endSize = 0, speed = 5, life = 1.8, spread = 180, gravity = 3, drag = 1, count = index * 2 })
			end
		end)
		s.shake = 1
	else
		look(s, v3(-0.6, 8.6, -11.6), v3(-0.6, stand.Y - 0.3, -1.6), 48, 1.4)
	end
	during(s, great and 0.9 or 0.35, function() end)
	plate(s, def, result.made, r, index, result.before)
	local seen
	during(s, 60, function(t)
		if t < 1.1 then
			seen = s.keys_
		elseif seen ~= s.keys_ then
			s.choice = s.choice or "keep" -- Space, or A on a pad
		end
		return s.choice ~= nil
	end)
	return result.id, s.choice
end

-- The smithy opens. keep: a window stays open over it.
local function enter(keep)
	local root, gui = K.root("Smithy", 40) -- see Scene.Front
	pcall(function()
		gui.ScreenInsets = Enum.ScreenInsets.None -- the rings lie on places of the picture
	end)
	local layer = new("Frame", { Name = "Layer", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Active = true, Parent = root })
	local s = W.open(nil, layer, keep)
	live = s
	s.gui, s.links = gui, {}
	s.taps_, s.keys_, s.held = 0, 0, false
	s.skip:FindFirstChildWhichIsA("TextLabel").Text = "HURRY  >>"
	s.skip.Visible = false
	local function mine(input)
		local t = input.UserInputType
		return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA
	end
	s.links[1] = UserInputService.InputBegan:Connect(function(input)
		if mine(input) then
			s.held = true
			s.taps_ += 1
			s.keys_ += (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA) and 1 or 0
		end
	end)
	s.links[2] = UserInputService.InputEnded:Connect(function(input)
		if mine(input) then
			s.held = false
		end
	end)
	local ok, err = pcall(build, s)
	if not ok then
		warn("[Forge]", err)
	end
	s.flash.BackgroundTransparency = 0
	K.tween(s.flash, 0.6, { BackgroundTransparency = 1 })
	return s, ok
end
local function leave(s)
	live = nil
	for _, l in ipairs(s.links) do
		l:Disconnect()
	end
	W.flash(s, rgb(6, 4, 10), 1, 0.5)
	W.close(s)
	K.tween(s.flash, 0.4, { BackgroundTransparency = 1 })
	task.delay(0.45, function()
		s.gui:Destroy()
	end)
end

-- To the pot. Returns false where there is no time for it (another scene, a fight).
function Scene.Enter()
	if State.forging or State.casting and not live then
		return false
	elseif live then
		return true
	end
	enter(true)
	return true
end
-- Which of the two is touched: the smithy with its pot (front), or the window that stands before it. The smithy takes every tap
-- on the screen, so it has to lie UNDER the window then (Menus is 10), or nothing in the window can be pressed any more.
local FRONT, BEHIND = 40, 5
function Scene.Live()
	return live ~= nil
end
function Scene.Front(on)
	if live then
		live.gui.DisplayOrder = on and FRONT or BEHIND
	end
end
function Scene.Leave()
	if live and not State.forging then
		leave(live)
	end
end

-- job: name, kind, slot, model (a definition of Shared.Forge), c, ores { { c, n, id } }, finish(scores) -> ok, stop()
function Scene.Play(job)
	if State.forging or State.casting and not live then
		job.stop()
		return nil
	end
	State.forging = true
	result = nil
	local s = live or enter()
	Scene.Front(true)
	local made, choice
	local ok, err = pcall(function()
		s.skipped = false
		s.skip.Visible = true
		bring(s, job)
		local point = rail(s)
		local scores = {}
		point(1)
		scores.melt = melt(s, job)
		point(2, scores.melt)
		scores.pour = pour(s, job)
		point(3, scores.pour)
		scores.hammer = hammer(s, job)
		point(4, scores.hammer)
		scores.quench = quench(s, job)
		point(5, scores.quench)
		Scene.last = scores
		s.skipped = false
		-- the server says what it is
		if job.finish(scores) then
			local t = os.clock()
			while not result and os.clock() - t < 4 do
				task.wait()
			end
		end
		s.layer.Rail:Destroy()
		s.skip.Visible = false
		if result then
			made, choice = reveal(s, job)
		end
	end)
	if not ok then
		warn("[Forge]", err)
		if not result then
			job.stop()
		end
		made = made or result and result.id
	end
	State.forging = nil
	leave(s)
	return made, choice
end

State.On("Fx:Crafted", function(id, q, before, made)
	if State.forging then
		result = { id = id, q = q, before = before, made = made }
	end
end)

return Scene
