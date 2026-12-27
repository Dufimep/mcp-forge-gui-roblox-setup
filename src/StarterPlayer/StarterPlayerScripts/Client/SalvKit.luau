-- StarterPlayer.StarterPlayerScripts.Client.SalvKit (ModuleScript)
-- The brushes of Forgotten Salvation: clocks that stop, cuts that stay in the air as thin white lines, a sky of glass and
-- what comes down through it, blades that grow round a crater, a hole in the light. Bright first: silver, his blue, gold.
-- On top of VarekhKit. Used by SalvStrike, SalvTech, SalvUlt, SalvRise, OverFx.
local Icons = require(game:GetService("ReplicatedStorage").Shared.Icons)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local Night = require(script.Parent.Night)
local Epic = require(script.Parent.Epic)
local State = require(script.Parent.State)
local V, F, STILL, WHITE, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local BLACK = Color3.fromRGB(6, 6, 14)

local S = {}
-- of each form: the colour that carries it, the light in it, and the gold of its clocks
S.Ink = {
	{ hue = rgb(72, 132, 255), core = rgb(222, 236, 255), gold = rgb(255, 222, 156), dust = rgb(120, 136, 176) },
	{ hue = rgb(52, 108, 255), core = rgb(204, 226, 255), gold = rgb(226, 216, 190), dust = rgb(104, 122, 172) },
	{ hue = rgb(60, 128, 255), core = rgb(230, 240, 255), gold = rgb(255, 206, 112), dust = rgb(128, 134, 164) },
	{ hue = rgb(92, 112, 255), core = rgb(236, 238, 255), gold = rgb(255, 204, 106), dust = rgb(130, 128, 170) },
	{ hue = rgb(138, 92, 255), core = rgb(242, 234, 255), gold = rgb(255, 200, 96), dust = rgb(136, 122, 172) },
}
function S.of(x)
	return S.Ink[x.tech and x.tech.form or x.stage or 1] or S.Ink[1]
end

-- Pictures of ink that belong to him (Impact) ------------------------------------------------------------------------------
local function pics(...)
	return { ... }
end
-- the hand of a clock jumps: tick (black), tock (white)
function S.Tick(c)
	return pics(
		{ back = BLACK, ink = { { STILL.clock, WHITE, size = 0.95, turn = 0, centre = true } }, shapes = c, t = 0.07 },
		{ back = WHITE, ink = { { "lines", BLACK, size = 1.9 }, { STILL.clock, BLACK, size = 1.25, turn = 30, centre = true } }, shapes = BLACK, t = 0.07 }
	)
end
-- one cut through all of it, and the glass goes
function S.Cut(c, turn)
	turn = turn or rnd(-30, -14)
	return pics(
		{ back = BLACK, over = { { "slash", WHITE, size = 1.5, turn = turn } }, shapes = WHITE, t = 0.06 },
		{ back = WHITE, over = { { "crack", BLACK, size = 1.5 }, { "slash", BLACK, size = 1.35, turn = turn } }, shapes = BLACK, t = 0.06 },
		{ back = c, ink = { { "crown", WHITE, size = 1.4 } }, shapes = BLACK, t = 0.05 }
	)
end
-- a wedge of light from the ground to the sky
function S.Wedge(c)
	return pics(
		{ back = BLACK, over = { { "slash", WHITE, size = 1.8, turn = -84 } }, shapes = c, t = 0.06 },
		{ back = WHITE, ink = { { "lines", BLACK, size = 1.4 } }, over = { { "slash", c, size = 1.5, turn = -84 } }, shapes = BLACK, t = 0.06 }
	)
end
-- the sun goes out, and comes back all at once
function S.Nova(c, gold)
	return pics(
		{ back = WHITE, ink = { { "ring", BLACK, size = 0.8 } }, shapes = BLACK, t = 0.06 },
		{ back = BLACK, ink = { { "ring", WHITE, size = 1.2 }, { "crown", gold, size = 0.7 } }, shapes = BLACK, t = 0.06 },
		{ back = WHITE, ink = { { "lines", BLACK, size = 1.4 }, { "ring", c, size = 1.7 } }, shapes = BLACK, t = 0.06 }
	)
end

-- Time stands still: the colour goes out of the world for so many seconds (on the caster's screen)
function S.Still(x, seconds, o)
	o = o or {}
	if x.mine then
		Night.Fall(x.tech and "still" or "ult", { dim = o.dim or 0.4, tint = o.tint or rgb(206, 222, 255), sky = o.sky or rgb(20, 30, 84), sat = o.sat or -0.82, contrast = o.contrast or 0.2, bright = o.bright, clear = o.clear }, seconds)
	end
end

-- Things ---------------------------------------------------------------------------------------------------------------------
-- The great clock. place(t) -> CFrame of its middle, its face to the front. o: hours(t) -> hours shown, turn, appear, gone, alpha
function S.clock(height, life, place, o)
	o = o or {}
	local h = U.model("bigclock", height)
	if o.tint then
		h.tint(o.tint, o.amount or 0.5)
	end
	local appear, gone = o.appear or 0.35, o.gone or 0.3
	U.actor(h, life, function(_, a)
		local t = a * life
		local hours = o.hours and o.hours(t) or t
		h.rig:turn("HandM", 0, 0, -hours * 360)
		h.rig:turn("HandH", 0, 0, -hours * 30)
		h.rig:turn("Works", 0, 0, hours * 22)
		h.rig:turn("Outer", 0, 0, hours * 12 + t * (o.turn or 8))
		local k = Fx.Out(span(t, 0, appear))
		h.mid(place(t) * CFrame.Angles(0, 0, (1 - k) * -1.2), math.max(0.03, (0.4 + 0.6 * k) * (o.size and o.size(t) or 1)), math.max(o.alpha or 0, 1 - span(t, 0, appear * 0.7), span(t, life - gone, life)))
	end)
	return h
end
-- the face of a clock on the ground, with hands of light. o: hours(t)
function S.dial(p, r, life, ink, o)
	o = o or {}
	U.ground(p, STILL.clock, o.color or ink.core, r * 2 * (o.from or 0.5), r * 2, life, { still = true, res = 1024, hold = o.hold or 0.85, bright = o.bright or 1.7, y = o.y or 0.6, spin = o.spin or 0, alpha = o.alpha })
	U.ground(p, V.ring, ink.gold, r * 2.1 * (o.from or 0.5), r * 2.12, life, { res = 512, hold = o.hold or 0.85, bright = 1.5, alpha = 0.35, y = (o.y or 0.6) + 0.1 })
	U.ground(p, V.glow, ink.hue, r * 1.2, r * 1.7, life, { hold = o.hold or 0.85, y = 0.3, alpha = 0.72, bright = 0.9 })
end
-- wheels of the sky, turning into each other round a place
function S.gears(mid, r, height, life, o)
	o = o or {}
	for i = 1, Fx.Low() and 2 or o.n or 4 do
		local h = U.model("skygear", height * ({ 1, 0.62, 0.8, 0.5, 0.7 })[(i - 1) % 5 + 1])
		local a0, tall = i * 2.2, h.height
		local away = i == 1 and 0 or r * ({ 0, 0.86, 0.95, 0.7, 1 })[(i - 1) % 5 + 1]
		U.actor(h, life, function(_, a)
			local t = a * life
			local k = Fx.Out(span(t, 0.06 * i, 0.5 + 0.06 * i))
			local face = o.face or CFrame.Angles(pi / 2, 0, 0)
			h.mid(CFrame.new(mid) * face * CFrame.new(math.sin(a0) * away, math.cos(a0) * away, i * 1.4) * CFrame.Angles(0, 0, (i % 2 == 0 and -1 or 1) * t * (o.speed or 0.9) * 10 / tall), math.max(0.03, k), math.max(1 - k, span(t, life - 0.35, life)))
		end)
	end
end
-- A pane of glass, whole; at = when it breaks (seconds). cf: its middle, the caster on its front side. o: fly, fall, tint, back
function S.glass(cf, size, at, life, o)
	o = o or {}
	local h = U.model("skyglass", size)
	h.tint(o.tint or rgb(176, 206, 255), 0.55, U.NEON) -- light in it: a pane that only shows where it is
	local clear = o.clear or 0.5
	local list = {}
	for name, j in pairs(h.rig.joints) do
		if string.sub(name, 1, 5) == "Shard" then
			local p = j.c0.Position - Vector3.new(0, size / 2, 0)
			local far = p.Magnitude / size * 2
			table.insert(list, { j = j, dir = (p.Magnitude > 0.01 and p.Unit or UP), late = far * 0.1, v = rnd(0.7, 1.4), axis = Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)).Unit, spin = rnd(3, 9), z = rnd(0.4, 1.3) })
		end
	end
	local fly, fall = (o.fly or 1) * size, o.fall or 0
	U.actor(h, life, function(_, a)
		local t = a * life
		h.mid(cf, 1, math.max(clear + (t > at and 0.12 or 0), 1 - span(t, 0, o.appear or 0.08), span(t, life - 0.3, life)))
		-- before it goes the cracks open a little; then every piece for itself
		local crack = 0.05 * span(t, at * 0.4, at)
		local down = cf.Rotation:Inverse() * Vector3.new(0, -1, 0)
		for _, s in ipairs(list) do
			local q = math.max(0, t - at - s.late)
			local go = q > 0 and (1 - math.exp(-q * 3.4)) * s.v or 0
			local off = s.dir * (size * crack * 0.3 + fly * 0.42 * go) + Vector3.new(0, 0, o.back and 1 or -1) * fly * 0.5 * go * s.z + down * fall * q * q
			s.j.w.C0 = CFrame.new(off) * s.j.c0 * CFrame.fromAxisAngle(s.axis, s.spin * q)
		end
	end)
	if o.hit ~= false then
		Fx.After(at, function()
			local p = cf.Position
			U.sprite(p, V.shatter, WHITE, size * 0.5, size * 1.3, 0.32, { bright = 2.4, z = 1 })
			U.sprite(p, V.rays, o.hue or rgb(110, 160, 255), size * 0.6, size * 1.5, 0.34, { bright = 2.2, rot = rnd(0, 90) })
			Fx.Burst(p, { tex = V.shard, c1 = WHITE, c2 = o.hue or rgb(110, 160, 255), size = size * 0.05, count = Fx.Low() and 8 or 18, speed = size * 2.4, life = 0.9, gravity = -34, drag = 1.6, bright = 2 })
		end)
	end
	return h
end
-- Lines: what a cut leaves in the air when nothing may move. Thin, white, very long; until = when they go
function S.lines(mid, r, n, life, ink, o)
	o = o or {}
	for i = 1, n do
		local d = Vector3.new(rnd(-1, 1), rnd(-0.55, 0.55), rnd(-1, 1))
		d = d.Magnitude > 0.1 and d.Unit or UP
		local p = mid + Vector3.new(rnd(-1, 1), rnd(-0.28, 0.4), rnd(-1, 1)) * r * 0.62
		p = Vector3.new(p.X, math.max(p.Y, mid.Y - r * 0.2), p.Z)
		local len = r * rnd(1.1, 2)
		local w = o.w or 0.16
		Fx.Ray(p - d * len / 2, p + d * len / 2, w * 7, ink.hue, life, { draw = o.draw or 0.06, hold = o.hold or 0.92, bright = 1.8 })
		Fx.Ray(p - d * len / 2, p + d * len / 2, w * 2.6, WHITE, life, { draw = o.draw or 0.06, hold = o.hold or 0.94, bright = 2.6 })
	end
end
-- One cut in the plane of cf: a bright bow, a thin gold edge, and white in the heart
function S.arc(cf, size, life, ink, o)
	o = o or {}
	local spin, travel = o.spin or -80, o.travel or 3
	Fx.Flat(cf, F.slash, ink.hue, size * 0.88, size * 1.1, life * 1.15, { spin = spin, travel = travel, bright = 2.7, hot = 1, res = 512 })
	Fx.Flat(cf * CFrame.new(0, 0.14, -0.1), F.crescent, WHITE, size * 0.86, size * 1.0, life * 0.8, { spin = spin * 1.05, travel = travel * 1.1, bright = 2.6, res = 512, alpha = 0.05 })
	if o.gold ~= false then
		Fx.Flat(cf * CFrame.new(0, 0.28, -0.5), F.crescent, ink.gold, size * 0.98, size * 1.2, life, { spin = spin * 0.9, travel = travel * 1.5, bright = 2.2, res = 512, alpha = 0.25 })
	end
	if o.echo then
		Fx.After(life * 0.35, function()
			Fx.Flat(cf * CFrame.new(0, 0.4, -1.4), F.crescent, ink.hue, size * 1.02, size * 1.36, life, { spin = spin * 0.5, travel = travel * 2.2, bright = 2, res = 512, alpha = 0.2 })
		end)
	end
end
-- a straight cut along the X axis of cf, seen from any side
function S.cut(cf, size, ink, life, o)
	o = o or {}
	for i = 0, 1 do
		local f = cf * CFrame.Angles(i * pi / 2, 0, 0)
		Fx.Flat(f, F.cut, ink.hue, size, size * 1.12, life, { res = 512, bright = o.bright or 2.8, hot = 1 })
	end
	local d = cf.RightVector * size * 0.5
	Fx.Ray(cf.Position - d, cf.Position + d, size * 0.03, WHITE, life * 0.8, { draw = 0.1, hold = 0.4, bright = 2.8 })
end

-- Weapons out of the broken sky: eclipse1 a sword, 2 a lance, 3 a glaive
function S.fall(kind, p, long, ink, o)
	o = o or {}
	return K.sword("eclipse" .. kind, p, long, ink.hue, { wait = o.wait or 0, fall = o.fall or 0.14, stay = o.stay or 1, high = o.high or 48, sink = o.sink or 0.22, slant = o.slant, light = ink.core, appear = 0.05, land = function()
		if o.land then
			o.land()
		end
		U.ground(p, STILL.shock, ink.hue, long * 0.3, long * 1.5, 0.34, { still = true, res = 512, bright = 2.4, y = 0.7 })
		U.ground(p, V.glow, ink.hue, long * 0.8, long * 1.1, 0.5, { bright = 1.8, y = 0.4 })
		Fx.Ray(p, p + UP * long * 0.8, long * 0.34, ink.hue, (o.stay or 1) * 0.96, { draw = 0.05, hold = 0.8, bright = 1.5, alpha = 0.35 })
		U.sprite(p + UP * long * 0.16, V.gleam, ink.core, long * 0.3, long * 0.9, 0.22, { bright = 2.4, z = 1 })
		Fx.Burst(p + UP * 0.6, { tex = V.shard, c1 = WHITE, c2 = ink.hue, size = long * 0.06, count = Fx.Low() and 2 or 5, speed = 30, life = 0.6, gravity = -46, dir = UP, spread = 62, bright = 2 })
		Fx.Burst(p + UP * 0.6, { tex = V.smoke, c1 = ink.dust, c2 = ink.dust, emit = 0.2, bright = 1.2, size = long * 0.16, grow = 1.6, endSize = long * 0.34, count = 2, speed = 9, life = 0.7, alpha = 0.45, dir = UP, spread = 80, drag = 3 })
	end })
end
-- blades of dark glass that grow round a crater, bent inwards
function S.fangs(p, r, n, height, life, ink, o)
	o = o or {}
	for i = 1, n do
		local a = i / n * pi * 2 + (o.turn or 0)
		local tall = height * rnd(0.72, 1.1)
		local q = polar(p, a, r * rnd(0.94, 1.06))
		local eye = workspace.CurrentCamera.CFrame.Position
		local near = Vector3.new(eye.X - p.X, 0, eye.Z - p.Z)
		if near.Magnitude > 1 and near.Unit:Dot((q - p).Unit) > 0.35 then
			tall *= 0.36 -- those between you and him stay low
		end
		local h = U.model("salvfang", tall)
		local yaw = CFrame.lookAt(q, Vector3.new(p.X, q.Y, p.Z)) * CFrame.Angles(rnd(-0.1, 0.12), rnd(-0.2, 0.2), rnd(-0.14, 0.14))
		local late = (o.late or 0.05) * (i % 3)
		U.actor(h, life, function(_, k)
			local t = k * life
			local up = Fx.Out(span(t, late, late + 0.16))
			local down = span(t, life - 0.35, life)
			h.put(yaw * CFrame.new(0, -tall * (1 - up) - tall * 0.8 * down * down, 0), 1, 0)
		end)
		if i % 2 == 0 then
			Fx.After(late, function()
				U.sprite(q + UP * tall * 0.4, V.glow, ink.hue, tall * 0.6, tall * 1.2, 0.4, { bright = 1.8, alpha = 0.3, z = 1 })
			end)
		end
	end
end

-- a tower of light, clean from top to bottom
function S.pillar(p, h, w, color, life)
	local function rise(a)
		return h * (0.3 + 0.7 * Fx.Out(math.min(1, a * 5)))
	end
	local function mid(a)
		return p + UP * rise(a) * 0.47
	end
	local function wide(a)
		return w * (0.4 + 0.6 * Fx.Out(math.min(1, a * 7))) * (1 - 0.85 * smooth(span(a, 0.5, 1))) * (1 + 0.05 * math.sin(a * life * 44))
	end
	local z = math.min(w * 0.2, 6)
	U.sprite(mid, V.glow, color, h, h, life, { size = function(a) return rise(a) * 1.2 end, wide = function(a) return wide(a) * 3 end, bright = 1.3, alpha = 0.5, hold = 0.6, z = z - 1, full = true })
	U.sprite(mid, V.beam, color, h, h, life, { size = rise, wide = function(a) return wide(a) * 1.5 end, bright = 2.6, hold = 0.65, z = z, full = true })
	U.sprite(mid, V.beam, WHITE, h, h, life * 0.9, { size = rise, wide = function(a) return wide(a) * 0.5 end, bright = 2.6, hold = 0.6, z = z + 0.6, full = true })
	U.ground(p, V.glow, color, w * 1.2, w * 2.6, life, { bright = 2, hold = 0.6, y = 0.5 })
	Fx.Burst(p + UP, { tex = V.streak, c1 = WHITE, c2 = color, size = w * 0.4, count = Fx.Low() and 2 or 5, speed = h * 0.9, life = 0.4, gravity = 0, drag = 3, dir = UP, spread = 14, bright = 2.4 })
end

-- Where a great blow of his lands: light first, then the ground. power 1..3
function S.blast(x, p, r, ink, power, o)
	o = o or {}
	U.sprite(p + UP * r * 0.4, V.glow, ink.core, r * 1.8, r * 2.6, 0.32, { bright = 2.6, z = 2, hold = 0.25 })
	U.sprite(p + UP * r * 0.4, V.gleam, WHITE, r * 1.2, r * 3, 0.34, { bright = 2.6, z = 3, spin = 20 })
	U.ground(p, STILL.starcrack, ink.hue, r * 1.1, r * 2.1, 1.5, { still = true, res = 1024, hold = 0.55, bright = 2.5, y = 0.5, cool = ink.hue })
	U.ground(p, STILL.shock, ink.core, r * 0.5, r * 3.2, 0.42, { still = true, res = 1024, bright = 2.4, y = 0.9 })
	U.ground(p, V.ring, ink.gold, r * 0.6, r * 2.7, 0.55, { res = 512, bright = 2.2, y = 1 })
	Fx.Burst(p + UP * 2, { tex = V.streak, c1 = WHITE, c2 = ink.hue, size = r * 0.24, count = x.low and 10 or 22, speed = r * 6, life = 0.36, gravity = 0, drag = 6, dir = UP, spread = 86, bright = 2.6 })
	Fx.Burst(p + UP * 2, { tex = V.star, c1 = ink.gold, c2 = ink.core, size = r * 0.09, count = x.low and 6 or 14, speed = r * 2.6, life = 1.3, gravity = -12, drag = 2, dir = UP, spread = 80, bright = 2.2 })
	if power >= 2 then
		S.pillar(p, r * 3.2, r * 0.6, ink.hue, 0.8)
	end
	if power >= 3 then
		U.sprite(p + UP * r * 0.6, V.rays, ink.core, r * 2.4, r * 4.4, 0.5, { bright = 2.2, z = -1, spin = 26, alpha = 0.15 })
		U.sprite(p + UP * r * 0.6, STILL.star5, ink.gold, r * 1.2, r * 3, 0.42, { bright = 2.4, z = 1, still = true, res = 512, spin = -30 })
		U.sphere(p + UP * 3, r * 0.5, r * 3.6, 0.45, ink.core, { t0 = 0.5 })
		U.ground(p, STILL.shock, ink.gold, r * 0.8, r * 4.6, 0.6, { still = true, res = 1024, bright = 2.2, y = 1.1 })
	end
	-- the ground that gives way: pale dust in a wall, stones, and the shake of it
	U.ground(p, F.dust, ink.dust, r * 1.5, r * 2.8, 0.9, { y = 0.7, bright = 1.6, res = 512, alpha = 0.3 })
	Fx.Debris(p, ink.dust:Lerp(BLACK, 0.4), Enum.Material.Slate, x.low and 4 or 9, r * 0.055)
	for i = 1, x.low and 4 or 8 do
		local d = polar(Vector3.zero, i / 8 * pi * 2, 1)
		Fx.Burst(p + d * r * 0.4 + UP * 1.4, { tex = V.smoke, c1 = ink.dust, c2 = ink.core, emit = 0.25, bright = 1.2, size = r * 0.24, grow = 1.6, endSize = r * 0.5, count = 1, speed = r * 3, life = 0.9, alpha = 0.5, dir = d + UP * 0.2, spread = 16, drag = 4.5, z = -0.5 })
	end
	if not o.quiet and not State.film then
		Epic.Blow(p, { style = "light", c1 = ink.core, c2 = ink.hue, r = math.clamp(r * 0.5, 7, 14), power = math.min(power, 3), mine = x.mine, quiet = true })
	end
	x.shake(1 + power * 0.8)
end
-- dust of light that hangs, gold and white, as long as something lasts
function S.motes(p, r, seconds, ink, o)
	o = o or {}
	U.rising(p, r, seconds, { tex = V.star, c1 = ink.gold, c2 = ink.core, rate = o.rate or 20, size = o.size or 0.7, speed = o.speed or 5, life = 1.1, gravity = o.gravity or 4, spread = 24 })
end

-- Where a burning stone lands: a flash, rays, tongues of fire thrown outwards, embers, and the smoke after them
function S.fire(p, r, fire, ember, low)
	U.sprite(p + UP * r * 0.3, V.glow, ember, r * 1.5, r * 2.4, 0.3, { bright = 2.6, z = 2, hold = 0.2 })
	U.sprite(p + UP * r * 0.3, V.rays, WHITE:Lerp(ember, 0.4), r * 1.2, r * 3, 0.32, { bright = 2.4, z = 1.5, spin = 40 })
	U.ground(p, V.glow, fire, r * 1.6, r * 2.8, 0.7, { bright = 2, y = 0.5, hold = 0.3 })
	local n = low and 4 or 7
	for i = 1, n do
		local d = polar(Vector3.zero, i / n * pi * 2 + rnd(-0.2, 0.2), 1) + UP * rnd(0.7, 1.6)
		Fx.Burst(p + UP, { tex = V.flame, c1 = ember, c2 = fire, size = r * 0.36, grow = 1.5, endSize = r * 0.12, count = 2, speed = r * rnd(2.6, 4), life = 0.5, gravity = -r * 3, drag = 3, dir = d.Unit, spread = 12, bright = 2.4 })
	end
	Fx.Burst(p + UP, { tex = V.star, c1 = ember, c2 = fire, size = r * 0.09, count = low and 5 or 12, speed = r * 3.4, life = 0.9, gravity = -26, drag = 1.6, dir = UP, spread = 74, bright = 2.6 })
	Fx.Burst(p + UP * 1.5, { tex = V.smoke, c1 = fire:Lerp(rgb(90, 70, 84), 0.7), c2 = rgb(120, 104, 120), emit = 0.1, bright = 1, size = r * 0.3, grow = 1.8, endSize = r * 0.75, count = low and 2 or 4, speed = r * 0.9, life = 1.1, alpha = 0.5, dir = UP, spread = 60, drag = 2, z = -1 })
end

-- A stone from up there: from -> to in `fall` seconds, burning
function S.meteor(x, from, to, size, fall, ink, land)
	local h = U.model("salvmeteor", size)
	local tail = U.trail(ink.gold, rgb(255, 110, 60), size * 1.1, 0.28)
	local axis, acc = Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)).Unit, 0
	local d = (to - from).Unit
	U.sprite(function(a) return from:Lerp(to, a ^ 1.5) end, V.glow, rgb(255, 150, 80), size * 2.6, size * 3.4, fall, { bright = 2, alpha = 0.15, hold = 0.98, z = -size * 0.4, linear = true })
	U.actor(h, fall, function(_, a, dt)
		local p = from:Lerp(to, a ^ 1.5)
		h.mid(CFrame.new(p) * CFrame.fromAxisAngle(axis, a * fall * 7), 1, 1 - span(a, 0, 0.12))
		tail.move(p)
		acc += dt * (x.low and 12 or 30)
		while acc > 1 do
			acc -= 1
			Fx.Burst(p - d * size * 0.4, { tex = V.flame, c1 = rgb(255, 226, 160), c2 = rgb(255, 96, 70), size = size * 0.5, grow = 1.1, endSize = size * 0.1, count = 1, speed = size * 1.4, life = 0.42, dir = -d, spread = 20, drag = 1, bright = 2.2 })
		end
	end, function()
		tail.kill()
		land()
	end)
end

-- A hole in the light. pos(t), size(t): its middle and how thick it is; it has a rim of light and a disc that falls into it
function S.hole(x, life, pos, size, ink)
	local ball = Instance.new("Part") -- round, where Fx's own ball is cut like a stone
	ball.Shape, ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow = Enum.PartType.Ball, true, false, false, false, false
	ball.Material, ball.Color, ball.Transparency = Enum.Material.Neon, Color3.new(), 0
	ball.Parent = workspace.CurrentCamera
	local function d(a)
		return math.max(0.05, size(a * life))
	end
	local function mid(a)
		return pos(a * life)
	end
	-- the light behind it, and the ring the light makes going round
	U.sprite(mid, V.glow, ink.hue, 1, 1, life, { size = function(a) return d(a) * 4.2 end, bright = 1.2, alpha = 0.5, hold = 0.96, z = -4, full = true })
	U.sprite(mid, V.glow, rgb(255, 120, 200), 1, 1, life, { size = function(a) return d(a) * 2.7 end, bright = 1.1, alpha = 0.55, hold = 0.96, z = -3, full = true })
	U.sprite(mid, F.vortex, ink.hue, 1, 1, life, { size = function(a) return d(a) * 3.6 end, bright = 2.2, hold = 0.96, spin = -520 * life / 3, z = -2, alpha = 0.15, full = true })
	U.sprite(mid, V.ring, ink.gold, 1, 1, life, { size = function(a) return d(a) * 2.7 end, bright = 1.5, hold = 0.97, z = 0.8, alpha = 0.4, full = true })
	-- and its face, black through every haze that hangs before it: drawn just in front of the ball, and that much smaller
	local function near(a)
		return (d(a) * 0.5 + 2.5) / math.max(8, (workspace.CurrentCamera.CFrame.Position - mid(a)).Magnitude)
	end
	U.sprite(function(a)
		return mid(a):Lerp(workspace.CurrentCamera.CFrame.Position, math.min(0.9, near(a)))
	end, F.blackhole, ink.core, 60, 60, life, { size = function(a) return d(a) * 2.5 * (1 - math.min(0.9, near(a))) end, bright = 1.3, hold = 0.97, full = true })
	local acc = 0
	Fx.Run(life, function(a, dt)
		local t = a * life
		local s, p = math.max(0.05, size(t)), pos(t)
		ball.Size, ball.CFrame = Vector3.new(s, s, s), CFrame.new(p)
		-- what it eats
		acc += dt * (x.low and 14 or 34)
		while acc > 1 do
			acc -= 1
			local dir = Vector3.new(rnd(-1, 1), rnd(-0.7, 0.7), rnd(-1, 1)).Unit
			local far = s * rnd(2.4, 4.6)
			local side = dir:Cross(UP).Unit
			Fx.Burst(p + dir * far, { tex = V.streak, c1 = WHITE, c2 = rnd(0, 1) > 0.5 and ink.hue or ink.gold, size = s * 0.22, grow = 1.4, endSize = 0.1, count = 1, speed = far / 0.42, even = 0.95, drag = 0, life = 0.4, gravity = 0, dir = -dir + side * 0.55, spread = 2, bright = 2.4 })
		end
	end, function()
		ball:Destroy()
	end)
end
-- stones and slabs torn up from the ground, round and round and in. pos(t): where to
function S.torn(x, from, r, n, life, pos, ink)
	for i = 1, x.low and math.ceil(n / 2) or n do
		local p = Fx.Part("block")
		p.Material, p.Color, p.Transparency = Enum.Material.Slate, ink.dust:Lerp(BLACK, rnd(0.4, 0.75)), 1
		local s = Vector3.new(rnd(0.8, 3.2), rnd(0.6, 1.8), rnd(0.8, 2.6))
		local a0, far, late = rnd(0, 6.28), r * rnd(0.5, 1), rnd(0, 0.45) * life
		local axis = Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)).Unit
		Fx.Run(life, function(a)
			local t = a * life
			local k = span(t, late, life)
			local q = polar(from, a0 + k * k * 7, far)
			local at = q:Lerp(pos(t), k ^ 2.4) + UP * (math.sin(math.min(1, k * 1.6) * pi / 2) * 5 * (1 - k))
			p.Size = s * math.max(0.04, 1 - k ^ 5)
			p.Transparency = k <= 0 and 1 or 0
			p.CFrame = CFrame.new(at) * CFrame.fromAxisAngle(axis, k * 14)
		end, function()
			Fx.Free(p, "block")
		end)
	end
end
-- a blade grown to the size of what he feels. place(t) -> CFrame of the grip, the blade along +Y
function S.sword(form, length, life, place, o)
	o = o or {}
	local h = U.model(form >= 4 and "salvblade2" or "salvblade1", length)
	h.rig:alpha(1)
	U.actor(h, life, function(_, a)
		local t = a * life
		h.put(place(t), 1, math.max(o.alpha or 0, 1 - span(t, 0, o.appear or 0.1), span(t, life - (o.gone or 0.2), life)))
	end)
	return h
end

S.WHITE, S.BLACK = WHITE, BLACK
return S
