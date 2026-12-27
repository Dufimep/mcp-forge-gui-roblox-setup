-- StarterPlayer.StarterPlayerScripts.Client.TechFxB (ModuleScript)
-- Technique effects: Water, Earth, Spirit Eyes, body arts and Log Swap. Times match Shared.Techniques.
local Players = game:GetService("Players")
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local CharAnim = require(script.Parent.CharAnim)
local Sound = require(script.Parent.Sound)
local V, WHITE, UP, rnd, polar, span, smooth, back = U.V, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth, U.back
local rgb = Color3.fromRGB
local pi = math.pi
local INK = U.INK
local ROCK = rgb(132, 118, 104)
local DUST = rgb(178, 156, 130)
local F = {}
local F_, STILL = U.F, U.STILL

local function facing(pos, dir)
	return CFrame.lookAt(pos, pos + dir)
end

-- Water -------------------------------------------------------------------------------------------------
F.bubble_prison = {
	main = function(x)
		Fx.Burst(x.hand() + x.dir, { tex = V.glow, c1 = WHITE, c2 = x.c1, size = 1, count = 12, speed = 20, life = 0.5, gravity = -20, emit = 0.3 })
	end,
	prison = function(x, pos, radius, seconds)
		local r = radius + 4
		local c = pos + UP * r * 0.75
		local function swell(k)
			return function(a)
				return r * 2 * k * back(span(a * seconds, 0, 0.25))
			end
		end
		U.sprite(c, V.glow, x.c2, 1, 1, seconds, { size = swell(1.9), hold = 0.95, alpha = 0.45, bright = 1.3, z = -r })
		-- the globe itself: a back and a front, turning past each other, with a current shut up inside
		U.sprite(c, F_.bubble, x.c2, 1, 1, seconds, { size = swell(1.34), hold = 0.95, alpha = 0.1, bright = 1.6, rot = 140, z = -r * 0.5 })
		U.sprite(c, F_.vortex, x.hue, 1, 1, seconds, { size = swell(0.95), hold = 0.95, alpha = 0.45, bright = 1.7, spin = seconds * 200 })
		U.sprite(function(a)
			return c + UP * math.sin(a * seconds * 3) * 0.35
		end, F_.bubble, x.hue:Lerp(x.c1, 0.5), 1, 1, seconds, { size = swell(1.42), hold = 0.95, bright = 2.3, z = r * 0.8 })
		U.sprite(pos + UP * r * 0.9, F_.splash, x.c1, r * 2.4, r * 3.2, 0.75, { bright = 2, z = 1.5 })
		Fx.Impact(c, r * 0.8, x.c1, x.c2, { smoke = false, tex = V.glow, flash = 0.7 })
		for i = 0, 1 do
			Fx.Flat(CFrame.new(c) * CFrame.Angles(0.4 - i, 0, 0.5 * i), V.vortex, i == 0 and WHITE or x.c1, r * 1.3, r * 2, seconds, { spin = seconds * 420, linear = true, hold = 0.95, alpha = 0.35 })
		end
		U.rising(pos + UP, r * 0.7, seconds, { tex = V.ring, c1 = WHITE, c2 = x.c1, rate = 12, size = 0.7, life = 0.8, speed = 5, gravity = 8 })
		Fx.After(seconds, function()
			Fx.Impact(c, r, x.c1, x.c2, { smoke = false, tex = V.glow })
			U.sphere(c, r * 2, r * 3, 0.25, x.c1, { mat = U.FIELD, t0 = 0.2 })
			Fx.Burst(c, { tex = V.glow, c1 = WHITE, c2 = x.c1, size = 1.8, count = 26, speed = 40, life = 0.8, gravity = -60, emit = 0.3 })
			U.ground(pos, V.ripple, WHITE, r, r * 4, 0.6, { alpha = 0.2 })
			U.Geyser(pos, r * 3, r * 0.9, 0.6, x.c1, x.c2)
			U.sprite(pos + UP * r * 1.3, F_.splash, x.hue:Lerp(x.c1, 0.4), r * 3.4, r * 4.6, 0.85, { bright = 2.3, hot = 0.8, z = 2 })
			Sound.Play("hit", 0.7, 0.5)
		end)
	end,
}

function F.tidal_serpent(x)
	local L = 34
	U.ground(x.ahead(3), V.vortex, x.c1, 6, 22, 0.8, { spin = 700, hold = 0.5 })
	U.Serpent(x, 1.05, function(a)
		-- spiral up, then dive
		local up = a < 0.6 and a / 0.6 or 1
		local dive = span(a, 0.6, 1)
		return x.ahead(3 + L * a, 2 + 17 * smooth(up) - 18 * dive * dive) + x.right * math.cos(a * 13) * 6 * (1 - dive)
	end, { size = 8, tint = x.c1, film = F_.stream, drip = { tex = V.glow, c1 = WHITE, c2 = x.c2, size = 1.6, count = 4, speed = 14, life = 0.75, gravity = -50, emit = 0.3 } })
	for i = 0, 3 do
		x.at(0.35 + i * 0.16, function()
			U.Geyser(x.ahead(8 + i * 8), 12, 4, 0.55, x.c1, x.c2)
			U.sprite(x.ahead(8 + i * 8, 5), F_.splash, x.hue, 11, 16, 0.7, { bright = 2.1, hot = 0.6 })
			x.shake(0.4)
		end)
	end
	x.at(1.05, function()
		local p = x.ahead(L)
		U.shock(x, p, 12, { flash = false, stop = 0, dust = rgb(224, 246, 255), rock = x.c2, tex = V.glow, crack = false, shake = 1.8 })
		U.Geyser(p, 34, 12, 0.9, x.c1, x.c2)
		U.sprite(p + UP * 10, F_.splash, x.hue, 28, 36, 0.95, { bright = 2.4, hot = 0.9, z = 2 })
		for i = 1, 6 do
			U.Geyser(polar(p, i / 6 * pi * 2, 8), 14, 4, 0.6, x.c1, x.c2)
		end
		x.sound("ult_boom", 1.2, 0.4)
	end)
end

function F.tsunami_wave(x)
	local w = x.tech.sweep
	local n = x.low and 3 or 4
	-- a wall of water shoulder to shoulder, rolling forward: a dark luminous body, light standing in it, foam on top
	local total = w.time + 0.3
	local step = (w.w * 2 + 6) / n
	-- three rows of it, the deep one behind, each a wall of moving water that rears up, runs and falls together
	for row = 1, x.low and 1 or 3 do
		local m = row == 2 and n - 1 or n
		for i = 1, m do
			local side = (i - (m + 1) / 2) * step
			local late = (row - 1) * 0.05 + math.abs(i - (m + 1) / 2) * 0.02
			local color = row == 1 and x.c1:Lerp(WHITE, 0.25) or row == 2 and x.hue:Lerp(x.c1, 0.4) or x.c2:Lerp(rgb(4, 20, 60), 0.35)
			local tall = ({ 17, 21, 25 })[row]
			local function height(a)
				local t = a * total
				return math.max(0.05, tall * (0.2 + 0.8 * smooth(span(t - late, 0, 0.3))) * (1 - 0.85 * span(t, w.time, total) ^ 1.5) * (1 + math.sin(t * 9 + i * 2 + row) * 0.04))
			end
			U.sprite(function(a)
				local k = span(a * total - late, 0, w.time)
				return x.ahead(3 + w.length * k - row * 2.4) + x.right * side + UP * (height(a) * 0.46 - 0.6)
			end, F_.wave, color, 1, 1, total, { size = height, wide = function()
				return step * 1.75
			end, hold = 0.82, alpha = row == 3 and 0.12 or 0.03, bright = row == 1 and 2.2 or 1.8, z = 3 - row * 1.4, fadeIn = 0.06 })
		end
	end
	Fx.Run(w.time, function(a, dt)
		if a > 0.28 and math.random() < dt * 30 then
			for i = 1, x.low and 3 or 6 do
				local p = x.ahead(3 + w.length * a) + x.right * rnd(-w.w, w.w)
				Fx.Burst(p + UP * 17, { tex = V.glow, c1 = WHITE, c2 = x.c1, size = 1.5, count = 3, speed = 26, life = 0.8, dir = x.dir + UP * 0.6, spread = 40, gravity = -50, emit = 0.3 })
				Fx.Burst(p + UP * 1.5 + x.dir * 3, { tex = V.smoke, c1 = rgb(224, 244, 255), c2 = x.c2, emit = 0.1, size = 3.4, grow = 1.6, endSize = 6, count = 1, speed = 16, life = 0.8, alpha = 0.3, dir = x.dir + UP * 0.4, spread = 40, gravity = -6 })
			end
		end
	end)
	for i = 1, 6 do
		x.at(w.time * i / 6, function()
			U.ground(x.ahead(w.length * i / 6), V.ripple, x.hue:Lerp(x.c1, 0.5), 16, 38, 0.8, { alpha = 0.35 })
			x.shake(0.9)
		end)
	end
	x.at(w.time, function()
		for i = -2, 2 do
			U.Geyser(x.ahead(w.length) + x.right * i * 7, 22, 7, 0.7, x.c1, x.c2)
			U.sprite(x.ahead(w.length, 9) + x.right * i * 8, F_.splash, i % 2 == 0 and x.hue or x.c1, 20, 28 - math.abs(i) * 3, 0.95, { bright = 2.3, hot = 0.7, z = 1 })
		end
	end)
end

-- Earth -------------------------------------------------------------------------------------------------
local function spire(x, p, h, life, lean)
	local m = U.model("spire", h)
	local rot = CFrame.Angles(rnd(-0.2, 0.2), rnd(0, 6), rnd(-0.2, 0.2))
	U.actor(m, life, function(_, a)
		local up = a < 0.12 and back(a / 0.12) or 1 - span(a, 0.75, 1) ^ 2
		m.put(facing(p - UP * h * (1 - up), lean or x.dir) * CFrame.Angles(-0.28, 0, 0) * rot, 1)
	end)
	Fx.Debris(p, ROCK, Enum.Material.Slate, 2, 1)
	-- light breaks out of the ground, then the dust follows it up
	U.beam(p, h * 1.5, h * 0.7, 0.4, x.c1, { from = 0.3, alpha = 0.15, bright = 1.4 })
	U.sprite(p + UP * h * 0.35, F_.dust, DUST:Lerp(x.c1, 0.2), h * 1.3, h * 2, 0.9, { bright = 1.5, alpha = 0.1, z = 1 })
	Fx.Burst(p + UP, { tex = V.streak, c1 = WHITE, c2 = x.c1, size = 2.4, count = 5, speed = 60, life = 0.3, dir = UP, spread = 35, gravity = -20, drag = 5 })
	Fx.Burst(p + UP, { tex = V.smoke, c1 = DUST, c2 = rgb(92, 78, 68), emit = 0, size = h * 0.4, grow = 1.6, endSize = h * 0.8, count = 4, speed = 26, life = 1, alpha = 0.3, dir = UP, spread = 55, drag = 5, gravity = 4 })
end

function F.rising_spires(x)
	local w = x.tech.sweep
	for i = 1, 8 do
		x.at(w.time * i / 8, function()
			local p = x.ahead(w.length * i / 8) + x.right * (i % 2 == 0 and 1.6 or -1.6)
			spire(x, p, 6 + i * 0.9, 0.95)
			if not x.low then
				spire(x, p + x.right * rnd(-4, 4), 4 + i * 0.4, 0.8)
			end
			U.ground(p, V.fissure, x.c1, 7, 14, 1.1, { hold = 0.4, cool = rgb(80, 44, 20) })
			U.sprite(p + UP * 2, V.gleam, x.c1, 5, 12, 0.12, { bright = 1.8 })
			-- the vein of light the stone grows from breaks open with it
			U.sprite(p + UP * (7 + i * 0.6), F_.pillar, x.hue, 9, 15 + i, 0.5, { wide = 0.55, bright = 2.2, hot = 0.9, hold = 0.35, z = -1.5 })
			U.ground(p, STILL.shock, x.c1, 4, 17 + i, 0.4, { res = 512, bright = 2 })
			x.shake(0.6)
			x.sound("slam", 1.1 + i * 0.04, 0.3)
		end)
	end
end

function F.stone_bulwark(x)
	local w = x.tech.wall
	local h = U.model("wall", 11)
	local at = x.ahead(7)
	U.ground(at, V.ring, x.c1, 6, 26, 0.45, {})
	U.ground(at, V.fissure, x.c1, 12, 24, 1.4, { hold = 0.4, cool = rgb(80, 44, 20) })
	-- a ward burns on the stones for as long as they stand, and the earth it came from hangs in the air
	U.ground(at, STILL.shock, x.c1, 8, 34, 0.45, { res = 1024, bright = 2.3 })
	x.at(0.18, function()
		Fx.Flat(facing(at + UP * 6 + x.dir * 1.4, x.dir) * CFrame.Angles(pi / 2, 0, 0), STILL.sigil, x.hue, 6, 15, w.seconds - 0.2, { res = 1024, hold = 0.85, spin = 60, bright = 2.3 })
		Fx.Flat(facing(at + UP * 6 - x.dir * 1.6, x.dir) * CFrame.Angles(pi / 2, 0, 0), STILL.sigil, x.c1, 6, 13, w.seconds - 0.2, { res = 1024, hold = 0.85, spin = -60, bright = 2.1, alpha = 0.15 })
	end)
	for i = -1, 1 do
		U.sprite(at + x.right * i * 7 + UP * 5, F_.dust, DUST:Lerp(x.c1, 0.15), 11, 18, 1, { bright = 1.6, alpha = 0.08, z = 1.5 })
		U.sprite(at + x.right * i * 6 + UP * 11, F_.pillar, x.hue, 14, 24, 0.7, { wide = 0.5, bright = 2.1, hot = 0.8, hold = 0.35, z = -1.5 })
	end
	for i = -2, 2 do
		Fx.Debris(at + x.right * i * 3.5, ROCK, Enum.Material.Slate, 2, 1.3)
		Fx.Burst(at + x.right * i * 3.5 + UP, { tex = V.smoke, c1 = DUST, c2 = rgb(92, 78, 68), emit = 0, size = 4, grow = 1.6, endSize = 8, count = 4, speed = 26, life = 1, alpha = 0.3, dir = UP * 0.8 + x.dir * 0.4, spread = 50, drag = 5 })
		U.beam(at + x.right * i * 3.5, 15, 6, 0.45, x.c1, { from = 0.3, alpha = 0.2, bright = 1.4 })
	end
	x.shake(1.3)
	U.actor(h, w.seconds + 0.3, function(_, a)
		local t = a * (w.seconds + 0.3)
		local up = back(span(t, 0, 0.22)) * (1 - span(t, w.seconds, w.seconds + 0.3) ^ 2)
		h.put(facing(at - UP * 11 * (1 - up), x.dir), 1)
	end, function()
		Fx.Debris(at + UP * 3, ROCK, Enum.Material.Slate, 8, 1.6)
	end)
end

function F.boulder_crash(x)
	local w = x.tech.sweep
	local h = U.model("boulder", 11)
	U.actor(h, w.time, function(_, a, dt)
		local d = 3 + (w.length - 3) * a
		local p = x.ahead(d, 5.4 + math.abs(math.sin(a * 12)) * 1.2)
		h.mid(facing(p, x.dir) * CFrame.Angles(-d / 5.5, 0, 0), 0.4 + 0.6 * span(a, 0, 0.12))
		if math.random() < dt * 26 then
			Fx.Burst(x.ahead(d - 4) + UP * 1.5, { tex = V.smoke, c1 = DUST, c2 = rgb(92, 78, 68), emit = 0, size = 5, grow = 1.7, endSize = 10, count = 3, speed = 24, life = 1.2, alpha = 0.25, dir = UP - x.dir * 0.8, spread = 45, drag = 4, gravity = 4 })
			Fx.Burst(x.ahead(d) + UP, { tex = V.streak, c1 = x.c1, c2 = x.hue, size = 2.6, count = 5, speed = 60, life = 0.35, dir = UP - x.dir * 0.5, spread = 50, gravity = -30, drag = 4 })
			U.ground(x.ahead(d), V.fissure, x.c1, 10, 17, 1.2, { hold = 0.4, cool = rgb(80, 44, 20) })
			x.shake(0.6)
		end
	end)
	-- it burns with the speed it has: fire of its own colour streams off it, dust rolls up behind
	U.current(function(a)
		return x.ahead(3 + (w.length - 3) * a, 6)
	end, w.time, { film = F_.stream, size = 15, n = 5, lag = 0.045, c1 = x.c1, c2 = x.hue, bright = 1.9 })
	for i = 1, 6 do
		x.at(w.time * i / 6, function()
			U.sprite(x.ahead(w.length * i / 6 - 4, 5) + x.right * (i % 2 == 0 and 3 or -3), F_.dust, DUST:Lerp(x.c1, 0.2), 12, 20, 1.1, { bright = 1.5, alpha = 0.08 })
			U.ground(x.ahead(w.length * i / 6), STILL.shock, x.c1, 6, 22, 0.4, { res = 512, bright = 1.9 })
		end)
	end
	x.at(w.time + 0.05, function()
		local p = x.ahead(w.length)
		U.shock(x, p, 14, { flash = false, stop = 0, dust = rgb(214, 198, 178), rock = ROCK, shake = 2.2 })
		for i = 1, 3 do
			Fx.Debris(p + UP * 4, ROCK, Enum.Material.Slate, 6, 2.4)
		end
		for i = 1, 6 do
			local a = i / 6 * pi * 2
			spire(x, polar(p, a, 10), 6, 0.9, polar(Vector3.zero, a, 1))
		end
		x.sound("ult_boom", 0.95, 0.5)
	end)
end

-- Spirit Eyes ---------------------------------------------------------------------------------------------
local function eyes(x, seconds)
	-- the caster's eyes flare
	local head = x.char:FindFirstChild("Head") or x.hrp
	for s = -1, 1, 2 do
		U.sprite(function()
			return (head.CFrame * CFrame.new(s * 0.22, 0.12, -0.75)).Position
		end, V.gleam, x.c1, 0.6, 2.2, seconds, { hold = 0.6, spin = 50, bright = 2 })
	end
end

F.eclipse_flame = {
	charge = function(x)
		eyes(x, x.tech.charge + 0.4)
		U.ground(x.center, V.seal, x.c1, 3, 16, x.tech.charge + 0.1, { spin = -200, hold = 0.8, alpha = 0.2 })
	end,
	main = function(x)
		local c = x.center
		Fx.Impact(c + UP * 3, 10, x.c1, x.c1, { dust = rgb(50, 30, 66), tex = V.flame })
		U.ground(c, V.fissure, x.c1, 12, 24, 1.8, { hold = 0.5 })
		U.ground(c, V.ring, x.c1, 4, 26, 0.4, {})
		-- black fire standing on the spot: a pillar of ink with a violet edge burning round it
		local T = 1.7
		U.ground(c, V.glow, INK, 20, 34, T, { hold = 0.8, alpha = 0.1, bright = 1, y = 0.3 })
		U.beam(c, 34, 21, T, x.c1, { from = 0.25, hold = 0.75, alpha = 0.05, bright = 1.6 })
		U.beam(c, 29, 13.5, T, INK, { from = 0.25, hold = 0.78, alpha = 0, bright = 1, z = 1.5 })
		U.beam(c, 21, 7, T, rgb(4, 0, 8), { from = 0.25, hold = 0.8, alpha = 0, bright = 1, z = 2.5 })
		local acc = 0
		Fx.Run(T - 0.1, function(a, dt)
			acc += dt * (x.low and 14 or 38)
			while acc >= 1 do
				acc -= 1
				local ang, d = rnd(0, 6.28), 8 * math.sqrt(rnd(0.05, 1))
				local p = polar(c, ang, d)
				local tall = 1.5 - d / 9
				Fx.Burst(p + UP * 0.5, { tex = V.flame, c1 = rgb(226, 130, 255), c2 = x.c1, c3 = rgb(60, 10, 90), emit = 0.6, size = 4.6, count = 1, speed = 16 + 22 * tall, life = 0.65, gravity = 14, dir = UP, spread = 12, drag = 2 })
				Fx.Burst(p + UP * 1.4, { tex = V.flame, c1 = INK, c2 = rgb(6, 0, 12), emit = 0, bright = 1, size = 3.6, count = 1, speed = 20 + 26 * tall, life = 0.7, gravity = 14, dir = UP, spread = 10, drag = 2, z = 1 })
			end
		end)
		x.shake(1.2)
	end,
}

F.moon_illusion = {
	charge = function(x)
		eyes(x, 1.2)
	end,
	main = function(x)
		local moonAt = x.ahead(34, 26)
		local m = U.model("moon", 24)
		m.tint(rgb(190, 16, 40), 0.7, U.NEON)
		m.glow(x.c1, rgb(160, 0, 30), 0.2, 0.7)
		U.actor(m, 2.3, function(_, a)
			local t = a * 2.3
			m.mid(facing(moonAt - UP * 14 * (1 - smooth(t / 0.4)), -x.dir), 0.6 + 0.4 * smooth(t / 0.4), math.max(1 - span(t, 0, 0.2), span(t, 2.05, 2.3)))
		end)
		U.sprite(moonAt, V.glow, rgb(255, 30, 60), 40, 84, 2.3, { alpha = 0.25, hold = 0.85, fadeIn = 0.1, linear = true, bright = 1.5, z = -14 })
		U.sprite(moonAt, V.ring, rgb(255, 90, 110), 26, 34, 2.3, { alpha = 0.4, hold = 0.85, fadeIn = 0.15, linear = true, bright = 1.5 })
		local mid = x.ahead(17)
		U.disc(mid, 4, 22, 2.1, rgb(60, 0, 14), { mat = Enum.Material.SmoothPlastic, t0 = 0.35, hold = 0.9, grow = 0.2 })
		U.ground(mid, V.ripple, rgb(255, 60, 80), 8, 46, 2.1, { hold = 0.85, res = 512, alpha = 0.3 })
		U.rising(mid, 18, 1.9, { tex = V.petal, c1 = rgb(255, 60, 80), c2 = rgb(120, 0, 30), rate = 20, size = 1.1, life = 1.2, speed = 6, gravity = 5, emit = 0.3 })
		-- phantom blades hang over the field, then fall together
		for i = 1, x.low and 6 or 12 do
			local p = polar(mid, i * 2.4, 4 + (i % 4) * 4.6)
			local h = U.model("blade", 9)
			h.tint(rgb(255, 50, 80), 0.6)
			U.actor(h, 2.15, function(_, a)
				local t = a * 2.15
				local fall = span(t, 1.86, 2) ^ 2
				h.put(CFrame.new(p + UP * (19 - 12 * fall + math.sin(t * 3 + i) * 0.5 * (1 - fall))) * CFrame.Angles(pi, i, 0), 1, math.max(1 - span(t, 0.1 + i * 0.05, 0.4 + i * 0.05), span(t, 2.04, 2.15)))
			end)
		end
		x.at(2, function()
			x.center = mid
			U.shock(x, mid, 20, { flash = false, stop = 0.07, dust = rgb(200, 90, 110), tex = V.petal, shake = 2.4 })
			U.sprite(mid + UP * 8, V.shatter, rgb(255, 80, 100), 24, 60, 0.5, { spin = 12 })
			x.sound("ult_boom", 1, 0.55)
		end)
	end,
}

F.void_rift = {
	charge = function(x)
		eyes(x, 0.9)
		U.sprite(x.center + UP * 7, V.gleam, x.c1, 1, 12, x.tech.charge, { spin = 120, bright = 1.8 })
	end,
	main = function(x)
		local c = x.center
		local core = c + UP * 7
		local T = 1.6
		local face = CFrame.lookAt(core, core + x.dir)
		local function size(a)
			return 15 * back(span(a, 0, 0.14)) * (1 - span(a, 0.9, 1) ^ 2)
		end
		-- a spiral wound in the air: stacked vortexes on one axis
		for i = 0, 3 do
			Fx.Flat(face * CFrame.new(0, 0, i * 0.7) * CFrame.Angles(pi / 2, 0, 0), V.vortex, i == 0 and INK or (i % 2 == 0 and x.c1 or x.hue:Lerp(x.c2, 0.5)), 6, 22 - i * 2, T, { spin = -1500 - i * 260, linear = false, hold = 0.9, res = 512, alpha = i * 0.08, fadeIn = 0.06 })
		end
		U.sprite(core, V.glow, INK, 20, 44, T, { hold = 0.9, alpha = 0.2, bright = 1, z = -4 })
		U.sprite(core, V.disk, x.c1, 4, 26, T, { hold = 0.9, spin = -900, alpha = 0.1, linear = false, bright = 1.6 })
		U.part("ball", T, function(p, a)
			local s = math.max(0.1, size(a) * 0.42)
			p.Material, p.Color, p.Transparency = Enum.Material.SmoothPlastic, rgb(4, 2, 14), 0
			p.Size = Vector3.new(s, s, s)
			p.CFrame = CFrame.new(core)
		end)
		U.ground(c, V.vortex, x.c2, 14, 40, T, { spin = -1200, linear = true, hold = 0.85, res = 512, alpha = 0.3 })
		U.gather(core, 20, T * 0.9, { c1 = x.c1, c2 = WHITE, rate = 46, width = 0.2 })
		for i = 0, 5 do
			x.at(0.15 + i * 0.17, function()
				x.shake(0.35 + i * 0.08)
			end)
		end
		x.at(T, function()
			U.line(core - UP * 14, core + UP * 14, 0.8, WHITE, 0.35, { hold = 0.2 })
			Fx.Impact(core, 11, x.c1, x.c2, { smoke = false })
			U.shock(x, c, 14, { flash = false, stop = 0.06, c2 = x.c2, dust = rgb(180, 180, 230), shake = 2.2 })
			U.sprite(core, V.shatter, x.c1, 10, 40, 0.4, { spin = 30 })
			x.sound("ult_boom", 1.35, 0.5)
		end)
	end,
}

F.heaven_repulsion = {
	charge = function(x)
		eyes(x, 0.9)
		-- everything goes quiet: dust hangs, light drains into the caster
		U.gather(x.hrp.Position, 22, x.tech.charge * 0.85, { c1 = x.c1, c2 = x.c2, rate = 50, width = 0.16 })
		U.ground(x.origin, V.ripple, x.c1, 56, 8, x.tech.charge, { hold = 0.8, res = 512, alpha = 0.4 })
	end,
	main = function(x)
		local c = x.origin
		x.at(0.05, function()
			Fx.Impact(c + UP * 3, 16, x.c1, x.c2, { dust = rgb(226, 208, 170) })
			-- three walls of pressure, each a breath after the last
			for i = 0, 2 do
				Fx.After(i * 0.05, function()
					U.sphere(c + UP * 3, 4, 64 - i * 13, 0.42 + i * 0.08, i == 1 and x.c1 or x.hue, { mat = U.FIELD, t0 = 0.1 + i * 0.12 })
				end)
			end
			U.ground(c, V.glow, INK, 40, 74, 1, { res = 256, hold = 0.2, alpha = 0.2, bright = 1, y = 0.24 })
			U.ground(c, V.ring, x.c1, 8, 66, 0.4, { res = 512, linear = true })
			U.ground(c, V.fissure, x.hue, 24, 56, 1.6, { hold = 0.45, res = 512, cool = rgb(90, 50, 10) })
			for i = 1, x.low and 8 or 16 do
				local d = polar(Vector3.zero, i / 16 * pi * 2, 1)
				Fx.Burst(c + d * 6 + UP, { tex = V.smoke, c1 = rgb(226, 206, 170), c2 = rgb(110, 92, 72), emit = 0, size = 5, grow = 1.8, endSize = 12, count = 2, speed = 100, life = 1.1, alpha = 0.25, dir = d + UP * 0.12, spread = 10, drag = 4 })
				Fx.Burst(c + d * 4 + UP * 2.5, { tex = V.streak, c1 = x.c1, c2 = x.hue, size = 6, count = 1, speed = 170, life = 0.4, gravity = 0, drag = 5, dir = d, spread = 6 })
			end
			Fx.Debris(c + UP, ROCK, Enum.Material.Slate, 12, 1.8)
			x.hitStop(0.08)
			x.sound("ult_boom", 0.9, 0.7)
			x.shake(3)
		end)
		x.at(0.35, function()
			U.ground(c, V.ripple, x.c1, 24, 78, 0.6, { res = 512, alpha = 0.2 })
			x.shake(0.8)
		end)
	end,
}

F.gravity_star = {
	charge = function(x)
		eyes(x, 1)
		U.sprite(function(a)
			return x.over(9):Lerp(x.center + UP * 26, smooth(a))
		end, V.glow, x.c1, 3, 14, x.tech.charge, { hold = 0.95, alpha = 0.2, linear = true })
	end,
	main = function(x)
		local c = x.center
		local core = c + UP * 26
		U.ground(c, V.seal, x.c1, 14, 52, 2.3, { spin = 160, hold = 0.85, res = 512, alpha = 0.2 })
		U.sprite(core, V.glow, INK, 20, 64, 2.2, { hold = 0.92, alpha = 0.15, bright = 1, z = -8 })
		U.sprite(core, V.glow, x.c1, 10, 44, 2.2, { hold = 0.92, alpha = 0.35, bright = 1.3, z = -7 })
		U.sprite(core, V.disk, x.c1, 6, 40, 2.2, { hold = 0.92, spin = 700, alpha = 0.15, linear = false })
		U.gather(core, 24, 1.9, { c1 = x.c1, c2 = x.c2, rate = 34, width = 0.22 })
		U.part("ball", 2.2, function(p, a)
			local t = a * 2.2
			local s = 3 + 13 * smooth(t / 1.7)
			local fall = span(t, 1.92, 2.2) ^ 2
			p.Material, p.Color, p.Transparency = Enum.Material.Slate, rgb(26, 14, 44), 0
			p.Size = Vector3.new(s, s, s)
			p.CFrame = CFrame.new(core - UP * 21 * fall) * CFrame.Angles(t, t * 0.7, 0)
		end)
		-- slabs of ground tear loose, spin round the core and join it
		for i = 1, x.low and 8 or 20 do
			local a0, r0, s, t0 = rnd(0, 6.28), rnd(5, 22), rnd(1.4, 3.6), rnd(0, 0.7)
			x.at(t0, function()
				local life = 2.2 - t0
				U.part("block", life, function(p, a)
					local k = smooth(span(a, 0, 0.75))
					local fall = span(a * life + t0, 1.92, 2.2) ^ 2
					p.Material, p.Color, p.Transparency = Enum.Material.Slate, i % 3 == 0 and rgb(94, 72, 130) or ROCK, 0
					p.Size = Vector3.new(s, s * 0.7, s * 0.9)
					p.CFrame = CFrame.new(polar(c, a0 + a * 6, r0 * (1 - k) + 6.5 * k, 26 * k + math.sin(i) * 3 * k - 21 * fall)) * CFrame.Angles(a * 5 + i, a * 4, 0)
				end)
			end)
		end
		x.at(0.3, function()
			U.ground(c, V.fissure, x.c1, 20, 46, 1.8, { hold = 0.6, res = 512 })
			x.shake(1.4)
			x.sound("ult_earth", 1, 0.5)
		end)
		x.at(2.2, function()
			U.shock(x, c, 26, { flash = false, stop = 0.1, dust = rgb(200, 190, 214), rock = rgb(80, 64, 110), shake = 3.4 })
			Fx.Impact(c + UP * 8, 18, x.c1, x.c1, { smoke = false })
			for i = 1, 4 do
				Fx.Debris(c + UP * 3, ROCK, Enum.Material.Slate, 5, 3)
			end
			U.beam(c, 60, 34, 0.7, x.c1, { from = 0.4 })
			x.sound("ult_boom", 0.8, 0.7)
		end)
	end,
}

F.black_orbs = {
	charge = function(x)
		eyes(x, 0.8)
	end,
	main = function(x)
		local c = x.hrp.Position
		U.sphere(c, 2, 16, 0.4, x.c1, { mat = U.FIELD, t0 = 0 })
		Fx.Impact(c, 9, x.c1, x.c1, { dust = rgb(60, 40, 84) })
		U.sprite(c, V.disk, x.c1, 6, 24, 0.6, { spin = 300, bright = 1.7 })
		U.ground(x.origin, V.vortex, x.c1, 6, 22, 0.8, { spin = 600 })
		Fx.Burst(c, { tex = V.glow, c1 = INK, c2 = x.c1, emit = 0, size = 1.8, count = 18, speed = 24, life = 0.6, gravity = 0 })
		x.shake(1)
	end,
}

-- Body arts ------------------------------------------------------------------------------------------------
local function poof(p)
	Fx.Burst(p, { tex = V.smoke, c1 = rgb(232, 234, 244), c2 = rgb(132, 134, 160), emit = 0, bright = 1, size = 3.2, grow = 1.5, endSize = 4.4, count = 10, speed = 13, life = 0.6, alpha = 0.15 })
	Fx.Burst(p, { tex = V.cloud, c1 = rgb(232, 234, 244), c2 = rgb(150, 152, 176), emit = 0, bright = 1, size = 2.6, grow = 1.4, endSize = 3.4, count = 5, speed = 9, life = 0.55, alpha = 0.2 })
end

local clones = {} -- [userId] = { { model, home, busyUntil } }
F.mirror_clones = {
	main = function(x)
		local spec = x.tech.clones
		local list = {}
		clones[x.player.UserId] = list
		for i = 1, spec.count do
			local was = x.char.Archivable
			x.char.Archivable = true
			local ok, m = pcall(function()
				return x.char:Clone()
			end)
			x.char.Archivable = was
			if ok and m then
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Highlight") or d:IsA("Attachment") and d.Parent == m.PrimaryPart then
						d:Destroy()
					elseif d:IsA("BasePart") then
						d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
						d.LocalTransparencyModifier = 0
					elseif d:IsA("Humanoid") then
						d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
						d.PlatformStand = true
					end
				end
				local r = m:FindFirstChild("HumanoidRootPart")
				if r then
					r.Anchored = true
					m.Name = "MirrorClone"
					m.Parent = workspace.ClientFx
					CharAnim.Attach(m)
					table.insert(list, { model = m, root = r, i = i })
				else
					m:Destroy()
				end
			end
		end
		local n = #list
		for i, c in ipairs(list) do
			local a = (i - (n + 1) / 2) * 1.1
			c.home = CFrame.new(math.sin(a) * 6, 0, 3 - math.cos(a) * 5)
			c.cf = x.hrp.CFrame * c.home
			c.root.CFrame = c.cf
			poof(c.cf.Position)
		end
		x.sound("log_swap", 1.1, 0.5)
		Fx.Run(spec.seconds, function(_, dt)
			for _, c in ipairs(list) do
				if x.hrp.Parent and c.root.Parent then
					local goal = c.strike and c.strikeUntil > os.clock() and c.strike or x.hrp.CFrame * c.home
					c.cf = c.cf:Lerp(goal, 1 - math.exp(-(c.strikeUntil and c.strikeUntil > os.clock() and 16 or 7) * dt))
					c.root.CFrame = c.cf
				end
			end
		end, function()
			for _, c in ipairs(list) do
				if c.root.Parent then
					poof(c.root.Position)
				end
				CharAnim.Detach(c.model)
				c.model:Destroy()
			end
			if clones[x.player.UserId] == list then
				clones[x.player.UserId] = nil
			end
		end)
	end,
	strike = function(userId, n, pos, radius)
		local list = clones[userId]
		local c = list and list[(n - 1) % math.max(1, #list) + 1]
		if c and c.root.Parent then
			local from = c.cf.Position
			local flat = Vector3.new(pos.X - from.X, 0, pos.Z - from.Z)
			local d = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(0, 0, -1)
			local stop = Vector3.new(pos.X, from.Y, pos.Z) - d * (radius + 2.6)
			c.strike, c.strikeUntil = CFrame.lookAt(stop, stop + d), os.clock() + 0.45
			CharAnim.Play(c.model, "slash" .. math.random(1, 3), 1.2)
			Fx.After(0.12, function()
				Fx.Flat(CFrame.lookAt(stop + UP, stop + UP + d) * CFrame.Angles(0, 0, rnd(-1, 1)), V.slash, WHITE, 5, 9, 0.22, { spin = 70, travel = 2 })
				Fx.Burst(pos + UP * 2, { tex = V.streak, c1 = WHITE, c2 = rgb(255, 230, 170), size = 1.4, count = 4, speed = 28, life = 0.2, gravity = 0 })
			end)
		end
	end,
}

F.hundred_palm = {
	main = function(x)
		local function print(p, s, col, life, big)
			local h = U.model("palm", s)
			h.tint(col, 0.7, U.NEON)
			-- light behind the hand, so it reads as spirit and not as a prop
			U.sprite(function(a)
				return p + x.dir * (a * 5 - 1)
			end, V.glow, x.c2, s * 2.2, s * 3, life, { alpha = 0.2, hold = 0.2, bright = 1.6, z = -1 })
			U.sprite(p, V.gleam, WHITE, s * 1.2, s * 2.6, life * 0.45, { bright = 1.8, rot = rnd(-40, 40), z = 1.5 })
			U.actor(h, life, function(_, a)
				h.mid(facing(p + x.dir * a * (big and 9 or 5), x.dir) * CFrame.Angles(pi, 0, 0) * CFrame.Angles(0, 0, pi), 0.7 + 0.5 * Fx.Out(a), 0.05 + 0.95 * span(a, 0.35, 1))
			end)
		end
		local hits = x.tech.hits
		for i, h in ipairs(hits) do
			local last = i == #hits
			x.at(math.max(0, h.t - 0.05), function()
				if last then
					print(x.ahead(7, 5), 15, x.c1, 0.6, true)
					Fx.Impact(x.ahead(9, 5), 13, x.c1, x.c2, { dust = rgb(220, 196, 180) })
					for k = 0, 2 do
						Fx.After(k * 0.04, function()
							U.sprite(x.ahead(9 + k * 5, 5), V.ring, k == 1 and WHITE or x.c2, 6, 26 - k * 5, 0.36, { bright = 1.6, alpha = 0.1 })
						end)
					end
					U.ground(x.ahead(8), V.fissure, x.c1, 8, 19, 1, { hold = 0.4 })
					Fx.Burst(x.ahead(8, 3), { tex = V.streak, c1 = WHITE, c2 = x.c2, size = 4.5, count = 16, speed = 150, life = 0.38, gravity = 0, drag = 6, dir = x.dir, spread = 18 })
					x.shake(1.8)
					x.sound("ult_boom", 1.4, 0.45)
				else
					for _ = 1, x.low and 1 or 2 do
						print(x.ahead(rnd(5, 9), rnd(1.5, 6)) + x.right * rnd(-5, 5), rnd(3.6, 5.6), i % 2 == 0 and x.c1 or x.c2:Lerp(x.c1, 0.4), 0.26)
					end
					Fx.Burst(x.ahead(7, 3) + x.right * rnd(-3, 3), { tex = V.streak, c1 = WHITE, c2 = x.c2, size = 3, count = 6, speed = 90, life = 0.24, gravity = 0, drag = 6, dir = x.dir, spread = 40 })
					x.sound("hit", 1 + (i % 4) * 0.08, 0.28)
					x.shake(0.22)
				end
			end)
		end
	end,
}

F.crimson_overdrive = {
	charge = function(x)
		U.gather(x.hrp.Position, 10, x.tech.charge, { c1 = x.c1, c2 = x.c2, rate = 60, width = 0.18 })
		U.ground(x.origin, V.crack, x.c1, 4, 12, x.tech.charge + 0.6, { hold = 0.7 })
	end,
	main = function(x)
		local c = x.origin
		Fx.Impact(c + UP * 3, 14, x.c1, x.c2, { tex = V.flame, dust = rgb(120, 60, 60) })
		U.beam(c, 50, 22, 0.7, INK, { from = 0.2, hold = 0.3, alpha = 0.35, bright = 1, z = -2 })
		U.beam(c, 50, 14, 0.7, x.c2, { from = 0.2, hold = 0.3 })
		U.beam(c, 44, 5, 0.5, x.c1, { from = 0.2, hold = 0.3, z = 1 })
		U.sphere(x.hrp.Position, 3, 26, 0.4, x.c1, { mat = U.FIELD, t0 = 0 })
		U.ground(c, V.ring, x.c1, 5, 34, 0.45, {})
		U.ground(c, V.fissure, x.c2, 8, 24, 1.2, { hold = 0.5 })
		Fx.Burst(c + UP, { tex = V.flame, c1 = x.c1, c2 = x.c2, size = 3, count = 24, speed = 32, life = 0.7, gravity = 24 })
		Fx.Debris(c, ROCK, Enum.Material.Slate, 7, 1.1)
		x.shake(2.2)
		x.hitStop(0.05)
		x.sound("ult_fire", 1.2, 0.5)
		-- steam trails off the body while it lasts
		local acc = 0
		Fx.Run(x.tech.buff.seconds, function(_, dt)
			if x.player:GetAttribute("BuffRage") and x.hrp.Parent then
				acc += dt * 9
				while acc >= 1 do
					acc -= 1
					Fx.Burst(x.hrp.Position + Vector3.new(rnd(-1, 1), rnd(-1, 2), rnd(-1, 1)), { tex = V.smoke, c1 = rgb(255, 170, 160), c2 = x.c2, emit = 0.4, size = 1.4, grow = 1.5, endSize = 2.4, count = 1, speed = 4, life = 0.6, alpha = 0.5, gravity = 14 })
				end
			end
		end)
	end,
}

F.zen_mode = {
	charge = function(x)
		local T = x.tech.charge
		U.ground(x.origin, V.seal, x.c1, 4, 18, T, { spin = 60, hold = 0.9, alpha = 0.2, linear = true })
		U.rising(x.origin, 9, T, { tex = V.leaf, c1 = x.c1, c2 = x.c2, rate = 16, size = 0.8, life = 1.2, speed = 4, gravity = 5, emit = 0.3 })
		for i = 0, 3 do
			x.at(-T + i * T / 4, function()
				U.ground(x.origin, V.ripple, x.c1, 30, 4, 0.5, { alpha = 0.4, hold = 0.7 })
				U.gather(x.hrp.Position, 9, 0.35, { c1 = x.c1, c2 = WHITE, rate = 26, width = 0.08 })
			end)
		end
	end,
	main = function(x)
		U.ground(x.origin, V.rays, x.c1, 6, 28, 0.8, { spin = 40 })
		U.ground(x.origin, V.ring, WHITE, 4, 26, 0.5, {})
		U.beam(x.origin, 34, 9, 0.8, x.c1, { from = 0.3, hold = 0.35 })
		Fx.Burst(x.hrp.Position, { tex = V.leaf, c1 = x.c1, c2 = WHITE, size = 1.2, count = 22, speed = 20, life = 1.1, gravity = -3, emit = 0.3 })
		-- calm markings round the eyes
		local head = x.char:FindFirstChild("Head") or x.hrp
		for s = -1, 1, 2 do
			U.sprite(function()
				return (head.CFrame * CFrame.new(s * 0.24, 0.1, -0.72)).Position
			end, V.gleam, x.c1, 0.5, 1.8, 1.2, { hold = 0.6, bright = 1.8 })
		end
	end,
}

-- C: Log Swap: a log drops where you stood --------------------------------------------------------------------
F.log_swap = {
	main = function(x)
		local p = x.from
		poof(p)
		local h = U.model("log", 4.6)
		local ground = Fx.Ground(p)
		local spin = rnd(0, 6)
		U.actor(h, 1.3, function(_, a)
			local t = a * 1.3
			local y = math.max(0, p.Y - ground.Y - 1 - 46 * t * t)
			local tip = smooth(span(t, 0.2, 0.5))
			h.put(CFrame.new(ground + UP * (y + 0.6 * tip)) * CFrame.Angles(0, spin, 0) * CFrame.Angles(pi / 2 * tip, 0, 0), 1, span(t, 1, 1.3))
		end)
		Fx.After(0.12, function()
			Fx.Burst(ground, { tex = V.leaf, c1 = rgb(150, 210, 110), c2 = rgb(90, 150, 70), emit = 0.1, size = 0.9, count = 6, speed = 12, life = 0.7 })
		end)
		local char = x.player and x.player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			Fx.After(0.05, function()
				poof(hrp.Position)
				U.ghost(char, rgb(200, 220, 255), 0.35, nil, { t0 = 0.5 })
			end)
		end
		Sound.Play("log_swap", rnd(0.95, 1.05), 0.6)
	end,
}

return F
