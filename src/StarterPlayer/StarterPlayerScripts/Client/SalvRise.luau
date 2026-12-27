-- StarterPlayer.StarterPlayerScripts.Client.SalvRise (ModuleScript)
-- The films of Forgotten Salvation, only for whoever carries him.
--   The first time: a small watch falls out of the sky into a hand, and runs backwards. In a pane of glass that was not there
--     before stands somebody who lifts his hand when you lift yours. Then he cuts through it, and walks out.
--   Every awakening: he looks at his watch, as he was; it stops; so does he. The picture breaks. Behind it a road of clocks,
--     all the way down to the hour he lost, and there he stands as he is now, and his bearer in new clothes.
-- Played by Menus3 through Ultimate.Scene.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Salvation = require(ReplicatedStorage.Shared.Salvation)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local S = require(script.Parent.SalvKit)
local Words = require(script.Parent.VarekhRise).Words
local Sound = require(script.Parent.Sound)
local Voice = require(script.Parent.Voice)
local CharAnim = require(script.Parent.CharAnim)
local SalvWear = require(script.Parent.SalvWear)
local V, F, STILL, UP, WHITE, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.UP, U.WHITE, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local cam, out = K.cam, Fx.Out

local Rise = {}
local STOP, BREAK, RISE = 1.05, 1.85, 3.15 -- of an awakening: the watch stops, the picture breaks, he is there
local TALL = { 12, 14, 17, 21, 27 }
local NIGHT = { rgb(16, 26, 78), rgb(14, 22, 82), rgb(20, 32, 96), rgb(30, 28, 104), rgb(46, 24, 108) }
Rise.Time = { 10.6, 7.6, 7.8, 8.2, 8.8 }
Rise.First = true -- he has a film for the first time too

local function facing(p, look) -- a sheet that lies with its face towards look
	return CFrame.lookAt(p, p + look) * CFrame.Angles(-pi / 2, 0, 0)
end
local function on(x, p, a, r, u)
	return p + x.dir * a + x.right * r + UP * u
end
local function part(x, name)
	local p = x.char:FindFirstChild(name) or x.hrp
	return p.Position
end
-- His clothes are not yours yet: they come out of the light at `t` (seconds), from the ground up
local function undress(x, t)
	local foot = x.origin.Y
	Fx.Run(t + 0.7, function(a)
		local now = a * (t + 0.7)
		SalvWear.Veil(x.char, 0.999 * span(now, t, t + 0.55), foot)
	end, function()
		SalvWear.Veil(x.char, 1, foot)
	end)
end
local function night(x, ink, stage, life, from)
	x.grade({ tint = WHITE:Lerp(ink.core, 0.35), sat = -0.05, contrast = 0.16, dim = 0.45, clear = true })
	K.World(x, NIGHT[stage], from or 0, life - 0.1, { r = 116, fadeIn = 0.35, fadeOut = 0.5, at = x.origin, air = 0.5 })
end
-- stars, and soft banks of light behind them
local function heaven(x, ink, from, to, n)
	x.at(from, function()
		local r, life = 100, to - from
		for i = 1, x.low and n // 2 or n do
			local a, tall = i * 2.4, rnd(4, r * 0.8)
			local far = math.sqrt(math.max(0, r * r - tall * tall)) * 0.94
			local size = rnd(1.4, 4.4)
			U.sprite(polar(x.origin, a, far, tall), i % 3 == 0 and V.gleam or V.star, i % 4 == 0 and ink.gold or i % 3 == 0 and ink.hue or WHITE, size, size, life, { bright = 2.4, hold = 0.95, full = true, linear = true })
		end
		for i = 0, 8 do
			U.sprite(polar(x.origin, i / 9 * pi * 2, r * 0.8, r * (0.3 + 0.2 * math.sin(i))), V.glow, i % 3 == 0 and rgb(120, 84, 230) or i % 3 == 1 and ink.hue or rgb(64, 150, 226), r * 0.62, r * 0.68, life, { bright = 0.8, alpha = 0.5, hold = 0.95, full = true, linear = true, z = -6, wide = 1.5 })
		end
	end)
end
-- The road of clocks: faces of light in a row, and the camera falls through them. Returns the shot.
local function road(x, ink, from, to)
	local a, b = x.origin + UP * 62 - x.dir * 66, x.origin + UP * 40 + x.dir * 60
	local d = (b - a).Unit
	x.at(from, function()
		local life = to - from + 0.12
		local n = x.low and 7 or 12
		for i = 1, n do
			local p = a:Lerp(b, i / n)
			local size = 34 + (i % 3) * 7
			Fx.Flat(facing(p, -d) * CFrame.Angles(0, i * 0.6, 0), STILL.clock, i % 3 == 0 and ink.gold or ink.core, size, size * 1.05, life, { still = true, res = 1024, bright = 2.2, hold = 0.95, spin = (i % 2 == 0 and -1 or 1) * (120 + i * 30), linear = true })
			if i % 2 == 0 then
				Fx.Flat(facing(p + d * 3, -d), V.ring, ink.hue, size * 1.5, size * 1.6, life, { res = 512, bright = 2, hold = 0.95, linear = true })
			end
			if i % 3 == 0 then
				local h = U.model("skygear", size * 0.7)
				local aside = polar(Vector3.zero, i * 1.7, 24)
				U.actor(h, life, function(_, k)
					h.mid(CFrame.lookAt(p, p - d) * CFrame.new(aside.X, aside.Z, 2) * CFrame.Angles(0, 0, k * life * (i % 2 == 0 and 2 or -2)), 1, 0)
				end)
			end
		end
		for i = 1, x.low and 14 or 34 do -- and everything he passed, as lines
			local q = polar(Vector3.zero, i * 2.4, rnd(9, 26))
			local side = CFrame.lookAt(Vector3.zero, d):VectorToWorldSpace(Vector3.new(q.X, q.Z, 0))
			local s = a + side + d * rnd(0, 90)
			U.line(s, s + d * rnd(20, 44), rnd(0.25, 0.7), i % 4 == 0 and ink.gold or i % 2 == 0 and ink.hue or WHITE, life, { draw = 0.4, hold = 0.8 })
		end
		U.sprite(b + d * 6, V.glow, ink.core, 20, 80, life, { bright = 2.6, full = true, linear = true, hold = 0.95 })
		U.sprite(b + d * 5, V.rays, ink.gold, 30, 130, life, { bright = 2, full = true, linear = true, spin = 80, hold = 0.95 })
		x.sound("riser", 1.5, 0.8)
		x.sound("sv_worlds", 1.5, 0.5)
	end)
	return { from, to, function(k)
		local e = k * k * (1.6 - 0.6 * k)
		local p = a:Lerp(b, -0.08 + e * 0.98)
		return CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, -0.5 + e * 2.4), 74 + 26 * k
	end, true }
end

-- What each awakening brings with it ---------------------------------------------------------------------------------------------
local OWN = {
	function() end,
	function(x, ink, foot, h, life) -- the hour that is missing: a cut right through the picture, that stays open
		local mid = foot + UP * h * 0.62 - x.dir * 12
		for i = 0, 2 do
			local tilt = ({ 0.62, -0.5, 0.08 })[i + 1]
			local d = CFrame.lookAt(Vector3.zero, x.dir) * CFrame.Angles(0, 0, tilt)
			local side = d.RightVector * h * (3 - i * 0.4)
			U.line(mid - side, mid + side, 1.6 - i * 0.4, i == 1 and ink.gold or ink.hue, life - i * 0.2, { draw = 0.08, hold = 0.9 })
			U.line(mid - side, mid + side, 0.6 - i * 0.12, WHITE, life - i * 0.2, { draw = 0.08, hold = 0.9 })
		end
		S.glass(CFrame.lookAt(mid - x.dir * 4, mid + x.dir), h * 2.2, 0.02, 2.4, { hue = ink.hue, fly = 0.6, fall = 5, hit = false })
	end,
	function(x, ink, foot, h, life) -- every road he walked: wheels in the sky, and the swords of those who did not arrive
		S.gears(foot + UP * h * 1.2 - x.dir * 26, h * 1.5, h * 1.9, life, { n = 5, speed = 1.3, face = CFrame.lookAt(Vector3.zero, x.dir) })
		for i = 1, x.low and 6 or 12 do
			local q = polar(foot, i * 2.4, 15 + (i * 7) % 20) - x.dir * 7
			if (q - foot):Dot(x.dir) > 0 then
				q -= x.dir * ((q - foot):Dot(x.dir) * 1.7) -- none of them between him and whoever looks
			end
			x.at(RISE + 0.12 + i * 0.05, function()
				S.fall(i % 3 + 1, q, rnd(10, 16), ink, { fall = 0.24, stay = life - 1.1, high = 60 })
			end)
		end
	end,
	function(x, ink, foot, h, life) -- noon and midnight: two circles round the world, and he between them
		local mid = foot + UP * h * 0.62
		for i = 0, 3 do
			local life2 = life - i * 0.06
			local h2 = h * (2.1 + i * 0.36)
			local base = CFrame.new(mid) * CFrame.Angles(0, i * pi / 4, 0) * CFrame.Angles(pi / 2, 0, i * 0.3)
			Fx.Flat(base, V.ring, i % 2 == 0 and ink.gold or ink.hue, h2 * 0.3, h2, life2, { res = 1024, bright = 2, hold = 0.92, spin = 40 })
		end
		Fx.Flat(facing(mid - x.dir * 13, x.dir), STILL.clock, ink.gold, h * 1.2, h * 3, life, { still = true, res = 1024, bright = 2, hold = 0.92, spin = 34 })
		for i = 1, x.low and 6 or 12 do
			local a = i / 12 * pi * 2
			local q = mid - x.dir * 13 + (CFrame.lookAt(Vector3.zero, x.dir) * CFrame.Angles(0, 0, a)).UpVector * h * 1.5
			x.at(RISE + 0.2 + i * 0.05, function()
				U.sprite(q, V.gleam, i % 3 == 0 and ink.gold or ink.core, 9, 7, life - 1, { bright = 2.6, hold = 0.9, full = true })
			end)
		end
	end,
	function(x, ink, foot, h, life) -- all the clocks at once, and over them the sun that went out
		local mid = foot + UP * h * 1.02 - x.dir * 22
		S.clock(h * 2.3, life, function()
			return CFrame.lookAt(mid, mid + x.dir)
		end, { appear = 0.7, hours = function(t) return 11 + out(span(t, 0, 0.8)) + math.max(0, t - 0.8) * 0.14 end, turn = 20 })
		Fx.Flat(facing(mid - x.dir * 7, x.dir), F.eclipse, ink.hue, h, h * 4.2, life, { res = 1024, bright = 2.6, hold = 0.92, spin = -30 })
		U.sprite(mid - x.dir * 9, V.rays, ink.gold, h * 2, h * 5.4, life, { bright = 1.6, alpha = 0.3, hold = 0.9, spin = 24, full = true, z = -4 })
		S.gears(foot + UP * h * 1.9 - x.dir * 34, h * 2, h * 1.5, life, { n = 5, speed = 1.6, face = CFrame.lookAt(Vector3.zero, x.dir) })
		for i = 1, x.low and 7 or 14 do
			local a = i / 14 * pi * 2
			local ring = CFrame.lookAt(Vector3.zero, x.dir) * CFrame.Angles(0, 0, a)
			S.sword(i % 3 + 1, 15, life - 0.5, function(t)
				local r = h * (1.5 - 0.35 * out(span(t, 0.1, 1.1))) 
				local turn = CFrame.lookAt(Vector3.zero, x.dir) * CFrame.Angles(0, 0, a + t * 0.16)
				return CFrame.new(mid + x.dir * 3 + turn.UpVector * r) * turn
			end, { appear = 0.4 })
		end
		for i = 0, 6 do
			x.at(RISE + 0.5 + i * 0.4, function()
				S.pillar(polar(foot, i * 2.4, rnd(20, 34)) - x.dir * 8, h * 2.6, rnd(3, 6), i % 2 == 0 and ink.gold or ink.hue, 0.9)
			end)
		end
	end,
}

-- What is new, on the left of the picture
local function words(x, stage, ink, from, life)
	x.at(from, function()
		Words(Salvation, stage, { core = ink.core, hue = ink.gold }, life)
	end)
end

-- The first time -----------------------------------------------------------------------------------------------------------------
local function meeting(x)
	local ink, h, life = S.Ink[1], TALL[1], x.time
	local o, dir, right = x.origin, x.dir, x.right
	local LAND, OPEN, CRACK, OUT, COAT, HERO = 1.25, 2.7, 4.35, 4.75, 6.7, 7.75
	local pane = o + dir * 9 + UP * 8.5
	CharAnim.Play(x.char, "sv_meet", 1)
	undress(x, COAT)
	night(x, ink, 1, life, 0.75)
	heaven(x, ink, 1.1, life - 0.2, 34)
	if x.mine then
		S.Still({ mine = true, tech = {}, c2 = ink.hue }, 1.6, { sat = -0.8, dim = 0.45 })
	end

	U.glow(o + dir * 5 - right * 4 + UP * 6, rgb(190, 206, 255), 26, 2.6, HERO)
	U.glow(o - dir * 5 + right * 4 + UP * 5, ink.gold, 20, 2, life - 0.3)
	-- 1. A small watch falls out of a sky without a sound, and turns
	local function palm()
		return part(x, "LeftHand") + dir * 0.5 + UP * 1.5
	end
	S.clock(3.1, OPEN + 0.55, function(t)
		local p = palm()
		local k = span(t, 0.05, LAND)
		local from = o + dir * 2.6 - right * 1.2 + UP * 23
		local at = from:Lerp(p, k * k) + UP * math.sin(math.min(1, math.max(0, t - LAND) * 2.4) * pi) * 0.7
		return CFrame.new(at) * CFrame.lookAt(Vector3.zero, dir).Rotation * CFrame.Angles((1 - k) * 5, (1 - k) * 7, 0)
	end, { appear = 0.02, hours = function(t) return t < LAND and t * 0.2 or -((t - LAND) ^ 2.6) * 1.4 end })
	x.at(0.12, function()
		x.sound("sv_tick", 0.7, 0.8)
		S.motes(o + UP * 4, 12, 1.6, ink, { rate = 26, speed = 0.6, gravity = 0, size = 0.5 })
	end)
	x.at(LAND, function()
		U.sprite(palm(), V.gleam, ink.core, 3, 15, 0.4, { bright = 2.6, z = 1 })
		U.ground(o, V.ripple, ink.core, 3, 30, 0.9, { res = 512, bright = 2.2, y = 0.8 })
		x.sound("sv_click", 0.9, 0.9)
		U.gather(palm(), 5, 1.2, { c1 = ink.gold, c2 = ink.core, rate = 34, width = 0.06 })
	end)
	for i = 0, 5 do
		x.at(LAND + 0.24 * i * (1 - i * 0.06), function()
			x.sound("sv_tick", 0.9 + i * 0.09, 0.55 + i * 0.06)
		end)
	end

	-- 2. It stops. And there is glass before him, with somebody in it who does what he does
	x.at(OPEN, function()
		x.sound("sv_stop", 1, 1)
		S.dial(o, 26, OUT - OPEN + 1, ink, { from = 0.1, spin = 60 })
		S.clock(38, OUT - OPEN + 0.6, function()
			return CFrame.lookAt(o + dir * 36 + UP * 17, o + UP * 17)
		end, { appear = 0.8, hours = function(t) return -t * 0.02 end, turn = 5 })
		K.Punch(6, 0.4)
	end)
	x.at(OPEN + 0.2, function()
		S.glass(CFrame.lookAt(pane, pane - dir), 21, OUT - OPEN - 0.22, 3.1, { hue = ink.hue, appear = 0.7, clear = 0.72, fly = 1.5, fall = 12 })
		U.sprite(pane, V.glow, ink.hue, 22, 28, OUT - OPEN - 0.2, { bright = 1, alpha = 0.6, z = -3, hold = 0.8 })
	end)
	local g
	x.at(OPEN + 0.15, function()
		local far, near = o + dir * 17, o + dir * 11
		g = U.giant(x, h, HERO - x.t, function()
			local k = smooth(span(x.t, OUT + 0.25, OUT + 1.35))
			local p = far:Lerp(near, k)
			return CFrame.lookAt(p, p - dir) * CFrame.new(0, math.abs(math.sin(k * pi * 2)) * 0.12, 0)
		end, { appear = 0.6, solid = true })
		g.act("sv_mirror", 1)
	end)
	x.at(OPEN + 1, function() -- his eyes, before the rest of him
		local head = o + dir * 16 + UP * h * 0.86
		U.sprite(head, V.gleam, ink.hue, 2, 9, 0.5, { bright = 2.8, z = 3 })
		x.sound("sv_hang", 1.1, 0.6)
	end)
	x.at(CRACK, function()
		S.lines(pane, 13, 7, OUT - CRACK + 0.1, ink, { w = 0.18 })
		x.sound("sv_crack", 1, 0.9)
		x.shake(0.6)
		if x.mine then
			Sound.Hush(0.22)
		end
	end)

	-- 3. He cuts his way out
	Voice.Say(x, OUT + 0.5, "meet")
	U.before(x, OPEN, "sv_stop")
	U.before(x, OUT, "sv_slash", 0.9)
	U.before(x, HERO, "sv_open", 1.1)
	x.at(OUT - 0.05, function()
		if g then
			g.act("sv_enter", 1)
		end
		x.impact(0.13, S.Cut(ink.hue, 0.5), pane)
	end)
	x.at(OUT, function()
		x.sound("sv_glass", 1, 1)
		x.sound("sv_slash", 0.9, 0.9)
		S.arc(CFrame.lookAt(pane + dir * 1, pane - dir) * CFrame.Angles(0, 0, 0.5), 26, 0.5, ink, { spin = -80, travel = 5 })
		U.sprite(pane, V.gleam, WHITE, 14, 46, 0.4, { bright = 2.8, z = 2, rot = 30 })
		Fx.Burst(pane, { tex = V.shard, c1 = WHITE, c2 = ink.hue, size = 1.1, count = x.low and 10 or 26, speed = 44, life = 1.5, gravity = -10, drag = 1.4, dir = -dir, spread = 60, bright = 2.2 })
		U.ground(o + dir * 8, STILL.starcrack, ink.hue, 12, 30, 1.8, { still = true, res = 1024, bright = 2.2, hold = 0.6 })
		x.shake(1.8)
		K.Punch(12, 0.5)
	end)

	-- 4. The coat, the sword: they were always yours
	x.at(COAT - 0.75, function()
		U.gather(part(x, "UpperTorso"), 9, 0.8, { c1 = ink.gold, c2 = ink.hue, rate = x.low and 34 or 80, width = 0.12 })
		x.sound("sv_gather", 1.7, 0.8)
	end)
	x.at(COAT, function()
		S.dial(o, 13, life - COAT - 0.3, ink, { from = 0.1, spin = 160, color = ink.gold })
		S.pillar(o, 46, 7, ink.core, 0.9)
		for i = 0, 3 do -- rings of light, from his boots to his hood
			x.at(COAT + i * 0.1, function()
				Fx.Flat(CFrame.new(o + UP * (0.8 + i * 1.7)), V.ring, i % 2 == 0 and ink.gold or ink.core, 12, 6, 0.45, { res = 512, bright = 2.4, travel = 1.5 })
			end)
		end
		S.motes(o, 4, 1.8, ink, { rate = 44, speed = 8 })
		x.sound("sv_rise", 1.1, 0.9)
		x.sound("awakenUp", 1.1, 0.5)
		x.shake(0.8)
	end)

	-- 5. The two of them
	x.at(HERO, function()
		local place = o - dir * 5 - right * 5.4
		local g2 = U.giant(x, h, life - HERO - 0.05, function()
			return CFrame.lookAt(place, place + dir)
		end, { appear = 0.02, solid = true })
		g2.act("sv_twirl", 0.9)
		x.at(HERO + 1.75, function()
			g2.act("sv_bow", 1.5)
		end)
		S.gears(o + UP * 18 - dir * 26, 24, 26, life - HERO, { n = 4, face = CFrame.lookAt(Vector3.zero, dir) })
		S.clock(32, life - HERO, function()
			local p = o - dir * 17 + UP * 14
			return CFrame.lookAt(p, p + dir)
		end, { appear = 0.5, hours = function(t) return t * 0.06 end })
		U.ground(o, STILL.shock, ink.core, 6, 46, 0.5, { still = true, res = 1024, bright = 2.4, y = 0.9 })
		U.ground(o, V.ring, ink.gold, 6, 34, 0.6, { res = 512, bright = 2.2, y = 1 })
		U.sprite(o + UP * 6 - dir * 9, V.rays, ink.core, 20, 60, 0.6, { bright = 2, z = -3, spin = 20 })
		x.shake(1.2)
		x.impact(0.11, S.Tick(ink.hue), o + UP * 4)
		x.sound("sv_open", 1.1, 0.8)
		K.Lines(ink.core, 0.4, 0.9)
	end)
	words(x, 1, ink, HERO + 0.45, life - HERO - 0.95)

	K.Film(x, {
		{ 0, LAND, function(a) return cam(on(x, o, 9.6 - 2 * a, -4.6 + 1.6 * a, 1.2 + 1.6 * a), o + dir * 1.4 + UP * (8.4 - 4.6 * out(a)), -6 + 5 * a), 66 - 8 * a end, true },
		{ LAND, OPEN, function(a) local p = palm() return cam(p + dir * (4.6 - 1.2 * a) + right * (2.6 - 1.4 * a) + UP * (0.5 - 0.2 * a), p:Lerp(part(x, "Head"), 0.42), 5 - 7 * a), 46 - 6 * a end, true },
		{ OPEN, CRACK - 0.2, function(a) return cam(on(x, o, -7.4 + 2.2 * smooth(a), 3.6 - 1.1 * a, 4.3 + 0.7 * a), o + dir * 10 + UP * (5.6 + a), 3 - 3 * a), 62 - 6 * a end, true },
		{ CRACK - 0.2, OUT - 0.05, function(a) local p = o + dir * 17 + UP * h * 0.86 return cam(p - dir * (6.4 - 1.4 * a) + right * (1.6 - a), p, -5 + 5 * a), 42 end, true },
		{ OUT - 0.05, OUT + 1.35, function(a) return cam(on(x, o, 1.5 - 5 * out(a), -4.4 - 2 * a, 1.6 + 0.8 * a), o + dir * 9 + UP * (4.6 + 0.6 * a), 9 - 9 * a), 76 - 8 * a end, true },
		{ OUT + 1.35, HERO, function(a) local t = 1.35 - 0.8 * smooth(a) return cam(o + dir * math.cos(t) * (8.6 - a) + right * math.sin(t) * (8.6 - a) + UP * (1 + 2.6 * a), o + UP * (2.8 + 0.6 * a), -6 + 6 * a), 58 end, true },
		{ HERO, life, function(a) return cam(on(x, o, 15 + 3.4 * out(a), 4.4 - 2.4 * a, 2.1 + 0.8 * a), o - dir * 2 + right * 5.6 + UP * 6, -4 + 3 * a), 58 end, true },
	})
end

-- An awakening ---------------------------------------------------------------------------------------------------------------------
local ACT = { "sv_twirl", "sv_part", "sv_sweep", "sv_vault", "sv_dance" } -- the first thing he does with what he has become
function Rise.Play(x)
	local stage, life = x.stage, x.time
	if stage == 1 then
		return meeting(x)
	end
	local was, ink = S.Ink[stage - 1], S.Ink[stage]
	local h0, h = TALL[stage - 1], TALL[stage]
	local o, dir, right = x.origin, x.dir, x.right
	local foot = o - dir * (4 + h * 0.2)
	x.hide(0, RISE + 0.02)
	night(x, ink, stage, life)
	heaven(x, ink, 0.05, life - 0.2, 40)

	-- 1. He looks what time it is
	local gone = false
	local old = U.giant(x, h0, BREAK + 0.03, function()
		return CFrame.lookAt(foot, foot + dir)
	end, { stage = stage - 1, appear = 0.02, solid = true })
	old.act("sv_watch", 1.5)
	U.glow(foot + dir * h0 - right * h0 * 0.6 + UP * h0 * 0.8, was.core, h0 * 2.4, 2.2, BREAK)
	S.dial(foot, h0 * 1.5, BREAK + 0.2, was, { from = 0.9, spin = 40 })
	local behind = foot - dir * h0 * 1.1 + UP * h0 * 0.86
	S.clock(h0 * 2, BREAK + 0.05, function()
		return CFrame.lookAt(behind, behind + dir)
	end, { appear = 0.02, turn = 4, hours = function(t) return 11.6 + 0.4 * math.min(1, math.floor(t / 0.35) * 0.35 / STOP) end })
	for i = 0, 2 do
		x.at(0.05 + i * 0.35, function()
			x.sound("sv_tick", 0.8 + i * 0.08, 0.8)
		end)
	end
	-- 2. It stops, and so does he
	U.before(x, STOP, "sv_stop")
	U.before(x, RISE, "sv_nova", 0.95)
	U.before(x, RISE, "sv_over", 0.9, 0.8)
	x.at(STOP, function()
		x.sound("sv_stop", 1, 1)
		if x.mine then
			S.Still({ mine = true, tech = {}, c2 = ink.hue }, BREAK - STOP, { sat = -0.9, dim = 0.3 })
		end
		U.sprite(foot + UP * h0 * 0.6, V.ring, WHITE, h0 * 0.3, h0 * 4, 0.4, { bright = 2, full = true })
		S.lines(foot + UP * h0 * 0.55 + dir * h0 * 0.3, h0 * 1.1, x.low and 8 or 16, BREAK - STOP + 0.05, ink, { w = 0.14 })
	end)
	x.at(BREAK - 0.24, function()
		x.sound("sv_crack", 1, 1)
		x.shake(0.8)
		if x.mine then
			Sound.Hush(0.2)
		end
	end)
	-- 3. The picture of him breaks, and it was only a picture
	x.at(BREAK - 0.1, function()
		local p = foot + UP * h0 * 0.55 + dir * h0 * 0.62
		S.glass(CFrame.lookAt(p, p + dir), h0 * 1.7, 0.1, 1.2, { hue = ink.hue, appear = 0.04, clear = 0.35, fly = 1.6, fall = 14 })
		x.impact(0.12, S.Cut(ink.hue, -0.4), p)
		x.sound("sv_glass", 0.95, 1)
	end)
	local ride = road(x, ink, BREAK + 0.22, RISE)

	-- 4. As he is now, beside the one he came for
	local here = foot - right * h * 0.27
	x.at(RISE, function()
		local rest = life - RISE
		CharAnim.Play(x.char, "sv_wake", 1)
		local g = U.giant(x, h, rest - 0.05, function(t)
			local k = stage >= 4 and out(span(t, 0, 1.1)) or 1 -- the last two come down from above
			return CFrame.lookAt(here, here + dir) + UP * h * 0.55 * (1 - k)
		end, { appear = 0.02, solid = true })
		g.act(ACT[stage], stage == 5 and 0.8 or 0.7)
		U.glow(here + dir * h * 0.9 - right * h * 0.5 + UP * h * 0.9, ink.core, h * 2.2, 2.4, rest - 0.3)
		U.glow(here - dir * h * 0.7 + right * h * 0.7 + UP * h * 0.6, ink.gold, h * 1.8, 2, rest - 0.3)
		x.at(RISE + 0.09, function()
			x.impact(0.14, stage >= 4 and S.Nova(ink.hue, ink.gold) or S.Tick(ink.hue), here + UP * h * 0.55)
		end)
		S.blast(x, here, 11 + stage * 3, ink, 3, { quiet = true })
		S.dial(here, 20 + stage * 5, rest - 0.2, ink, { from = 0.2, spin = 120, color = ink.gold })
		for i = 1, x.low and 4 or 8 do
			S.pillar(polar(here, i / 8 * pi * 2 + 0.2, 16 + stage * 4) - dir * 4, h * 2.4, 3 + stage, i % 2 == 0 and ink.gold or ink.hue, 0.9)
		end
		OWN[stage](x, ink, here, h, rest - 0.05)
		S.motes(here, 10 + stage * 3, rest - 0.8, ink, { rate = x.low and 20 or 46, speed = 9, size = 0.9 })
		x.sound("sv_nova", 0.95, 1)
		x.sound("awakenUp", 0.9, 0.7)
		x.sound("sv_over", 0.9, 0.8)
		x.shake(2 + stage * 0.4)
		K.Punch(14, 0.6)
		K.Lines(ink.core, 0.5, 1)
		-- the arcs of what he does
		for i, t in ipairs(({ {}, { 0.2, 0.46 }, { 0.22, 0.4, 0.6 }, { 0.76 }, { 0.2, 0.34, 0.48, 0.62, 0.9 } })[stage]) do
			x.at(RISE + t, function()
				S.arc(CFrame.lookAt(here + UP * h * 0.45, here + UP * h * 0.45 + dir) * CFrame.Angles(0, 0, (i % 2 == 0 and -1 or 1) * (0.5 + i * 0.17)), h * 2, 0.5, ink, { spin = i % 2 == 0 and 80 or -80, travel = 4 })
				x.sound("sv_slash", 0.85 + i * 0.06, 0.6)
			end)
		end
		x.at(RISE + 1.95, function() -- and he looks at you
			local f = g.hand("Head")
			U.sprite((f and f.Position or here + UP * h * 0.85) + dir * h * 0.1, V.gleam, ink.core, h * 0.1, h * 0.36, 0.34, { bright = 2.4, z = 3 })
			x.sound("sv_hang", 1, 0.5)
			g.act(stage >= 4 and "sv_twirl" or "sv_lookback", 1.1)
		end)
	end)
	-- the new clothes
	x.at(RISE + 1.05, function()
		S.pillar(o, 34, 5, ink.gold, 0.7)
		for i = 0, 2 do
			Fx.Flat(CFrame.new(o + UP * (0.8 + i * 2)), V.ring, i == 1 and ink.core or ink.gold, 12, 6, 0.45, { res = 512, bright = 2.4, travel = 1.5 })
		end
		x.sound("sv_rise", 1.2, 0.7)
	end)
	words(x, stage, ink, RISE + 1.3, life - RISE - 1.8)

	K.Film(x, {
		{ 0, STOP, function(a) return cam(on(x, foot, h0 * (1.35 - 0.3 * a), -h0 * (0.5 - 0.2 * a), h0 * 0.4), foot + UP * h0 * 0.66, 5 - 4 * a), 52 end, true },
		{ STOP, BREAK - 0.1, function(a) return cam(on(x, foot, h0 * (0.86 - 0.12 * a), h0 * (0.16 - 0.1 * a), h0 * 0.8), foot + UP * h0 * 0.8, -7 + 5 * a), 50 end, true },
		{ BREAK - 0.1, BREAK + 0.22, function(a) return cam(on(x, foot, h0 * (1.9 + 0.3 * a), 0, h0 * 0.6), foot + UP * h0 * 0.56, 2), 62 end, true },
		ride,
		{ RISE, RISE + 0.95, function(a) return cam(on(x, here, h * (0.95 + 0.6 * out(a)), -h * (0.5 - 0.2 * a), h * 0.12), here + UP * h * (0.5 + 0.12 * a), -9 + 7 * a), 78 - 8 * a end, true },
		{ RISE + 0.95, RISE + 1.95, function(a) local t = 0.95 - 0.7 * smooth(a) local r = 10.5 - a return cam(o + dir * math.cos(t) * r + right * math.sin(t) * r + UP * (1.4 + 1.6 * a), o + UP * 3.4 - dir * 1.5, 5 - 5 * a), 64 end, true },
		{ RISE + 1.95, life, function(a) return cam(on(x, here, h * (1.62 + 0.1 * a), h * (0.14 - 0.24 * a), 2.4 + h * 0.08), here + UP * h * 0.6 + right * h * 0.42, -2 + 2 * a), 64 end, true },
	})
end

return Rise
