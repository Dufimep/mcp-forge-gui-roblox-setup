-- StarterPlayer.StarterPlayerScripts.Client.StrikeFxB (ModuleScript)
-- The strikes of the guardians behind the Spirit Gate, painted with the brushes of StrikeFx.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local V, STILL, INK, WHITE, UP, rnd, polar = U.V, U.STILL, U.INK, U.WHITE, U.UP, U.rnd, U.polar
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad

return function(S, B)
	local at, spot, reach, spray, cut, thrust, slam, shot, whirl = B.at, B.spot, B.reach, B.spray, B.cut, B.thrust, B.slam, B.shot, B.whirl

	-- a disc standing upright across the way of the blow
	local function gate(s, p, tex, c, from, to, life, o)
		Fx.Flat(CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0), tex, c, from, to, life, o or { bright = 1.8 })
	end

	-- 15. Hollow Reaper: a scythe that pulls what it cuts, and small flames that leave the wounded.
	local function soul(s, from, high)
		local side = rnd(-1, 1)
		shot(s, from, from + UP * (high or 12) * s.z + s.right * side * 4 * s.z, 0.6, { tex = V.flame, size = 2.4, c = s.c1, trail = 0.7, fade = 0.3 })
	end
	S.reaper = {
		function(s)
			cut(s, -14, { size = reach(s) * 2.3, tex = V.crescent, life = 0.34, spin = -95 })
			cut(s, -14, { size = reach(s) * 1.7, life = 0.24, spin = -95, echo = false })
			soul(s, at(s, 9, 2, 3))
		end,
		function(s)
			cut(s, 166, { size = reach(s) * 2.3, tex = V.crescent, life = 0.36, spin = -110, travel = -3 })
			for i = -1, 1 do
				local far = at(s, 15, i * 6, 3)
				U.line(far, at(s, 5, i * 1.5, 3), 0.3 * s.z, s.hue, 0.24, { draw = 0.6, hold = 0.4 })
			end
		end,
		function(s)
			-- the hook goes out and comes home with whatever it found
			local len = reach(s)
			local tip = thrust(s, len, 0, { ring = V.crescent, wide = 11 })
			Fx.After(0.12, function()
				shot(s, tip, at(s, 4, 0, 3), 0.16, { tex = V.crescent, size = 9, spin = -500, trail = 2.4 })
				U.ground(at(s, 6), V.vortex, s.hue, 14 * s.z, 5 * s.z, 0.34, { spin = -300 })
			end)
			s.shake(0.35)
		end,
		function(s)
			for i, x in ipairs(s.hits) do
				Fx.After(x.t, function()
					local r = reach(s, i)
					cut(s, i % 2 == 0 and 172 or 8, { size = r * 2.1, tex = V.crescent, spin = -460, travel = 0, front = 0, up = i - 2, life = 0.34, echo = false })
					soul(s, polar(s.o, i * 2.1, r * 0.8, 1), 9)
				end)
			end
			U.ground(s.o, V.disk, s.hue, reach(s) * 1.2, reach(s) * 2, 0.5, { spin = -260, alpha = 0.3 })
			s.shake(0.4)
		end,
		function(s)
			local p, r = spot(s), reach(s)
			U.ground(p, V.seal, s.hue, r * 2.3, r * 1.3, 0.6, { spin = -120, hold = 0.6, res = 512, alpha = 0.15 })
			U.gather(p + UP * 5 * s.z, r, 0.4, { c1 = s.c1, c2 = s.hue, rate = s.low and 30 or 70 })
			for i = 1, s.low and 4 or 8 do
				Fx.After(0.03 * i, function()
					soul(s, polar(p, i * 2.4, r * rnd(0.4, 0.9), 0.5), 16)
				end)
			end
			Fx.After(s.hits[2].t, function()
				-- one stroke, wide as the field
				local c = p + UP * 4 * s.z
				Fx.Sweep(CFrame.lookAt(c, c + s.dir), V.crescent, s.def, r * 1.5, r * 2.7, 0.42, { spin = -170 })
				Fx.Sweep(CFrame.lookAt(c, c + s.dir) * CFrame.Angles(0, pi, 0), V.slash, s.def, r * 1.4, r * 2.4, 0.34, { spin = -170 })
				slam(s, p, r, { shake = 1, dust = rgb(120, 140, 150), tex = V.flame })
			end)
		end,
	}

	-- 16. Gale Dancer: two fans, never still; the wind does the cutting.
	local function gust(s, from, to, w)
		U.line(from, to, (w or 0.4) * s.z, s.hue, 0.26, { draw = 0.35, hold = 0.3 })
		U.sprite(to, V.crescent, s.c1, 2 * s.z, 7 * s.z, 0.24, { spin = 60, bright = 1.6 })
	end
	S.fan = {
		function(s)
			local side = s.odd and 1 or -1
			for i = -2, 2 do
				local d = CFrame.Angles(0, rad(i * 10), 0) * s.dir
				gust(s, at(s, 2, side * 2, 3.4), s.o + d * reach(s) + UP * (3 + math.abs(i)) * s.z, 0.3)
			end
			cut(s, side * 24, { size = reach(s) * 1.4, tex = V.crescent, life = 0.24 })
		end,
		function(s)
			cut(s, 34, { size = reach(s) * 1.9, tex = V.crescent, life = 0.28 })
			Fx.After(s.hits[2].t, function()
				cut(s, 146, { size = reach(s) * 1.9, tex = V.crescent, life = 0.28 })
				spray(s, at(s, 9, 0, 3), 8, 30, { tex = V.leaf })
			end)
		end,
		function(s)
			for i, x in ipairs(s.hits) do
				Fx.After(x.t, function()
					local p, r = spot(s, i), reach(s, i)
					for side = -1, 1, 2 do
						-- two wings of a butterfly
						Fx.Flat(CFrame.new(p + UP * (2 + i) * s.z) * CFrame.Angles(0, i * 1.1, side * 0.35), V.petal, side == 1 and s.c1 or s.hue, r * 0.5, r * 1.5, 0.3, { spin = side * 240, bright = 1.5 })
					end
					U.ground(p, V.ring, s.hue, r * 0.6, r * 1.9, 0.28, {})
				end)
			end
			s.shake(0.25)
		end,
		function(s)
			for i, x in ipairs(s.hits) do
				Fx.After(math.max(0, x.t - 0.03), function()
					local from, len = at(s, 2, (i - 2.5) * 2.6, 3 + i % 2), reach(s, i)
					shot(s, from, from + s.dir * len, 0.2, { tex = V.crescent, size = 7 + i, spin = 700, trail = 1.8 })
					U.ground(at(s, 8 + i * 4, (i - 2.5) * 2.6), V.streak, s.hue, 6 * s.z, 15 * s.z, 0.3, { alpha = 0.2 })
				end)
			end
			s.shake(0.3)
		end,
		function(s)
			local p, r = spot(s), reach(s)
			whirl(s, p, r * 0.9, 20 * s.z, 0.75, { turn = -900 })
			for i = 1, s.low and 3 or 6 do
				Fx.After(i * 0.05, function()
					local a0 = i * 1.1
					shot(s, polar(p, a0, r, 2), polar(p, a0 + 2.2, r * 0.7, 14 * s.z), 0.36, { tex = V.leaf, size = 2.4, spin = 600, trail = 1.1 })
				end)
			end
			Fx.After(s.hits[#s.hits].t, function()
				slam(s, p, r, { shake = 0.9, crack = V.vortex, tex = V.leaf })
				U.beam(p, 44 * s.z, 9 * s.z, 0.5, s.hue, { from = 0.3 })
			end)
		end,
	}

	-- 17. Prism Archon: one ray goes in, seven come out.
	local BOW = { rgb(255, 92, 120), rgb(255, 170, 70), rgb(255, 236, 110), rgb(110, 255, 150), rgb(90, 220, 255), rgb(120, 130, 255), rgb(226, 110, 255) }
	local function facet(s, p, size, c)
		U.sprite(p, V.gleam, c, size * 0.5 * s.z, size * 1.4 * s.z, 0.24, { bright = 2, rot = rnd(-20, 20), z = 1 })
		U.sprite(p, V.shard, WHITE, size * 0.3 * s.z, size * 0.8 * s.z, 0.3, { spin = 90, bright = 1.8, z = 1.4 })
	end
	S.prism = {
		function(s)
			local tip = thrust(s, reach(s), 0, { wide = 7 })
			for i = 1, 3 do
				U.line(tip, tip + (CFrame.Angles(0, rad(-34 + i * 17), 0) * s.dir) * 7 * s.z, 0.25 * s.z, BOW[i * 2], 0.24, { draw = 0.4 })
			end
		end,
		function(s)
			local from, mid, len = at(s, 1, 0, 3.6), at(s, 7, 0, 3.6), reach(s)
			U.line(from, mid, 0.7 * s.z, WHITE, 0.24, { draw = 0.2 })
			facet(s, mid, 6, s.c1)
			for i = 1, 7 do
				Fx.After(0.04, function()
					local d = CFrame.Angles(0, rad((i - 4) * 4.6), 0) * s.dir
					U.line(mid, s.o + d * len + UP * 2.4 * s.z, 0.45 * s.z, BOW[i], 0.32, { draw = 0.3, hold = 0.4 })
				end)
			end
		end,
		function(s)
			local p, r = spot(s), reach(s)
			for i = 1, s.low and 4 or 7 do
				local g = polar(p, i * 2.4, r * 0.2 + r * 0.7 * (i % 3) / 2)
				Fx.After(i * 0.02, function()
					Fx.Element.spike(g, (6 + i % 3 * 2) * s.z, s.c1, BOW[i], Enum.Material.Neon)
				end)
			end
			slam(s, p, r, { shake = 0.45, crack = V.shatter })
		end,
		function(s)
			for i, x in ipairs(s.hits) do
				Fx.After(math.max(0, x.t - 0.04), function()
					local len, side = reach(s, i), (i - 3) * 3.4
					local from = at(s, 1, side, 9)
					facet(s, from, 4, BOW[i + 1])
					U.line(from, at(s, 0, side * 0.6, 0.6) + s.dir * len, 0.8 * s.z, BOW[i + 1], 0.3, { draw = 0.25, hold = 0.4 })
					U.ground(at(s, 0, side * 0.6) + s.dir * len * 0.7, V.gleam, BOW[i + 1], 4 * s.z, 12 * s.z, 0.32, { alpha = 0.2 })
				end)
			end
			s.shake(0.35)
		end,
		function(s)
			local len = reach(s)
			local mouth = at(s, 4, 0, 6)
			U.gather(mouth, 12 * s.z, 0.26, { c1 = s.c1, c2 = s.hue, rate = s.low and 40 or 90 })
			for i = 1, 6 do
				local a = i / 6 * pi * 2
				local p = mouth + s.right * math.cos(a) * 6 * s.z + UP * math.sin(a) * 6 * s.z
				U.line(p, mouth, 0.3 * s.z, BOW[i], 0.3, { draw = 0.6, hold = 0.7 })
			end
			Fx.After(0.28, function()
				local far = s.o + s.dir * len + UP * 2 * s.z
				U.line(mouth, far, 3.4 * s.z, s.hue, 0.5, { draw = 0.14, hold = 0.5 })
				for i = 1, 7 do
					local off = s.right * (i - 4) * 1.5 * s.z
					U.line(mouth, far + off * 2.4, 0.5 * s.z, BOW[i], 0.6, { draw = 0.18, hold = 0.45 })
				end
				for i = 1, 4 do
					gate(s, mouth:Lerp(far, i / 4.6), i % 2 == 0 and V.seal or V.ring, BOW[i + 2], 4 * s.z, (24 - i * 3) * s.z, 0.45, { spin = 70, bright = 1.8 })
				end
				slam(s, s.o + s.dir * len * 0.82, 12 * s.z, { shake = 1.1, crack = V.shatter })
			end)
		end,
	}

	-- 18. Crimson Countess: a needle, a bow, a rose where the heart was.
	local ROSE = rgb(255, 56, 92)
	local function rose(s, p, r, life)
		for ring = 1, 2 do
			for i = 1, 5 do
				local d = polar(Vector3.zero, (i + ring * 0.5) / 5 * pi * 2, 1)
				local q = p + d * r * (ring == 1 and 0.3 or 0.6) + UP * (0.4 + ring * 0.08)
				Fx.Flat(CFrame.lookAt(q, q + d), V.petal, ring == 1 and s.c1 or ROSE, r * 0.2, r * (ring == 1 and 0.6 or 0.95), life or 0.6, { hold = 0.5, bright = 1.4, under = false })
			end
		end
	end
	S.crimson = {
		function(s)
			local tip = thrust(s, reach(s), 0.3, { wide = 6, life = 0.2 })
			spray(s, tip, 5, 24, { tex = V.petal, c1 = ROSE })
		end,
		function(s)
			local tip = thrust(s, reach(s), -0.5, { wide = 7, life = 0.2, up = 2.4 })
			gate(s, tip, V.petal, ROSE, 2 * s.z, 9 * s.z, 0.3, { spin = 50, bright = 1.5 })
		end,
		function(s)
			for i, x in ipairs(s.hits) do
				Fx.After(x.t, function()
					local r = reach(s, i)
					cut(s, i % 2 == 0 and 186 or -6, { size = r * 2, spin = -380, travel = 0, front = 0, up = i - 2, life = 0.32, echo = false })
					Fx.Burst(polar(s.o, i * 2, r * 0.7, 3), { tex = V.petal, c1 = ROSE, c2 = s.c2, size = 1.5 * s.z, count = 7, speed = 20, life = 0.9, gravity = -8, drag = 2, emit = 0.3 })
				end)
			end
			s.shake(0.3)
		end,
		function(s)
			for i, x in ipairs(s.hits) do
				Fx.After(x.t, function()
					local len = reach(s, i)
					local y, z = 2 + (i * 1.7) % 3.4, ((i * 5) % 7 - 3) * 0.9
					U.line(at(s, 1, z * 0.3, 3.4), at(s, 0, z, y) + s.dir * len, 0.5 * s.z, i % 2 == 0 and s.c1 or ROSE, 0.2, { draw = 0.25, hold = 0.3 })
					U.sprite(at(s, 0, z, y) + s.dir * len, V.gleam, s.c1, 2 * s.z, 8 * s.z, 0.18, { bright = 2 })
				end)
			end
			s.shake(0.35)
		end,
		function(s)
			local p, r = spot(s, 2), reach(s, 2)
			U.ground(p, V.disk, s.c2, r * 1.2, r * 2, 0.7, { spin = 120, hold = 0.6, res = 512, alpha = 0.25 })
			for i = 0, 5 do
				-- six needles from above, inwards
				Fx.After(0.05 + i * 0.045, function()
					local g = polar(p, i / 6 * pi * 2, r * 0.85)
					U.line(g + UP * 26 * s.z + (g - p) * 0.4, g:Lerp(p, 0.55), 0.6 * s.z, i % 2 == 0 and s.hue or ROSE, 0.42, { draw = 0.35, hold = 0.55 })
				end)
			end
			Fx.After(s.hits[2].t, function()
				rose(s, p, r, 0.75)
				slam(s, p, r, { shake = 1, crack = V.claw, dust = rgb(190, 90, 110), tex = V.petal })
				U.beam(p, 46 * s.z, 8 * s.z, 0.5, ROSE, { from = 0.3 })
			end)
		end,
	}

	-- 19. Glacier Wyrm King: an axe the size of winter.
	local function berg(s, p, r, n)
		for i = 1, n do
			local g = polar(p, i * 2.4, r * math.sqrt(i / n) * 0.85)
			Fx.After(i * 0.012, function()
				Fx.Element.spike(g, (12 - i * 0.6) * s.z, s.c1, s.hue, Enum.Material.Glass)
			end)
		end
	end
	S.wyrm = {
		function(s)
			cut(s, s.odd and 78 or 102, { size = 24 * s.k * s.z, up = 4, front = 5, life = 0.32 })
			Fx.After(s.hits[1].t, function()
				local p, r = spot(s), reach(s)
				slam(s, p, r, { shake = 0.5, tex = V.snow })
				berg(s, p, r * 0.8, 4)
			end)
		end,
		function(s)
			cut(s, 170, { size = reach(s) * 2.3, life = 0.38, spin = -90 })
			for i = -3, 3 do
				Fx.After((i + 3) * 0.02, function()
					local d = CFrame.Angles(0, rad(i * 16), 0) * s.dir
					Fx.Element.spike(s.o + d * reach(s) * 0.85, (7 - math.abs(i)) * s.z, s.c1, s.hue, Enum.Material.Glass)
				end)
			end
			s.shake(0.35)
		end,
		function(s)
			local r = reach(s)
			cut(s, 4, { size = r * 2.2, tex = V.crescent, spin = -420, travel = 0, front = 0, up = -1.6, life = 0.42 })
			U.ground(s.o, V.snow, s.c1, r, r * 2.1, 0.6, { spin = 60, hold = 0.35 })
			for i = 1, 6 do
				spray(s, polar(s.o, i, r * 0.8, 1), 3, 24, { tex = V.snow, dir = UP, spread = 50 })
			end
			s.shake(0.5)
		end,
		function(s)
			local len, from = reach(s), at(s, 2, 0, 5)
			for i = 1, s.low and 7 or 13 do
				Fx.After(0.03 + i * 0.026, function()
					local d = CFrame.Angles(0, rad(rnd(-18, 18)), 0) * s.dir
					U.line(from, from + d * len - UP * 3 * s.z, rnd(0.8, 1.6) * s.z, i % 2 == 0 and s.hue or s.c1, 0.22, { draw = 0.4 })
					Fx.Burst(from + d * len * rnd(0.4, 0.9) - UP * 2 * s.z, { tex = V.snow, c1 = WHITE, c2 = s.c1, size = 2 * s.z, count = 3, speed = 24, life = 0.6, dir = d, spread = 40, emit = 0.6 })
					if i % 4 == 0 then
						Fx.Element.spike(s.o + d * len * i / 14, 6 * s.z, s.c1, s.hue, Enum.Material.Glass)
					end
				end)
			end
			s.shake(0.4)
		end,
		function(s)
			local p, r = spot(s), reach(s)
			U.ground(p, V.snow, s.hue, r * 0.6, r * 2.2, 1, { spin = 40, hold = 0.6, res = 512, alpha = 0.15 })
			cut(s, 90, { size = 44 * s.k * s.z, up = 8, front = 7, life = 0.4 })
			Fx.After(s.hits[1].t, function()
				slam(s, p, r, { shake = 1.1, tex = V.snow, dust = rgb(214, 236, 255) })
				berg(s, p, r, s.low and 7 or 13)
			end)
			Fx.After(s.hits[2].t, function()
				local far = reach(s, 2)
				U.ground(s.o, V.ring, s.c1, far, far * 2.1, 0.5, { res = 512 })
				U.sphere(p + UP * 5 * s.z, r, far * 2, 0.45, s.hue, { mat = U.FIELD, t0 = 0.4 })
				s.shake(0.7)
			end)
		end,
	}

	-- 20. Chrono Monarch: the blow lands, then the moment repeats it.
	local GOLD, TEAL = rgb(255, 214, 110), rgb(70, 240, 226)
	local function dial(s, p, r, life, hands, standing)
		local base = standing and CFrame.lookAt(p, p + s.dir) * CFrame.Angles(pi / 2, 0, 0) or CFrame.new(p + UP * 0.5)
		Fx.Flat(base, STILL.clock, TEAL:Lerp(WHITE, 0.25), r * 1.6, r * 2.1, life, { spin = 60, hold = 0.6, alpha = 0.1, under = false, res = 1024, bright = 2.2 })
		Fx.Flat(base * CFrame.new(0, 0.05, 0), V.ring, GOLD, r * 1.6, r * 2.1, life, { hold = 0.6, alpha = 0.1, under = false })
		for i = 1, hands or 2 do
			local len = r * (i == 1 and 0.9 or 0.6)
			Fx.Run(life * 0.9, function(a)
				local ang = -a * pi * 2 * (i == 1 and 2 or 0.6)
				local d = (base * CFrame.Angles(0, ang, 0)).LookVector
				if a * 20 % 1 < 0.5 then
					U.line(base.Position + UP * 0.2, base.Position + UP * 0.2 + d * len, 0.35 * s.z, i == 1 and GOLD or WHITE, 0.08, {})
				end
			end)
		end
	end
	S.chrono = {
		function(s)
			cut(s, s.odd and -18 or 198, { size = reach(s) * 2.1, c1 = GOLD, c2 = s.c2 })
			dial(s, at(s, 9, 0, 3.4), 4 * s.z, 0.26, 1, true)
		end,
		function(s)
			cut(s, 24, { size = reach(s) * 2, c1 = GOLD, c2 = s.c2 })
			Fx.After(s.hits[2].t, function()
				-- the same cut again, in the colour of a memory
				Fx.Flat(s.face * CFrame.new(0, 0, -1.5 * s.z) * CFrame.Angles(0, 0, rad(24)), V.slash, TEAL, reach(s) * 1.5, reach(s) * 2.2, 0.36, { spin = -60, travel = 4, bright = 1.8 })
				spray(s, at(s, 10, 0, 3), 6, 24, { tex = V.star, c1 = TEAL })
			end)
		end,
		function(s)
			local len = reach(s)
			local from, to = at(s, 3, 0, 3.4), at(s, 0, 0, 3.4) + s.dir * len
			shot(s, from, to, 0.18, { tex = V.disk, size = 8, spin = 700, trail = 2.4, c = GOLD, done = function()
				gate(s, to, V.ring, GOLD, 3 * s.z, 14 * s.z, 0.26)
				shot(s, to, from, 0.18, { tex = V.disk, size = 8, spin = -900, trail = 2.4, c = TEAL })
			end })
			s.shake(0.35)
		end,
		function(s)
			dial(s, s.o, reach(s), 0.6, 2)
			for i, x in ipairs(s.hits) do
				Fx.After(x.t, function()
					local r = reach(s, i)
					for k = 0, 2 do
						local d = polar(Vector3.zero, (i * 3 + k * 4) / 12 * pi * 2, 1)
						U.line(s.o + d * 3 * s.z + UP * 3 * s.z, s.o + d * r + UP * 3 * s.z, 0.6 * s.z, k == 0 and TEAL or GOLD, 0.24, { draw = 0.25, hold = 0.3 })
					end
				end)
			end
			s.shake(0.4)
		end,
		function(s)
			local p, r = spot(s), reach(s)
			dial(s, p, r, 0.9, 2)
			U.sphere(p + UP * 5 * s.z, r * 2.2, r * 1.2, 0.42, TEAL, { mat = U.FIELD, t0 = 0.35 })
			for i = 1, 12 do
				-- twelve blades of light wait in the air ...
				local g = polar(p, i / 12 * pi * 2, r * 0.95, 5 * s.z)
				if not s.low or i % 2 == 0 then
					U.sprite(g, V.gleam, i % 3 == 0 and TEAL or GOLD, 2 * s.z, 6 * s.z, 0.48, { hold = 0.8, bright = 1.9 })
					Fx.After(s.hits[#s.hits].t - 0.03, function()
						-- ... and all fall in the same instant
						U.line(g, p + UP * 2, 0.7 * s.z, i % 3 == 0 and TEAL or GOLD, 0.26, { draw = 0.3, hold = 0.3 })
					end)
				end
			end
			Fx.After(s.hits[#s.hits].t, function()
				slam(s, p, r, { shake = 1.2, crack = V.shatter, tex = V.star, c1 = GOLD })
				U.beam(p, 56 * s.z, 10 * s.z, 0.55, GOLD, { from = 0.3 })
			end)
		end,
	}
end
