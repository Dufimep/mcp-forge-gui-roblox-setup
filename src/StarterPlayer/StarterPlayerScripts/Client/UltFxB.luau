-- StarterPlayer.StarterPlayerScripts.Client.UltFxB (ModuleScript)
-- Ultimates 8-14: tengu, colossus, solar, lunar, celestial, asura, kirin. The caster's guardian, giant,
-- performs each one; times match Config.Ults[id].hits.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local V, WHITE, UP, rnd, polar, span, smooth, back = U.V, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth, U.back
local rgb = Color3.fromRGB
local pi = math.pi

local F = {}

local function facing(pos, dir)
	return CFrame.lookAt(pos, pos + dir)
end
local function stand(x, behind, up)
	return facing(x.origin - x.dir * (behind or 9) + UP * (up or 1), x.dir)
end

-- 8. Night Tengu - Crow Eclipse: a murder of crows drags the light down into a black sun -----------------------
function F.tengu(x)
	x.anim("ultPoint")
	x.sound("ulti_tengu", 1, 0.85)
	x.grade({ tint = rgb(206, 180, 255), sat = -0.45, bright = -0.17, contrast = 0.2 })
	local c = x.center
	local core = c + UP * 14
	local g = U.giant(x, 29, 2.6, function(t)
		return facing(c - x.dir * 26 + UP * (6 + 12 * smooth(t / 1.4)), x.dir)
	end)
	g.act("cast", 0.7)
	local T = 1.8
	local function size(t)
		return 14 * back(span(t, 0.05, 0.45)) * (1 - span(t, 1.5, 1.7) ^ 2) + 0.3
	end
	for i, look in ipairs({ { 1, rgb(4, 0, 10), Enum.Material.SmoothPlastic, 0 }, { 1.14, x.c1, U.FIELD, 0.1 } }) do
		U.part("ball", T, function(p, a)
			local s = math.max(0.3, size(a * T) * look[1])
			p.Color, p.Material, p.Transparency = look[2], look[3], look[4]
			p.Size = Vector3.new(s, s, s)
			p.CFrame = CFrame.new(core)
		end)
	end
	Fx.Flat(CFrame.new(core) * CFrame.Angles(0.5, 0, 0.2), V.disk, x.c1, 10, 50, T - 0.1, { spin = 900, hold = 0.9, res = 512, fadeIn = 0.1, alpha = 0.15 })
	U.sprite(core, V.glow, rgb(130, 60, 255), 20, 60, T, { alpha = 0.5, hold = 0.9, fadeIn = 0.1 })
	-- crows and feathers spiralling in
	for i = 1, x.low and 5 or 11 do
		local h = U.figure("Summons", "crow", 5)
		h.tint(rgb(30, 14, 52), 0.7)
		local a0, r0, y0 = i / 11 * pi * 2, rnd(22, 34), rnd(6, 26)
		local trail = U.trail(x.c1, rgb(30, 10, 60), 1.6, 0.35)
		U.actor(h, 1.7, function(_, a)
			local k = a * a
			local p = polar(core, a0 + a * 9, r0 * (1 - k) + 5 * (1 - a), (y0 - 14) * (1 - k))
			local ahead = polar(core, a0 + a * 9 + 0.2, r0 * (1 - k), (y0 - 14) * (1 - k))
			h.mid(CFrame.lookAt(p, ahead + Vector3.new(0, 0.01, 0)) * CFrame.Angles(0, 0, -0.5), 1 - 0.6 * k, math.max(1 - span(a, 0, 0.1), span(a, 0.94, 1)))
			local flap = math.sin(a * 60 + i) * 34
			h.rig:turn("WingR", 0, 0, -flap)
			h.rig:turn("WingL", 0, 0, flap)
			trail.move(p)
		end, trail.kill)
	end
	for i = 0, 8 do
		x.at(0.3 + i * 0.12, function()
			U.ground(c, V.ripple, x.c1, 72 - i * 3, 16, 0.45, { alpha = 0.35, res = 512 })
			Fx.Flat(CFrame.new(c + UP * rnd(2, 12)) * CFrame.Angles(rnd(-0.8, 0.8), rnd(0, 6), rnd(-0.8, 0.8)), V.slash, i % 2 == 0 and x.c1 or rgb(70, 30, 120), 18, 30, 0.28, { spin = 180 })
			x.shake(0.4 + i * 0.06)
		end)
	end
	x.at(1.45, function()
		g.act("smash", 1.5)
	end)
	x.at(1.8, function()
		U.shock(x, c, 33, { c2 = rgb(120, 60, 220), dust = rgb(160, 130, 200), rock = rgb(60, 40, 90), flashColor = rgb(226, 200, 255), flash = 0.65, shake = 3.4, stop = 0.13 })
		x.impact(0.13)
		x.sound("ult_boom", 0.85, 0.7)
		U.sphere(core, 4, 78, 0.65, rgb(120, 60, 220), { t0 = 0.4 })
		U.sphere(core, 4, 88, 0.55, x.c1, { mat = U.FIELD, t0 = 0 })
		U.sprite(core, V.shatter, x.c1, 40, 90, 0.7, { spin = 20, hold = 0.35 })
		Fx.Burst(core, { tex = V.leaf, c1 = rgb(60, 40, 90), c2 = rgb(20, 10, 36), emit = 0, size = 2.2, count = 40, speed = 60, life = 1.6, gravity = -8, drag = 2 })
	end)
end

-- 9. Iron Colossus - Mountain Fall: it drops a mountain, then stamps on it -----------------------------------------
function F.colossus(x)
	x.anim("ultSlam")
	x.sound("ulti_colossus", 1, 0.85)
	x.grade({ tint = rgb(255, 232, 206), sat = -0.25, bright = -0.09, contrast = 0.1 })
	local c = x.center
	local g = U.giant(x, 34, 2.7, function()
		return stand(x, 9, 1)
	end)
	for i, when in ipairs({ 0.4, 0.8 }) do
		x.at(when - 0.18, function()
			g.act("strike3", 1)
		end)
		x.at(when, function()
			local n = x.low and 5 or 9
			for k = 1, n do
				local p = polar(c, k / n * pi * 2 + i, 6 + i * 8)
				local h = U.model("spire", rnd(9, 14))
				local rot = CFrame.Angles(rnd(-0.3, 0.3), rnd(0, 6), rnd(-0.3, 0.3))
				U.actor(h, 1.3, function(_, a)
					local up = a < 0.12 and back(a / 0.12) or 1 - span(a, 0.8, 1)
					h.put(CFrame.new(p - UP * h.height * (1 - up)) * rot, 1)
				end)
				Fx.Debris(p, x.c2, Enum.Material.Slate, 2, 1.4)
			end
			U.ground(c, V.fissure, x.c1, 20, 44 + i * 10, 1.2, { hold = 0.5, res = 512 })
			U.ground(c, V.ring, x.c1, 8, 44 + i * 8, 0.45, { res = 512 })
			x.sound("slam", 0.7, 0.8)
			x.shake(1.8)
		end)
	end
	x.at(1, function()
		g.act("raise", 1.3)
		local h = U.model("mountain", 40)
		U.ground(c, V.ring, x.hue, 66, 24, 0.7, { hold = 0.8, res = 512 })
		-- its underside glows: the shape stays readable against the night
		U.sprite(function(a)
			return c + UP * (110 - 90 * span(a * 0.75, 0.25, 0.7) ^ 3)
		end, V.glow, x.hue, 90, 120, 0.75, { alpha = 0.25, hold = 0.9, fadeIn = 0.2, bright = 1.4, z = -24 })
		U.disc(c, 8, 30, 0.7, rgb(20, 14, 30), { mat = Enum.Material.SmoothPlastic, t0 = 0.45, hold = 0.9 })
		U.actor(h, 1.5, function(_, a)
			local t = a * 1.5
			local fall = span(t, 0.25, 0.7) ^ 3
			h.put(CFrame.new(c + UP * (96 - 98 * fall)) * CFrame.Angles(0, t * 0.6 * (1 - fall), 0), 0.3 + 0.7 * back(span(t, 0, 0.3)), span(t, 1.15, 1.5))
		end)
	end)
	x.at(1.7, function()
		U.shock(x, c, 36, { dust = rgb(226, 214, 200), rock = rgb(120, 112, 110), flashColor = rgb(255, 240, 220), shake = 4, stop = 0.14 })
		x.impact(0.12)
		x.sound("ult_boom", 0.8, 0.8)
		for i = 1, x.low and 8 or 16 do
			Fx.Debris(polar(c, i / 16 * pi * 2, 18), rgb(120, 112, 110), Enum.Material.Slate, 2, 2.6)
		end
		g.act("smash", 1.6)
	end)
	x.at(2.05, function()
		U.shock(x, c, 28, { dust = rgb(226, 214, 200), flash = false, stop = 0, shake = 2.4, crack = false })
		x.sound("slam", 0.6, 0.8)
	end)
end

-- 10. Solar Paladin - Daybreak Judgement: raises a small sun and lets it judge -------------------------------------
function F.solar(x)
	x.anim("ultHover")
	x.sound("ulti_solar", 1, 0.85)
	x.grade({ tint = rgb(255, 232, 186), sat = 0.06, bright = -0.08, contrast = 0.1 })
	local c = x.center
	local g = U.giant(x, 31, 2.8, function(t)
		return facing(c - x.dir * 27 + UP * (3 + 9 * smooth(t)), x.dir)
	end)
	g.act("raise", 0.85)
	local function at(t)
		return c + UP * (12 + 26 * smooth(t / 1) - 34 * span(t, 1.62, 1.95) ^ 3)
	end
	U.ground(c, V.seal, x.c1, 20, 66, 2.2, { spin = 100, hold = 0.75, res = 512, alpha = 0.2 })
	local h = U.model("sun", 30)
	h.glow(rgb(255, 240, 170), x.c2, 0.2, 0.9)
	U.actor(h, 1.95, function(_, a)
		local t = a * 1.95
		h.mid(facing(at(t), -x.dir) * CFrame.Angles(0, 0, t * 1.2), 0.08 + 0.92 * smooth(t / 1.1) - 0.2 * smooth((t - 1.45) / 0.2))
	end)
	for i, s in ipairs({ { V.glow, x.c2, 84, 0.45 }, { V.rays, rgb(255, 236, 160), 116, 0.3 } }) do
		U.sprite(function(a)
			return at(a * 1.95)
		end, s[1], s[2], 14, s[3], 1.95, { alpha = s[4], hold = 0.92, spin = i == 2 and 120 or 0, linear = true })
	end
	for i = 0, 3 do
		x.at(0.5 + i * 0.25, function()
			-- judgement rays walk across the field
			for k = 1, 4 + i do
				local p = polar(c, k / (4 + i) * pi * 2 + i * 0.7, 6 + i * 6)
				U.beam(p, 60, 11, 0.5, x.c2, { from = 0.5, bright = 1.5 })
				U.beam(p, 60, 4, 0.4, x.c1, { from = 0.5, bright = 1.5, z = 0.6 })
				U.ground(p, V.burst, x.c1, 4, 15, 0.35, {})
				Fx.Burst(p + UP, { tex = V.star, c1 = x.c1, c2 = WHITE, size = 1.2, count = 5, speed = 24, life = 0.5, gravity = 14 })
			end
			x.sound("crit", 0.9 + i * 0.05, 0.35)
			x.shake(0.7)
		end)
	end
	x.at(1.55, function()
		g.act("smash", 1.4)
	end)
	x.at(1.95, function()
		U.shock(x, c, 38, { dust = rgb(255, 232, 190), rock = rgb(200, 150, 80), flashColor = rgb(255, 250, 220), flash = 0.75, shake = 3.4, stop = 0.13, tex = V.star })
		x.impact(0.13)
		x.sound("ult_boom", 1, 0.7)
		U.sphere(c + UP * 5, 10, 80, 0.7, x.c2, { t0 = 0.45 })
		U.sphere(c + UP * 5, 8, 56, 0.5, rgb(255, 244, 190), { t0 = 0.4 })
		U.beam(c, 150, 60, 1.1, x.c2, { from = 0.5, hold = 0.35, bright = 1.4 })
		U.beam(c, 150, 20, 0.8, x.c1, { from = 0.5, hold = 0.3, bright = 1.5, z = 2 })
		U.sprite(c + UP * 12, V.rays, x.c1, 40, 130, 0.9, { spin = 50 })
	end)
end

-- 11. Lunar Empress - Moonlit Requiem: six crescents in a slow dance, then the moon answers ---------------------------
function F.lunar(x)
	x.anim("ultPoint")
	x.sound("ulti_lunar", 1, 0.85)
	x.grade({ tint = rgb(214, 204, 255), sat = -0.15, bright = -0.15, contrast = 0.14 })
	local o, c, dir = x.origin, x.center, x.dir
	local moonAt = c + dir * 44 + UP * 42
	local m = U.model("moon", 44)
	m.tint(rgb(150, 136, 214), 0.6, U.NEON)
	m.glow(x.c1, x.c2, 0.3, 0.85)
	U.actor(m, 2.8, function(_, a)
		local t = a * 2.8
		local up = smooth(t / 0.7)
		m.mid(facing(moonAt - UP * 30 * (1 - up), -dir) * CFrame.Angles(0, t * 0.15, 0), 0.5 + 0.5 * up, math.max(1 - span(t, 0, 0.3), span(t, 2.4, 2.8)))
	end)
	U.sprite(moonAt, V.glow, x.hue, 80, 150, 2.8, { alpha = 0.3, hold = 0.8, fadeIn = 0.2, linear = true, bright = 1.3, z = -26 })
	local g = U.giant(x, 30, 2.8, function(t)
		return facing(o - dir * (5 - 10 * smooth(t / 1.6)) + x.right * math.sin(t * 3.4) * 7 + UP * (3 + math.sin(t * 5)), dir)
	end)
	for i = 0, 5 do
		x.at(0.4 + i * 0.2 - 0.12, function()
			g.act(i % 2 == 0 and "strike1" or "strike2", 1.5)
		end)
		x.at(0.4 + i * 0.2, function()
			local cf = facing(o + dir * 4 + UP * (5 + i), dir) * CFrame.Angles(0, (i % 3 - 1) * 0.2, (i % 2 == 0 and 1 or -1) * (0.2 + i * 0.14))
			Fx.Flat(cf, V.crescent, x.c2, 32, 42, 0.55, { travel = 46, hold = 0.5, res = 512 })
			Fx.Flat(cf * CFrame.new(0, 0.4, 0), V.crescent, WHITE, 26, 34, 0.5, { travel = 48, hold = 0.45, res = 512, alpha = 0.2 })
			Fx.Burst(c + UP * 4, { tex = V.petal, c1 = x.c1, c2 = WHITE, size = 1.4, count = 8, speed = 30, life = 1, gravity = -6, emit = 0.4 })
			x.sound("swing", 0.8 + i * 0.06, 0.5)
			x.shake(0.7)
		end)
	end
	x.at(1.6, function()
		g.act("strike3", 0.55)
		U.line(moonAt, c, 2.4, x.c1, 0.5, { draw = 0.7, hold = 0.7 })
	end)
	x.at(2, function()
		U.shock(x, c, 37, { dust = rgb(226, 220, 255), rock = rgb(110, 90, 180), flashColor = rgb(236, 230, 255), flash = 0.6, shake = 3.2, stop = 0.13, tex = V.petal })
		x.impact(0.13)
		x.sound("ult_boom", 1.05, 0.65)
		local up = facing(o + dir * 8 + UP * 14, dir) * CFrame.Angles(0, 0, pi / 2)
		Fx.Flat(up, V.crescent, x.c2, 54, 70, 0.8, { travel = 40, hold = 0.45, res = 512 })
		Fx.Flat(up * CFrame.new(0, 0.5, 0), V.crescent, WHITE, 46, 58, 0.6, { travel = 42, hold = 0.45, res = 512, alpha = 0.2 })
		U.beam(c, 120, 40, 1, x.c1, { from = 0.5, hold = 0.35 })
		for i = 1, 3 do
			Fx.Burst(c + UP * 6 * i, { tex = V.petal, c1 = WHITE, c2 = x.c1, size = 1.9, count = 20, speed = 46, life = 1.6, gravity = -6, drag = 2, emit = 0.4 })
		end
	end)
end

-- 12. Celestial Dragon Lord - Heaven Splitter: dragons circle while the great blade rises, then the sky splits ------------
function F.celestial(x)
	x.anim("ultHover")
	x.sound("ulti_celestial", 1, 0.85)
	x.grade({ tint = rgb(214, 244, 255), sat = 0, bright = -0.1, contrast = 0.12 })
	local o, c, dir = x.origin, x.center, x.dir
	local gold = rgb(255, 222, 130)
	local g = U.giant(x, 40, 3, function(t)
		return facing(o - dir * (13 - 3 * smooth(t)) + UP * (2 + 9 * smooth(t / 1.5) - 9 * span(t, 1.85, 2.05)), dir)
	end)
	g.act("raise", 0.8)
	U.ground(c, V.seal, gold, 26, 82, 2.6, { spin = -80, hold = 0.75, res = 512, alpha = 0.2 })
	for i = 1, 3 do
		x.at(0.08 * i, function()
			Fx.Flat(CFrame.new(c + UP * (30 + i * 22)), i == 2 and V.seal or V.ripple, i == 2 and gold or WHITE, 10, 36 + i * 16, 2.2, { spin = i % 2 == 0 and -200 or 200, hold = 0.8, res = 512, fadeIn = 0.1, alpha = 0.1 })
		end)
	end
	for s = -1, 1, 2 do
		-- two dragons of light winding up round the target
		local head = U.model("dragonhead", 9)
		head.tint(s == 1 and x.c2:Lerp(U.INK, 0.2) or rgb(224, 160, 50), 0.7, U.NEON)
		local t1 = U.trail(s == 1 and x.c1 or gold, WHITE, 5, 0.55)
		local t2 = U.trail(WHITE, s == 1 and x.c2 or gold, 2.4, 0.4)
		U.actor(head, 1.75, function(_, a)
			local function path(k)
				return polar(c, s * k * 9 + (s == 1 and 0 or pi), 22 - 6 * k, 4 + 44 * k)
			end
			local p = path(a)
			head.mid(CFrame.lookAt(p, path(a + 0.02)), 1, span(a, 0.9, 1))
			t1.move(p)
			t2.move(p + UP)
		end, function()
			t1.kill()
			t2.kill()
		end)
	end
	for i = 0, 6 do
		x.at(0.45 + i * 0.14, function()
			local p = polar(c, i * 2.4, 6 + i * 3)
			U.beam(p, 50, 12, 0.5, i % 2 == 0 and x.hue or gold, { from = 0.3, bright = 1.5 })
			U.beam(p, 50, 4, 0.4, WHITE, { from = 0.3, bright = 1.4, z = 0.6 })
			Fx.Impact(p + UP * 1.5, 7, x.c1, i % 2 == 0 and x.hue or gold, { smoke = false })
			U.ground(p, V.ring, x.hue, 4, 20, 0.4, {})
			Fx.Burst(p + UP, { tex = V.gleam, c1 = WHITE, c2 = x.c1, size = 1.6, count = 7, speed = 30, life = 0.5 })
			x.sound("crit", 1 + i * 0.04, 0.3)
			x.shake(0.6)
		end)
	end
	x.at(1.5, function()
		U.gather(g.hand().Position + UP * 14, 40, 0.4, { c1 = x.c1, c2 = gold, rate = 110, width = 0.4 })
	end)
	x.at(1.88, function()
		g.act("strike3", 0.9)
	end)
	x.at(2.05, function()
		U.shock(x, c, 44, { c1 = gold, c2 = x.c1, dust = rgb(240, 250, 255), rock = rgb(200, 206, 216), flashColor = rgb(250, 254, 255), flash = 0.8, shake = 4, stop = 0.15, tex = V.gleam })
		x.impact(0.14)
		x.sound("ult_boom", 0.85, 0.8)
		-- the split: a wall of light running from the guardian to the horizon
		for i = 0, 11 do
			x.at(2.05 + i * 0.012, function()
				local p = o + dir * (6 + i * 6)
				U.beam(p, 110, 17, 0.9, i % 2 == 0 and x.hue or gold, { from = 0.6, hold = 0.3, bright = 1.2, alpha = 0.15 })
				U.beam(p, 100, 4, 0.5, WHITE, { from = 0.6, hold = 0.2, bright = 1.4, z = 1 })
				U.ground(p, V.fissure, gold, 8, 18, 1.4, { hold = 0.5 })
			end)
		end
		U.line(o + dir * 4 + UP * 0.8, o + dir * 76 + UP * 0.8, 2, WHITE, 1.1, { draw = 0.1, hold = 0.4 })
		Fx.Flat(facing(o + dir * 10 + UP * 22, dir) * CFrame.Angles(0, 0, pi / 2), V.crescent, x.hue, 70, 96, 0.8, { travel = 50, bright = 1.6, hold = 0.45, res = 512 })
	end)
end

-- 13. Asura - Hundred Blades: six arms, eighteen cuts, one execution -------------------------------------------------
function F.asura(x)
	x.anim("ultFlurry", 0.7)
	x.sound("ulti_asura", 1, 0.85)
	x.grade({ tint = rgb(255, 196, 196), sat = -0.2, bright = -0.12, contrast = 0.18 })
	local c, dir = x.center, x.dir
	local g = U.giant(x, 31, 2.5, function(t)
		return facing(x.origin - dir * (8 - 8 * smooth(t / 0.4)) + UP * 1.5, dir)
	end)
	g.act("flurry", 1)
	U.ground(c, V.seal, x.c2, 20, 50, 1.9, { spin = 200, hold = 0.75, res = 512, alpha = 0.2 })
	for i = 0, 17 do
		x.at(0.15 + i * 0.075, function()
			local p = polar(c, rnd(0, 6.28), rnd(0, 12), rnd(2.5, 11))
			local d = Vector3.new(rnd(-1, 1), rnd(-0.7, 0.7), rnd(-1, 1)).Unit
			local col = i % 2 == 0 and x.c1 or x.c2
			U.line(p - d * 16, p + d * 16, 0.9, col, 0.24)
			U.line(p - d * 14, p + d * 14, 0.35, WHITE, 0.3)
			Fx.Flat(CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, rnd(-1.4, 1.4)), V.slash, col, 18, 34, 0.32, { spin = 130, hold = 0.3, bright = 2 })
			Fx.Burst(p, { tex = V.shard, c1 = WHITE, c2 = col, size = 1.4, count = 4, speed = 40, life = 0.3, gravity = 0 })
			if i % 2 == 0 then
				x.sound("swing", 1.1 + rnd(-0.1, 0.2), 0.35)
			end
			x.shake(0.45)
		end)
	end
	x.at(1.5, function()
		g.act("smash", 1.6)
		for i = 0, 5 do
			local p = polar(c, i / 6 * pi * 2, 15)
			U.dropBlade(x, "blade", p, 20, 0.3, 0.6, { high = 40, tilt = 0.8, slant = (p - c) * 0.6 })
		end
	end)
	x.at(1.8, function()
		U.shock(x, c, 31, { dust = rgb(230, 170, 170), rock = rgb(110, 30, 44), flashColor = rgb(255, 150, 150), flash = 0.55, shake = 3.4, stop = 0.13, tex = V.shard })
		x.impact(0.13)
		x.sound("ult_boom", 0.95, 0.7)
		for i = 0, 5 do
			local d = polar(Vector3.zero, i / 6 * pi, 1)
			U.line(c - d * 34 + UP * 3, c + d * 34 + UP * 3, 0.9, i % 2 == 0 and WHITE or x.c1, 0.7, { draw = 0.12, hold = 0.35 })
		end
		U.beam(c, 90, 30, 0.8, x.c2, { from = 0.4 })
	end)
end

-- 14. Astral Kirin - Starless Charge: two passes too fast to see, then the stars fall in behind ---------------------------
function F.kirin(x)
	x.anim("ultPoint")
	x.sound("ulti_kirin", 1, 0.85)
	x.grade({ tint = rgb(196, 200, 255), sat = 0, bright = -0.19, contrast = 0.16 })
	local o, c, dir = x.origin, x.center, x.dir
	local gold = rgb(255, 236, 170)
	for i = 1, x.low and 10 or 26 do
		U.sprite(c + Vector3.new(rnd(-60, 60), rnd(34, 60), rnd(-60, 60)), V.gleam, i % 3 == 0 and gold or WHITE, rnd(2, 5), rnd(3, 7), 2.6, { hold = 0.85, spin = 40, bright = 1.6, fadeIn = 0.2 })
	end
	U.ground(c, V.seal, x.c1, 24, 64, 2.4, { spin = 90, hold = 0.75, res = 512, alpha = 0.25 })
	local rest = stand(x, 9, 3)
	local g
	local from1, to1 = o - dir * 14, o + dir * 62
	g = U.giant(x, 27, 2.7, function(t)
		if t < 0.36 then
			return rest
		elseif t < 0.54 then
			return facing(from1:Lerp(to1, span(t, 0.36, 0.54)) + UP * 2, dir)
		elseif t < 0.82 then
			return facing(to1 + UP * 2, -dir)
		elseif t < 1 then
			return facing(to1:Lerp(from1, span(t, 0.82, 1)) + UP * 2, -dir)
		end
		local up = smooth((t - 1) / 0.5)
		local fall = span(t, 1.62, 1.85) ^ 2
		return facing(from1:Lerp(c - dir * 8, up) + UP * (2 + 52 * up - 50 * fall), dir)
	end)
	for i, when in ipairs({ 0.36, 0.82 }) do
		x.at(when - 0.1, function()
			g.act("lunge", 1.3)
		end)
		x.at(when, function()
			local a0, b0 = i == 1 and from1 or to1, i == 1 and to1 or from1
			for k = -1, 1 do
				local off = x.right * k * 5 + UP * (5 + k * 2)
				U.line(a0 + off, b0 + off, k == 0 and 1.4 or 0.6, k == 0 and WHITE or x.c1, 0.6, { draw = 0.3, hold = 0.35 })
			end
			for k = 0, 8 do
				x.at(when + k * 0.02, function()
					local p = a0:Lerp(b0, k / 8)
					U.ground(p, V.star, k % 2 == 0 and x.c1 or gold, 4, 17, 0.5, { spin = 80 })
					Fx.Burst(p + UP * 4, { tex = V.star, c1 = gold, c2 = x.c1, size = 1.5, count = 6, speed = 28, life = 0.6 })
				end)
			end
			x.sound("ult_thunder", 1.4, 0.5)
			x.shake(1.6)
			x.hitStop(0.05)
		end)
	end
	x.at(1.2, function()
		U.ground(c, V.ring, x.c1, 70, 22, 0.6, { hold = 0.8, res = 512 })
		g.act("strike3", 0.5)
		for i = 0, x.low and 5 or 11 do
			x.at(1.2 + i * 0.045, function()
				local p = polar(c, i * 2.4, 6 + (i % 4) * 6)
				U.line(p + UP * 60 + dir * 16, p, 0.8, i % 2 == 0 and gold or x.c1, 0.25, { draw = 0.6, hold = 0.6 })
				U.ground(p, V.star, WHITE, 3, 13, 0.4, { spin = 60 })
			end)
		end
	end)
	x.at(1.85, function()
		U.shock(x, c, 35, { dust = rgb(210, 214, 255), rock = rgb(80, 70, 160), flashColor = rgb(236, 240, 255), flash = 0.65, shake = 3.6, stop = 0.14, tex = V.star })
		x.impact(0.13)
		x.sound("ult_boom", 1, 0.7)
		U.ground(c, V.star, gold, 30, 104, 1, { spin = 40, res = 512, hold = 0.3, y = 0.8 })
		U.beam(c, 140, 44, 1, x.c1, { from = 0.5, hold = 0.35 })
		U.beam(c, 140, 12, 0.7, WHITE, { from = 0.5, hold = 0.3, bright = 1.4, z = 1 })
		U.sphere(c + UP * 5, 6, 70, 0.6, x.c1, { mat = U.FIELD, t0 = 0 })
		for i = 1, 4 do
			Fx.Burst(c + UP * 4 * i, { tex = i % 2 == 0 and V.star or V.gleam, c1 = gold, c2 = x.c1, size = 2, count = 16, speed = 52, life = 1.3, gravity = -6, drag = 2 })
		end
	end)
end

return F
