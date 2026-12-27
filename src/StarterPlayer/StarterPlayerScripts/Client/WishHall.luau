-- StarterPlayer.StarterPlayerScripts.Client.WishHall (ModuleScript)
-- Where a guardian, a beast or a summon steps into the light: a dark hall, one lamp, a shape in it. The eye comes near,
-- the glass between it and them cracks and breaks, and the great window behind them takes their colour.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local Epic = require(script.Parent.Epic)
local Rig = require(script.Parent.Rig)
local Alive = require(script.Parent.Alive)
local Cosmetics = require(script.Parent.Cosmetics)
local W = require(script.Parent.WishKit)
local new, C = K.new, K.C
local V, F, STILL, WHITE, INK, UP, rnd, polar, smooth, span = U.V, U.F, U.STILL, U.WHITE, U.INK, U.UP, U.rnd, U.polar, U.smooth, U.span
local rgb = Color3.fromRGB
local u2, MID = UDim2.new, Vector2.new(0.5, 0.5)
local LEFT = Enum.TextXAlignment.Left
local panel, solid, sound, flash, shoot, wait, PIC, TONE, UPRIGHT = W.panel, W.solid, W.sound, W.flash, W.shoot, W.wait, W.PIC, W.TONE, W.UPRIGHT
local Assets = ReplicatedStorage:WaitForChild("Assets")

local Hall = {}
local HALL = W.HOME - Vector3.new(0, 800, 0)
local REST = -0.24 -- the angle from which the eye looks in the end
local RINGS = { void = true, moon = true, soul = true, eclipse = true } -- blows whose burst is a ring: it would hang in front of them
local SIZE = { guardian = 24, beast = 17, summon = 11 }

-- the hall, dark; light(seconds) puts the lamps on
local function build(s, H, tone, hue, k)
	local h = { bits = {}, eyes = {} }
	local stone = hue:Lerp(rgb(30, 30, 54), 0.86)
	solid(s, "disc", Vector3.new(1, H * 22, H * 22), CFrame.new(HALL - UP * 0.5) * CFrame.Angles(0, 0, math.pi / 2), hue:Lerp(rgb(9, 9, 20), 0.93)).Reflectance = 0.1
	local step, at = W.piece(s, "hallsteps", H * 0.115, H * 0.10, stone:Lerp(WHITE, 0.08))
	step.CFrame = CFrame.new(HALL) * at
	h.spot = HALL + UP * H * 0.09
	-- two rows of pillars that lead to the window
	for i = 1, s.low and 3 or 5 do
		for x = -1, 1, 2 do
			local p, off = W.piece(s, "hallpillar", H * 0.16, H * 0.30, stone)
			p.CFrame = CFrame.new(HALL + Vector3.new(x * H * 1.62, 0, H * (2.6 - i * 0.95))) * off
		end
	end
	W.walls(s, CFrame.new(HALL + Vector3.new(0, H * 1.9 - 4, -H * 0.9)), Vector3.new(H * 3.1, H * 2, H * 5.4), hue:Lerp(rgb(8, 7, 18), 0.94))
	-- the window stands where the last look will fall
	local back = CFrame.new(HALL) * CFrame.Angles(0, REST * 0.8, 0) * CFrame.new(0, H * 1.0, -H * 2.7)
	-- clouds on the other side too, for the moment the eye swings round
	local other = panel(s, CFrame.new(HALL + Vector3.new(0, H, H * 4.3)) * CFrame.Angles(0, math.pi, 0) * UPRIGHT, H * 8, H * 8, PIC.ring_c, hue:Lerp(tone, 0.3), 0, 0.8)
	table.insert(s.spins, { other, 6 })
	-- the clouds one came through still turn round the window
	h.sky, _, h.skyG = panel(s, back * CFrame.new(0, 0, -H * 0.5) * UPRIGHT, H * 7.4, H * 7.4, PIC.ring_b, hue:Lerp(tone, 0.4), 0.1, 0.3)
	h.halo = panel(s, back * CFrame.new(0, 0, -0.6) * UPRIGHT, H * 5.4, H * 5.4, V.glow, tone, 0.9, 1.4)
	h.rose, _, h.roseG = panel(s, back * UPRIGHT, H * 2.9, H * 2.9, PIC.rose, hue:Lerp(tone, 0.5):Lerp(WHITE, 0.2), 0.72, 0.5)
	h.sign = panel(s, CFrame.new(h.spot + UP * 0.12), H * 1.9, H * 1.9, k >= 3 and STILL.crownseal or STILL.sigil, tone, 0.94, 1.6)
	h.pool = panel(s, CFrame.new(HALL + UP * 0.12), H * 6, H * 6, V.glow, tone, 0.95, 1.1)
	h.rays = panel(s, CFrame.new(HALL + Vector3.new(0, H * 0.75, -H * 1.3)) * UPRIGHT, H * 3.6, H * 3.6, V.rays, tone, 1, 1.5)
	table.insert(s.spins, { h.sign, 14 })
	table.insert(s.spins, { h.rays, 8 })
	table.insert(s.spins, { h.sky, -3 })
	table.insert(s.spins, { h.rose, 1.6 })
	-- shafts of light that fall through the window
	h.shafts = {}
	for i = -1, 1 do
		local a = CFrame.new(HALL + Vector3.new(i * H * 0.8, H * 0.95, -H * 1.35)) * CFrame.Angles(-math.rad(52), 0, 0)
		h.shafts[i + 2] = panel(s, a * UPRIGHT, H * 0.7, H * 3.6, V.beam, tone:Lerp(WHITE, 0.35), 1, 1.2)
	end
	if k == 4 then
		h.sun = panel(s, back * CFrame.new(0, 0, 1.4) * UPRIGHT, H * 1.75, H * 1.75, F.eclipse.id, rgb(255, 196, 90), 1, 2.6, true)
	end
	function h.light(seconds)
		K.tween(h.rose, seconds, { ImageTransparency = 0 })
		K.tween(h.roseG, seconds, { Brightness = k == 4 and 2.1 or 2.4 })
		K.tween(h.skyG, seconds, { Brightness = 1.15 })
		K.tween(h.halo, seconds, { ImageTransparency = 0.25 })
		K.tween(h.sign, seconds, { ImageTransparency = 0.2 })
		K.tween(h.pool, seconds, { ImageTransparency = 0.55 })
		K.tween(h.rays, seconds, { ImageTransparency = 0.45 })
		for _, x in ipairs(h.shafts) do
			K.tween(x, seconds, { ImageTransparency = 0.62 })
		end
		if h.sun then
			K.tween(h.sun, seconds, { ImageTransparency = 0 })
		end
	end
	-- splinters that hang in the air round the figure and sink
	function h.glass(n)
		for i = 1, n do
			local a, r = i * 2.4, H * (0.62 + 0.75 * (i * 0.618 % 1))
			local px = H * rnd(0.07, 0.2)
			local im, p = panel(s, CFrame.new(HALL), px, px, PIC.shards, i % 2 == 0 and WHITE or tone:Lerp(WHITE, 0.4), 0, 1.7)
			im.ImageRectSize, im.ImageRectOffset = Vector2.new(256, 256), Vector2.new(i % 4 * 256, i // 4 % 4 * 256)
			h.bits[i] = { im = im, p = p, x = math.cos(a) * r, z = math.sin(a) * r, y = H * (0.25 + 1.15 * (i * 0.37 % 1)), k = i, v = rnd(0.7, 1.3), g = p:FindFirstChildOfClass("SurfaceGui") }
			-- seen from both sides
			local other = h.bits[i].g:Clone()
			other.Face = Enum.NormalId.Bottom
			other.Parent = p
		end
	end
	local t = 0
	function h.step(dt)
		t += dt
		for _, f in ipairs(h.eyes) do
			f()
		end
		for _, b in ipairs(h.bits) do
			b.y -= dt * H * 0.03 * b.v * (1 + 7 * math.max(0, 0.55 - (t - (b.t0 or t))))
			b.t0 = b.t0 or t
			if b.y < H * 0.05 then
				b.y = H * 1.4
			end
			b.p.CFrame = CFrame.new(HALL + Vector3.new(b.x, b.y, b.z)) * CFrame.Angles(t * 0.5 * b.v + b.k, b.k * 1.7 + t * 0.35, t * 0.6)
		end
	end
	return h
end

-- where the face is, in studs over the feet, for a figure H high
local function faceOf(group, id, H)
	local m = Assets[group] and Assets[group]:FindFirstChild(id)
	local head = m and m:FindFirstChild("Head", true)
	local high = m and m:GetAttribute("Height")
	if head and high and high > 0 then
		local d = (head.Position - m:GetPivot().Position) / high
		return Vector3.new(-d.X, d.Y + 0.03, -d.Z) * H -- the model looks along -z, on the stage it looks along +z
	end
	return Vector3.new(0, 0.8 * H, 0)
end

-- Words ---------------------------------------------------------------------------------------------------------------
-- a line of words that is written from the left
local function wipe(o, delay, seconds)
	local g = new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.62, 1), NumberSequenceKeypoint.new(1, 1) }), Offset = Vector2.new(-1, 0), Parent = o })
	task.delay(delay, function()
		if o.Parent then
			K.tween(g, seconds, { Offset = Vector2.new(0.6, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			task.delay(seconds + 0.05, function()
				g:Destroy()
			end)
		end
	end)
end
local function slide(o, to, delay, seconds, from)
	o.Position = to + UDim2.fromOffset(from or -80, 0)
	task.delay(delay, function()
		if o.Parent then
			K.tween(o, seconds or 0.6, { Position = to }, Enum.EasingStyle.Quint)
		end
	end)
end

local SORT = { guardian = "SPIRIT GUARDIAN", beast = "SPIRIT BEAST", summon = "SUMMON" }
local function caption(s, r, look, tone, delay)
	local k = W.rank(r)
	local def = look.def
	local w = W.words(s)
	-- the words need a quiet ground
	local shade = new("Frame", { BackgroundColor3 = INK, BackgroundTransparency = 1, Size = u2(0, 1000, 1, 300), Position = u2(0, -300, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Parent = w })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0.12), NumberSequenceKeypoint.new(1, 1) }), Parent = shade })
	K.tween(shade, 0.8, { BackgroundTransparency = 0.25 })
	local x = 64
	local function line(text, size, y, h, color, font, late)
		local t = K.label(w, text, size, UDim2.new(), UDim2.fromOffset(900, h), color, LEFT, 0, font)
		t.TextTransparency = 1
		task.delay(delay + late, function()
			t.TextTransparency = 0
		end)
		t.TextWrapped, t.ZIndex = false, 3
		wipe(t, delay + late, 0.5)
		slide(t, u2(0, x, 0.5, y), delay + late, 0.6)
		return t
	end
	-- its own sign
	local art = r.kind == "guardian" and K.Icons.UltArt[look.figure or r.id]
	if art then
		local e = K.emblem(w, art, def.c1, def.c2 or def.c1, 74, u2(0, x, 0.5, -150), Vector2.zero)
		local f = typeof(e) == "Instance" and e or e.frame
		local sc = new("UIScale", { Scale = 0, Parent = f })
		task.delay(delay, function()
			if f.Parent then
				K.tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
			end
		end)
	end
	local y = -64
	line((look.rarity or ""):upper() .. "   " .. SORT[r.kind], 17, y, 26, tone:Lerp(WHITE, 0.25), W.WIDE, 0.05)
	line(look.name, #look.name > 23 and 56 or 70, y + 22, 82, WHITE, W.TITLE, 0.1) -- a long one stays clear of the figure
	-- a hairline that runs out into the dark
	local rule = new("Frame", { BackgroundColor3 = tone:Lerp(WHITE, 0.3), BorderSizePixel = 0, Size = UDim2.fromOffset(0, 3), Position = u2(0, x, 0.5, y + 108), ZIndex = 3, Parent = w })
	new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = rule })
	task.delay(delay + 0.2, function()
		if rule.Parent then
			K.tween(rule, 0.7, { Size = UDim2.fromOffset(560, 3) }, Enum.EasingStyle.Quint)
		end
	end)
	W.starRow(w, W.STARS[k], tone, 46, u2(0, x - 4, 0.5, y + 124), nil, delay + 0.35).ZIndex = 3
	if look.word then
		line(look.word, 24, y + 176, 32, tone:Lerp(WHITE, 0.55), W.BODY, 0.3)
	end
	local more = r.full and "Every star reached:  +" .. Config.Gate.full.souls .. " Souls  +" .. Config.Gate.full.relics .. " Relics" or r.stars and not r.new and "Star " .. r.stars .. " of " .. Config.Gate.maxStars .. ":  +" .. math.floor(Config.Gate.star * 100 + 0.5) .. "% strength" or nil
	if more then
		line(more, 20, y + 210, 28, C.gold, W.BODY, 0.4)
	end
	if r.new then
		local tag = new("Frame", { BackgroundColor3 = rgb(150, 255, 190), Size = UDim2.fromOffset(76, 28), ZIndex = 4, Parent = w })
		K.corner(tag, 6)
		K.label(tag, "NEW", 17, UDim2.new(), UDim2.fromScale(1, 1), rgb(8, 40, 26), nil, 0, W.TITLE)
		slide(tag, u2(0, x + (art and 92 or 0), 0.5, art and -128 or -104), delay + 0.3, 0.5)
		tag.Visible = false
		task.delay(delay + 0.3, function()
			tag.Visible = true
		end)
	end
end

-- The scene ----------------------------------------------------------------------------------------------------------------
function Hall.Arrive(s, r, look)
	local k = W.rank(r)
	local def = look.def
	local tone = k == 4 and TONE[4] or Config.Rarities[look.rarity].color
	local H = SIZE[r.kind]
	local c1, c2 = def.c1, def.c2 or def.c1
	local hue = Fx.Vivid(c1, c2)
	local great = k >= 3
	s.stage = nil -- always a new hall: it wears the colours of who comes
	W.stage(s, "hall")
	W.words(s)
	flash(s, Color3.new(0, 0, 0), 1, great and 0.7 or 0.3)
	local hall = build(s, H, tone, hue, k)
	local spot = hall.spot
	local rig
	local before = {}
	for _, x in ipairs(s.model:GetChildren()) do
		before[x] = true
	end
	if r.kind == "guardian" then
		rig = Cosmetics.BuildGuardian(def, 5, H, s.model)
	else
		rig = Rig.find(look.group, def.id or r.id, H, s.model)
		pcall(Alive.Attach, rig)
	end
	local shade = Instance.new("Highlight")
	shade.FillColor, shade.OutlineColor = rgb(3, 2, 9), tone:Lerp(WHITE, 0.35)
	shade.FillTransparency, shade.OutlineTransparency = 1, 0.1
	shade.DepthMode = Enum.HighlightDepthMode.Occluded
	shade.Adornee = rig.model
	shade.Parent = s.model
	-- it is a shape and no more: every piece of it black, whatever it wears and carries too
	local dress = {}
	for _, x in ipairs(s.model:GetChildren()) do
		for _, p in ipairs(before[x] and {} or x:GetDescendants()) do
			if p:IsA("BasePart") and p.Transparency < 1 then
				table.insert(dress, { p = p, c = p.Color, m = p.Material })
				p.Color = hue:Lerp(rgb(4, 3, 10), 0.95)
				if p.Material == Enum.Material.Neon then
					p.Material = Enum.Material.SmoothPlastic
				end
			end
		end
	end
	-- share 0..1 of its own colours; at 1 it is itself again
	local function wear(share, seconds)
		for _, d in ipairs(dress) do
			if d.p.Parent then
				if share >= 1 and d.m ~= d.p.Material then
					d.p.Material = d.m
				end
				-- the paler a piece, the less of the light it may throw back: white armour would burn out to paper
				local c = d.c
				local pale = d.m == Enum.Material.Neon and 0 or 0.52 * (0.3 * c.R + 0.59 * c.G + 0.11 * c.B)
				K.tween(d.p, seconds, { Color = hue:Lerp(rgb(4, 3, 10), 0.95):Lerp(c, share >= 1 and 1 - pale or share) })
			end
		end
	end
	-- a lamp of its own in front of it
	local lamp = Instance.new("Part")
	lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.Transparency = true, false, false, false, 1
	lamp.Size, lamp.CFrame = Vector3.one * 0.2, CFrame.new(spot + Vector3.new(-H * 0.5, H * 0.9, H * 0.9))
	local shine = new("PointLight", { Color = rgb(255, 238, 220), Range = 60, Brightness = 0, Parent = lamp })
	lamp.Parent = s.model
	local act, actAt = nil, 0
	local t = 0
	local face = CFrame.lookAt(spot, spot + Vector3.zAxis)
	s.step = function(dt)
		t += dt
		hall.step(dt)
		local cf = face * CFrame.Angles(0, 0.16 * math.sin(t * 0.7) - 0.1, 0)
		if r.kind == "guardian" then
			local fwd, up = 0, 0
			if act and t - actAt < act.len then
				fwd, up = Cosmetics.Pose(rig, act, t - actAt, 1 - math.exp(-30 * dt), t)
			else
				Cosmetics.Pose(rig, nil, 0, 1 - math.exp(-8 * dt), t)
			end
			cf = cf * CFrame.new(0, up * H, -fwd * H * 0.35)
			rig:put(cf)
			Cosmetics.WingsFollow(rig, cf, t, 0)
			Cosmetics.WearFollow(rig, cf, t, 0)
		else
			cf += UP * math.sin(t * 1.6) * H * 0.02
			rig:put(cf)
			pcall(Alive.Step, rig, cf)
		end
	end
	s.leave = function()
		s.leave, s.step = nil, nil
		if r.kind == "guardian" then
			Cosmetics.Undress(rig)
		end
		rig:kill()
		shade:Destroy()
	end
	local head = spot + faceOf(look.group, look.figure or def.id or r.id, H)
	-- only its eyes burn in the dark. They sit at the same place in every guardian's face.
	local skull = r.kind == "guardian" and rig.joints.Head ~= nil
	local high = rig.model:GetAttribute("Height") or 14
	local eyes = 0 -- how wide open, 0..1
	for side = -1, 1, 2 do
		if skull then
			for i = 1, 2 do
				local im, p, g = panel(s, CFrame.new(HALL), H * 0.13, H * 0.13, i == 1 and V.glow or V.gleam, i == 1 and tone or tone:Lerp(WHITE, 0.55), 1, i == 1 and 2.6 or 3)
				g.CanvasSize = Vector2.new(256, 256)
				g.AlwaysOnTop = false
				im.Rotation = i == 1 and 0 or 8 * side
				table.insert(hall.eyes, function()
					local bone = rig:at("Head")
					local at = bone * (Vector3.new(side * 0.44, 1.32, -1.5) * H / high)
					p.CFrame = CFrame.lookAt(at, at + bone.LookVector) * CFrame.Angles(0, 0, -0.16 * side) * CFrame.Angles(-math.pi / 2, 0, 0)
					local w = eyes * (1 + 0.12 * math.sin(s.t * 23 + side))
					im.Size = i == 1 and UDim2.fromScale(0.5 * w, 0.17 * w) or UDim2.fromScale(0.95 * w, 0.3 * w)
					im.ImageTransparency = eyes > 0.02 and (i == 1 and 0.05 or 0.25) or 1
				end)
			end
		end
	end
	local function open(to, seconds)
		local from = eyes
		Fx.Run(seconds, function(a)
			eyes = from + (to - from) * smooth(a)
		end)
	end
	local alive = function()
		return s.leave ~= nil and rig.model.Parent ~= nil
	end

	-- one lamp comes on. A shape stands in it.
	U.beam(spot, H * 3.4, H * 1.15, great and 2.6 or 0.9, tone:Lerp(WHITE, 0.55), { from = 0.5, hold = 0.9, alpha = 0.45 })
	U.ground(spot, V.glow, tone:Lerp(WHITE, 0.4), H * 0.7, H * 1.5, great and 2.6 or 0.9, { hold = 0.9, res = 256, bright = 1.4 })
	local behind = panel(s, CFrame.new(spot + Vector3.new(0, H * 0.6, -H * 0.8)) * UPRIGHT, H * 2.6, H * 2.6, V.glow, hue, 0.95, 1.4)
	K.tween(behind, 1, { ImageTransparency = 0.42 })
	U.rising(spot, H * 0.9, great and 2.4 or 0.6, { tex = V.star, c1 = WHITE, c2 = tone, rate = s.low and 8 or 22, size = 0.5, speed = 4, life = 1.6, gravity = 3, spread = 20 })
	if great then
		W.bar(s, 0.1, 0.01)
		sound("wish_gather", 0.8, 0.8)
		if k == 4 then
			sound("wish_dark", 0.9, 0.7)
		end
		-- from far away, low, through the pillars
		shoot(s, function(x)
			local a = smooth(x / 1.5)
			return CFrame.lookAt(spot + Vector3.new(H * (0.42 - 0.3 * a), H * (0.10 + 0.08 * a), H * (3.3 - 0.75 * a)), spot + UP * H * (0.66 - 0.05 * a)), 36
		end)
		local on = wait(s, 1.35)
		-- close: the face, still in shadow; the eyes find you
		if on then
			wear(0.42, 0.7)
			K.tween(shine, 0.7, { Brightness = 0.9 })
			sound("wish_star", 1.5, 0.5)
			shoot(s, function(x)
				local a = x / 0.95
				return CFrame.lookAt(head + Vector3.new(H * (0.17 - 0.13 * a), H * (0.035 - 0.02 * a), H * (0.62 - 0.07 * a)), head + UP * H * 0.005) * CFrame.Angles(0, 0, 0.10 - 0.05 * a), 34
			end)
			Fx.After(0.28, function()
				if alive() then
					sound("click", 1.9, 0.8)
					sound("wish_star", 0.7, 0.4)
					open(1, 0.09)
					flash(s, tone, 0.12, 0.3)
					if skull then
						for side = -1, 1, 2 do
							U.sprite(function()
								return rig:at("Head") * (Vector3.new(side * 0.44, 1.32, -1.8) * H / high)
							end, V.beam, tone:Lerp(WHITE, 0.4), H * 0.012, H * 0.004, 0.4, { bright = 2.2, wide = 30, z = 0.5, hold = 0.1 })
						end
					else
						U.sprite(head + Vector3.new(0, H * 0.05, H * 0.12), V.gleam, tone:Lerp(WHITE, 0.6), H * 0.05, H * 0.4, 0.5, { bright = 3, spin = 40, z = 1 })
					end
				end
			end)
			on = wait(s, 0.88)
		end
		if on and k == 4 then
			-- the poster's: from its feet, up along it
			shoot(s, function(x)
				local a = smooth(x / 0.9)
				return CFrame.lookAt(spot + Vector3.new(-H * (0.5 - 0.12 * a), H * 0.05, H * (0.95 - 0.1 * a)), spot + UP * H * (0.12 + 0.72 * a)) * CFrame.Angles(0, 0, -0.16 + 0.1 * a), 58
			end)
			U.gather(spot + UP * H * 0.55, H * 1.3, 0.8, { c1 = rgb(255, 190, 80), c2 = W.BLOOD, rate = s.low and 20 or 60 })
			on = wait(s, 0.82)
		end
		-- the glass between you and them
		if on then
			local layer = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 44, Parent = s.layer })
			local HITS = { { 0.63, 0.36, 700, 10 }, { 0.3, 0.62, 860, 130 }, { 0.52, 0.5, 1500, 250 } }
			for i = 1, 3 do
				local q = HITS[i]
				local im = K.icon(layer, PIC.crack, UDim2.fromOffset(q[3] * 0.55, q[3] * 0.55), UDim2.fromScale(q[1], q[2]), MID)
				im.Rotation = q[4]
				K.tween(im, 0.07, { Size = UDim2.fromOffset(q[3], q[3]) })
				flash(s, WHITE, 0.3 + i * 0.1, 0.16)
				Fx.Shake(0.9 + i * 0.5)
				Epic.Punch(-3 - i, 0.2)
				sound("shatter", 1.7 - i * 0.18, 0.6 + i * 0.13)
				sound("hit", 0.8 - i * 0.08, 0.8)
				on = wait(s, i == 3 and 0.2 or 0.17)
				if not on then
					break
				end
			end
			layer:Destroy()
		end
		W.bar(s, 0, 0.3)
	else
		sound("wish_gather", 1.2, 0.6)
		shoot(s, function(x)
			local a = smooth(x / 0.7)
			return CFrame.lookAt(spot + Vector3.new(H * (0.3 - 0.2 * a), H * 0.2, H * (2.1 - 0.3 * a)), spot + UP * H * 0.55), 44
		end)
		if not wait(s, 0.5) and not r.top then
			s.leave()
			return
		end
	end

	-- light ------------------------------------------------------------------------------------------------------------
	hall.light(0.35)
	hall.glass(s.low and 7 or great and 18 or 8)
	K.tween(behind, 0.4, { ImageTransparency = 0.7 })
	K.tween(shine, 0.3, { Brightness = 1.1 })
	wear(1, 0.22)
	open(0, 0.8)
	K.tween(shade, 0.5, { OutlineTransparency = 0.7 })
	W.shatter(s, tone, great and 46 or 18, great and 1.15 or 0.8)
	flash(s, tone:Lerp(WHITE, 0.72), great and 1 or 0.6, great and 0.55 or 0.4)
	Fx.Shake(k)
	Epic.Punch(5 + k * 2, 0.5)
	sound("shatter", great and 0.75 or 1.1, 1)
	sound(great and "gate_legend" or "hatch", k == 4 and 0.85 or 1, 0.9)
	-- once round it, under the falling glass, and to rest with room for the words on the left
	local swing = great and 1.5 or 0.8
	local from = great and -2.5 or -1.1
	shoot(s, function(x)
		local e = 1 - (1 - math.min(1, x / swing)) ^ 3.2
		local rest = math.max(0, x - swing)
		local turn = from + (REST - from) * e + 0.10 * math.sin(rest * 0.22)
		local far = H * (1.0 + 0.62 * e + 0.03 * math.sin(rest * 0.3))
		local eye = spot + Vector3.new(math.sin(turn) * far, H * (0.12 + 0.30 * e), math.cos(turn) * far)
		local aside = Vector3.new(math.cos(turn), 0, -math.sin(turn)) * H * 0.42 * e
		return CFrame.lookAt(eye, spot + UP * H * (0.62 - 0.04 * e) - aside) * CFrame.Angles(0, 0, 0.22 * (1 - e)), 72 - 15 * e
	end)
	U.ground(spot, STILL.shock, tone:Lerp(WHITE, 0.3), H * 0.6, H * 5, 0.7, { res = 1024, bright = 2.4 })
	Epic.Blow(spot - Vector3.zAxis * H * 0.55, { style = def.fx or def.kind, c1 = c1, c2 = c2, r = math.clamp(H * 0.6, 7, 15), power = math.min(k, 3), air = true })
	Fx.Burst(spot + UP * H * 0.5, { tex = V.star, c1 = WHITE, c2 = tone, size = 2.4, count = 8 + k * 6, speed = 34, life = 1.4, gravity = -8, drag = 1.6 })
	U.rising(spot, H * 0.9, great and 6 or 2, { tex = V.gleam, c1 = tone, c2 = hue, rate = 6 + k * 4, size = 0.9, speed = 5, life = 1.6, gravity = 6, spread = 10 })
	if great then
		U.beam(spot - Vector3.zAxis * H * 0.7, 190, H * (k == 4 and 1.5 or 1), 1.3, k == 4 and W.BLOOD or tone, { from = 0.4, hold = 0.45 })
		U.beam(spot - Vector3.zAxis * H * 0.7, 190, H * 0.3, 1, WHITE, { from = 0.4, hold = 0.4, bright = 1.5 })
		Epic.Edge(tone, 0.4, 1.4)
	end
	caption(s, r, look, tone, great and 0.75 or 0.25)
	if r.kind == "guardian" then
		Fx.After(great and 1.35 or 0.95, function()
			if not alive() then
				return
			end
			local n = Moves.Steps(def.id, 5)
			act, actAt = Cosmetics.Acts[Cosmetics.ActName(Moves.Strike(def.id, 5, n, Config.Strike.cooldown))], t
			sound("st_" .. (def.voice or def.id), 1, 0.7)
			Fx.After(0.5, function()
				if not alive() then
					return
				end
				sound("fin_" .. (def.voice or def.id), 1, 0.8)
				Fx.Shake(k)
				Epic.Punch(8, 0.5)
				flash(s, c1:Lerp(WHITE, 0.3), 0.3, 0.3)
				for i = 1, k == 4 and 7 or 4 do
					Fx.After(i * 0.06, function()
						local x = i % 2 == 0 and 1 or -1
						Fx.Body(spot + Vector3.new(x * H * rnd(0.55, 1.05), H * rnd(0.1, 0.5), -H * rnd(0.2, 0.6)), H * rnd(0.3, 0.42), RINGS[def.fx] and "fire" or def.fx, c1, c2, { single = i % 3 ~= 0 })
					end)
				end
			end)
		end)
	end
	s.skipped = false -- a prize is never skipped over; the next press ends it
	local tip = K.label(s.words, "TAP TO CONTINUE", 15, u2(0.5, 0, 0.95, 0), UDim2.fromOffset(400, 24), rgb(214, 220, 245), nil, 0, W.WIDE)
	tip.AnchorPoint = MID
	tip.Visible = false
	wait(s, great and 1.7 or 0.8)
	tip.Visible = true
	wait(s, great and 12 or 5, true)
	flash(s, tone:Lerp(WHITE, 0.6), 1, 0.35)
	if s.leave then
		s.leave()
	end
end

return Hall
