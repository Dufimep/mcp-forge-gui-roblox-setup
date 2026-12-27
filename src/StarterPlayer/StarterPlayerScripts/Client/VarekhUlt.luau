-- StarterPlayer.StarterPlayerScripts.Client.VarekhUlt (ModuleScript)
-- The five ultimates of Varekh. Each is a short film with its own shots, cut to the hits in Shared.Varekh (Ults); from
-- one evolution to the next the stage grows from a dark room to the end of a world. Called by Ultimate (solo).
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local Sound = require(script.Parent.Sound)
local V, F, STILL, INK, WHITE, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.INK, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local GREY, PINK, ROSE = rgb(150, 156, 196), rgb(255, 28, 150), rgb(255, 170, 226)
local EMBER, FLAME, MILK = rgb(255, 150, 40), rgb(255, 74, 14), rgb(255, 240, 206)
local RED, DEEP, BLUSH = rgb(255, 26, 34), rgb(150, 0, 20), rgb(255, 170, 160)
local GOLD, DAWN, DUSK = rgb(255, 184, 62), rgb(255, 232, 178), rgb(96, 70, 255)
local cam, at, out = K.cam, K.at, Fx.Out
local F5 = {}

local function facing(p, dir)
	return CFrame.lookAt(p, p + dir)
end
-- a mark of light that stands upright and faces along dir
local function ring(p, dir, tex, color, from, to, life, o)
	o = o or {}
	Fx.Flat(facing(p, dir) * CFrame.Angles(pi / 2, 0, 0), tex, color, from, to, life, { still = true, res = o.res or 512, bright = o.bright or 2.4, hold = o.hold, travel = o.travel, spin = o.spin, alpha = o.alpha, fadeIn = o.fadeIn, linear = o.linear })
end
-- a blade in the caster's hand, point up; tilt(t) -> CFrame.Angles
local function blade(x, name, length, color, life, tilt)
	local h = U.model(name, length)
	h.tint(color, 1)
	U.actor(h, life, function(_, a)
		local t = a * life
		h.put(facing(x.hand(), x.dir) * tilt(t) * CFrame.new(0, -length * 0.1, 0), 1, math.max(1 - span(t, 0, 0.12), span(t, life - 0.2, life)))
	end)
end
local function hands(x)
	local hand = x.char:FindFirstChild("RightHand") or x.char:FindFirstChild("Right Arm") or x.hrp
	function x.hand()
		return hand.Parent and hand.Position or x.hrp.Position
	end
end
local function hush(x, seconds)
	if x.mine then
		Sound.Hush(seconds)
	end
end

-- 1. Eyes in the Dark: a room without light, something in it, five cuts and one more --------------------------------------
F5.varekh1 = function(x)
	hands(x)
	local o, c, dir = x.origin, x.center, x.dir
	x.anim("command")
	x.sound("ulti_varekh1", 1, 0.9)
	x.grade({ tint = rgb(214, 220, 255), sat = -0.5, bright = -0.12, contrast = 0.2, dim = 0.3, clear = true })
	K.World(x, rgb(92, 98, 140), 0, 2.15, { r = 74 })
	local g = U.giant(x, 23, 2.1, function(t)
		local k = smooth(span(t, 0.35, 0.62))
		return facing(o - dir * (7 - 13 * k - 5 * span(t, 1.5, 1.62)) + UP * (3 - 2 * span(t, 1.5, 1.62)), dir)
	end, { appear = 0.4 })
	-- they open one after another, all round
	for i = 1, x.low and 6 or 11 do
		x.at(0.04 + i * 0.035, function()
			local p = i <= 4 and o - dir * rnd(9, 15) + x.right * ((i - 2.5) * 8) + UP * rnd(4, 14) or polar(c, i * 2.4, rnd(18, 27), rnd(4, 17))
			K.eyes(p, rnd(5, 9), i % 4 == 0 and rgb(255, 60, 70) or WHITE, rnd(1.25, 1.5), { blink = rnd(0.3, 0.8), rot = rnd(-8, 8) })
		end)
	end
	for i = 0, 4 do
		x.at(0.6 + i * 0.14, function()
			g.act(i % 2 == 0 and "claw" or "strike1", 1.7)
			local p = c + UP * rnd(3, 7) + x.right * rnd(-3, 3)
			U.sprite(p, F.claw, K.BLACK, 27, 31, 0.34, { bright = 1, rot = i * 74 + 20, z = 2 })
			U.sprite(p, F.claw, GREY, 23, 28, 0.3, { bright = 1.7, hot = 0.4, rot = i * 74 + 20, z = 3 })
			K.smoke(p, 4, 2, { speed = 18 })
			x.sound("st_reaper", 0.9 + i * 0.05, 0.4)
			x.shake(0.7)
		end)
	end
	x.at(1.36, function()
		hush(x, 0.25)
		K.eyes(c + UP * 21 + dir * 5, 26, WHITE, 0.5)
		x.anim("slash3")
		g.act("strike3", 1.05)
	end)
	x.at(1.62, function()
		x.impact(0.1, "ink", c + UP * 5)
		U.sprite(c + UP * 9, F.claw, GREY, 44, 52, 0.4, { bright = 2, hot = 0.5, rot = 8, z = 4 })
		K.burst(c + UP * 6, 52, GREY, 0.55)
		K.crack(c, 20, GREY, 1.1)
		for i = 1, 5 do
			K.talons(polar(c, i * 1.256, 9), rnd(12, 17), GREY, 0.7, { z = i * 0.2 })
		end
		K.blast(x, c, 15, GREY, 2, { dust = rgb(70, 70, 90) })
		x.sound("fin_reaper", 0.9, 0.8)
		K.Punch(9, 0.4)
	end)
	K.Film(x, {
		-- his back to them, and they behind him
		{ 0, 0.56, function(a) return cam(at(x, 9 - a * 2, 2.4, 2.2), at(x, -4, 0, 5.6), 5 - 6 * a), 56 end, true },
		{ 0.56, 1.36, function(a) return cam(at(x, -8 + a * 5, 13 - a * 5, 5 + a * 3), c + UP * 5, -4 + 7 * a), 62 end },
		{ 1.36, 2.3, function(a) return cam(at(x, -13 - a * 4, -8, 4.6 + a * 5), c + UP * (8 - a * 2), 3), 64 end },
	})
end

-- 2. Ring of Thorns ---------------------------------------------------------------------------------------------------------
F5.varekh2 = function(x)
	hands(x)
	local o, c, dir = x.origin, x.center, x.dir
	x.anim("ground")
	x.sound("ulti_varekh2", 1, 0.9)
	x.grade({ tint = rgb(255, 220, 244), sat = 0.1, bright = -0.12, contrast = 0.22, dim = 0.3, clear = true })
	K.World(x, rgb(210, 20, 120), 0, 3.15, { r = 92, shift = function(t)
		return rgb(210, 20, 120):Lerp(rgb(255, 60, 190), span(t, 2.1, 2.3))
	end })
	-- the ground answers his hand: smoke, a turning fire, black splinters
	U.ground(o, F.vortex, PINK, 8, 30, 0.85, { spin = 300, bright = 2 })
	K.smoke(o + UP * 2, 4, 6, { speed = 30, spread = 90 })
	U.sprite(o + UP * 6, F.tornado, PINK, 15, 19, 0.85, { bright = 2, hot = 0.5, hold = 0.7, alpha = 0.25 })
	for i = 1, 7 do
		x.at(0.05 + i * 0.03, function()
			K.talons(polar(o, i * 0.9 + 0.5, rnd(5, 9)) - dir * 3, rnd(7, 13), i % 2 == 0 and ROSE or PINK, 0.8, { z = -1 })
		end)
	end
	local g = U.giant(x, 28, 3.0, function(t)
		return facing(o - dir * 9 - x.right * 11 + UP * (3 + 3 * smooth(span(t, 1.2, 1.9)) - 5 * span(t, 2.05, 2.2)), dir)
	end, { appear = 0.5 })
	g.act("raise", 0.7)
	K.seal(c, 31, PINK, 2.5, { spin = 160, from = 0.12, hold = 0.88 })
	-- round they go
	local n = x.low and 9 or 14
	for i = 0, n - 1 do
		local p = polar(c, i / n * pi * 2 + 2.4, 24)
		x.at(0.46 + i / n * 0.8, function()
			K.thorn(p, rnd(30, 44), i % 3 == 0 and ROSE or PINK, 0.16, 1.9 - i / n * 0.8 + 0.5, { face = c, lean = function(t)
				local late = t + 0.46 + i / n * 0.8
				return 0.04 + 0.12 * smooth(span(late, 1.4, 1.9)) + 0.62 * span(late, 2.04, 2.2) ^ 2
			end })
			U.ground(p, F.fissure, PINK, 12, 20, 1.4, { bright = 2.2 })
			K.splinters(p + UP * 3, 1.8, 4, 40, ROSE, PINK, { dir = UP, spread = 50 })
			x.shake(0.45)
			if i % 2 == 0 then
				x.sound("blow_earth", 1.1 + i * 0.03, 0.35)
			end
		end)
	end
	for i = 0, 5 do
		x.at(0.5 + i * 0.13, function()
			K.splat(polar(c, i * 2.2, 10), 13, PINK, 0.5)
			K.talons(polar(c, i * 2.2, 10), 11, i % 2 == 0 and ROSE or PINK, 0.55)
		end)
	end
	-- the halo leaves his shoulders and hangs over all of it
	x.at(1.3, function()
		K.wheel(44, ROSE, 0.92, function(t)
			return CFrame.new(c + UP * (46 - 34 * span(t, 0.72, 0.9) ^ 2)) * CFrame.Angles(pi / 2, 0, 0)
		end, { turn = 5, appear = 0.35, gone = 0.03 })
		U.gather(c + UP * 8, 30, 0.7, { c1 = ROSE, c2 = PINK, rate = 90 })
		for i = 1, 9 do
			local p = polar(c, i / 9 * pi * 2, 24)
			Fx.After(i * 0.02, function()
				U.line(p + UP, c + UP, 0.5, PINK, 0.8, { draw = 0.45, hold = 0.85 })
			end)
		end
		x.sound("riser", 1.7, 0.6)
	end)
	x.at(1.86, function()
		hush(x, 0.3)
		x.anim("raiseSky")
		g.act("smash", 1.9)
	end)
	x.at(2.2, function()
		x.impact(0.14, "last", c + UP * 9)
		K.pillar(c, 120, 34, PINK, 1.05, { core = rgb(255, 214, 240) })
		K.burst(c + UP * 10, 110, PINK, 0.65)
		K.splat(c, 44, PINK, 1)
		K.crack(c, 40, PINK, 1.3)
		for i = 1, 9 do
			K.talons(polar(c, i / 9 * pi * 2, 17), rnd(20, 30), i % 2 == 0 and ROSE or PINK, 0.95, { z = i * 0.15 })
		end
		for i = -1, 1, 2 do
			K.ribbon(c + UP * 12, 78, PINK, i * 40 + 90, 0.6, { z = 6, alpha = 0.1 })
		end
		K.blast(x, c, 28, PINK, 3, { dust = rgb(80, 40, 70) })
		x.sound("fin_prism", 0.8, 0.9)
		x.sound("ult_boom", 1, 0.7)
		K.Punch(12, 0.5)
		K.Lines(PINK, 0.5, 0.8)
	end)
	K.Film(x, {
		{ 0, 0.46, function(a) return cam(at(x, 8.5 - a, -3.5, 1.2 + a * 0.6), at(x, 0, 0, 3.6 + a), -7 + 5 * a), 58 end, true },
		{ 0.46, 1.3, function(a) return cam(polar(c, 2.6 + a * 1.3, 15, 4 + a * 7), polar(c, 5.4 + a * 1.6, 12, 11 + a * 2), 8 - 13 * a), 80 end },
		{ 1.3, 1.95, function(a) return cam(at(x, 14 + a * 3, 5, 2.2), c + UP * (30 - 4 * a) + dir * 3, -6), 74 end },
		{ 1.95, 3.3, function(a) return cam(at(x, -17 - out(a) * 17, 19, 4 + out(a) * 5), c - x.right * 3 + UP * (16 + a * 4), 3 - 2 * a), 72 end },
	})
end

-- 3. The Sun He Holds ----------------------------------------------------------------------------------------------------------
F5.varekh3 = function(x)
	hands(x)
	local o, c, dir = x.origin, x.center, x.dir
	x.anim("palmCharge")
	x.sound("ulti_varekh3", 1, 1)
	x.grade({ tint = rgb(255, 232, 210), sat = 0.1, bright = -0.1, contrast = 0.22, dim = 0.3, clear = true })
	K.World(x, rgb(120, 26, 6), 0, 5.45, { r = 118, shift = function(t)
		return rgb(120, 26, 6):Lerp(FLAME, span(t, 0.85, 1)):Lerp(rgb(255, 150, 60), span(t, 2.86, 3)):Lerp(rgb(170, 20, 10), span(t, 4.4, 5))
	end })
	-- a spark in a closed hand
	local function palm()
		return x.hand() + UP * 0.5
	end
	Fx.Sprite(palm, F.blackhole, EMBER, 1, 6, 0.95, { bright = 2.8, hold = 0.98, z = 0.8 })
	Fx.Sprite(palm, F.arcs, FLAME, 3, 8, 0.95, { bright = 2.6, z = 1 })
	U.gather(x.hrp.Position + dir * 1.5, 9, 0.85, { c1 = EMBER, c2 = FLAME, rate = 80 })
	local g
	x.at(0.88, function()
		-- the arm goes up, and behind him another arm
		x.anim("overhead")
		x.flash(MILK, 0.7, 0.25)
		g = U.giant(x, 34, 4.3, function(t)
			return facing(o - dir * (13 - 5 * smooth(span(t, 0.72, 0.86))) - x.right * 10 + UP * 2, dir)
		end, { appear = 0.3 })
		g.act("hold", 0.74)
		for i = 0, 3 do
			Fx.After(i * 0.14, function()
				ring(o + UP * (5 + i * 7), UP, STILL.shock, i % 2 == 0 and MILK or EMBER, 8, 44 - i * 5, 0.5)
			end)
		end
		K.burst(o + UP * 9, 40, FLAME, 0.5)
		x.sound("roar_biped", 0.8, 0.5)
	end)
	-- the sun over them both; then it is let go
	local up, mid = o + UP * 36 + dir * 1, c + UP * 13
	local sun = U.model("darksun", 22)
	x.at(0.96, function()
		sun.tint(EMBER, 1)
		local life = 1.9
		U.actor(sun, life, function(_, a)
			local t = a * life
			local k = out(span(t, 0, 0.6))
			local f = span(t, 0.76, 1.86)
			f = f * f * (1.6 - 0.6 * f)
			sun.mid(CFrame.new(up:Lerp(mid, f)) * CFrame.Angles(t * 1.6, t * 2.2, 0), math.max(0.04, k * (1 + 0.02 * math.sin(t * 60))), 0)
		end)
		local function where(a)
			local f = span(a * life, 0.76, 1.86)
			return up:Lerp(mid, f * f * (1.6 - 0.6 * f))
		end
		Fx.Sprite(where, F.blackhole, EMBER, 10, 58, life, { bright = 3, hold = 0.98, z = 5 })
		Fx.Sprite(where, V.glow, FLAME, 40, 86, life, { bright = 1.6, alpha = 0.4, hold = 0.96, z = -4 })
		U.gather(up, 34, 0.7, { c1 = EMBER, c2 = FLAME, rate = 90 })
	end)
	x.at(1.62, function()
		x.anim("palmDrive")
		x.sound("flame_dragon", 0.8, 0.8)
	end)
	x.at(1.72, function()
		x.impact(0.1, "burst", up)
		local h = x.hrp.Position + dir * 3
		ring(h, dir, STILL.shock, K.BLACK, 8, 44, 0.5, { bright = 1 })
		ring(h + dir, dir, STILL.shock, EMBER, 5, 34, 0.42)
		K.smoke(h, 5, 8, { speed = 40, spread = 90 })
		K.Lines(K.BLACK, 1.1, 0.9)
		x.shake(1.6)
		U.ground(c, F.vortex, FLAME, 86, 60, 1.2, { spin = -400, bright = 1.8, hold = 0.9, res = 1024 })
		U.ground(c, V.glow, INK, 80, 96, 3, { bright = 1, alpha = 0.1, hold = 0.9, y = 0.24, res = 512 })
	end)
	for i = 0, 5 do
		x.at(1.74 + i * 0.13, function()
			U.ground(c, V.ring, i % 2 == 0 and FLAME or EMBER, 74, 12, 0.42, { linear = true, res = 512, bright = 2 })
			K.ribbon(c + UP * 8, 58, i % 2 == 0 and FLAME or EMBER, i * 71, 0.45, { alpha = 0.12 })
			x.shake(0.4)
		end)
	end
	-- it lands, and does not stop
	local grow = 1.52
	x.at(2.86, function()
		x.impact(0.13, "ink", mid)
		local function size(a)
			local t = a * grow
			return (20 + 44 * out(span(t, 0, 0.9))) * (1 + 0.025 * math.sin(t * 40)) * (1 - 0.35 * span(t, 1.3, 1.5))
		end
		local heart = c + UP * 16
		U.sprite(heart, V.glow, FLAME, 90, 90, grow, { size = function(a) return size(a) * 2.1 end, bright = 1.6, alpha = 0.3, hold = 0.95, z = -6 })
		U.sprite(heart, V.glow, FLAME, 70, 70, grow, { size = function(a) return size(a) * 1.25 end, wide = function(a) return size(a) * (1.25 - 0.4 * span(a * grow, 1.25, 1.5)) end, bright = 2.6, alpha = 0, hold = 0.97, z = 0 })
		U.sprite(heart, F.blackhole, EMBER, 70, 70, grow, { size = function(a) return size(a) * 1.7 end, bright = 3, hold = 0.97, z = 2 })
		U.sprite(heart, V.glow, MILK, 30, 30, grow, { size = function(a) return size(a) * 0.62 end, bright = 2.8, hold = 0.97, z = 5 })
		K.wheel(58, EMBER, grow, function(t)
			return CFrame.new(heart) * CFrame.Angles(pi / 2 + 0.22 * math.sin(t * 2), 0, 0.2)
		end, { turn = 4, appear = 0.5, gone = 0.1, size = function(t) return 0.6 + 0.4 * out(span(t, 0, 0.9)) end })
		K.crack(c, 46, FLAME, 2.2)
		K.splat(c, 50, FLAME, 0.9)
		K.burst(heart, 120, FLAME, 0.6, { z = -2 })
		for i = 1, 10 do
			K.talons(polar(c, i / 10 * pi * 2, 27), rnd(16, 25), i % 2 == 0 and EMBER or FLAME, 1.2, { z = i * 0.1 })
		end
		U.rising(c, 34, grow, { tex = V.shard, c1 = K.BLACK, c2 = FLAME, rate = 34, size = 2.4, speed = 16, life = 1, gravity = 20, emit = 0 })
		x.shake(2.6)
		x.sound("ult_boom", 0.9, 0.8)
		x.sound("riser", 1.2, 0.6)
		K.Punch(12, 0.5)
	end)
	for i = 0, 4 do
		x.at(3.1 + i * 0.22, function()
			K.glint(c + UP * rnd(8, 30) + x.right * rnd(-26, 26), rnd(12, 26), MILK, 0.3, { z = 14 })
			ring(c + UP * (24 + i * 5), UP, STILL.shock, i % 2 == 0 and MILK or EMBER, 40, 96, 0.6)
			x.shake(0.7)
		end)
	end
	x.at(4.12, function()
		hush(x, 0.3)
		U.gather(c + UP * 16, 50, 0.22, { c1 = MILK, c2 = FLAME, rate = 160 })
	end)
	x.at(4.35, function()
		x.impact(0.18, "last", c + UP * 16)
		K.pillar(c, 190, 60, FLAME, 1.15, { core = MILK })
		U.sprite(c + UP * 18, F.boom, FLAME, 110, 130, 0.9, { bright = 3, hot = 1, z = 3 })
		U.sprite(c + UP * 18, F.star, EMBER, 90, 140, 0.6, { bright = 3, hot = 1, z = 10 })
		K.burst(c + UP * 16, 180, FLAME, 0.7, { z = 8 })
		K.splat(c, 66, FLAME, 1.1)
		K.crack(c, 60, FLAME, 1.2)
		for i = 1, 12 do
			local d = polar(Vector3.zero, i / 12 * pi * 2, 1)
			U.line(c + d * 8 + UP * 2, c + d * 74 + UP * 2, 1.4, i % 2 == 0 and EMBER or FLAME, 0.7, { draw = 0.14, hold = 0.4 })
		end
		K.blast(x, c, 44, FLAME, 4, { flash = MILK, dust = rgb(120, 70, 50) })
		U.rising(c, 50, 0.9, { tex = V.gleam, c1 = MILK, c2 = FLAME, rate = 70, size = 2, speed = 26, life = 1, gravity = 14 })
		x.sound("fin_solar", 0.8, 1)
		x.sound("ult_boom", 0.75, 1)
		K.Punch(16, 0.7)
	end)
	K.Film(x, {
		-- the hand
		{ 0, 0.88, function(a)
			local h = x.hand()
			return cam(h + dir * (5 - a * 1.6) + x.right * (2.2 - a) + UP * (0.4 + a * 0.5), h:Lerp(x.hrp.Position + UP * 1.4, 0.35), 8 - 9 * a), 46 + 6 * a
		end, true },
		-- from the ground up along the two raised arms
		{ 0.88, 1.66, function(a) return cam(at(x, 21 - a * 3, 9, 1.6), o + UP * (14 + 9 * out(a)), -5 + 3 * a), 78 end, true },
		-- over his shoulder, after it
		{ 1.66, 2.86, function(a) return cam(at(x, -19 + a * 11, 11 - a * 5, 5 + a * 3), c - x.right * 3 + UP * (17 - 5 * a), 6 - 8 * a), 74 - 8 * a end },
		-- far away, and still too near
		{ 2.86, 4.35, function(a) return cam(at(x, -24 + a * 4, 44 - a * 8, 5 + a * 3), c + UP * (18 + a * 2), -4 + 5 * a), 68 end },
		{ 4.35, 5.6, function(a) return cam(at(x, -19 - out(a) * 30, 17, 4 + out(a) * 6), c + UP * (27 - a * 6), 2), 76 end },
	})
end

-- 4. Rain of Ten Thousand Swords -------------------------------------------------------------------------------------------------
F5.varekh4 = function(x)
	hands(x)
	local o, c, dir = x.origin, x.center, x.dir
	x.anim("raiseSky", 0.8)
	x.sound("ulti_varekh4", 1, 1)
	x.grade({ tint = rgb(255, 214, 208), sat = 0.05, bright = -0.1, contrast = 0.24, dim = 0.28, clear = true })
	K.World(x, rgb(130, 0, 10), 0, 6.25, { r = 126, shift = function(t)
		return rgb(130, 0, 10):Lerp(rgb(220, 10, 20), span(t, 0.6, 0.8)):Lerp(rgb(255, 40, 40), span(t, 4.95, 5.05))
	end })
	-- the vow: a blade held up, and the ground on fire with it
	blade(x, "vowsword", 15, RED, 1.55, function(t)
		return CFrame.Angles(-0.16 + 0.1 * math.sin(t * 3), 0, 0.08)
	end)
	U.ground(o, V.burst, RED, 10, 30, 1.2, { spin = 60, bright = 2, hold = 0.6 })
	x.at(0.3, function()
		K.glint(x.hand() + UP * 13, 26, BLUSH, 0.42, { spin = 40 })
		x.sound("st_asura_2", 0.7, 0.6)
		x.sound("unsheathe", 0.8, 0.7)
	end)
	x.at(0.62, function()
		x.flash(RED, 0.5, 0.2)
		U.sprite(o + UP * 11, F.tornado, RED, 27, 33, 0.5, { bright = 2.4, hot = 0.6, hold = 0.7, z = -2 })
		U.ground(o, F.vortex, RED, 20, 56, 1.2, { spin = 500, bright = 2, res = 512 })
		K.smoke(o + UP * 2, 6, 8, { speed = 44, spread = 90 })
		K.burst(o + UP * 9 - dir * 7, 50, RED, 0.6, { z = -3 })
		for i = 1, 9 do
			local d = polar(Vector3.zero, i / 9 * pi * 2, 1)
			-- low in front of him, tall behind
			K.talons(o + d * rnd(9, 14), d:Dot(dir) > 0.2 and rnd(6, 9) or rnd(17, 26), RED, 0.52, { z = i * 0.1 - 1 })
		end
		x.shake(1.6)
		x.sound("blow_blood", 0.7, 0.7)
	end)
	local g = U.giant(x, 40, 4.4, function(t)
		return facing(o - dir * 15 + x.right * 5 + UP * (3 + 9 * smooth(span(t, 0.6, 1.4)) - 6 * smooth(span(t, 3.5, 4))), dir)
	end, { appear = 0.7 })
	x.at(0.75, function()
		g.act("raise", 0.62)
	end)
	-- the sky opens, and it is full
	local sky = c + UP * 74
	x.at(0.8, function()
		K.seal(CFrame.new(sky) * CFrame.Angles(pi, 0, 0), 66, RED, 4.2, { spin = -200, from = 0.1, hold = 0.9 })
		K.seal(CFrame.new(sky + UP * 6) * CFrame.Angles(pi, 1, 0), 40, BLUSH, 4.1, { spin = 260, from = 0.1, hold = 0.9, alpha = 0.2 })
		K.seal(c, 44, RED, 3.7, { spin = 130, from = 0.2, hold = 0.9 })
		-- the fire above it all, for the black blades to stand out against
		U.sprite(sky + UP * 26 + dir * 30, V.glow, DEEP, 150, 230, 3.3, { bright = 1.8, alpha = 0.1, hold = 0.9, z = -20, full = true, wide = 1.5 })
	end)
	-- rank upon rank of them, all pointing down; what has not fallen becomes the last one
	local ranks = x.low and 9 or 27
	for i = 1, ranks do
		local row = (i - 1) % 3
		local q = polar(sky - UP * (17 + row * 5), i * 2.3999, 17 + row * 13 + rnd(-3, 3))
		x.at(0.92 + i / ranks * 0.45, function()
			local h = U.model("vowsword", rnd(23, 31))
			h.tint(row == 1 and BLUSH or RED, 1)
			local late, life, turn = 0.92 + i / ranks * 0.45, 3.86 - (0.92 + i / ranks * 0.45), rnd(0, 6)
			U.actor(h, life, function(_, a)
				local t = a * life
				local go = smooth(span(t + late, 3.4, 3.84))
				local p = q:Lerp(sky + UP * 6, go) + UP * math.sin(t * 2 + i) * 0.7
				h.mid(CFrame.new(p) * CFrame.Angles(pi, turn + t * 0.5, 0), math.max(0.05, out(span(t, 0, 0.25)) * (1 - 0.8 * go)), 1 - span(t, 0, 0.1))
			end)
		end)
	end
	-- fourteen beats, two swords in each. The first of them hang ready while the eye looks up
	for i = 0, 13 do
		local hit = 1.7 + i * 0.14
		for k = 1, x.low and 1 or 2 do
			local p = polar(c, i * 2.4 + k * 2.1, 6 + ((i * 7 + k * 13) % 32))
			local born = math.max(0.95 + (i % 7) * 0.05, hit - 1)
			x.at(born, function()
				K.sword("vowsword", p, rnd(19, 27), (i + k) % 4 == 0 and BLUSH or RED, { wait = hit - born - 0.15, fall = 0.15, stay = 4.95 - hit, high = 62, sink = 0.2, slant = -dir * rnd(8, 16) + x.right * rnd(-6, 6), land = function()
					U.ground(p, STILL.shock, RED, 4, 21, 0.3, { still = true, bright = 2.4 })
					U.ground(p, F.fissure, RED, 9, 15, 1.4, { bright = 2 })
					if k == 1 then
						K.burst(p + UP * 3, 20, RED, 0.4)
						K.splinters(p + UP, 1.7, 5, 50, BLUSH, RED, { dir = UP, spread = 60 })
						x.shake(0.6)
						x.sound("st_asura", 0.85 + (i % 4) * 0.08, 0.35)
					end
				end })
			end)
		end
	end
	-- and one that is not like the others
	x.at(3.3, function()
		x.anim("ultPoint")
		g.act("smash", 0.62)
		U.gather(sky - UP * 10, 50, 0.6, { c1 = BLUSH, c2 = RED, rate = 110 })
		x.sound("riser", 1.4, 0.7)
		K.sword("vowsword", c, 78, RED, { wait = 0.62, fall = 0.33, stay = 1.15, high = 76, sink = 0.16, slant = Vector3.new(0.1, 0, 0.1), appear = 0.35, quiet = true })
	end)
	x.at(4.25, function()
		x.impact(0.13, "shatter", c + UP * 4)
		ring(c + UP * 2, UP, STILL.shock, RED, 20, 130, 0.6, { res = 1024 })
		K.crack(c, 54, RED, 2.1)
		K.splat(c, 56, RED, 0.9)
		K.burst(c + UP * 8, 104, RED, 0.6)
		for i = 1, 9 do
			K.talons(polar(c, i / 9 * pi * 2 + 0.2, 20), rnd(18, 27), RED, 0.9, { z = i * 0.1 })
		end
		K.blast(x, c, 28, RED, 4, { boom = false, dust = rgb(110, 50, 50) })
		x.sound("ult_boom", 0.9, 0.9)
		K.Punch(12, 0.4)
	end)
	-- two cuts across everything
	local heart = c + UP * 17
	local function cross(turn, life, first)
		K.slit(heart, 190, RED, turn, life, first and 1.3 or 2.4)
		K.rend(heart, first and 84 or 104, RED, turn, life, { z = 7, bright = 3 })
	end
	x.at(4.55, function()
		x.anim("slash1")
		hush(x, 0.3)
		x.sound("swing_3", 0.7, 0.8)
		cross(-38, 1.3, true)
		x.shake(1.4)
	end)
	x.at(4.8, function()
		x.anim("slash2")
		x.sound("swing_2", 0.7, 0.8)
	end)
	x.at(4.95, function()
		x.impact(0.17, "x", heart)
		cross(218, 1.25)
		cross(-38, 1.25)
		K.burst(heart, 120, RED, 0.6, { z = -6 })
		K.glint(heart, 70, BLUSH, 0.4, { z = 18, rot = 45 })
		-- the swords in the ground go up with it, left and right of the cross
		for i = 0, x.low and 7 or 13 do
			local p = c + x.right * (i % 2 == 0 and 1 or -1) * (30 + i * 3.4) + dir * ((i * 7) % 24 - 6)
			Fx.After((i % 5) * 0.03, function()
				K.pillar(p, rnd(40, 70), 7, i % 3 == 0 and BLUSH or RED, 0.8)
			end)
		end
		K.blast(x, c, 46, RED, 4, { flash = BLUSH, boom = false, dust = rgb(120, 50, 50) })
		U.sprite(c + UP * 24, F.petals, RED, 90, 124, 1.35, { bright = 2 })
		x.sound("fin_asura", 0.75, 1)
		x.sound("ult_boom", 0.7, 1)
		K.Punch(16, 0.7)
		K.Lines(RED, 0.6, 1)
	end)
	K.Film(x, {
		-- along the blade to its point
		{ 0, 0.62, function(a)
			local h = x.hand()
			return cam(at(x, 6.4 - a * 1.4, -4.6, 1.4 + a * 1.4), h + UP * (0.4 + 9 * smooth(a)), 9 - 6 * a), 58
		end, true },
		{ 0.62, 1.12, function(a) return cam(at(x, 22 + a * 6, 7, 3.4), o + UP * (9 + a * 4), -5), 64 end, true },
		-- up: it is full of them
		{ 1.12, 1.68, function(a) return cam(c - dir * (44 - a * 9) + x.right * (12 - a * 6) + UP * 3, sky - UP * (25 - a * 8), 9 - 12 * a), 78 end, true },
		-- in the middle of the rain
		{ 1.68, 2.62, function(a) return cam(polar(c, 0.6 + a * 0.9, 25 - a * 5, 3 + a * 2), c + UP * (9 - a * 2), -7 + 8 * a), 76 end },
		{ 2.62, 3.42, function(a) return cam(at(x, -18 + a * 4, -34 + a * 8, 21 - a * 4), c + UP * 13, 4), 66 end },
		-- under the great one
		{ 3.42, 4.18, function(a) return cam(c + x.right * (52 - a * 6) - dir * (4 + a * 8) + UP * 3, c + UP * (58 - 34 * a * a), 8 - 7 * a), 78 end },
		{ 4.18, 4.5, function(a) return cam(at(x, 6, 58 - a * 3, 8), c + UP * (26 - a * 2), 3), 74 end },
		-- him small, and in front of him the cross
		{ 4.5, 6.4, function(a) return cam(at(x, -17 - out(a) * 9, -4 + a * 2, 4.2 + a), heart - UP * (5 - a * 2), 2 - 3 * a), 76 end },
	})
end

-- 5. The Last Dawn -----------------------------------------------------------------------------------------------------------------
F5.varekh5 = function(x)
	hands(x)
	local o, c, dir = x.origin, x.center, x.dir
	x.anim("ultHover", 0.72)
	x.sound("ulti_varekh5", 1, 1)
	x.grade({ tint = rgb(255, 226, 200), sat = 0.05, bright = -0.08, contrast = 0.22, dim = 0.28, clear = true })
	local NIGHT, FIRE = rgb(120, 10, 24), rgb(255, 60, 40)
	K.World(x, NIGHT, 0, 7.95, { r = 150, fadeOut = 0.5, shift = function(t)
		return NIGHT:Lerp(rgb(190, 60, 20), span(t, 0.2, 1.2)):Lerp(K.BLACK, span(t, 3.95, 4.3)):Lerp(FIRE, span(t, 5.5, 5.6)):Lerp(DAWN, span(t, 6.6, 6.8))
	end })
	-- behind him a god stands up, and behind the god a sun that gives no light
	local far = o - dir * 58 + UP * 40
	local h = U.model("darksun", 62)
	h.tint(FIRE, 1)
	U.actor(h, 4.1, function(_, a)
		local t = a * 4.1
		h.mid(CFrame.new(far - UP * 46 * (1 - out(span(t, 0, 1.3)))) * CFrame.Angles(t * 0.2, t * 0.3, 0), 1, span(t, 3.8, 4.1))
	end)
	U.sprite(function(a) return far - UP * 46 * (1 - out(span(a * 4.1, 0, 1.3))) end, V.glow, FIRE, 150, 176, 4.1, { bright = 2, alpha = 0.15, hold = 0.9, z = -20, full = true })
	K.wheel(118, GOLD, 4.1, function(t)
		return facing(far + dir * 8 - UP * 46 * (1 - out(span(t, 0, 1.3))), dir)
	end, { turn = 0.5, appear = 0.9 })
	local g = U.giant(x, 46, 7.4, function(t)
		local rise = smooth(span(t, 0.1, 1.3))
		-- between two shots it changes its place: behind the eye for the line, beside him for the morning
		local put = t < 5.28 and o - dir * 24 or t < 6.2 and o - dir * 46 or o - dir * 4 - x.right * 44
		return facing(put + UP * (-20 + 25 * rise + math.sin(t * 1.6) * 0.8), dir)
	end, { appear = 0.6 })
	x.at(0.5, function()
		g.act("cast", 0.5)
		x.sound("burst_out", 0.8, 0.5)
	end)
	K.seal(o, 16, GOLD, 4, { spin = 160, from = 0.2, hold = 0.9 })
	U.rising(o, 24, 3.6, { tex = V.gleam, c1 = DAWN, c2 = GOLD, rate = 16, size = 1.3, speed = 7, life = 1.4 })
	K.cubes(x.low and 5 or 10, 3.4, GOLD, 3.7, function(i, t)
		-- on both sides of him, never in front
		local side = i % 2 == 0 and 1 or -1
		return CFrame.new(at(x, -4 - (i % 4) * 7, side * (13 + (i * 5) % 17), -2 + t * (3 + i % 3 * 1.6) + (i % 4) * 3))
	end)
	-- he raises one hand
	x.at(1.35, function()
		x.anim("raiseSky", 0.55)
		K.glint(x.hand() + UP * 2, 14, DAWN, 0.9, { spin = 90, z = 1 })
		x.sound("riser", 0.9, 0.6)
	end)
	-- and what was behind him is above them
	local eye, big = c + UP * 38, nil
	x.at(2.2, function()
		big = U.model("darksun", 40)
		big.tint(GOLD, 1)
		local life = 2.05
		U.actor(big, life, function(_, a)
			local t = a * life
			big.mid(CFrame.new(eye) * CFrame.Angles(t * 0.8, t * 1.1, 0), math.max(0.03, out(span(t, 0, 0.5)) * (1 - 0.97 * smooth(span(t, 1.72, 2.02)))), 0)
		end)
		local function shrink(a, s)
			return s * out(span(a * life, 0, 0.5)) * (1 - 0.95 * smooth(span(a * life, 1.72, 2.02)))
		end
		U.sprite(eye, F.blackhole, GOLD, 100, 118, life, { size = function(a) return math.max(0.5, shrink(a, 122)) end, bright = 3.2, hold = 0.99, z = 8 })
		K.wheel(88, GOLD, life, function(t)
			return CFrame.new(eye) * CFrame.Angles(pi / 2 + 0.3, t * 0.7, 0.16)
		end, { turn = 5, appear = 0.5, size = function(t) return 1 - 0.95 * smooth(span(t, 1.72, 2.02)) end, gone = 0.05 })
		U.ground(c, F.vortex, FIRE, 130, 92, life, { spin = -900, bright = 1.9, hold = 0.9, res = 1024 })
		K.seal(c, 56, GOLD, life, { spin = -300, from = 0.4, hold = 0.9 })
		U.gather(eye, 70, 1.7, { c1 = GOLD, c2 = FIRE, rate = x.low and 40 or 110 })
		K.cubes(x.low and 5 or 9, 4.4, GOLD, 1.95, function(i, t)
			local k = smooth(t / 1.95)
			return CFrame.new(polar(c, i * 0.55 + t * (0.6 + 3 * k), (52 - (i % 4) * 8) * (1 - 0.92 * k), 2 + 36 * k + (i % 3) * 5 * (1 - k)))
		end)
		x.sound("gravity_star", 0.7, 0.8)
	end)
	for i = 0, 7 do
		x.at(2.5 + i * 0.16, function()
			U.ground(c, V.ring, i % 2 == 0 and GOLD or RED, 124, 16, 0.46, { linear = true, res = 512, bright = 2 })
			K.ribbon(eye - UP * 8, 104 - i * 4, i % 2 == 0 and GOLD or RED, i * 67, 0.5, { alpha = 0.15, z = 10 })
			x.shake(0.4 + i * 0.12)
		end)
	end
	-- the hand closes. Nothing is left, not even a sound
	x.at(3.94, function()
		x.anim("command", 0.8)
		hush(x, 1.3)
	end)
	x.at(4.26, function()
		K.glint(eye, 70, WHITE, 0.4, { z = 14 })
		x.flash(K.BLACK, 1, 0.5)
	end)
	x.at(4.45, function()
		-- a blade is drawn in the dark
		x.anim("ultPoint", 1.1)
		blade(x, "dawnsword", 17, DAWN, 1.2, function(t)
			return CFrame.Angles(-1.25 + 1.1 * smooth(span(t, 0.3, 0.75)), 0, 0.5 - 0.5 * smooth(span(t, 0.3, 0.75)))
		end)
		K.eyes(x.hrp.Position + UP * 22 - dir * 10, 20, GOLD, 0.95)
		x.sound("unsheathe", 0.7, 0.8)
	end)
	x.at(5.02, function()
		K.glint(x.hand() + UP * 14, 40, WHITE, 0.34, { spin = 50 })
		x.sound("gather", 0.8, 0.6)
	end)
	local sky = c + UP * 26
	x.at(5.3, function()
		x.anim("sweep", 0.9)
		g.act("strike1", 1.1)
		x.sound("swing_3", 0.5, 0.9)
	end)
	-- one line, from one end of the sky to the other
	x.at(5.42, function()
		U.line(sky - x.right * 190 + UP * 34, sky + x.right * 190 - UP * 34, 1.2, DAWN, 1.3, { draw = 0.1, hold = 0.9 })
	end)
	x.at(5.5, function()
		x.impact(0.17, "cut", sky)
		K.slit(sky, 380, GOLD, 10, 1.1, 2.6)
		K.rend(sky, 150, GOLD, 10, 1.2, { z = 3, bright = 3.2 })
		K.rend(sky - x.right * 60 + UP * 10.6, 90, RED, 10, 1.1, { bright = 2.6 })
		K.rend(sky + x.right * 60 - UP * 10.6, 90, RED, 10, 1.1, { bright = 2.6 })
		for i = -4, 4 do
			local p = c + x.right * i * 15
			Fx.After(math.abs(i) * 0.03, function()
				U.ground(p, F.fissure, GOLD, 22, 34, 1.2, { bright = 2.4 })
				K.talons(p + dir * rnd(-9, 9), rnd(18, 26), i % 2 == 0 and GOLD or RED, 0.9)
			end)
		end
		K.blast(x, c, 34, GOLD, 4, { boom = false, dust = rgb(120, 80, 70) })
		x.sound("fin_eclipse", 0.8, 0.9)
		K.Punch(12, 0.4)
	end)
	x.at(6.2, function()
		hush(x, 0.36)
		x.anim("ultHover", 1)
		g.act("raise", 0.8)
		K.glint(c + UP * 4, 60, DAWN, 0.45, { z = 10, spin = 30 })
		U.gather(c + UP * 6, 70, 0.36, { c1 = WHITE, c2 = GOLD, rate = 160 })
	end)
	-- then, light
	x.at(6.6, function()
		x.impact(0.21, "last", c + UP * 12)
		K.pillar(c, 260, 100, GOLD, 1.5)
		U.sprite(c + UP * 24, F.star, GOLD, 150, 230, 0.8, { bright = 3.2, hot = 1, z = 14 })
		K.burst(c + UP * 20, 260, RED, 0.75, { z = 10 })
		K.splat(c, 90, GOLD, 1.2)
		K.crack(c, 80, GOLD, 1.5, { cool = RED })
		K.wheel(120, GOLD, 1.35, function(t)
			return CFrame.new(c + UP * (6 + t * 60)) * CFrame.Angles(pi / 2, 0, 0)
		end, { turn = 6, appear = 0.3, gone = 0.5 })
		for i = 0, 3 do
			Fx.After(i * 0.12, function()
				ring(c + UP * (4 + i * 24), UP, STILL.shock, i % 2 == 0 and DAWN or GOLD, 30, 210 - i * 24, 0.8, { res = 1024 })
			end)
		end
		for i = 1, 14 do
			local d = polar(Vector3.zero, i / 14 * pi * 2, 1)
			U.line(c + d * 10 + UP * 2, c + d * 100 + UP * 2, 1.8, i % 2 == 0 and GOLD or RED, 0.9, { draw = 0.14, hold = 0.4 })
		end
		for i = 0, 2 do
			Fx.After(i * 0.25, function()
				U.sprite(c + UP * (24 + i * 16), F.petals, i == 1 and DAWN or GOLD, 110, 150, 1.3, { bright = 2.2, z = 8 })
			end)
		end
		K.blast(x, c, 58, GOLD, 4, { flash = DAWN, dust = rgb(170, 130, 90) })
		U.rising(c, 60, 1.3, { tex = V.petal, c1 = WHITE, c2 = GOLD, rate = 44, size = 2.4, speed = 10, life = 1.6, gravity = 6 })
		x.sound("ult_boom", 0.65, 1)
		x.sound("heaven_bolt", 0.7, 0.8)
		K.Punch(20, 0.9)
		K.Lines(DAWN, 0.7, 1)
	end)
	K.Film(x, {
		-- they look up at him, and see how much is behind him
		{ 0, 1.35, function(a) return cam(at(x, 38 - a * 6, -6 + a * 3, 2.4 + a * 2), o + UP * (17 + 10 * smooth(a)), 4 - 4 * a), 76 end, true },
		-- one hand
		{ 1.35, 2.2, function(a)
			local p = x.hrp.Position
			return cam(p + dir * (8 - a * 1.5) - x.right * (3.4 - a * 2) + UP * (5 + a), p + UP * (8 + a * 1.4), -6 + 4 * a), 62
		end, true },
		{ 2.2, 3.2, function(a) return cam(polar(c, 3.6 + a * 0.7, 74 - a * 8, 5 + a * 4), eye - UP * (15 - a * 3), 7 - 9 * a), 76 end },
		{ 3.2, 4.3, function(a) return cam(c - dir * (44 - a * 6) + x.right * 14 + UP * 2.4, eye - UP * 3, -10 + 8 * a), 82 - 22 * a end },
		-- the dark
		{ 4.3, 5.3, function(a) return cam(at(x, 13 - a * 4, 4.5 - a * 2, 2.4 + a), x.hrp.Position + UP * (4 + a * 3.4), 5 - 6 * a), 60 end, true },
		-- the line
		{ 5.3, 6.2, function(a) return cam(at(x, -15 - a * 6, 3, 4 + a), c + UP * (23 - a * 3), -2 + 2 * a), 84 end },
		{ 6.2, 6.6, function(a) return cam(at(x, 6 + a * 4, 7, 2.6), c + UP * 6, 6), 56 + 8 * a end },
		-- the morning
		{ 6.6, 8.2, function(a) return cam(at(x, -36 - out(a) * 32, 14 - a * 6, 7 + out(a) * 9), c + UP * (40 + a * 5), 0), 80 end },
	})
end
return F5
