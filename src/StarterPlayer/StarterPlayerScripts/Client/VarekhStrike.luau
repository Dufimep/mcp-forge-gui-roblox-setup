-- StarterPlayer.StarterPlayerScripts.Client.VarekhStrike (ModuleScript)
-- How each of Varekh's five evolutions fights: cold hands, thorns, threads of fire, the great blade, the light of the
-- last day. Drawn to the shapes in Shared.Varekh, with the brushes of StrikeFx and VarekhKit.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local V, F, STILL, INK, WHITE, UP, rnd, polar, span = U.V, U.F, U.STILL, U.INK, U.WHITE, U.UP, U.rnd, U.polar, U.span
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local PALE, PINK, ROSE = rgb(150, 158, 204), rgb(255, 28, 150), rgb(255, 170, 226)
local EMBER, FLAME = rgb(255, 150, 40), rgb(255, 74, 14)
local RED, DEEP = rgb(255, 26, 34), rgb(150, 0, 20)
local GOLD, DAWN, DUSK = rgb(255, 184, 62), rgb(255, 232, 178), rgb(96, 70, 255)

return function(S, B, FOOT)
	local at, spot, reach, spray, cut = B.at, B.spot, B.reach, B.spray, B.cut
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
	-- the plane of a cut in front of the attacker, tilted by roll
	local function plane(s, roll, o)
		o = o or {}
		return s.face * CFrame.new((o.side or 0) * s.z, (o.up or 0) * s.z, -(o.front or 1.5) * s.z) * CFrame.Angles(0.32 * math.abs(math.cos(rad(roll))) ^ 2, 0, rad(roll))
	end
	local function marks(name, still, size, spin)
		FOOT[name] = { still, size, spin }
	end
	marks("varekh1", V.fissure, 0.7, 20)
	marks("varekh2", STILL.thornring, 1.1, 90)
	marks("varekh3", V.burst, 1, 60)
	marks("varekh4", STILL.starcrack, 1.25, 0)
	marks("varekh5", STILL.crownseal, 1.35, 120)

	-- 1. Nameless Shade: three torn lines in the air, and nothing else --------------------------------------------------
	local function claw(s, roll, size)
		Fx.Flat(plane(s, roll) * CFrame.new(0, -0.2, 0.3), F.claw, K.BLACK, size * 1.05, size * 1.15, 0.42, { bright = 1, res = 512, travel = 2 })
		Fx.Flat(plane(s, roll), F.claw, PALE, size * 0.9, size, 0.32, { bright = 1.8, hot = 0.3, res = 512, travel = 3 })
		K.smoke(at(s, 6, 0, 0), 2.2 * s.z, 2, { speed = 9, life = 0.5 })
	end
	S.varekh1 = {
		function(s)
			claw(s, 32, reach(s) * 1.7)
		end,
		function(s)
			claw(s, 148, reach(s) * 1.7)
		end,
		function(s)
			K.eyes(s.o + UP * 9.5 * s.z - s.dir * 2, 6 * s.z, PALE, 0.55)
			each(s, function(i)
				claw(s, i == 1 and 40 or 140, reach(s) * 1.9)
			end)
			after(s, 2, function()
				K.burst(at(s, 9, 0, 0), 12 * s.z, PALE, 0.4)
				s.shake(0.3)
			end)
		end,
	}

	-- 2. Halo of Ash: the ring cuts, the thorns answer --------------------------------------------------------------------
	S.varekh2 = {
		function(s)
			K.moon(plane(s, s.odd and -24 or 204), reach(s) * 2.2, PINK, 0.36, { core = ROSE })
			K.splinters(at(s, 9, 0, 1), 1.2 * s.z, 5, 44, ROSE, PINK, { dir = s.dir, spread = 60 })
		end,
		function(s)
			after(s, 1, function(_, p, r)
				K.talons(p, r * 2, PINK, 0.62)
				U.ground(p, V.ring, PINK, r * 0.6, r * 2.3, 0.3, { bright = 2 })
				K.smoke(p + UP, 3 * s.z, 2)
				s.shake(0.25)
			end)
		end,
		function(s)
			-- the halo comes off its shoulders and runs round it
			local size = reach(s, 2) * 2
			K.seal(s.o, size * 0.5, PINK, 0.5, { spin = 420, from = 0.5, hold = 0.45, y = 0.7 })
			K.wheel(size * 0.95, ROSE, 0.42, function(t)
				return CFrame.new(s.o + UP * (2.6 + t) * s.z) * CFrame.Angles(pi / 2, 0, 0)
			end, { turn = 16, appear = 0.1, gone = 0.16 })
			each(s, function(i, _, _, r)
				Fx.Flat(CFrame.new(s.o + UP * (2.4 + i) * s.z) * CFrame.Angles(0, i * 2.4, 0.1), F.slash, i == 1 and PINK or ROSE, r * 1.7, r * 2.2, 0.34, { spin = -300, res = 512, bright = 2.3, hot = 0.8 })
			end)
		end,
		function(s)
			each(s, function(i, _, p, r)
				K.talons(p, r * (1.7 + i * 0.22), i % 2 == 0 and ROSE or PINK, 0.75, { z = -i * 0.4 })
				U.ground(p, F.fissure, PINK, r, r * 2.1, 0.8, { bright = 2 })
				s.shake(0.2)
				if i == #s.hits then
					K.burst(p + UP * 4 * s.z, r * 3, PINK, 0.5)
					K.crack(p, r * 1.5, PINK, 1.2)
					s.shake(0.5)
				end
			end)
		end,
	}

	-- 3. Ember Bearer: threads, a palm, a wing, a small sun ----------------------------------------------------------------
	local function lash(s, side)
		local from = at(s, 1, side * 2.5, 1.5)
		for i = -2, 2 do
			local p = s.o + (CFrame.Angles(0, rad(i * 14 + side * 4), 0) * s.dir) * reach(s) + UP * (3.6 + i * side * 0.9) * s.z
			Fx.After((i + 2) * 0.014, function()
				Fx.Ray(from, p, 0.55 * s.z, i % 2 == 0 and FLAME or EMBER, 0.26, { draw = 0.3, hold = 0.45, bright = 2.6 })
			end)
		end
		K.moon(plane(s, side > 0 and -18 or 198), reach(s) * 1.9, FLAME, 0.34, { core = rgb(255, 226, 150), travel = 4 })
		K.ribbon(at(s, 9, 0, 2.5), reach(s) * 1.35, FLAME, side > 0 and 14 or 194, 0.4, { alpha = 0.1 })
		spray(s, at(s, 12, 0, 2), 5, 30, { tex = V.flame, c1 = EMBER, c2 = FLAME })
	end
	S.varekh3 = {
		function(s)
			lash(s, 1)
		end,
		function(s)
			lash(s, -1)
		end,
		function(s)
			local from = at(s, 2, 0, 1)
			U.gather(from, 5 * s.z, 0.1, { c1 = EMBER, c2 = FLAME, rate = 60 })
			after(s, 1, function(_, p, r)
				local q = p + UP * 4 * s.z
				-- the air in front of the palm gives way: a black ring, then the fire through it
				local face = CFrame.lookAt(q, q + s.dir) * CFrame.Angles(pi / 2, 0, 0)
				Fx.Flat(face * CFrame.new(0, -2, 0), STILL.shock, K.BLACK, r * 0.5, r * 2.4, 0.3, { still = true, bright = 1, res = 512 })
				Fx.Flat(face, STILL.shock, EMBER, r * 0.4, r * 2, 0.3, { still = true, bright = 2.4, res = 512 })
				U.sprite(q, F.boom, FLAME, r * 1.6, r * 2, 0.5, { bright = 2.6, hot = 1 })
				K.burst(q, r * 2, FLAME, 0.4, { z = 3 })
				U.line(from, q + s.dir * r * 0.6, 1.1 * s.z, EMBER, 0.24, { draw = 0.2, hold = 0.4 })
				s.shake(0.4)
			end)
		end,
		function(s)
			-- the one wing it has left opens: three gusts of burning feathers
			each(s, function(i, _, _, r)
				local turn = rad(({ 26, 0, -26 })[i] or 0)
				local d = CFrame.Angles(0, turn, 0) * s.dir
				K.ribbon(s.o + d * r * 0.5 + UP * (3 + i) * s.z, r * 1.5, i == 2 and rgb(255, 238, 220) or FLAME, ({ 20, 170, 40 })[i] or 0, 0.42)
				Fx.Burst(at(s, 1, 0, 2.5), { tex = V.petal, c1 = rgb(255, 246, 236), c2 = FLAME, size = 1.9 * s.z, count = 11, speed = r * 3.4, life = 0.42, gravity = 0, drag = 2.4, dir = d + UP * 0.06, spread = 17, bright = 2 })
				Fx.Burst(at(s, 1, 0, 2.5), { tex = V.streak, c1 = EMBER, c2 = FLAME, size = 2.4 * s.z, count = 5, speed = r * 4, life = 0.32, gravity = 0, drag = 2, dir = d, spread = 15, bright = 2.4 })
			end)
		end,
		function(s)
			local p = spot(s, 1) + UP * 5 * s.z
			local r = reach(s, 1)
			local first = s.hits[1].t
			local last = s.hits[2] and s.hits[2].t or first + 0.3
			U.orb(p, function(a)
				return (1.5 + 5.5 * math.min(1, a * 1.6)) * s.z
			end, last, EMBER, FLAME, { core = K.BLACK })
			U.sprite(p, F.blackhole, EMBER, r * 1.4, r * 1.7, last, { bright = 2.6, hold = 0.95, z = 1.5, fadeIn = 0.3 })
			U.ground(spot(s, 1), F.vortex, FLAME, r * 2, r * 1.6, last, { spin = -200, bright = 1.8, hold = 0.8 })
			after(s, 2, function(_, g, r2)
				U.sprite(p, F.boom, FLAME, r2 * 2, r2 * 2.5, 0.6, { bright = 2.8, hot = 1 })
				K.burst(p, r2 * 2.6, FLAME, 0.55, { z = 2 })
				K.pillar(g, 34 * s.z, r2 * 0.5, FLAME, 0.7, { core = rgb(255, 240, 200) })
				K.crack(g, r2 * 1.2, FLAME, 1.3)
				U.ground(g, STILL.shock, EMBER, r2 * 0.6, r2 * 3, 0.36, { still = true, res = 512, bright = 2.4 })
				s.shake(0.9)
			end)
		end,
	}

	-- 4. Crimson Vow: a blade as long as a street ----------------------------------------------------------------------------
	local function great(s, roll, size, o)
		K.moon(plane(s, roll, o), size, RED, 0.38, { core = rgb(255, 170, 160), travel = 4, spin = o and o.spin })
		-- the edge leaves the air open behind it
		K.tear(plane(s, roll, { front = 9 }) * CFrame.new(0, 0.4, 0), size * 0.86, RED, 0.5)
		Fx.Burst(at(s, 10, 0, 1), { tex = V.shard, c1 = RED, c2 = DEEP, size = 1.5 * s.z, count = 7, speed = 40, life = 0.45, gravity = -40, dir = s.dir + UP * 0.4, spread = 50 })
	end
	S.varekh4 = {
		function(s)
			after(s, 1, function(_, _, r)
				great(s, s.odd and -16 or 196, r * 2.1)
				s.shake(0.3)
			end)
		end,
		function(s)
			each(s, function(i, _, _, r)
				great(s, i == 1 and 30 or 152, r * 2.1, { spin = i == 1 and -60 or 60 })
				s.shake(0.25)
			end)
		end,
		function(s)
			after(s, 1, function(h, p)
				local len = (h.line or 34) * (s.hz or s.z)
				local mid = s.o + s.dir * len * 0.5 + UP * 4.2 * s.z
				local side = CFrame.fromMatrix(mid, s.dir, UP)
				K.tear(side * CFrame.Angles(pi / 2, 0, 0), len * 1.15, RED, 0.5)
				K.tear(side, len * 1.15, RED, 0.5)
				U.line(s.o + UP * 4.2 * s.z, mid + s.dir * len * 0.55, 0.8 * s.z, rgb(255, 120, 110), 0.22, { draw = 0.15, hold = 0.4 })
				for i = 1, 3 do
					local q = s.o + s.dir * len * (0.25 + i * 0.22) + UP * 4.2 * s.z
					Fx.After(i * 0.03, function()
						Fx.Flat(CFrame.lookAt(q, q + s.dir) * CFrame.Angles(pi / 2, 0, 0), STILL.shock, i == 2 and K.BLACK or RED, 3 * s.z, (8 + i * 3) * s.z, 0.28, { still = true, res = 512, bright = i == 2 and 1 or 2.2 })
					end)
				end
				K.glint(mid + s.dir * len * 0.5, 14 * s.z, rgb(255, 190, 180), 0.22)
				K.burst(p, 11 * s.z, RED, 0.35)
				s.shake(0.4)
			end)
		end,
		function(s)
			-- the coat turns with it: black and red cloth, all the way round
			K.smoke(s.o + UP * 2, 4 * s.z, 4, { speed = 24, spread = 90 })
			each(s, function(i, _, _, r)
				local cf = CFrame.new(s.o + UP * (1.6 + i * 1.3) * s.z) * CFrame.Angles(rad(({ 6, -7, 4 })[i] or 0), i * 2.1, 0)
				Fx.Flat(cf * CFrame.new(0, -0.3, 0), F.slash, K.BLACK, r * 2, r * 2.4, 0.46, { spin = -320, res = 512, bright = 1 })
				Fx.Flat(cf, F.slash, i == 2 and DEEP or RED, r * 1.7, r * 2.15, 0.38, { spin = -360, res = 512, bright = 2.6, hot = 0.7 })
				K.ribbon(s.o + UP * (3 + i) * s.z, r * 1.7, i == 2 and DEEP or RED, i * 130, 0.4, { alpha = 0.1 })
				s.shake(0.2)
			end)
		end,
		function(s)
			local first = s.hits[1].t
			local len = reach(s, 1)
			-- it stands on its point for a breath, then falls along the whole line
			K.glint(s.o + UP * 19 * s.z, 15 * s.z, rgb(255, 170, 160), first + 0.05, { spin = 60 })
			local h = U.model("vowsword", len * 0.86)
			h.tint(RED, 1)
			U.actor(h, first + 0.55, function(_, a)
				local t = a * (first + 0.55)
				local f = span(t, first * 0.45, first)
				h.put(CFrame.lookAt(s.o + UP * 1.4 * s.z, s.o + UP * 1.4 * s.z + s.dir) * CFrame.Angles(-pi * 0.5 * f * f * 0.97 + 0.18 * (1 - f), 0, 0) * CFrame.new(0, -len * 0.06, 0), 1, math.max(1 - span(t, 0, 0.1), span(t, first + 0.25, first + 0.55)))
			end)
			after(s, 1, function()
				local cf = CFrame.fromMatrix(s.o + s.dir * len * 0.52 + UP * 0.5, s.dir, UP)
				K.tear(cf, len * 1.25, RED, 0.9)
				K.tear(cf * CFrame.new(0, 6 * s.z, 0) * CFrame.Angles(pi / 2, 0, 0), len * 1.1, RED, 0.5)
				for i = 1, 5 do
					Fx.After((i - 1) * 0.03, function()
						local p = s.o + s.dir * len * (0.12 + i * 0.17)
						K.talons(p + s.right * (i % 2 == 0 and 3 or -3) * s.z, (12 + i * 2.2) * s.z, RED, 0.8, { z = -i * 0.3 })
						K.splinters(p + UP, 1.8 * s.z, 5, 52, RED, DEEP, { dir = UP, spread = 60 })
					end)
				end
				s.shake(1)
			end)
			after(s, 2, function(_, p)
				K.crack(p, 15 * s.z, RED, 1.5)
				K.seal(p, 13 * s.z, RED, 0.7, { spin = 200 })
				K.burst(p + UP * 5 * s.z, 26 * s.z, RED, 0.55)
				s.shake(0.6)
			end)
		end,
	}

	-- 5. God of the Last Dawn ---------------------------------------------------------------------------------------------------
	local function light(s, roll, i)
		local r = reach(s, 1)
		K.moon(plane(s, roll), r * 2.2, GOLD, 0.42, { core = DAWN, travel = 5 })
		Fx.Flat(plane(s, roll) * CFrame.new(0, 0.4, 1.4), F.crescent, DUSK, r * 1.9, r * 2.5, 0.5, { spin = -70, travel = 5, bright = 2, res = 512, alpha = 0.12 })
		after(s, 2, function(h)
			-- what the blade did not reach, its light does
			local len = (h.line or 44) * (s.hz or s.z)
			local cf = s.face * CFrame.new(0, 0, -6 * s.z) * CFrame.Angles(0.18, 0, rad(roll))
			Fx.Flat(cf, F.crescent, GOLD, 15 * s.z, 24 * s.z, 0.34, { travel = len, linear = true, bright = 2.6, res = 512, hot = 0.5 })
			Fx.Flat(cf * CFrame.new(0, 0, 3), F.crescent, RED, 17 * s.z, 28 * s.z, 0.38, { travel = len * 0.92, linear = true, bright = 2, res = 512, alpha = 0.15 })
			U.ground(s.o + s.dir * len * 0.5, V.fissure, GOLD, 8 * s.z, 16 * s.z, 0.7, { hold = 0.4, cool = RED })
		end)
		spray(s, at(s, 12, 0, 3), 6, 36, { tex = V.gleam, c1 = WHITE, c2 = i == 1 and GOLD or DUSK })
		s.shake(0.3)
	end
	S.varekh5 = {
		function(s)
			light(s, s.odd and -20 or 200, 1)
		end,
		function(s)
			light(s, 28, 2)
		end,
		function(s)
			for i, h in ipairs(s.hits) do
				local p = spot(s, i) + s.right * (i % 2 == 0 and 1 or -1) * (3 + i) * s.z
				K.sword("dawnsword", p, 17 * s.z, i % 2 == 0 and GOLD or DAWN, { wait = math.max(0, h.t - 0.1), fall = 0.1, stay = 0.5 + i * 0.05, high = 34 * s.z, appear = 0.05, land = function()
					K.burst(p + UP * 3, 13 * s.z, i % 2 == 0 and RED or GOLD, 0.4)
					U.ground(p, STILL.shock, GOLD, 3 * s.z, 15 * s.z, 0.3, { still = true, bright = 2.4 })
					U.ground(p, V.fissure, GOLD, 6 * s.z, 11 * s.z, 0.8, { hold = 0.4, cool = RED })
					s.shake(0.16)
				end })
			end
		end,
		function(s)
			local size = reach(s, #s.hits) * 2
			K.wheel(size, GOLD, 0.6, function(t)
				return CFrame.new(s.o + UP * (3 + t * 3) * s.z) * CFrame.Angles(pi / 2, 0, 0)
			end, { turn = 14, appear = 0.22, gone = 0.2, size = function(t) return 0.55 + 0.45 * span(t, 0, 0.4) end })
			each(s, function(i, _, _, r)
				Fx.Flat(CFrame.new(s.o + UP * (1 + i) * s.z) * CFrame.Angles(0, i * 1.7, rad(i % 2 == 0 and 5 or -5)), F.slash, ({ GOLD, RED, DAWN, DUSK })[i] or GOLD, r * 1.7, r * 2.1, 0.36, { spin = -300, res = 512, bright = 2.4, hot = 0.8 })
				s.shake(0.15)
			end)
			U.ground(s.o, STILL.shock, GOLD, 8, size * 1.2, 0.5, { still = true, res = 1024, bright = 2.2 })
		end,
		function(s)
			local g = spot(s, 1)
			local r = reach(s, 2) or reach(s, 1)
			local p = g + UP * 10 * s.z
			local last = s.hits[2] and s.hits[2].t or 0.5
			U.sprite(p, V.glow, GOLD, r * 1.4, r * 1.9, last, { bright = 1.6, alpha = 0.3, hold = 0.9, z = -1 })
			U.sprite(p, F.blackhole, GOLD, r * 0.7, r * 1.7, last + 0.04, { bright = 2.8, hold = 0.95, z = 1 })
			K.seal(g, r * 0.95, GOLD, last + 0.5, { spin = 260, hold = 0.6 })
			U.gather(p, r, last * 0.8, { c1 = GOLD, c2 = RED, rate = 60 })
			after(s, 2, function()
				K.pillar(g, 80 * s.z, r * 0.6, GOLD, 0.95)
				U.sprite(p, F.star, GOLD, r * 1.8, r * 2.8, 0.6, { bright = 3, hot = 1, z = 2 })
				K.burst(p, r * 2.6, RED, 0.6, { z = 1.5 })
				K.crack(g, r * 1.2, GOLD, 1.6, { cool = RED })
				U.ground(g, STILL.shock, DAWN, r * 0.5, r * 3.2, 0.42, { still = true, res = 1024, bright = 2.4 })
				U.sprite(g + UP * 12 * s.z, F.petals, GOLD, r * 1.8, r * 2.4, 1.1, { bright = 2.2 })
				s.shake(1.2)
			end)
		end,
	}
end
