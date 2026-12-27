-- StarterPlayer.StarterPlayerScripts.Client.UltFxC (ModuleScript)
-- Ultimates of the guardians behind the Spirit Gate: reaper, fan, prism, crimson, wyrm, chrono, eclipse. The caster's guardian,
-- giant, performs each one; times match Config.Ults[id].hits.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local V, INK, WHITE, UP, rnd, polar, span, smooth, back = U.V, U.INK, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth, U.back
local rgb = Color3.fromRGB
local pi = math.pi

local F = {}

local function facing(pos, dir)
	return CFrame.lookAt(pos, pos + dir)
end
local function stand(x, behind, up)
	return facing(x.origin - x.dir * (behind or 9) + UP * (up or 1), x.dir)
end
local function level(p, turn, roll)
	return CFrame.new(p) * CFrame.Angles(0, turn or 0, roll or 0)
end

-- 15. Hollow Reaper - Harvest of Souls: candles are lit round the field, and put out in one stroke ----------------------
function F.reaper(x)
	x.anim("ultPoint")
	x.sound("ulti_reaper", 1, 0.85)
	x.grade({ tint = rgb(196, 236, 226), sat = -0.55, bright = -0.16, contrast = 0.2 })
	local c, dir = x.center, x.dir
	local pale = rgb(190, 255, 232)
	local g = U.giant(x, 32, 2.6, function(t)
		-- it does not walk; it is simply nearer each time you look
		local near = math.floor(math.min(t, 1.2) / 0.4) / 3
		return facing(c - dir * (34 - 16 * near) + UP * (3 + 6 * smooth(span(t, 1.3, 1.7)) - 6 * span(t, 1.72, 1.82)), dir)
	end)
	g.act("cast", 0.75)
	U.ground(c, V.seal, x.hue, 20, 72, 2.4, { spin = -90, hold = 0.72, res = 512, alpha = 0.15 })
	U.ground(c, V.glow, INK, 40, 84, 2.3, { hold = 0.8, bright = 1, alpha = 0.15, res = 512, y = 0.22 })
	for i = 1, x.low and 7 or 13 do
		local p = polar(c, i / (x.low and 7 or 13) * pi * 2, 24 + (i % 2) * 6)
		local lit = 0.12 + i * 0.05
		x.at(lit, function()
			local life = 1.8 - lit
			U.sprite(function(a)
				return p + UP * (4 + math.sin(a * 9 + i) * 0.5)
			end, V.flame, x.c1, 5, 6.5, life, { hold = 0.96, bright = 1.9 })
			U.beam(p, 9, 3, life, x.hue, { from = 0.4, hold = 0.95, alpha = 0.4 })
		end)
	end
	for i = 0, 5 do
		x.at(0.3 + i * 0.2, function()
			-- each toll drags them closer
			U.ground(c, V.ring, i % 2 == 0 and x.hue or pale, 62, 14, 0.45, { hold = 0.7, res = 512 })
			for k = 0, 4 do
				local a = i * 0.7 + k / 5 * pi * 2
				U.line(polar(c, a, 30, 5), polar(c, a + 0.5, 6, 3), 0.6, k % 2 == 0 and x.c1 or x.hue, 0.34, { draw = 0.6, hold = 0.5 })
			end
			x.sound("slam", 0.6 + i * 0.03, 0.3)
			x.shake(0.5)
		end)
	end
	x.at(1.45, function()
		g.act("strike3", 0.7)
		U.gather(c + UP * 10, 34, 0.34, { c1 = x.c1, c2 = x.hue, rate = 110, width = 0.4 })
	end)
	x.at(1.8, function()
		for k = 0, 1 do
			local cf = level(c + UP * (6 + k * 3), k * pi, 0.1)
			Fx.Flat(cf, V.crescent, x.hue, 60, 100, 0.62, { spin = -260, hold = 0.45, res = 512, bright = 1.8 })
			Fx.Flat(cf * CFrame.new(0, 0.5, 0), V.slash, WHITE, 54, 88, 0.44, { spin = -260, hold = 0.35, res = 512, alpha = 0.15 })
		end
		U.shock(x, c, 34, { dust = rgb(150, 178, 176), rock = rgb(60, 80, 90), flashColor = pale, flash = 0.55, shake = 3.3, stop = 0.14, tex = V.flame })
		x.impact(0.14)
		x.sound("ult_boom", 0.85, 0.7)
		-- what was harvested goes up
		for i = 1, x.low and 6 or 14 do
			local p = polar(c, i * 2.4, 5 + i * 1.7, 2)
			x.at(1.8 + i * 0.02, function()
				local ribbon = U.trail(x.c1, x.hue, 1.6, 0.4)
				Fx.Run(0.75, function(a)
					ribbon.move(p + UP * a * a * 46 + polar(Vector3.zero, a * 6 + i, 3))
				end, ribbon.kill)
			end)
		end
	end)
end

-- 16. Gale Dancer - Eye of the Typhoon: she dances on the wind until the wind is a wall ---------------------------------
function F.fan(x)
	x.anim("ultHover")
	x.sound("ulti_fan", 1, 0.85)
	x.grade({ tint = rgb(214, 255, 246), sat = -0.05, bright = -0.06, contrast = 0.1 })
	local c, dir = x.center, x.dir
	local g = U.giant(x, 27, 2.6, function(t)
		local a = smooth(t / 1.6) * pi * 2.5
		local r = 22 - 20 * smooth(span(t, 1.1, 1.6))
		local p = polar(c - dir * 0, a + 1.4, r, 4 + 14 * smooth(span(t, 0.9, 1.6)) - 15 * span(t, 1.68, 1.8))
		local d = c - Vector3.new(p.X, c.Y, p.Z)
		return facing(p, d.Magnitude > 3 and d.Unit or dir)
	end)
	g.act("whirl", 0.7)
	U.ground(c, V.vortex, x.hue, 26, 78, 2.2, { spin = -900, hold = 0.75, res = 512, alpha = 0.12 })
	for i = 0, 9 do
		x.at(0.3 + i * 0.13, function()
			local f = i / 9
			if i % 3 == 0 then
				g.act(i % 2 == 0 and "fan" or "whirl", 1.3)
			end
			-- the funnel grows a storey at every step of the dance
			for k = 0, 1 do
				Fx.Flat(level(c + UP * (2 + f * 34), k * pi + i, rnd(-0.1, 0.1)), k == 0 and V.crescent or V.slash, k == 0 and x.c1 or x.hue, 24 + f * 26, 34 + f * 34, 1.1, { spin = -640, hold = 0.55, res = 512, alpha = 0.12, fadeIn = 0.1 })
			end
			local a = i * 2.1
			U.line(polar(c, a, 30, 3), polar(c, a + 1.3, 12, 12), 0.6, i % 2 == 0 and x.c1 or x.hue, 0.32, { draw = 0.5, hold = 0.4 })
			Fx.Burst(polar(c, a, 18, 4), { tex = V.leaf, c1 = x.c1, c2 = x.hue, size = 1.7, count = 6, speed = 40, life = 0.9, gravity = 16, drag = 1.5 })
			x.sound("swing", 1.15 + f * 0.4, 0.4)
			x.shake(0.35)
		end)
	end
	x.at(1.5, function()
		g.act("strike3", 0.8)
	end)
	x.at(1.8, function()
		U.shock(x, c, 33, { dust = rgb(220, 246, 240), rock = rgb(90, 150, 150), flashColor = rgb(230, 255, 250), flash = 0.5, shake = 3.2, stop = 0.12, tex = V.leaf })
		x.impact(0.12)
		x.sound("ult_boom", 1.1, 0.6)
		for i = 0, 7 do
			-- eight fans of wind, thrown outward
			local d = polar(Vector3.zero, i / 8 * pi * 2, 1)
			Fx.Flat(facing(c + d * 10 + UP * 6, d), V.crescent, i % 2 == 0 and x.c1 or x.hue, 18, 34, 0.7, { travel = 42, hold = 0.4, bright = 1.7 })
		end
		U.beam(c, 120, 34, 0.9, x.hue, { from = 0.4, hold = 0.3 })
		for i = 1, 3 do
			Fx.Burst(c + UP * 9 * i, { tex = V.leaf, c1 = WHITE, c2 = x.hue, size = 2, count = 16, speed = 56, life = 1.4, gravity = -6, drag = 2 })
		end
	end)
end

-- 17. Prism Archon - Seven Lights: seven crystals, seven colours, and the white they make together ----------------------
local BOW = { rgb(255, 92, 120), rgb(255, 170, 70), rgb(255, 236, 110), rgb(110, 255, 150), rgb(90, 220, 255), rgb(120, 130, 255), rgb(226, 110, 255) }
function F.prism(x)
	x.anim("ultHover")
	x.sound("ulti_prism", 1, 0.9)
	x.grade({ tint = rgb(246, 224, 255), sat = 0.05, bright = -0.14, contrast = 0.14 })
	local o, c, dir = x.origin, x.center, x.dir
	local g = U.giant(x, 34, 2.7, function(t)
		return facing(o - dir * 10 + UP * (2 + 8 * smooth(t / 1.4) - 6 * span(t, 1.84, 1.94)), dir)
	end)
	g.act("raise", 0.8)
	local heart = c + UP * 26
	U.ground(c, V.shatter, x.hue, 20, 74, 2.4, { spin = 30, hold = 0.75, res = 512, alpha = 0.3 })
	for i = 1, 7 do
		local a = i / 7 * pi * 2
		local p = polar(c, a, 25)
		x.at(0.12 + i * 0.05, function()
			local h = U.model("icecluster", 11)
			h.tint(BOW[i], 0.8, U.NEON)
			local life = 1.95 - (0.12 + i * 0.05)
			U.actor(h, life, function(_, k)
				h.put(CFrame.new(p) * CFrame.Angles(0, a + k * 2, 0), math.max(0.05, back(span(k * life, 0, 0.25))), 0.1)
			end, function()
				Fx.Burst(p + UP * 5, { tex = V.shard, c1 = WHITE, c2 = BOW[i], size = 2, count = 9, speed = 46, life = 0.8, gravity = -30 })
			end)
		end)
		x.at(0.45 + (i - 1) * 0.17, function()
			local top = p + UP * 10
			U.line(top, heart, 1.1, BOW[i], 1.9 - (0.45 + (i - 1) * 0.17), { draw = 0.12, hold = 0.9 })
			local spot = polar(c, a + 2.4, 5 + i * 2)
			U.line(heart, spot, 1.3, BOW[i], 0.4, { draw = 0.3, hold = 0.4 })
			U.ground(spot, V.gleam, BOW[i], 6, 22, 0.45, {})
			U.beam(spot, 26, 7, 0.4, BOW[i], { from = 0.3 })
			x.sound("crit", 0.8 + i * 0.09, 0.4)
			x.shake(0.5)
		end)
	end
	U.orb(heart, function(a)
		return 2 + 9 * smooth(a)
	end, 1.88, x.c1, x.hue, { tex = V.shatter, spin = 160, back = rgb(90, 40, 140) })
	x.at(1.6, function()
		g.act("strike3", 0.8)
	end)
	x.at(1.9, function()
		U.line(heart, c, 6, WHITE, 0.5, { draw = 0.1, hold = 0.4 })
		U.shock(x, c, 35, { dust = rgb(240, 226, 255), rock = rgb(150, 110, 200), flashColor = WHITE, flash = 0.65, shake = 3.5, stop = 0.14, tex = V.shard, crack = false })
		U.ground(c, V.shatter, x.c1, 44, 86, 1, { hold = 0.3, res = 512, y = 0.8 })
		x.impact(0.13)
		x.sound("ult_boom", 1.2, 0.65)
		for i = 1, 7 do
			-- the colours leave as they came: seven rings, seven roads
			x.at(1.9 + i * 0.03, function()
				U.ground(c, V.ring, BOW[i], 10 + i * 4, 62 + i * 8, 0.65, { res = 512, alpha = 0.1 })
				local side = x.right * (i - 4) * 4
				U.line(o + dir * 6 + side * 0.4 + UP * 1.2, o + dir * 72 + side * 1.6 + UP * 1.2, 1.1, BOW[i], 0.8, { draw = 0.12, hold = 0.4 })
			end)
		end
		U.beam(c, 130, 40, 0.9, x.c1, { from = 0.5, hold = 0.3 })
	end)
end

-- 18. Crimson Countess - Red Masquerade: a dance for the whole field, and the last figure is a rose ----------------------
function F.crimson(x)
	x.anim("ultFlurry", 0.7)
	x.sound("ulti_crimson", 1, 0.95)
	x.grade({ tint = rgb(255, 190, 200), sat = -0.3, bright = -0.17, contrast = 0.2 })
	local c, dir = x.center, x.dir
	local red, dark = rgb(255, 46, 84), rgb(150, 8, 40)
	-- a moon of the right colour
	U.sprite(c + dir * 60 + UP * 62, V.glow, dark, 80, 96, 2.6, { hold = 0.85, bright = 1.3, alpha = 0.35, z = -4 })
	U.sprite(c + dir * 60 + UP * 62, V.disk, red, 40, 46, 2.6, { hold = 0.88, spin = 40, bright = 1.6, z = -2 })
	local steps = {}
	for i = 0, 13 do
		steps[i] = polar(c, i * 2.6, i % 2 == 0 and 24 or 15)
	end
	local g = U.giant(x, 28, 2.7, function(t)
		if t > 1.55 then
			local k = smooth(span(t, 1.55, 1.75))
			return facing((c - dir * 20):Lerp(c - dir * 6, span(t, 1.8, 1.92)) + UP * (16 * k - 15 * span(t, 1.8, 1.92)), dir)
		end
		-- from partner to partner
		local k = math.clamp(t / 0.11, 0, 12.9)
		local i = math.floor(k)
		local p = steps[i]:Lerp(steps[i + 1], smooth(k - i))
		local look = c - p
		return facing(p + UP * 2, Vector3.new(look.X, 0, look.Z).Unit)
	end)
	g.act("flurry", 1)
	U.ground(c, V.disk, red, 24, 70, 2, { spin = 200, hold = 0.75, res = 512, alpha = 0.25 })
	for i = 0, 12 do
		x.at(0.25 + i * 0.1, function()
			local a0, b0 = steps[i], steps[i + 1]
			U.line(a0 + UP * 6, b0 + UP * 6, 0.9, i % 2 == 0 and x.c1 or red, 0.4, { draw = 0.25, hold = 0.45 })
			U.line(a0:Lerp(c, 0.2) + UP * 8, c + (c - a0) * 0.5 + UP * 3, 0.5, WHITE, 0.24, { draw = 0.2, hold = 0.35 })
			Fx.Burst(b0 + UP * 5, { tex = V.petal, c1 = red, c2 = dark, size = 2, count = 8, speed = 32, life = 1.2, gravity = -9, drag = 2, emit = 0.35 })
			if i % 2 == 0 then
				x.sound("swing", 1.25 + rnd(-0.1, 0.1), 0.4)
			end
			x.shake(0.35)
		end)
	end
	x.at(1.62, function()
		g.act("lunge", 1.5)
		U.gather(c + UP * 6, 30, 0.26, { c1 = x.c1, c2 = red, rate = 110, width = 0.4 })
	end)
	x.at(1.9, function()
		U.line(c - dir * 34 + UP * 10, c + dir * 40 + UP * 4, 1.6, WHITE, 0.7, { draw = 0.1, hold = 0.4 })
		-- the rose
		for ringNo = 1, 3 do
			x.at(1.9 + ringNo * 0.045, function()
				for i = 1, 5 + ringNo do
					local d = polar(Vector3.zero, (i + ringNo * 0.5) / (5 + ringNo) * pi * 2, 1)
					local q = c + d * ringNo * 9 + UP * (0.8 + (3 - ringNo) * 0.3)
					Fx.Flat(CFrame.lookAt(q, q + d + UP * (0.7 - ringNo * 0.2)), V.petal, ringNo % 2 == 0 and x.c1 or red, 5, 18 + ringNo * 5, 0.95, { hold = 0.5, bright = 1.5, res = 512 })
				end
			end)
		end
		U.shock(x, c, 34, { dust = rgb(220, 130, 150), rock = rgb(110, 20, 40), flashColor = rgb(255, 160, 176), flash = 0.55, shake = 3.3, stop = 0.13, tex = V.petal })
		x.impact(0.13)
		x.sound("ult_boom", 1, 0.7)
		U.beam(c, 110, 30, 0.9, red, { from = 0.4, hold = 0.3 })
		for i = 1, 3 do
			Fx.Burst(c + UP * 7 * i, { tex = V.petal, c1 = red, c2 = x.c1, size = 2.4, count = 18, speed = 50, life = 1.7, gravity = -7, drag = 2, emit = 0.4 })
		end
	end)
end

-- 19. Glacier Wyrm King - World of Ice: three peaks, then the axe, and the field is a lake ------------------------------
function F.wyrm(x)
	x.anim("ultSlam")
	x.sound("ulti_wyrm", 1, 0.95)
	x.grade({ tint = rgb(206, 230, 255), sat = -0.3, bright = -0.06, contrast = 0.14 })
	local o, c, dir = x.origin, x.center, x.dir
	local deep = rgb(60, 140, 232)
	local g = U.giant(x, 40, 2.9, function(t)
		return facing(o - dir * (12 - 6 * smooth(t / 1.6)) + UP * (1 + 12 * smooth(span(t, 1.3, 1.75)) - 12 * span(t, 1.86, 2)), dir)
	end)
	g.act("smash", 1)
	U.ground(c, V.snow, x.hue, 24, 92, 2.7, { spin = 40, hold = 0.8, res = 512, alpha = 0.15 })
	local acc = 0
	Fx.Run(2.6, function(_, dt)
		acc += dt * (x.low and 18 or 50)
		while acc >= 1 do
			acc -= 1
			Fx.Burst(polar(c, rnd(0, 6.28), rnd(0, 44), rnd(10, 30)), { tex = V.snow, c1 = WHITE, c2 = x.c1, size = 0.9, count = 1, speed = 9, life = 1.5, gravity = -12, emit = 0.5 })
		end
	end)
	-- the wyrm itself, under the ice
	local head = U.model("dragonhead", 12)
	head.tint(deep, 0.75, U.NEON)
	local ribbon = U.trail(x.c1, deep, 7, 0.6)
	U.actor(head, 1.7, function(_, a)
		local function path(k)
			return polar(c, k * 7.5, 34 - 14 * k, 5 + math.sin(k * 13) * 5 + 26 * k * k)
		end
		local p = path(a)
		head.mid(CFrame.lookAt(p, path(a + 0.02)), 1, span(a, 0.9, 1))
		ribbon.move(p)
	end, ribbon.kill)
	for i = 0, 2 do
		x.at(0.45 + i * 0.4, function()
			g.act(i == 2 and "raise" or "stomp", 1.2)
			local p = polar(c, i * 2.1 + 0.6, 12)
			for k = 0, x.low and 2 or 4 do
				x.at(0.45 + i * 0.4 + k * 0.03, function()
					local h = U.model("icecluster", k == 0 and 22 or rnd(8, 14))
					h.tint(k % 2 == 0 and rgb(104, 176, 236) or deep, 0.75)
					local q = k == 0 and p or polar(p, k * 1.6, 8)
					local rot = CFrame.Angles(rnd(-0.16, 0.16), rnd(0, 6), rnd(-0.16, 0.16))
					local life = 2 - (0.45 + i * 0.4 + k * 0.03)
					U.actor(h, life, function(_, a)
						h.put(CFrame.new(q) * rot, math.max(0.05, back(span(a * life, 0, 0.22))), 0.05)
					end, function()
						Fx.Burst(q + UP * 5, { tex = V.shard, c1 = WHITE, c2 = x.c2, size = 2.2, count = 9, speed = 52, life = 0.9, gravity = -34 })
					end)
				end)
			end
			U.shock(x, p, 15, { shake = 1.4, stop = 0, flash = false, dust = rgb(226, 242, 255), tex = V.snow, debris = false })
			x.sound("ult_ice", 1.1 - i * 0.1, 0.45)
		end)
	end
	x.at(2, function()
		U.disc(c, 6, 46, 0.9, rgb(190, 228, 255), { mat = U.GLASS, t0 = 0.35, hold = 0.6, grow = 0.25, h = 0.3 })
		U.shock(x, c, 40, { dust = rgb(236, 247, 255), rock = rgb(170, 214, 250), flashColor = rgb(226, 242, 255), flash = 0.65, shake = 4, stop = 0.15, tex = V.shard })
		x.impact(0.15)
		x.sound("ult_boom", 0.8, 0.8)
		for i = 1, x.low and 6 or 12 do
			local p = polar(c, i / 12 * pi * 2 * (x.low and 2 or 1), 30)
			x.at(2 + i * 0.012, function()
				U.beam(p, rnd(24, 44), 9, 0.6, i % 2 == 0 and x.c1 or deep, { from = 0.25, hold = 0.3 })
				Fx.Element.spike(p, rnd(14, 22), x.c1, deep, Enum.Material.Glass)
			end)
		end
		U.ground(c, V.shatter, x.hue, 50, 100, 1.1, { hold = 0.35, res = 512, y = 0.8 })
		U.beam(c, 140, 40, 1, x.hue, { from = 0.5, hold = 0.35 })
	end)
end

-- 20. Chrono Monarch - The Last Second: the sky is a clock; it stops; everything that should have happened, does ----------
function F.chrono(x)
	x.anim("ultHover")
	x.sound("ulti_chrono", 1, 1)
	x.grade({ tint = rgb(255, 240, 206), sat = -0.15, bright = -0.12, contrast = 0.14 })
	local o, c, dir = x.origin, x.center, x.dir
	local gold, teal = rgb(255, 210, 100), rgb(66, 232, 220)
	local T = 2.1
	local g = U.giant(x, 38, 3, function(t)
		return facing(o - dir * 14 + UP * (3 + 9 * smooth(t / 1.4) - 9 * span(t, 1.95, 2.1)), dir)
	end)
	g.act("hold", 0.8)
	-- the face of the clock, over the field and in the sky behind it
	U.ground(c, V.seal, teal, 30, 84, 2.7, { spin = 30, hold = 0.8, res = 512, alpha = 0.2 })
	U.ground(c, V.ring, gold, 40, 92, 2.7, { hold = 0.8, res = 512, alpha = 0.1, y = 0.6 })
	local sky = c + dir * 46 + UP * 34
	local standing = CFrame.lookAt(sky, sky - dir) * CFrame.Angles(pi / 2, 0, 0)
	Fx.Flat(standing, V.seal, teal, 40, 74, 2.5, { spin = -40, hold = 0.85, res = 512, alpha = 0.25, fadeIn = 0.1 })
	Fx.Flat(standing * CFrame.new(0, 0.2, 0), V.ring, gold, 50, 82, 2.5, { hold = 0.85, res = 512, alpha = 0.1, fadeIn = 0.1 })
	-- its hands: they run, then they stop a moment before the end
	for i, hand in ipairs({ { 30, 2.4, gold }, { 20, 0.7, WHITE } }) do
		U.part("block", T, function(p, a)
			local run = math.min(a * T, 1.8) / 1.8
			local ang = -smooth(run) * pi * 2 * hand[2] + i
			p.Color, p.Material, p.Transparency = hand[3], U.NEON, 0.05 + 0.95 * (1 - span(a, 0, 0.1)) + 0.9 * span(a, 0.97, 1)
			p.Size = Vector3.new(1.3, 0.4, hand[1])
			p.CFrame = CFrame.new(c + UP * (1.2 + i * 0.4)) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -hand[1] / 2)
		end)
	end
	x.at(0.4, function()
		U.sphere(c + UP * 6, 80, 20, 0.5, teal, { mat = U.FIELD, t0 = 0.2 })
		x.sound("slam", 0.5, 0.6)
		x.shake(0.7)
	end)
	for i = 0, 11 do
		x.at(0.7 + i * 0.09, function()
			-- twelve hours, twelve swords, each held in the air where it was thrown
			local a = i / 12 * pi * 2
			local p = polar(c, a, 32, 15)
			U.ground(polar(c, a, 34), V.gleam, i % 3 == 0 and teal or gold, 4, 13, 0.4, {})
			local h = U.model("blade", 17)
			h.tint(i % 3 == 0 and teal or gold, 0.6, U.NEON)
			local life = T - (0.7 + i * 0.09)
			U.actor(h, life, function(_, k)
				local t = k * life
				local fall = span(t, life - 0.1, life) ^ 2
				local at = p:Lerp(c + UP * 3, fall)
				local grown = math.max(0.05, back(span(t, 0, 0.16)))
				h.mid(CFrame.lookAt(at, c + UP * 3) * CFrame.Angles(-pi / 2, 0, 0), grown, 0.05)
			end)
			U.line(p, c + UP * 4, 0.25, i % 3 == 0 and teal or gold, 0.22, { draw = 0.4, hold = 0.4 })
			x.sound("crit", 0.9 + i * 0.03, 0.28)
			x.shake(0.25)
		end)
	end
	x.at(1.8, function()
		-- silence
		x.flash(rgb(255, 246, 220), 0.35, 0.12)
		x.hitStop(0.12)
		g.act("smash", 2.2)
		U.ground(c, V.ripple, teal, 90, 20, 0.3, { res = 512, hold = 0.7 })
	end)
	x.at(2.1, function()
		U.shock(x, c, 42, { dust = rgb(255, 240, 206), rock = rgb(150, 120, 60), flashColor = rgb(255, 246, 214), flash = 0.7, shake = 4, stop = 0.16, tex = V.star, crack = false })
		U.ground(c, V.shatter, gold, 50, 108, 1.1, { hold = 0.35, res = 512, y = 0.8 })
		x.impact(0.16)
		x.sound("ult_boom", 0.9, 0.8)
		for i = 0, 11 do
			local d = polar(Vector3.zero, i / 12 * pi * 2, 1)
			U.line(c + d * 6 + UP * 2, c + d * 58 + UP * 2, 1.2, i % 3 == 0 and teal or gold, 0.75, { draw = 0.14, hold = 0.4 })
		end
		U.beam(c, 150, 46, 1, gold, { from = 0.5, hold = 0.35 })
		U.beam(c, 150, 14, 0.7, WHITE, { from = 0.5, hold = 0.3, bright = 1.4, z = 1 })
		U.sphere(c + UP * 6, 10, 96, 0.6, teal, { mat = U.FIELD, t0 = 0 })
		for i = 1, 4 do
			Fx.Burst(c + UP * 5 * i, { tex = i % 2 == 0 and V.star or V.gleam, c1 = gold, c2 = teal, size = 2, count = 16, speed = 56, life = 1.4, gravity = -6, drag = 2 })
		end
	end)
end

-- 21. Eclipse Sovereign - The Day That Ended: the sun rises over the field, something steps before it, and the day is over -
function F.eclipse(x)
	local FILM, STILL = U.F, U.STILL
	local gold, dusk, fire = rgb(255, 196, 84), rgb(142, 52, 255), rgb(255, 116, 34)
	x.anim("ultHover")
	x.sound("ulti_eclipse", 1, 1)
	x.grade({ tint = rgb(255, 220, 190), sat = -0.1, bright = -0.2, contrast = 0.2 })
	local o, c, dir = x.origin, x.center, x.dir
	local T = 2.45
	local g = U.giant(x, 42, 3.4, function(t)
		-- it stands behind the caster with the sun at its back, and at the end it falls on the field with the night
		return facing(o - dir * (18 - 10 * smooth(span(t, 2.1, 2.45))) + UP * (4 + 11 * smooth(t / 1.6) - 13 * span(t, 2.28, 2.45) ^ 2), dir)
	end)
	g.act("hold", 0.7)
	-- first light: a sun behind the field, brighter than anything
	local high = c + UP * 46 - dir * 2
	U.sprite(high, V.glow, fire, 40, 74, T + 0.1, { bright = 1.8, hold = 0.9, alpha = 0.25, fadeIn = 0.15, z = -3 })
	U.sprite(high, V.rays, gold, 40, 92, 1.2, { bright = 2, hold = 0.5, spin = 30, alpha = 0.2, z = -2 })
	-- the moon slides over it; what is left of the day is a burning ring
	x.at(0.3, function()
		U.sprite(high, FILM.eclipse, gold, 40, 62, T - 0.2, { bright = 2.8, hot = 0.6, hold = 0.94, spin = 24, z = 1 })
		U.beam(c, 130, 26, T - 0.2, dusk, { from = 0.2, hold = 0.86, alpha = 0.45 })
		x.shake(1)
	end)
	U.ground(c, V.glow, INK, 60, 104, T + 0.4, { hold = 0.8, bright = 1, res = 512, y = 0.24, alpha = 0.1 })
	U.ground(c, STILL.crownseal, gold, 30, 92, T + 0.5, { spin = 70, hold = 0.85, res = 1024, bright = 2.6, y = 0.6 })
	U.gather(c + UP * 6, 40, 2.1, { c1 = gold, c2 = dusk, rate = x.low and 30 or 90 })
	-- eight swords leave the ring, one after another
	for i = 0, 7 do
		x.at(0.55 + i * 0.16 - 0.14, function()
			local a = i * 2.4
			local p = polar(c, a, 9 + (i % 3) * 8)
			U.dropBlade(x, "blade", p, 24, 0.14, 1.1, { c1 = i % 2 == 0 and gold or dusk, c2 = i % 2 == 0 and fire or dusk, high = 52, tilt = 1.4, land = function()
				Fx.Body(p + UP * 3, 11, "fire", rgb(255, 238, 190), i % 2 == 0 and gold or dusk, { life = 0.55 })
				U.ground(p, STILL.shock, i % 2 == 0 and gold or dusk, 6, 34, 0.35, { res = 512, bright = 2.4 })
				U.ground(p, V.fissure, gold, 12, 22, 1.4, { hold = 0.5, res = 512, cool = INK })
				x.shake(1.1)
			end })
			x.sound("blow_fire", 0.8 + i * 0.04, 0.4)
		end)
	end
	x.at(2.05, function()
		-- the ring closes. For a moment there is nothing at all
		g.act("smash", 2)
		x.flash(rgb(16, 4, 30), 0.9, 0.42)
		U.sprite(high, FILM.implode, dusk, 70, 70, 0.7, { bright = 2.8, z = 3 })
		U.line(high, c, 5, gold, 0.42, { draw = 0.8, hold = 0.9 })
		x.sound("riser", 1.8, 0.6)
	end)
	x.at(T, function()
		U.shock(x, c, 46, { c1 = rgb(255, 240, 204), c2 = gold, dust = rgb(150, 104, 170), rock = rgb(70, 44, 90), flashColor = rgb(255, 236, 190), flash = 0.8, shake = 5, stop = 0.18, tex = V.gleam, style = "eclipse" })
		x.impact(0.18)
		x.sound("ult_boom", 0.75, 1)
		U.ground(c, V.shatter, gold, 56, 122, 1.4, { hold = 0.4, res = 512, y = 0.8, cool = dusk })
		U.beam(c, 170, 58, 1.1, gold, { from = 0.4, hold = 0.4 })
		U.beam(c, 170, 18, 0.8, WHITE, { from = 0.4, hold = 0.3, bright = 1.6, z = 1 })
		U.sphere(c + UP * 6, 12, 120, 0.7, dusk, { mat = U.FIELD, t0 = 0 })
		-- two cuts across the whole field, one of light and one of shadow
		for i = -1, 1, 2 do
			local cf = CFrame.lookAt(c + UP * 12, c + UP * 12 + dir) * CFrame.Angles(0, 0, i * 0.7)
			Fx.Flat(cf * CFrame.Angles(pi / 2, 0, 0), FILM.cut, i == 1 and gold or dusk, 90, 140, 0.5, { bright = 2.8, hold = 0.3, res = 1024, hot = 1 })
		end
		for i = 0, 11 do
			local d = polar(Vector3.zero, i / 12 * pi * 2, 1)
			U.line(c + d * 8 + UP * 2, c + d * 66 + UP * 2, 1.6, i % 2 == 0 and dusk or gold, 0.8, { draw = 0.14, hold = 0.4 })
		end
		for i = 1, 5 do
			Fx.Burst(c + UP * 5 * i, { tex = i % 2 == 0 and V.star or V.gleam, c1 = gold, c2 = dusk, size = 2.2, count = 16, speed = 62, life = 1.5, gravity = -6, drag = 2 })
		end
	end)
end

return F
