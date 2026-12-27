-- StarterPlayer.StarterPlayerScripts.Client.CaldrithStrike (ModuleScript)
-- How each of Caldrith's five evolutions strikes: a sword too heavy for anybody, and the black water that comes along with
-- it. Drawn to the shapes in Shared.Caldrith, with the brushes of StrikeFx, VarekhKit and CaldrithKit.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local C = require(script.Parent.CaldrithKit)
local V, F, STILL, UP, rnd, polar = U.V, U.F, U.STILL, U.UP, U.rnd, U.polar
local pi, rad = math.pi, math.rad

return function(S, B, FOOT)
	local at, spot, reach = B.at, B.spot, B.reach
	local function after(s, i, fn)
		local h = s.hits[i]
		if h then
			Fx.After(h.t, function()
				fn(h, spot(s, i), reach(s, i))
			end)
		end
	end
	local function each(s, fn)
		for i in ipairs(s.hits) do
			after(s, i, function(h, p, r)
				fn(i, h, p, r)
			end)
		end
	end
	local function plane(s, roll, o)
		o = o or {}
		return s.face * CFrame.new((o.side or 0) * s.z, (o.up or 0) * s.z, -(o.front or 1.5) * s.z) * CFrame.Angles(0.3 * math.abs(math.cos(rad(roll))) ^ 2, 0, rad(roll))
	end
	-- a cast context small enough for the brushes that want one
	local function ctx(s)
		return { low = Fx.Low(), mine = s.mine, shake = s.shake }
	end
	FOOT.caldrith1 = { V.ripple, 0.8, 20 }
	FOOT.caldrith2 = { V.fissure, 0.9, 30 }
	FOOT.caldrith3 = { V.ripple, 1.2, 40 }
	FOOT.caldrith4 = { STILL.shock, 1.2, 40 }
	FOOT.caldrith5 = { STILL.starcrack, 1.4, 0 }

	-- the blows, each for any of the five: n is the evolution ----------------------------------------------------------------
	local M = {}
	-- the whole back in it. side 1: from the right
	function M.cut(n, s, side, roll)
		local ink = C.Ink[n]
		after(s, 1, function(_, _, r)
			C.arc(plane(s, side > 0 and (roll or -14) or 180 - (roll or -14)), r * 2.05, 0.36, ink, { spin = -78, echo = n >= 3 })
			C.drops(at(s, 9, 0, 0.5), 1.1 * s.z, 5 + n, 42, ink, { dir = s.dir + UP * 0.35, spread = 58 })
			C.mist(at(s, 5, 0, 0), 2.2 * s.z, 2 + math.floor(n / 2), ink, { speed = 16, dir = s.dir, spread = 60, life = 0.7 })
			s.shake(0.22 + n * 0.03)
		end)
	end
	-- what the edge leaves runs on over the ground
	function M.run(n, s, i, width)
		local ink = C.Ink[n]
		after(s, i, function(h)
			local len = (h.line or 40) * (s.hz or s.z)
			C.tide(s.o + s.dir * 7 * s.z, s.dir, len - 7 * s.z, 1, (width or 8) * s.z, ink, 0.2, { n = Fx.Low() and 4 or 6 })
			local cf = s.face * CFrame.new(0, 0, -5 * s.z) * CFrame.Angles(0, 0, rad(90))
			for k = -1, 1, 2 do -- black from either side, lit along its back
				Fx.Flat(cf * CFrame.new(0, k * 0.3, 0), F.crescent, K.BLACK, 12 * s.z, 19 * s.z, 0.34, { travel = len * 0.86, linear = true, bright = 1, res = 512 })
			end
			Fx.Flat(cf * CFrame.new(0, 0, 1.3), F.crescent, ink.hue, 13.4 * s.z, 21.5 * s.z, 0.36, { travel = len * 0.86, linear = true, bright = 2.5, res = 512, hot = 0.5 })
		end)
	end
	-- both hands: it comes down and the floor breaks
	function M.fall(n, s, i, power, front)
		local ink = C.Ink[n]
		local first = s.hits[i].t
		-- the blade falls through the air as a wheel of light, seen from the side
		Fx.After(math.max(0, first - 0.09), function()
			local mid = s.o + s.dir * (front or 4) * s.z + UP * 7 * s.z
			C.arc(CFrame.fromMatrix(mid, s.dir, s.right or s.dir:Cross(UP)), 21 * s.z, 0.3, ink, { spin = -110, travel = 1 })
		end)
		after(s, i, function(h, p, r)
			if h.line then
				p, r = s.o + s.dir * h.line * 0.55 * (s.hz or s.z), 9 * s.z
				C.tide(s.o + s.dir * 5 * s.z, s.dir, h.line * (s.hz or s.z) - 5 * s.z, 1, 7 * s.z, ink, 0.12, { n = 4 })
			end
			C.slam(ctx(s), p, r * 0.92, ink, power, { quiet = power < 2 })
			s.shake(0.4 + power * 0.25)
		end)
	end
	function M.lunge(n, s)
		local ink = C.Ink[n]
		after(s, 1, function(h)
			local len = (h.line or 30) * (s.hz or s.z)
			local a = s.o + UP * 3.6 * s.z
			local mid = a + s.dir * len * 0.5
			local side = CFrame.fromMatrix(mid, s.dir, UP)
			C.cut(side, len * 1.2, ink, 0.42)
			U.line(a, a + s.dir * len, 0.9 * s.z, ink.core, 0.24, { draw = 0.14, hold = 0.4 })
			for i = 1, 3 do
				Fx.After(i * 0.03, function()
					local q = a + s.dir * len * (0.2 + i * 0.24)
					local face = CFrame.lookAt(q, q + s.dir) * CFrame.Angles(pi / 2, 0, 0)
					Fx.Flat(face, STILL.shock, i == 2 and K.BLACK or ink.hue, 3 * s.z, (7 + i * 3) * s.z, 0.3, { still = true, res = 512, bright = i == 2 and 1 or 2.3 })
				end)
			end
			local e = a + s.dir * len * 0.92
			C.jet(e, 9 * s.z, 0.5, ink, { z = 1 })
			C.mist(s.o + UP * 2, 2.6 * s.z, 4, ink, { dir = -s.dir + UP * 0.3, speed = 22, spread = 30 })
			K.glint(e, 11 * s.z, ink.core, 0.2)
			s.shake(0.45)
		end)
	end
	function M.wheel(n, s)
		local ink = C.Ink[n]
		C.mist(s.o + UP * 2, 3 * s.z, 4, ink, { speed = 26, spread = 90 })
		each(s, function(i, _, _, r)
			local cf = CFrame.new(s.o + UP * (1.8 + i * 1.1) * s.z) * CFrame.Angles(rad(({ 7, -8, 4, -5 })[i] or 0), i * 2.1, 0)
			C.arc(cf, r * 2, 0.36, ink, { spin = -330, travel = 0 })
			U.ground(s.o, V.ripple, ink.hue, r, r * 2.4, 0.4, { bright = 1.8 })
			-- a ring of water stands up where the point went round
			local k = Fx.Low() and 3 or 5
			for j = 1, k do
				Fx.After(j * 0.018, function()
					local q = polar(s.o, i * 1.3 - j / k * pi * 2, r * 0.92)
					C.jet(q + UP * 2.8 * s.z, 5.4 * s.z, 0.52, ink, { pale = j == 2 })
				end)
			end
			s.shake(0.3)
		end)
	end
	-- ripped up out of the ground
	function M.rise(n, s)
		local ink = C.Ink[n]
		after(s, 1, function(_, _, r)
			C.arc(CFrame.fromMatrix(s.o + s.dir * 7 * s.z + UP * 5 * s.z, -s.dir, s.dir:Cross(UP)), r * 1.3, 0.36, ink, { spin = 100, travel = 2 })
			local p = at(s, 9, 0, -3)
			C.fire(p + s.dir * 3 * s.z, 12 * s.z, 0.8, ink)
			C.jet(p + UP * 6 * s.z, 13 * s.z, 0.68, ink, { wide = 0.85, z = 1 })
			C.drops(p, 1.4 * s.z, 9, 70, ink, { spread = 26 })
			s.shake(0.4)
		end)
	end

	-- 1. Kneeling Knight -----------------------------------------------------------------------------------------------------
	S.caldrith1 = {
		function(s) M.cut(1, s, 1) end,
		function(s) M.cut(1, s, -1) end,
		function(s) M.fall(1, s, 1, 1) end,
	}
	-- 2. Abyss-Bitten
	S.caldrith2 = {
		function(s) M.cut(2, s, 1, -20) end,
		function(s) M.lunge(2, s) end,
		function(s) M.wheel(2, s) end,
		function(s) M.fall(2, s, 1, 2, 8) end,
	}
	-- 3. Black Tide Knight
	S.caldrith3 = {
		function(s) M.cut(3, s, 1) end,
		function(s) M.cut(3, s, -1) end,
		function(s) M.rise(3, s) M.run(3, s, 2, 11) end,
		function(s) M.lunge(3, s) end,
		function(s)
			M.fall(3, s, 1, 2, 9)
			after(s, 2, function(_, p, r)
				local ink = C.Ink[3]
				for i = 1, Fx.Low() and 5 or 9 do
					local q = polar(p, i / 9 * pi * 2, r * 0.8)
					C.jet(q + UP * 4 * s.z, 8 * s.z, 0.62, ink, { pale = i % 4 == 0 })
				end
				U.ground(p, STILL.shock, ink.hue, r * 0.6, r * 2.6, 0.4, { still = true, res = 512, bright = 2.3 })
				s.shake(0.4)
			end)
		end,
	}
	-- 4. Warden of the Drowned Moon: behind every cut hangs, for a breath, the moon
	local function moonlit(n, s)
		local ink = C.Ink[n]
		U.sprite(at(s, 12, 0, 5), V.disk, ink.core, 11 * s.z, 14 * s.z, 0.45, { bright = 1.7, alpha = 0.25, z = -4, spin = 30 })
	end
	S.caldrith4 = {
		function(s) moonlit(4, s) M.cut(4, s, 1) M.run(4, s, 2, 9) end,
		function(s)
			M.cut(4, s, -1, 10)
			after(s, 2, function(_, _, r)
				C.arc(plane(s, 196, { front = 6 }), r * 1.8, 0.34, C.Ink[4], { travel = 9 })
				s.shake(0.3)
			end)
		end,
		function(s) M.wheel(4, s) end,
		function(s)
			moonlit(4, s)
			M.lunge(4, s)
			after(s, 2, function(_, p)
				local ink = C.Ink[4]
				K.burst(p + UP * 7 * s.z, 16 * s.z, ink.hue, 0.4)
				C.tide(s.o + s.dir * 8 * s.z, s.dir, 38 * s.z, 1, 8 * s.z, ink, 0.14, { n = 5 })
				s.shake(0.3)
			end)
		end,
		function(s) M.fall(4, s, 1, 2, 8) M.fall(4, s, 2, 3, 13) end,
	}
	-- 5. Lord of the Hollow Sea: what he cuts stays open
	local function open(s, i, roll)
		after(s, i, function()
			local ink = C.Ink[5]
			C.cut(plane(s, roll, { front = 11 }) * CFrame.new(0, 0.5, 0), 38 * s.z, ink, 0.6)
			C.mist(at(s, 13, 0, 1), 3 * s.z, 4, ink, { speed = 20, spread = 70 })
		end)
	end
	S.caldrith5 = {
		function(s) M.cut(5, s, 1) open(s, 1, -14) M.run(5, s, 2, 12) end,
		function(s) M.rise(5, s) M.run(5, s, 2, 15) end,
		function(s)
			local ink = C.Ink[5]
			U.ground(s.o, F.vortex, ink.hue, reach(s, #s.hits) * 2.6, reach(s, #s.hits) * 2, 0.8, { spin = -500, bright = 2, hold = 0.7, res = 512 })
			M.wheel(5, s)
		end,
		function(s) M.lunge(5, s) open(s, 1, 90) M.run(5, s, 2, 12) end,
		function(s)
			local ink = C.Ink[5]
			M.fall(5, s, 1, 2, 9)
			-- the second time the moon comes down with him
			local h = s.hits[2]
			if h then
				local p, r = spot(s, 2), reach(s, 2)
				Fx.After(math.max(0, h.t - 0.4), function()
					C.moon(function(a) return p + UP * (46 - 38 * a * a) * s.z end, 13 * s.z, 0.42, ink, { appear = 0.1 })
				end)
				M.fall(5, s, 2, 3, 13)
				after(s, 2, function()
					K.burst(p + UP * r * 0.9, r * 2.1, ink.hue, 0.45, { z = 2 })
					K.splat(p, r * 1.3, ink.hue, 0.8)
				end)
			end
		end,
	}
end
