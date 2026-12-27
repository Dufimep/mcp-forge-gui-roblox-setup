-- StarterPlayer.StarterPlayerScripts.Client.StrikeFx (ModuleScript)
-- The look of every guardian's own strikes: fourteen fighting styles of five strikes each (seven more, from the Spirit Gate, in StrikeFxB and StrikeFxC), drawn to the shapes in
-- Shared.Moves (what you see is what the server hits). Higher forms add layers; the ultimates borrow the fifth strike
-- for their encore.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local Epic = require(script.Parent.Epic)
local Sound = require(script.Parent.Sound)
local F, STILL = U.F, U.STILL
local V, INK, WHITE, UP, rnd, polar, span = U.V, U.INK, U.WHITE, U.UP, U.rnd, U.polar, U.span
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad

local StrikeFx = {}
local S = {} -- [guardian id] = five functions (s)

local KIT = {
	steel = V.gleam, time = V.star, abyss = V.glow, leaf = V.leaf, wave = V.glow, fire = V.flame, ice = V.shard, petal = V.petal, bolt = V.bolt, void = V.shard,
	sand = V.shard, sun = V.star, star = V.star, spire = V.gleam, blood = V.shard, eclipse = V.gleam,
}
local GRAVITY = { fire = 16, time = -8, abyss = -26, wave = -34, ice = -18, sand = -40, leaf = -4, petal = -4, sun = 10 }
local STONE = rgb(150, 140, 134)
local MODE = { "salv", "salvpart", "salvshear", "salvlance" } -- Forgotten Salvation: each shape of the weapon is heard as what it is

-- Brushes ---------------------------------------------------------------------------------------------------
-- s: { def, c1, c2, hue, dir, right, o (the ground under the attacker), face, k (reach), z (size), stage, hits, mine, low }

-- a point in front of the attacker: studs forward, to the right, up
local function at(s, front, side, up)
	local k = s.k * (s.hz or s.z)
	return s.o + s.dir * (front * k) + s.right * ((side or 0) * k) + UP * ((up or 0) * s.z)
end
-- the middle of hit i (already scaled by the form)
local function spot(s, i)
	local x = s.hits[i or 1]
	return s.o + s.dir * ((x.front or (x.line or x.range or 0) * 0.6) * (s.hz or s.z))
end
local function reach(s, i)
	local x = s.hits[i or 1]
	return (x.r or x.line or x.range) * (s.hz or s.z)
end
local function spray(s, pos, count, speed, o)
	o = o or {}
	Fx.Burst(pos, { tex = o.tex or s.tex, c1 = o.c1 or s.c1, c2 = o.c2 or s.c2, size = (o.size or 1.2) * s.z, count = math.floor(count * (0.7 + s.stage * 0.12)), speed = speed, life = o.life or 0.55, gravity = o.gravity or GRAVITY[s.def.fx] or 0, drag = o.drag, dir = o.dir, spread = o.spread })
end

-- One cut through the air. roll: degrees the blade is tilted; o: tex, size, spin, travel, front, up, side, life, c1, c2, pitch
local function cut(s, roll, o)
	o = o or {}
	local size = (o.size or reach(s) * 2.1)
	local def = o.c1 and { c1 = o.c1, c2 = o.c2 or s.c2 } or s.def
	local cf = s.face * CFrame.new((o.side or 0) * s.z, (o.up or 0) * s.z, -(o.front or 1.5) * s.z) 
	-- a level cut leans towards the eye, or from behind it would only be a line
	local flat = math.abs(math.cos(rad(roll)))
	cf *= CFrame.Angles((o.pitch or 0) + ((o.travel or 2.5) > 0 and 0.34 * flat ^ 2 or 0), 0, rad(roll))
	local life = o.life or 0.32
	Fx.Sweep(cf, o.tex or V.slash, def, size * (o.from or 0.72), size, life, { spin = o.spin or -60, travel = o.travel or 2.5, hold = o.hold })
	if s.stage >= 2 and o.echo ~= false then
		-- the second form's echo: the same cut a heartbeat later, wider and fainter
		Fx.After(0.07, function()
			Fx.Flat(cf * CFrame.new(0, 0.2, 0), o.tex or V.slash, s.hue, size * 0.85, size * 1.16, life * 1.15, { spin = o.spin or -60, travel = (o.travel or 2.5) * 1.1, alpha = 0.5, hold = 0.15, bright = 1.5 })
		end)
	end
end

-- A stab: a streak over the shoulder, rings of pushed air along it, and a star where the point stops.
local function thrust(s, len, side, o)
	o = o or {}
	local x, y = (side or 0) * 2.2 * s.z, (o.up or 1.6) * s.z
	local cf = s.face * CFrame.new(x, y, -len * 0.46)
	Fx.Sweep(cf * CFrame.Angles(0, pi / 2, 0), V.streak, s.def, len * 0.75, len * 1.15, o.life or 0.26, {})
	if not s.low then
		Fx.Flat(cf * CFrame.Angles(0, pi / 2, pi / 2), V.streak, s.hue, len * 0.75, len * 1.15, o.life or 0.24, { bright = 1.8 })
	end
	local from = (s.face * CFrame.new(x * 1.5, y + 0.6 * s.z, 0)).Position
	local tip = (s.face * CFrame.new(x * 0.5, y * 0.6, -len * 0.92)).Position
	U.line(from, tip, 0.5 * s.z, s.hue, 0.2, { draw = 0.3, hold = 0.4 })
	for i = 1, 3 do
		Fx.After((i - 1) * 0.022, function()
			local p = from:Lerp(tip, 0.3 + i * 0.23)
			Fx.Flat(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0), i == 3 and (o.ring or V.ring) or V.ring, i == 2 and s.c1 or s.hue, 1.5 * s.z, (o.wide or 9) * (0.5 + i * 0.25) * s.z, 0.28, { bright = 1.8 })
		end)
	end
	U.sprite(tip, V.gleam, s.c1:Lerp(s.hue, 0.3), 4 * s.z, 11 * s.z, 0.17, { bright = 2.2, rot = rnd(-25, 25), z = 2 })
	U.sprite(tip, V.burst, s.hue, 3 * s.z, 9 * s.z, 0.22, { bright = 1.6, spin = 20, z = 1 })
	Fx.Burst(tip, { tex = V.streak, c1 = s.c1:Lerp(WHITE, 0.5), c2 = s.hue, size = 2.4 * s.z, count = 7, speed = 64, life = 0.24, gravity = 0, drag = 7, dir = s.dir, spread = 40 })
	spray(s, tip, 5, 26)
	if s.stage >= 2 and o.echo ~= false then
		Fx.After(0.06, function()
			U.line(from + s.right * -x * 1.6, tip + s.dir * len * 0.1, 0.35 * s.z, s.c1:Lerp(s.hue, 0.5), 0.22, { draw = 0.3 })
		end)
	end
	return tip
end

-- Something heavy meets the ground.
local function slam(s, pos, r, o)
	o = o or {}
	Fx.Impact(pos + UP * 1.6 * s.z, r * 0.6, o.c1 or s.c1, o.c2 or s.c2, { tex = o.tex or s.tex, dust = o.dust, flash = o.flash or 0.9, embers = s.stage >= 3, smoke = o.smoke, style = o.style or s.def.fx })
	U.ground(pos, F.dust, (o.dust or rgb(214, 202, 190)):Lerp(s.hue, 0.25), r * 1.5, r * 2.5, 0.7, { bright = 1.6, y = 0.6, hot = 0.4, alpha = 0.2 })
	U.ground(pos, STILL.shock, s.hue:Lerp(WHITE, 0.25), r * 0.4, r * 2.6, 0.34, { res = 512, bright = 2.2, hold = 0.2 })
	if o.crack ~= false then
		U.ground(pos, o.crack or V.crack, s.hue, r * 0.8, r * 1.45, 0.9, { hold = 0.35, cool = INK })
	end
	if s.stage >= 3 then
		Fx.After(0.06, function()
			U.ground(pos, V.ripple, s.c2, r * 0.7, r * 2.3, 0.5, { alpha = 0.3 })
		end)
	end
	s.shake(o.shake or 0.35)
end

-- Something that flies. o: tex, size, spin, arc, trail (width), c, step(pos, a), done(pos)
local function shot(s, from, to, time, o)
	local ribbon = o.trail and U.trail(s.c1, s.c2, o.trail * s.z, o.fade or 0.24)
	local function where(a)
		local p = from:Lerp(to, a)
		return o.arc and p + UP * math.sin(a * pi) * o.arc * s.z or p
	end
	local size = (o.size or 3) * s.z
	if o.tex then
		U.sprite(where, V.glow, o.c or s.hue, size * 1.8, size * 1.8, time, { linear = true, hold = 0.95, alpha = 0.3, bright = 1.4 })
		U.sprite(where, o.tex, o.c or s.c1:Lerp(s.hue, 0.4), size, size, time, { linear = true, hold = 0.95, spin = o.spin or 0, rot = o.rot, bright = 1.9, z = 0.5 })
	end
	Fx.Run(time, function(a)
		local p = where(a)
		if ribbon then
			ribbon.move(p)
		end
		if o.step then
			o.step(p, a)
		end
	end, function()
		if ribbon then
			ribbon.kill()
		end
		if o.done then
			o.done(to)
		end
	end)
end

-- An arrow: a long thin ray that runs, with a hot head.
local function arrow(s, from, to, time, o)
	o = o or {}
	U.line(from, to, (o.width or 0.4) * 1.7 * s.z, s.hue, time + 0.16, { draw = time / (time + 0.16), hold = 0.6 })
	shot(s, from, to, time, { tex = V.gleam, size = o.size or 4, done = o.done, spin = 90 })
end

-- Rings of wind stacked into a funnel.
local function whirl(s, pos, r, height, life, o)
	o = o or {}
	U.ground(pos, V.vortex, s.hue, r * 1.1, r * 2, life, { spin = -540 * life, hold = 0.45, res = 512, alpha = 0.1 })
	U.sprite(pos + UP * height * 0.62, F.tornado, s.hue, height * 0.7, height * 1.35, life * 1.25, { wide = math.clamp(r * 1.7 / height, 0.6, 1.6), hold = 0.55, bright = 2.4, hot = 0.8, z = 1 })
	U.sprite(pos + UP * height * 0.62, F.tornado, s.c1:Lerp(WHITE, 0.6), height * 0.5, height * 1.2, life, { wide = math.clamp(r * 0.9 / height, 0.35, 0.9), hold = 0.4, bright = 2.6, alpha = 0.3, z = 1.6 })
	local n = 3
	for i = 1, n do
		local f = i / n
		Fx.After((i - 1) * 0.03, function()
			Fx.Flat(CFrame.new(pos + UP * height * f) * CFrame.Angles(rnd(-0.12, 0.12), rnd(0, 6), rnd(-0.12, 0.12)), i % 2 == 0 and V.crescent or V.slash, i % 2 == 0 and s.c1 or s.hue, r * (0.5 + 0.5 * f), r * (0.9 + 1 * f), life * 0.9, { spin = (o.turn or -700) * life, hold = 0.35, alpha = 0.12 })
		end)
	end
	for _ = 1, 3 do
		Fx.After(rnd(0, life * 0.5), function()
			spray(s, polar(pos, rnd(0, 6.28), r * 0.5, 1), 4, 26, { gravity = 24, life = 0.7, spread = 40, dir = UP })
		end)
	end
end

-- n things along the line ahead, one after another
local function row(s, n, first, gap, start, every, fn)
	for i = 0, n - 1 do
		Fx.After(start + i * every, function()
			fn(at(s, first + i * gap, 0), i)
		end)
	end
end

-- Petals opening on the ground.
local function flower(s, pos, r, n, life, c)
	for i = 1, n do
		local a = i / n * pi * 2
		local d = polar(Vector3.zero, a, 1)
		local p = pos + d * r * 0.52 + UP * (0.4 + (i % 2) * 0.06)
		Fx.Flat(CFrame.lookAt(p, p + d), V.petal, i % 2 == 0 and s.c1 or c or s.hue, r * 0.2, r * 1.05, life, { hold = 0.5, under = false, bright = 1.4 })
	end
	U.ground(pos, V.glow, s.hue, r * 0.6, r * 1.1, life * 0.8, { hold = 0.3, alpha = 0.2 })
end

local function feather(s, from, to, time)
	U.line(from, to, 0.95 * s.z, rgb(126, 70, 226), time + 0.2, { draw = time / (time + 0.2), hold = 0.3 })
	Fx.Burst(from, { tex = V.shard, c1 = rgb(60, 36, 110), c2 = INK, emit = 0, bright = 1, size = 4 * s.z, count = 1, speed = (to - from).Magnitude / math.max(0.05, time), life = time + 0.1, gravity = 0, drag = 0, dir = to - from, even = 0.95 })
end

local function bolts(s, center, r, n, high)
	for i = 1, n do
		local p = polar(center, i / n * pi * 2 + rnd(-0.3, 0.3), r * rnd(0.6, 1))
		Fx.Bolt(center + (p - center) * 0.35 + UP * (high or 1.5) * s.z, p + UP * 0.6, s.c1, s.hue, 0.24, 0.6, 1.7)
	end
end

local function thin(s, a0, b0, width, life)
	U.line(a0, b0, (width or 0.22) * s.z, s.hue, life or 0.2, { draw = 0.2, hold = 0.35 })
end

-- Fourteen styles ---------------------------------------------------------------------------------------------

-- 1. Monk: staff and open palm, patient, square on.
local function palm(s, pos, size, fall, fromUp, done)
	local m = U.model("palm", size)
	m.tint(rgb(255, 184, 84), 0.8, U.NEON)
	local life = fall + 0.28
	U.actor(m, life, function(_, a)
		local t = a * life
		local k = math.min(1, t / fall)
		m.mid(CFrame.lookAt(pos, pos + s.dir) * CFrame.new(0, size * 0.28 + fromUp * (1 - k * k), fromUp * 0.4 * (1 - k * k)) * CFrame.Angles(-1.1, 0, 0), 0.75 + 0.25 * k, 0.15 + 0.85 * span(t, fall + 0.08, life))
	end)
	Fx.After(fall, done)
end
S.monk = {
	function(s)
		thrust(s, reach(s), s.odd and 1.2 or -1.2)
	end,
	function(s)
		local r = reach(s)
		cut(s, 4, { size = r * 2, spin = -330, travel = 0, front = 0, life = 0.36 })
		cut(s, -6, { size = r * 1.7, spin = 330, travel = 0, front = 0, up = -1, life = 0.3, echo = false, c1 = s.c2 })
		U.ground(s.o, V.ripple, s.hue, r, r * 2, 0.34, { alpha = 0.3 })
		spray(s, s.o + UP, 6, 40, { tex = V.streak, size = 2 })
	end,
	function(s)
		local p, r = spot(s), reach(s)
		palm(s, p, r * 1.15, 0.12, 15 * s.z, function()
			slam(s, p, r, { dust = rgb(206, 184, 150) })
		end)
	end,
	function(s)
		for i = 1, 3 do
			local p, r = spot(s, i) + s.right * (i % 2 == 0 and 2.4 or -2.4) * s.z, reach(s, i)
			Fx.After(math.max(0, s.hits[i].t - 0.06), function()
				palm(s, p, r, 0.08, 9 * s.z, function()
					slam(s, p, r * 0.85, { flash = 0.7, shake = 0.25 })
				end)
			end)
		end
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.seal, s.hue, r * 1.5, r * 2, 0.7, { spin = 90, hold = 0.6, res = 512, alpha = 0.15 })
		palm(s, p, r * 1.5, 0.28, 44 * s.z, function()
			slam(s, p, r, { shake = 0.9, dust = rgb(226, 196, 140) })
			U.beam(p, r * 3, r * 0.9, 0.5, rgb(255, 180, 70), { from = 0.3 })
			U.sprite(p + UP * r * 0.4, V.rays, s.hue, r, r * 2.4, 0.4, { spin = 20 })
		end)
	end,
}

-- 2. Jade Sentinel: the wind goes where the spear points.
S.jade = {
	function(s)
		local len = reach(s)
		thrust(s, len, s.odd and 1 or -1, { wide = 6 })
		for i = 1, 2 do
			Fx.After(i * 0.04, function()
				local p = at(s, 5 + i * 5, 0, 3.6)
				Fx.Flat(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0), V.vortex, s.hue, 2 * s.z, (4 + i * 2) * s.z, 0.26, { spin = 200, alpha = 0.2 })
			end)
		end
	end,
	function(s)
		cut(s, 166, { tex = V.crescent, spin = -70, travel = 4 })
		spray(s, at(s, 8, 0, 3), 8, 30, { dir = s.dir, spread = 60 })
	end,
	function(s)
		whirl(s, spot(s), reach(s), 11 * s.z, 0.5)
		spray(s, spot(s) + UP * 2, 8, 30, { gravity = 10 })
	end,
	function(s)
		for i = 1, 2 do
			Fx.After(math.max(0, s.hits[i].t - 0.05), function()
				cut(s, i == 1 and 42 or 138, { tex = V.crescent, size = 17 * s.k * s.z, from = 0.9, travel = reach(s, i) * 0.85, life = 0.34, spin = 0 })
			end)
		end
		row(s, 4, 6, 6, 0.06, 0.05, function(p)
			spray(s, p + UP * 2, 4, 18)
		end)
	end,
	function(s)
		local len = reach(s)
		local from, to = at(s, 3, 0, 4), s.o + s.dir * len + UP * 4 * s.z
		U.gather(from, 6 * s.z, 0.14, { c1 = s.c1, c2 = s.c2, rate = 60 })
		Fx.After(0.12, function()
			shot(s, from, to, 0.26, { tex = V.vortex, size = 7, spin = 900, trail = 4, step = function(p, a)
				if math.floor(a * 6) ~= s.last then
					s.last = math.floor(a * 6)
					Fx.Flat(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0), V.ring, s.hue, 5 * s.z, 15 * s.z, 0.34, { bright = 1.7 })
					spray(s, p, 3, 26)
				end
			end })
			U.line(from, to, 0.8 * s.z, s.hue, 0.4, { draw = 0.6, hold = 0.65 })
			s.shake(0.5)
		end)
		Fx.After(0.34, function()
			whirl(s, s.o + s.dir * len * 0.8, 9 * s.z, 16 * s.z, 0.55)
		end)
	end,
}

-- 3. Tide Warden: water never cuts once.
local function geyser(s, pos, h, w)
	U.beam(pos, h, w, 0.5, s.hue, { from = 0.2, hold = 0.25 })
	U.beam(pos, h * 0.8, w * 0.45, 0.4, s.c1, { from = 0.2, z = 0.6 })
	U.ground(pos, V.ripple, s.c1, w * 0.6, w * 2.6, 0.6, { alpha = 0.2 })
	Fx.Burst(pos + UP * h * 0.4, { tex = V.glow, c1 = s.c1, c2 = s.c2, size = 1.3 * s.z, count = 8, speed = 26, life = 0.7, gravity = -60, spread = 60, dir = UP })
end
S.tide = {
	function(s)
		cut(s, -12, { tex = V.crescent })
		cut(s, -20, { tex = V.crescent, size = reach(s) * 1.6, c1 = s.c2, up = -0.8, echo = false, life = 0.36 })
		spray(s, at(s, 9, 0, 3), 8, 34, { dir = s.dir + UP * 0.5, spread = 60 })
	end,
	function(s)
		local len = reach(s)
		for i = -1, 1 do
			Fx.After(0.02 + math.abs(i) * 0.03, function()
				local d = (CFrame.Angles(0, -i * rad(20), 0) * s.dir)
				local a0 = at(s, 1.5, i * 1.2, 3.6)
				U.line(a0, a0 + d * len, 1.1 * s.z, s.hue, 0.34, { draw = 0.35, hold = 0.45 })
				local mid = s.o + d * len * 0.55 + UP * 3.4 * s.z
				Fx.Sweep(CFrame.lookAt(mid, mid + d) * CFrame.Angles(0, pi / 2, 0), V.streak, s.def, len * 0.7, len, 0.3, {})
				Fx.Burst(a0 + d * len, { tex = V.glow, c1 = s.c1, c2 = s.c2, size = 1.2 * s.z, count = 5, speed = 26, life = 0.5, gravity = -40 })
				U.ground(s.o + d * len * 0.9, V.ripple, s.c1, 2 * s.z, 8 * s.z, 0.4, {})
			end)
		end
	end,
	function(s)
		-- a breaker rolls out along the ground
		local len = reach(s)
		for i = 0, 3 do
			Fx.After(i * 0.05, function()
				local p = s.o + s.dir * len * (0.22 + i * 0.22)
				U.sprite(p + UP * (3 + i * 0.5) * s.z, V.crescent, i % 2 == 0 and s.hue or s.c1, 8 * s.z, (12 + i * 1.6) * s.z, 0.36, { rot = 90, hold = 0.3, wide = 1.5, bright = 1.5 })
				Fx.Burst(p + UP, { tex = V.smoke, c1 = WHITE, c2 = s.c1, emit = 0.3, size = 2.6 * s.z, grow = 1.5, endSize = 5 * s.z, count = 3, speed = 20, life = 0.5, alpha = 0.3, dir = s.dir + UP * 0.6, spread = 50 })
				spray(s, p + UP * 3, 5, 30, { dir = UP + s.dir, spread = 40 })
			end)
		end
		s.shake(0.35)
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.vortex, s.hue, r * 2.1, r * 1.1, 0.5, { spin = -500, hold = 0.5, res = 512 })
		U.ground(p, V.ripple, s.c1, r * 2.1, r * 0.6, 0.3, { alpha = 0.2 })
		U.gather(p + UP * 2, r, 0.26, { c1 = s.c1, c2 = s.c2, rate = 46 })
		Fx.After(0.26, function()
			geyser(s, p, 18 * s.z, 9 * s.z)
			s.shake(0.4)
		end)
	end,
	function(s)
		-- a serpent of water swims through everything ahead
		local len = reach(s)
		local ribbon = U.trail(s.c1, s.c2, 7 * s.z, 0.4)
		local head = not s.low and U.model("dragonhead", 9 * s.z)
		if head then
			head.tint(s.hue, 0.75)
		end
		local before
		Fx.Run(0.5, function(a)
			local p = s.o + s.dir * len * a + s.right * math.sin(a * 9) * 3.4 * s.z + UP * (3.5 + math.sin(a * 7) * 1.6) * s.z
			ribbon.move(p)
			if head then
				local look = before and (p - before).Magnitude > 0.05 and (p - before).Unit or s.dir
				head.mid(CFrame.lookAt(p, p + look), 1, a > 0.8 and (a - 0.8) / 0.2 or 0.12)
			end
			before = p
			Fx.Burst(p, { tex = V.glow, c1 = s.c1, c2 = s.c2, size = 1.6 * s.z, count = 1, speed = 18, life = 0.5, gravity = -40 })
		end, function()
			ribbon.kill()
			if head then
				head.kill()
			end
			geyser(s, s.o + s.dir * len, 26 * s.z, 12 * s.z)
		end)
		for i = 1, 3 do
			Fx.After(s.hits[i].t, function()
				U.ground(s.o + s.dir * len * (i / 3.4), V.ripple, s.c1, 5 * s.z, 20 * s.z, 0.5, {})
				s.shake(0.3)
			end)
		end
	end,
}

-- 4. Ember Shogun: wide, hot, and the ground keeps burning.
local function flames(s, pos, size)
	Fx.Element.pillar(pos, size, s.c1, s.c2)
end
local function arcFire(s, r, from, to, n)
	for i = 1, n do
		Fx.After(i * 0.012, function()
			local a = rad(from + (to - from) * i / n)
			local d = CFrame.Angles(0, a, 0) * s.dir
			Fx.Burst(s.o + d * r * 0.85 + UP * 3 * s.z, { tex = V.flame, c1 = s.c1, c2 = s.c2, size = 2.2 * s.z, count = 2, speed = 12, life = 0.45, gravity = 20, dir = d + UP * 0.6, spread = 30 })
		end)
	end
end
S.ember = {
	function(s)
		cut(s, -10, { size = reach(s) * 2.2 })
		arcFire(s, reach(s), -60, 60, 7)
	end,
	function(s)
		cut(s, 170, { size = reach(s) * 2.2, spin = -80 })
		arcFire(s, reach(s), 60, -60, 9)
	end,
	function(s)
		cut(s, 88, { size = 24 * s.k * s.z, up = 1.4 })
		row(s, 5, 5, 5, 0.08, 0.035, function(p, i)
			flames(s, p, (6 + i * 0.7) * s.z)
			if i % 2 == 0 then
				U.ground(p, V.fissure, s.hue, 4 * s.z, 9 * s.z, 1.1, { hold = 0.5, cool = INK })
			end
		end)
		s.shake(0.4)
	end,
	function(s)
		local r = reach(s)
		cut(s, 3, { size = r * 2, spin = -400, travel = 0, front = 0, life = 0.42 })
		Fx.After(0.12, function()
			cut(s, 176, { size = r * 2.1, spin = 400, travel = 0, front = 0, up = 1.4, life = 0.4 })
		end)
		for i = 1, 8 do
			Fx.After(i * 0.03, function()
				flames(s, polar(s.o, i / 8 * pi * 2, r * 0.82), 3.4 * s.z)
			end)
		end
		s.shake(0.35)
	end,
	function(s)
		local len = reach(s, 2)
		cut(s, 0, { size = 34 * s.k * s.z, life = 0.32 })
		Fx.After(0.12, function()
			-- the cut itself leaves the blade and burns its way to the horizon
			cut(s, 0, { size = 34 * s.k * s.z, from = 0.8, travel = len * 0.9, life = 0.42, spin = 0 })
			cut(s, 0, { size = 25 * s.k * s.z, from = 0.8, travel = len * 0.95, life = 0.4, spin = 0, up = 1.4, c1 = rgb(255, 236, 170), echo = false })
			s.shake(0.8)
		end)
		row(s, 6, 6, 6, 0.16, 0.035, function(p, i)
			flames(s, p + s.right * (i % 2 == 0 and 4 or -4) * s.z, 5 * s.z)
			U.ground(p, V.fissure, s.hue, 6 * s.z, 12 * s.z, 1.2, { hold = 0.5, cool = INK })
		end)
	end,
}

-- 5. Frost Ronin: first the line, then the silence, then the ice.
local function ice(s, pos, size)
	Fx.Element.spike(pos, size, s.c1, s.c2, Enum.Material.Glass)
end
S.frost = {
	function(s)
		local len = reach(s)
		local side = s.odd and 1 or -1
		thin(s, at(s, 2, side * 11, 6.5), s.o + s.dir * len * 0.8 + s.right * -side * 11 * s.z + UP * 2 * s.z, 0.6, 0.3)
		cut(s, side * 18, { size = 26 * s.k * s.z, front = 4, life = 0.22, tex = V.crescent })
		thin(s, at(s, 1, 0, 5), s.o + s.dir * len + UP * 3 * s.z, 0.45, 0.24)
		U.sprite(at(s, 9, 0, 3.6), V.gleam, WHITE, 2 * s.z, 9 * s.z, 0.13, { bright = 2.4, rot = side * 30 })
		Fx.After(0.1, function()
			spray(s, at(s, 10, 0, 3), 7, 30, { size = 0.9 })
		end)
	end,
	function(s)
		for i = 1, 2 do
			Fx.After((i - 1) * 0.08, function()
				local side = i == 1 and 1 or -1
				thin(s, at(s, 6, side * 9, 9), at(s, 11, -side * 9, 0.6), 0.3, 0.26)
				cut(s, side * 45, { size = 22 * s.k * s.z, front = 5, life = 0.22, echo = false })
			end)
		end
		Fx.After(0.14, function()
			spray(s, at(s, 9, 0, 4), 10, 36, { size = 1 })
		end)
	end,
	function(s)
		thin(s, at(s, 0, 4, 4), at(s, 20, -2, 3), 0.26, 0.3)
		local p, r = spot(s, 2), reach(s, 2)
		U.ground(p, V.snow, s.c1, r * 0.4, r * 1.8, 0.7, { hold = 0.5, spin = 30, alpha = 0.1 })
		Fx.After(0.24, function()
			for i = 1, 5 do
				ice(s, polar(p, i / 5 * pi * 2, r * 0.5), r * 0.55)
			end
			ice(s, p, r * 0.95)
			slam(s, p, r, { crack = V.snow, dust = rgb(224, 240, 250), shake = 0.45 })
		end)
	end,
	function(s)
		for i = 1, 3 do
			Fx.After(s.hits[i].t, function()
				local p, r = spot(s, i), reach(s, i)
				for j = -1, 1 do
					ice(s, p + s.right * j * r * 0.55 + s.dir * rnd(-1, 1), r * (j == 0 and 1 or 0.65))
				end
				Fx.Burst(p + UP, { tex = V.smoke, c1 = WHITE, c2 = s.c1, emit = 0.2, size = 3 * s.z, grow = 1.5, endSize = 5 * s.z, count = 3, speed = 16, life = 0.6, alpha = 0.4 })
				s.shake(0.3)
			end)
		end
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.disk, s.c1, r * 1.2, r * 2, 0.8, { hold = 0.6, spin = 20, res = 512, alpha = 0.15 })
		for i = 1, 8 do
			Fx.After(0.04 + i * 0.028, function()
				local a = rnd(0, pi * 2)
				local h = rnd(2, 8) * s.z
				thin(s, polar(p, a, r, h), polar(p, a + pi + rnd(-0.5, 0.5), r, rnd(1, 8) * s.z), 0.24, 0.3)
			end)
		end
		Fx.After(0.42, function()
			slam(s, p, r, { crack = V.snow, dust = rgb(224, 240, 250), shake = 1 })
			for i = 1, 9 do
				ice(s, polar(p, i / 9 * pi * 2, r * (i % 2 == 0 and 0.5 or 0.85)), r * 0.4)
			end
			ice(s, p, r * 0.8)
			U.sprite(p + UP * r * 0.35, V.snow, s.c1, r * 0.8, r * 2.2, 0.4, { spin = 40 })
			spray(s, p + UP * 4, 18, 60, { size = 1.6 })
		end)
	end,
}

-- 6. Bloom Priestess: an archer; whatever she hits, flowers.
S.bloom = {
	function(s)
		local from = at(s, 1.5, 0, 4)
		local to = s.near and s.near(reach(s)) or s.o + s.dir * reach(s) + UP * 3 * s.z
		arrow(s, from, to, 0.1, { done = function(p)
			spray(s, p, 8, 24)
			U.sprite(p, V.burst, s.hue, 2 * s.z, 6 * s.z, 0.2, { bright = 1.6 })
		end })
		Fx.Flat(CFrame.lookAt(from, from + s.dir) * CFrame.Angles(pi / 2, 0, 0), V.ring, s.hue, 2 * s.z, 6 * s.z, 0.22, {})
	end,
	function(s)
		for i = -1, 1 do
			local d = CFrame.Angles(0, -i * rad(15), 0) * s.dir
			local to = s.o + d * reach(s) + UP * 2.6 * s.z
			arrow(s, at(s, 1.5, i, 4), to, 0.13, { width = 0.32, done = function(p)
				flower(s, p - UP * 2.4 * s.z, 4 * s.z, 5, 0.6)
				spray(s, p, 5, 20)
			end })
		end
	end,
	function(s)
		local p, r = spot(s), reach(s)
		shot(s, at(s, 1.5, 0, 4), p + UP, 0.18, { tex = V.petal, size = 3.4, arc = 5, spin = 700, trail = 2, done = function()
			flower(s, p, r, 7, 0.8)
			slam(s, p, r, { crack = false, smoke = false })
			spray(s, p + UP * 2, 12, 34, { gravity = -8, life = 0.9 })
		end })
	end,
	function(s)
		local p, r = spot(s), reach(s)
		arrow(s, at(s, 1, 0, 5), at(s, 7, 0, 34), 0.12)
		U.ground(p, V.seal, s.hue, r, r * 2, 0.7, { spin = 60, hold = 0.6, alpha = 0.3, res = 512 })
		for i = 1, 10 do
			Fx.After(0.14 + i * 0.026, function()
				local g = polar(p, i * 2.4, r * math.sqrt(i / 10) * 0.9)
				U.line(g + UP * 24 * s.z - s.dir * 6, g, 0.26 * s.z, s.hue, 0.2, { draw = 0.5 })
				U.ground(g, V.petal, s.c1, 1.5 * s.z, 5 * s.z, 0.6, { hold = 0.4 })
				spray(s, g + UP, 2, 16)
			end)
		end
	end,
	function(s)
		local p, r = spot(s), reach(s)
		shot(s, at(s, 1, 0, 6), p, 0.3, { tex = V.petal, size = 6, arc = 16, spin = 900, trail = 3.4, done = function()
			flower(s, p, r, 8, 1.2)
			Fx.After(0.05, function()
				flower(s, p, r * 0.6, 6, 1.1, s.c1)
			end)
			slam(s, p, r, { crack = false, shake = 0.9, dust = rgb(250, 214, 226) })
			U.beam(p, r * 3, r * 0.8, 0.7, s.hue, { from = 0.3, hold = 0.3 })
			U.rising(p, r * 0.9, 0.8, { tex = V.petal, c1 = s.c1, c2 = s.c2, rate = 34, size = 1.4 * s.z, speed = 10, life = 1 })
		end })
	end,
}

-- 7. Storm Oni: every blow is a drum, every drum is thunder.
S.storm = {
	function(s)
		local p, r = spot(s), reach(s)
		cut(s, 86, { size = 24 * s.k * s.z, up = 1.6, travel = 3, echo = false })
		Fx.After(0.08, function()
			slam(s, p, r, { shake = 0.5 })
			Fx.Element.bolt(p, r * 0.55, s.c1, s.hue)
		end)
	end,
	function(s)
		cut(s, -8, { size = reach(s) * 2.1 })
		local last = at(s, 3, 6, 3)
		for i = 1, 3 do
			local p = at(s, 9 + i, 6 - i * 4, 3)
			Fx.After(i * 0.035, function()
				U.Arc(last, p, s.c1, s.hue, 0.24)
				last = p
			end)
		end
	end,
	function(s)
		local r = reach(s)
		Fx.After(0.1, function()
			slam(s, s.o, r, { shake = 0.6, crack = V.fissure })
			bolts(s, s.o, r, 4, 1)
			U.sphere(s.o + UP * 3, 4, r * 1.7, 0.35, s.hue, { mat = U.FIELD, t0 = 0.3 })
		end)
	end,
	function(s)
		for i = 1, 2 do
			Fx.After(s.hits[i].t, function()
				local p, r = spot(s, i) + s.right * (i == 1 and -3 or 3) * s.z, reach(s, i)
				slam(s, p, r, { shake = 0.55 })
				Fx.Element.bolt(p, r * 0.5, s.c1, s.hue)
				local c = p + UP * 5 * s.z
				Fx.Flat(CFrame.lookAt(c, c + s.dir) * CFrame.Angles(pi / 2, 0, 0), V.ring, s.c1, 4 * s.z, 22 * s.z, 0.36, {})
			end)
		end
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.ring, s.hue, r * 2.1, r * 0.4, 0.3, { hold = 0.7, res = 512 })
		U.sprite(p + UP * 34 * s.z, V.cloud, rgb(70, 66, 120), 24 * s.z, 40 * s.z, 0.8, { hold = 0.5, bright = 1, alpha = 0.25 })
		Fx.After(0.3, function()
			U.strike(p, 46 * s.z, s.c1, 0.4, { wide = 1.6 * s.z })
			slam(s, p, r, { shake = 1.2, crack = V.fissure })
			for i = 1, s.low and 2 or 4 do
				Fx.After(i * 0.05, function()
					Fx.Element.bolt(polar(p, i * 1.7, r * 0.75), 4 * s.z, s.c1, s.hue)
				end)
			end
		end)
	end,
}

-- 8. Shadow Tengu: feathers that cut, claws from where you are not looking.
local DARK = { c1 = rgb(150, 96, 236), c2 = rgb(34, 14, 72) }
S.tengu = {
	function(s)
		for i = -2, 2 do
			local d = CFrame.Angles(0, -i * rad(11), 0) * s.dir
			local a0 = at(s, 1.5, i * 0.6, 4)
			feather(s, a0, a0 + d * reach(s) - UP * 1.5, 0.12)
		end
	end,
	function(s)
		local p = spot(s) + UP * 4 * s.z
		Fx.Burst(s.o + UP * 3, { tex = V.smoke, c1 = rgb(80, 52, 130), c2 = INK, emit = 0, bright = 1, size = 2.6 * s.z, grow = 1.4, endSize = 4 * s.z, count = 4, speed = 14, life = 0.45, alpha = 0.3 })
		Fx.After(0.04, function()
			for i = -1, 1, 2 do
				Fx.Sweep(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0) * CFrame.Angles(0, i * 0.6, 0), V.claw, DARK, 9 * s.z, 15 * s.k * s.z, 0.28, {})
			end
			spray(s, p, 6, 30, { c1 = DARK.c1, c2 = INK })
		end)
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.vortex, rgb(110, 62, 196), r * 2.2, r * 1.2, 0.5, { spin = 520, hold = 0.45, res = 512 })
		for i = 1, 6 do
			local a0 = i / 6 * pi * 2
			local ribbon = i <= 3 and U.trail(DARK.c1, DARK.c2, 1.6 * s.z, 0.24)
			Fx.Run(0.42, function(a)
				local q = polar(p, a0 + a * 6, r * (1 - a * 0.7), (2 + a * 6) * s.z)
				if ribbon then
					ribbon.move(q)
				end
				if rnd(0, 1) > 0.7 then
					Fx.Burst(q, { tex = V.shard, c1 = rgb(70, 40, 120), c2 = INK, emit = 0, bright = 1, size = 1.7 * s.z, count = 1, speed = 8, life = 0.5, gravity = -4 })
				end
			end, ribbon and ribbon.kill)
		end
		Fx.After(0.24, function()
			s.shake(0.4)
			U.sphere(p + UP * 4, 3, r * 1.7, 0.3, DARK.c1, { mat = U.FIELD, t0 = 0.3 })
		end)
	end,
	function(s)
		local len = reach(s)
		for i = 1, 14 do
			Fx.After(0.04 + i * 0.018, function()
				local side, up = rnd(-7, 7), rnd(2, 7)
				feather(s, at(s, 0, side * 0.6, up), at(s, 0, side, up * 0.5) + s.dir * len, 0.13)
			end)
		end
	end,
	function(s)
		local p, r = spot(s), reach(s)
		local c = p + UP * 9 * s.z
		-- a black sun: everything falls in, then the light comes back all at once
		U.gather(c, r, 0.4, { c1 = DARK.c1, c2 = s.c2, rate = 60 })
		U.sprite(c, V.glow, INK, r * 0.8, r * 1.5, 0.5, { hold = 0.85, bright = 1, alpha = 0.05, z = 0.5 })
		U.sprite(c, V.disk, s.hue, r * 0.7, r * 1.25, 0.5, { hold = 0.85, spin = 300, bright = 1.8, z = 0.8 })
		U.ground(p, V.ripple, DARK.c1, r * 2.3, r * 0.5, 0.42, { hold = 0.6 })
		Fx.After(0.44, function()
			slam(s, p, r, { shake = 1.1 })
			U.sphere(c, 4, r * 2.1, 0.4, s.hue, { mat = U.FIELD, t0 = 0.15 })
			for i = 1, 12 do
				local d = polar(Vector3.zero, i / 12 * pi * 2, 1)
				feather(s, c, p + d * r * 1.15 + UP, 0.16)
			end
		end)
	end,
}

-- 9. Iron Colossus: slow, and the ground agrees.
local function rock(s, pos, size)
	Fx.Kits.stone.el(pos, size, rgb(214, 200, 184), s.c2:Lerp(STONE, 0.5))
end
S.colossus = {
	function(s)
		local p, r = spot(s), reach(s)
		cut(s, 86, { size = 25 * s.k * s.z, up = 1.8, travel = 3, echo = false })
		Fx.After(0.1, function()
			slam(s, p, r, { dust = rgb(196, 176, 150), shake = 0.7 })
			for i = 1, 4 do
				rock(s, polar(p, i / 4 * pi * 2 + 0.4, r * 0.6), 4 * s.z)
			end
			Fx.Debris(p + UP, STONE, Enum.Material.Slate, 4, 0.9 * s.z)
		end)
	end,
	function(s)
		row(s, 5, 5, 5.2, 0.06, 0.035, function(p, i)
			for side = -1, 1, 2 do
				rock(s, p + s.right * side * (1.6 + i * 0.4) * s.z, (6 + i * 0.9) * s.z)
			end
			U.ground(p, V.crack, s.hue, 5 * s.z, 11 * s.z, 0.9, { hold = 0.4, cool = INK })
			Fx.Burst(p + UP, { tex = V.smoke, c1 = rgb(206, 186, 160), c2 = rgb(120, 104, 90), emit = 0, bright = 1, size = 2.6 * s.z, grow = 1.6, endSize = 5 * s.z, count = 2, speed = 14, life = 0.7, alpha = 0.35 })
		end)
		s.shake(0.5)
	end,
	function(s)
		local r = reach(s)
		Fx.After(0.12, function()
			slam(s, s.o, r, { dust = rgb(196, 176, 150), shake = 1, crack = V.fissure })
			for i = 1, 9 do
				Fx.After(rnd(0, 0.08), function()
					rock(s, polar(s.o, i / 9 * pi * 2, r * 0.8), rnd(3.6, 5.6) * s.z)
				end)
			end
			Fx.Debris(s.o + UP, STONE, Enum.Material.Slate, 7, 1.1 * s.z)
		end)
	end,
	function(s)
		local p, r = spot(s), reach(s)
		local m = U.model("boulder", 8 * s.z)
		local from = at(s, 0, 0, 13)
		U.actor(m, 0.32, function(_, a)
			m.mid(CFrame.new(from:Lerp(p + UP * 3, a) + UP * math.sin(a * pi) * 6 * s.z) * CFrame.Angles(a * 7, 0, a * 3), 1, 0)
		end, function()
			slam(s, p, r, { dust = rgb(196, 176, 150), shake = 0.9 })
			Fx.Debris(p + UP * 2, STONE, Enum.Material.Slate, 10, 1.5 * s.z)
			rock(s, p, 6 * s.z)
		end)
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.glow, INK, r * 0.6, r * 2.4, 0.4, { hold = 0.8, bright = 1, alpha = 0.15 })
		local m = U.model("mountain", r * 1.15)
		local fall, life = 0.36, 0.95
		U.actor(m, life, function(_, a)
			local t = a * life
			local k = math.min(1, t / fall)
			m.put(CFrame.new(p + UP * (64 * s.z * (1 - k * k) - r * 0.18)) * CFrame.Angles(0, 0.7, 0), 1, span(t, 0.65, life))
		end)
		Fx.After(fall, function()
			slam(s, p, r, { dust = rgb(196, 176, 150), shake = 1.7, crack = V.fissure })
			for i = 1, 8 do
				rock(s, polar(p, i / 8 * pi * 2, r * 0.95), rnd(4, 7) * s.z)
			end
			Fx.Debris(p + UP * 3, STONE, Enum.Material.Slate, 12, 1.7 * s.z)
		end)
	end,
}

-- 10. Solar Deity: light first, heat after.
S.solar = {
	function(s)
		cut(s, -14, {})
		U.sprite(at(s, 8, 0, 4), V.rays, s.hue, 5 * s.z, 15 * s.z, 0.26, { spin = 24, alpha = 0.2 })
		spray(s, at(s, 9, 0, 3), 7, 30)
	end,
	function(s)
		cut(s, 0, { size = reach(s) * 1.9, front = 3 })
		Fx.After(0.08, function()
			cut(s, 90, { size = reach(s) * 1.9, front = 3 })
			local p = at(s, 9, 0, 0)
			U.beam(p, 26 * s.z, 5 * s.z, 0.36, s.hue, { from = 0.4 })
			U.sprite(p + UP * 4 * s.z, V.gleam, s.c1, 5 * s.z, 16 * s.z, 0.2, { bright = 2.2, z = 1 })
		end)
	end,
	function(s)
		local p, r = spot(s), reach(s)
		thrust(s, 10 * s.k * s.z, 0, { echo = false })
		Fx.After(0.08, function()
			local c = p + UP * 3 * s.z
			U.sprite(c, V.glow, s.c1, r * 0.8, r * 1.6, 0.3, { bright = 2 })
			U.sprite(c, V.rays, s.hue, r, r * 2.3, 0.36, { spin = 40, bright = 1.8 })
			slam(s, p, r, { smoke = false })
			for i = 1, 6 do
				local d = polar(Vector3.zero, i / 6 * pi * 2, 1)
				U.line(c, c + d * r * 1.1, 0.4 * s.z, s.hue, 0.24, { draw = 0.4 })
			end
		end)
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.seal, s.hue, r * 1.4, r * 1.9, 0.6, { spin = 120, hold = 0.6, res = 512, alpha = 0.15 })
		U.line(p + UP * 60, p, 0.4 * s.z, s.hue, 0.2, { draw = 0.6 })
		Fx.After(0.18, function()
			Fx.Element.beam(p, r * 0.8, s.c1, s.hue)
			slam(s, p, r, { shake = 0.6 })
		end)
	end,
	function(s)
		local r = reach(s, 2)
		local c = s.o + UP * 15 * s.z
		U.sprite(c, V.glow, s.hue, 4 * s.z, 13 * s.z, 0.75, { hold = 0.6, bright = 1.6, alpha = 0.1 })
		U.sprite(c, V.disk, s.c1, 3 * s.z, 10 * s.z, 0.75, { hold = 0.7, spin = 120, bright = 1.4, z = 0.5 })
		U.sprite(c, V.rays, s.hue, 8 * s.z, 36 * s.z, 0.75, { hold = 0.5, spin = 70, bright = 1.4, alpha = 0.25 })
		for i = 1, 2 do
			Fx.After(s.hits[i].t, function()
				local w = reach(s, i)
				slam(s, s.o, w, { shake = i == 1 and 0.5 or 1.1, crack = i == 2 and V.fissure or false })
				local n = s.low and 4 or 8
				for j = 1, n do
					local g = polar(s.o, (j + i * 0.5) / n * pi * 2, w * 0.8)
					U.beam(g, 24 * s.z, 5 * s.z, 0.45, j % 2 == 0 and s.c1 or s.hue, { from = 0.3 })
				end
			end)
		end
		U.ground(s.o, V.rays, s.hue, r * 0.6, r * 2.2, 0.6, { spin = 50, hold = 0.2, res = 512, alpha = 0.35 })
	end,
}

-- 11. Lunar Empress: circles that always come home.
local SILVER = { c1 = rgb(240, 238, 255), c2 = rgb(142, 96, 236) }
local function moonDisc(s, where, size, time)
	U.sprite(where, V.crescent, s.c1, size, size, time, { linear = true, hold = 0.95, spin = 900 * time, bright = 1.7, z = 0.5 })
	U.sprite(where, V.glow, s.hue, size * 1.3, size * 1.3, time, { linear = true, hold = 0.95, alpha = 0.4 })
end
S.lunar = {
	function(s)
		cut(s, s.odd and -16 or 164, { tex = V.crescent, size = reach(s) * 2 })
		spray(s, at(s, 9, 0, 3), 5, 20)
	end,
	function(s)
		local len = reach(s)
		local ribbon = U.trail(SILVER.c1, SILVER.c2, 2.6 * s.z, 0.26)
		local function where(a)
			local f = math.sin(a * pi)
			return s.o + s.dir * len * f + s.right * math.sin(a * pi * 2) * 5 * s.z + UP * 3.4 * s.z
		end
		moonDisc(s, where, 8 * s.z, 0.46)
		Fx.Run(0.46, function(a)
			ribbon.move(where(a))
		end, ribbon.kill)
	end,
	function(s)
		for i = 1, 3 do
			Fx.After(s.hits[i].t, function()
				local r = reach(s, i)
				cut(s, (i - 2) * 9, { c1 = s.c1:Lerp(s.hue, 0.6), tex = V.crescent, size = r * 2, spin = i % 2 == 0 and 300 or -300, travel = 0, front = 0, life = 0.34, up = i * 0.8 - 1, echo = i == 3 })
				local p = polar(s.o, i * 2.1, r * 0.75, 4 * s.z)
				U.sprite(p, i == 2 and V.glow or V.crescent, s.c1, 2 * s.z, 5 * s.z, 0.4, { bright = 1.7, rot = i * 120 })
			end)
		end
	end,
	function(s)
		for i = 1, 3 do
			Fx.After(s.hits[i].t, function()
				local d = CFrame.Angles(0, -(i - 2) * rad(22), 0) * s.dir
				local p = s.o + UP * 3.4 * s.z
				Fx.Sweep(CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, rad((i - 2) * 25)), V.crescent, s.def, 11 * s.k * s.z, 15 * s.k * s.z, 0.36, { travel = reach(s, i) * 0.85, spin = 0 })
			end)
		end
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.ripple, s.c1, r * 0.5, r * 2, 0.4, { alpha = 0.3 })
		local m = U.model("moon", r * 0.95)
		m.tint(rgb(176, 162, 232), 0.6, U.NEON)
		local fall, life = 0.36, 0.8
		U.actor(m, life, function(_, a)
			local t = a * life
			local k = math.min(1, t / fall)
			m.mid(CFrame.new(p + UP * (r * 0.34 + 52 * s.z * (1 - k * k)) - s.dir * 14 * (1 - k)) * CFrame.Angles(0, math.atan2(s.dir.X, s.dir.Z) + 0.35 - a * 0.7, 0.2), 0.8 + 0.2 * k, span(t, 0.5, life))
		end)
		U.sprite(function(a)
			local k = math.min(1, a * life / fall)
			return p + UP * (r * 0.4 + 52 * s.z * (1 - k * k)) - s.dir * 14 * (1 - k)
		end, V.glow, s.hue, r * 1.4, r * 2, life, { hold = 0.4, alpha = 0.3, z = -1 })
		Fx.After(fall, function()
			slam(s, p, r, { shake = 1.2, dust = rgb(214, 210, 240) })
			for i = 1, 3 do
				Fx.After(i * 0.07, function()
					U.ground(p, V.ring, i % 2 == 0 and s.c1 or s.hue, r * 0.6, r * (2 + i * 0.3), 0.5, { res = 512, alpha = 0.2 })
				end)
			end
		end)
	end,
}

-- 12. Celestial Dragon Lord: claw, scale, breath, and then the sky.
local function sword(s, pos, len, done)
	U.dropBlade(s.x, "blade", pos, len, 0.13, 0.5, { high = 38 * s.z, land = done, glow = false, sink = 0.75 })
end
S.celestial = {
	function(s)
		local p = at(s, 9, 0, 4)
		Fx.Sweep(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0) * CFrame.Angles(0, s.odd and 0.5 or -0.5, 0), V.claw, s.def, reach(s) * 0.7, reach(s) * 1.3, 0.3, { travel = 0 })
		cut(s, s.odd and -20 or 160, { size = reach(s) * 1.8, life = 0.24 })
	end,
	function(s)
		for i = 1, 3 do
			Fx.After(s.hits[i].t, function()
				local p, r = spot(s, i), reach(s, i)
				Fx.Element.spike(p, r * 1.1, s.c1, s.hue, Enum.Material.Neon)
				Fx.Element.spike(p + s.right * r * 0.5 * (i % 2 == 0 and 1 or -1), r * 0.7, s.c1, s.hue, Enum.Material.Neon)
				U.beam(p, 15 * s.z, 4 * s.z, 0.34, s.hue, { from = 0.3 })
				U.ground(p, V.ring, s.hue, r * 0.5, r * 1.8, 0.3, {})
			end)
		end
		s.shake(0.3)
	end,
	function(s)
		-- breath: a cone of light and turning rings
		local len = reach(s)
		local from = at(s, 2, 0, 5)
		for i = 1, 9 do
			Fx.After(0.03 + i * 0.028, function()
				local d = CFrame.Angles(0, rad(rnd(-24, 24)), 0) * s.dir
				U.line(from, from + d * len - UP * 3 * s.z, rnd(0.9, 1.7) * s.z, i % 2 == 0 and s.hue or s.c1, 0.22, { draw = 0.4 })
				local p = from + d * len * 0.8 - UP * 2 * s.z
				Fx.Burst(p, { tex = V.smoke, c1 = WHITE, c2 = s.hue, emit = 0.6, size = 4 * s.z, grow = 1.6, endSize = 8 * s.z, count = 2, speed = 26, life = 0.45, alpha = 0.3, dir = d, spread = 24 })
			end)
		end
		for i = 1, 3 do
			Fx.After(i * 0.06, function()
				local p = from + s.dir * len * i * 0.28
				Fx.Flat(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0), V.ring, s.hue, 4 * s.z, (9 + i * 6) * s.z, 0.34, { bright = 1.8 })
			end)
		end
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.seal, s.hue, r * 1.3, r * 2, 0.8, { spin = 80, hold = 0.6, res = 512, alpha = 0.2 })
		for i = 1, s.low and 2 or 4 do
			Fx.After(math.max(0, s.hits[i].t - 0.13), function()
				local g = polar(p, i * 1.9, i == 1 and 0 or r * 0.6)
				sword(s, g, 10 * s.z, function()
					slam(s, g, 5 * s.z, { flash = 0.6, shake = 0.3 })
				end)
			end)
		end
	end,
	function(s)
		local len = reach(s)
		local far = s.o + s.dir * len
		U.beam(at(s, 2, 0, 0), 60 * s.z, 6 * s.z, 0.3, s.hue, { from = 0.3 })
		Fx.After(0.26, function()
			-- one cut from the zenith to the horizon
			cut(s, 90, { size = 46 * s.k * s.z, up = 6, front = 8, life = 0.4 })
			U.line(s.o + UP * 0.8, far + UP * 0.8, 1.6 * s.z, s.hue, 0.6, { draw = 0.25, hold = 0.5 })
			s.shake(1.2)
			for i = 1, 6 do
				local g = s.o + s.dir * len * i / 6.4
				Fx.After(i * 0.02, function()
					U.ground(g, V.fissure, s.hue, 8 * s.z, 15 * s.z, 1.2, { hold = 0.5, cool = INK })
					for side = -1, 1, 2 do
						U.beam(g + s.right * side * (2 + i * 0.5) * s.z, (20 + i * 3) * s.z, 4.5 * s.z, 0.55, i % 2 == 0 and s.c1 or s.hue, { from = 0.2, hold = 0.3 })
					end
				end)
			end
		end)
		local ribbon = U.trail(s.c1, s.hue, 5 * s.z, 0.45)
		Fx.After(0.4, function()
			Fx.Run(0.5, function(a)
				ribbon.move(s.o + s.dir * len * a + polar(Vector3.zero, a * 14, 5 * s.z, (4 + a * 14) * s.z))
			end, ribbon.kill)
		end)
	end,
}

-- 13. Six-Armed Asura: never one cut where three will do.
S.asura = {
	function(s)
		cut(s, -24, { up = 0.9, life = 0.2, spin = -80 })
		cut(s, -8, { up = -0.6, life = 0.22, spin = -80, size = reach(s) * 1.8, echo = false })
	end,
	function(s)
		cut(s, 204, { up = 0.9, life = 0.2, spin = -80 })
		cut(s, 188, { up = -0.6, life = 0.22, spin = -80, size = reach(s) * 1.8, echo = false })
	end,
	function(s)
		for i = 1, 3 do
			Fx.After(s.hits[i].t, function()
				cut(s, i * 60 - 30, { life = 0.22, front = 3, echo = false })
				cut(s, i * 60 + 150, { life = 0.24, front = 3, size = reach(s) * 1.7, echo = i == 3 })
				s.shake(0.2)
			end)
		end
		spray(s, at(s, 9, 0, 3), 9, 40)
	end,
	function(s)
		local r = reach(s)
		for i = 1, 3 do
			Fx.After(s.hits[i].t, function()
				cut(s, i % 2 == 0 and 176 or 4, { size = r * 2, spin = -420, travel = 0, front = 0, up = (i - 2) * 2, life = 0.3, echo = false })
				Fx.Flat(CFrame.new(s.o + UP * (2 + i) * s.z) * CFrame.Angles(0, i * 2, 0), V.claw, s.hue, r * 1.2, r * 1.9, 0.28, { spin = 300 })
			end)
		end
		s.shake(0.4)
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.sphere(p + UP * 5 * s.z, r * 0.6, r * 1.8, 0.6, s.hue, { mat = U.FIELD, t0 = 0.4 })
		for i = 1, s.low and 9 or 18 do
			Fx.After(0.02 + i * 0.022, function()
				local a, h = rnd(0, pi * 2), rnd(1, 9) * s.z
				thin(s, polar(p, a, r * 0.95, h), polar(p, a + pi + rnd(-0.7, 0.7), r * 0.95, rnd(1, 9) * s.z), 0.3, 0.17)
				if i % 5 == 0 then
					s.shake(0.3)
				end
			end)
		end
		Fx.After(0.42, function()
			slam(s, p, r, { shake = 0.9, dust = rgb(170, 90, 90) })
			for i = 0, 2 do
				local c = p + UP * 5 * s.z
				Fx.Sweep(CFrame.lookAt(c, c + s.dir) * CFrame.Angles(pi / 2, 0, 0) * CFrame.Angles(0, i * pi / 3, 0), V.slash, s.def, r, r * 2, 0.3, {})
			end
		end)
	end,
}

-- 14. Void Kirin Knight: already past you.
S.kirin = {
	function(s)
		local len = reach(s)
		thrust(s, len, 0, { wide = 7 })
		for i = 1, 4 do
			spray(s, at(s, i * 5, 0, 3.4), 2, 14, { size = 1.5 })
		end
	end,
	function(s)
		cut(s, 160, { size = reach(s) * 2.1 })
		for i = 0, 5 do
			local d = CFrame.Angles(0, rad(-60 + i * 24), 0) * s.dir
			Fx.After(i * 0.015, function()
				U.sprite(s.o + d * reach(s) * 0.9 + UP * (3 + i * 0.4) * s.z, V.star, i % 2 == 0 and s.c1 or WHITE, 1 * s.z, 4.4 * s.z, 0.34, { spin = 90, bright = 1.8 })
			end)
		end
	end,
	function(s)
		local len = reach(s)
		local from = at(s, 2, 0, 4)
		U.gather(from, 5 * s.z, 0.08, { c1 = s.c1, c2 = s.c2, rate = 60 })
		Fx.After(0.07, function()
			local to = from + s.dir * len
			U.line(from, to, 1.9 * s.z, s.hue, 0.4, { draw = 0.2, hold = 0.45 })
			for i = 1, 4 do
				local p = from + s.dir * len * i / 4.4
				Fx.Flat(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0), i % 2 == 0 and V.star or V.ring, i % 2 == 0 and s.c1 or s.hue, 3 * s.z, (20 - i * 2.6) * s.z, 0.38, { spin = 40, bright = 1.8 })
			end
			U.Arc(from, to, s.c1, s.hue, 0.24)
			s.shake(0.5)
		end)
	end,
	function(s)
		for i = 1, 3 do
			Fx.After(s.hits[i].t, function()
				local p, r = spot(s, i) + s.right * (i % 2 == 0 and 3 or -3) * s.z, reach(s, i)
				slam(s, p, r, { shake = 0.4, flash = 0.7 })
				U.Arc(p + UP * 12 * s.z, p, s.c1, s.hue, 0.24)
				spray(s, p + UP, 5, 26)
			end)
		end
		local ribbon = U.trail(s.c1, s.c2, 3 * s.z, 0.3)
		Fx.Run(0.34, function(a)
			ribbon.move(at(s, a * 30, math.sin(a * 12) * 2, 3 + math.abs(math.sin(a * 9)) * 3))
		end, ribbon.kill)
	end,
	function(s)
		local p, r = spot(s), reach(s)
		U.ground(p, V.disk, s.hue, r, r * 2, 0.9, { spin = -80, hold = 0.6, res = 512, alpha = 0.25 })
		for i = 1, s.low and 5 or 9 do
			Fx.After(math.max(0, 0.02 + (i - 1) * 0.055), function()
				local g = polar(p, i * 2.4, r * math.sqrt((i - 1) / 9) * 0.95)
				Fx.Element.star(g, 5 * s.z, s.c1, s.hue)
				if i % 2 == 0 then
					s.shake(0.4)
				end
			end)
		end
		Fx.After(0.5, function()
			slam(s, p, r, { shake = 0.9 })
		end)
	end,
}

-- the sign each guardian stands on: texture, size, turn
local FOOT = {
	monk = { V.seal, 1, 60 }, jade = { V.vortex, 1, 200 }, tide = { V.ripple, 1.2, 0 }, ember = { V.burst, 1, 30 }, frost = { V.snow, 0.9, 20 }, bloom = { V.star, 0.8, 90 },
	storm = { V.fissure, 1, 0 }, tengu = { V.disk, 0.9, -200 }, colossus = { V.crack, 1, 0 }, solar = { V.rays, 1.2, 40 }, lunar = { V.crescent, 0.9, 260 }, celestial = { V.seal, 1.2, -60 },
	asura = { V.claw, 1, 120 }, kirin = { V.star, 1.1, 45 },
	reaper = { V.disk, 1, -150 }, fan = { V.vortex, 0.9, 300 }, prism = { V.shatter, 1, 40 }, crimson = { V.petal, 0.9, 140 }, wyrm = { V.snow, 1.2, -30 }, chrono = { STILL.clock, 1.3, 90 }, eclipse = { STILL.crownseal, 1.4, -60 },
}

-- Playing them --------------------------------------------------------------------------------------------------
local me = Players.LocalPlayer
local odd = false
local Grand -- what a banner guardian adds (StrikeFxC)

local function scene(player, def, origin, dir, stage, hits, z)
	dir = Vector3.new(dir.X, 0, dir.Z)
	dir = dir.Magnitude > 0.01 and dir.Unit or Vector3.new(0, 0, -1)
	local mine = player == me
	local s = {
		def = def, c1 = def.c1, c2 = def.c2, hue = Fx.Vivid(def.c1, def.c2), dir = dir, right = Vector3.new(-dir.Z, 0, dir.X), o = origin,
		k = Moves.Stages[stage].size, z = z or 1, stage = stage, hits = hits, mine = mine, low = Fx.Low(), tex = KIT[def.fx] or V.glow, odd = odd,
	}
	s.face = CFrame.lookAt(origin + UP * 4.2 * s.z, origin + UP * 4.2 * s.z + dir)
	function s.shake(n)
		Fx.Shake(n * (mine and 1 or 0.25))
	end
	s.x = { style = def.fx, c1 = s.c1, c2 = s.c2, hue = s.hue, low = s.low, mine = mine, center = origin, shake = s.shake, flash = function() end, impact = function() end, hitStop = function() end }
	return s
end

-- One strike. hrp: the attacker; n: combo step.
function StrikeFx.Play(player, hrp, def, dir, stage, n)
	local move = Moves.Strike(def.id, stage, n, Config.Strike.cooldown, player and Moves.Pace(player))
	odd = not odd
	local g = Fx.Ground(hrp.Position)
	local s = scene(player, def, Vector3.new(hrp.Position.X, math.max(g.Y, hrp.Position.Y - 6), hrp.Position.Z), dir, stage, move.hits)
	local ok, err = pcall(S[def.look or def.id][move.step], s)
	if not ok then
		warn("[StrikeFx] " .. def.id .. " " .. move.step .. ":", err)
	end
	Grand.strike(s, move)
	-- higher forms: the blow draws on more than the arm
	if stage >= 3 then
		local mark = FOOT[def.look or def.id] or FOOT.monk
		U.ground(s.o, mark[1], s.hue, 5, (13 + stage) * mark[2], 0.4, { alpha = 0.35, spin = mark[3], hold = 0.3 })
	end
	if stage >= 5 and move.last then
		for side = -1, 1, 2 do
			U.beam(s.o + s.right * side * 9 - s.dir * 2, 40, 5, 0.6, side == 1 and s.hue or s.c2, { from = 0.2, alpha = 0.25 })
			U.ground(s.o + s.right * side * 9 - s.dir * 2, V.ring, s.hue, 2, 9, 0.4, {})
		end
	end
	-- the last blow of the combo lands with weight
	if move.last then
		local h = move.hits[#move.hits]
		Fx.After(h.t, function()
			local p = s.o + s.dir * (h.front or (h.line or h.range or 10) * 0.55)
			Grand.last(s, move, p)
			Epic.Blow(p, { style = def.fx, c1 = s.c1, c2 = s.c2, r = 5 + stage * 0.9, power = stage >= 4 and 2 or 1, mine = s.mine, calm = true, quiet = stage < 3 })
		end)
	end
	-- sound: every guardian has a voice of its own, the finisher a bigger one
	local big = move.step >= 5 or move.last and move.mode ~= nil
	local voice = def.voice or def.id
	local own = move.mode and (big and "salv" or MODE[move.mode])
	if own and Sound.Has((big and "fin_" or "st_") .. own) then
		voice = own
	end
	for i, x in ipairs(move.hits) do
		if i == 1 or (i <= 3 and #move.hits <= 4) then
			Fx.After(big and 0 or (i == 1 and 0 or x.t), function()
				U.sound(s.x, (big and "fin_" or "st_") .. voice, (1 + (move.step - 2) * 0.05) * rnd(0.96, 1.05) * (i > 1 and 1.1 or 1), (big and 0.75 or 0.5) * (i > 1 and 0.6 or 1))
			end)
			if big then
				break
			end
		end
	end
	return move
end

-- The answer an ultimate gets from the fourth form on: the guardian's fifth strike, giant, over the same ground.
function StrikeFx.Encore(player, def, center, dir, stage, size)
	local move = Moves.Strike(def.id, 5, 5, Config.Strike.cooldown)
	local z = size or (stage >= 5 and 1.55 or 1.2)
	local x = move.hits[#move.hits]
	local front = (x.front or (x.line or x.range or 0) * 0.55) * z
	local s = scene(player, def, center - dir * front, dir, 5, move.hits, z)
	local ok, err = pcall(S[def.look or def.id][5], s)
	if not ok then
		warn("[StrikeFx] encore " .. def.id .. ":", err)
	end
	U.sound(s.x, "fin_" .. (def.voice or def.id), 0.8, 0.9)
end

-- From the fourth form on, what the guardian touches takes its element.
local lastTouch = 0
function StrikeFx.Touch(def, pos, radius, stage)
	local now = os.clock()
	if stage < 4 or now - lastTouch < 0.12 then
		return
	end
	lastTouch = now
	local hue = Fx.Vivid(def.c1, def.c2)
	local g = Fx.Ground(pos)
	local size = math.clamp(radius * 1.2, 3, 7) * (stage >= 5 and 1.25 or 1)
	U.sprite(pos, KIT[def.fx] or V.glow, def.c1:Lerp(hue, 0.4), size * 0.6, size * 1.9, 0.28, { spin = 60, bright = 1.8, rot = rnd(0, 180), z = 1 })
	U.beam(g, size * 3, size, 0.3, hue, { from = 0.3, alpha = 0.2 })
	Fx.Burst(pos, { tex = KIT[def.fx] or V.glow, c1 = def.c1, c2 = def.c2, size = 1.4, count = 5, speed = 30, life = 0.6, gravity = GRAVITY[def.fx] or 0 })
	if stage >= 5 then
		U.ground(g, V.ring, hue, size * 0.6, size * 2.4, 0.3, {})
	end
end

StrikeFx.Styles = S
-- the brushes, for the Spirit Beasts
StrikeFx.Brush = { at = at, spot = spot, reach = reach, spray = spray, cut = cut, thrust = thrust, slam = slam, shot = shot, whirl = whirl, geyser = geyser, flames = flames, ice = ice, rock = rock, scene = scene }
require(script.Parent.StrikeFxB)(S, StrikeFx.Brush)
require(script.Parent.VarekhStrike)(S, StrikeFx.Brush, FOOT)
require(script.Parent.CaldrithStrike)(S, StrikeFx.Brush, FOOT)
require(script.Parent.SalvStrike)(S, StrikeFx.Brush, FOOT)
Grand = require(script.Parent.StrikeFxC)(S, StrikeFx.Brush)
StrikeFx.Grand = Grand
return StrikeFx
