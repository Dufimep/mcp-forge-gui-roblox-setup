-- StarterPlayer.StarterPlayerScripts.Client.UltKit (ModuleScript)
-- Building blocks for ultimates and techniques: the giant guardian that performs them, props, ghost
-- clones, falling blades, soft light, billboards, trails and shockwaves. Everything runs on the Fx clock.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Icons = require(ReplicatedStorage.Shared.Icons)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local Fx = require(script.Parent.Fx)
local Rig = require(script.Parent.Rig)
local Cosmetics = require(script.Parent.Cosmetics)

local U = {}
local V, F, STILL = Icons.Vfx, Icons.Film, Icons.Still
U.V, U.F, U.STILL = V, F, STILL
local folder = workspace:WaitForChild("ClientFx")
local Assets = ReplicatedStorage:WaitForChild("Assets")
local run, out = Fx.Run, Fx.Out
local rng = Random.new()
local WHITE = Color3.new(1, 1, 1)
local UP = Vector3.yAxis
local INK = Color3.fromRGB(10, 6, 18)
local NEON, FIELD, GLASS = Enum.Material.Neon, Enum.Material.ForceField, Enum.Material.Glass
U.INK = INK
U.WHITE, U.UP, U.NEON, U.FIELD, U.GLASS = WHITE, UP, NEON, FIELD, GLASS

function U.rnd(a, b)
	return rng:NextNumber(a, b)
end
local rnd = U.rnd
function U.polar(center, angle, r, y)
	return center + Vector3.new(math.cos(angle) * r, y or 0, math.sin(angle) * r)
end
local polar = U.polar
function U.smooth(a)
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end
-- 0..1 with an overshoot at the end
function U.back(a)
	local c = 1.9
	return 1 + (c + 1) * (a - 1) ^ 3 + c * (a - 1) ^ 2
end
-- progress of a between from and to
function U.span(a, from, to)
	return math.clamp((a - from) / (to - from), 0, 1)
end
local span = U.span

-- A part on the effects clock: build(p, a) sets it every frame.
function U.part(shape, life, step, finish)
	local p = Fx.Part(shape)
	run(life, function(a, dt)
		step(p, a, dt)
	end, function()
		Fx.Free(p, shape)
		if finish then
			finish()
		end
	end)
	return p
end

-- A ball of light, or (mat = FIELD) the ring of a pressure wave. Both are soft sprites: a shell of plastic would
-- hide everything inside it. Only glass and solid materials are real spheres.
function U.sphere(pos, d0, d1, life, color, o)
	o = o or {}
	local mat = o.mat or NEON
	local ease = o.ease or out
	if mat == FIELD or mat == NEON then
		local wave = mat == FIELD
		local k = wave and 1.1 or 2.1
		local function size(a)
			return math.max(0.05, d0 + (d1 - d0) * ease(a)) * k
		end
		Fx.Sprite(pos, wave and V.ring or V.glow, color, 1, 1, life, {
			size = size, hold = o.hold or 0.1, alpha = wave and math.max(0.25, o.t0 or 0) or o.t0 or 0.2, last = o.t1, bright = o.bright or (wave and 1.8 or 2), near = true,
		})
		return
	end
	local p = Fx.Part("ball")
	p.Material = mat
	p.Color = color
	local t0, t1 = o.t0 or 0.2, o.t1 or 1
	run(life, function(a)
		local d = math.max(0.05, d0 + (d1 - d0) * ease(a))
		local at = type(pos) == "function" and pos(a) or pos
		p.Size = Vector3.new(d, d, d)
		p.CFrame = CFrame.new(at)
		local t = t0 + (t1 - t0) * (o.hold and span(a, o.hold, 1) or a)
		if (workspace.CurrentCamera.CFrame.Position - at).Magnitude < d * 0.55 then
			t = math.max(t, 0.9)
		end
		p.Transparency = t
	end, function()
		Fx.Free(p, "ball")
	end)
end

-- Soft shaft of light standing on the ground, and camera-facing sprites.
U.beam = Fx.Shaft
U.sprite = Fx.Sprite

-- An orb of energy: dark halo, turning disk, hot heart. pos: point or function(a); size: studs or function(a).
function U.orb(pos, size, life, c1, c2, o)
	o = o or {}
	local hue = Fx.Vivid(c1, c2)
	local function of(k)
		return function(a)
			return (type(size) == "function" and size(a) or size) * k * (1 + math.sin(a * life * 46) * 0.03)
		end
	end
	local hold = o.hold or 0.97
	Fx.Sprite(pos, V.glow, o.back or INK, 1, 1, life, { size = of(3.4), alpha = 0.3, hold = hold, bright = 1, z = -0.8 })
	Fx.Sprite(pos, V.glow, hue, 1, 1, life, { size = of(3), alpha = 0.1, hold = hold, bright = 1.4 })
	Fx.Sprite(pos, F.vortex, hue, 1, 1, life, { size = of(3), hold = hold, spin = -(o.spin or 540) * 0.3 * life, bright = 2.2, z = 0.2, alpha = 0.1 })
	Fx.Sprite(pos, o.tex or V.disk, o.ring or hue:Lerp(WHITE, 0.25), 1, 1, life, { size = of(1.9), hold = hold, spin = (o.spin or 540) * life, bright = 1.7, z = 0.3 })
	Fx.Sprite(pos, V.glow, o.core or c1:Lerp(WHITE, 0.55), 1, 1, life, { size = of(1.5), hold = hold, bright = o.core and 1 or 2, z = 0.6 })
end

-- Flat disc on the ground.
function U.disc(pos, r0, r1, life, color, o)
	o = o or {}
	local p = Fx.Part("cyl")
	p.Material = o.mat or NEON
	p.Color = color
	local at = Fx.Lay(CFrame.new(pos + Vector3.new(0, o.y or 0.25, 0))).Position
	run(life, function(a)
		local r = math.max(0.05, r0 + (r1 - r0) * out(span(a, 0, o.grow or 1)))
		p.Size = Vector3.new(o.h or 0.14, r * 2, r * 2)
		p.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
		p.Transparency = (o.t0 or 0.4) + (1 - (o.t0 or 0.4)) * span(a, o.hold or 0.4, 1)
	end, function()
		Fx.Free(p, "cyl")
	end)
end

-- A straight cut of light between two points: a coloured glow with a white-hot thread in it.
function U.line(a0, b0, width, color, life, o)
	if color == WHITE then
		Fx.Ray(a0, b0, width * 2.4, WHITE, life, { draw = o and o.draw, hold = o and o.hold, bright = 2.6 })
	else
		Fx.Ray(a0, b0, width * 4.6, color, life, { draw = o and o.draw, hold = o and o.hold, bright = 1.7 })
		Fx.Ray(a0, b0, width * 1.5, WHITE, life, { draw = o and o.draw, hold = o and o.hold, bright = 2.6 })
	end
end

-- Ground sprite.
function U.ground(pos, tex, color, from, to, life, o)
	o = o or {}
	if o.under == nil then
		o.under = false
	end
	if not o.bright then
		local _, s = color:ToHSV()
		o.bright = s < 0.3 and 1.3 or 1.8 -- pale colours would burn out to white
	end
	o.lift = o.y or 0.4 -- above the floor you see, wherever pos came from
	Fx.Flat(CFrame.new(pos + Vector3.new(0, o.lift, 0)) * CFrame.Angles(0, o.yaw or rnd(0, 6), 0), tex, color, from, to, life, o)
end

-- A coloured light over the scene that swells in and dies away.
function U.glow(pos, color, range, bright, life)
	if Fx.Low() then
		return
	end
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.CFrame = CFrame.new(pos)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, math.min(range, 36), 0
	l.Parent = p
	p.Parent = folder
	run(life, function(a)
		l.Brightness = bright * span(a, 0, 0.15) * (1 - span(a, 0.8, 1))
	end, function()
		p:Destroy()
	end)
end

-- Models ------------------------------------------------------------------------------------------
-- put(cf, scale, transparency) stands a rig on its base; mid(...) places it by its middle.
local function handle(rig)
	local h = { rig = rig, height = rig.height }
	local function num(s)
		return typeof(s) == "Vector3" and (s.X + s.Y * 2 + s.Z) / 4 or s or 1
	end
	function h.put(cf, scale, transparency)
		rig:scale(num(scale))
		rig:put(cf)
		if transparency then
			rig:alpha(transparency)
		end
	end
	function h.mid(cf, scale, transparency)
		h.put(cf * CFrame.new(0, -rig.height * num(scale) / 2, 0), scale, transparency)
	end
	function h.glow(outline, fill, outlineT, fillT)
		if not Fx.Low() then
			rig:glow(outline, fill, outlineT or 0.1, fillT or 0.75)
		end
	end
	function h.tint(color, amount, mat)
		rig:tint(color, amount, mat)
	end
	function h.kill()
		rig:kill()
	end
	return h
end

-- A prop (Assets.Ult), standing on its base and facing the pivot's front.
function U.model(name, height)
	return handle(Rig.find("Ult", name, height))
end

-- Any figure from Assets: beasts, summons, enemies.
function U.figure(group, name, height)
	return handle(Rig.find(group, name, height))
end

-- The caster's guardian, giant, performing the ultimate. place(t) gives its CFrame (base, facing -Z).
-- Returns a handle: g.act(name, speed), g.hand(joint) -> CFrame. o.solid: a scene comes close to it on purpose
local GIANT, FAINT = { 0.84, 0.88, 0.93, 1, 1.08 }, { 0.4, 0.26, 0.14, 0, 0 }
function U.giant(x, height, life, place, o)
	o = o or {}
	-- the giant wears the form its caster has awakened: a faint spirit at first, the full regalia at the end
	local form = o.stage or x.stage or 5
	height *= x.def.look and 1 or GIANT[form]
	local own = x.def.look ~= nil -- sculpted for every form: it comes as it is
	local rig = Cosmetics.BuildGuardian(x.def, own and form or math.max(3, form), height)
	if not x.low then
		rig:glow(x.c1, x.c2, own and 0.35 or 0.15, own and 0.94 or 0.88)
	end
	if form >= 4 and not own then -- the night of an ultimate swallows dark armour: it shines by itself, its own colours still in it
		rig:tint(x.hue, 0.34, U.NEON, 0.5)
	end
	local g = { rig = rig }
	if x.cast then
		table.insert(x.cast, rig.model)
	end
	local act, at, speed = nil, 0, 1
	local time = 0
	function g.act(name, k)
		act, at, speed = Cosmetics.Acts[name], time, k or 1
	end
	function g.hand(joint)
		return rig:at(joint or "Hand")
	end
	local base = own and (o.alpha or 0) or math.max(o.alpha or 0.1, FAINT[form])
	run(life, function(a, dt)
		time = a * life
		local fwd, up = 0, 0
		if act then
			local t = (time - at) * speed
			if t >= act.len then
				act = nil
			else
				fwd, up = Cosmetics.Pose(rig, act, t, 1 - math.exp(-30 * dt), time)
			end
		end
		if not act then
			Cosmetics.Pose(rig, nil, 0, 1 - math.exp(-8 * dt), time)
		end
		local cf = place(time) * CFrame.new(0, up * height, -fwd * height * 0.6)
		local fade = math.max(1 - span(time, 0, o.appear or 0.25), span(time, life - 0.4, life))
		rig:scale(o.solid and 1 or 0.55 + 0.45 * out(span(time, 0, 0.35)))
		rig:put(cf)
		local alpha = base + (1 - base) * fade
		if not o.solid and (workspace.CurrentCamera.CFrame.Position - (cf.Position + UP * height * 0.5)).Magnitude < height * 0.5 then
			alpha = math.max(alpha, 0.85)
		end
		rig:alpha(alpha)
		-- it arrives with its wings wide open, then sweeps them back out of the way of the fight
		local swept = U.smooth(span(time, 0.3, 0.75))
		Cosmetics.WingsFollow(rig, cf, time, math.max(alpha, 0.15 + 0.5 * swept), 48 * swept)
		Cosmetics.WearFollow(rig, cf, time, math.max(alpha, 0.35 * swept))
		if o.step then
			o.step(g, time, cf)
		end
	end, function()
		Cosmetics.Undress(rig)
		rig:kill()
	end)
	return g
end

-- A model that appears, plays step(h, a), and goes.
function U.actor(h, life, step, finish)
	run(life, function(a, dt)
		step(h, a, dt)
	end, function()
		h.kill()
		if finish then
			finish()
		end
	end)
end

-- Ghost of a character in one flat glowing colour, optionally moved by an offset CFrame.
-- o.body: only the limbs (cheap); o.move(a) -> how far it stands from its place
function U.ghost(char, color, life, offset, o)
	o = o or {}
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	local root = hrp.CFrame
	local target = offset or root
	local list, home = {}, {}
	for _, p in ipairs(o.body and char:GetChildren() or char:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 and p ~= hrp then
			local c = p:Clone()
			for _, d in ipairs(c:GetChildren()) do
				if not d:IsA("SpecialMesh") then
					d:Destroy()
				else
					d.TextureId = ""
				end
			end
			if c:IsA("MeshPart") then
				c.TextureID = ""
			end
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
			c.Material = o.mat or NEON
			c.Color = color
			c.LocalTransparencyModifier = 0
			c.CFrame = target * root:ToObjectSpace(p.CFrame)
			c.Parent = folder
			table.insert(list, c)
			home[#list] = c.CFrame
		end
	end
	run(life, function(a)
		local t = (o.t0 or 0.25) + (1 - (o.t0 or 0.25)) * span(a, o.hold or 0.1, 1)
		local off = o.move and o.move(a)
		for i, c in ipairs(list) do
			c.Transparency = t
			if off then
				c.CFrame = home[i] + off
			end
		end
	end, function()
		for _, c in ipairs(list) do
			c:Destroy()
		end
	end)
end

-- How far a sprite must turn for its upper edge to point from p to q on the screen (in degrees).
function U.lean(p, q)
	local cf, d = workspace.CurrentCamera.CFrame, q - p
	return math.deg(math.atan2(d:Dot(cf.RightVector), d:Dot(cf.UpVector)))
end

-- A living current (F.stream, F.aura) that runs through the air along a path: lengths of it one behind the other, each
-- turned the way the path goes. path(a) for a = 0..1; o: film, size, n, lag (the distance between two, in time),
-- c1, c2 (head and tail), back (dark behind it)
function U.current(path, life, o)
	local n = Fx.Low() and math.ceil(o.n * 0.6) or o.n
	local lag = o.lag * o.n / n
	for i = 1, n do
		local late = (i - 0.5) * lag
		local thick = 1 - (i / n) ^ 2 * 0.62
		local function where(a)
			return a >= late and path(math.min(1, a - late)) or Vector3.new(0, -4000, 0)
		end
		local function turn(a)
			local b = math.clamp(a - late, 0, 1)
			local p, q = path(math.max(0, b - 0.02)), path(math.min(1, b + 0.02))
			return U.lean(p, q) + (o.flip and 180 or 0)
		end
		local size = o.size * thick
		if o.back then
			Fx.Sprite(where, V.glow, o.back, size * 1.5, size * 1.5, life, { linear = true, hold = 0.95, alpha = 0.35, bright = 1, z = -1.2 })
		end
		Fx.Sprite(where, o.film, o.c1:Lerp(o.c2, (i - 1) / n), size, size, life, { linear = true, hold = 0.95, rot = turn, wide = o.wide, bright = o.bright or 2.1, alpha = 0.04, z = (n - i) * 0.05 })
	end
end

-- A ribbon that follows whatever position you feed it: a wide soft wisp round a thin hot core.
function U.trail(c1, c2, width, life)
	life = life or 0.4
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(0.1, 0.1, 0.1)
	local hue = Fx.Vivid(c1, c2)
	local layers = {}
	local function layer(w, long, color, alpha, bright)
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(-w / 2, 0, 0), Vector3.new(w / 2, 0, 0)
		a0.Parent, a1.Parent = p, p
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a0, a1
		t.Texture, t.TextureMode = V.glow, Enum.TextureMode.Stretch
		t.Color = color
		t.Transparency = NumberSequence.new(alpha, 1)
		t.WidthScale = NumberSequence.new(1, 0.15)
		t.Lifetime = long
		t.LightEmission, t.LightInfluence, t.Brightness = 0.75, 0, bright
		t.FaceCamera = true
		t.Enabled = false
		t.Parent = p
		table.insert(layers, t)
	end
	layer(width * 2.2, life, ColorSequence.new(hue, c2), 0.1, 1.6)
	if not Fx.Low() then
		layer(width * 0.7, life * 0.8, ColorSequence.new(c1:Lerp(WHITE, 0.6), hue), 0, 2.4)
	end
	local first = true
	return {
		move = function(pos)
			p.CFrame = CFrame.new(pos)
			if first then
				first = false
				p.Parent = folder
				for _, t in ipairs(layers) do
					t:Clear()
					t.Enabled = true
				end
			end
		end,
		kill = function()
			for _, t in ipairs(layers) do
				t.Enabled = false
			end
			task.delay(life, function()
				p:Destroy()
			end)
		end,
	}
end

-- Scenes --------------------------------------------------------------------------------------------
-- Big finishing impact. x is the cast context. Everything is keyed to one beat: flash, then the ring and the tongues of
-- light, then a wall of dust that keeps rolling out after the light is gone.
function U.shock(x, pos, r, o)
	o = o or {}
	local c1, c2 = o.c1 or x.c1, o.c2 or x.c2
	local hue = Fx.Vivid(c1, c2)
	local dust = (o.dust or Color3.fromRGB(214, 200, 190)):Lerp(hue, 0.25)
	local style = o.style or x.style or x.tech and x.tech.element or x.def and x.def.fx
	Fx.Impact(pos + UP * r * 0.2, r * 0.72, c1, c2, { tex = o.tex, dust = dust, smoke = false, style = style })
	-- the wall of dust that runs outwards, and the pressure in front of it
	U.ground(pos, F.dust, dust, r * 1.8, r * 3.2, 0.95, { y = 0.7, bright = 1.6, res = 512, hot = 0.5, alpha = 0.2 })
	U.ground(pos, STILL.shock, c1:Lerp(WHITE, 0.4), r * 0.5, r * 3.5, 0.42, { y = 0.9, res = 1024, bright = 2, hold = 0.2, alpha = 0.1 })
	if not x.low and r >= 12 then
		-- it does not end with one: smaller ones go off round it
		local turn = rnd(0, 6)
		for i = 1, r >= 20 and 6 or 4 do
			Fx.After(0.07 + i * 0.045, function()
				Fx.Body(polar(pos, turn + i * 2.4, r * rnd(0.55, 0.9), r * rnd(0.1, 0.4)), r * rnd(0.24, 0.4), style, c1, c2, { single = true, life = rnd(0.45, 0.65) })
			end)
		end
	end
	U.ground(pos, V.glow, INK, r * 2.4, r * 3, 0.9, { hold = 0.3, y = 0.24, alpha = 0.15, bright = 1 })
	U.ground(pos, V.burst, c1:Lerp(WHITE, 0.5), r * 0.8, r * 2, 0.26, { spin = 30, y = 0.6 })
	if o.crack ~= false then
		U.ground(pos, V.fissure, c1:Lerp(WHITE, 0.3), r * 1.2, r * 1.75, 1.8, { hold = 0.5, res = 512, y = 0.32, cool = hue:Lerp(INK, 0.75), bright = 1.8 })
	end
	Fx.After(0.03, function()
		U.ground(pos, V.ring, hue, r * 0.4, r * 2.1, 0.5, { res = 512, bright = 1.8 })
		U.sprite(pos + UP * r * 0.35, V.rays, hue, r * 1.1, r * 2.4, 0.4, { spin = 16, hold = 0.2, z = -1 })
		U.beam(pos, r * 2.2, r * 0.8, 0.5, hue, { from = 0.4, hold = 0.25, alpha = 0.1 })
	end)
	-- the ground, the air and the stones answer (Epic puts it here)
	if U.Blow and r >= 12 and o.blow ~= false then
		U.Blow(pos, { style = style, c1 = c1, c2 = c2, r = math.clamp(r * 0.55, 7, 14), power = r >= 22 and 3 or 2, mine = x.mine })
	end
	Fx.After(0.09, function()
		U.ground(pos, V.ripple, c2, r * 0.7, r * 2.5, 0.75, { res = 512, hold = 0.2, alpha = 0.25 })
	end)
	local n = x.low and 5 or 10
	for i = 1, n do
		local ang = i / n * math.pi * 2 + rnd(-0.15, 0.15)
		local d = polar(Vector3.zero, ang, 1)
		-- tongues of light round the rim, one after another
		Fx.After(0.05 + (i % 4) * 0.03, function()
			local at = pos + d * r * rnd(0.4, 0.8)
			U.beam(at, r * rnd(0.6, 1.2), r * rnd(0.14, 0.24), rnd(0.35, 0.6), i % 3 == 0 and c1:Lerp(WHITE, 0.4) or hue, { from = 0.25 })
		end)
		-- the wall of dust
		Fx.After(0.05, function()
			Fx.Burst(pos + d * r * 0.3 + UP * 1.5, { tex = V.smoke, c1 = dust, c2 = dust:Lerp(INK, 0.5), emit = 0, bright = 1, size = r * 0.26, grow = 1.7, endSize = r * 0.55, count = 2, speed = r * 3.6, life = 1.15, alpha = 0.3, dir = d + UP * 0.22, spread = 14, drag = 4.5, gravity = 3, z = -0.5, turn = 40 })
		end)
	end
	if o.debris ~= false then
		Fx.Debris(pos, (o.rock or c2):Lerp(Color3.fromRGB(120, 112, 116), 0.6), Enum.Material.Slate, 10, r * 0.06)
	end
	x.shake(o.shake or 2.4)
	if o.flash ~= false then
		x.flash(o.flashColor or WHITE, math.min(0.5, (o.flash or 0.45) * 0.8), 0.18)
	end
	if o.stop ~= 0 then
		x.hitStop(o.stop or 0.09)
	end
end

-- A giant blade (or any prop) that falls point-down, sticks in the ground, then dissolves upward.
function U.dropBlade(x, name, pos, length, fall, stay, o)
	o = o or {}
	local h = U.model(name, length)
	h.tint(o.c1 or x.c1, 0.35)
	if o.glow ~= false then
		h.glow(o.c1 or x.c1, o.c2 or x.c2, 0.15, o.fillT or 0.8)
	end
	local high = o.high or 70
	local tilt = CFrame.Angles(rnd(-0.12, 0.12) * (o.tilt or 1), rnd(0, 6), rnd(-0.12, 0.12) * (o.tilt or 1))
	local slant = o.slant or Vector3.zero
	local t = U.trail(o.c1 or x.c1, o.c2 or x.c2, length * 0.22, 0.28)
	local total = fall + stay
	local landed = false
	U.actor(h, total, function(_, a)
		local time = a * total
		local f = math.min(1, time / fall)
		local k = 1 - f * f
		local sink = (o.sink or 0.8) * length
		local at = pos + Vector3.new(0, sink + high * k, 0) + slant * k
		local fade = span(time, total - 0.3, total)
		if not landed then
			t.move(at - Vector3.new(0, sink, 0))
		end
		h.put(CFrame.new(at + UP * fade * 4) * tilt * CFrame.Angles(math.pi, 0, 0), 1, fade)
		if f >= 1 and not landed then
			landed = true
			t.kill()
			if o.land then
				o.land()
			end
		end
	end, function()
		Fx.Burst(pos + UP * length * 0.4, { tex = V.gleam, c1 = o.c1 or x.c1, c2 = o.c2 or x.c2, size = 1.4, count = 6, speed = 10, life = 0.6, gravity = 8 })
	end)
end

-- Jagged lightning between two points.
function U.Arc(a0, b0, c1, c2, life)
	Fx.Bolt(a0, b0, c1, c2, life or 0.3, 1, 1.7)
	Fx.Burst(b0, { tex = V.bolt, c1 = WHITE, c2 = c2, size = 1.4, count = 3, speed = 22, life = 0.25 })
end

-- Vertical sheet of lightning that always faces the camera.
function U.strike(pos, height, color, life, o)
	o = o or {}
	life = life or 0.3
	local w = (o.wide or 1)
	-- a glow behind, the forked sheet, and a white sheet that is gone first
	U.sprite(pos + UP * height / 2, V.glow, color, height * 1.5, height * 1.5, life, { wide = 0.22 * w, hold = 0.1, bright = 1.4, alpha = 0.25, z = -0.6 })
	life = math.max(life, 0.34)
	U.sprite(pos + UP * height * 0.48, F.strike, color, height, height, life, { wide = 0.62 * w, bright = 3, hot = 0.8 })
	U.sprite(pos + UP * height * 0.48, F.strike, WHITE, height, height, life * 0.6, { wide = 0.5 * w, bright = 2.6, alpha = 0.15, z = 0.5 })
	U.sprite(pos + UP * 2.5, F.arcs, color, 14 * w, 20 * w, 0.4, { bright = 2.6, hot = 0.8, z = 0.8 })
	U.sprite(pos + UP * 1.5, V.gleam, color:Lerp(WHITE, 0.5), 8 * w, 17 * w, 0.14, { bright = 1.7, hold = 0.3, z = 1 })
	U.ground(pos, V.fissure, color, 7 * w, 14 * w, 0.9, { hold = 0.3, cool = color:Lerp(INK, 0.8) })
	U.ground(pos, V.burst, color:Lerp(WHITE, 0.3), 5 * w, 14 * w, 0.22, { bright = 1.4 })
	Fx.Burst(pos + UP, { tex = V.streak, c1 = WHITE, c2 = color, size = 2.6, count = 8, speed = 70, life = 0.3, gravity = 0, drag = 7 })
	Fx.Burst(pos + UP, { tex = V.bolt, c1 = WHITE, c2 = color, size = 1.7, count = 5, speed = 34, life = 0.4 })
	Fx.Flash(pos + UP * 3, color, 22, 0.2)
end

-- Rocks, petals or sparks drifting up around a point for a while.
function U.rising(pos, r, seconds, o)
	local acc = 0
	run(seconds, function(_, dt)
		acc += dt * (o.rate or 14) * (Fx.Low() and 0.5 or 1)
		while acc >= 1 do
			acc -= 1
			local at = polar(pos, rnd(0, 6.28), r * math.sqrt(rnd(0.02, 1)), rnd(0, 1.5))
			Fx.Burst(at, { tex = o.tex or V.glow, c1 = o.c1, c2 = o.c2 or o.c1, size = o.size or 1, count = 1, speed = o.speed or 6, life = o.life or 1, gravity = o.gravity or 16, spread = o.spread or 25, emit = o.emit, alpha = o.alpha })
		end
	end)
end

-- Streaks of light pulled into a point, faster and thicker as it fills, with a glow that tightens round it.
function U.gather(point, r, seconds, o)
	local acc = 0
	local hue = Fx.Vivid(o.c1, o.c2 or o.c1)
	Fx.Sprite(point, V.glow, hue, r * 1.3, r * 0.4, seconds, { alpha = 0.55, fadeIn = 0.4, hold = 0.9, linear = true, z = -0.5 })
	run(seconds, function(a, dt)
		acc += dt * (o.rate or 30) * (0.6 + 0.7 * a) * (Fx.Low() and 0.5 or 1)
		while acc >= 1 do
			acc -= 1
			local dir = Vector3.new(rnd(-1, 1), rnd(-0.4, 1), rnd(-1, 1))
			dir = dir.Magnitude > 0.1 and dir.Unit or UP
			local far = r * rnd(0.55, 1)
			local from = point + dir * far
			Fx.Burst(from, { tex = V.streak, c1 = rnd(0, 1) > 0.5 and o.c1 or o.c2 or o.c1, c2 = WHITE, size = 0.5 + r * 0.07 + (o.width or 0.18) * 6, grow = 1.4, endSize = 0.2, count = 1, speed = far / 0.3, even = 0.95, drag = 0, life = 0.3, gravity = 0, dir = point - from, alpha = 0.1, bright = 2.2 })
		end
	end)
end

-- the breath before a blow that comes at t (Shared.SoundPack2: lead)
function U.before(x, t, name, pitch, volume)
	pitch = pitch or 1
	(x.at or Fx.After)(math.max(0, t - Sound.Lead(name) / pitch), function()
		if Sound.Has(name .. "_in") then
			U.sound(x, name .. "_in", pitch, volume)
		end
	end)
end
function U.sound(x, name, pitch, volume, seconds)
	volume = volume or 0.6
	if not x.mine then
		local d = (workspace.CurrentCamera.CFrame.Position - x.center).Magnitude
		volume *= math.clamp(1 - d / 240, 0, 1) * 0.6
	end
	if volume > 0.02 then
		Sound.Play(name, pitch or 1, volume, seconds)
	end
end

return U
