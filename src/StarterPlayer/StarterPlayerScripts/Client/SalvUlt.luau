-- StarterPlayer.StarterPlayerScripts.Client.SalvUlt (ModuleScript)
-- The two ultimates of Forgotten Salvation, each a film with its own shots, cut to the hits in Shared.Salvation.
--   Black Hour (half the bar): he leaves the ground, opens a hand, and what was in it eats the light. A fist; a sun. Then,
--     his back already turned, two fingers.
--   Two Worlds, One Hour (in Time Over): another world, whole, hangs down out of the sky, and he pulls it onto this one.
-- Called by Ultimate (solo). The same films in every form, larger each time.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local S = require(script.Parent.SalvKit)
local Sound = require(script.Parent.Sound)
local Voice = require(script.Parent.Voice)
local CharAnim = require(script.Parent.CharAnim)
local Night = require(script.Parent.Night)
local V, F, STILL, UP, WHITE, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.UP, U.WHITE, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local cam, at, out = K.cam, K.at, Fx.Out
local WIDE = { 1, 1.12, 1.26, 1.42, 1.62 }
local SKIES = { rgb(20, 34, 104), rgb(18, 26, 96), rgb(24, 38, 112), rgb(36, 32, 116), rgb(52, 26, 118) }

local function hush(x, seconds)
	if x.mine then
		Sound.Hush(seconds)
	end
end
-- this story is told by its own sounds alone
local function calm(x, seconds)
	if x.mine then
		Sound.calm = os.clock() + seconds
	end
end
-- where he is, wherever the move has carried him
local function part(x, name)
	local p = x.char:FindFirstChild(name) or x.char:FindFirstChild("Head") or x.hrp
	return p.Position
end
-- a night with stars in it: a dome of deep blue, and lights that hang in it and turn
local function stars(x, ink, n, from, to, r)
	x.at(from, function()
		local mid = x.origin:Lerp(x.center, 0.5)
		for i = 1, Fx.Low() and math.ceil(n / 2) or n do
			local a0, tall = i * 2.4, rnd(6, r * 0.8)
			local far = math.sqrt(math.max(0, r * r - tall * tall)) * 0.94
			local size, speed = rnd(1.6, 5), rnd(0.02, 0.06)
			local color = i % 4 == 0 and ink.gold or i % 3 == 0 and ink.hue or WHITE
			U.sprite(function(a)
				return polar(mid, a0 + a * speed * (to - from), far, tall)
			end, i % 3 == 0 and V.gleam or V.star, color, size, size, to - from, { bright = 2.4, hold = 0.96, full = true, linear = true })
		end
		-- the river of them, right across: soft banks of light, no edge anywhere
		local n2 = Fx.Low() and 6 or 13
		for i = 0, n2 - 1 do
			local p = polar(mid, i / n2 * pi * 2, r * 0.8, r * (0.32 + 0.2 * math.sin(i / n2 * pi * 2 + 0.6)))
			local color = i % 3 == 0 and rgb(120, 84, 230) or i % 3 == 1 and ink.hue or rgb(64, 150, 226)
			U.sprite(p, V.glow, color, r * 0.62, r * 0.68, to - from, { bright = 0.8, alpha = 0.45, hold = 0.95, full = true, linear = true, z = -6, wide = 1.5 })
			if i % 2 == 0 then
			U.sprite(p, V.smoke, color:Lerp(WHITE, 0.3), r * 0.5, r * 0.56, to - from, { bright = 0.7, alpha = 0.72, hold = 0.95, full = true, linear = true, rot = i * 47, z = -5, wide = 1.4 })
			end
		end
		-- and the floor gives a little of it back
		U.ground(mid, V.glow, ink.hue, r * 1.5, r * 1.6, to - from, { bright = 0.9, alpha = 0.55, hold = 0.95, y = 0.42 })
	end)
end
-- he, behind them, doing the same: seen from under his coat
local function him(x, act, life, place, height)
	local g = U.giant(x, height, life, place, { appear = 0.5 })
	x.at(0, function()
		g.act(act, 1)
	end)
	return g
end

-- Black Hour ------------------------------------------------------------------------------------------------------------------
local function hole(x)
	local n = x.ult.form
	local ink, w = S.Ink[n], WIDE[n]
	local o, c, dir = x.origin, x.center, x.dir
	local big = 19 + n * 2.6
	local mid = c + UP * (20 + big * 0.36)
	CharAnim.Play(x.char, "sv_hole", 1)
	him(x, "sv_hole", 6.2, function()
		return CFrame.lookAt(o - dir * 17 - x.right * 13, o - dir * 17 - x.right * 13 + dir)
	end, 24 + n * 1.5)
	K.World(x, SKIES[n], 0.25, 6.2, { r = 118, fadeIn = 0.5, fadeOut = 0.5, air = 0.5, shift = function(t)
		t += 0.25
		-- the sun it becomes lights all of it; then the night comes back, and once more
		local k = math.max((1 - span(t, 4.24, 5.1)) * (t >= 4.12 and 1 or 0), (1 - span(t, 5.4, 6)) * (t >= 5.25 and 0.8 or 0))
		return SKIES[n]:Lerp(rgb(232, 238, 255), k)
	end })
	stars(x, ink, 42, 0.3, 4.1, 104)
	x.grade({ dim = 0.62, tint = WHITE:Lerp(ink.core, 0.4), sat = 0.06, contrast = 0.12, clear = true })
	S.dial(o, 24 * w, 5.9, ink, { from = 0.1, spin = 90 })

	calm(x, 6.4)
	for key, t in pairs({ black1 = 0.48, black3 = 2.72, black4 = 4.58 }) do
		Voice.Say(x, t, key)
	end
	U.before(x, 4.13, "sv_nova")
	x.at(0.1, function()
		x.sound("sv_rise", 1, 0.8)
		U.ground(o, V.ripple, ink.core, 6, 40, 0.8, { res = 512, bright = 2, y = 0.8 })
		S.motes(o, 9, 1.6, ink, { rate = 40, speed = 13, size = 0.9 })
	end)
	-- out of everything, into one hand
	x.at(0.86, function()
		U.gather(part(x, "LeftHand"), 11, 0.84, { c1 = WHITE, c2 = ink.hue, rate = x.low and 40 or 90, width = 0.12 })
		x.sound("sv_gather", 1.2, 0.8)
	end)
	x.at(0.95, function()
		S.hole(x, 3.22, function(t)
			t += 0.95
			local hand = part(x, "LeftHand") + dir * (0.7 + 1.4 * span(t, 1.8, 2)) + UP * 0.45
			local k = span(t, 1.94, 2.7)
			local to = hand:Lerp(mid, smooth(k)) + UP * math.sin(k * pi) * 7
			return t < 3.9 and to or to + Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)) * span(t, 3.9, 4.12) * 1.6
		end, function(t)
			t += 0.95
			local s = 0.62 * out(span(t, 0.95, 1.7)) + 1.4 * out(span(t, 1.88, 2)) + big * smooth(span(t, 2, 3.7)) ^ 1.4
			return t < 4 and s * (1 + 0.02 * math.sin(t * 30) * span(t, 3, 4)) or math.max(0.4, s * (1 - span(t, 4, 4.13) ^ 0.6 * 0.97))
		end, ink)
	end)
	x.at(1.9, function()
		local p = part(x, "LeftHand")
		K.glint(p + dir, 12, ink.core, 0.3)
		Fx.Flat(CFrame.lookAt(p + dir * 3, p + dir * 4) * CFrame.Angles(pi / 2, 0, 0), STILL.shock, ink.core, 3, 24, 0.4, { still = true, res = 512, bright = 2.4 })
		U.sphere(p, 4, 46, 0.45, ink.core, { t0 = 0.5 })
		x.sound("sv_hole", 1, 1, 1.94) -- and then nothing at all, but his voice
		x.shake(1)
	end)
	-- what it pulls: the ground first
	x.at(2.05, function()
		S.torn(x, c, 42 * w, 30, 2.05, function()
			return mid
		end, ink)
		U.ground(c, STILL.starcrack, ink.hue, 30 * w, 74 * w, 2.1, { still = true, res = 1024, bright = 2.3, hold = 0.9 })
		U.ground(c, F.vortex, ink.hue, 90 * w, 40 * w, 2.1, { spin = -900, res = 1024, bright = 2.2, hold = 0.9, y = 0.9 })
	end)
	for i = 0, 8 do
		x.at(1.9 + i * 0.2, function()
			U.ground(c, STILL.shock, i % 2 == 0 and ink.core or ink.gold, (76 - i * 3) * w, 16, 0.4, { still = true, res = 512, bright = 1.9, y = 1 })
			U.sprite(mid, V.ring, i % 2 == 0 and ink.hue or ink.gold, big * 5, big * 1.4, 0.42, { bright = 2, z = -1, full = true })
			for k = 1, x.low and 1 or 3 do -- threads of light, bent round it
				local a = i * 1.9 + k * 2.1
				local from = polar(c, a, 48 * w, rnd(1, 30))
				local bend = polar(mid, a + 1.2, big * 1.5, rnd(-6, 6))
				U.current(function(q) return (from:Lerp(bend, q)):Lerp(bend:Lerp(mid, q), q) end, 0.6, { n = 8, lag = 0.035, size = 5, film = F.cut, wide = 0.35, c1 = WHITE, c2 = k == 1 and ink.gold or ink.hue })
			end
			x.shake(0.5 + i * 0.09)
		end)
	end
	x.at(3.4, function()
		if not Sound.Has("sv_nova_in") then
			x.sound("riser", 1.5, 0.8)
		end
	end)
	x.at(3.96, function()
		hush(x, 0.2)
	end)
	-- the fist
	local function nova(p, r, power, run)
		x.impact(0.1, run, p)
		x.flash(WHITE, 0.9, 0.35)
		U.sphere(p, r * 0.4, r * 3.2, 0.55, WHITE, { t0 = 0.05 })
		U.sphere(p, r * 0.3, r * 4.4, 0.8, ink.hue, { t0 = 0.45 })
		U.sprite(p, V.gleam, WHITE, r * 2, r * 7, 0.7, { bright = 3, z = 4, hold = 0.3, full = true })
		U.sprite(p, V.rays, ink.gold, r * 2, r * 5.4, 0.9, { bright = 2.6, z = 2, spin = 30, full = true })
		-- a sun's last ring: it lies tilted, and it is wider than anything
		local ring = CFrame.new(p) * CFrame.lookAt(Vector3.zero, dir).Rotation * CFrame.Angles(0.3, 0, 0.24)
		Fx.Flat(ring, STILL.shock, ink.gold, r * 0.8, r * 7.4, 0.95, { still = true, res = 1024, bright = 2.6 })
		Fx.Flat(ring * CFrame.new(0, 0.4, 0), V.ring, WHITE, r * 0.8, r * 6.4, 0.8, { res = 1024, bright = 2.8 })
		Fx.After(0.1, function()
			Fx.Flat(ring * CFrame.Angles(0.5, 0, 0.3), STILL.shock, ink.hue, r * 0.8, r * 6.6, 0.9, { still = true, res = 1024, bright = 2.5 })
		end)
		Fx.Burst(p, { tex = V.streak, c1 = WHITE, c2 = ink.hue, size = r * 0.34, count = x.low and 16 or 40, speed = r * 9, life = 0.6, gravity = 0, drag = 3.4, bright = 2.8 })
		Fx.Burst(p, { tex = V.star, c1 = ink.gold, c2 = WHITE, size = r * 0.12, count = x.low and 12 or 34, speed = r * 4, life = 1.8, gravity = -8, drag = 1.6, bright = 2.4 })
		for i = 1, x.low and 5 or 11 do
			local d = Vector3.new(rnd(-1, 1), rnd(-0.5, 1), rnd(-1, 1)).Unit
			U.line(p, p + d * r * rnd(2.6, 4.4), rnd(1, 2.4), i % 3 == 0 and ink.gold or ink.core, 0.55, { draw = 0.16, hold = 0.4 })
		end
		x.hitStop(0.08)
	end
	x.at(4.13, function()
		nova(mid, big * 0.82, 3, S.Nova(ink.hue, ink.gold))
		S.blast(x, c, 26 * w, ink, 3, { quiet = true })
		x.sound("sv_nova", 1, 1)
		x.sound("blow_light", 0.6, 0.8)
		x.shake(3)
	end)
	x.at(4.34, function() -- what is left of it: a small sun
		U.sprite(mid, V.glow, ink.core, big * 2.4, big * 1.6, 0.94, { bright = 2.6, hold = 0.9, z = 1, full = true })
		U.sprite(mid, F.vortex, ink.gold, big * 2.6, big * 2, 0.94, { bright = 2.4, hold = 0.9, spin = 300, z = 2, full = true })
		S.torn(x, c, 40 * w, 16, 1.4, function(t)
			return mid + UP * t * 20
		end, ink)
	end)
	-- two fingers
	x.at(5.1, function()
		hush(x, 0.14)
	end)
	x.at(5.25, function()
		local p = part(x, "LeftHand")
		x.sound("sv_snap", 1, 1)
		K.glint(p, 7, ink.gold, 0.2)
		U.sprite(p, V.ring, ink.core, 1, 9, 0.24, { bright = 2.6, z = 2 })
	end)
	x.at(5.3, function()
		nova(mid - UP * 8, big, 3, S.Cut(ink.hue))
		for i = 1, x.low and 5 or 10 do
			S.pillar(polar(c, i / 10 * pi * 2, 38 * w), 66, 9 * w, i % 3 == 0 and ink.gold or ink.hue, 0.9)
		end
		S.fangs(c, 30 * w, x.low and 7 or 12, 15 * w, 1, ink)
		x.sound("sv_crash", 0.8, 1)
		x.shake(2.6)
	end)
	x.at(5.9, function()
		S.motes(o, 8, 0.8, ink, { rate = 40, speed = 8 })
		x.sound("sv_tick", 0.8, 0.7)
	end)

	K.Film(x, {
		{ 0, 0.95, function(a) return cam(at(x, 14 - 2 * a, -6, 1.6 + 4 * a), part(x, "Head") + UP * 0.6, -6 + 4 * a), 54 end, true },
		{ 0.95, 1.9, function(a) local h = part(x, "LeftHand") return cam(h + dir * (7.4 - 1.6 * a) - x.right * (3.6 + a) + UP * 0.5, h:Lerp(part(x, "Head"), 0.55), 7 - 4 * a), 44 end, true },
		{ 1.9, 3, function(a) return cam(c + dir * (30 + 10 * a) + x.right * (26 - 6 * a) + UP * (3 + 2 * a), o:Lerp(c, 0.55) + UP * (17 + 5 * a), -7 + 6 * a), 80 end },
		{ 3, 3.96, function(a) return cam(at(x, -21 + 3 * a, 15 - 4 * a, 15 - 2 * a), mid - UP * 7, 6 - 5 * a), 76 - 6 * a end, true },
		{ 3.96, 4.13, function() local h = part(x, "Head") return cam(h + dir * 4.6 - x.right * 1.6 - UP * 0.3, h, 5), 42 end, true },
		{ 4.13, 4.86, function(a) return cam(at(x, -26 - 16 * out(a), 36 + 8 * a, 15 + 3 * a), c + UP * (19 - 3 * a), -5 + 3 * a), 86 end },
		{ 4.86, 5.3, function(a) local h = part(x, "Head") return cam(h - dir * (6.6 - a) + x.right * 2.2 - UP * 0.7, h + UP * 0.3, -5), 56 end, true },
		{ 5.3, 6.4, function(a) return cam(at(x, -30 - 6 * a, -22, 13 - 4 * a), o:Lerp(c, 0.7) + UP * (18 - 10 * smooth(a)), 5 - 5 * a), 82 - 8 * a end },
	})
end

-- Two Worlds, One Hour ------------------------------------------------------------------------------------------------------------
local function worlds(x)
	local n = x.ult.form
	local ink, w = S.Ink[n], WIDE[n]
	local o, c, dir = x.origin, x.center, x.dir
	local tall = 84 + n * 4
	local TOUCH = tall * 0.5 + 9 -- how high its middle hangs when its towers stand on ours
	CharAnim.Play(x.char, "sv_worlds", 1)
	him(x, "sv_worlds", 8.2, function()
		return CFrame.lookAt(o - dir * 19 - x.right * 14, o - dir * 19 - x.right * 14 + dir)
	end, 26 + n * 1.5)
	local dusk, dawn = SKIES[n]:Lerp(rgb(120, 60, 130), 0.35), rgb(255, 226, 190)
	K.World(x, dusk, 0.3, 8.3, { r = 150, fadeIn = 0.6, fadeOut = 0.6, air = 0.45, shift = function(t)
		t += 0.3
		local k = math.max(span(t, 1.5, 5.4) * 0.36, (1 - span(t, 5.7, 6.4)) * (t >= 5.58 and 1 or 0), (1 - span(t, 7.2, 8)) * (t >= 7 and 1 or 0))
		return dusk:Lerp(t >= 5.58 and WHITE or dawn, k)
	end })
	stars(x, ink, 34, 0.4, 5.5, 130)
	x.grade({ dim = 0.7, tint = WHITE:Lerp(ink.gold, 0.2), sat = 0.05, contrast = 0.12, clear = true })
	S.dial(o, 26 * w, 8, ink, { from = 0.1, spin = 120 })
	S.dial(c, 44 * w, 5, ink, { from = 0.3, spin = -60, color = ink.gold, alpha = 0.2 })

	local function height(t) -- of its middle, over the ground
		local fall = smooth(span(t, 1.7, 5.05)) * 0.86 + 0.14 * span(t, 5.05, 5.6) ^ 3
		return 172 - (172 - TOUCH) * fall - 3 * smooth(span(t, 5.6, 7))
	end
	local face = CFrame.lookAt(Vector3.zero, dir).Rotation * CFrame.Angles(pi, 0, 0)
	local function world(from, to, place, fade)
		local h = U.model("otherworld", tall)
		h.tint(ink.core, 0.3) -- its own daylight is still on it
		U.glow(c + UP * 26, ink.gold:Lerp(WHITE, 0.4), 60, 2.2, to - from)
		U.actor(h, to - from, function(_, a)
			local t = from + a * (to - from)
			for i = 1, 5 do
				h.rig:turn("Gear" .. i, 0, 0, t * 50 * (i % 2 == 0 and -1 or 1))
			end
			h.mid(place(t), 1, fade(t))
		end)
		return h
	end

	calm(x, 8.6)
	for key, t in pairs({ worlds1 = 0.32, worlds2 = 3.88, worlds3 = 5.86, worlds4 = 7.8 }) do
		Voice.Say(x, t, key)
	end
	U.before(x, 1.5, "sv_open", 0.9)
	U.before(x, 5.6, "sv_nova", 0.7)
	U.before(x, 7, "sv_slash", 0.55)
	x.at(0.1, function()
		x.sound("sv_rise", 0.85, 0.8)
		S.motes(o, 10, 1.6, ink, { rate = 40, speed = 14, size = 0.9 })
		U.ground(o, V.ripple, ink.gold, 6, 46, 0.9, { res = 512, bright = 2, y = 0.8 })
	end)
	x.at(1.5, function() -- he asks for it
		local up = CFrame.new(c + UP * 118) * CFrame.Angles(pi, 0, 0)
		Fx.Flat(up, STILL.shock, ink.gold, 20, 210, 1, { still = true, res = 1024, bright = 2.5 })
		Fx.Flat(up, F.vortex, ink.hue, 60, 190, 2.6, { spin = 160, res = 1024, bright = 2.2, hold = 0.8, fadeIn = 0.2 })
		Fx.Flat(up * CFrame.new(0, 2, 0), STILL.clock, ink.gold, 60, 170, 3.6, { still = true, spin = -40, res = 1024, bright = 2.2, hold = 0.85, fadeIn = 0.15 })
		U.line(part(x, "Head") + UP * 3, c + UP * 118, 1.4, ink.core, 0.7, { draw = 0.3, hold = 0.5 })
		U.sphere(part(x, "Head"), 5, 60, 0.5, ink.core, { t0 = 0.5 })
		x.sound("sv_open", 0.9, 1)
		x.shake(1.2)
	end)
	x.at(1.6, function()
		x.sound("sv_worlds", 1, 1, 3.6)
		world(1.6, 7, function(t)
			local jolt = t > 5.6 and math.sin(t * 60) * 0.5 * (1 - span(t, 5.6, 6.1)) or 0
			return CFrame.new(c + UP * (height(t) + jolt)) * face * CFrame.Angles(0, t * 0.05, 0)
		end, function(t)
			return 1 - span(t, 1.6, 2.4)
		end)
	end)
	-- both of them feel it: stones go up, light runs across between the two
	for i = 0, 7 do
		x.at(2.6 + i * 0.3, function()
			local h = height(x.t) - tall * 0.5
			U.ground(c, STILL.shock, i % 2 == 0 and ink.gold or ink.core, 18, (70 + i * 5) * w, 0.55, { still = true, res = 512, bright = 1.9, y = 1 })
			for k = 1, x.low and 2 or 4 do
				local p = polar(c, i * 1.7 + k * 1.57, rnd(12, 46) * w)
				U.line(p, p + UP * math.max(20, h + 14), rnd(0.5, 1.4), k % 2 == 0 and ink.gold or ink.hue, 0.6, { draw = 0.4, hold = 0.4 })
			end
			if i % 2 == 0 then
				local q = polar(c, i * 2.1, 26 * w)
				S.torn(x, q, 22 * w, 7, 1.5, function(t)
					return q + UP * (12 + t * 34)
				end, ink)
				x.sound("sv_crack", 0.7 + i * 0.04, 0.6)
			end
			x.shake(0.6 + i * 0.14)
		end)
	end
	x.at(4.9, function()
		U.ground(c, STILL.starcrack, ink.gold, 30 * w, 96 * w, 2.2, { still = true, res = 1024, bright = 2.4, hold = 0.9 })
		if not Sound.Has("sv_nova_in") then
			x.sound("riser", 1.4, 0.9)
		end
	end)
	x.at(5.42, function()
		hush(x, 0.18)
	end)
	-- they meet
	x.at(5.6, function()
		local p = c + UP * 11
		x.impact(0.1, S.Nova(ink.hue, ink.gold), p)
		x.flash(WHITE, 0.9, 0.35)
		U.sphere(p, 20, 190, 0.7, WHITE, { t0 = 0.1 })
		for i = 0, 2 do -- flat, between the two of them, to the end of both
			Fx.Flat(CFrame.new(p + UP * (i - 1) * 4), i == 1 and V.ring or STILL.shock, i == 1 and WHITE or i == 0 and ink.gold or ink.hue, 20, (190 + i * 24) * w, 0.9 + i * 0.12, { still = i ~= 1, res = 1024, bright = 2.7 })
		end
		for i = 1, x.low and 6 or 14 do
			local d = polar(Vector3.zero, i / 14 * pi * 2, 1)
			U.line(p + d * 6, p + d * rnd(70, 100) * w + UP * rnd(-3, 7), rnd(1.2, 2.8), i % 3 == 0 and ink.gold or ink.core, 0.7, { draw = 0.14, hold = 0.45 })
		end
		S.blast(x, c, 34 * w, ink, 3)
		S.glass(CFrame.lookAt(p + UP * 16, p + UP * 16 - dir), 84 * w, 0, 1.6, { hue = ink.hue, appear = 0, fall = 20, fly = 1.1, hit = false })
		S.fangs(c, 36 * w, x.low and 7 or 14, 20 * w, 1.6, ink)
		x.sound("sv_nova", 0.7, 1)
		x.sound("sv_glass", 0.6, 1)
		x.shake(3.4)
		x.hitStop(0.1)
	end)
	-- and stand still, one in the other. He draws his sword
	for i = 0, 7 do
		x.at(5.9 + i * 0.1, function()
			S.lines(c + UP * 26, 52 * w, x.low and 1 or 3, 7 - x.t, ink, { w = 0.4 })
			x.sound("sv_cuts", 0.7 + i * 0.05, 0.4)
		end)
	end
	x.at(6.5, function()
		U.gather(part(x, "RightHand") + UP * 4, 14, 0.44, { c1 = WHITE, c2 = ink.gold, rate = x.low and 40 or 90, width = 0.14 })
		x.sound("sv_tick", 0.7, 1)
	end)
	x.at(6.78, function()
		K.glint(part(x, "RightHand") + UP * 5, 20, ink.core, 0.24)
		hush(x, 0.2)
	end)
	-- one cut, through both
	x.at(7, function()
		local p = c + UP * 30
		x.impact(0.12, S.Cut(ink.hue, -8), p)
		x.flash(WHITE, 1, 0.4)
		local long = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, rad(-8))
		local d = long.RightVector * 150
		Fx.Ray(p - d, p + d, 13, ink.hue, 0.9, { draw = 0.06, hold = 0.5, bright = 2.6 })
		Fx.Ray(p - d, p + d, 4.6, WHITE, 0.9, { draw = 0.06, hold = 0.6, bright = 3 })
		S.arc(CFrame.lookAt(p - dir * 24, p) * CFrame.Angles(0, 0, rad(-8)), 120 * w, 0.6, ink, { spin = -70, travel = 40, echo = true })
		x.sound("sv_slash", 0.55, 1)
		x.sound("sv_click", 0.7, 0.8)
		x.shake(3)
		x.hitStop(0.12)
		-- the other one comes apart along it: two halves of light that let go of each other
		for k = -1, 1, 2 do
			local h = world(7, 8.3, function(t)
				local q = t - 7
				local go = (1 - math.exp(-q * 2.4))
				return CFrame.new(c + UP * (height(7) + k * go * 30 + q * 8) + x.right * k * go * 34) * CFrame.Angles(0, 0, k * go * -0.34) * face * CFrame.Angles(0, t * 0.05, 0)
			end, function(t)
				return 0.25 + 0.75 * span(t, 7.25, 8.2)
			end)
			h.tint(ink.core, 0.7, U.NEON)
		end
	end)
	x.at(7.16, function()
		S.blast(x, c, 42 * w, ink, 3)
		for i = 1, x.low and 6 or 13 do
			S.pillar(polar(c, i / 13 * pi * 2, 46 * w), 92, 11 * w, i % 3 == 0 and ink.gold or ink.hue, 1.1)
		end
		U.sphere(c + UP * 20, 24, 220, 0.8, ink.gold, { t0 = 0.4 })
		U.ground(c, STILL.shock, ink.gold, 40, 190 * w, 0.8, { still = true, res = 1024, bright = 2.6, y = 1.1 })
		x.sound("sv_crash", 0.7, 1)
		x.sound("blow_earth", 0.6, 0.9)
		x.shake(3)
	end)
	x.at(7.5, function()
		for i = 1, 4 do
			S.motes(polar(c, i * 1.57, 24 * w), 20, 1, ink, { rate = 24, speed = 14, size = 1.2 })
		end
		x.shake(1.4)
	end)
	x.at(8.05, function()
		x.sound("sv_tick", 0.75, 0.8)
	end)

	K.Film(x, {
		{ 0, 0.9, function(a) return cam(at(x, 15 - 2 * a, 7, 1.4 + 5 * a), part(x, "Head") + UP, 6 - 4 * a), 54 end, true },
		{ 0.9, 1.62, function(a) return cam(at(x, 11, -6 - 2 * a, 5 + 3 * a), part(x, "Head") + UP * (1.5 + 3 * a), -8 + 4 * a), 60 + 6 * a end, true },
		{ 1.62, 2.9, function(a) return cam(at(x, -23 - 4 * a, 11, 8), c + UP * (66 - 8 * a), 5 - 4 * a), 88 end, true },
		{ 2.9, 4, function(a) return cam(c + dir * (64 - 6 * a) + x.right * (42 - 8 * a) + UP * 3, c + UP * (56 - 6 * a), -6 + 5 * a), 88 end },
		{ 4, 4.7, function(a) local h = part(x, "Head") return cam(h - dir * (8 - a) - x.right * (4.6 - 1.4 * a) - UP * (3.4 - a), h + dir * 8 + x.right * 1.6 + UP * (6.4 - a), 7 - 5 * a), 74 end, true },
		{ 4.7, 5.6, function(a) return cam(at(x, -20 - 8 * a, 84 - 6 * a, 11), c + UP * (43 - 10 * a), -4 + 3 * a), 88 end },
		{ 5.6, 6.35, function(a) return cam(at(x, -50 - 12 * out(a), 58, 24), c + UP * (34 - 2 * a), 4 - 3 * a), 88 end },
		{ 6.35, 7, function(a) local h = part(x, "Head") return cam(h - dir * (8.4 - 1.4 * a) + x.right * (5 - a) - UP * 1.6, h + dir * 6 - x.right * 0.6 + UP * 2.4, -6 + 3 * a), 66 end, true },
		{ 7, 7.75, function(a) return cam(at(x, -52 - 14 * out(a), -26, 24 + 4 * a), c + UP * 30, -3 + 2 * a), 90 end },
		{ 7.75, 8.6, function(a) return cam(at(x, 17 - 3 * a, -8, 4), part(x, "Head") + UP * 0.6, 4 - 4 * a), 58 end, true },
	})
end

local M = {}
for i = 1, 5 do
	M["salvation" .. i] = function(x)
		if x.ult.over then
			worlds(x)
		else
			hole(x)
		end
	end
end
return M
