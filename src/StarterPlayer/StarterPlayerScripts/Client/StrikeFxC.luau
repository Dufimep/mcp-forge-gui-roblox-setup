-- StarterPlayer.StarterPlayerScripts.Client.StrikeFxC (ModuleScript)
-- The strikes of the Eclipse Sovereign, and what every guardian of the Spirit Gate adds to its blows: the rarer the
-- banner it comes from, the more the world answers. Painted with the brushes of StrikeFx.
local Fx = require(script.Parent.Fx)
local Epic = require(script.Parent.Epic)
local U = require(script.Parent.UltKit)
local V, F, STILL, INK, WHITE, UP, rnd, polar = U.V, U.F, U.STILL, U.INK, U.WHITE, U.UP, U.rnd, U.polar
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local GOLD, DUSK, FIRE = rgb(255, 190, 74), rgb(142, 52, 255), rgb(255, 120, 36)

-- 1..4: Wandering Spirits, their rarest, the limited ones, the Crown of the Eclipse
local TIER = { reaper = 1, fan = 1, prism = 2, crimson = 3, wyrm = 3, chrono = 3, eclipse = 4 }
-- the great sign each of the rare ones writes on the ground
local SIGN = { prism = STILL.sigil, crimson = STILL.sigil, wyrm = STILL.sigil, chrono = STILL.clock, eclipse = STILL.crownseal }
-- the film that rolls behind its blade
local WAKE = { prism = F.star, crimson = F.petals, wyrm = F.crystal, chrono = F.star, eclipse = F.flame }

return function(S, B)
	local at, spot, reach, spray, cut, slam = B.at, B.spot, B.reach, B.spray, B.cut, B.slam

	-- a black sun with its burning rim
	local function sun(p, size, life, o)
		o = o or {}
		U.sprite(p, V.glow, o.halo or FIRE, size * 2, size * 2.7, life, { bright = 1.7, alpha = 0.3, hold = 0.6, z = -1 })
		U.sprite(p, F.eclipse, GOLD, size * (o.from or 0.7) * 1.5, size * 1.6, life, { bright = 2.8, hot = 0.8, hold = 0.72, z = o.z or 0.4, spin = o.spin or 30 })
	end
	-- a cut with two edges: the shadow goes first, the light follows it
	local function twin(s, roll, size, o)
		o = o or {}
		local cf = s.face * CFrame.new(0, (o.up or 0) * s.z, -(o.front or 1.5) * s.z) * CFrame.Angles(0.3 * math.abs(math.cos(rad(roll))) ^ 2, 0, rad(roll))
		Fx.Flat(cf * CFrame.new(0, -0.15, 0), F.crescent, INK, size * 0.9, size * 1.12, 0.42, { spin = o.spin or -70, travel = 3, bright = 1, hold = 0.3, res = 512, alpha = 0.05 })
		cut(s, roll, { size = size, c1 = rgb(255, 238, 190), c2 = GOLD, spin = o.spin or -70, front = o.front, up = o.up, life = 0.34 })
		Fx.Flat(cf * CFrame.new(0, 0.3, 0), F.crescent, DUSK, size * 0.95, size * 1.3, 0.46, { spin = (o.spin or -70) * 1.1, travel = 4.5, bright = 2, hold = 0.2, res = 512, alpha = 0.15 })
	end
	-- a spear of dusk with a gold point that comes down and stands a moment
	local function spear(s, p, high, fall)
		local lean = s.dir * -high * 0.35
		U.line(p + UP * high + lean, p, 0.9 * s.z, DUSK, fall + 0.16, { draw = 0.35, hold = 0.5 })
		Fx.After(fall * 0.5, function()
			U.line(p + UP * high * 0.4 + lean * 0.4, p, 0.5 * s.z, GOLD, 0.24, { draw = 0.2, hold = 0.4 })
			Fx.Body(p + UP * 1.5, 4.2 * s.z, "fire", rgb(255, 238, 190), GOLD, { single = true, life = 0.4 })
			U.ground(p, STILL.shock, GOLD, 2 * s.z, 10 * s.z, 0.3, { bright = 2.2 })
		end)
	end

	-- 21. Eclipse Sovereign: every blow is a piece of the same eclipse.
	S.eclipse = {
		function(s)
			twin(s, s.odd and -20 or 196, reach(s) * 2.5)
			spray(s, at(s, 9, 0, 3), 6, 34, { tex = V.gleam, c1 = WHITE, c2 = GOLD })
		end,
		function(s)
			twin(s, 28, reach(s) * 2.2)
			Fx.After(s.hits[2] and s.hits[2].t or 0.12, function()
				twin(s, 152, reach(s) * 2.4, { spin = 80 })
				U.sprite(at(s, 10, 0, 4), F.star, GOLD, 8 * s.z, 15 * s.z, 0.3, { bright = 3, z = 1 })
			end)
			s.shake(0.35)
		end,
		function(s)
			-- the corona runs once round it
			local r = reach(s, #s.hits)
			U.ground(s.o, STILL.crownseal, GOLD, r * 1.3, r * 2.1, 0.7, { spin = 120, res = 1024, bright = 2.6, hold = 0.45 })
			for i, x in ipairs(s.hits) do
				Fx.After(x.t, function()
					cut(s, i % 2 == 0 and 184 or -4, { size = r * 2.2, c1 = rgb(255, 238, 190), c2 = i % 2 == 0 and DUSK or GOLD, spin = -430, travel = 0, front = 0, up = i - 1.5, life = 0.36, echo = false })
					for k = 1, s.low and 2 or 4 do
						local a = (k / 4 + i / 12) * pi * 2
						U.sprite(polar(s.o, a, r * 0.85, 4 * s.z), F.flame, k % 2 == 0 and GOLD or FIRE, 7 * s.z, 11 * s.z, 0.42, { wide = 0.7, bright = 2.8, hot = 0.8 })
					end
				end)
			end
			sun(s.o + UP * 13 * s.z - s.dir * 4 * s.z, 9 * s.z, 0.6)
			s.shake(0.45)
		end,
		function(s)
			-- dusk falls, spear after spear, along the way ahead
			local n = #s.hits
			sun(at(s, 5, 0, 17), 12 * s.z, 0.9)
			for i, x in ipairs(s.hits) do
				local p, r = spot(s, i), reach(s, i)
				Fx.After(math.max(0, x.t - 0.08), function()
					for k = -1, 1 do
						if k == 0 or not s.low then
							spear(s, p + s.right * k * r * 0.55 + s.dir * math.abs(k) * -2, 30 * s.z, 0.1)
						end
					end
				end)
				Fx.After(x.t + 0.02, function()
					slam(s, p, r * (i == n and 1 or 0.7), { shake = 0.4, c1 = rgb(255, 238, 190), c2 = GOLD, style = "fire", crack = V.fissure, dust = rgb(120, 84, 150) })
				end)
			end
		end,
		function(s)
			-- Totality: the light goes out of the place, and comes back all at once
			local p, r = spot(s), reach(s)
			local last = s.hits[#s.hits].t
			U.ground(p, STILL.crownseal, GOLD, r * 2.6, r * 1.9, last + 0.7, { spin = -80, res = 1024, bright = 2.8, hold = 0.72 })
			U.ground(p, V.glow, INK, r * 2.2, r * 2.6, last + 0.5, { bright = 1, hold = 0.7, alpha = 0.1, y = 0.24 })
			sun(p + UP * 11 * s.z, 17 * s.z, last + 0.12, { from = 0.4, spin = 60 })
			U.gather(p + UP * 11 * s.z, r * 1.2, last * 0.9, { c1 = GOLD, c2 = DUSK, rate = s.low and 30 or 90 })
			for i = 1, s.low and 3 or 6 do
				Fx.After(0.04 + i * 0.05, function()
					local g = polar(p, i / 6 * pi * 2, r * 0.9)
					U.beam(g, 26 * s.z, 3 * s.z, last - i * 0.04 + 0.1, i % 2 == 0 and GOLD or DUSK, { from = 0.2, hold = 0.7, alpha = 0.2 })
				end)
			end
			Fx.After(last, function()
				slam(s, p, r, { shake = 1.6, c1 = rgb(255, 240, 200), c2 = GOLD, style = "fire", crack = V.shatter, dust = rgb(110, 76, 140) })
				U.sprite(p + UP * 9 * s.z, F.implode, DUSK, r * 2.4, r * 2.8, 0.7, { bright = 2.8, z = 1 })
				U.beam(p, 84 * s.z, 17 * s.z, 0.75, GOLD, { from = 0.3, hold = 0.35 })
				U.beam(p, 84 * s.z, 5 * s.z, 0.6, WHITE, { from = 0.3, hold = 0.3, bright = 1.6 })
				for i = 1, 8 do
					local d = polar(Vector3.zero, i / 8 * pi * 2, 1)
					U.line(p + d * 3 + UP * 2, p + d * r * 1.7 + UP * 2, 0.9 * s.z, i % 2 == 0 and DUSK or GOLD, 0.45, { draw = 0.16, hold = 0.35 })
				end
			end)
		end,
	}

	-- What the Gate adds --------------------------------------------------------------------------------------------
	-- tier 1: the blade leaves a second colour in the air. 2: and a film of its own rolls with it. 3: the ground bears its
	-- sign and the last blow of the combo calls the spirit itself, giant. 4: all of it, larger, and the day goes dark.
	local grand = {}
	grand.TIER = TIER
	function grand.strike(s, move)
		local tier = TIER[s.def.id]
		if not tier then
			return
		end
		local x = move.hits[1]
		local far = x.front or (x.line or x.range or x.r or 12) * 0.5
		Fx.After(x.t, function()
			local p = at(s, math.min(far, 16), 0, 4)
			U.sprite(p, F.star, s.c1:Lerp(WHITE, 0.4), (5 + tier) * s.z, (9 + tier * 1.6) * s.z, 0.24, { bright = 2.8, z = 1.2, rot = rnd(0, 60) })
			if tier >= 2 and not s.low then
				local wake = WAKE[s.def.id]
				for i = -1, 1, 2 do
					U.sprite(at(s, math.min(far, 14) * 0.8, i * (5 + tier), 4), wake, i == 1 and s.hue or s.c1, (6 + tier) * s.z, (11 + tier * 2) * s.z, 0.45, { bright = 2.4, hot = 0.8, rot = wake == F.flame and i * -34 or rnd(0, 360), z = -0.5 })
				end
			end
			if tier >= 3 then
				Fx.Burst(p, { tex = V.streak, c1 = WHITE, c2 = s.hue, size = 3 * s.z, count = s.low and 4 or 9, speed = 74, life = 0.26, gravity = 0, drag = 7, dir = s.dir, spread = 60 })
			end
		end)
		if tier >= 3 and move.step >= 3 then
			U.ground(s.o, SIGN[s.def.id], s.hue, 8 * s.z, (17 + tier * 2 + s.stage) * s.z, 0.7, { spin = 90, res = 1024, bright = 2.4, hold = 0.4, alpha = 0.1 })
		end
	end
	-- the end of a combo
	function grand.last(s, move, p)
		local tier = TIER[s.def.id]
		if not tier or tier < 2 then
			return
		end
		local r = (9 + tier * 2) * s.z
		U.beam(p, (40 + tier * 14) * s.z, (4 + tier * 1.5) * s.z, 0.6, s.hue, { from = 0.25, hold = 0.3 })
		if SIGN[s.def.id] then
			U.ground(p, SIGN[s.def.id], s.hue, r, r * 2.2, 1, { spin = -70, res = 1024, bright = 2.6, hold = 0.45 })
		end
		if tier >= 3 then
			for i = 1, s.low and 2 or 2 + tier do
				Fx.After(0.05 + i * 0.05, function()
					local g = polar(p, i * 2.4 + 0.6, r * rnd(0.7, 1.1), rnd(1, 4))
					Fx.Body(g, r * 0.42, s.def.fx, s.c1, s.c2, { single = true, life = 0.5 })
				end)
			end
			s.shake(0.8)
		end
	end
	-- The ultimate of a banner guardian is fought under its own sky. x: the cast; ult: Config.Ults[id]
	function grand.ult(x, ult)
		local tier = TIER[x.def.id]
		if not tier or tier < 2 or x.low then
			return
		end
		local c, life = x.center, x.time
		local sign, r = SIGN[x.def.id], ult.radius
		-- across from the camera: a sky in its colours, and its sign written into it
		local back = c - x.right * (66 + tier * 4) - x.dir * 4 + UP * (24 + tier * 2)
		U.sprite(back - x.right * 8, STILL.dome, x.hue, 150 + tier * 16, 170 + tier * 20, life + 0.2, { hold = 0.86, fadeIn = 0.12, bright = 1.5, alpha = 0.12, wide = 1.7 })
		U.sprite(back, sign, x.c1:Lerp(x.hue, 0.35), 44 + tier * 8, 62 + tier * 10, life, { hold = 0.86, fadeIn = 0.14, bright = 2.2, spin = 50, alpha = 0.1 })
		U.ground(c, sign, x.hue, r * 1.4, r * 2.7, life, { spin = -60, hold = 0.8, res = 1024, bright = 2.2, alpha = 0.15, y = 0.5 })
		-- the blow that ends it
		local at, share = 0, 0
		for _, h in ipairs(ult.hits) do
			if h.share > share then
				at, share = h.t, h.share
			end
		end
		x.at(at, function()
			if x.mine then
				Epic.Lines(x.c1:Lerp(WHITE, 0.4), 0.3 + tier * 0.08, 0.8)
				Epic.Edge(x.hue, 0.24 + tier * 0.05, 0.7)
			end
			U.ground(c, STILL.shock, x.c1:Lerp(WHITE, 0.4), r * 0.8, r * 4.4, 0.55, { res = 1024, bright = 2.6, hold = 0.2 })
			for i = 1, tier * 3 do
				Fx.After(0.05 + i * 0.045, function()
					local g = polar(c, i * 2.4, r * rnd(0.55, 1.15), rnd(2, 9))
					Fx.Body(g, r * rnd(0.26, 0.4), x.def.fx, x.c1, x.c2, { single = i % 3 ~= 0, life = rnd(0.55, 0.8) })
				end)
			end
			if tier >= 3 then
				for i = 1, 8 do
					Fx.After(0.12 + i * 0.03, function()
						local g = polar(c, i / 8 * pi * 2, r * 1.1)
						U.beam(g, 70 + tier * 16, 7 + tier * 1.5, 0.7, i % 2 == 0 and x.c1 or x.hue, { from = 0.2, hold = 0.35 })
					end)
				end
			end
		end)
		if tier >= 4 then
			-- the day comes back with a second wave
			x.at(at + 0.42, function()
				U.ground(c, STILL.shock, GOLD, r, r * 5.5, 0.7, { res = 1024, bright = 2.6, hold = 0.2 })
				U.sprite(c + UP * 16, F.star, GOLD, r * 1.6, r * 2.8, 0.4, { bright = 3, z = 3 })
				x.shake(3)
			end)
		end
	end
	return grand
end
