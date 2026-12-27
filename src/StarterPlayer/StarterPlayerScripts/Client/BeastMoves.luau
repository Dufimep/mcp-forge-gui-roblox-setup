-- StarterPlayer.StarterPlayerScripts.Client.BeastMoves (ModuleScript)
-- The three moves of each Spirit Beast, drawn to the shapes and times of Shared.Moves.Beasts.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Moves = require(ReplicatedStorage.Shared.Moves)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local StrikeFx = require(script.Parent.StrikeFx)
local K = StrikeFx.Brush
local V, INK, WHITE, UP, rnd, polar = U.V, U.INK, U.WHITE, U.UP, U.rnd, U.polar
local rgb, pi, rad = Color3.fromRGB, math.pi, math.rad

local BeastMoves = {}
local M = {} -- [beast] = { M1 = fn(s), E = fn(s), Q = fn(s) }

-- everything a hit does, at its own time
local function each(s, fn, lead)
	for i, x in ipairs(s.hits) do
		Fx.After(math.max(0, x.t - (lead or 0)), function()
			fn(i, x)
		end)
	end
end
local function ring(s, c, r, n, fn, off)
	for i = 1, n do
		fn(polar(c, (i + (off or 0)) / n * pi * 2, r), i)
	end
end
local function wall(p, dir, tex, color, a0, a1, life, o)
	Fx.Flat(CFrame.lookAt(p, p + dir) * CFrame.Angles(pi / 2, 0, 0), tex, color, a0, a1, life, o or { bright = 1.8 })
end
local function breath(s, i, spread, tex, c1, c2)
	local from = s.mouth()
	local len = K.reach(s, i)
	for _ = 1, s.low and 2 or 4 do
		local d = CFrame.Angles(0, rad(rnd(-spread, spread)), 0) * s.dir
		local to = s.o + d * len + UP * 3
		U.line(from, to, rnd(1, 2.2), rnd(0, 1) > 0.5 and c1 or c2, 0.26, { draw = 0.35 })
		Fx.Burst(from + d * 6, { tex = tex, c1 = c1, c2 = c2, size = 3.4, grow = 1.6, endSize = 6, count = 3, speed = len * 2.2, life = 0.5, dir = to - from, spread = spread * 0.5, drag = 2 })
		Fx.Burst(from + d * 6, { tex = V.smoke, c1 = WHITE, c2 = c1, emit = 0.4, size = 4, grow = 1.8, endSize = 9, count = 1, speed = len * 1.9, life = 0.6, alpha = 0.45, dir = to - from, spread = spread * 0.5, drag = 2 })
	end
	wall(from + s.dir * 5, s.dir, V.ring, s.hue, 3, 16, 0.3)
end

M.fox = {
	M1 = function(s) -- three tails, one after another
		each(s, function(i)
			K.cut(s, ({ -18, 172, 6 })[i], { size = 46, front = 3, life = 0.32, up = i * 1.5 - 2 })
			for j = -3, 3 do
				local d = CFrame.Angles(0, rad(j * 13), 0) * s.dir
				Fx.Burst(s.o + d * 20 + UP * 4, { tex = V.flame, c1 = s.c1, c2 = s.c2, size = 3.6, count = 2, speed = 20, life = 0.5, gravity = 20, dir = d + UP * 0.6, spread = 30 })
			end
		end)
	end,
	E = function(s) -- the fire is called in, and sent back
		U.ground(s.o, V.vortex, s.hue, 62, 20, 0.7, { spin = 500, hold = 0.6, res = 512 })
		U.gather(s.o + UP * 6, 28, 0.6, { c1 = s.c1, c2 = s.c2, rate = 90, width = 0.3 })
		Fx.After(0.72, function()
			K.slam(s, s.o, 24, { shake = 1.8 })
			U.ground(s.o, V.ring, s.hue, 16, 64, 0.5, { res = 512 })
			ring(s, s.o, 18, 6, function(p)
				K.flames(s, p, 9)
			end)
			Fx.After(0.09, function()
				ring(s, s.o, 27, s.low and 6 or 10, function(p)
					K.flames(s, p, 7)
				end, 0.5)
			end)
		end)
	end,
	Q = function(s) -- a storm of foxfire
		for i = 1, s.low and 7 or 13 do
			Fx.After(0.62 + i * 0.035, function()
				local d = CFrame.Angles(0, rad(((i * 37) % 27) - 13), 0) * s.dir
				K.shot(s, s.mouth(), s.o + d * rnd(34, 54) + UP * 2, 0.24, { tex = V.flame, size = 4, trail = 1.8, c = i % 2 == 0 and s.c1 or s.hue, arc = 3, done = function(p)
					K.flames(s, p - UP * 2, 6)
				end })
			end)
		end
		each(s, function()
			s.shake(0.7)
			wall(s.mouth(), s.dir, V.ring, s.hue, 4, 20, 0.3)
		end)
	end,
}

M.wolf = {
	M1 = function(s) -- a bite at the speed of a spark
		Fx.After(0.1, function()
			K.thrust(s, 30, 0, { wide = 11, up = 3 })
			for side = -1, 1, 2 do
				Fx.Bolt(s.o + s.right * side * 5 + UP * 7, s.o + s.dir * 29 + UP * 4, s.c1, s.hue, 0.3, 1.3, 2.4)
			end
			local p = s.o + s.dir * 24 + UP * 6
			for i = -1, 1, 2 do -- the jaws
				wall(p + UP * i * 5, s.dir, V.claw, s.c1:Lerp(s.hue, 0.4), 10, 17, 0.26)
			end
			s.shake(0.7)
		end)
	end,
	E = function(s) -- the howl brings the storm down
		for i = 0, 2 do
			Fx.After(0.25 + i * 0.12, function()
				U.sphere(s.o + UP * 9, 5, 56 - i * 8, 0.45, i == 1 and s.c1 or s.hue, { mat = U.FIELD, t0 = 0.3 })
			end)
		end
		U.sprite(s.o + UP * 38, V.cloud, rgb(60, 66, 110), 40, 70, 1.3, { hold = 0.6, bright = 1, alpha = 0.3 })
		each(s, function(i)
			local a = math.atan2(s.dir.Z, s.dir.X) + ((i * 1.7) % 3.4) - 1.7
			local p = polar(s.o, a, 12 + (i * 7) % 18)
			U.strike(p, 44, s.hue, 0.32, { wide = 1.3 })
			s.shake(0.8)
			if not s.low then
				Fx.Element.bolt(polar(s.o, a + 1.1, 25), 6, s.c1, s.hue)
			end
		end)
	end,
}

M.bear = {
	M1 = function(s) -- a paw the size of a cart
		Fx.After(0.2, function()
			local p = K.spot(s)
			wall(p + UP * 7, s.dir, V.claw, s.c1:Lerp(s.hue, 0.5), 16, 25, 0.32)
			K.slam(s, p, 15, { shake = 1.1, dust = rgb(224, 240, 250) })
			ring(s, p, 11, s.low and 4 or 7, function(q)
				K.ice(s, q, rnd(5, 8))
			end)
		end)
	end,
	E = function(s) -- a blizzard, straight from the lungs
		each(s, function(i)
			breath(s, i, 20, V.snow, s.c1, s.hue)
			s.shake(0.5)
			for _ = 1, 2 do
				local d = CFrame.Angles(0, rad(rnd(-19, 19)), 0) * s.dir
				K.ice(s, s.o + d * (8 + i * 9), 8 + i * 1.5)
			end
		end)
	end,
	Q = function(s) -- the mountain comes along
		U.ground(s.o + s.dir * 30, V.snow, s.c1, 20, 60, 1.2, { hold = 0.6, res = 512, alpha = 0.3 })
		each(s, function(i)
			local p, r = K.spot(s, i), K.reach(s, i)
			K.slam(s, p, r * 0.8, { shake = 1, dust = rgb(228, 242, 252), crack = V.snow })
			for j = -1, 1 do
				K.ice(s, p + s.right * j * r * 0.6, (j == 0 and 15 or 10) + i)
			end
			Fx.Burst(p + UP * 3, { tex = V.smoke, c1 = WHITE, c2 = s.c1, emit = 0.3, size = 6, grow = 1.7, endSize = 13, count = s.low and 3 or 6, speed = 34, life = 0.9, alpha = 0.3, dir = s.dir + UP * 0.5, spread = 50 })
		end)
	end,
}

M.tortoise = {
	M1 = function(s) -- both feet, and the reef answers
		Fx.After(0.2, function()
			K.slam(s, s.o, 22, { shake = 1.2, crack = V.fissure })
			ring(s, s.o, 17, s.low and 4 or 6, function(p)
				K.geyser(s, p, 17, 7)
			end)
		end)
	end,
	E = function(s) -- three waves through the ground itself
		each(s, function(i)
			local r = K.reach(s, i)
			U.ground(s.o, V.ripple, i % 2 == 0 and s.c1 or s.hue, r * 0.6, r * 2.2, 0.6, { res = 512, alpha = 0.1 })
			U.ground(s.o, V.ring, s.hue, r * 0.8, r * 2, 0.45, { res = 512 })
			ring(s, s.o, r * 0.85, s.low and 5 or 8, function(p, j)
				if j % 2 == 0 then
					K.rock(s, p, 7)
				else
					K.geyser(s, p, 13, 6)
				end
			end, i * 0.3)
			s.shake(1.4)
		end)
	end,
	Q = function(s) -- the deep, marching
		each(s, function(i)
			local p = K.spot(s, i) + s.right * (i % 2 == 0 and 4 or -4)
			K.geyser(s, p, 34 + i * 3, 14)
			K.slam(s, p, 11, { shake = 0.8, flash = 0.6 })
			U.beam(p, 40, 7, 0.6, WHITE, { from = 0.2, alpha = 0.35, z = 1 })
		end)
	end,
}

M.qilin = {
	M1 = function(s) -- the horn, from low to high
		Fx.After(0.14, function()
			K.cut(s, 70, { size = 48, up = 5, front = 5, life = 0.32, spin = -100 })
			local p = K.spot(s)
			U.sprite(p + UP * 10, V.gleam, s.c1, 6, 24, 0.24, { bright = 2.2, z = 2 })
			Fx.Bolt(p, p + UP * 26, s.c1, s.hue, 0.3, 1.4, 3)
			K.spray(s, p + UP * 4, 12, 46)
			s.shake(0.8)
		end)
	end,
	E = function(s) -- four strides, four thunderclaps
		local ribbon = U.trail(s.c1, s.c2, 7, 0.4)
		Fx.Run(0.62, function(a)
			ribbon.move(s.o + s.dir * a * 54 + UP * (5 + math.abs(math.sin(a * 12)) * 5))
		end, ribbon.kill)
		each(s, function(i)
			local p = K.spot(s, i) + s.right * (i % 2 == 0 and 4 or -4)
			K.slam(s, p, 12, { shake = 1 })
			Fx.Element.bolt(p, 8, s.c1, s.hue)
			U.ground(p, V.fissure, s.hue, 12, 24, 1, { hold = 0.4, cool = INK })
		end)
	end,
	Q = function(s) -- the sky lowers its own horn
		local p = K.spot(s)
		U.ground(p, V.seal, s.hue, 20, 50, 1.3, { spin = 200, hold = 0.8, res = 512, alpha = 0.1 })
		U.ground(p, V.ring, s.c1, 60, 12, 1.1, { hold = 0.8, res = 512 })
		U.sprite(p + UP * 46, V.cloud, rgb(84, 74, 130), 40, 76, 1.6, { hold = 0.7, bright = 1, alpha = 0.25 })
		for i = 1, 4 do
			Fx.After(0.3 + i * 0.16, function()
				U.Arc(p + UP * 46, polar(p, i * 1.7, 18), s.c1, s.hue, 0.24)
			end)
		end
		Fx.After(1.15, function()
			U.strike(p, 60, s.hue, 0.5, { wide = 3.4 })
			U.beam(p, 80, 26, 0.7, s.hue, { from = 0.4, hold = 0.3 })
			U.shock(s.x, p, 22, { shake = 3.2, stop = 0.08, flash = false })
		end)
	end,
}

M.dragon = {
	M1 = function(s) -- two claws of wind that keep going
		each(s, function(i)
			K.cut(s, i == 1 and 40 or 140, { tex = V.crescent, size = 36, from = 0.8, travel = 26, life = 0.4, spin = 0, up = 3, front = 6 })
			K.spray(s, s.o + s.dir * 14 + UP * 5, 9, 40, { dir = s.dir, spread = 50 })
			s.shake(0.5)
		end)
	end,
	E = function(s) -- a cyclone with a dragon in it
		K.whirl(s, s.o, 27, 30, 0.95)
		each(s, function(i)
			U.ground(s.o, V.ripple, i % 2 == 0 and s.c1 or s.hue, 60, 24, 0.4, { alpha = 0.35, res = 512 })
			ring(s, s.o, 24, 4, function(p)
				K.spray(s, p + UP * 3, 4, 30, { gravity = 30, size = 2 })
			end, i * 0.2)
			s.shake(0.6)
		end)
		local ribbon = U.trail(s.c1, s.hue, 8, 0.45)
		Fx.Run(0.95, function(a)
			ribbon.move(polar(s.o, a * 15, 22 - a * 8, 2 + a * 32))
		end, ribbon.kill)
	end,
	Q = function(s) -- breath: one long line of jade light
		U.gather(s.mouth(), 18, 0.5, { c1 = s.c1, c2 = s.c2, rate = 100, width = 0.35 })
		Fx.After(0.52, function()
			local far = s.o + s.dir * 62 + UP * 5
			local from = s.mouth()
			local time = 0.78
			U.line(from, far, 5.5, s.hue, time, { draw = 0.14, hold = 0.7 })
			U.line(from, far, 2.4, s.c1, time, { draw = 0.14, hold = 0.7 })
			for i = 1, s.low and 5 or 10 do
				Fx.After(i * 0.065, function()
					local p = from:Lerp(far, (i % 5) / 5 + 0.12)
					wall(p, s.dir, V.ring, i % 2 == 0 and s.c1 or s.hue, 5, 19, 0.32)
					local g = Fx.Ground(p)
					Fx.Burst(g + UP, { tex = V.smoke, c1 = WHITE, c2 = s.c1, emit = 0.3, size = 4, grow = 1.6, endSize = 8, count = 2, speed = 22, life = 0.6, alpha = 0.4 })
					K.spray(s, p, 4, 40, { size = 1.8 })
					s.shake(0.6)
				end)
			end
			Fx.After(0.12, function()
				K.slam(s, s.o + s.dir * 58, 15, { shake = 1.6 })
				U.ground(s.o + s.dir * 32, V.fissure, s.hue, 30, 56, 1.4, { hold = 0.5, res = 512, cool = INK })
			end)
		end)
	end,
}

M.phoenix = {
	M1 = function(s) -- both wings close on what stands in front
		Fx.After(0.12, function()
			K.cut(s, -20, { tex = V.crescent, size = 52, front = 2, up = 2, spin = -90, life = 0.36 })
			K.cut(s, 200, { tex = V.crescent, size = 52, front = 2, up = 2, spin = -90, life = 0.36, echo = false })
			for j = -4, 4 do
				local d = CFrame.Angles(0, rad(j * 14), 0) * s.dir
				Fx.Burst(s.o + d * 16 + UP * 5, { tex = j % 2 == 0 and V.flame or V.shard, c1 = s.c1, c2 = s.c2, size = 3.2, count = 2, speed = 44, life = 0.5, gravity = 10, dir = d, spread = 14 })
			end
			s.shake(0.8)
		end)
	end,
	E = function(s) -- it dies for an instant, and does not
		U.sprite(s.o + UP * 9, V.glow, s.c1, 40, 6, 0.36, { bright = 1.6, hold = 0.8 })
		each(s, function(i)
			local r = K.reach(s, i)
			K.slam(s, s.o, r * 0.7, { shake = 1.6, crack = i == 1 and V.burst or V.fissure })
			U.ground(s.o, V.ring, s.hue, r, r * 2.1, 0.5, { res = 512 })
			ring(s, s.o, r * 0.85, s.low and 6 or 10, function(p)
				K.flames(s, p, 6 + i * 2)
			end, i * 0.5)
			U.beam(s.o, 60, i * 12, 0.6, i == 1 and s.c1 or s.hue, { from = 0.3, alpha = 0.2 })
		end)
		U.rising(s.o, 20, 0.9, { tex = V.shard, c1 = s.c1, c2 = s.c2, rate = 30, size = 2.4, speed = 18, life = 1 })
	end,
	Q = function(s) -- a second sun, for a moment
		local p, r = K.spot(s), K.reach(s)
		local high = 38
		local function where(a)
			local t = a * 1.05
			local k = math.clamp((t - 0.78) / 0.27, 0, 1)
			return p + UP * (high * (1 - k * k) + 5)
		end
		U.ground(p, V.glow, INK, 14, r * 2.4, 1.05, { hold = 0.85, alpha = 0.2, bright = 1, res = 512 })
		U.ground(p, V.rays, s.hue, 20, r * 1.9, 1.05, { hold = 0.8, spin = 60, alpha = 0.3, res = 512 })
		U.orb(where, function(a)
			return 2 + 13 * math.min(1, a * 1.3)
		end, 1.05, s.c1, s.c2, { tex = V.disk })
		U.gather(p + UP * high, 24, 0.7, { c1 = s.c1, c2 = s.c2, rate = 90, width = 0.4 })
		Fx.After(1.05, function()
			U.shock(s.x, p, 25, { shake = 3.4, stop = 0.08, flash = false })
			ring(s, p, 14, 6, function(q)
				K.flames(s, q, 13)
			end)
		end)
		Fx.After(1.4, function()
			ring(s, p, 22, s.low and 6 or 11, function(q)
				K.flames(s, q, 8)
			end)
			U.ground(p, V.ring, s.hue, 26, 62, 0.5, { res = 512 })
			s.shake(1.2)
		end)
	end,
}

local NIGHT = rgb(26, 6, 48)
M.serpent = {
	M1 = function(s) -- it bites twice, in two places
		each(s, function(i)
			local p = K.spot(s, i) + UP * 5
			for j = -1, 1, 2 do
				wall(p + UP * j * 5, s.dir, V.crescent, j > 0 and s.c1 or s.hue, 19, 13, 0.26, { bright = 1.7, spin = j * 40 })
			end
			U.sprite(p, V.glow, INK, 4, 15, 0.3, { bright = 1, alpha = 0.1, hold = 0.4 })
			U.sprite(p, V.vortex, s.c1:Lerp(s.c2, 0.3), 15, 5, 0.3, { spin = 200, bright = 1.8, z = 1 })
			K.spray(s, p, 9, 40)
			s.shake(0.6)
		end, 0.04)
	end,
	E = function(s) -- a mist with nothing in it
		local p, r = K.spot(s), K.reach(s)
		U.ground(p, V.vortex, rgb(110, 62, 196), r * 2.3, r * 1.5, 0.95, { spin = 620, hold = 0.65, res = 512 })
		U.ground(p, V.glow, INK, r, r * 2.2, 0.95, { hold = 0.7, bright = 1, alpha = 0.1, res = 512 })
		each(s, function(i)
			for j = 1, s.low and 3 or 6 do
				local q = polar(p, j / 6 * pi * 2 + i, r * rnd(0.3, 0.9), rnd(1, 5))
				Fx.Burst(q, { tex = V.smoke, c1 = rgb(96, 56, 160), c2 = INK, emit = 0, bright = 1, size = 5, grow = 1.7, endSize = 10, count = 2, speed = 14, life = 0.8, alpha = 0.3, dir = p - q, spread = 20 })
			end
			U.gather(p + UP * 4, r, 0.16, { c1 = s.c1, c2 = s.c2, rate = 60 })
			s.shake(0.35)
		end)
	end,
	Q = function(s) -- a hole in the world
		local p, r = K.spot(s), K.reach(s)
		local c = p + UP * 12
		K.shot(s, s.mouth(), c, 0.5, { tex = V.vortex, size = 5, spin = 900, trail = 3 })
		Fx.After(0.5, function()
			U.sprite(c, V.glow, INK, 6, 26, 1, { hold = 0.94, bright = 1, z = 1, alpha = 0 })
			U.sprite(c, V.disk, s.c1:Lerp(s.hue, 0.4), 12, 38, 1, { hold = 0.92, spin = 700, bright = 1.9, z = 1.5 })
			U.sprite(c, V.vortex, rgb(140, 86, 240), 20, 58, 1, { hold = 0.9, spin = -500, bright = 1.4, alpha = 0.2 })
			U.gather(c, 34, 0.9, { c1 = s.c1, c2 = s.c2, rate = 120, width = 0.4 })
			U.ground(p, V.vortex, rgb(110, 62, 196), r * 2.6, r * 0.8, 1, { spin = 800, hold = 0.85, res = 512 })
		end)
		Fx.After(1.5, function()
			U.shock(s.x, p, 24, { shake = 3.4, stop = 0.1, flash = false, c1 = s.c1, c2 = NIGHT })
			U.sphere(c, 6, 60, 0.5, s.c1, { mat = U.FIELD, t0 = 0.1 })
		end)
	end,
}

M.baku = {
	M1 = function(s) -- the trunk goes all the way round
		Fx.After(0.12, function()
			K.cut(s, 5, { size = 50, spin = -360, travel = 0, front = 0, up = 2, life = 0.42 })
			U.ground(s.o, V.disk, s.hue, 24, 50, 0.4, { spin = -200, alpha = 0.35, res = 512 })
			ring(s, s.o, 20, s.low and 4 or 7, function(p)
				K.spray(s, p + UP * 4, 3, 20, { size = 2 })
			end)
			s.shake(0.7)
		end)
	end,
	E = function(s) -- a lullaby in three rings
		each(s, function(i)
			local r = K.reach(s, i)
			U.sphere(s.o + UP * 8, 6, r * 1.9, 0.75, i % 2 == 0 and s.c1 or s.hue, { mat = U.FIELD, t0 = 0.3 })
			U.ground(s.o, V.ripple, i % 2 == 0 and s.hue or s.c1, r * 0.5, r * 2.1, 0.8, { res = 512, alpha = 0.15 })
			ring(s, s.o, r * 0.7, 5, function(p)
				U.sprite(p + UP * rnd(4, 9), i % 2 == 0 and V.crescent or V.star, s.c1, 1, 5, 0.8, { spin = 60, hold = 0.4, bright = 1.6 })
			end, i * 0.3)
			s.shake(0.8)
		end)
	end,
	Q = function(s) -- three bad dreams
		local p, r = K.spot(s), K.reach(s)
		U.ground(p, V.disk, s.hue, 20, r * 2, 1.5, { spin = -160, hold = 0.75, res = 512, alpha = 0.2 })
		U.sprite(p + UP * 40, V.crescent, s.c1, 14, 26, 1.4, { hold = 0.8, bright = 1.6, spin = 30 })
		each(s, function(i)
			local q = polar(p, i * 2.1, 9)
			Fx.Element.star(q, 13, s.c1, s.hue)
			Fx.After(0.3, function()
				K.slam(s, q, 16, { shake = 1.6, dust = rgb(226, 196, 226) })
				U.beam(q, 40, 13, 0.6, i % 2 == 0 and s.c1 or s.hue, { from = 0.3 })
			end)
		end, 0.3)
	end,
}

local BOW = { rgb(255, 92, 120), rgb(255, 170, 70), rgb(255, 236, 110), rgb(110, 255, 150), rgb(90, 220, 255), rgb(120, 130, 255), rgb(226, 110, 255) }

M.tiger = {
	M1 = function(s) -- three claws of fire, left, right and through
		each(s, function(i)
			local p = K.at(s, 13, (i - 2) * 3, 4)
			Fx.Sweep(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0) * CFrame.Angles(0, (i - 2) * 0.7, 0), V.claw, s.def, 20, 36, 0.32, { travel = 0 })
			K.cut(s, ({ -22, 202, 90 })[i], { size = 48, front = 3, life = 0.3 })
			for j = -2, 2 do
				local d = CFrame.Angles(0, rad(j * 15), 0) * s.dir
				Fx.Burst(s.o + d * 18 + UP * 4, { tex = V.flame, c1 = s.c1, c2 = s.c2, size = 3.2, count = 2, speed = 26, life = 0.5, gravity = 18, dir = d + UP * 0.4, spread = 26 })
			end
			s.shake(0.55)
		end)
	end,
	E = function(s) -- a king is heard before he is seen
		each(s, function(i)
			local from = s.mouth()
			for k = 1, 4 do
				Fx.After(k * 0.05, function()
					wall(from + s.dir * (k * 8) - UP * k, s.dir, k % 2 == 0 and V.ring or V.ripple, k % 2 == 0 and s.c1 or s.hue, 8, 22 + k * 9, 0.42)
				end)
			end
			U.ground(s.o + s.dir * 18, V.fissure, s.hue, 20, 46, 0.9, { hold = 0.4, res = 512, cool = INK })
			if i == 2 then
				for j = -3, 3 do
					local d = CFrame.Angles(0, rad(j * 14), 0) * s.dir
					for k = 1, 3 do
						Fx.After(k * 0.05, function()
							K.flames(s, s.o + d * (8 + k * 9), 5 + k)
						end)
					end
				end
			end
			s.shake(1.1)
		end)
	end,
	Q = function(s) -- a hunt through burning grass
		each(s, function(i)
			local p = K.spot(s, i)
			local side = s.right * (i % 2 == 0 and 5 or -5)
			K.slam(s, p + side, 11, { shake = 0.9, flash = 0.6 })
			K.flames(s, p + side * 1.6, 9)
			K.flames(s, p - side * 1.2, 7)
			local c = p + side + UP * 5
			Fx.Sweep(CFrame.lookAt(c, c + s.dir) * CFrame.Angles(pi / 2, 0, 0), V.claw, s.def, 14, 28, 0.3, { travel = 0 })
		end)
		local ribbon = U.trail(s.c1, s.c2, 7, 0.45)
		Fx.After(0.24, function()
			Fx.Run(0.7, function(a)
				ribbon.move(s.o + s.dir * (6 + a * 60) + s.right * math.sin(a * 18) * 6 + UP * (4 + math.abs(math.sin(a * 12)) * 5))
			end, ribbon.kill)
		end)
	end,
}

M.starroc = {
	M1 = function(s) -- feathers with a star on each
		each(s, function(i)
			K.cut(s, i == 1 and -16 or 196, { tex = V.crescent, size = 54, front = 3, up = 2, spin = -80, life = 0.36 })
			for j = -4, 4 do
				local d = CFrame.Angles(0, rad(j * 12), 0) * s.dir
				U.line(s.o + d * 8 + UP * 5, s.o + d * 27 + UP * 3, 0.5, j % 2 == 0 and s.c1 or s.hue, 0.3, { draw = 0.35, hold = 0.35 })
				U.sprite(s.o + d * 27 + UP * 3, V.star, s.c1, 1.5, 6, 0.36, { spin = 80, bright = 1.8 })
			end
			s.shake(0.6)
		end)
	end,
	E = function(s) -- the whole sky turns round it
		each(s, function(i)
			local r = K.reach(s, i)
			Fx.Flat(CFrame.new(s.o + UP * (3 + i * 4)) * CFrame.Angles(rnd(-0.1, 0.1), i, rnd(-0.1, 0.1)), i % 2 == 0 and V.crescent or V.disk, i % 2 == 0 and s.c1 or s.hue, r * 0.9, r * 1.9, 0.6, { spin = -520, hold = 0.4, res = 512, alpha = 0.15 })
			ring(s, s.o, r * 0.8, s.low and 4 or 7, function(p)
				U.sprite(p + UP * rnd(3, 14), V.gleam, s.c1, 2, 8, 0.45, { spin = 40, bright = 1.8 })
			end, i * 0.4)
			U.ground(s.o, V.ring, s.hue, r * 0.7, r * 2, 0.45, { res = 512 })
			s.shake(0.6)
		end)
	end,
	Q = function(s) -- a constellation, let go
		local p = K.spot(s, 2)
		local sky, last = {}, nil
		for i = 1, 7 do
			sky[i] = p + s.right * ((i % 3 - 1) * 14 + rnd(-3, 3)) + s.dir * (i * 7 - 28) + UP * (34 + (i % 2) * 7)
			Fx.After(0.1 + i * 0.07, function()
				U.sprite(sky[i], V.star, s.c1, 3, 10, 1.4 - i * 0.07, { spin = 30, hold = 0.9, bright = 2 })
				if last then
					U.line(last, sky[i], 0.35, s.hue, 0.8, { draw = 0.3, hold = 0.7 })
				end
				last = sky[i]
			end)
		end
		each(s, function(i)
			local g = K.spot(s, i) + s.right * (i % 3 - 1) * 7
			U.line(sky[i], g, 1.2, i % 2 == 0 and s.c1 or s.hue, 0.26, { draw = 0.6, hold = 0.6 })
			Fx.After(0.1, function()
				K.slam(s, g, 14, { shake = 1.1, crack = V.star })
				U.beam(g, 36, 9, 0.5, s.hue, { from = 0.3 })
			end)
		end, 0.1)
	end,
}

M.prismdrake = {
	M1 = function(s) -- a claw of glass, and the light behind it
		each(s, function(i)
			if i == 1 then
				local p = K.at(s, 14, 0, 5)
				Fx.Sweep(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0), V.claw, s.def, 24, 42, 0.34, { travel = 0 })
				K.slam(s, K.spot(s, 1), 12, { shake = 0.7, crack = V.shatter })
			else
				for j = 1, 7 do
					local off = s.right * (j - 4) * 1.6
					U.line(s.o + off * 0.4 + UP * 4, s.o + s.dir * K.reach(s, 2) + off + UP * 2.4, 0.7, BOW[j], 0.34, { draw = 0.3, hold = 0.4 })
				end
				s.shake(0.6)
			end
		end)
	end,
	E = function(s) -- a cave of crystal grows, and shatters
		each(s, function(i)
			local r = K.reach(s, i)
			K.slam(s, s.o, r * 0.6, { shake = 1.5, crack = V.shatter })
			ring(s, s.o, r * 0.75, s.low and 6 or 12, function(p, j)
				Fx.Element.spike(p, 7 + i * 4 + j % 3 * 2, s.c1, BOW[j % 7 + 1], Enum.Material.Neon)
			end, i * 0.5)
			U.ground(s.o, V.ring, BOW[i * 3], r, r * 2.1, 0.5, { res = 512 })
		end)
	end,
	Q = function(s) -- seven breaths at once
		local from = s.mouth()
		U.gather(from + s.dir * 3, 20, 0.5, { c1 = s.c1, c2 = s.c2, rate = 100, width = 0.4 })
		Fx.After(0.5, function()
			U.sprite(s.mouth() + s.dir * 4, V.gleam, WHITE, 10, 26, 0.8, { hold = 0.8, spin = 60, bright = 2, z = 2 })
		end)
		each(s, function(i)
			local a0, len, off = s.mouth(), K.reach(s, i), s.right * (i - 4) * 2.4
			local to = s.o + s.dir * len + off + UP * 2
			U.line(a0, to, 2.6, BOW[i], 0.5, { draw = 0.2, hold = 0.5 })
			wall(a0:Lerp(to, 0.3 + (i % 3) * 0.2), s.dir, V.ring, BOW[i], 4, 20, 0.36)
			U.ground(to - s.dir * 8, V.shatter, BOW[i], 8, 24, 0.7, { hold = 0.3 })
			Fx.Element.spike(to - s.dir * rnd(6, 26), rnd(7, 12), s.c1, BOW[i], Enum.Material.Neon)
			s.shake(0.7)
		end)
	end,
}

local ELEMENT = { fox = "fire", wolf = "bolt", bear = "ice", tortoise = "wave", qilin = "bolt", dragon = "leaf", phoenix = "fire", serpent = "void", baku = "moon", tiger = "fire", starroc = "star", prismdrake = "ice" }

function BeastMoves.Scene(player, def, origin, dir, action, mouth)
	local move = Moves.Beasts[def.id][action]
	local s = K.scene(player, { id = def.id, c1 = def.c1, c2 = def.c2, fx = ELEMENT[def.id] }, origin, dir, 3, move.hits or {}, 1.7)
	s.hz, s.k, s.mouth = 1, 1, mouth
	s.x.c1, s.x.c2 = s.c1, s.c2
	s.x.hitStop = function(t)
		if s.mine then
			Fx.HitStop(t)
		end
	end
	return s
end

-- Returns false when the move has no picture of its own (the flying orb).
function BeastMoves.Play(s, action)
	local fn = M[s.def.id] and M[s.def.id][action]
	if not fn then
		return false
	end
	local ok, err = pcall(fn, s)
	if not ok then
		warn("[BeastMoves] " .. s.def.id .. " " .. action .. ":", err)
	end
	return true
end

-- What breaks out of the ground when the beast arrives.
function BeastMoves.Arrive(s)
	local id = s.def.id
	ring(s, s.o, 17, s.low and 4 or 7, function(p, i)
		Fx.After(i * 0.03, function()
			if id == "fox" or id == "phoenix" or id == "tiger" then
				K.flames(s, p, 9)
			elseif id == "wolf" or id == "qilin" then
				Fx.Element.bolt(p, 7, s.c1, s.hue)
			elseif id == "bear" then
				K.ice(s, p, 10)
			elseif id == "prismdrake" then
				Fx.Element.spike(p, 12, s.c1, BOW[i % 7 + 1], Enum.Material.Neon)
			elseif id == "tortoise" then
				K.geyser(s, p, 22, 8)
			elseif id == "dragon" then
				K.spray(s, p + UP * 2, 8, 34, { gravity = 24, size = 2 })
			elseif id == "serpent" then
				Fx.Element.orb(p, 6, s.c1, NIGHT, V.star, true)
			else
				Fx.Element.star(p, 7, s.c1, s.hue)
			end
		end)
	end)
	if id == "dragon" then
		K.whirl(s, s.o, 20, 26, 0.8)
	end
end

BeastMoves.Moves = M
return BeastMoves
