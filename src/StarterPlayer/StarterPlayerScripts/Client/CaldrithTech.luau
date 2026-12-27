-- StarterPlayer.StarterPlayerScripts.Client.CaldrithTech (ModuleScript)
-- The techniques of Caldrith's five evolutions. Timed to the hits in Shared.Caldrith; played by Tech like any other.
-- Everything here is black first: light is only what shows round the edge of it.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local C = require(script.Parent.CaldrithKit)
local V, F, STILL, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.UP, U.rnd, U.polar, U.span, U.smooth
local pi, rad = math.pi, math.rad
local INK = C.Ink
local T = {}

local function ringAcross(p, tex, color, from, to, life, dir, o)
	o = o or {}
	Fx.Flat(CFrame.lookAt(p, p + dir) * CFrame.Angles(pi / 2, 0, 0), tex, color, from, to, life, { still = o.still ~= false, res = 512, bright = o.bright or 2.2, hold = o.hold, travel = o.travel, alpha = o.alpha })
end
-- the breath before a blow: the dark is drawn to him
local function drink(x, n, r, seconds)
	local ink = INK[n]
	C.pool(x.origin, r, seconds + 0.35, ink, { from = 1.5, spin = 260 })
	U.gather(x.origin + UP * 3, r * 1.2, seconds * 0.9, { c1 = ink.core, c2 = ink.hue, rate = x.low and 20 or 46, width = 0.12 })
	for i = 1, x.low and 3 or 6 do
		Fx.After(i / 6 * seconds * 0.6, function()
			local q = polar(x.origin, i * 2.4, r * rnd(0.7, 1.1), 1)
			Fx.Burst(q, { tex = V.smoke, c1 = ink.smoke, c2 = K.BLACK, emit = 0, bright = 1, size = r * 0.2, grow = 1.3, endSize = r * 0.1, count = 2, speed = r * 1.6, life = 0.6, alpha = 0.05, drag = 1, dir = (x.origin + UP * 3 - q).Unit, spread = 8 })
		end)
	end
end
-- sword first, straight through
local function thrust(x, n, from, len)
	local ink = INK[n]
	local a = from + UP * 3.4
	local mid = a + x.dir * len * 0.5
	C.cut(CFrame.fromMatrix(mid, x.dir, UP), len * 1.25, ink, 0.46)
	U.line(a, a + x.dir * len, 0.8, ink.core, 0.26, { draw = 0.12, hold = 0.4 })
	for i = 1, 4 do
		Fx.After(i * 0.03, function()
			local q = a + x.dir * len * (0.12 + i * 0.2)
			ringAcross(q, STILL.shock, ink.hue, 3, 9 + i * 2.6, 0.34, x.dir, { bright = 2.4 })
			ringAcross(q - x.dir * 0.5, STILL.shock, K.BLACK, 2.6, 8 + i * 2.4, 0.4, x.dir, { bright = 1 })
		end)
	end
	C.mist(from + UP * 2, 3, 5, ink, { dir = -x.dir + UP * 0.2, speed = 26, spread = 28 })
end

-- 1. Kneeling Knight ------------------------------------------------------------------------------------------------------
T.cd_thrust = {
	charge = function(x)
		drink(x, 1, 7, x.tech.charge)
	end,
	main = function(x)
		thrust(x, 1, x.origin, 30)
		x.shake(0.5)
		x.at(0.24, function()
			C.slam(x, x.ahead(31), 10, INK[1], 1)
		end)
	end,
}

-- 2. Abyss-Bitten -----------------------------------------------------------------------------------------------------------
T.cd_undertow = {
	charge = function(x)
		drink(x, 2, 9, x.tech.charge)
	end,
	main = function(x)
		local ink = INK[2]
		thrust(x, 2, x.origin, 32)
		x.shake(0.6)
		-- the way he went opens, and what is under it comes up
		x.at(0.1, function()
			K.tear(CFrame.lookAt(x.ahead(17, 0.5), x.ahead(18, 0.5)) * CFrame.Angles(0, pi / 2, 0), 46, ink.hue, 1.1)
			U.ground(x.ahead(17), V.glow, K.BLACK, 34, 40, 1.3, { hold = 0.6, y = 0.24, bright = 1 })
		end)
		for i = 0, 3 do
			x.at(0.34 + i * 0.09, function()
				local p = x.ahead(8 + i * 8)
				C.fire(p + x.right * (i % 2 == 0 and 3 or -3), 15, 0.8, ink)
				C.jet(p + UP * 7, 14, 0.75, ink, { wide = 0.9, z = 1 })
				K.talons(p - x.right * (i % 2 == 0 and 4 or -4), 13, ink.hue, 0.8)
				U.ground(p, STILL.shock, ink.hue, 4, 24, 0.36, { still = true, res = 512, bright = 2.2 })
				C.drops(p + UP * 3, 1.2, 5, 60, ink)
				x.shake(0.5)
			end)
		end
	end,
}
T.cd_mire = {
	charge = function(x)
		local ink = INK[2]
		drink(x, 2, 11, x.tech.charge)
		-- what the point ploughs up
		for i = 0, 3 do
			x.at(-0.3 + i * 0.08, function()
				local p = x.ahead(-5 + i * 2.6) + x.right * (3.4 - i * 0.9)
				C.jet(p + UP * 1.6, 3.4 + i, 0.4, ink)
			end)
		end
	end,
	main = function(x)
		local ink = INK[2]
		local from, to = x.ahead(4, 5), x.center + UP * 1.5
		local high = math.max(8, (to - from).Magnitude * 0.26)
		local function way(k)
			return from:Lerp(to, k) + UP * high * 4 * k * (1 - k)
		end
		C.arc(CFrame.fromMatrix(x.ahead(4, 5), -x.dir, x.right), 22, 0.34, ink, { spin = 120 })
		-- a black gout with its own weather
		local life = 0.42
		U.sprite(function(a) return way(a) end, V.glow, ink.hue, 13, 13, life, { bright = 1.8, alpha = 0.2, hold = 0.95, z = -1.5 })
		U.sprite(function(a) return way(a) end, F.vortex, ink.hue, 10, 10, life, { bright = 2.6, hold = 0.95, spin = -700, z = 0 })
		U.sprite(function(a) return way(a) end, V.glow, K.BLACK, 8.6, 8.6, life, { bright = 1, hold = 0.95, z = 0.8 })
		local tail = U.trail(ink.hue, ink.smoke, 5, 0.3)
		Fx.Run(life, function(a)
			tail.move(way(a))
		end, tail.kill)
		for i = 1, 7 do
			x.at(i * 0.055, function()
				C.mist(way(i / 7.6), 2.2, 1, ink, { speed = 5, life = 0.7 })
			end)
		end
		x.at(0.42, function()
			C.slam(x, x.center, 14, ink, 2, { quiet = true })
			C.pool(x.center, 17, 1.25, ink, { from = 0.3, spin = -300, hold = 0.85 })
			x.shake(0.9)
		end)
		-- it holds on: hands of mud out of the pool
		for i = 0, 3 do
			x.at(0.66 + i * 0.16, function()
				for k = 0, x.low and 1 or 2 do
					K.talons(polar(x.center, i * 1.3 + k * 2.1, rnd(5, 13)), rnd(9, 13), ink.hue, 0.55)
				end
				U.ground(x.center, V.ripple, ink.hue, 10, 34, 0.5, { bright = 1.8, res = 512 })
				x.shake(0.25)
			end)
		end
		x.at(1.36, function()
			K.burst(x.center + UP * 13, 34, ink.hue, 0.5)
			C.slam(x, x.center, 18, ink, 2)
		end)
	end,
}

-- 3. Black Tide Knight -------------------------------------------------------------------------------------------------------
T.cd_falling = {
	charge = function(x)
		drink(x, 3, 9, x.tech.charge)
	end,
	main = function(x)
		local ink = INK[3]
		for i, t in ipairs({ 0.24, 0.74, 1.26 }) do
			local r = ({ 15, 17, 21 })[i]
			x.at(t - 0.13, function()
				local p = x.ahead(16, 7)
				C.arc(CFrame.fromMatrix(p, x.dir, x.dir:Cross(UP)), 24 + i * 4, 0.34, ink, { spin = -150, travel = 1 })
			end)
			x.at(t, function()
				local p = x.ahead(16)
				C.slam(x, p, r * 0.9, ink, i == 3 and 3 or 1, { quiet = i < 3 })
				C.tide(p, x.dir, r + 4, 5, 9 + i * 2, ink, 0.14, { n = 3 })
				x.shake(0.6 + i * 0.25)
			end)
		end
	end,
}
T.cd_wave = {
	charge = function(x)
		drink(x, 3, 14, x.tech.charge)
		U.ground(x.ahead(30), V.glow, K.BLACK, 30, 60, x.tech.charge + 1.4, { hold = 0.8, y = 0.22, bright = 1, alpha = 0.1 })
	end,
	main = function(x)
		local ink = INK[3]
		C.arc(CFrame.fromMatrix(x.ahead(7, 6), -x.dir, x.right), 34, 0.44, ink, { spin = 110 })
		-- one great black wave that walks: three backs of it, their crests lit, and the water that falls over before them
		for k = -1, 1 do
			local cf = CFrame.lookAt(x.ahead(8, 9) + x.right * k * 11, x.ahead(9, 9) + x.right * k * 11) * CFrame.Angles(0, 0, pi / 2)
			local h = k == 0 and 30 or 24
			for side = -1, 1, 2 do
				Fx.Flat(cf * CFrame.new(0, side * 0.4, 0), F.crescent, K.BLACK, h * 0.8, h, 0.98, { travel = 46, linear = true, bright = 1, res = 512 })
			end
			Fx.Flat(cf * CFrame.new(0, 0, -1.4), F.crescent, ink.hue, h * 0.86, h * 1.08, 1, { travel = 46, linear = true, bright = 2.5, res = 512, hot = 0.4 })
		end
		C.tide(x.origin, x.dir, 58, 15, 25, ink, 0.9, { n = x.low and 5 or 8 })
		for i = 0, 5 do
			x.at(0.14 + i * 0.13, function()
				x.shake(0.45)
			end)
		end
		x.at(1.05, function()
			local p = x.ahead(48)
			C.slam(x, p, 24, ink, 3)
			K.Punch(7, 0.35)
		end)
	end,
}
T.cd_kneel = {
	charge = function(x)
		local ink = INK[3]
		local t = x.tech.charge
		drink(x, 3, 20, t)
		C.pool(x.origin, 26, t + 0.2, ink, { from = 1.3, spin = 420, hold = 0.95 })
		-- it climbs up him
		for i = 1, 5 do
			x.at(-t + i * t / 6, function()
				C.fire(polar(x.origin, i * 1.7, 3.4), 6 + i * 1.5, 0.45, ink)
				C.mist(x.origin + UP * 2, 2.6, 2, ink, { speed = 6, dir = UP, spread = 20 })
				x.shake(0.1 + i * 0.05)
			end)
		end
		x.at(-0.12, function()
			K.glint(x.origin + UP * 4, 16, ink.core, 0.2)
		end)
	end,
	main = function(x)
		local ink = INK[3]
		local o = x.origin
		x.impact(0.1, "ink")
		K.ink(x, "ink", o + UP * 6, { r = 30 })
		C.slam(x, o, 24, ink, 3)
		-- the light in the middle of all that black
		U.sprite(o + UP * 7, F.implode, ink.hue, 40, 52, 0.55, { bright = 2.6, hot = 0.8, z = 2 })
		U.sphere(o + UP * 5, 6, 56, 0.4, ink.hue, { t0 = 0.4 })
		for i, t in ipairs({ 0.04, 0.36, 0.72 }) do
			x.at(t, function()
				local r = ({ 30, 36, 40 })[i]
				local n = x.low and 6 or 11
				for k = 1, n do
					local q = polar(o, k / n * pi * 2 + i, r * (0.5 + i * 0.12))
					if (k + i) % 2 == 0 then
						C.fire(q, 11 + i, 0.75, ink)
					else
						C.jet(q + UP * 5, 10 + i, 0.66, ink)
					end
				end
				U.ground(o, STILL.shock, i == 2 and K.BLACK or ink.hue, r * 0.5, r * 2.2, 0.5, { still = true, res = 1024, bright = i == 2 and 1 or 2.4, y = 0.8 })
				x.shake(1.3 - i * 0.25)
			end)
		end
		x.at(0.5, function()
			U.rising(o, 9, 1.2, { tex = V.star, c1 = ink.core, c2 = ink.hue, rate = 22, size = 0.8, speed = 8, life = 0.9, gravity = 6, spread = 8 })
		end)
	end,
}

-- 4. Warden of the Drowned Moon ------------------------------------------------------------------------------------------------
T.cd_moonwake = {
	charge = function(x)
		drink(x, 4, 11, x.tech.charge)
		C.moon(x.ahead(46, 30), 15, x.tech.charge + 1.2, INK[4], { body = true })
	end,
	main = function(x)
		local ink = INK[4]
		for i, t in ipairs({ 0.05, 0.3 }) do
			x.at(t - 0.03, function()
				local face = CFrame.lookAt(x.ahead(14, 4.6), x.ahead(15, 4.6)) * CFrame.Angles(0.24, 0, rad(i == 1 and -24 or 204))
				C.arc(face, 50, 0.42, ink, { spin = -70, travel = 7, echo = true })
				x.shake(0.6)
			end)
		end
		x.at(0.72, function()
			-- the path of the moon on black water
			local a, b = x.ahead(8, 0.5), x.ahead(72, 0.5)
			U.ground(x.ahead(38), V.glow, K.BLACK, 60, 78, 1.1, { hold = 0.6, y = 0.22, bright = 1 })
			U.line(a, b, 7, ink.core, 0.7, { draw = 0.16, hold = 0.5 })
			C.tide(x.ahead(8), x.dir, 62, 8, 16, ink, 0.3, { n = x.low and 5 or 9 })
			local cf = CFrame.lookAt(x.ahead(10, 7), x.ahead(11, 7)) * CFrame.Angles(0, 0, pi / 2)
			for k = -1, 1, 2 do
				Fx.Flat(cf * CFrame.new(0, k * 0.4, 0), F.crescent, K.BLACK, 26, 38, 0.46, { travel = 56, linear = true, bright = 1, res = 512 })
			end
			Fx.Flat(cf * CFrame.new(0, 0, 2.2), F.crescent, ink.hue, 29, 42, 0.48, { travel = 56, linear = true, bright = 2.5, res = 512 })
			C.slam(x, x.ahead(16), 12, ink, 2, { quiet = true })
			x.shake(1.2)
		end)
	end,
}
T.cd_moon = {
	charge = function(x)
		local ink = INK[4]
		C.pool(x.center, 30, x.tech.charge + 1.9, ink, { from = 0.25, spin = -500, hold = 0.92 })
		drink(x, 4, 10, x.tech.charge)
	end,
	main = function(x)
		local ink = INK[4]
		local c = x.center
		-- up out of the floor, hanging, and shut like a fist
		local life = 1.86
		C.moon(function(a)
			local t = a * life
			return c + UP * (-9 + 26 * Fx.Out(span(t, 0, 0.6)) - 8 * span(t, 1.6, 1.86) ^ 2)
		end, 17, life, ink, { body = true, appear = 0.35 })
		U.sprite(c + UP * 16, V.glow, K.BLACK, 40, 46, life, { bright = 1, hold = 0.9, z = -7, alpha = 0.15 })
		for i = 0, 6 do
			x.at(0.4 + i * 0.17, function()
				local n = x.low and 3 or 5
				for k = 1, n do
					local q = polar(c, k / n * pi * 2 + i * 0.7, 26 - i * 1.2)
					C.jet(q + UP * 3.6, 8, 0.5, ink)
					local m, e = q:Lerp(c, 0.4) + polar(Vector3.zero, i + k, 9) + UP * 12, c + UP * 14
					U.current(function(a_) return (q:Lerp(m, a_)):Lerp(m:Lerp(e, a_), a_) end, 0.5, { n = 5, lag = 0.05, size = 4.5, film = F.cut, wide = 0.5, c1 = ink.core, c2 = ink.hue, back = K.BLACK })
				end
				U.ground(c, STILL.shock, ink.hue, 62, 20, 0.36, { still = true, res = 512, bright = 1.8 })
				x.shake(0.35)
			end)
		end
		x.at(1.85, function()
			K.ink(x, "ink", c + UP * 9, { r = 32 })
			K.burst(c + UP * 20, 52, ink.hue, 0.6)
			C.slam(x, c, 27, ink, 3)
			U.sphere(c + UP * 10, 12, 60, 0.36, ink.core, { t0 = 0.5 })
			K.splinters(c + UP * 12, 2.4, x.low and 10 or 22, 120, ink.core, ink.hue)
			K.Punch(9, 0.4)
		end)
	end,
}
T.cd_relent = {
	charge = function(x)
		drink(x, 4, 10, x.tech.charge)
	end,
	main = function(x)
		local ink = INK[4]
		local c = x.center
		local times = { 0.3, 0.74, 1.16, 1.56, 2.4 }
		for i, t in ipairs(times) do
			local last = i == #times
			local side = polar(Vector3.zero, i * 2.4, 1)
			local fly = last and 0.56 or 0.3
			local p = last and c or c + side * 5
			-- his shade, five times over: up, over, and the sword arrives first
			x.at(math.max(0, t - fly), function()
				local from = last and c - x.dir * 4 or c - side * 26
				local high = last and 44 or 22
				local face = CFrame.lookAt(Vector3.zero, Vector3.new(p.X - from.X, 0, p.Z - from.Z))
				local g = U.giant(x, last and 17 or 13, fly + 0.42, function(time)
					local k = math.min(1, time / fly)
					local at = from:Lerp(p, last and k * k or k) + UP * (last and high * (k < 0.55 and Fx.Out(k / 0.55) or 1 - span(k, 0.6, 1) ^ 2) or high * 4 * k * (1 - k) * 0.6)
					return CFrame.new(at) * face
				end, { appear = 0.05, alpha = 0.12, stage = 4 })
				g.act("cd_somer", 0.44 / fly)
			end)
			x.at(t - 0.1, function()
				C.arc(CFrame.fromMatrix(p + UP * 9, side, side:Cross(UP)), last and 40 or 27, 0.34, ink, { spin = -150, travel = 1 })
			end)
			x.at(t, function()
				C.slam(x, p, last and 27 or 14 + i, ink, last and 3 or 1, { quiet = not last })
				if last then
					K.ink(x, "ink", c + UP * 6, { r = 32 })
					K.Punch(9, 0.4)
				end
				x.shake(last and 2.4 or 0.9)
			end)
		end
	end,
}

-- 5. Lord of the Hollow Sea ------------------------------------------------------------------------------------------------------
T.cd_horizon = {
	charge = function(x)
		drink(x, 5, 14, x.tech.charge)
		-- a thin line, from one end of the world to the other
		local a = x.ahead(26, 6)
		U.line(a - x.right * 60, a + x.right * 60, 0.35, INK[5].core, x.tech.charge + 0.1, { draw = 0.5, hold = 0.9 })
	end,
	main = function(x)
		local ink = INK[5]
		local face = CFrame.lookAt(x.ahead(22, 5.5), x.ahead(23, 5.5)) * CFrame.Angles(0.1, 0, rad(-3))
		C.arc(face, 92, 0.6, ink, { spin = -60, travel = 16, echo = true })
		-- the cut stays: black, wide open, and something looks through
		local mid = x.ahead(30, 7)
		local wall = CFrame.fromMatrix(mid, x.right, UP)
		x.at(0.04, function()
			C.cut(wall, 120, ink, 0.75)
			U.line(mid - x.right * 58, mid + x.right * 58, 2.6, K.BLACK, 0.9, { draw = 0.08, hold = 0.7 })
			K.eyes(mid + UP * 9, 20, ink.core, 0.7, { blink = 0.6 })
			x.shake(1)
		end)
		-- and the sea comes in
		x.at(0.56, function()
			local n = x.low and 5 or 9
			for i = 1, n do
				local s = (i / n * 2 - 1.1) * 42
				Fx.After(math.abs(s) * 0.003, function()
					local p = x.ahead(32 - math.abs(s) * 0.2) + x.right * s
					C.jet(p + UP * 9, 22 - math.abs(s) * 0.16, 0.85, ink, { wide = 1.1, z = i * 0.1 })
					C.tide(p, x.dir, 26, 4, 12, ink, 0.3, { n = 3 })
				end)
			end
			K.burst(mid + UP * 5, 46, ink.hue, 0.5)
			C.slam(x, x.ahead(30), 22, ink, 3)
			K.ink(x, "cut", mid, { r = 40 })
			K.Punch(9, 0.4)
		end)
	end,
}
T.cd_seven = {
	charge = function(x)
		C.pool(x.center, 27, x.tech.charge + 1.8, INK[5], { from = 0.3, spin = 200, hold = 0.92 })
		K.seal(x.center, 27, INK[5].hue, x.tech.charge + 1.7, { spin = 90, from = 0.2, hold = 0.9 })
	end,
	main = function(x)
		local ink = INK[5]
		local c = x.center
		local spots = {}
		for i = 0, 6 do
			local t = 0.16 + i * 0.13
			local p = i == 6 and c or polar(c, i / 6 * pi * 2 + 0.4, 19)
			spots[i + 1] = p
			local long = i == 6 and 34 or 21
			x.at(math.max(0, t - 0.16), function()
				K.sword("tide" .. (i % 5 + 1), p, long, ink.hue, { wait = 0, fall = 0.16, stay = 1.7 - t, high = 60, sink = 0.2, slant = polar(Vector3.zero, i, 8), land = function()
					C.slam(x, p, i == 6 and 13 or 8, ink, 1, { quiet = true })
					C.fire(p, i == 6 and 20 or 12, 0.9, ink)
					x.shake(i == 6 and 1 or 0.5)
				end })
			end)
		end
		-- they answer each other, and then they all let go at once
		x.at(1.08, function()
			for i = 1, 6 do
				Fx.After(i * 0.05, function()
					U.line(spots[i] + UP * 9, spots[7] + UP * 14, 0.7, ink.core, 0.5, { draw = 0.12, hold = 0.6 })
					U.line(spots[i] + UP * 1, spots[i % 6 + 1] + UP * 1, 0.9, ink.hue, 0.5, { draw = 0.12, hold = 0.6 })
				end)
			end
			U.gather(c + UP * 8, 26, 0.5, { c1 = ink.core, c2 = ink.hue, rate = 60 })
		end)
		x.at(1.7, function()
			K.ink(x, "ink", c + UP * 8, { r = 34 })
			for i = 1, 6 do
				K.pillar(spots[i], 46, 9, ink.hue, 0.7, { core = K.BLACK })
			end
			C.slam(x, c, 26, ink, 3)
			K.burst(c + UP * 22, 56, ink.hue, 0.6)
			K.Punch(10, 0.45)
		end)
	end,
}
T.cd_hollow = {
	charge = function(x)
		local ink = INK[5]
		local t = x.tech.charge
		drink(x, 5, 20, t)
		C.pool(x.origin, 44, t + 2.8, ink, { from = 0.1, spin = -520, hold = 0.95, y = 1.1 })
		K.World(x, ink.hue, -0.3, 3.4, { r = 96, at = x.origin, fadeIn = 0.4, fadeOut = 0.5 })
	end,
	main = function(x)
		local ink = INK[5]
		local o = x.origin
		C.slam(x, o, 16, ink, 2, { quiet = true })
		for i = 0, 8 do
			x.at(0.3 + i * 0.22, function()
				local n = x.low and 4 or 7
				for k = 1, n do
					local q = polar(o, k / n * pi * 2 - i * 0.5, 38 - i * 2.4)
					if k % 2 == 0 then
						C.jet(q + UP * 4, 9 + i * 0.5, 0.6, ink)
					else
						C.fire(q, 10 + i * 0.5, 0.6, ink)
					end
				end
				U.ground(o, STILL.shock, ink.hue, 88 - i * 3, 26, 0.42, { still = true, res = 512, bright = 1.8 })
				x.shake(0.35 + i * 0.05)
			end)
		end
		-- something passes underneath, and looks up
		x.at(1.1, function()
			U.ground(o, STILL.eyes, ink.core, 46, 54, 1.1, { still = true, res = 1024, hold = 0.8, bright = 2.2, y = 0.7 })
		end)
		x.at(2.1, function()
			C.moon(function(a) return o + UP * (74 - 66 * a * a) end, 20, 0.5, ink, { appear = 0.1, body = true })
		end)
		x.at(2.6, function()
			K.ink(x, "shatter", o + UP * 8, { r = 46 })
			K.burst(o + UP * 30, 74, ink.hue, 0.7)
			C.slam(x, o, 36, ink, 3)
			local n = x.low and 6 or 12
			for k = 1, n do
				local q = polar(o, k / n * pi * 2, 34)
				C.jet(q + UP * 10, 22, 0.95, ink, { z = k * 0.1 })
			end
			U.sphere(o + UP * 6, 10, 92, 0.45, ink.hue, { t0 = 0.45 })
			K.Punch(12, 0.5)
		end)
	end,
}

return T
