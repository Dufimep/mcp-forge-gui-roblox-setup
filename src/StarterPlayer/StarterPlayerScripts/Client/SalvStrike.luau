-- StarterPlayer.StarterPlayerScripts.Client.SalvStrike (ModuleScript)
-- How each form of Forgotten Salvation strikes: one weapon, four of them. The sword draws a bow, the parted blade two, the
-- shears two that meet, the spear a line. Drawn to the shapes in Shared.Salvation, with the brushes of SalvKit.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local C = require(script.Parent.SalvKit)
local V, F, STILL, UP, WHITE, rnd, polar = U.V, U.F, U.STILL, U.UP, U.WHITE, U.rnd, U.polar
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
		return s.face * CFrame.new((o.side or 0) * s.z, (o.up or 0) * s.z, -(o.front or 1.5) * s.z) * CFrame.Angles(0.26 * math.abs(math.cos(rad(roll))) ^ 2, 0, rad(roll))
	end
	local function ctx(s)
		return { low = Fx.Low(), mine = s.mine, shake = s.shake }
	end
	local function sparks(s, p, ink, n, dir)
		Fx.Burst(p, { tex = V.streak, c1 = WHITE, c2 = ink.hue, size = 2.2 * s.z, count = n, speed = 58, life = 0.26, gravity = 0, drag = 6, dir = dir or s.dir, spread = 46, bright = 2.5 })
		Fx.Burst(p, { tex = V.star, c1 = ink.gold, c2 = ink.core, size = 0.8 * s.z, count = math.ceil(n / 2), speed = 24, life = 0.7, gravity = -10, drag = 2, dir = dir or s.dir, spread = 60, bright = 2.2 })
	end
	for i, d in ipairs({ 18, 20, 24, 30, 0 }) do
		FOOT["salvation" .. i] = { V.ring, 0.5 + i * 0.1, d }
	end

	local M = {}
	-- 1, the sword: one clean bow
	function M.cut(n, s, i, side, roll, front)
		local ink = C.Ink[n]
		after(s, i, function(_, _, r)
			C.arc(plane(s, side > 0 and (roll or -26) or 180 - (roll or -26), { front = front }), r * 1.95, 0.3, ink, { spin = -96, echo = n >= 3 })
			sparks(s, at(s, 9, side * 3, 1), ink, 4 + n)
			s.shake(0.18 + n * 0.02)
		end)
	end
	-- and what it leaves runs on
	function M.run(n, s, i, width)
		local ink = C.Ink[n]
		after(s, i, function(h)
			local len = (h.line or 40) * (s.hz or s.z)
			local cf = s.face * CFrame.new(0, 0.6 * s.z, -5 * s.z) * CFrame.Angles(0, 0, rad(90))
			local big = (width or 10) * s.z
			Fx.Flat(cf, F.crescent, ink.hue, big * 1.1, big * 1.8, 0.34, { travel = len * 0.86, linear = true, bright = 2.6, res = 512, hot = 0.8 })
			Fx.Flat(cf * CFrame.new(0, 0.2, 0.8), F.crescent, WHITE, big * 0.9, big * 1.5, 0.3, { travel = len * 0.86, linear = true, bright = 2.6, res = 512, alpha = 0.1 })
			U.line(s.o + s.dir * 5 * s.z + UP * 0.6, s.o + s.dir * len + UP * 0.6, 0.6 * s.z, ink.hue, 0.5, { draw = 0.5, hold = 0.5 })
			s.shake(0.2)
		end)
	end
	-- 2, parted: two edges, one behind the other
	function M.part(n, s, from, to)
		local ink = C.Ink[n]
		for i = from or 1, math.min(to or 2, #s.hits) do
			local side = i % 2 == 1 and -1 or 1
			after(s, i, function(_, _, r)
				local roll = side > 0 and -10 or 190
				C.arc(plane(s, roll, { up = 0.9 }), r * 1.9, 0.3, ink, { spin = -110 })
				Fx.After(0.045, function()
					C.arc(plane(s, roll + side * 9, { up = -0.8, front = 2.6 }), r * 1.7, 0.28, ink, { spin = -110, gold = false })
				end)
				sparks(s, at(s, 9, -side * 3, 0.6), ink, 4)
				s.shake(0.2)
			end)
		end
	end
	-- 3, the shears: two bows that meet, and where they meet nothing is left
	function M.snip(n, s, i, heavy)
		local ink = C.Ink[n]
		local h = s.hits[i or 1]
		if not h then
			return
		end
		local r = (heavy and reach(s, i or 1) * 1.7 or math.min(30, (h.line or 24)) * 0.95 * s.z)
		local mid = heavy and spot(s, i or 1) - s.o + UP * 3 * s.z or s.dir * math.min(20, (h.line or 24) * 0.6) * s.z + UP * 2 * s.z
		-- they open: two thin gold lines stand in the air
		Fx.After(math.max(0, h.t - 0.12), function()
			for k = -1, 1, 2 do
				local d = (s.dir * 0.86 + s.right * k * 0.5).Unit
				U.line(s.o + UP * 3 * s.z + s.dir * 2, s.o + UP * 3 * s.z + d * r * 1.1, 0.16 * s.z, ink.gold, 0.18, { draw = 0.4, hold = 0.7 })
			end
		end)
		after(s, i or 1, function(_, p)
			for k = -1, 1, 2 do
				local cf = s.face * CFrame.new(k * r * 0.12, 0.5 * s.z, -r * 0.3) * CFrame.Angles(0, rad(k * 34), rad(k > 0 and 0 or 180))
				C.arc(cf, r * 1.15, 0.26, ink, { spin = -70, travel = 2, gold = k > 0 })
			end
			local q = s.o + mid
			K.glint(q, r * 0.75, ink.core, 0.24)
			Fx.Flat(CFrame.lookAt(q, q + s.dir) * CFrame.Angles(pi / 2, 0, 0), STILL.shock, ink.hue, 3 * s.z, r * 0.8, 0.3, { still = true, res = 512, bright = 2.4 })
			C.cut(CFrame.fromMatrix(q, UP, s.dir), r * 0.75, ink, 0.34)
			sparks(s, q, ink, 7 + n)
			if heavy then
				C.blast(ctx(s), p, reach(s, i or 1) * 0.6, ink, 1, { quiet = true })
			end
			s.shake(0.4)
		end)
	end
	-- 4, the spear: a line, and the air that gets out of its way
	function M.lance(n, s, i)
		local ink = C.Ink[n]
		after(s, i, function(h)
			local len = (h.line or 34) * (s.hz or s.z)
			local a = s.o + UP * 2.6 * s.z
			local side = CFrame.fromMatrix(a + s.dir * len * 0.52, s.dir, UP)
			C.cut(side, len * 1.15, ink, 0.34)
			local k = Fx.Low() and 2 or 3
			for j = 1, k do
				Fx.After(j * 0.025, function()
					local q = a + s.dir * len * (0.16 + j / k * 0.7)
					Fx.Flat(CFrame.lookAt(q, q + s.dir) * CFrame.Angles(pi / 2, 0, 0), j == k and STILL.shock or V.ring, j % 2 == 0 and ink.gold or ink.hue, 2 * s.z, (4 + j * 3.4) * s.z, 0.28, { still = true, res = 512, bright = 2.4 })
				end)
			end
			local e = a + s.dir * len * 0.95
			K.glint(e, 12 * s.z, ink.core, 0.2)
			sparks(s, e, ink, 6)
			s.shake(0.34)
		end)
	end
	-- out of the ground, up
	function M.rise(n, s, i)
		local ink = C.Ink[n]
		after(s, i, function(_, _, r)
			C.arc(CFrame.fromMatrix(s.o + s.dir * 6 * s.z + UP * 4 * s.z, -s.dir, s.dir:Cross(UP)), r * 1.25, 0.32, ink, { spin = 120, travel = 2, echo = n >= 4 })
			U.ground(at(s, 8, 0, -3), F.fissure, ink.hue, 8 * s.z, 14 * s.z, 0.7, { bright = 2.2, res = 512 })
			sparks(s, at(s, 9, 0, 0), ink, 7, UP + s.dir * 0.5)
			s.shake(0.3)
		end)
	end
	-- once round, and once more
	function M.wheel(n, s, long)
		local ink = C.Ink[n]
		each(s, function(i, _, _, r)
			local cf = CFrame.new(s.o + UP * (1.6 + i * 0.7) * s.z) * CFrame.Angles(rad(({ 8, -9, 5, -6 })[i] or 0), i * 2.1, 0)
			C.arc(cf, r * 1.95, 0.32, ink, { spin = -340, travel = 0, gold = i % 2 == 1 })
			U.ground(s.o, long and STILL.clock or V.ring, long and ink.gold or ink.hue, r * 1.2, r * 2.1, 0.4, { still = true, res = 512, bright = 2, y = 0.6, alpha = 0.15, spin = 30 })
			s.shake(0.24)
		end)
	end
	-- from above, and the ground answers
	function M.vault(n, s)
		local ink = C.Ink[n]
		local h = s.hits[1]
		Fx.After(math.max(0, h.t - 0.1), function()
			local mid = s.o + s.dir * 9 * s.z + UP * 9 * s.z
			C.arc(CFrame.fromMatrix(mid, s.dir, s.right), 24 * s.z, 0.28, ink, { spin = -120, travel = 1 })
			U.line(mid + UP * 14 * s.z - s.dir * 5, spot(s, 1), 0.8 * s.z, ink.core, 0.24, { draw = 0.4, hold = 0.5 })
		end)
		after(s, 1, function(_, p, r)
			C.blast(ctx(s), p, r * 0.85, ink, 2)
			C.fangs(p, r * 0.72, Fx.Low() and 5 or 8, r * 0.55, 1, ink)
			s.shake(0.8)
		end)
		after(s, 2, function(_, p, r)
			U.ground(p, STILL.shock, ink.gold, r * 0.7, r * 2.5, 0.4, { still = true, res = 512, bright = 2.3, y = 0.9 })
			for k = 1, Fx.Low() and 4 or 7 do
				C.pillar(polar(p, k / 7 * pi * 2, r * 0.8), 12 * s.z, 2.6 * s.z, k % 2 == 0 and ink.gold or ink.hue, 0.36)
			end
			s.shake(0.4)
		end)
	end
	-- everything it is, one after the other; and the last one counts
	function M.dance(n, s)
		local ink = C.Ink[n]
		local last = #s.hits
		each(s, function(i, _, p, r)
			if i < last then
				local roll = ({ -24, 200, 60, 150, -60, 12, 178, 96 })[(i - 1) % 8 + 1]
				C.arc(plane(s, roll, { front = 3 + (i % 3), up = (i % 2) * 1.6 }), r * rnd(1.2, 1.6), 0.24, ink, { spin = -110, gold = i % 3 == 0 })
				C.lines(p + UP * 3 * s.z, r * 0.7, 1, (s.hits[last].t - s.hits[i].t) + 0.12, ink, { w = 0.12 * s.z })
				s.shake(0.16)
			else
				C.arc(CFrame.fromMatrix(p + UP * 7 * s.z, s.dir, s.right), 27 * s.z, 0.3, ink, { spin = -130, travel = 1, echo = true })
				C.blast(ctx(s), p, r * 0.7, ink, 3)
				C.glass(CFrame.lookAt(p + UP * r * 0.42, p + UP * r * 0.42 - s.dir), r * 1.1, 0, 0.9, { hue = ink.hue, appear = 0, fall = 30, hit = false })
				s.shake(1)
			end
		end)
	end

	S.salvation1 = {
		function(s) M.cut(1, s, 1, 1) end,
		function(s) M.part(1, s) end,
		function(s) M.snip(1, s, 1) end,
		function(s) M.lance(1, s, 1) end,
	}
	S.salvation2 = {
		function(s) M.rise(2, s, 1) end,
		function(s) M.wheel(2, s) end,
		function(s) M.snip(2, s, 1, true) end,
		function(s) M.lance(2, s, 1) M.lance(2, s, 2) end,
	}
	S.salvation3 = {
		function(s) M.cut(3, s, 1, 1) end,
		function(s) M.part(3, s, 1, 1) M.run(3, s, 2, 11) end,
		function(s) M.snip(3, s, 1) end,
		function(s) M.wheel(3, s, true) end,
		function(s) M.vault(3, s) end,
	}
	S.salvation4 = {
		function(s) M.rise(4, s, 1) M.run(4, s, 2, 11) end,
		function(s) M.wheel(4, s) end,
		function(s) M.snip(4, s, 1, true) M.run(4, s, 2, 14) end,
		function(s) M.lance(4, s, 1) M.lance(4, s, 2) end,
		function(s) M.dance(4, s) end,
	}
	S.salvation5 = {
		function(s) M.cut(5, s, 1, 1) M.run(5, s, 2, 12) end,
		function(s) M.part(5, s, 1, 2) M.run(5, s, 3, 15) end,
		function(s) M.snip(5, s, 1, true) M.run(5, s, 2, 15) end,
		function(s) M.wheel(5, s, true) end,
		function(s) M.vault(5, s) end,
		function(s) M.dance(5, s) end,
	}
end
