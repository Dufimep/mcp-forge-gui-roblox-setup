-- StarterPlayer.StarterPlayerScripts.Client.TechFxA (ModuleScript)
-- Technique effects: Wind, Fire, Lightning. Each entry is a function (the release, t = 0) or a table
-- { charge = fn, main = fn, burst = fn }. Times match Shared.Techniques.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local V, WHITE, UP, rnd, polar, span, smooth, back = U.V, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth, U.back
local rgb = Color3.fromRGB
local pi = math.pi
local INK = U.INK
local SOOT = rgb(74, 58, 58)
local F = {}
local F_, STILL = U.F, U.STILL

local function facing(pos, dir)
	return CFrame.lookAt(pos, pos + dir)
end

-- A ball of spinning wind: a dark back so it reads against any sky, a coloured body, two vortexes turning against each
-- other, a rim and a small hot heart. where(a) gives its centre, size(a) its diameter.
local function sphere(x, life, where, size, o)
	o = o or {}
	local function of(k)
		return function(a)
			return math.max(0.1, size(a)) * k
		end
	end
	local turn = life * 1300
	U.sprite(where, V.glow, INK, 1, 1, life, { size = of(3.2), hold = 0.98, alpha = 0.35, bright = 1, z = -1 })
	U.sprite(where, V.glow, x.hue, 1, 1, life, { size = of(2.6), hold = 0.98, alpha = 0.3, bright = 1.1 })
	U.sprite(where, V.vortex, x.hue:Lerp(WHITE, 0.25), 1, 1, life, { size = of(1.3), hold = 0.98, spin = -turn, bright = 1.7, z = 0.2 })
	if not o.small then
		U.sprite(where, V.disk, x.c1, 1, 1, life, { size = of(1.75), hold = 0.98, spin = turn * 0.8, alpha = 0.15, bright = 1.6, z = 0.4 })
		U.sprite(where, V.ring, x.c1, 1, 1, life, { size = of(1.2), hold = 0.98, alpha = 0.6, bright = 1.2, z = 0.5 })
	end
	U.sprite(where, V.glow, WHITE, 1, 1, life, { size = function(a)
		return math.min(size(a) * 1.1, 2.5 + size(a) * 0.35)
	end, hold = 0.98, bright = 1.6, z = 0.7 })
end

-- A crescent blade that flies: dark twin below, coloured body, thin white edge.
local function blade(cf, color, w0, w1, life, travel)
	Fx.Flat(cf * CFrame.new(0, -0.15, 0.5), V.crescent, INK, w0 * 1.1, w1 * 1.12, life * 1.05, { travel = travel, hold = 0.35, alpha = 0.35, bright = 1 })
	Fx.Flat(cf, V.crescent, color, w0, w1, life, { travel = travel, hold = 0.45, bright = 1.8 })
	Fx.Flat(cf * CFrame.new(0, 0.15, -0.3), V.slash, WHITE, w0 * 0.98, w1 * 0.98, life * 0.7, { travel = travel, hold = 0.2, alpha = 0.35, bright = 1.5 })
end

-- Wind -------------------------------------------------------------------------------------------------
function F.gust_barrage(x)
	for i = 0, 4 do
		x.at(0.05 + i * 0.09, function()
			local d = CFrame.Angles(0, (i - 2) * 0.27 * (i % 2 == 0 and 1 or -1), 0) * x.dir
			local roll = (i % 2 == 0 and 1 or -1) * rnd(0.35, 0.95)
			local cf = facing(x.origin + UP * (3.4 + (i % 3) * 0.7) + d * 3, d) * CFrame.Angles(0, 0, roll)
			blade(cf, i % 2 == 0 and x.hue or x.c1, 15, 31, 0.5, 30)
			-- the air it cuts stands up behind it for a moment
			local far = x.origin + d * (15 + i % 2 * 5)
			U.sprite(far + UP * 6.5, F_.tornado, i % 2 == 0 and x.hue or x.c1, 7, 14, 0.62, { wide = 0.8, bright = 2, alpha = 0.12, hold = 0.45, fadeIn = 0.15 })
			U.sprite(x.origin + d * 11 + UP * 4, F_.crescent, WHITE, 12, 21, 0.3, { rot = roll * 60, wide = 1.5, bright = 2.4, alpha = 0.2, z = 1 })
			Fx.Burst(x.origin + d * 4 + UP * 3, { tex = V.streak, c1 = WHITE, c2 = x.hue, size = 3, count = 8, speed = 90, life = 0.34, gravity = 0, drag = 5, dir = d, spread = 16 })
			for k = 1, 3 do
				Fx.After(k * 0.05, function()
					Fx.Burst(x.origin + d * k * 7 + UP * 0.8, { tex = V.smoke, c1 = rgb(220, 236, 226), c2 = rgb(120, 150, 136), emit = 0, size = 2.4, grow = 1.6, endSize = 4.4, count = 2, speed = 14, life = 0.7, alpha = 0.45, dir = d + UP * 0.3, spread = 40, gravity = 3 })
				end)
			end
			x.sound("swing", 1.2 + i * 0.06, 0.4)
			x.shake(0.25)
		end)
	end
end

F.spiral_core = {
	charge = function(x)
		sphere(x, x.tech.charge + 0.2, function()
			return x.hand() + x.dir * 0.9
		end, function(a)
			return 0.8 + 3.8 * Fx.Out(a)
		end)
		U.sprite(function()
			return x.hand() + x.dir * 0.9
		end, F_.vortex, x.hue, 3, 13, x.tech.charge + 0.2, { bright = 2.2, spin = -260, alpha = 0.15, z = 0.8 })
		U.ground(x.origin, F_.vortex, x.hue, 5, 16, x.tech.charge + 0.2, { spin = 320, bright = 1.9, alpha = 0.25 })
		U.gather(x.hand(), 9, x.tech.charge * 0.8, { c1 = x.c1, c2 = WHITE, rate = 40, width = 0.1 })
	end,
	main = function(x)
		local t = U.trail(x.c1, WHITE, 3, 0.3)
		Fx.Run(0.2, function()
			t.move(x.hrp.Position)
		end, t.kill)
		sphere(x, 0.55, function()
			return x.hand() + x.dir * 2.2
		end, function(a)
			return 4.6 + 4.6 * smooth(a)
		end)
		local hit = x.ahead(x.tech.dash + 6, 3)
		for i = 0, 2 do
			x.at(0.2 + i * 0.1, function()
				Fx.Burst(hit, { tex = V.streak, c1 = WHITE, c2 = x.hue, size = 3, count = 10, speed = 80, life = 0.26, gravity = 0, drag = 7 })
				U.sprite(hit, V.vortex, x.hue, 5, 13 + i * 2, 0.2, { spin = 420, bright = 1.8, hold = 0.4 })
				U.sprite(hit, V.gleam, WHITE, 4, 10, 0.1, { rot = i * 30, bright = 2, z = 1 })
				x.shake(0.4)
			end)
		end
		x.at(0.55, function()
			local g = x.ahead(x.tech.dash + 7)
			Fx.Impact(hit, 11, x.c1, x.c2, { dust = rgb(214, 232, 222) })
			-- the drill of wind goes on through: rings getting smaller along the way it was thrown
			for k = 0, 3 do
				Fx.After(k * 0.035, function()
					Fx.Flat(facing(hit + x.dir * k * 5.5, x.dir) * CFrame.Angles(pi / 2, 0, 0), F_.vortex, k % 2 == 0 and x.hue or WHITE, 8, 32 - k * 5, 0.5, { spin = 500, hold = 0.35, bright = 2.2, res = 512 })
					U.sprite(hit + x.dir * k * 4.5, F_.vortex, k % 2 == 0 and x.hue or WHITE, 5, 24 - k * 4, 0.42, { spin = 300, hold = 0.25, bright = 1.8, alpha = 0.2, z = -k * 0.5 })
				end)
			end
			Fx.Burst(hit, { tex = V.streak, c1 = WHITE, c2 = x.hue, size = 4, count = 14, speed = 130, life = 0.4, gravity = 0, drag = 6, dir = x.dir, spread = 14 })
			U.ground(g, V.fissure, x.c1, 8, 18, 1, { hold = 0.4 })
			U.ground(g, V.ripple, x.c2, 8, 26, 0.5, {})
			Fx.Debris(g, rgb(150, 150, 150), Enum.Material.Slate, 5, 1)
			x.sound("ult_boom", 1.6, 0.4)
			x.shake(1.4)
		end)
	end,
}

F.grand_spiral = {
	charge = function(x)
		local function top()
			return x.over(10)
		end
		sphere(x, x.tech.charge + 0.06, top, function(a)
			return 1 + 13 * Fx.Out(a)
		end)
		for i = 1, 4 do
			local t = U.trail(x.c1, x.hue, 1.6, 0.3)
			local at
			sphere(x, x.tech.charge + 0.05, function(a)
				at = polar(top(), a * 11 + i * pi / 2, 10 * smooth(a), math.sin(a * 8 + i) * 2)
				return at
			end, function(a)
				return 1 + 3.2 * Fx.Out(a)
			end, { small = true })
			Fx.Run(x.tech.charge, function()
				if at then
					t.move(at)
				end
			end, t.kill)
		end
		U.gather(top(), 16, x.tech.charge * 0.8, { c1 = x.c1, c2 = WHITE, rate = 50, width = 0.2 })
	end,
	main = function(x)
		local from, to = x.over(10), x.ahead(14, 5)
		sphere(x, 0.3, function(a)
			return from:Lerp(to, a * a) + UP * math.sin(a * pi) * 5
		end, function()
			return 14
		end)
		x.at(0.3, function()
			local c = x.ahead(14)
			x.center = c
			U.shock(x, c, 18, { flash = false, stop = 0.05, dust = rgb(226, 250, 236), shake = 2 })
			-- a dome of wind over the crater
			for i = 1, 4 do
				Fx.After(i * 0.03, function()
					Fx.Flat(CFrame.new(c + UP * i * 3) * CFrame.Angles(rnd(-0.2, 0.2), i, rnd(-0.2, 0.2)), V.vortex, i % 2 == 0 and x.hue or x.c1, 14, 42 - i * 6, 0.65, { spin = 900, hold = 0.25, alpha = 0.15, res = 512, bright = 1.5 })
				end)
			end
			x.sound("ult_boom", 1.3, 0.5)
		end)
		x.at(0.6, function()
			for i = 1, 4 do
				local p = polar(x.ahead(14), i * pi / 2, 13)
				Fx.Impact(p + UP * 2.5, 7, x.c1, x.c2, { dust = rgb(214, 232, 222) })
				U.ground(p, V.vortex, x.hue, 4, 18, 0.5, { spin = 500 })
			end
			U.ground(x.ahead(14), V.ripple, WHITE, 20, 52, 0.6, { res = 512, alpha = 0.2 })
			x.shake(1)
		end)
	end,
}

-- Four blade wings round a core; also drawn in flight.
local function star(x, life, where, size)
	U.sprite(where, V.glow, INK, size * 5, size * 5, life, { hold = 0.98, alpha = 0.35, bright = 1, z = -1 })
	U.sprite(where, V.glow, x.hue, size * 4, size * 4, life, { hold = 0.98, alpha = 0.15, bright = 1.4 })
	U.sprite(where, V.vortex, x.hue:Lerp(WHITE, 0.2), size * 2.6, size * 2.6, life, { hold = 0.98, spin = life * 1700, linear = true, bright = 1.7, z = 0.2 })
	for i = 0, 1 do
		U.sprite(where, V.gleam, i == 0 and WHITE or x.hue, size * 4.6, size * 4.6, life, { hold = 0.98, spin = life * (i == 0 and 1400 or -1100), rot = i * 45, linear = true, bright = 1.8, z = 0.5 })
	end
	Fx.Run(life, function(a)
		local p = where(a)
		if p.Y > -900 and math.random() < 0.6 then
			Fx.Flat(CFrame.new(p) * CFrame.Angles(0.15, a * 60, 0), V.disk, x.hue, size * 2.4, size * 3.6, 0.14, { alpha = 0.2, bright = 1.6 })
		end
	end)
end
F.gale_star = {
	charge = function(x)
		star(x, x.tech.charge, function()
			return x.over(8.5)
		end, 3.4)
		U.gather(x.over(8.5), 14, x.tech.charge * 0.8, { c1 = x.c1, c2 = WHITE, rate = 60, width = 0.16 })
	end,
	main = function(x)
		local p = x.tech.projectile
		local life = p.range / p.speed
		local trails = { U.trail(x.c1, x.c2, 5, 0.45), U.trail(x.c1, x.c2, 2, 0.65) }
		local function where(a)
			local pos = x.ahead(4 + p.range * a, 3.4)
			if x.stopped then
				pos = Vector3.new(0, -4000, 0)
			else
				trails[1].move(pos)
				trails[2].move(pos + UP * 0.6)
			end
			return pos
		end
		star(x, life, where, 3.8)
		Fx.After(life, function()
			trails[1].kill()
			trails[2].kill()
		end)
	end,
	burst = function(x, pos)
		local b = x.tech.burst
		local c = pos + UP * 5
		local total = b.ticks * b.every
		Fx.Impact(c, b.r * 0.7, x.c1, x.c2, { smoke = false })
		-- the storm: something dark to cut against, a rim, and layers of air turning at different speeds
		U.sprite(c, V.glow, INK, b.r * 3, b.r * 4.2, total + 0.15, { alpha = 0.25, hold = 0.85, fadeIn = 0.06, bright = 1, z = -b.r * 0.6 })
		U.sprite(c, V.glow, x.hue, b.r * 2, b.r * 3.4, total + 0.1, { alpha = 0.45, hold = 0.85, bright = 1.3, z = -b.r * 0.4 })
		U.sphere(c, 6, b.r * 2, total + 0.1, x.hue, { mat = U.FIELD, t0 = 0.35, hold = 0.8 })
		for i = 0, 3 do
			Fx.Flat(CFrame.new(c + UP * (i * 4 - 5)) * CFrame.Angles(rnd(-0.15, 0.15), i, rnd(-0.15, 0.15)), V.vortex, i % 2 == 0 and x.hue or x.c1, b.r * 0.8, b.r * (2.1 - math.abs(i - 1.2) * 0.35), total + 0.15, { spin = -1700 - i * 200, linear = false, hold = 0.85, res = 512, alpha = 0.25, bright = 1.5 })
		end
		U.ground(pos, V.vortex, x.hue, 10, b.r * 2.6, total + 0.2, { spin = -1500, linear = true, hold = 0.85, res = 512, alpha = 0.15 })
		-- hair-thin cuts, all through it
		for i = 0, x.low and 14 or 40 do
			Fx.After(i * total / (x.low and 14 or 40), function()
				local p = c + Vector3.new(rnd(-1, 1), rnd(-0.7, 1), rnd(-1, 1)) * b.r * 0.62
				local d = Vector3.new(rnd(-1, 1), rnd(-0.6, 0.6), rnd(-1, 1)).Unit
				local l = rnd(7, 15)
				U.line(p - d * l, p + d * l, 0.3, i % 3 == 0 and x.hue or WHITE, 0.2, { draw = 0.2, hold = 0.3 })
			end)
		end
		for i = 0, b.ticks - 1 do
			Fx.After(i * b.every, function()
				Fx.Flat(CFrame.new(c) * CFrame.Angles(rnd(-0.9, 0.9), rnd(0, 6), rnd(-0.9, 0.9)), V.slash, i % 2 == 0 and WHITE or x.hue, b.r * 1.3, b.r * 2.1, 0.26, { spin = 240, bright = 1.8 })
				x.shake(0.45)
				x.sound("swing", 1.5 + i * 0.04, 0.3)
			end)
		end
		Fx.After(total, function()
			U.sprite(c, V.glow, x.hue, b.r * 3.4, 2, 0.12, { alpha = 0.3, hold = 0.9, bright = 1.6 })
			Fx.After(0.1, function()
				U.shock(x, pos, b.r, { flash = false, stop = 0.06, dust = rgb(226, 240, 232), shake = 2 })
				U.sprite(c, V.gleam, x.c1, 16, 60, 0.3, { spin = 40, bright = 2 })
				x.sound("ult_boom", 1.25, 0.55)
			end)
		end)
	end,
}

-- Fire --------------------------------------------------------------------------------------------------
local function scorch(x, p, r)
	Fx.Impact(p + UP * 1.6, r, rgb(255, 226, 130), x.c2, { tex = V.flame, dust = SOOT })
	U.ground(p, V.fissure, x.c1, r * 1, r * 2, 1.2, { hold = 0.35, cool = rgb(60, 14, 8) })
	Fx.Burst(p + UP, { tex = V.flame, c1 = rgb(255, 226, 130), c2 = x.c2, size = math.min(5.5, r * 0.6), count = 9, speed = 18 + r * 2, life = 0.65, gravity = 20, spread = 34, emit = 0.7 })
end

-- A ball of fire in flight: soot, orange body, licking disk, yellow heart; flames stream off it.
local function fireball(x, where, size, life)
	local function of(k)
		return function(a)
			return size(a) * k * (1 + math.sin(a * life * 50 + k) * 0.05)
		end
	end
	U.sprite(where, V.glow, rgb(30, 10, 10), 1, 1, life, { size = of(3.8), hold = 0.98, alpha = 0.3, bright = 1, z = -1 })
	U.sprite(where, V.glow, x.c2, 1, 1, life, { size = of(3.2), hold = 0.98, bright = 1.5 })
	U.sprite(where, V.disk, rgb(255, 160, 50), 1, 1, life, { size = of(1.9), hold = 0.98, spin = life * 700, bright = 1.6, z = 0.3 })
	U.sprite(where, V.glow, rgb(255, 232, 150), 1, 1, life, { size = of(1.7), hold = 0.98, bright = 1.8, z = 0.6 })
end

function F.ember_volley(x)
	local f = x.tech.fan
	local mouth = x.hrp.Position + UP * 1.6 + x.dir * 1.6
	Fx.Burst(mouth, { tex = V.flame, c1 = x.c1, c2 = x.c2, size = 2.6, count = 14, speed = 46, life = 0.4, dir = x.dir + UP * 0.15, spread = 26, gravity = 6 })
	U.sprite(mouth, V.gleam, x.c1, 4, 11, 0.14, { bright = 2 })
	U.sprite(mouth + x.dir * 3 + UP, F_.boom, x.hue, 8, 13, 0.5, { hot = 0.9, bright = 2.2, z = -0.5 })
	for i, pos in ipairs(x.points or {}) do
		local at = f.t + (i - 1) * f.step
		x.at(math.max(0, at - 0.34), function()
			local side = x.right * (i - (f.n + 1) / 2) * 3
			local mid = mouth:Lerp(pos, 0.5) + side + UP * 4
			local t = U.trail(x.c1, x.c2, 3.4, 0.36)
			local function where(a)
				return mouth:Lerp(mid, a):Lerp(mid:Lerp(pos + UP, a), a)
			end
			fireball(x, where, function(a)
				return 1.6 + 1.6 * a
			end, 0.34)
			U.current(where, 0.34, { film = F_.aura, size = 9, n = 3, lag = 0.09, c1 = x.c1, c2 = x.hue, flip = true, wide = 1.2, bright = 2.4 })
			local last = mouth
			Fx.Run(0.34, function(a)
				local p = where(a)
				t.move(p)
				-- flames left behind stand up out of the path
				Fx.Burst(p, { tex = V.flame, c1 = x.c1, c2 = x.c2, size = 2.2, count = 1, speed = 8, life = 0.45, gravity = 14, dir = (last - p) + UP * 0.2, spread = 30 })
				last = p
			end, function()
				t.kill()
				scorch(x, pos, f.r * 1.3)
				U.sprite(pos + UP * 4, F_.boom, x.hue, 9, 14, 0.5, { hot = 1, bright = 2.3, rot = i * 50, z = 1 })
				U.sprite(pos + UP * 8.5, F_.flame, i % 2 == 0 and x.c1 or x.hue, 11, 18, 0.55, { wide = 0.62, hot = 0.8, bright = 2.4 })
				x.sound("hit", 0.8 + i * 0.05, 0.4)
				x.shake(0.4)
			end)
		end)
	end
end

F.blaze_orb = {
	main = function(x)
		local p = x.tech.projectile
		local life = p.range / p.speed
		local function where(a)
			return x.stopped and Vector3.new(0, -4000, 0) or x.ahead(4 + p.range * a, 3 + 3 * a)
		end
		local t = U.trail(x.c1, x.c2, 7, 0.4)
		fireball(x, where, function(a)
			return 3 + 9 * smooth(a)
		end, life)
		Fx.After(life, t.kill)
		Fx.Run(life, function(a)
			if not x.stopped then
				local c = where(a)
				t.move(c)
				Fx.Burst(c + Vector3.new(rnd(-3, 3), rnd(-3, 3), rnd(-3, 3)) * (0.4 + a), { tex = V.flame, c1 = x.c1, c2 = x.c2, size = 2 + a * 3, count = 2, speed = 16, life = 0.5, gravity = 18, emit = 0.7, dir = UP * 0.7 - x.dir, spread = 30 })
				if math.random() < 0.3 then
					Fx.Burst(c - x.dir * 2 + UP * 2, { tex = V.smoke, c1 = rgb(120, 60, 40), c2 = rgb(34, 24, 26), emit = 0, size = 3 + a * 3, grow = 1.5, endSize = 6 + a * 4, count = 1, speed = 6, life = 0.9, alpha = 0.4, gravity = 7, z = -1 })
				end
				U.ground(x.ahead(4 + p.range * a), V.glow, x.c2, 6, 14, 0.3, { alpha = 0.5 })
			end
		end)
	end,
	burst = function(x, pos)
		U.shock(x, pos, 15, { flash = false, stop = 0, dust = SOOT, rock = rgb(70, 50, 50), tex = V.flame, shake = 2 })
		U.FireColumn(x, pos, 44, 15, 0.8)
		for i = 1, 6 do
			U.FireColumn(x, polar(pos, i / 6 * pi * 2, 10), 18, 5, 0.6)
		end
		x.sound("ult_boom", 1.1, 0.5)
	end,
}

-- A beast head leading a body of fire, water or lightning along a path. The body is light: two ribbons, a string of
-- currents (o.film) that thins to the tail.
local function serpent(x, life, path, o)
	local s0 = o.size or 6
	local head = U.model("dragonhead", s0)
	head.tint(o.tint or x.c1, 0.75, o.mat or U.NEON)
	head.glow(x.c1, x.hue, 0.1, 0.6)
	local t1, t2 = U.trail(x.c1, x.c2, s0 * 0.9, o.linger or 0.5), U.trail(WHITE, x.hue, s0 * 0.4, (o.linger or 0.5) * 0.7)
	local film = o.film or F_.stream
	U.current(path, life, { film = film, size = s0 * 2.6, n = 11, lag = 0.024, c1 = x.hue:Lerp(x.c1, 0.35), c2 = x.hue, back = x.c2:Lerp(INK, 0.45) })
	U.current(path, life, { film = film, size = s0 * 1.35, n = 8, lag = 0.028, c1 = x.c1:Lerp(WHITE, 0.5), c2 = x.c1, bright = 2.6 })
	if o.burn then
		-- fire tears off its back all along the way
		local acc = 0
		Fx.Run(life, function(a, dt)
			acc += dt * (x.low and 12 or 26)
			while acc >= 1 do
				acc -= 1
				local k = rnd(6, 11)
				U.sprite(path(math.max(0, a - rnd(0, 0.2))) + UP * k * 0.45, F_.flame, rnd(0, 1) > 0.4 and x.hue or x.c1, k, k * 1.3, rnd(0.35, 0.5), { wide = 0.7, hot = 0.8, bright = 2.3, z = 0.6 })
			end
		end)
	end
	U.sprite(path, V.glow, x.hue, s0 * 2.6, s0 * 2.6, life, { hold = 0.97, alpha = 0.3, bright = 1.4, linear = true, z = -1.5 })
	U.actor(head, life, function(_, a, dt)
		local p, q = path(a), path(math.min(1.02, a + 0.02))
		if (q - p).Magnitude > 0.01 then
			head.mid(CFrame.lookAt(p, q), 1, 0)
		end
		head.rig:turn("Jaw", -14 - 18 * math.abs(math.sin(a * 20)), 0, 0)
		t1.move(p)
		t2.move(p + UP * s0 * 0.12)
		if o.drip then
			-- it burns (or drips) along its whole length
			for _ = 1, 2 do
				if math.random() < dt * 40 then
					Fx.Burst(path(math.max(0, a - rnd(0, 0.24))), o.drip)
				end
			end
		end
	end, function()
		t1.kill()
		t2.kill()
	end)
end
U.Serpent = serpent

function F.flame_dragon(x)
	local L = 40
	serpent(x, 1.05, function(a)
		return x.ahead(2 + a * L, 4 + math.sin(a * 9) * 2.4 + 3 * math.sin(a * pi)) + x.right * math.sin(a * 11) * 5
	end, { size = 8.5, tint = x.c1, burn = true, drip = { tex = V.flame, c1 = x.c1, c2 = x.c2, size = 4.4, count = 3, speed = 12, life = 0.65, gravity = 22, dir = UP, spread = 60 } })
	for i = 0, 5 do
		x.at(0.2 + i * 0.14, function()
			scorch(x, x.ahead(5 + i * 6.4) + x.right * math.sin(i * 1.9) * 4, 6)
			x.shake(0.4)
		end)
	end
	x.at(1.05, function()
		local p = x.ahead(38)
		U.shock(x, p, 12, { flash = false, stop = 0, dust = SOOT, tex = V.flame, shake = 1.8 })
		U.FireColumn(x, p, 40, 14, 0.8)
		x.sound("ult_boom", 1.2, 0.45)
	end)
end

function F.inferno_tide(x)
	local w = x.tech.sweep
	-- tongues of fire shoulder to shoulder, leaping up again and again as the wall rolls on: dark red behind, bright in front
	local acc, turn = 1, 0
	Fx.Run(w.time, function(a, dt)
		acc += dt / 0.085
		if acc < 1 then
			return
		end
		acc -= 1
		turn += 1
		local n = x.low and 4 or 6
		for i = 1, n do
			local side = ((i - 0.5 + (turn % 2) * 0.5) / n - 0.5) * w.w * 2
			local p = x.ahead(4 + w.length * a) + x.right * side - UP * 0.8
			local h = rnd(17, 25)
			U.sprite(p + UP * h * 0.5, F_.flame, (i + turn) % 3 == 0 and x.c1 or x.hue, h * 0.9, h, rnd(0.42, 0.56), { wide = 0.78, hot = 0.7, bright = 2.3, z = (i + turn) % 3 == 0 and 1.5 or 0 })
			if i % 2 == turn % 2 then
				U.sprite(p + UP * h * 0.62 - x.dir * 2, F_.flame, x.c2:Lerp(rgb(90, 8, 10), 0.35), h * 1.2, h * 1.35, 0.6, { wide = 0.9, bright = 1.7, alpha = 0.1, z = -2 })
			end
			Fx.Burst(p + UP * 3, { tex = V.star, c1 = rgb(255, 230, 140), c2 = x.c2, size = 1.1, count = 2, speed = 34, life = 0.9, gravity = 12, dir = UP, spread = 50 })
		end
	end)
	for i = 1, 8 do
		x.at(w.time * i / 8, function()
			local p = x.ahead(w.length * i / 8)
			U.ground(p, V.crack, x.c1, 14, 26, 1.8, { hold = 0.6 })
			Fx.Burst(p + UP * 6, { tex = V.smoke, c1 = rgb(130, 56, 34), c2 = rgb(30, 22, 26), emit = 0, size = 6, grow = 1.6, endSize = 11, count = 4, speed = 12, life = 1, alpha = 0.5, gravity = 10 })
			x.shake(0.8)
			-- patches keep burning behind the wall
			U.rising(p, 11, 1.4, { tex = V.flame, c1 = x.c1, c2 = x.c2, rate = 9, size = 1.8, life = 0.6, speed = 5, gravity = 16 })
		end)
	end
	U.glow(x.ahead(24, 12), x.c2, 36, 1.6, w.time + 0.6)
end

-- Lightning ----------------------------------------------------------------------------------------------
local function crackle(where, r, seconds, x, rate)
	local acc = 0
	Fx.Run(seconds, function(_, dt)
		acc += dt * (rate or 26) * (x.low and 0.5 or 1)
		while acc >= 1 do
			acc -= 1
			local c = where()
			local d = Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1))
			d = d.Magnitude > 0.1 and d.Unit or UP
			local mid = c + d * r * 0.5 + Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)) * r * 0.2
			U.line(c, mid, 0.24, WHITE, 0.09)
			U.line(mid, c + d * r, 0.2, x.hue, 0.1)
		end
	end)
end

F.thunder_palm = {
	charge = function(x)
		crackle(x.hand, 3.6, x.tech.charge + 0.3, x, 44)
		U.sprite(function()
			return x.hand()
		end, V.glow, x.hue, 2, 9, x.tech.charge + 0.3, { hold = 0.9, alpha = 0.1, bright = 1.5 })
		U.orb(x.hand, function(a)
			return 0.5 + 1.5 * a
		end, x.tech.charge + 0.3, x.c1, x.c2, { tex = V.gleam })
		for i = 0, 5 do
			x.at(-x.tech.charge + i * x.tech.charge / 6, function()
				x.sound("thunder_palm", 1.5 + i * 0.08, 0.25)
				U.ground(x.origin, V.fissure, x.hue, 4, 9 + i, 0.16, {})
			end)
		end
	end,
	main = function(x)
		local t1, t2 = U.trail(WHITE, x.c1, 2.4, 0.35), U.trail(x.c1, x.c2, 5, 0.5)
		Fx.Run(0.24, function()
			t1.move(x.hand())
			t2.move(x.hrp.Position)
		end, function()
			t1.kill()
			t2.kill()
		end)
		x.at(0.16, function()
			local from, to = x.origin + UP * 3, x.ahead(x.tech.dash + 8, 3)
			-- one straight pierce of light, with forks crawling round it
			U.line(from - x.dir * 3, to + x.dir * 12, 1.5, x.hue, 0.34, { draw = 0.12, hold = 0.35 })
			for i = -1, 1 do
				Fx.Bolt(from + x.right * i * 1.5, to + x.dir * 5 + x.right * i * 4, x.c1, x.c2, 0.36, 1.2, 2.4)
			end
			Fx.Impact(to, 11, x.c1, x.c2, { tex = V.bolt, dust = rgb(170, 180, 210) })
			U.sprite(to, V.boltsheet, x.hue, 12, 26, 0.22, { rot = 90, wide = 0.5, bright = 2 })
			U.sprite(to, V.boltsheet, x.c1, 10, 20, 0.3, { rot = 20, wide = 0.4, bright = 2 })
			U.ground(x.ahead(x.tech.dash + 6), V.fissure, x.c1, 8, 17, 0.8, { hold = 0.4 })
			Fx.Burst(to, { tex = V.streak, c1 = WHITE, c2 = x.hue, size = 4, count = 12, speed = 140, life = 0.34, gravity = 0, drag = 6, dir = x.dir, spread = 16 })
			x.sound("crit", 1.2, 0.5)
			x.shake(1.2)
		end)
	end,
}

F.arc_chain = function(x)
	-- the arcs come from the server's jump order (TechArc); here only the release
	U.sprite(x.hand() + x.dir, V.glow, x.hue, 10, 4, 0.3, { bright = 1.6 })
	U.sprite(x.hand() + x.dir, V.gleam, x.c1, 5, 17, 0.2, { spin = 30, bright = 2, z = 0.6 })
	U.sprite(x.hand() + x.dir * 2, F_.arcs, x.hue, 12, 20, 0.42, { bright = 2.6, hot = 1, z = 1 })
	U.sprite(x.over(11), F_.strike, x.hue, 24, 24, 0.4, { wide = 0.6, bright = 2.8, hot = 1, z = -1 })
	U.ground(x.origin, STILL.shock, x.c1, 5, 22, 0.35, { res = 512, bright = 2.2 })
	crackle(x.hand, 5, 0.5, x, 46)
	x.shake(0.9)
end

F.storm_mantle = function(x)
	local c = x.origin
	U.ground(c, V.ring, x.hue, 4, 26, 0.45, {})
	U.ground(c, V.fissure, x.c2, 8, 18, 0.9, { hold = 0.4 })
	U.strike(c, 46, x.hue, 0.34, { wide = 1.4 })
	Fx.Impact(x.hrp.Position, 9, x.c1, x.c2, { tex = V.bolt, dust = rgb(170, 180, 210) })
	crackle(function()
		return x.hrp.Position
	end, 5, 0.8, x, 60)
	Fx.Burst(x.hrp.Position, { tex = V.bolt, c1 = WHITE, c2 = x.c2, size = 1.8, count = 18, speed = 34, life = 0.45, gravity = 0 })
	x.shake(1.1)
	-- short bolts hug the body for as long as the mantle lasts
	local acc = 0
	Fx.Run(x.tech.buff.seconds, function(_, dt)
		if x.player and x.player:GetAttribute("BuffStorm") and x.hrp.Parent then
			acc += dt * (x.low and 5 or 12)
			while acc >= 1 do
				acc -= 1
				local p = x.hrp.Position + Vector3.new(rnd(-1.6, 1.6), rnd(-2.6, 2.6), rnd(-1.6, 1.6))
				U.Arc(p, p + Vector3.new(rnd(-2, 2), rnd(-1, 2.4), rnd(-2, 2)), x.c1, x.c2, 0.12)
			end
		end
	end)
end

F.heaven_bolt = {
	charge = function(x)
		local sky = x.center + UP * 42
		for i = 1, x.low and 4 or 8 do
			U.sprite(polar(sky, i * 2.4, 4 + (i % 3) * 8, rnd(-3, 3)), V.cloud, rgb(48, 50, 98), 14, 34, x.tech.charge + 1.2, { alpha = 0.1, hold = 0.8, fadeIn = 0.2, bright = 0.8, linear = true, spin = 20 })
		end
		for i = 0, 5 do
			x.at(-x.tech.charge + 0.3 + i * 0.12, function()
				U.sprite(polar(sky, i * 2, 10), V.glow, x.hue, 18, 34, 0.14, { alpha = 0.2, bright = 1.6 })
				U.Arc(polar(sky, i, 8), polar(sky, i + 2, 12), x.c1, x.c2, 0.16)
			end)
		end
		U.ground(x.center, V.seal, x.hue, 14, 42, x.tech.charge + 0.2, { spin = 220, hold = 0.85, res = 512, alpha = 0.1, bright = 1.6 })
		-- the way down is already marked
		U.beam(x.center, 50, 9, x.tech.charge + 0.1, x.hue, { from = 0.9, alpha = 0.6, hold = 0.95 })
		U.gather(x.center + UP * 2, 20, x.tech.charge * 0.9, { c1 = x.c1, c2 = x.c2, rate = 26, width = 0.2 })
		U.glow(x.center + UP * 14, x.c2, 36, 1.6, x.tech.charge + 0.5)
	end,
	main = function(x)
		local c = x.center
		-- the beast: a head with a body of forked light, straight out of the clouds
		serpent(x, 0.12, function(a)
			return c + UP * (44 - 42 * a) + x.right * math.sin(a * 8) * 3
		end, { size = 13, tint = x.hue:Lerp(INK, 0.2), scale = V.bolt, linger = 0.7 })
		x.at(0.1, function()
			U.shock(x, c, 21, { flash = false, stop = 0.08, tex = V.bolt, dust = rgb(200, 206, 236), shake = 3 })
			U.strike(c, 62, x.hue, 0.42, { wide = 2.6 })
			-- where the beast came down the air stays torn: a bright thread in a dark sleeve
			U.beam(c, 62, 26, 0.6, INK, { from = 1, alpha = 0.35, hold = 0.3, bright = 1, z = -3 })
			U.beam(c, 62, 15, 0.5, x.hue, { from = 1, hold = 0.25, bright = 1.5 })
			U.beam(c, 62, 5, 0.34, WHITE, { from = 1, hold = 0.3, bright = 1.8, z = 1 })
			for i = 1, 7 do
				x.at(0.1 + i * 0.045, function()
					local p = polar(c, i / 7 * pi * 2, rnd(11, 20))
					U.strike(p, 40, i % 2 == 0 and x.hue:Lerp(x.c1, 0.35) or x.hue, 0.28)
				end)
			end
			x.sound("ult_thunder", 0.95, 0.7)
		end)
		x.at(0.5, function()
			U.ground(c, V.ring, x.hue, 16, 52, 0.45, { res = 512 })
			for i = 1, 6 do
				U.Arc(c + UP, polar(c, i / 6 * pi * 2, 22, 1), x.c1, x.c2, 0.3)
			end
			x.shake(1)
		end)
	end,
}

return F
