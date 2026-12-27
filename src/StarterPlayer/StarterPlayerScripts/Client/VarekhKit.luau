-- StarterPlayer.StarterPlayerScripts.Client.VarekhKit (ModuleScript)
-- The brushes of the last halo's guardian: ink with a burning rim, thorns, threads, falling swords, a world of its own
-- to fight in, and a camera that is directed shot by shot. Used by VarekhStrike, VarekhTech and VarekhUlt.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local Epic = require(script.Parent.Epic)
local Impact = require(script.Parent.Impact)
local State = require(script.Parent.State)
local Air = require(script.Parent.Air)
local V, F, STILL, INK, WHITE, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.INK, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local AIR = rgb(80, 120, 255) -- of a night with light in it

local K = {}
K.BLACK = rgb(8, 5, 14)

-- Ink ------------------------------------------------------------------------------------------------------------------
-- strokes thrown out from one point
function K.burst(p, size, hue, life, o)
	o = o or {}
	U.sprite(p, F.inkburst, hue, size * 0.85, size, life or 0.6, { bright = o.bright or 2.4, hot = 0.8, rot = rnd(0, 360), z = o.z or 1, alpha = o.alpha, full = true })
end
-- the same, lying on the ground
function K.splat(p, r, hue, life)
	U.ground(p, F.inkburst, hue, r * 1.7, r * 2, life or 0.7, { res = 512, bright = 2.2, hot = 0.6, y = 0.5 })
end
-- black claws break out of the ground
function K.talons(p, size, hue, life, o)
	o = o or {}
	local wide = (o.wide or 1.15) * (rnd(0, 1) > 0.5 and 1 or 1)
	U.sprite(p + UP * size * 0.44, V.glow, hue, size * 1.5, size * 1.5, (life or 0.8) * 0.6, { bright = 1.3, alpha = 0.55, z = -1 })
	U.sprite(p + UP * size * 0.44, F.talons, hue, size, size, life or 0.8, { bright = 2.6, hot = 0.7, wide = wide, z = o.z or 0.5, full = true })
end
-- the air is torn open, facing the eye; rot in degrees
function K.rend(p, size, hue, rot, life, o)
	o = o or {}
	U.sprite(p, F.rend, hue, size, size, life or 0.6, { bright = o.bright or 2.8, hot = 1, rot = rot, z = o.z or 2, alpha = o.alpha, full = true })
end
-- a line of light across the view, thin as a blade, that a tear then follows. turn in degrees, as the picture of a tear
function K.slit(p, length, hue, turn, life, w)
	local cam = workspace.CurrentCamera.CFrame
	local d = cam.RightVector * math.cos(rad(turn)) - cam.UpVector * math.sin(rad(turn))
	U.line(p - d * length / 2, p + d * length / 2, w or length / 90, hue, life or 0.5, { draw = 0.12, hold = 0.35 })
end
-- a tear that lies in the plane of cf, along its X axis
function K.tear(cf, size, hue, life, o)
	o = o or {}
	Fx.Flat(cf, F.rend, hue, size, size, life or 0.5, { res = 512, bright = o.bright or 2.6, hot = 1, travel = o.travel, spin = o.spin, mirror = o.mirror })
end
-- one stroke of a wide brush across the view
function K.ribbon(p, size, hue, rot, life, o)
	o = o or {}
	U.sprite(p, F.ribbon, hue, size, size, life or 0.55, { bright = o.bright or 2, hot = 0.5, rot = rot, z = o.z or 1.5, alpha = o.alpha, full = true })
end
-- a bow of light with a shadow running ahead of it, in the plane of cf
function K.moon(cf, size, hue, life, o)
	o = o or {}
	Fx.Flat(cf * CFrame.new(0, -0.15, -0.6), F.crescent, INK, size * 1.02, size * 1.2, (life or 0.4) * 1.1, { spin = o.spin or -60, travel = o.travel or 3, bright = 1, res = 512, alpha = 0.04 })
	Fx.Flat(cf, F.crescent, hue, size * 0.86, size, life or 0.4, { spin = o.spin or -60, travel = o.travel or 3, bright = 2.4, hot = 0.9, res = 512 })
	if o.core then
		Fx.Flat(cf * CFrame.new(0, 0.2, 0.4), F.crescent, o.core, size * 0.66, size * 0.8, (life or 0.4) * 0.8, { spin = o.spin or -60, travel = o.travel or 3, bright = 2.6, hot = 1, res = 512 })
	end
end
-- a tower of light with ragged black sides
function K.pillar(p, h, w, hue, life, o)
	o = o or {}
	local z = o.z or math.min(w * 0.25, 12) -- in front of the fire at its foot
	local function rise(a)
		return h * (0.35 + 0.65 * Fx.Out(math.min(1, a * 5)))
	end
	local function mid(a)
		return p + UP * rise(a) * 0.46
	end
	local function wide(a)
		return w * (0.4 + 0.6 * Fx.Out(math.min(1, a * 7))) * (1 - 0.75 * smooth(span(a, 0.62, 1))) * (1 + 0.04 * math.sin(a * life * 40))
	end
	U.sprite(mid, V.glow, hue, h, h, life, { size = function(a) return rise(a) * 1.25 end, wide = function(a) return wide(a) * 3.2 end, bright = 1.4, alpha = 0.45, hold = 0.6, z = z - 2, full = true })
	U.sprite(mid, F.inkpillar, hue, h, h, life, { size = rise, wide = function(a) return wide(a) * 1.9 end, bright = 2.6, hot = 0.8, hold = 0.72, z = z, full = true })
	U.sprite(mid, V.beam, o.core or WHITE, h, h, life * 0.86, { size = rise, wide = function(a) return wide(a) * 0.42 end, bright = 2.2, hold = 0.6, z = z + 1, full = true })
end
-- the seal of the halo on the ground (or, given a cf, anywhere)
function K.seal(p, r, hue, life, o)
	o = o or {}
	local cf = typeof(p) == "CFrame" and p or CFrame.new(p + UP * (o.y or 0.45)) * CFrame.Angles(0, rnd(0, 6), 0)
	Fx.Flat(cf, STILL.thornring, hue, r * 2 * (o.from or 0.3), r * 2, life, { still = true, spin = o.spin or 120, res = 1024, hold = o.hold or 0.7, bright = o.bright or 2.4, alpha = o.alpha, linear = o.linear, fadeIn = o.fadeIn })
end
-- the ground splits along the lines of a star
function K.crack(p, r, hue, life, o)
	o = o or {}
	U.ground(p, STILL.starcrack, hue, r * 2 * (o.from or 0.55), r * 2, life or 1.4, { still = true, res = 1024, hold = 0.55, bright = 2.4, y = 0.36, cool = o.cool or hue:Lerp(INK, 0.6) })
end
-- a pair of eyes that opens in the dark
function K.eyes(p, size, color, life, o)
	o = o or {}
	U.sprite(p, STILL.eyes, color, size, size, life, {
		still = true, bright = o.bright or 2, hold = 0.9, z = o.z or 0.5, rot = o.rot or 0,
		-- they open, they blink, they close
		size = function(a)
			local open = math.min(Fx.Out(span(a, 0, 0.12)), 1 - span(a, 0.9, 1))
			local blink = o.blink and math.abs(a - o.blink) < 0.035 and 0.15 or 1
			return math.max(0.05, size * open * blink)
		end,
		wide = function()
			return size
		end,
	})
end
-- black smoke that does not shine
function K.smoke(p, size, count, o)
	o = o or {}
	Fx.Burst(p, { tex = V.smoke, c1 = o.c1 or rgb(20, 14, 30), c2 = o.c2 or rgb(6, 4, 10), emit = 0, bright = 1, size = size, grow = 1.6, endSize = size * 2, count = count, speed = o.speed or 12, life = o.life or 0.9, alpha = o.alpha or 0.15, dir = o.dir, spread = o.spread, drag = 3, gravity = o.gravity or 5, z = o.z or -0.6, turn = 50 })
end
-- splinters: long streaks and hard shards
function K.splinters(p, size, count, speed, c1, c2, o)
	o = o or {}
	Fx.Burst(p, { tex = V.streak, c1 = c1, c2 = c2, size = size * 1.7, count = count, speed = speed, life = o.life or 0.35, gravity = 0, drag = 6, dir = o.dir, spread = o.spread, bright = 2.4 })
	Fx.Burst(p, { tex = V.shard, c1 = K.BLACK, c2 = c2, emit = 0, size = size, count = math.ceil(count * 0.6), speed = speed * 0.7, life = (o.life or 0.35) * 2, gravity = o.gravity or -30, drag = 2, dir = o.dir, spread = o.spread, bright = 1 })
end

-- Where a great blow lands: strokes of ink, fire, the wall of dust and the ground that gives way. Pure strokes, no rings
-- of cloud. x: the cast; power 1..3
function K.blast(x, p, r, hue, power, o)
	o = o or {}
	local dust = o.dust or hue:Lerp(rgb(30, 22, 34), 0.72)
	local n = x.low and 6 or 12
	if o.boom ~= false then
		U.sprite(p + UP * r * 0.35, F.boom, hue, r * 1.5, r * 1.8, 0.6, { bright = 2.6, hot = 0.8, z = 1 })
	end
	U.ground(p, F.dust, dust, r * 1.8, r * 3.2, 1, { y = 0.7, bright = 1.4, res = 512, alpha = 0.25 })
	U.ground(p, STILL.shock, hue, r * 0.5, r * 3.6, 0.4, { still = true, y = 0.9, res = 1024, bright = 2.4, hold = 0.2 })
	U.ground(p, V.glow, INK, r * 2.4, r * 3, 1, { hold = 0.3, y = 0.24, alpha = 0.1, bright = 1 })
	for i = 1, n do
		local d = polar(Vector3.zero, i / n * pi * 2 + rnd(-0.15, 0.15), 1)
		Fx.After(0.03, function()
			if o.boom ~= false or i % 3 == 0 and not State.film then
				Fx.Burst(p + d * r * 0.3 + UP * 1.5, { tex = V.smoke, c1 = dust, c2 = K.BLACK, emit = 0, bright = 1, size = r * 0.28, grow = 1.7, endSize = r * 0.6, count = 2, speed = r * 3.6, life = 1.2, alpha = 0.2, dir = d + UP * 0.25, spread = 14, drag = 4.5, gravity = 3, z = -0.5, turn = 40 })
			end
			Fx.Burst(p + d * r * 0.2 + UP * 2, { tex = V.streak, c1 = WHITE, c2 = hue, size = r * 0.2, count = 2, speed = r * 6, life = 0.34, gravity = 0, drag = 6, dir = d + UP * rnd(0.1, 0.8), spread = 10, bright = 2.4 })
		end)
	end
	Fx.Debris(p, rgb(52, 42, 54), Enum.Material.Slate, x.low and 5 or 10, r * 0.06)
	if not State.film then
		Epic.Blow(p, { style = o.style or "stone", c1 = dust, c2 = hue, r = math.clamp(r * 0.5, 7, 14), power = math.min(power, 3), mine = x.mine, quiet = true })
	end
	x.shake(1.2 + power)
	if o.flash and x.flash then
		x.flash(o.flash, 0.6, 0.18)
	end
end

-- Solid things ---------------------------------------------------------------------------------------------------------
-- A thorn as tall as a house: breaks out of the ground, stands, and is pulled back or bursts.
-- o: face (the point it bends towards), lean(t) extra tilt towards it in radians, burst (seconds after which it shatters)
function K.thorn(p, height, hue, rise, life, o)
	o = o or {}
	local h = U.model("thorn", height)
	h.tint(hue, 1)
	local to = o.face or p + Vector3.new(rnd(-1, 1), 0, rnd(-1, 1))
	local flat = Vector3.new(to.X, p.Y, to.Z)
	local yaw = (flat - p).Magnitude > 0.1 and CFrame.lookAt(p, flat) or CFrame.new(p)
	local tilt = CFrame.Angles(rnd(-0.08, 0.08), 0, rnd(-0.16, 0.16))
	K.smoke(p + UP, height * 0.16, 2, { speed = 8 })
	U.actor(h, life, function(_, a)
		local t = a * life
		local up = Fx.Out(span(t, 0, rise))
		local gone = span(t, life - 0.25, life)
		local lean = o.lean and o.lean(t) or 0
		h.put(yaw * CFrame.new(0, -height * (1 - up) * 1.02 - gone * height * (o.sink == false and 0 or 0.7), 0) * CFrame.Angles(-lean, 0, 0) * tilt, 1, o.sink == false and gone or 0)
	end, function()
		if o.sink == false then
			K.burst(p + UP * height * 0.4, height * 0.9, hue, 0.45)
		end
	end)
	return h
end

-- A sword that hangs point down, falls and stays in the ground. from: where it hangs; wait: how long
function K.sword(name, p, length, hue, o)
	o = o or {}
	local h = U.model(name, length)
	h.tint(o.light or hue, o.light and 0.4 or 1)
	local wait, fall, stay = o.wait or 0, o.fall or 0.16, o.stay or 1
	local total = wait + fall + stay
	local high, sink = o.high or 60, (o.sink or 0.24) * length
	local from = p + (o.slant or Vector3.new(rnd(-6, 6), 0, rnd(-6, 6))) + UP * high
	local tip = CFrame.Angles(rnd(-0.16, 0.16), rnd(0, 6), rnd(-0.16, 0.16))
	local landed = false
	U.actor(h, total, function(_, a)
		local t = a * total
		local f = span(t, wait, wait + fall)
		local show = 1 - span(t, 0, o.appear or 0.14)
		local at = (from + UP * math.sin(t * 5 + high) * 0.4):Lerp(p, f * f)
		local d = p - from
		local cf = CFrame.lookAt(at, at + d, Vector3.zAxis) * CFrame.Angles(-pi / 2, 0, 0)
		-- the model stands on its pommel: turned over, its point leads
		h.put(CFrame.new(cf.Position) * cf.Rotation * tip * CFrame.new(0, -length + sink * f, 0), 1, math.max(show, span(t, total - 0.22, total)))
		if f >= 1 and not landed then
			landed = true
			if o.land then
				o.land(p)
			end
		end
	end, o.done)
	if not o.quiet then
		Fx.After(wait, function()
			Fx.Ray(from, p, length * 0.22, hue, fall + 0.22, { hold = 0.4, bright = 2.2 })
			Fx.Ray(from:Lerp(p, 0.3), p, length * 0.07, WHITE, fall + 0.16, { hold = 0.4, bright = 2.6 })
		end)
	end
	return h
end

-- Blocks of nothing that drift. where(i, t) -> CFrame of their middle
function K.cubes(n, size, hue, life, where)
	for i = 1, n do
		local s = size * rnd(0.6, 1.3)
		local h = U.model("voidcube", s)
		h.tint(hue, 1)
		local ax, sp = CFrame.Angles(rnd(0, 6), rnd(0, 6), rnd(0, 6)), rnd(-1.6, 1.6)
		U.actor(h, life, function(_, a)
			local t = a * life
			local k = Fx.Out(span(t, 0, 0.4)) * (1 - span(t, life - 0.3, life))
			h.mid(where(i, t) * ax * CFrame.Angles(sp * t, sp * t * 0.7, 0), math.max(0.03, k))
		end)
	end
end

-- The wheel of the halo as a thing: place(t) -> CFrame of its middle (it faces the front), size(t) 0..1
function K.wheel(height, hue, life, place, o)
	o = o or {}
	local h = U.model("halowheel", height)
	h.tint(hue, 1)
	U.actor(h, life, function(_, a)
		local t = a * life
		h.mid(place(t) * CFrame.Angles(0, 0, t * (o.turn or 0.6)), math.max(0.03, (o.size and o.size(t) or 1) * Fx.Out(span(t, 0, o.appear or 0.3))), math.max(o.alpha or 0, span(t, life - (o.gone or 0.3), life)))
	end)
	return h
end

-- Takes the scenery inside a circle out of sight (it can still be stood on) and returns what brings it back.
-- Only on this screen.
local SHOWS = { SurfaceGui = true, BillboardGui = true, ParticleEmitter = true, PointLight = true, SpotLight = true, SurfaceLight = true, Beam = true, Trail = true, Highlight = true, Fire = true, Smoke = true, Sparkles = true, Decal = false }
local out = 0
function K.Clear(mid, r)
	local map = workspace:FindFirstChild("Map")
	if not map or out > 0 then
		return nil
	end
	out += 1
	K.Bare = true
	local parts, lit = {}, {}
	for _, d in ipairs(map:GetDescendants()) do
		if d:IsA("BasePart") then
			local s = d.Size
			local far = (d.Position - mid) * Vector3.new(1, 0.6, 1)
			if far.Magnitude - math.max(s.X, s.Z) * 0.5 < r then
				d.LocalTransparencyModifier = 1
				table.insert(parts, d)
			end
		elseif SHOWS[d.ClassName] and d.Enabled then
			local p = d:FindFirstAncestorWhichIsA("BasePart")
			if p and (p.Position - mid).Magnitude < r then
				d.Enabled = false
				table.insert(lit, d)
			end
		end
	end
	local done = false
	return function()
		if done then
			return
		end
		done = true
		out -= 1
		K.Bare = nil
		for _, d in ipairs(parts) do
			d.LocalTransparencyModifier = 0
		end
		for _, d in ipairs(lit) do
			d.Enabled = true
		end
	end
end

-- A world of its own: a black sky with a burning horizon and a black floor. Only for whoever casts.
function K.World(x, color, from, to, o)
	o = o or {}
	if not x.mine then
		return
	end
	x.at(from, function()
		local r = o.r or 100
		local h = U.model("voiddome", r)
		h.tint(color, 1, U.NEON)
		local life = to - from
		local mid = o.at or x.origin:Lerp(x.center, 0.5)
		local back = K.Clear(mid, r * 1.06)
		-- the caster is lit, and so is what stands before it: nobody fights in a black hole
		U.glow(x.origin + x.dir * 5 + x.right * 5 + UP * 7, color:Lerp(WHITE, 0.6), 34, 2.4, life)
		U.glow(x.center + UP * 13 - x.dir * 7, color:Lerp(WHITE, 0.45), 36, 2, life)
		U.actor(h, life, function(_, a)
			local t = a * life
			if o.shift then
				h.tint(o.shift(t), 1)
			end
			local gone = math.max(1 - span(t, 0, o.fadeIn or 0.12), span(t, life - (o.fadeOut or 0.3), life))
			h.put(CFrame.new(mid + UP * 0.3) * CFrame.Angles(0, t * 0.05, 0), 1, gone)
			if o.air then -- its own night air (the dome is painted black but for its horizon)
				Air.Room(1 - gone, (o.shift and o.shift(t) or color):Lerp(AIR, 0.22), r, o.air)
			end
			if back and t > life - (o.fadeOut or 0.3) * 0.7 then
				back()
				back = nil
			end
		end, function()
			if back then
				back()
			end
			if o.air then
				Air.Room()
			end
		end)
	end)
end

-- Light and marks ------------------------------------------------------------------------------------------------------
-- a point of light with four long rays: the edge of a blade, a star, a promise
function K.glint(p, size, color, life, o)
	o = o or {}
	U.sprite(p, V.gleam, color, size * 0.3, size, life or 0.3, { bright = 2.4, rot = o.rot or 0, spin = o.spin or 0, hold = 0.3, z = o.z or 2 })
	U.sprite(p, V.gleam, WHITE, size * 0.2, size * 0.6, (life or 0.3) * 0.8, { bright = 2.4, rot = (o.rot or 0) + 45, z = (o.z or 2) + 0.3 })
	U.sprite(p, V.glow, color, size * 0.6, size * 0.8, life or 0.3, { bright = 1.6, alpha = 0.3 })
end
-- threads: thin bright lines from one place to another, each a little later than the last
function K.threads(from, to, n, spread, width, hue, life)
	for i = 1, n do
		Fx.After((i - 1) * 0.02, function()
			local q = to + Vector3.new(rnd(-1, 1), rnd(-0.4, 1), rnd(-1, 1)) * spread
			local m = from:Lerp(q, 0.5) + Vector3.new(rnd(-1, 1), rnd(0, 1), rnd(-1, 1)) * spread * 0.8
			Fx.Ray(from, m, width, hue, life, { hold = 0.5, bright = 2.4, draw = 0.2 })
			Fx.After(life * 0.12, function()
				Fx.Ray(m, q, width, hue, life * 0.88, { hold = 0.5, bright = 2.4, draw = 0.2 })
			end)
		end)
	end
end

-- The camera ---------------------------------------------------------------------------------------------------------
-- pos looks at look; roll in degrees
function K.cam(pos, look, roll)
	return CFrame.lookAt(pos, look) * CFrame.Angles(0, 0, rad(roll or 0))
end
-- shots: { { from, to, function(a, t) return cf, fov end }, ... }; a runs 0..1. Between shots the picture cuts.
-- Outside of them the ultimate's own camera takes over.
-- A fourth value, true: the shot belongs to the caster alone and no enemy is in it.
function K.Film(x, shots)
	x.lens = function(t)
		for _, s in ipairs(shots) do
			if t >= s[1] and t < s[2] then
				local cf, fov = s[3](span(t, s[1], s[2]), t)
				-- a hand holds it
				local n = t * 1.7
				x.alone = s[4]
				return cf * CFrame.Angles(math.sin(n * 1.3) * 0.004, math.sin(n) * 0.005, math.sin(n * 0.7) * 0.004), fov or 60, true
			end
		end
	end
end
-- a point by the caster: ahead, to the right, up
function K.at(x, f, r, u)
	return x.origin + x.dir * (f or 0) + x.right * (r or 0) + UP * (u or 0)
end

-- Pictures of ink for a technique; an ultimate has x.impact
function K.ink(x, run, at, o)
	if x.mine then
		o = o or {}
		local models = { x.char }
		for _, m in ipairs(Impact.Near(at, o.r or 30, 5)) do
			table.insert(models, m)
		end
		Impact.Show(run, { at = at, models = models, c1 = x.c1, c2 = x.c2, turn = o.turn })
	end
end
K.Lines, K.Punch, K.Edge = Epic.Lines, Epic.Punch, Epic.Edge

return K
