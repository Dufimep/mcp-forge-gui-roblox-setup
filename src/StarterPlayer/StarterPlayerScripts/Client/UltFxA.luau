-- StarterPlayer.StarterPlayerScripts.Client.UltFxA (ModuleScript)
-- Ultimates 1-7: monk, jade, tide, ember, frost, bloom, storm. The caster's guardian, giant, performs
-- each one; times match Config.Ults[id].hits.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local V, WHITE, UP, rnd, polar, span, smooth, back = U.V, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth, U.back
local rgb = Color3.fromRGB
local pi = math.pi

local F = {}

local function facing(pos, dir)
	return CFrame.lookAt(pos, pos + dir)
end
-- where the giant usually stands: behind and above the caster, looking at the target
local function stand(x, behind, up)
	return facing(x.origin - x.dir * (behind or 9) + UP * (up or 1), x.dir)
end

-- 1. Wandering Monk - Thousand Palms: spirit palms hammer the ground, then one the size of a house ---------
local function palm(x, at, size, life, col, from)
	-- a hand print of light pressed into the world
	local h = U.model("palm", size)
	h.tint(col, 0.85, U.NEON)
	-- the light it drags down from the sky
	U.sprite(function(a)
		local k = math.min(1, a / 0.35)
		return (from or at + UP * 26 - x.dir * 14):Lerp(at + UP * size * 0.3, k * k)
	end, V.glow, rgb(255, 170, 60), size * 2.2, size * 2.8, life, { hold = 0.35, alpha = 0.2, bright = 1.4, z = -size * 0.4 })
	U.actor(h, life, function(_, a)
		local k = math.min(1, a / 0.35)
		h.mid(facing((from or at + UP * 26 - x.dir * 14):Lerp(at + UP * size * 0.3, k * k), x.dir) * CFrame.Angles(-1.1, 0, 0), 0.7 + 0.3 * k, 0.12 + 0.88 * span(a, 0.5, 1))
	end)
end
function F.monk(x)
	x.anim("palms", 0.9)
	x.sound("ulti_monk", 1, 0.85)
	x.grade({ tint = rgb(255, 232, 190), sat = -0.15, bright = -0.06, contrast = 0.08 })
	local c = x.center
	local g = U.giant(x, 26, 2.4, function()
		return stand(x, 8, 1)
	end)
	g.act("palms", 1)
	U.ground(c, V.seal, x.c1, 18, 44, 2, { spin = 60, hold = 0.75, res = 512, alpha = 0.2 })
	for i = 0, 8 do
		x.at(0.25 + i * 0.13 - 0.1, function()
			local p = polar(c, i * 2.4, i == 0 and 0 or rnd(5, 15))
			palm(x, p, 11, 0.4, i % 2 == 0 and rgb(255, 176, 72) or rgb(232, 140, 60))
			x.at(0.25 + i * 0.13, function()
				Fx.Impact(p + UP * 1.5, 7, x.c1, rgb(255, 170, 60), { dust = rgb(196, 176, 146) })
				U.ground(p, V.ring, x.c1, 4, 19, 0.35, {})
				U.ground(p, V.crack, x.c1, 6, 10, 0.9, { hold = 0.4 })
				Fx.Burst(p + UP, { tex = V.streak, c1 = WHITE, c2 = x.c1, size = 2, count = 6, speed = 32, life = 0.3 })
				x.shake(0.6)
				x.sound("slam", 1.3 + i * 0.03, 0.3)
			end)
		end)
	end
	x.at(1.42, function()
		g.act("smash", 1.8)
		palm(x, c, 40, 0.9, rgb(236, 150, 56), c + UP * 74 - x.dir * 30)
		U.ground(c, V.ring, x.c1, 50, 18, 0.28, { hold = 0.8, res = 512 })
	end)
	x.at(1.7, function()
		U.shock(x, c, 28, { dust = rgb(246, 226, 190), flashColor = rgb(255, 244, 210) })
		x.impact(0.1)
		x.sound("ult_boom", 1.1, 0.6)
		U.beam(c, 60, 26, 0.7, rgb(255, 180, 70), { from = 0.3 })
		U.beam(c, 60, 8, 0.5, x.c1, { from = 0.3, z = 1 })
	end)
end

-- 2. Gale Hunter - Gale Spiral: the spear stirs the air into a tornado that lifts everything ------------------
function F.jade(x)
	x.anim("ultHover")
	x.sound("ulti_jade", 1, 0.85)
	x.grade({ tint = rgb(206, 255, 224), sat = 0.05, bright = -0.06, contrast = 0.08 })
	local c = x.center
	local g = U.giant(x, 27, 2.5, function(t)
		return facing(c - x.dir * (24 - 4 * smooth(t)) + x.right * math.sin(t * 2) * 3 + UP * (4 + 6 * smooth(t / 1.2)), x.dir)
	end)
	g.act("raise", 1)
	x.at(1.4, function()
		g.act("smash", 1.5)
	end)
	-- funnel: stacked spinning rings that widen with height
	for i = 0, 8 do
		x.at(0.05 + i * 0.05, function()
			local y = 1 + i * 4.6
			local r = 10 + i * 4.4
			Fx.Flat(CFrame.new(c + UP * y) * CFrame.Angles(rnd(-0.12, 0.12), i, rnd(-0.12, 0.12)), V.vortex, i % 2 == 0 and x.c1 or x.c2, r * 1.1, r * 1.7, 1.75 - i * 0.05, { spin = 1500 - i * 70, linear = true, hold = 0.8, res = 512, alpha = 0.18 + i * 0.03, fadeIn = 0.14 })
		end)
	end
	for i = 0, x.low and 10 or 26 do
		x.at(0.15 + i * 0.055, function()
			local a0, r = rnd(0, 6.28), rnd(9, 18)
			local trail = U.trail(WHITE, x.c1, rnd(0.6, 1.4), 0.3)
			Fx.Run(0.7, function(a)
				trail.move(polar(c, a0 + a * 8, r + a * 12, a * 40))
			end, trail.kill)
		end)
	end
	U.rising(c, 20, 1.7, { tex = V.leaf, c1 = x.c1, c2 = rgb(230, 255, 180), rate = 30, size = 1.3, life = 1, speed = 16, gravity = 30, emit = 0.3 })
	for i = 0, 6 do
		x.at(0.3 + i * 0.16, function()
			Fx.Flat(CFrame.new(c + UP * rnd(3, 16)) * CFrame.Angles(rnd(-0.7, 0.7), rnd(0, 6), rnd(-0.7, 0.7)), V.slash, WHITE, 22, 36, 0.3, { spin = 200, alpha = 0.15, res = 512 })
			x.shake(0.5)
			x.sound("swing", 1.1 + i * 0.04, 0.35)
		end)
	end
	x.at(1.75, function()
		U.shock(x, c, 30, { dust = rgb(226, 255, 236), tex = V.leaf, flashColor = rgb(226, 255, 236) })
		x.impact(0.09)
		x.sound("ult_boom", 1.2, 0.55)
		for i = 1, 8 do
			local d = polar(Vector3.zero, i / 8 * pi * 2, 1)
			Fx.Flat(facing(c + UP * 4, d), V.crescent, i % 2 == 0 and x.c1 or x.hue, 14, 24, 0.5, { travel = 34, hold = 0.4, bright = 1.5 })
		end
		U.beam(c, 90, 34, 0.8, x.c1, { from = 0.4 })
	end)
end

-- 3. Tidewarden - Riptide Prison: a sphere of sea closes round them and is crushed --------------------------------
local function geyser(p, h, w, life, c1, c2)
	U.beam(p, h, w * 1.9, life, c2, { from = 0.15, hold = 0.35, alpha = 0.05, bright = 1.1 })
	U.beam(p, h * 0.85, w * 0.9, life * 0.9, c1, { from = 0.1, hold = 0.3, alpha = 0.1, bright = 1.3 })
	U.beam(p, h * 0.6, w * 0.45, life * 0.7, WHITE, { from = 0.1, hold = 0.25, alpha = 0.2, bright = 1.4 })
	Fx.Burst(p + UP * 2, { tex = V.glow, c1 = WHITE, c2 = c1, size = 1.2 + w * 0.12, count = 12, speed = 18 + h * 1.5, life = 1.1, gravity = -70, spread = 22, emit = 0.25 })
	Fx.Burst(p + UP, { tex = V.cloud, c1 = WHITE, c2 = rgb(210, 240, 255), emit = 0.1, size = w * 0.45, grow = 1.4, endSize = w * 0.6, count = 4, speed = 8 + w, life = 0.9, alpha = 0.25, spread = 60, gravity = -10 })
	U.ground(p, V.ripple, WHITE, w, w * 4, 0.8, { alpha = 0.2 })
end
U.Geyser = geyser
function F.tide(x)
	x.anim("ultPoint")
	x.sound("ulti_tide", 1, 0.85)
	x.grade({ tint = rgb(190, 232, 255), sat = 0.05, bright = -0.06, contrast = 0.06 })
	local c = x.center
	local core = c + UP * 15
	local g = U.giant(x, 28, 2.5, function()
		return stand(x, 9, 2)
	end)
	g.act("raise", 0.95)
	local function size(t)
		return 6 + 24 * back(span(t, 0.1, 0.5)) - 14 * span(t, 1.45, 1.7) ^ 2
	end
	for i, look in ipairs({ { 1, 0.45, x.c2 }, { 1.05, 0, x.c1 } }) do
		U.part("ball", 1.72, function(p, a)
			local s = size(a * 1.72) * look[1] + math.sin(a * 40) * 0.3
			p.Material, p.Color, p.Transparency = i == 1 and U.GLASS or U.FIELD, look[3], look[2]
			p.Size = Vector3.new(s, s * (1 + math.sin(a * 22) * 0.03), s)
			p.CFrame = CFrame.new(core) * CFrame.Angles(0, a * 9, 0)
		end)
	end
	for i, tilt in ipairs({ { 0.3, 0.2 }, { -0.6, 0.5 }, { 1.2, -0.4 } }) do
		Fx.Flat(CFrame.new(core) * CFrame.Angles(tilt[1], 0, tilt[2]), V.vortex, i == 2 and WHITE or x.c1, 14, 38 - i * 3, 1.6, { spin = 1300, linear = true, hold = 0.85, res = 512, alpha = 0.3, fadeIn = 0.15 })
	end
	for i = 0, 5 do
		x.at(0.3 + i * 0.18, function()
			local p = polar(c, i / 6 * pi * 2, 19)
			geyser(p, 24, 7, 0.8, x.c1, x.c2)
			U.gather(core, 20, 0.2, { c1 = WHITE, c2 = x.c1, rate = 60, width = 0.3 })
			x.shake(0.6)
		end)
	end
	x.at(1.36, function()
		g.act("smash", 1.6)
	end)
	x.at(1.7, function()
		U.shock(x, c, 30, { dust = rgb(224, 246, 255), rock = x.c2, flashColor = rgb(206, 240, 255), tex = V.glow })
		x.impact(0.09)
		x.sound("ult_boom", 1, 0.55)
		geyser(c, 70, 24, 1.1, x.c1, x.c2)
		U.sphere(core, 10, 60, 0.4, x.c1, { mat = U.FIELD, t0 = 0 })
		for i = 1, 11 do
			x.at(1.7 + 0.025 * i, function()
				geyser(polar(c, i / 11 * pi * 2, 18), rnd(16, 28), 6, 0.8, x.c1, x.c2)
			end)
		end
	end)
end

-- 4. Blaze Shogun - Burning Horizon: three burning arcs, then the horizon itself catches fire ----------------------
local function fireColumn(x, p, h, w, life)
	U.beam(p, h, w * 2, life, x.c2, { from = 0.25, hold = 0.25 })
	U.beam(p, h * 0.8, w, life * 0.8, x.c1, { from = 0.2, hold = 0.2 })
	local s = math.min(5, w * 0.6)
	Fx.Burst(p + UP, { tex = V.flame, c1 = rgb(255, 236, 150), c2 = x.c2, size = s, count = math.floor(8 + w * 0.8), speed = 14 + h * 1.5, life = 0.8, gravity = 14, spread = 20, drag = 2, emit = 0.4 })
	Fx.Burst(p + UP * 2, { tex = V.smoke, c1 = rgb(130, 56, 34), c2 = rgb(26, 18, 22), emit = 0, size = s * 1.4, grow = 1.5, endSize = s * 2.6, count = 3, speed = 18, life = 1, alpha = 0.4, gravity = 8, spread = 40 })
end
U.FireColumn = fireColumn
function F.ember(x)
	x.anim("ultFlurry", 0.8)
	x.sound("ulti_ember", 1, 0.85)
	x.grade({ tint = rgb(255, 196, 150), sat = 0.1, bright = -0.12, contrast = 0.12 })
	local o, dir = x.origin, x.dir
	local g = U.giant(x, 30, 2.5, function()
		return stand(x, 4, 1.5)
	end)
	U.ground(o, V.seal, x.c2, 24, 60, 2.2, { spin = 120, hold = 0.7, res = 512, alpha = 0.2 })
	U.rising(o, 28, 2.2, { tex = V.flame, c1 = x.c1, c2 = x.c2, rate = 24, size = 1.3, life = 1, speed = 9, gravity = 18 })
	for i, when in ipairs({ 0.45, 0.8, 1.15 }) do
		x.at(when - 0.12, function()
			g.act(i % 2 == 1 and "strike1" or "strike2", 1)
		end)
		x.at(when, function()
			local cf = facing(o + UP * (4 + i), dir) * CFrame.Angles(0, 0, (i - 2) * 0.24)
			Fx.Flat(cf, V.slash, x.c2, 44, 66, 0.55, { spin = i % 2 == 0 and 150 or -150, hold = 0.35, res = 512, bright = 2 })
			Fx.Flat(cf * CFrame.new(0, 0.4, 0), V.slash, x.c1, 38, 58, 0.45, { spin = i % 2 == 0 and 170 or -170, hold = 0.3, res = 512, bright = 2 })
			for k = -3, 3 do
				local d = CFrame.Angles(0, k * 0.42, 0) * dir
				Fx.Burst(o + d * 22 + UP * 2, { tex = V.flame, c1 = x.c1, c2 = x.c2, size = 3, count = 4, speed = 20, life = 0.7, gravity = 22 })
			end
			x.sound("swing", 0.7, 0.6)
			x.shake(1)
		end)
	end
	x.at(1.3, function()
		g.act("strike3", 0.42)
		U.gather(o + UP * 26, 26, 0.35, { c1 = x.c1, c2 = x.c2, rate = 90, width = 0.35 })
	end)
	x.at(1.75, function()
		U.shock(x, o, 38, { dust = rgb(120, 96, 96), rock = rgb(60, 44, 46), flashColor = x.c1, flash = 0.6, shake = 3.4, stop = 0.12, tex = V.flame })
		x.impact(0.11)
		x.sound("ult_boom", 0.9, 0.7)
		-- a ring of fire racing out to the horizon
		for w = 0, 2 do
			x.at(1.75 + w * 0.1, function()
				local n = x.low and 8 or 14
				for i = 1, n do
					fireColumn(x, polar(o, i / n * pi * 2 + w * 0.2, 11 + w * 7.5), rnd(20, 32) + w * 4, 6 + w, 0.7)
				end
			end)
		end
		U.ground(o, V.fissure, x.c1, 40, 78, 1.4, { hold = 0.5, res = 512, y = 0.7 })
		U.sprite(o + dir * 30 + UP * 12, V.rays, x.c1, 60, 150, 0.8, { spin = 30, alpha = 0.2 })
	end)
end

-- 5. Frost Ronin - Silent Snowfall: one cut, silence, then the cut arrives --------------------------------------------
function F.frost(x)
	x.sound("ulti_frost", 1, 0.85)
	x.grade({ tint = rgb(206, 232, 255), sat = -0.4, bright = 0, contrast = 0.12 })
	x.anim("ultStab")
	local c, dir = x.center, x.dir
	local g = U.giant(x, 29, 2.7, function()
		return stand(x, 6, 1)
	end)
	g.act("draw", 1)
	U.disc(c, 2, 38, 2, rgb(190, 232, 255), { mat = U.GLASS, t0 = 0.35, hold = 0.95, grow = 0.2, h = 0.3 })
	local acc = 0
	Fx.Run(2.5, function(_, dt)
		acc += dt * (x.low and 16 or 44)
		while acc >= 1 do
			acc -= 1
			Fx.Burst(polar(c, rnd(0, 6.28), rnd(0, 36), rnd(12, 26)), { tex = V.snow, c1 = WHITE, c2 = x.c1, size = 0.8, count = 1, speed = 3, life = 1.8, gravity = -8, emit = 0.4 })
		end
	end)
	x.at(0.18, function()
		-- the cut: a single thin line across the whole field
		local a0, b0 = c - x.right * 44 + UP * 5, c + x.right * 44 + UP * 8
		U.line(a0, b0, 0.5, WHITE, 1.8, { draw = 0.06, hold = 0.85 })
		Fx.Flat(facing(x.origin + UP * 5, dir), V.crescent, x.c1, 40, 62, 0.4, { travel = 24, hold = 0.4, res = 512 })
		x.sound("swing", 0.6, 0.7)
		x.flash(WHITE, 0.4, 0.15)
		x.hitStop(0.05)
	end)
	-- frost creeps along the ground while everyone stands still
	for i = 1, x.low and 8 or 16 do
		x.at(0.45 + i * 0.07, function()
			local h = U.model("icecluster", rnd(5, 11))
			h.tint(rgb(74, 148, 214), 0.75)
			local p = polar(c, i * 2.4, 5 + i * 1.7)
			local rot = CFrame.Angles(rnd(-0.2, 0.2), rnd(0, 6), rnd(-0.2, 0.2))
			local life = 1.95 - (0.45 + i * 0.07)
			U.sprite(p + UP * 2.5, V.gleam, x.c1, 3, 11, 0.16, { bright = 1.6 })
			Fx.Burst(p + UP, { tex = V.shard, c1 = WHITE, c2 = x.c2, size = 1.6, count = 5, speed = 34, life = 0.5, dir = UP, spread = 50, gravity = -40 })
			U.actor(h, life, function(_, a)
				h.put(CFrame.new(p) * rot, math.max(0.05, back(span(a * life, 0, 0.2))), 0.05)
			end, function()
				Fx.Burst(p + UP * 3, { tex = V.shard, c1 = WHITE, c2 = x.c1, size = 1.7, count = 7, speed = 40, life = 0.8, gravity = -30 })
			end)
		end)
	end
	x.at(1.95, function()
		for i = 1, 14 do
			local p = polar(c, rnd(0, 6.28), rnd(0, 26), rnd(2, 14))
			local d = Vector3.new(rnd(-1, 1), rnd(-0.5, 0.5), rnd(-1, 1)).Unit
			U.line(p - d * 22, p + d * 22, 0.5, i % 2 == 0 and WHITE or x.hue, 0.5, { draw = 0.15, hold = 0.3 })
		end
		U.shock(x, c, 38, { dust = rgb(232, 246, 255), rock = rgb(190, 230, 255), tex = V.shard, flashColor = rgb(224, 244, 255), flash = 0.6, stop = 0.13 })
		x.impact(0.12)
		x.sound("ult_boom", 1.15, 0.6)
		U.ground(c, V.shatter, x.hue, 40, 80, 1, { hold = 0.3, res = 512, y = 0.8 })
		U.sprite(c + UP * 12, V.shatter, rgb(214, 240, 255), 30, 70, 0.55, { spin = 14 })
	end)
end

-- 6. Blossom Miko - Petal Storm: a rain of blossom arrows, then the sky-sized one ------------------------------------
local function arrow(x, from, to, len, time, hit)
	local h = U.model("arrow", len)
	h.tint(x.c1, 0.5)
	local t = U.trail(WHITE, x.c1, len * 0.18, 0.25)
	local d = (to - from).Unit
	U.actor(h, time, function(_, a)
		local p = from:Lerp(to, a)
		h.mid(CFrame.lookAt(p, p + d) * CFrame.Angles(-pi / 2, 0, 0), 1)
		t.move(p)
	end, function()
		t.kill()
		hit()
	end)
end
function F.bloom(x)
	x.anim("ultPoint")
	x.sound("ulti_bloom", 1, 0.85)
	x.grade({ tint = rgb(255, 220, 236), sat = 0.1, bright = -0.06, contrast = 0.08 })
	local c, dir = x.center, x.dir
	local g = U.giant(x, 28, 2.6, function(t)
		return stand(x, 8, 3 + 5 * smooth(t))
	end)
	g.act("bow", 1)
	U.ground(c, V.seal, x.c1, 18, 54, 2.1, { spin = -80, hold = 0.75, res = 512, alpha = 0.25 })
	U.rising(c, 26, 2.3, { tex = V.petal, c1 = x.c1, c2 = WHITE, rate = 26, size = 1.3, life = 1.4, speed = 9, gravity = 6, emit = 0.3 })
	for i = 0, 10 do
		x.at(0.55 + i * 0.09 - 0.2, function()
			local p = i == 0 and c or polar(c, i * 2.4, 5 + (i % 4) * 5.6)
			arrow(x, p + UP * 54 - dir * 26, p + UP, 11, 0.2, function()
				U.ground(p, V.petal, x.c1, 4, 15, 0.5, { spin = 60 })
				U.ground(p, V.ring, WHITE, 3, 14, 0.35, {})
				Fx.Burst(p + UP, { tex = V.petal, c1 = x.c1, c2 = WHITE, size = 1.5, count = 8, speed = 26, life = 0.8, gravity = -6, emit = 0.3 })
				x.sound("hit", 1.4, 0.25)
				x.shake(0.4)
			end)
		end)
	end
	x.at(1.5, function()
		U.gather(x.origin + UP * 24, 20, 0.15, { c1 = x.c1, c2 = WHITE, rate = 90, width = 0.3 })
		U.ground(c, V.ring, x.c1, 56, 18, 0.35, { hold = 0.8, res = 512 })
	end)
	x.at(1.62, function()
		arrow(x, x.origin + UP * 30, c + UP * 2, 34, 0.23, function() end)
	end)
	x.at(1.85, function()
		U.shock(x, c, 31, { dust = rgb(255, 226, 238), tex = V.petal, flashColor = rgb(255, 232, 242) })
		x.impact(0.1)
		x.sound("ult_boom", 1.15, 0.55)
		-- a tree of light: trunk beam and a crown of blossom
		U.beam(c, 60, 18, 1, x.hue, { from = 0.2, hold = 0.4 })
		U.beam(c, 56, 5, 0.8, WHITE, { from = 0.2, hold = 0.35, bright = 1.5, z = 1 })
		for i = 1, 9 do
			U.sprite(polar(c, i * 2.4, rnd(3, 14), rnd(22, 34)), V.cloud, i % 2 == 0 and rgb(255, 150, 190) or rgb(255, 186, 212), 8, 22, 0.95, { alpha = 0.15, bright = 1, hold = 0.35, spin = rnd(-30, 30) })
		end
		for i = 1, 4 do
			Fx.Burst(c + UP * 7 * i, { tex = V.petal, c1 = x.c1, c2 = WHITE, emit = 0.3, size = 2, count = 20, speed = 46, life = 1.6, gravity = -8, drag = 2, endSize = 1 })
		end
	end)
end

-- 7. Storm Oni - Drums of the Tempest: four beats of the thunder drum, then the sky breaks -----------------------------
function F.storm(x)
	x.anim("ultHover")
	x.sound("ulti_storm", 1, 0.85)
	x.grade({ tint = rgb(190, 204, 255), sat = -0.2, bright = -0.16, contrast = 0.16 })
	local c = x.center
	local g = U.giant(x, 30, 2.6, function()
		return stand(x, 9, 2)
	end)
	g.act("drum", 1)
	-- the ring of drums on its back
	for i = 0, 4 do
		local h = U.model("drum", 7)
		U.actor(h, 2.3, function(_, a)
			local t = a * 2.3
			local ang = pi * (0.08 + i * 0.21)
			local base = stand(x, 13, 2)
			local beat = math.max(0, 1 - math.abs(((t - 0.35) % 0.28) - 0.02) / 0.08) * (t > 0.3 and t < 1.3 and 1 or 0)
			h.mid(base * CFrame.new(math.cos(ang) * 17, 14 + math.sin(ang) * 15, 0), (0.05 + 0.95 * back(span(t, i * 0.05, 0.3 + i * 0.05))) * (1 + beat * 0.14), span(t, 1.95, 2.3))
		end)
	end
	for i = 1, x.low and 4 or 9 do
		U.sprite(polar(c, i * 2.4, 8 + (i % 3) * 10, 40 + rnd(-3, 3)), V.cloud, rgb(44, 48, 92), 26, 44, 2.5, { alpha = 0.12, hold = 0.8, fadeIn = 0.1, bright = 0.8, linear = true })
	end
	for i = 0, 3 do
		x.at(0.35 + i * 0.28, function()
			local far = 8 + i * 5
			for k = 1, 3 + i do
				U.strike(polar(c, k / (3 + i) * pi * 2 + i, k == 1 and 0 or far), 46, k % 2 == 0 and x.c2 or x.c1, 0.28)
			end
			U.ground(c, V.ring, x.c1, 10, 40 + i * 8, 0.45, { res = 512 })
			U.ground(c, V.ripple, x.c2, 10, 50 + i * 8, 0.5, { res = 512, alpha = 0.3 })
			x.sound("slam", 0.7 + i * 0.06, 0.6)
			x.shake(1.1)
		end)
	end
	x.at(1.32, function()
		g.act("smash", 1.4)
	end)
	x.at(1.75, function()
		U.shock(x, c, 33, { flashColor = rgb(240, 246, 255), flash = 0.65, tex = V.bolt, shake = 3.2, stop = 0.12 })
		x.impact(0.12)
		x.sound("ult_boom", 1, 0.65)
		U.beam(c, 90, 34, 0.6, U.INK, { from = 1, alpha = 0.35, hold = 0.3, bright = 1, z = -4 })
		U.beam(c, 90, 20, 0.5, x.c1, { from = 1, hold = 0.25, bright = 1.4 })
		U.strike(c, 90, x.c1, 0.5, { wide = 2.2 })
		for i = 1, 9 do
			x.at(1.75 + i * 0.04, function()
				U.strike(polar(c, i / 9 * pi * 2 + 0.4, rnd(14, 26)), 60, i % 2 == 0 and x.c1 or x.c2, 0.3)
			end)
		end
	end)
end

return F
