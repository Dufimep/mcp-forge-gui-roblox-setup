-- StarterPlayer.StarterPlayerScripts.Client.CaldrithKit (ModuleScript)
-- The brushes of the knight of the drowned moon: a heavy blade that drags black water behind it, a tide that comes out of
-- the ground, a mist that eats the light. On top of VarekhKit. Used by CaldrithStrike, CaldrithTech, CaldrithUlt.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local BLACK = Color3.new()
local V, F, STILL, INK, WHITE, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.INK, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad

local C = {}
-- of each evolution: the colour that carries it, the light in it, and what its smoke is made of
C.Ink = {
	{ hue = rgb(96, 126, 236), core = rgb(200, 232, 255), smoke = rgb(26, 28, 52) },
	{ hue = rgb(136, 58, 255), core = rgb(212, 184, 255), smoke = rgb(34, 14, 62) },
	{ hue = rgb(28, 112, 255), core = rgb(166, 230, 255), smoke = rgb(10, 24, 62) },
	{ hue = rgb(104, 112, 255), core = rgb(236, 242, 255), smoke = rgb(24, 26, 66) },
	{ hue = rgb(124, 38, 255), core = rgb(214, 196, 255), smoke = rgb(38, 10, 68) },
}

-- the abyss itself: heavy smoke with a rim of light in it
function C.mist(p, size, count, ink, o)
	o = o or {}
	Fx.Burst(p, { tex = V.smoke, c1 = ink.smoke, c2 = K.BLACK, emit = 0, bright = 1, size = size, grow = 1.7, endSize = size * 2.1, count = math.ceil(count * 1.4), speed = o.speed or 12, life = o.life or 1.1, alpha = o.alpha or 0.05, dir = o.dir, spread = o.spread or 60, drag = 3, gravity = o.gravity or 6, z = o.z or -0.6, turn = 50 })
	Fx.Burst(p, { tex = V.flame, c1 = ink.hue, c2 = ink.hue, size = size * 0.55, grow = 1.2, endSize = 0.1, count = math.ceil(count * 0.5), speed = (o.speed or 12) * 0.8, life = (o.life or 1) * 0.6, alpha = 0.2, dir = o.dir, spread = o.spread or 60, drag = 3, gravity = (o.gravity or 6) * 1.6, bright = 2 })
end
-- drops: thrown up, and they come down again
function C.drops(p, size, count, speed, ink, o)
	o = o or {}
	Fx.Burst(p, { tex = V.streak, c1 = WHITE, c2 = ink.hue, size = size * 1.9, count = count, speed = speed, life = 0.32, gravity = 0, drag = 5, dir = o.dir or UP, spread = o.spread or 55, bright = 2.4 })
	Fx.Burst(p, { tex = V.glow, c1 = ink.core, c2 = ink.hue, size = size * 0.55, endSize = size * 0.2, count = count, speed = speed * 0.7, life = 0.8, gravity = -58, drag = 0.6, dir = o.dir or UP, spread = o.spread or 55, bright = 2 })
end

-- how bright a colour may burn before nothing is left of it but white
local function lit(color, b)
	local _, sat = color:ToHSV()
	return b * (0.62 + 0.38 * math.clamp(sat * 2.2, 0, 1))
end
-- a straight cut through the air along the X axis of cf, seen from any side: two planes of it, and its dark
function C.cut(cf, size, ink, life, o)
	o = o or {}
	for i = 0, 1 do
		local f = cf * CFrame.Angles(i * pi / 2, 0, 0)
		Fx.Flat(f * CFrame.new(0, -0.1, 0), F.cut, ink.hue, size, size * 1.1, life, { res = 512, bright = o.bright or 2.6, hot = 0.8 })
		Fx.Flat(f * CFrame.new(0, 0.1, 0), F.cut, K.BLACK, size * 0.9, size * 0.98, life * 1.2, { res = 512, bright = 1 })
	end
end

-- One cut of the great sword in the plane of cf. It is black: the light is only what shows round its edge
function C.arc(cf, size, life, ink, o)
	o = o or {}
	local spin, travel = o.spin or -70, o.travel or 3
	-- the light behind it
	Fx.Flat(cf * CFrame.new(0, -0.25, 0.5), F.slash, ink.hue, size * 0.93, size * 1.13, life * 1.1, { spin = spin, travel = travel, bright = 2.5, hot = 0.5, res = 512 })
	-- the dark itself, and it stays a moment longer
	Fx.Flat(cf, F.slash, K.BLACK, size * 0.87, size * 1.03, life * 1.5, { spin = spin * 0.92, travel = travel * 0.9, bright = 1, res = 512 })
	Fx.Flat(cf * CFrame.new(0, 0.12, 0.5), F.slash, K.BLACK, size * 0.7, size * 0.86, life * 1.3, { spin = spin * 0.8, travel = travel * 0.7, bright = 1, res = 512, alpha = 0.1 })
	-- a line of light along the edge
	Fx.Flat(cf * CFrame.new(0, 0.3, -0.2), F.crescent, ink.core, size * 0.95, size * 1.1, life * 0.62, { spin = spin * 1.06, travel = travel * 1.2, bright = lit(ink.core, 2.2), hot = 0.3, res = 512, alpha = 0.2 })
	if o.echo then -- it cuts the air, and a breath later the air notices
		Fx.After(life * 0.4, function()
			Fx.Flat(cf * CFrame.new(0, 0.4, -1.5), F.crescent, ink.hue, size * 1.02, size * 1.3, life, { spin = spin * 0.5, travel = travel * 2, bright = 2, res = 512, alpha = 0.1 })
			Fx.Flat(cf * CFrame.new(0, 0.6, -1.1), F.crescent, K.BLACK, size * 0.97, size * 1.24, life * 1.1, { spin = spin * 0.5, travel = travel * 2, bright = 1, res = 512 })
		end)
	end
end

-- black water, standing: its rim lit from behind
function C.jet(p, h, life, ink, o)
	o = o or {}
	local wide, z = o.wide or 1.25, o.z or 0
	U.sprite(p, F.splash, o.pale and ink.core or ink.hue, h * 1.02, h * 1.46, life, { bright = o.pale and lit(ink.core, 2.2) or 2.6, hot = 0.5, z = z - 0.5, wide = wide * 1.04 })
	U.sprite(p, F.splash, K.BLACK, h * 0.94, h * 1.36, life * 1.05, { bright = 1, z = z + 0.6, wide = wide * 0.96, alpha = 0.03, ref = 1.075 })
end
-- black fire that licks up from a place, or (p = a function of its age) goes along with somebody
function C.fire(p, size, life, ink, o)
	o = o or {}
	local lift = UP * size * 0.36
	local at = type(p) == "function" and function(a)
		return p(a) + lift
	end or p + lift
	U.sprite(at, F.flame, ink.hue, size * 0.96, size * 1.15, life, { bright = 2.5, hot = 0.5, z = (o.z or 0) - 0.6, wide = o.wide })
	U.sprite(at, F.flame, K.BLACK, size * 0.86, size * 1.03, life * 1.05, { bright = 1, z = (o.z or 0) + 0.6, wide = o.wide, ref = 1.117 })
end
-- the floor drowns: a black pool with a lit shore
function C.pool(p, r, life, ink, o)
	o = o or {}
	local y = o.y or 0
	U.ground(p, V.glow, K.BLACK, r * 2 * (o.from or 0.4), r * 2.7, life, { hold = o.hold or 0.7, y = 0.22 + y, bright = 1 })
	U.ground(p, F.vortex, ink.hue, r * 2 * (o.from or 0.4), r * 2.1, life, { spin = o.spin or -160, hold = o.hold or 0.7, bright = 1.9, res = 512, y = 0.34 + y })
	U.ground(p, F.vortex, K.BLACK, r * 2 * (o.from or 0.4), r * 1.94, life * 1.02, { spin = o.spin or -160, hold = o.hold or 0.7, bright = 1, res = 512, y = 0.46 + y, alpha = 0.05 })
end

-- Water that stands up where something heavy fell: a crown of it, a column in the middle, and the floor gives way
function C.slam(x, p, r, ink, power, o)
	o = o or {}
	local up = r * (0.6 + power * 0.18)
	C.jet(p + UP * up * 0.6, up * 1.6, 0.78, ink, { wide = 1.3, z = 0.4 })
	U.sprite(p + UP * up * 0.42, F.splash, ink.core, up * 0.7, up * 1.05, 0.42, { bright = lit(ink.core, 2.3), hot = 0.4, z = 1.6, alpha = 0.1 })
	U.ground(p, F.fissure, ink.hue, r * 1.1, r * 1.9, 1.1, { bright = 2.2, res = 512 })
	U.ground(p, STILL.shock, ink.hue, r * 0.5, r * 3, 0.4, { still = true, res = 512, bright = 2.4, y = 0.7 })
	U.ground(p, STILL.shock, K.BLACK, r * 0.4, r * 2.7, 0.46, { still = true, res = 512, bright = 1, y = 0.8 })
	U.ground(p, V.glow, K.BLACK, r * 2.2, r * 3, 1.3, { hold = 0.5, y = 0.24, bright = 1 })
	U.ground(p, V.ripple, ink.hue, r * 0.8, r * 2.7, 0.9, { hold = 0.2, bright = 1.8, res = 512 })
	local n = (x.low and 3 or 5) + (power >= 2 and 3 or 0)
	local turn = rnd(0, 6)
	for i = 1, n do
		Fx.After(0.03 + (i % 3) * 0.035, function()
			local q = polar(p, turn + i / n * pi * 2, r * rnd(0.62, 0.85))
			local h = r * rnd(0.55, 0.85)
			if i % 2 == 0 then
				C.fire(q, h * 1.5, rnd(0.6, 0.8), ink, { z = i * 0.08 })
			else
				C.jet(q + UP * h * 0.45, h * 0.95, rnd(0.55, 0.72), ink, { z = i * 0.08, pale = i % 3 == 0 })
			end
		end)
	end
	C.drops(p + UP, r * 0.12, x.low and 5 or 9, 40 + r * 2, ink)
	C.mist(p + UP * 1.5, r * 0.26, x.low and 4 or 9, ink, { speed = r * 2.4, spread = 88, life = 1.3 })
	if power >= 2 then
		K.pillar(p, r * 2.6, r * 0.5, ink.hue, 0.75, { core = K.BLACK })
		K.crack(p, r * 1.15, ink.hue, 1.5)
	end
	if power >= 3 then
		K.burst(p + UP * r * 0.85, r * 2.1, ink.hue, 0.5, { z = -1.5 })
		U.ground(p, STILL.shock, ink.hue, r * 0.8, r * 4.4, 0.55, { still = true, res = 1024, bright = 2.2, y = 0.9 })
	end
	if not o.quiet then
		K.blast(x, p, r * 0.75, ink.hue, power, { boom = false, dust = ink.smoke, flash = o.flash, style = "abyss" })
	end
end

-- The tide: water that comes up along a line, one crest behind the other, and falls over. side: half its width
function C.tide(from, dir, length, side, height, ink, seconds, o)
	o = o or {}
	local right = Vector3.new(-dir.Z, 0, dir.X)
	local low = Fx.Low()
	local n = o.n or (low and 5 or 9)
	for i = 0, n - 1 do
		Fx.After(seconds * i / n, function()
			local a = i / math.max(1, n - 1)
			local mid = from + dir * length * (0.08 + 0.92 * a)
			local h = height * (0.6 + 0.4 * math.sin(math.min(1, a * 1.5) * pi * 0.5))
			local rows = side < 5 and 1 or low and 2 or 3
			for k = 1, rows do
				local off = rows == 1 and 0 or ((k - 1) / (rows - 1) * 2 - 1) * side * 0.72
				local p = mid + right * (off + rnd(-0.1, 0.1) * side) - dir * math.abs(off) * 0.22
				local tall = h * (1 - 0.25 * math.abs(off) / math.max(1, side)) * rnd(0.9, 1.1)
				C.jet(p + UP * tall * 0.44, tall, rnd(0.58, 0.74), ink, { z = k * 0.2, pale = (i + k) % 4 == 0 })
			end
			U.ground(mid, V.glow, K.BLACK, side * 2 + 5, side * 2.6 + 7, 1.1, { hold = 0.5, y = 0.24, bright = 1 })
			U.ground(mid, F.fissure, ink.hue, side * 1.1 + 4, side * 1.9 + 5, 0.9, { bright = 2 })
			if i % 2 == 0 then
				C.drops(mid + UP * h * 0.6, 1 + height * 0.06, 4, 34, ink, { dir = dir + UP })
				C.mist(mid + UP, 2 + height * 0.12, 2, ink, { speed = 14, dir = dir + UP * 0.6 })
			end
			if o.each then
				o.each(i, mid)
			end
		end)
	end
end

-- The moon under the water: a pale disk with the tide turning round it. pos: point or function(a)
function C.moon(pos, d, life, ink, o)
	o = o or {}
	local function size(k)
		return function(a)
			return math.max(0.05, d * k * Fx.Out(math.min(1, a * life / (o.appear or 0.3))) * (1 + 0.02 * math.sin(a * life * 9)) * (1 - (o.sink or 0) * span(a, 0.85, 1)))
		end
	end
	U.sprite(pos, V.glow, ink.hue, d, d, life, { size = size(2.7), bright = 1.5, alpha = 0.35, hold = 0.95, z = -3, full = true })
	U.sprite(pos, V.disk, ink.hue, d, d, life, { size = size(1.7), bright = 2, hold = 0.95, spin = 40 * life, z = -1, alpha = 0.1, full = true })
	if o.body then -- the thing itself: a dark one, with a burning rim
		U.sprite(pos, V.ring, ink.core, d, d, life, { size = size(1.16), bright = 2.4, hold = 0.95, z = 0.6, full = true })
		local h = U.model("brokenmoon", d)
		h.tint(ink.hue:Lerp(BLACK, 0.7), 0.8) -- drowned: nearly black against its own light
		U.actor(h, life, function(_, a)
			local at = type(pos) == "function" and pos(a) or pos
			h.mid(CFrame.new(at) * CFrame.Angles(0.2, a * life * 0.18 + 0.6, 0.12), math.max(0.03, Fx.Out(span(a * life, 0, o.appear or 0.3))), math.max(o.alpha or 0, span(a, 1 - 0.25 / life, 1)))
		end)
	else
		U.sprite(pos, V.glow, WHITE, d, d, life, { size = size(0.95), bright = 2.4, hold = 0.95, z = 1, full = true })
	end
end

-- His sword in somebody's hand (or nobody's): place(t) -> CFrame of the grip, blade along +Y
function C.sword(form, length, life, place, ink, o)
	o = o or {}
	local h = U.model("tide" .. form, length)
	if o.tint then
		h.tint(ink.hue, o.tint)
	end
	U.actor(h, life, function(_, a)
		local t = a * life
		h.put(place(t), 1, math.max(o.alpha or 0, 1 - span(t, 0, o.appear or 0.1), span(t, life - (o.gone or 0.2), life)))
	end)
	return h
end

-- ruins for a scene: pillars and arches of a drowned hall, standing round a place. where: { { forward, right, height, kind } }
function C.hall(x, foot, life, list)
	for i, r in ipairs(list) do
		local p = foot + x.dir * r[1] + x.right * r[2]
		local h = U.model(r[4] or "ruinpillar", r[3])
		local turn = CFrame.Angles(rnd(-0.05, 0.05), r[5] or i * 1.3, rnd(-0.07, 0.07))
		h.put(CFrame.new(p) * turn, 1, 1)
		U.actor(h, life, function(_, a)
			local t = a * life
			h.rig:alpha(math.max(1 - span(t, 0, 0.1), span(t, life - 0.3, life)))
		end)
	end
end

return C
