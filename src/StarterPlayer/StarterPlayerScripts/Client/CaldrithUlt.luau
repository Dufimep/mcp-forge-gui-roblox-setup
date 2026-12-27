-- StarterPlayer.StarterPlayerScripts.Client.CaldrithUlt (ModuleScript)
-- The five ultimates of Caldrith: one leap, told five times, each time from higher up. A drowned hall in the dark; a
-- knight on one knee over his sword, for a long time. Then the head comes up. Each is a film with its own shots, cut to
-- the hits in Shared.Caldrith (Ults). Called by Ultimate (solo).
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local C = require(script.Parent.CaldrithKit)
local Sound = require(script.Parent.Sound)
local V, F, STILL, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.UP, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local cam, at, out = K.cam, K.at, Fx.Out
local F5 = {}
-- how high the eye of the helmet sits in the poses of the film, in parts of his height; and his size in each evolution
local SIZE = { 15, 17, 19, 22, 26 }
local HOVER, FALL, DOWN, OFF = 0.94, 1.26, 1.5, 0.42 -- the leap (act cd_vault): off the ground, hanging, falling, there

local function hush(x, seconds)
	if x.mine then
		Sound.Hush(seconds)
	end
end

-- He himself. leaps: { { t0, t1, from, to, peak } }: from t0 he crouches, at t1 his sword is in the ground.
-- acts: { { t, act, speed } }
local function knight(x, n, life, leaps, acts, o)
	o = o or {}
	local h = SIZE[n]
	local function where(t)
		local spot = x.origin
		for _, l in ipairs(leaps) do
			if t >= l[2] then
				spot = l[4]
			elseif t >= l[1] then
				local p = (t - l[1]) / (l[2] - l[1]) * DOWN
				local from, to, peak = l[3], l[4], l[5]
				local over = to - x.dir * peak * 0.3 -- where he hangs
				local a = span(p, OFF, HOVER + 0.1)
				local y = peak * out(a) + peak * 0.03 * span(p, HOVER, FALL)
				local flat = from:Lerp(over, smooth(span(p, OFF, FALL)))
				local f = span(p, FALL, DOWN) ^ 2
				local high = from:Lerp(over, 0.5)
				local pos = Vector3.new(flat.X, high.Y + y, flat.Z)
				if p < OFF then
					pos = from
				end
				local lean = -0.42 * smooth(span(p, HOVER, FALL)) * (1 - span(p, FALL + 0.12, DOWN))
				return pos:Lerp(to, f), lean, p
			end
		end
		return spot, 0, nil
	end
	if o.where then
		local own = where
		where = function(t)
			local pos, lean = o.where(t)
			if pos then
				return pos, lean or 0, nil
			end
			return own(t)
		end
	end
	local face = CFrame.lookAt(Vector3.zero, x.dir)
	local g = U.giant(x, h, life, function(t)
		local pos, lean = where(t)
		return CFrame.new(pos) * face * CFrame.new(0, h * 0.5, 0) * CFrame.Angles(lean, 0, 0) * CFrame.new(0, -h * 0.5, 0)
	end, { appear = 0.02, solid = true, stage = n })
	g.h, g.where, g.u = h, where, h / 14
	-- cold light from ahead, that he may be seen in the dark
	U.glow(x.origin + x.dir * h * 0.75 - x.right * h * 0.6 + UP * h * 0.5, C.Ink[n].core, h * 1.7, 2.2, leaps[1] and leaps[1][2] or 4.2)
	-- whatever the pose: where his face is
	function g.face()
		local j = g.hand("Head")
		return j and (j * CFrame.new(0, h * 0.05, 0)).Position or where(x.t) + UP * h * 0.6
	end
	for _, a in ipairs(acts) do
		x.at(a[1], function()
			g.act(a[2], a[3])
		end)
	end
	-- it pours off him, as long as he is there
	local ink = C.Ink[n]
	local count = 0
	Fx.Run(life - 0.4, function(_, dt)
		count += dt * (x.low and 7 or 15)
		while count > 1 do
			count -= 1
			local j = g.hand(({ "Body", "Hand", "Head", "ArmL" })[math.random(1, 4)])
			if j then
				Fx.Burst(j.Position + UP * rnd(-1, 1), { tex = V.smoke, c1 = ink.smoke, c2 = K.BLACK, emit = 0, bright = 1, size = h * 0.11, grow = 1.6, endSize = h * 0.24, count = 1, speed = h * 0.12, life = 1.1, alpha = 0.14, dir = UP - x.dir * 0.4, spread = 40, drag = 1, gravity = 6, z = -h * 0.12 })
			end
		end
	end)
	return g
end

-- The hall: black sky with a rim of cold light, the floor under a hand's breadth of black water, what is left of the
-- pillars; and a moon that nobody has seen for a long time
local function hall(x, n, to, o)
	o = o or {}
	local ink = C.Ink[n]
	local r = o.r or 90
	x.grade({ tint = Color3.new(1, 1, 1):Lerp(ink.core, 0.35), sat = -0.05, bright = -0.12, contrast = 0.24, dim = 0.26, clear = true })
	K.World(x, ink.hue, 0, to, { r = r, at = x.origin:Lerp(x.center, 0.5), shift = o.shift, fadeOut = 0.35 })
	if x.mine then
		local list = {
			-- (nothing stands between what he strikes and the lens at its side)
			{ -9, -12, 17 }, { -13, 13, 22 }, { 1, -19, 14 }, { 3, 19, 12 }, { -28, -4, 28, "ruinarch", 0.1 }, { -30, 24, 26 }, { -32, -27, 24 }, { r * 0.72, -20, 26 }, { r * 0.76, 16, 30, "ruinarch", 0.2 }, { r * 0.6, -r * 0.44, 22 }, { r * 0.6, r * 0.44, 24 },
		}
		if o.behind then -- the lens goes behind him in this one: nothing in its way
			for _, i in ipairs({ 6, 4, 2 }) do
				table.remove(list, i)
			end
		end
		C.hall(x, x.origin, to, list)
		if o.moon ~= false then
			C.moon(at(x, -46, o.side or 4, o.up or 34), o.big or 26, to - 0.1, ink, { appear = 0.05 })
		end
		-- mist, low over the water
		for i = 0, math.floor(to / 0.32) do
			x.at(i * 0.32, function()
				for k = 1, x.low and 1 or 3 do
					local p = x.origin + x.dir * rnd(-14, 34) + x.right * rnd(-24, 24) + UP * 1.2
					Fx.Burst(p, { tex = V.smoke, c1 = ink.smoke:Lerp(ink.hue, 0.16), c2 = K.BLACK, emit = 0, bright = 1, size = 7, grow = 1.4, endSize = 13, count = 1, speed = 4, life = 2, alpha = 0.45, dir = x.right * (k - 2), spread = 30, drag = 0.4 })
				end
			end)
		end
		for i = 0, math.floor(to / 0.7) do
			x.at(i * 0.7 + 0.2, function()
				U.ground(x.origin + x.dir * rnd(-4, 10) + x.right * rnd(-9, 9), V.ripple, ink.hue, 2, rnd(12, 22), 1.3, { hold = 0.1, bright = 1.3, res = 512, y = 0.6, alpha = 0.35 })
			end)
		end
	end
end

-- The sword is in the ground, and he with it
local function crash(x, n, c, r, o)
	o = o or {}
	local ink = C.Ink[n]
	local power = o.power or 3
	x.impact(0.12, o.run or "ink", c + UP * 6)
	C.slam(x, c, r, ink, power, { flash = ink.core })
	-- light tears out of the middle of it, white in the heart and violet to the ends, and black smoke rolls over it
	U.sprite(c + UP * r * 0.5, V.glow, ink.core, r * 2.2, r * 3.2, 0.3, { bright = 2.4, z = 2, hold = 0.2 })
	K.burst(c + UP * r * 0.8, r * 3, ink.hue, 0.6, { z = 3 })
	U.sphere(c + UP * 3, r * 0.4, r * 3.4, 0.42, ink.hue, { t0 = 0.45 })
	K.splat(c, r * 1.6, ink.hue, 1)
	K.crack(c, r * 1.5, ink.hue, 1.6)
	for i = 1, x.low and 4 or 8 do
		local q = polar(c, i / 8 * pi * 2 + 0.3, r * 0.75)
		Fx.After(0.02 + i * 0.012, function()
			K.talons(q, r * rnd(0.55, 0.85), ink.hue, 0.9, { z = i * 0.15 })
			C.jet(q + UP * r * 0.35, r * rnd(0.7, 1), 0.8, ink, { z = i * 0.1 })
		end)
	end
	C.mist(c + UP * 3, r * 0.3, x.low and 5 or 12, ink, { speed = r * 1.9, spread = 88, life = 1.7 })
	K.splinters(c + UP * 3, r * 0.1, x.low and 8 or 18, r * 6, ink.core, ink.hue)
	x.sound("blow_void", 0.8, 0.9)
	x.sound("ult_boom", 0.85, 0.8)
	x.sound("blow_water", 0.75, 0.6)
	x.shake(2 + power * 0.6)
	K.Punch(10 + power, 0.5)
	K.Lines(ink.hue, 0.45, 0.8)
end
-- and then the water, in a ring, wider and wider
local function ring(x, n, c, r, high, o)
	o = o or {}
	local ink = C.Ink[n]
	U.ground(c, STILL.shock, ink.hue, r * 0.8, r * 2.6, 0.6, { still = true, res = 1024, bright = 2.4, y = 1 })
	U.ground(c, STILL.shock, K.BLACK, r * 0.7, r * 2.4, 0.66, { still = true, res = 1024, bright = 1, y = 1.1 })
	local k = x.low and 8 or 14
	for i = 1, k do
		local q = polar(c, i / k * pi * 2 + (o.turn or 0), r)
		if i % 3 == 0 then
			C.fire(q, high * 1.3, 0.85, ink)
		else
			C.jet(q + UP * high * 0.45, high, 0.8, ink, { z = i * 0.04, pale = i % 7 == 1 })
		end
	end
	x.sound("blow_water", 0.9, 0.5)
	x.shake(1.4)
end
-- a leap begins: the floor gives, the water jumps
local function off(x, n, l, g)
	local ink = C.Ink[n]
	local t = l[1] + (l[2] - l[1]) * OFF / DOWN
	x.at(l[1], function()
		U.gather(l[3] + UP * 4, 14, (l[2] - l[1]) * 0.24, { c1 = ink.core, c2 = ink.hue, rate = 60 })
	end)
	x.at(t, function()
		C.slam(x, l[3], 11, ink, 1, { quiet = true })
		U.ground(l[3], STILL.starcrack, ink.hue, 14, 30, 1.2, { still = true, res = 512, bright = 2.2 })
		x.sound("st_colossus", 0.8, 0.7)
		x.shake(1)
	end)
	if x.mine then -- up there he hangs before the moon
		local t0, d = l[1] + (l[2] - l[1]) * 0.55 / DOWN, (l[2] - l[1]) * 0.8 / DOWN
		x.at(t0, function()
			C.moon(function(a) -- wherever the lens is, it stands behind him
				local eye = workspace.CurrentCamera.CFrame.Position
				local to = g.where(t0 + a * d) + UP * g.h * 0.62 - eye
				return eye + to + to.Unit * 44 - x.right * 3
			end, g.h * 2.3, d, ink, { appear = 0.08 })
			U.glow(g.where(t0 + d * 0.5) + x.dir * g.h * 0.8 + x.right * g.h * 0.5 + UP * g.h, ink.core, g.h * 2.4, 3, d + 0.1)
		end)
	end
	-- the edge catches the light, up there
	x.at(l[1] + (l[2] - l[1]) * (HOVER + 0.1) / DOWN, function()
		hush(x, (l[2] - l[1]) * 0.2)
	end)
end
-- the light the blade draws on its way down
local function falling(x, n, g, l)
	local ink = C.Ink[n]
	local t0 = l[1] + (l[2] - l[1]) * FALL / DOWN
	x.at(t0, function()
		local life = l[2] - t0
		local a, b = g.where(t0) + UP * g.h * 0.3, l[4]
		U.line(a, b, g.h * 0.22, ink.hue, life + 0.25, { draw = 0.4, hold = 0.5 })
		U.line(a, b, g.h * 0.08, ink.core, life + 0.2, { draw = 0.4, hold = 0.5 })
		local tail = U.trail(ink.hue, ink.smoke, g.h * 0.5, 0.3)
		Fx.Run(life, function(k)
			tail.move(a:Lerp(b, k * k) + UP * 2)
		end, tail.kill)
		x.sound("st_reaper", 0.7, 0.7)
	end)
end

-- Shots --------------------------------------------------------------------------------------------------------------------
-- waking: nothing; the face; the feet; and the look
local function waking(x, g, lift, rise, leap)
	local u = g.u
	local mid = rise + (leap - rise) * 0.5
	local head -- the lens follows the face, a little late
	local function face(k)
		local f = g.face()
		head = head and (head - f).Magnitude < 12 and head:Lerp(f, k or 0.2) or f
		return head
	end
	return { 0, lift, function(a)
		return cam(at(x, 27 * u - 5 * u * a, 11 * u - 3 * a, 2.6 * u + a), at(x, 0, -1.5 * u, 5.4 * u), 2 - 2 * a), 46
	end, true }, { lift, rise, function(a)
		local f = face(0.12)
		return cam(f + x.dir * (6.4 - 1.2 * a) * u - x.right * (4.6 - 1.2 * a) * u + UP * (-0.9 + 0.5 * a) * u, f + UP * 0.1 * u, 7 - 9 * a), 40
	end, true }, { rise, mid, function(a)
		return cam(at(x, 7.5 * u - a, -5.5 * u - a * 2, 0.9 * u), at(x, 0, 0.6 * u, (2.6 + 4 * smooth(a)) * u), 9 - 3 * a), 60
	end, true }, { mid, leap, function(a)
		local f = face(0.2)
		return cam(at(x, (17.5 - 4 * a) * u, 1.5 * u, 3.4 * u), at(x, 0, 0, 0):Lerp(Vector3.new(f.X, x.origin.Y, f.Z), 0.6) + UP * (7.6 + 0.6 * a) * u, -3 + 3 * a), 50 - 6 * a
	end, true }
end
-- one leap: the crouch, from where he will land, up there with him, and down
local function flight(x, g, l)
	local u = g.u
	local t0, d = l[1], (l[2] - l[1]) / DOWN
	local c = l[4]
	return { t0, t0 + OFF * d, function(a)
		return cam(l[3] + x.dir * (12 + 2 * a) * u - x.right * 5 * u + UP * 1.6 * u, l[3] + UP * (4.4 - a) * u, 5), 58
	end }, { t0 + OFF * d, t0 + HOVER * d, function(a)
		local p = g.where(x.t)
		return cam(c + x.dir * 7 * u + x.right * 8 * u + UP * 1.8 * u, p + UP * 5 * u, -8 + 6 * a), 66 - 8 * a
	end }, { t0 + HOVER * d, t0 + FALL * d, function(a)
		local p = g.where(x.t)
		return cam(p + x.dir * (17 - 2 * a) * u + x.right * (4 - 2 * a) * u + UP * (3 + a) * u, p + UP * 8 * u, 10 - 6 * a), 56
	end, true }, { t0 + FALL * d, l[2], function(a)
		local p = g.where(x.t)
		return cam(p - x.dir * 8 * u + x.right * 5 * u + UP * 15 * u, c + UP * 2, -10 + 8 * a), 74 + 12 * a
	end }
end
-- the blow, from the side, and it throws the lens back
local function blow(x, c, from, to, r, o)
	o = o or {}
	local side = o.side or 1
	return { from, to, function(a)
		local k = out(math.min(1, a * 1.4))
		return cam(c - x.dir * (r * 0.5 + r * 0.3 * k) + x.right * side * (r * 1.3 + r * 0.75 * k) + UP * (r * 0.16 + r * (o.high or 0.32) * k), c + UP * r * (o.look or 0.42) + x.dir * r * 0.1, side * (4 - 5 * a)), o.fov or 66
	end }
end

-- 1. Abyssal Leap ------------------------------------------------------------------------------------------------------------
F5.caldrith1 = function(x)
	local n, ink = 1, C.Ink[1]
	local o, c = x.origin, x.center
	x.hide(0, x.time - 0.4)
	x.sound("ulti_caldrith1", 1, 0.9)
	hall(x, n, 3.1, { r = 84 })
	local l = { 1.22, 2.3, o, c, 38 }
	local g = knight(x, n, 3.35, { l }, { { 0, "cd_slump", 1 }, { 0.36, "cd_lift", 2.7 }, { 0.8, "cd_raise", 3.4 }, { 1.22, "cd_vault", 1.5 / 1.08 }, { 2.3, "cd_down", 1 } })
	x.at(0.8, function()
		x.sound("st_colossus", 1.2, 0.4)
		C.mist(o + UP * 2, 3, 6, ink, { speed = 12, spread = 80 })
		U.ground(o, V.ripple, ink.hue, 4, 30, 0.8, { bright = 1.8, res = 512, y = 0.6 })
	end)
	x.at(1.12, function()
		K.glint(g.face() + x.dir, 9, ink.core, 0.24)
	end)
	off(x, n, l, g)
	falling(x, n, g, l)
	x.at(2.3, function()
		crash(x, n, c, 19)
	end)
	x.at(2.62, function()
		ring(x, n, c, 25, 11)
	end)
	local a1, a2, a3, a4 = waking(x, g, 0.36, 0.8, 1.22)
	local b1, b2, b3, b4 = flight(x, g, l)
	K.Film(x, { a1, a2, a3, a4, b1, b2, b3, b4, blow(x, c, 2.3, 3.5, 24) })
end

-- 2. Undertow: the first leap breaks the floor, the second goes through it --------------------------------------------------------
F5.caldrith2 = function(x)
	local n, ink = 2, C.Ink[2]
	local o, c = x.origin, x.center
	x.hide(0, x.time - 0.4)
	x.sound("ulti_caldrith2", 1, 0.9)
	hall(x, n, 4.1, { r = 88 })
	local a, b = { 1.05, 1.95, o, c, 32 }, { 2.3, 3.3, c, c + x.dir * 2, 56 }
	local g = knight(x, n, 4.35, { a, b }, { { 0, "cd_slump", 1 }, { 0.3, "cd_lift", 3 }, { 0.68, "cd_raise", 3.9 }, { 1.05, "cd_vault", 1.5 / 0.9 }, { 1.95, "cd_down", 1 }, { 2.3, "cd_vault", 1.5 }, { 3.3, "cd_down", 1 } })
	x.at(0.98, function()
		K.glint(g.face() + x.dir, 10, ink.core, 0.24)
	end)
	off(x, n, a, g)
	falling(x, n, g, a)
	x.at(1.95, function()
		crash(x, n, c, 17, { power = 2 })
		-- it does not close again
		C.pool(c, 34, 1.7, ink, { from = 0.2, spin = -420, hold = 0.85, y = 0.6 })
	end)
	for i = 0, 5 do
		x.at(2.1 + i * 0.17, function()
			local q = polar(c, i * 2.3, rnd(10, 24))
			K.talons(q, rnd(11, 17), ink.hue, 0.8)
			C.jet(polar(c, i * 2.3 + 1.4, 20) + UP * 5, 12, 0.7, ink)
			x.shake(0.4)
		end)
	end
	off(x, n, b, g)
	falling(x, n, g, b)
	x.at(3.3, function()
		crash(x, n, c, 25)
		K.pillar(c, 120, 26, ink.hue, 0.95, { core = K.BLACK })
	end)
	x.at(3.62, function()
		ring(x, n, c, 32, 14)
	end)
	local a1, a2, a3, a4 = waking(x, g, 0.3, 0.68, 1.05)
	local b1, b2, b3, b4 = flight(x, g, a)
	local d1, d2, d3, d4 = flight(x, g, b)
	K.Film(x, { a1, a2, a3, a4, b1, b2, b3, b4, blow(x, c, 1.95, 2.42, 20, { side = -1 }), d1, d2, d3, d4, blow(x, c, 3.3, 4.6, 31) })
end

-- 3. The Black Tide: he lands, he lifts the sword, and the sea gets up behind him -----------------------------------------------------
F5.caldrith3 = function(x)
	local n, ink = 3, C.Ink[3]
	local o, c, dir = x.origin, x.center, x.dir
	x.hide(0, x.time - 0.4)
	x.sound("ulti_caldrith3", 1, 0.9)
	hall(x, n, 5.5, { r = 104 })
	local spot = c - dir * 5
	local l = { 1.75, 3.05, o, spot, 50 }
	local g = knight(x, n, 5.75, { l }, { { 0, "cd_slump", 1 }, { 0.55, "cd_lift", 2.2 }, { 1.12, "cd_raise", 2.3 }, { 1.75, "cd_vault", 1.5 / 1.3 }, { 3.05, "cd_down", 1 }, { 3.32, "cd_aloft", 1.7 }, { 4.4, "cd_heave", 1.2 } })
	x.at(1.66, function()
		K.glint(g.face() + dir, 12, ink.core, 0.26)
	end)
	off(x, n, l, g)
	falling(x, n, g, l)
	x.at(3.05, function()
		crash(x, n, spot, 24)
		x.sound("ult_water", 0.8, 0.8)
	end)
	-- it comes from all sides, and higher every time
	for i = 0, 5 do
		x.at(3.5 + i * 0.16, function()
			local r = 44 - i * 4
			local k = x.low and 7 or 12
			for j = 1, k do
				local q = polar(c, j / k * pi * 2 + i * 0.35, r)
				C.jet(q + UP * (4 + i), 11 + i * 1.6, 0.62, ink, { z = j * 0.05, pale = j % 6 == 0 })
			end
			U.ground(c, STILL.shock, ink.hue, r * 2.3, r * 1.2, 0.36, { still = true, res = 512, bright = 1.8, y = 0.9 })
			x.shake(0.5 + i * 0.1)
		end)
	end
	-- the wall behind him
	x.at(3.62, function()
		for k = -3, 3 do
			local p = spot - dir * (15 - math.abs(k) * 1.5) + x.right * k * 11
			local h = 40 - math.abs(k) * 4
			Fx.After(math.abs(k) * 0.06, function()
				C.jet(p + UP * h * 0.42, h, 1.15, ink, { z = k * 0.1, wide = 1 })
			end)
		end
		x.sound("ult_water", 0.7, 0.9)
	end)
	x.at(4.4, function()
		hush(x, 0.22)
		C.arc(CFrame.fromMatrix(spot + dir * 8 + UP * 14, dir, dir:Cross(UP)), 58, 0.5, ink, { spin = -110, travel = 4 })
	end)
	x.at(4.52, function()
		C.tide(spot - dir * 6, dir, 60, 22, 32, ink, 0.34, { n = x.low and 4 or 6 })
	end)
	x.at(4.7, function()
		crash(x, n, c, 34)
	end)
	x.at(4.95, function()
		ring(x, n, c, 42, 18)
	end)
	local a1, a2, a3, a4 = waking(x, g, 0.55, 1.12, 1.75)
	local b1, b2, b3, b4 = flight(x, g, l)
	K.Film(x, { a1, a2, a3, a4, b1, b2, b3, b4, blow(x, spot, 3.05, 3.5, 26, { side = -1 }),
		-- in front of him, low: the wave stands up over his shoulders
		{ 3.5, 4.4, function(a) return cam(spot + dir * (30 + 8 * a) + x.right * (7 - 4 * a) + UP * 2.4, spot + UP * (11 + 6 * a), 4 - 6 * a), 62 + 8 * a end },
		blow(x, c, 4.4, 6, 42, { high = 0.42 }) })
end

-- 4. The Drowned Moon: he calls it up from under the floor, leaps on it, and rides it down ----------------------------------------------
F5.caldrith4 = function(x)
	local n, ink = 4, C.Ink[4]
	local o, c, dir = x.origin, x.center, x.dir
	x.hide(0, x.time - 0.4)
	x.sound("ulti_caldrith4", 1, 0.9)
	hall(x, n, 6.5, { r = 116, moon = false, behind = true })
	local D = 30
	-- the moon: up out of the floor, hanging, and down with him on it
	local function moon(t)
		local up = -D * 0.6 + (46 + D * 0.6) * smooth(span(t, 1.95, 3.7))
		up += math.sin(t * 2) * 0.6 - 2.5 * span(t, 4.4, 4.5) * (1 - span(t, 4.5, 4.8))
		return c + UP * (up - (46 - D * 0.3) * span(t, 4.85, 5.35) ^ 2)
	end
	local top = UP * D * 0.47
	local l = { 3.35, 4.4, o, moon(4.4) + top, 22 }
	local g = knight(x, n, 6.75, { l }, { { 0, "cd_slump", 1 }, { 0.5, "cd_lift", 2.4 }, { 1.05, "cd_raise", 2.6 }, { 1.62, "cd_aloft", 1.5 }, { 3.35, "cd_vault", 1.5 / 1.05 }, { 4.4, "cd_down", 0.6 } }, { where = function(t)
		if t >= 5.35 then
			return c
		elseif t >= 4.4 then
			return moon(t) + top
		end
	end })
	x.at(1.5, function()
		K.glint(g.face() + dir, 14, ink.core, 0.26)
	end)
	C.pool(c, 46, 4.4, ink, { from = 0.1, spin = -700, hold = 0.95, y = 0.6 })
	x.at(1.95, function()
		C.moon(function(a) return moon(1.95 + a * 3.4) end, D, 3.4, ink, { appear = 0.05, body = true })
		x.sound("ult_void", 0.7, 0.9)
	end)
	x.at(2.15, function()
		C.slam(x, c, 26, ink, 2, { quiet = true })
	end)
	for i = 0, 7 do
		x.at(2.2 + i * 0.18, function()
			local k = x.low and 5 or 8
			for j = 1, k do
				local q = polar(c, j / k * pi * 2 + i * 0.5, 40 - i * 2)
				C.jet(q + UP * 5, 12, 0.6, ink, { z = j * 0.05 })
				if j % 2 == 0 then
					local m = moon(2.3 + i * 0.18)
					local mid = q:Lerp(m, 0.4) + polar(Vector3.zero, j + i, 12) + UP * 8
					U.current(function(a) return (q:Lerp(mid, a)):Lerp(mid:Lerp(m, a), a) end, 0.6, { n = 6, lag = 0.045, size = 7, film = F.cut, wide = 0.45, c1 = ink.core, c2 = ink.hue, back = K.BLACK })
				end
			end
			x.shake(0.5)
		end)
	end
	off(x, n, l, g)
	x.at(4.4, function() -- the sword goes in up to the guard, and the light runs out of it
		x.impact(0.1, "shatter", moon(4.4))
		local m = moon(4.4)
		K.burst(m + top, 66, ink.hue, 0.55, { z = 4 })
		for i = 1, 7 do
			U.line(m + top, m + polar(Vector3.zero, i * 0.9, D * 0.62) - UP * rnd(-4, 8), 1.6, ink.core, 0.9, { draw = 0.2, hold = 0.7 })
		end
		K.splinters(m + top, 3, 18, 120, ink.core, ink.hue)
		ring(x, n, c, 34, 12)
		x.sound("blow_ice", 0.6, 0.9)
		x.sound("ult_boom", 0.9, 0.6)
		x.shake(2.4)
	end)
	x.at(4.85, function()
		hush(x, 0.3)
		x.sound("riser", 2, 0.6)
	end)
	x.at(5.35, function()
		crash(x, n, c, 40, { run = "shatter" })
		-- the pieces of it
		for i = 1, x.low and 5 or 12 do
			local d = polar(Vector3.zero, i * 2.4, 1)
			local s = rnd(2.5, 6)
			local h = U.model("brokenmoon", s)
			h.tint(ink.core, 0.5)
			local far, high, sp = rnd(26, 62), rnd(10, 34), rnd(-6, 6)
			U.actor(h, 1.25, function(_, a)
				local k = out(a)
				h.mid(CFrame.new(c + d * far * k + UP * (4 + high * 4 * a * (1 - a) + 2)) * CFrame.Angles(sp * a, sp * a * 0.6, 0), 1, span(a, 0.8, 1))
			end)
		end
	end)
	x.at(5.62, function()
		ring(x, n, c, 50, 20)
	end)
	local a1, a2, a3, a4 = waking(x, g, 0.5, 1.05, 1.62)
	local _, b2, b3, b4 = flight(x, g, l)
	K.Film(x, { a1, a2, a3, a4,
		-- the sword goes up; and behind the lens something comes out of the floor
		{ 1.62, 2.15, function(a) return cam(at(x, 13 - 2 * a, -9, 3), at(x, 0, 0, 14 + 5 * a), 6 - 4 * a), 58 end, true },
		{ 2.15, 3.35, function(a) return cam(at(x, -26 - 6 * a, 17 - 4 * a, 4 + 3 * a), moon(x.t):Lerp(c + UP * 14, 0.35), -5 + 6 * a), 72 end },
		{ 3.35, 3.35 + 0.42 * 0.7, function(a) return cam(at(x, 13, -6, 2), at(x, 0, 0, 7), 5 + a), 58 end },
		b2, b3, b4,
		{ 4.4, 4.85, function(a) local m = moon(x.t) return cam(m + x.right * (40 + 5 * a) - dir * 16 + UP * (13 - 2 * a), m + UP * 9, 5 - 4 * a), 60 end },
		{ 4.85, 5.35, function(a) return cam(c + dir * 20 + x.right * 14 + UP * 2, moon(x.t):Lerp(c, 0.1), -8 + 5 * a), 82 end },
		blow(x, c, 5.35, 7, 50, { high = 0.45 }) })
end

-- 5. The Sea Above: it was never under the floor ------------------------------------------------------------------------------------------
F5.caldrith5 = function(x)
	local n, ink = 5, C.Ink[5]
	local o, c, dir = x.origin, x.center, x.dir
	x.hide(0, x.time - 0.4)
	x.sound("ulti_caldrith5", 1, 1)
	hall(x, n, 8.2, { r = 128, moon = false, behind = true, shift = function(t)
		return ink.hue:Lerp(rgb(255, 60, 120), 0.35 * span(t, 4.9, 5.2) * (1 - span(t, 6.9, 7.1)))
	end })
	local SKY = 72
	-- the surface of it, over everybody's heads
	local function sea(t)
		return c + UP * (SKY - (SKY - 2) * span(t, 6.25, 6.9) ^ 2.4)
	end
	local up = { 4.15, 5.0, o, c, SKY }
	local g = knight(x, n, 8.55, {}, { { 0, "cd_slump", 1 }, { 0.6, "cd_lift", 2 }, { 1.22, "cd_raise", 2.2 }, { 1.95, "cd_aloft", 1.3 }, { 4.15, "cd_vault", 1.5 / 1.5 }, { 5.5, "cd_plunge", 1 }, { 5.9, "cd_down", 1 }, { 7.3, "cd_lift", 1 } }, { where = function(t)
		if t < up[1] + 0.42 then
			return o
		elseif t < 5.5 then -- up, into it
			local a = span(t, up[1] + 0.42, 5.1)
			return o:Lerp(c, smooth(a) * 0.8) + UP * (SKY + 14) * a ^ 0.8, -0.1
		elseif t < 5.9 then -- and out of it again, sword first
			local a = span(t, 5.56, 5.9)
			return (c - dir * 16 + UP * (SKY + 12)):Lerp(c, a * a), -0.42 * (1 - span(t, 5.8, 5.9))
		end
		return c
	end })
	x.at(1.84, function()
		K.glint(g.face() + dir, 16, ink.core, 0.28)
	end)
	x.at(2.0, function()
		-- the ceiling turns to water
		local life = 4.92
		for i, color in ipairs({ ink.hue, K.BLACK, ink.hue }) do
			local size = ({ 96, 176, 190 })[i]
			Fx.Flat(CFrame.new(c + UP * (SKY + i * 0.9)) * CFrame.Angles(pi, i, 0), F.vortex, color, size * 0.3, size, life - 0.7, { spin = 240 + i * 60, res = 1024, bright = i == 2 and 1 or 2, hold = 0.9 })
		end
		x.sound("ult_void", 0.6, 1)
		x.sound("ult_water", 0.6, 0.8)
	end)
	-- what lies on the floor falls up
	for i = 0, 7 do
		x.at(2.7 + i * 0.17, function()
			local k = x.low and 3 or 6
			for j = 1, k do
				local q = polar(c, j / k * pi * 2 + i * 0.7, rnd(16, 52))
				U.line(q, q + UP * SKY, rnd(0.8, 2.2), j % 3 == 0 and ink.core or ink.hue, 0.7, { draw = 0.35, hold = 0.5 })
				C.jet(q + UP * 7, 15, 0.7, ink, { z = j * 0.05 })
			end
			if i % 2 == 0 then
				K.pillar(polar(c, i * 1.9, 40), SKY, 9, ink.hue, 1.1, { core = K.BLACK })
			end
			U.ground(c, STILL.shock, ink.hue, 104 - i * 5, 40, 0.4, { still = true, res = 512, bright = 1.8, y = 0.9 })
			x.shake(0.6 + i * 0.06)
		end)
	end
	-- the seven who went down with him, once more
	for i = 0, x.low and 3 or 6 do
		x.at(2.9 + i * 0.14, function()
			local a0 = i / 7 * pi * 2
			C.sword(i % 5 + 1, 30, 5.9 - (2.9 + i * 0.14), function(t)
				local a = a0 + t * 0.5
				local q = polar(c, a, 34)
				local fall = span(t, 2.55 - i * 0.14, 2.9 - i * 0.14)
				return CFrame.new(q + UP * (4 + 26 * out(span(t, 0, 0.9)) + math.sin(t * 2 + i) * 1.2 - 26 * fall * fall)) * CFrame.Angles(pi, a, 0)
			end, ink, { appear = 0.3, tint = 0.3 })
		end)
	end
	x.at(4.57, function()
		C.slam(x, o, 18, ink, 2, { quiet = true })
		U.line(o, c + UP * SKY, 4, ink.hue, 0.7, { draw = 0.5, hold = 0.5 })
		x.sound("st_colossus", 0.6, 0.9)
		x.shake(1.6)
	end)
	x.at(5.02, function() -- it closes over him
		U.sprite(c + UP * (SKY - 6), F.splash, ink.hue, 60, 84, 0.8, { rot = 180, bright = 2.4, hot = 0.5, full = true })
		hush(x, 0.55)
	end)
	x.at(5.1, function() -- and something much larger opens its eyes
		Fx.Flat(CFrame.new(c + UP * (SKY - 1)) * CFrame.lookAt(Vector3.zero, dir).Rotation * CFrame.Angles(pi, 0, 0), STILL.eyes, ink.core, 84, 96, 0.75, { still = true, res = 1024, bright = 2.4, hold = 0.85 })
		x.sound("roar_worm", 0.6, 0.6)
	end)
	x.at(5.56, function()
		local a, b = c - dir * 16 + UP * (SKY + 12), c
		U.line(a, b, 9, ink.hue, 0.7, { draw = 0.45, hold = 0.5 })
		U.line(a, b, 3, ink.core, 0.6, { draw = 0.45, hold = 0.5 })
	end)
	x.at(5.9, function()
		crash(x, n, c, 38, { run = "ink" })
		C.pool(c, 62, 1.9, ink, { from = 0.3, spin = 300, hold = 0.9, y = 0.7 })
	end)
	x.at(6.25, function()
		x.sound("riser", 1.4, 0.7)
	end)
	for i = 0, 5 do
		x.at(6.25 + i * 0.1, function()
			local s = sea(x.t)
			for j = 1, x.low and 3 or 6 do
				local q = polar(s, j * 1.05 + i, rnd(8, 54))
				U.sprite(q, F.splash, ink.hue, 26, 34, 0.5, { rot = 180, bright = 2.4, hot = 0.5, full = true })
				U.sprite(q, F.splash, K.BLACK, 24, 31, 0.52, { rot = 180, bright = 1, z = 1, full = true })
			end
			x.shake(0.8 + i * 0.2)
		end)
	end
	x.at(6.72, function()
		hush(x, 0.2)
	end)
	x.at(6.9, function()
		crash(x, n, c, 52, { run = "last" })
		K.pillar(c, 170, 64, ink.hue, 1.2, { core = K.BLACK })
		x.sound("blow_earth", 0.6, 0.9)
		x.sound("ult_earth", 0.8, 0.8)
	end)
	x.at(7.1, function()
		ring(x, n, c, 44, 22)
	end)
	x.at(7.28, function()
		ring(x, n, c, 66, 28, { turn = 0.4 })
	end)
	for i = 0, 6 do -- black rain, long after
		x.at(7.2 + i * 0.16, function()
			U.rising(c + UP * 46, 44, 0.3, { tex = V.streak, c1 = ink.core, c2 = ink.hue, rate = 60, size = 1.4, speed = 2, life = 1, gravity = -90, spread = 3 })
		end)
	end
	local a1, a2, a3, a4 = waking(x, g, 0.6, 1.22, 1.95)
	K.Film(x, { a1, a2, a3, a4,
		{ 1.95, 2.7, function(a) return cam(at(x, 15 - 2 * a, -8, 2.2), at(x, 2, 0, 18 + 22 * smooth(a)), 7 - 5 * a), 62 + 10 * a end, true },
		{ 2.7, 4.15, function(a) return cam(at(x, -30 - 4 * a, 26 - 8 * a, 4 + 5 * a), c + UP * (30 + 5 * a), -6 + 8 * a), 84 end },
		{ 4.15, 4.57, function(a) return cam(at(x, 17, -8, 2.4), at(x, 0, 0, 9 - 2 * a), 6), 56 end },
		{ 4.57, 5.1, function() return cam(at(x, 20, 12, 1.6), g.where(x.t) + UP * 8, -8), 74 end },
		{ 5.1, 5.72, function(a) return cam(c - dir * 7 + UP * 3, c + UP * SKY, 10 * a), 78 - 6 * a end, true },
		{ 5.72, 5.9, function() return cam(c + dir * 26 + x.right * 20 + UP * 2, g.where(x.t) + UP * 10, 6), 76 end },
		blow(x, c, 5.9, 6.25, 44, { side = -1 }),
		{ 6.25, 6.9, function(a) return cam(c + dir * 46 + x.right * 30 + UP * 3, sea(x.t):Lerp(c + UP * 12, 0.55), -7 + 4 * a), 86 end },
		blow(x, c, 6.9, 9, 62, { high = 0.4, fov = 72 }) })
end

return F5
