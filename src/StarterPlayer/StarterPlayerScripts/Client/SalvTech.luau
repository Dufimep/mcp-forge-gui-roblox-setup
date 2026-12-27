-- StarterPlayer.StarterPlayerScripts.Client.SalvTech (ModuleScript)
-- The techniques of Forgotten Salvation: Time Break, The Rain of Eclipse, Leap of Faith, Stolen Second; and what the first
-- three become in Time Over: Reality Break, The Eclipse Over Us, Leap Into Ourselves. The same in all five forms, only
-- wider. Timed to the hits in Shared.Salvation; played by Tech like any other. Seconds count from the end of the charge.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local S = require(script.Parent.SalvKit)
local V, F, STILL, UP, WHITE, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.UP, U.WHITE, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local WIDE = { 1, 1.12, 1.26, 1.42, 1.62 }

local function upright(p, dir) -- its face towards whoever stands before it, looking along dir
	return CFrame.lookAt(p, p - dir)
end
local function across(p, tex, color, from, to, life, dir, o)
	o = o or {}
	Fx.Flat(CFrame.lookAt(p, p + dir) * CFrame.Angles(pi / 2, 0, 0), tex, color, from, to, life, { still = o.still ~= false, res = o.res or 512, bright = o.bright or 2.3, hold = o.hold, travel = o.travel, alpha = o.alpha, spin = o.spin, linear = o.linear })
end
-- the halo of a clock he stands before, following him wherever he goes (he may be up in the air). It hangs on the far side
-- of him: whoever plays him looks over his shoulder, and sees him dark against it
local function halo(x, height, life, up, o)
	o = o or {}
	local root = x.char:FindFirstChild("UpperTorso") or x.char:FindFirstChild("Torso") or x.hrp
	return S.clock(height, life, function()
		local p = root.Parent and root.Position or x.hrp.Position
		return CFrame.lookAt(p, p - x.dir) * CFrame.new(0, up or 1, o.back or 5)
	end, o)
end

local T = {}

-- Time Break -----------------------------------------------------------------------------------------------------------------
T.sv_break = {
	charge = function(x)
		local ink = S.of(x)
		local c = x.tech.charge
		-- the hand runs, faster and faster, and stops dead
		local far = x.ahead(13 + 21 * x.w, 13 * x.w)
		S.clock(30 * x.w, c + 2.3, function()
			return upright(far, x.dir)
		end, { appear = c * 0.8, hours = function(t)
			local k = span(t, 0, c)
			return k * k * 2.4 + (t > c + 1.78 and Fx.Out(span(t, c + 1.78, c + 1.95)) * 0.5 or 0)
		end })
		U.gather(x.hrp.Position + UP * 0.4 - x.right * 1.4, 7, c * 0.8, { c1 = ink.core, c2 = ink.hue, rate = x.low and 18 or 40, width = 0.1 })
		for i = 0, 2 do
			x.at(-c + i * c * 0.32, function()
				x.sound("sv_tick", 1 + i * 0.12, 0.7)
			end)
		end
	end,
	main = function(x)
		local ink = S.of(x)
		local r = 19 * x.w
		local c = x.ahead(13, 0)
		local stop = 1.74
		x.at(0.03, function()
			K.ink(x, S.Tick(ink.hue), c + UP * 4, { r = r })
			S.Still(x, stop, { sat = -0.8, contrast = 0.3, dim = 0.3 })
			x.sound("sv_stop", 1, 0.9)
			-- the line he went along
			local a = x.origin + UP * 2.4
			U.line(a - x.dir * 2, a + x.dir * 30, 0.5, ink.hue, 0.5, { draw = 0.12, hold = 0.5 })
			for i = 1, x.low and 2 or 4 do
				U.ghost(x.char, ink.hue, 0.5, x.hrp.CFrame + x.dir * i * 5.4, { t0 = 0.35 + i * 0.1, body = true })
			end
			across(a + x.dir * 5, STILL.shock, ink.core, 3, 13, 0.34, x.dir)
			S.dial(c, r, stop + 0.1, ink, { from = 0.2, spin = 0 })
			U.sphere(c + UP * 4, 4, r * 2, 0.4, ink.core, { t0 = 0.4 })
			x.shake(0.6)
		end)
		-- a thousand cuts, and none of them has happened yet
		for i = 0, 12 do
			local t = 0.35 + i * 0.075
			x.at(t, function()
				local left = stop - t + 0.06
				S.lines(c + UP * 5, r * 0.92, x.low and 1 or 3, left, ink, { w = 0.13 + (i % 4) * 0.05 })
				if i % 2 == 0 then
					local p = c + Vector3.new(rnd(-1, 1), rnd(0.2, 0.9), rnd(-1, 1)) * r * 0.5
					Fx.Flat(CFrame.new(p) * CFrame.Angles(rnd(-0.6, 0.6), rnd(0, 6), rnd(-1.4, 1.4)), F.crescent, i % 4 == 0 and ink.hue or WHITE, r * 0.8, r * 1.15, 0.24, { spin = -110, travel = 2, bright = 2.6, res = 512 })
				end
				x.sound("sv_cuts", 0.92 + (i % 5) * 0.06, 0.5)
				x.shake(0.18)
			end)
		end
		-- a breath of nothing
		x.at(1.5, function()
			K.glint(x.over(1.4) + x.dir, 7, ink.core, 0.26)
		end)
		-- click
		x.at(1.76, function()
			x.sound("sv_click", 1, 1)
			K.ink(x, S.Cut(ink.hue), c + UP * 5, { r = r })
		end)
		x.at(1.78, function()
			S.lines(c + UP * 5, r, x.low and 4 or 10, 0.26, ink, { w = 0.5, hold = 0.2 })
			S.glass(upright(c + UP * r * 0.5 - x.dir * 2, x.dir), r * 1.5, 0.02, 1.5, { hue = ink.hue, appear = 0, fall = 26, fly = 1.3 })
			S.blast(x, c, r * 0.82, ink, 3)
			S.motes(c, r * 0.8, 0.7, ink, { rate = 26 })
			x.sound("sv_glass", 1, 1)
			x.sound("blow_light", 0.8, 0.7)
			K.Lines(ink.core, 0.4, 0.8)
			K.Punch(8, 0.35)
			x.shake(1.2)
		end)
	end,
}

-- The Rain of Eclipse ----------------------------------------------------------------------------------------------------------
T.sv_rain = {
	charge = function(x)
		local ink = S.of(x)
		local c, high = x.tech.charge, 46
		S.dial(x.center, 17 * x.w, c + 2.1, ink, { from = 0.2, spin = 40, alpha = 0.15 })
		-- a thread from his open hand to the sky
		x.at(-c * 0.45, function()
			local hand = x.char:FindFirstChild("LeftHand") or x.hrp
			U.line(hand.Position, x.center + UP * high, 0.3, ink.core, c * 0.45 + 0.1, { draw = 0.5, hold = 0.8 })
			K.glint(hand.Position, 6, ink.core, 0.3)
		end)
		x.at(-c * 0.6, function()
			local lean = CFrame.lookAt(Vector3.zero, x.dir).Rotation * CFrame.Angles(rad(-32), 0, 0)
			S.gears(x.center + UP * (high + 3) + x.dir * 19, 24 * x.w, 34 * x.w, c * 0.6 + 2.5, { n = 4, face = lean * CFrame.Angles(pi / 2, 0, 0) })
		end)
	end,
	main = function(x)
		local ink = S.of(x)
		local w, high = x.w, 46
		local c = x.center
		local r = 17 * w
		-- (it leans over the place: whoever stands on the ground sees it break)
		local lean = CFrame.new(c + UP * (high - 4) + x.dir * 15) * CFrame.lookAt(Vector3.zero, x.dir).Rotation * CFrame.Angles(rad(-32), 0, 0)
		local sky = lean * CFrame.Angles(pi / 2, 0, 0)
		-- the sky is glass. It gets a crack, and then there is no sky
		S.glass(sky, 62 * w, 0.5, 1.7, { hue = ink.hue, appear = 0.12, fall = 60, fly = 0.7, alpha = 0.12 })
		x.at(0.02, function()
			Fx.Flat(lean * CFrame.new(0, -1, 0) * CFrame.Angles(pi, 0, 0), STILL.starcrack, ink.core, 10 * w, 60 * w, 0.6, { still = true, res = 1024, bright = 2.6, hold = 0.8 })
			x.sound("sv_crack", 1, 0.8)
			x.shake(0.4)
		end)
		x.at(0.5, function()
			Fx.Flat(lean * CFrame.new(0, 3, 0) * CFrame.Angles(pi, 0, 0), F.vortex, ink.hue, 34 * w, 66 * w, 1.75, { spin = 200, res = 1024, bright = 2.4, hold = 0.85 })
			U.sprite(lean.Position + UP * 4, V.glow, ink.core, 50 * w, 60 * w, 1.7, { bright = 1.6, alpha = 0.35, hold = 0.8, z = -6 })
			x.sound("sv_glass", 0.85, 0.9)
			x.shake(0.8)
		end)
		-- everything it hid
		for i = 0, 11 do
			local t = 0.56 + i * 0.11
			if not x.low or i % 2 == 0 then
				x.at(math.max(0, t - 0.13), function()
					local p = polar(c, i * 2.4, r * math.sqrt((i + 0.6) / 12) * 0.95)
					S.fall(i % 3 + 1, p, (12 + (i % 4) * 1.6) * (0.7 + 0.3 * w), ink, { fall = 0.13, stay = 2.12 - t + 0.06, high = high, slant = polar(Vector3.zero, i * 1.7, 7), land = function()
						x.sound("sv_fall", 0.9 + (i % 4) * 0.07, 0.5)
						x.shake(0.3)
					end })
				end)
			end
			x.at(t - 0.02, function() -- and thin ones by the dozen
				for k = 1, x.low and 1 or 3 do
					local q = polar(c, rnd(0, 6.28), r * math.sqrt(rnd(0, 1)))
					Fx.Ray(q + UP * high * 0.9 + Vector3.new(rnd(-3, 3), 0, rnd(-3, 3)), q, 1.1, k == 1 and ink.gold or ink.hue, 0.22, { draw = 0.5, hold = 0.5, bright = 2.4 })
				end
			end)
		end
		-- the last one is as large as what it was hidden from
		x.at(1.86, function()
			U.ground(c, V.glow, ink.core, r * 0.5, r * 1.7, 0.3, { bright = 2, y = 0.5 })
			S.fall(1, c, 44 * w, ink, { fall = 0.24, stay = 0.9, high = 92, sink = 0.2, slant = Vector3.new(4, 0, 4) })
		end)
		x.at(2.1, function()
			K.ink(x, "fall", c + UP * 8, { r = r * 1.2 })
			x.shake(0.8)
		end)
		U.before(x, 2.12, "sv_nova")
		x.at(2.12, function()
			S.blast(x, c, r, ink, 3)
			for i = 0, x.low and 3 or 7 do -- those that stood there let go of their light
				local p = polar(c, i * 2.4 + 1, r * math.sqrt((i + 0.6) / 8))
				S.pillar(p, 30 * w, 5 * w, i % 3 == 0 and ink.gold or ink.hue, 0.6)
			end
			U.sprite(c + UP * r * 0.8, F.star, ink.core, r * 1.6, r * 2.8, 0.4, { bright = 2.8, z = 3 })
			x.sound("sv_nova", 1, 1)
			K.Lines(ink.core, 0.4, 0.8)
			K.Punch(9, 0.4)
			x.shake(1.4)
		end)
	end,
}

-- Leap of Faith ------------------------------------------------------------------------------------------------------------------
T.sv_leap = {
	charge = function(x)
		local ink = S.of(x)
		local c = x.tech.charge
		-- still water, for one breath
		U.ground(x.origin, V.ripple, ink.core, 4, 26, c + 0.3, { res = 512, bright = 2, y = 0.6 })
		K.glint(x.hrp.Position + UP * 2.6 + x.dir * 1.4, 9, ink.core, c)
		U.ground(x.center, V.ring, ink.gold, 40 * x.w, 18 * x.w, c + 1, { res = 512, bright = 2, hold = 0.9, y = 0.7 })
	end,
	main = function(x)
		local ink = S.of(x)
		local w = x.w
		local c = x.center
		x.at(0, function()
			across(x.origin + UP * 1, STILL.shock, ink.core, 4, 22, 0.4, UP)
			U.ground(x.origin, STILL.starcrack, ink.hue, 8, 18, 0.9, { still = true, res = 512, bright = 2.4 })
			Fx.Burst(x.origin + UP, { tex = V.smoke, c1 = ink.dust, c2 = ink.dust, emit = 0.2, bright = 1.2, size = 4, grow = 1.6, endSize = 9, count = 7, speed = 24, life = 0.7, alpha = 0.4, dir = UP, spread = 86, drag = 4 })
			S.pillar(x.origin, 34, 6, ink.hue, 0.4)
			x.sound("sv_leap", 1, 0.8)
			x.shake(0.6)
		end)
		-- he hangs up there, and everything waits for him
		x.at(0.62, function()
			local root = x.char:FindFirstChild("UpperTorso") or x.hrp
			local p = root.Position
			U.sprite(p + UP * 2, V.gleam, ink.core, 12, 34, 0.42, { bright = 2.8, z = 2, rot = 0 })
			U.sprite(p + UP * 2, V.gleam, ink.gold, 8, 22, 0.42, { bright = 2.6, z = 2.2, rot = 45 })
			U.sprite(p, V.ring, ink.hue, 26, 8, 0.32, { bright = 2.2, z = 1 })
			x.sound("sv_hang", 1, 0.6)
		end)
		x.at(0.9, function() -- the way down is a line
			local root = x.char:FindFirstChild("UpperTorso") or x.hrp
			local a = root.Position + UP * 8
			U.line(a, c, 1.6 * w, ink.hue, 0.34, { draw = 0.32, hold = 0.5 })
			U.line(a, c, 0.6 * w, WHITE, 0.3, { draw = 0.32, hold = 0.5 })
		end)
		x.at(1.0, function()
			K.ink(x, "burst", c + UP * 3, { r = 26 * w })
		end)
		x.at(1.02, function()
			local r = 20 * w
			S.blast(x, c, r * 0.9, ink, 3)
			S.fangs(c, r * 0.86, x.low and 7 or 13, r * 0.95, 1.5, ink)
			x.sound("sv_crash", 1, 1)
			K.Punch(10, 0.4)
			x.shake(1.6)
		end)
		x.at(1.2, function()
			local r = 29 * w
			U.ground(c, STILL.shock, ink.hue, r * 0.7, r * 2.2, 0.42, { still = true, res = 1024, bright = 2.4, y = 0.9 })
			S.fangs(c, r * 0.84, x.low and 6 or 12, r * 0.42, 1.25, ink, { turn = 0.25 })
			for i = 1, x.low and 4 or 8 do -- light runs out along the cracks
				local d = polar(Vector3.zero, i / 8 * pi * 2 + 0.2, 1)
				U.line(c + UP * 0.8 + d * r * 0.2, c + UP * 0.8 + d * r * 1.05, 0.7 * w, i % 2 == 0 and ink.gold or ink.hue, 0.6, { draw = 0.3, hold = 0.5 })
			end
			x.shake(0.8)
		end)
		x.at(1.42, function()
			local r = 36 * w
			U.ground(c, STILL.shock, ink.gold, r * 0.7, r * 2.1, 0.5, { still = true, res = 1024, bright = 2.4, y = 1 })
			for i = 1, x.low and 5 or 10 do
				S.pillar(polar(c, i / 10 * pi * 2, r * 0.9), 26 * w, 4.4 * w, i % 2 == 0 and ink.gold or ink.hue, 0.55)
			end
			x.sound("blow_earth", 0.9, 0.6)
			x.shake(0.7)
		end)
	end,
}

-- Stolen Second -------------------------------------------------------------------------------------------------------------------
T.sv_second = {
	charge = function(x)
		local ink = S.of(x)
		U.gather(x.hrp.Position + x.dir * 3 + UP * 1.5, 6, x.tech.charge, { c1 = ink.gold, c2 = ink.core, rate = 30, width = 0.08 })
		x.sound("sv_tick", 0.9, 0.8)
	end,
	main = function(x)
		local ink = S.of(x)
		local w = x.w
		local o = x.origin
		local clock = x.hrp.Position + x.dir * 5 + UP * 2
		-- the watch grows out of his hand; its hand goes the wrong way
		S.clock(13 * w, 1.5, function()
			return CFrame.lookAt(clock, clock - x.dir)
		end, { appear = 0.12, hours = function(t) return -Fx.Out(span(t, 0.05, 0.9)) * 2 end })
		x.at(0.05, function()
			K.ink(x, S.Tick(ink.gold), clock, { r = 28 * w })
			S.Still(x, 1.1, { tint = rgb(255, 232, 190), sat = -0.5, dim = 0.5 })
			S.dial(o, 26 * w, 1.15, ink, { from = 0.15, color = ink.gold, spin = -120 })
			U.sphere(o + UP * 3, 6, 54 * w, 0.42, ink.gold, { t0 = 0.45 })
			x.sound("sv_stop", 1.15, 0.7)
			x.shake(0.6)
		end)
		-- and what he took comes to him
		x.at(0.5, function()
			local n = x.low and 7 or 15
			for i = 1, n do
				local from = polar(o, i * 2.4, 28 * w * rnd(0.6, 1), rnd(1, 6))
				local mid = from:Lerp(o, 0.4) + polar(Vector3.zero, i * 2.4 + 1.5, 9) + UP * 5
				U.current(function(a) return (from:Lerp(mid, a)):Lerp(mid:Lerp(x.hrp.Position + UP, a), a) end, 0.5, { n = 5, lag = 0.04, size = 3.4, film = F.cut, wide = 0.4, c1 = ink.core, c2 = i % 2 == 0 and ink.gold or ink.hue })
			end
			U.ground(o, V.ripple, ink.gold, 62 * w, 12, 0.45, { res = 512, bright = 2.2, y = 0.7 })
			x.sound("sv_back", 1, 0.7)
		end)
		x.at(0.86, function()
			local p = x.hrp.Position
			U.sprite(p + UP, V.gleam, ink.gold, 6, 20, 0.34, { bright = 2.6, z = 2 })
			U.ground(o, V.ring, ink.gold, 6, 28, 0.5, { res = 512, bright = 2.2 })
			S.motes(o, 4, 0.8, ink, { rate = 34, speed = 9 })
			S.pillar(o, 24, 6, ink.gold, 0.5)
			x.shake(0.4)
		end)
	end,
}

-- Reality Break -----------------------------------------------------------------------------------------------------------------------
T.sv_reality = {
	charge = function(x)
		local ink = S.of(x)
		local c = x.tech.charge
		S.Still(x, c + 2.9, { sat = -0.9, contrast = 0.36, dim = 0.22, tint = rgb(226, 226, 255) })
		-- the great clock comes up over the edge of the world, and round it what is left of a sun
		local mid = x.origin + x.dir * (34 + 10 * x.w) + UP * 22 * (0.8 + 0.2 * x.w)
		S.clock(46 * (0.8 + 0.2 * x.w), c + 2.75, function(t)
			return upright(mid - UP * 16 * (1 - Fx.Out(span(t, 0, c))), x.dir)
		end, { appear = c * 0.9, hours = function(t)
			local at = t - c
			return 0.2 * t + (at > 0.1 and 1 or 0) + (at > 0.5 and 1 or 0) + (at > 0.9 and 1 or 0) + (at > 1.95 and 4 * Fx.Out(span(at, 1.95, 2.4)) or 0)
		end })
		U.sprite(mid + x.dir * 3, V.ring, WHITE, 40, 62, c + 2.65, { bright = 2.8, hold = 0.95, z = -6, full = true })
		U.sprite(mid + x.dir * 3, V.glow, ink.hue, 60, 92, c + 2.65, { bright = 1.8, hold = 0.9, alpha = 0.3, z = -8, full = true })
		S.dial(x.origin, 30 * x.w, c + 2.6, ink, { from = 0.3, spin = 60 })
		U.gather(x.hrp.Position + UP * 8, 16, c * 0.8, { c1 = WHITE, c2 = ink.hue, rate = x.low and 24 or 60 })
		x.sound("sv_rise", 1, 0.7)
	end,
	main = function(x)
		local ink = S.of(x)
		local w = x.w
		local o = x.origin
		local rolls = { -24, 32, 90 }
		for i, t in ipairs({ 0.1, 0.5, 0.9 }) do
			x.at(t, function()
				local r = (28 + i * 2) * w
				local p = x.ahead(12, 9)
				local face = CFrame.lookAt(p, p + x.dir) * CFrame.Angles(0, 0, rad(rolls[i]))
				-- one line from one end of everything to the other, and it stays
				local d = face.RightVector * r * 1.7
				local left = 1.95 - t + 0.04
				Fx.Ray(p - d, p + d, 2.4 * w, ink.hue, left, { draw = 0.08, hold = 0.95, bright = 2.4 })
				Fx.Ray(p - d, p + d, 0.9 * w, WHITE, left, { draw = 0.08, hold = 0.95, bright = 2.8 })
				S.arc(face * CFrame.new(0, 0, 2), r * 1.9, 0.36, ink, { spin = -90, travel = 9, echo = true })
				U.ground(o, STILL.shock, i % 2 == 0 and ink.gold or ink.core, r * 0.5, r * 2.1, 0.42, { still = true, res = 1024, bright = 2.4, y = 0.9 })
				S.lines(o + UP * 8, r * 0.9, x.low and 1 or 3, left, ink, { w = 0.18 })
				if i == 3 then
					K.ink(x, "x", p, { r = r })
				end
				x.sound("sv_slash", 1.1 - i * 0.1, 0.9)
				x.shake(0.7 + i * 0.15)
			end)
		end
		-- quiet. A hand held out, as if to say: look
		x.at(1.5, function()
			U.sphere(o + UP * 9, 60 * w, 6, 0.42, ink.core, { t0 = 0.5 })
			U.ground(o, V.ripple, WHITE, 70 * w, 10, 0.42, { res = 512, bright = 2, y = 0.8 })
		end)
		x.at(1.92, function()
			K.ink(x, S.Cut(ink.hue, -24), x.ahead(12, 8), { r = 34 * w })
			x.sound("sv_click", 0.8, 1)
		end)
		x.at(1.95, function()
			local r = 40 * w
			S.glass(upright(x.ahead(8, 13), x.dir), 58 * w, 0.02, 1.7, { hue = ink.hue, appear = 0, fall = 24, fly = 1.2 })
			S.blast(x, x.ahead(10), r * 0.62, ink, 3)
			local n = x.low and 6 or 14
			for i = 1, n do -- beams of what was behind it, every way
				local d = (polar(Vector3.zero, i / n * pi * 2, 1) + UP * rnd(0.15, 0.9)).Unit
				local from = x.ahead(10, 7)
				U.line(from, from + d * r * rnd(0.9, 1.4), rnd(0.7, 1.7) * w, i % 3 == 0 and ink.gold or ink.hue, 0.6, { draw = 0.16, hold = 0.45 })
			end
			for i = 1, x.low and 4 or 9 do
				S.pillar(polar(o, i / 9 * pi * 2 + 0.2, r * 0.75), 34 * w, 6 * w, i % 3 == 0 and ink.gold or ink.hue, 0.8)
			end
			U.ground(o, STILL.shock, ink.gold, r * 0.7, r * 2.6, 0.6, { still = true, res = 1024, bright = 2.4, y = 1.1 })
			x.sound("sv_glass", 0.7, 1)
			x.sound("sv_nova", 0.9, 0.9)
			K.Lines(WHITE, 0.5, 0.9)
			K.Punch(12, 0.5)
			x.shake(2.2)
		end)
		for i = 1, 3 do
			x.at(1.95 + i * 0.16, function()
				S.motes(polar(o, i * 2, 18 * w), 12 * w, 0.7, ink, { rate = 26, speed = 8 })
				x.shake(0.6 - i * 0.12)
			end)
		end
	end,
}

-- The Eclipse Over Us -------------------------------------------------------------------------------------------------------------------
T.sv_over = {
	charge = function(x)
		local ink = S.of(x)
		local c = x.tech.charge
		halo(x, 20 * (0.8 + 0.2 * x.w), c + 3.4, 1, { back = 7, turn = 60 })
		S.dial(x.center, 24 * x.w, c + 3, ink, { from = 0.2, spin = 70, color = ink.gold, alpha = 0.1 })
		U.gather(x.hrp.Position + UP * 9, 12, c * 0.85, { c1 = ink.gold, c2 = WHITE, rate = x.low and 20 or 46 })
	end,
	main = function(x)
		local ink = S.of(x)
		local w, high = x.w, 74
		local c = x.center
		local fire, ember = rgb(255, 168, 92), rgb(255, 214, 150)
		x.at(0.12, function() -- the string goes
			local p = x.hrp.Position + UP * 10
			U.line(p, c + UP * high, 1.1, ink.gold, 0.5, { draw = 0.3, hold = 0.5 })
			across(p + (c + UP * high - p).Unit * 5, STILL.shock, WHITE, 3, 18, 0.36, (c + UP * high - p).Unit)
			K.glint(p, 14, ink.core, 0.3)
			x.sound("sv_shot", 1, 0.9)
			x.shake(0.6)
		end)
		x.at(0.34, function() -- the sky opens like an eye
			local up = CFrame.new(c + UP * high) * CFrame.Angles(pi, 0, 0)
			local life = 3.3
			Fx.Flat(up, F.vortex, fire, 20 * w, 92 * w, life, { spin = 420, res = 1024, bright = 2.6, hold = 0.88 })
			Fx.Flat(up * CFrame.new(0, 1.4, 0), V.ring, ember, 24 * w, 100 * w, life, { res = 1024, bright = 2.6, hold = 0.9 })
			Fx.Flat(up * CFrame.new(0, -1.4, 0), F.eclipse, ink.hue, 16 * w, 62 * w, life, { res = 1024, bright = 2.4, hold = 0.9, spin = -120 })
			U.sprite(c + UP * (high + 2), V.glow, fire, 60 * w, 110 * w, life, { bright = 1.6, alpha = 0.4, hold = 0.85, z = -8, full = true })
			S.gears(c + UP * (high + 6), 40 * w, 46 * w, life, { n = 5, speed = 1.4 })
			U.sphere(c + UP * high, 10, 120 * w, 0.5, ember, { t0 = 0.5 })
			x.sound("sv_open", 1, 0.9)
			x.shake(1)
		end)
		for i = 0, 11 do
			local t = 0.62 + i * 0.17
			if not x.low or i % 2 == 0 then
				x.at(math.max(0, t - 0.4), function()
					local p = polar(c, i * 2.4 + 0.6, 22 * w * math.sqrt((i + 0.5) / 12))
					local from = p + UP * high + polar(Vector3.zero, i * 1.1, 26)
					S.meteor(x, from, p, (4 + (i % 3) * 1.7) * w, 0.4, ink, function()
						local r = (7 + (i % 3) * 1.6) * w
						S.fire(p, r, fire, ember, x.low)
						U.ground(p, STILL.shock, ember, r * 0.5, r * 2.5, 0.36, { still = true, res = 512, bright = 2.4, y = 0.8 })
						U.ground(p, F.fissure, fire, r, r * 1.6, 0.9, { bright = 2.3, res = 512 })
						Fx.Burst(p + UP, { tex = V.streak, c1 = WHITE, c2 = fire, size = r * 0.3, count = x.low and 4 or 8, speed = r * 6, life = 0.32, gravity = 0, drag = 6, dir = UP, spread = 80, bright = 2.5 })
						x.sound("sv_meteor", 0.9 + (i % 4) * 0.08, 0.6)
						x.shake(0.55)
					end)
				end)
			end
		end
		-- and what they all came from
		x.at(2.5, function()
			local from = c + UP * (high + 16) + x.dir * 62
			S.meteor(x, from, c + UP * 3 + x.dir * 4, 17 * w, 0.55, ink, function() end)
			U.ground(c, V.glow, fire, 20 * w, 74 * w, 0.6, { bright = 2, y = 0.5, fadeIn = 0.4 })
			x.sound("riser", 1.7, 0.7)
		end)
		x.at(3.03, function()
			K.ink(x, S.Nova(fire, ember), c + UP * 8, { r = 34 * w })
		end)
		U.before(x, 3.05, "sv_nova", 0.75)
		x.at(3.05, function()
			local r = 34 * w
			S.blast(x, c, r * 0.62, { hue = fire, core = rgb(255, 244, 220), gold = ink.hue, dust = rgb(150, 116, 110) }, 3)
			S.fire(c, r * 0.62, fire, ember, x.low)
			S.pillar(c, 90 * w, 11 * w, fire, 0.9)
			U.sphere(c + UP * 4, 12, 130 * w, 0.6, ember, { t0 = 0.4 })
			for k = 1, 3 do
				Fx.After(k * 0.09, function()
					U.ground(c, STILL.shock, k == 2 and ink.hue or ember, r * (0.5 + k * 0.4), r * (2 + k * 0.7), 0.55, { still = true, res = 1024, bright = 2.4, y = 0.8 + k * 0.1 })
				end)
			end
			for i = 1, x.low and 5 or 10 do
				local p = polar(c, i / 10 * pi * 2, r * 0.82)
				U.sprite(p + UP * 7 * w, F.flame, fire, 14 * w, 19 * w, 0.95, { bright = 2.5, hot = 0.7, z = i * 0.1 })
			end
			x.sound("sv_nova", 0.75, 1)
			x.sound("blow_fire", 0.7, 0.9)
			K.Lines(ember, 0.5, 0.9)
			K.Punch(12, 0.5)
			x.shake(2.4)
		end)
	end,
}

-- Leap Into Ourselves ----------------------------------------------------------------------------------------------------------------------
T.sv_ourselves = {
	charge = function(x)
		local ink = S.of(x)
		local c = x.tech.charge
		S.Still(x, c + 0.02, { sat = -0.55, dim = 0.3, contrast = 0.22, tint = rgb(196, 210, 255) })
		-- every light he ever carried
		local tip = x.origin - x.dir * 5 + x.right * 2 + UP * 1.4
		local n = x.low and 12 or 30
		for i = 1, n do
			x.at(-c + i / n * c * 0.84, function()
				local from = polar(x.origin, i * 2.4, rnd(20, 44), rnd(2, 26))
				local mid = from:Lerp(tip, 0.45) + polar(Vector3.zero, i * 2.4 + 1.6, 12) + UP * 4
				local color = i % 3 == 0 and ink.gold or i % 3 == 1 and ink.hue or ink.core
				U.current(function(a) return (from:Lerp(mid, a)):Lerp(mid:Lerp(tip, a), a) end, 0.5, { n = 6, lag = 0.035, size = 3, film = F.cut, wide = 0.35, c1 = WHITE, c2 = color })
			end)
		end
		U.ground(x.origin, V.ripple, ink.core, 46, 8, c, { res = 512, bright = 1.8, hold = 0.9, y = 0.6 })
		U.sprite(tip, V.glow, ink.core, 2, 15 * x.w, c, { bright = 2.2, hold = 0.97, z = 0.5, linear = true })
		U.sprite(tip, V.gleam, ink.gold, 2, 17 * x.w, c, { bright = 2.4, hold = 0.97, z = 1, linear = true, spin = 60 })
		S.motes(x.origin, 14, c, ink, { rate = 30, speed = 7 })
		x.sound("sv_gather", 1, 0.8)
		x.at(-0.24, function()
			K.glint(tip, 26, WHITE, 0.24)
			U.sphere(tip, 40, 4, 0.22, ink.core, { t0 = 0.4 })
			if x.mine then
				require(script.Parent.Sound).Hush(0.22)
			end
		end)
	end,
	main = function(x)
		local ink = S.of(x)
		local w = x.w
		local o, dir = x.origin, x.dir
		x.at(0.04, function()
			K.ink(x, S.Wedge(ink.hue), x.ahead(20, 6), { r = 50 * w })
		end)
		-- from the ground to the sky: the bow itself, as high as a tower, and it walks
		x.at(0.06, function()
			local cf = CFrame.lookAt(x.ahead(4, 13 * w), x.ahead(5, 13 * w)) * CFrame.Angles(0, 0, pi / 2)
			local h = 38 * w
			local far = 52 * w
			Fx.Flat(cf, F.crescent, ink.hue, h * 0.9, h * 1.4, 0.7, { travel = far, linear = true, bright = 2.7, res = 1024, hot = 0.9 })
			Fx.Flat(cf * CFrame.new(0, 0.3, 1.6), F.crescent, WHITE, h * 0.76, h * 1.24, 0.62, { travel = far, linear = true, bright = 2.8, res = 1024 })
			Fx.Flat(cf * CFrame.new(0, -0.3, -2.2), F.crescent, ink.gold, h * 1.02, h * 1.56, 0.74, { travel = far, linear = true, bright = 2.3, res = 1024, alpha = 0.15 })
			S.arc(CFrame.fromMatrix(x.ahead(6, 11), -dir, dir:Cross(UP)), 40 * w, 0.4, ink, { spin = 120, travel = 3, echo = true })
			U.line(x.ahead(2, 0.8), x.ahead(66 * w, 0.8), 1.6 * w, ink.hue, 1.3, { draw = 0.14, hold = 0.6 })
			x.sound("sv_slash", 0.7, 1)
			x.sound("sv_crash", 0.8, 0.9)
			K.Punch(12, 0.45)
			K.Lines(ink.core, 0.4, 0.9)
			x.shake(1.8)
		end)
		-- behind it the light stands up, higher and higher, like a mountain
		local n = x.low and 6 or 11
		for i = 1, n do
			x.at(0.08 + i * 0.045, function()
				local a = i / n
				local p = x.ahead((6 + 66 * a) * w)
				local h = (22 + 74 * a * a) * w
				S.pillar(p, h, (7 + 9 * a) * w, i % 3 == 0 and ink.gold or ink.hue, 1.15 - a * 0.2)
				for k = -1, 1, 2 do
					local q = p + x.right * k * (5 + 8 * a) * w
					U.sprite(q + UP * h * 0.18, F.crystal, i % 2 == 0 and ink.core or ink.hue, h * 0.3, h * 0.42, 0.9, { bright = 2.5, hot = 0.6, z = i * 0.05 })
				end
				U.ground(p, STILL.shock, ink.core, 6 * w, (16 + 14 * a) * w, 0.36, { still = true, res = 512, bright = 2.3, y = 0.9 })
				if i % 2 == 0 then
					x.sound("sv_fall", 0.7 + a * 0.3, 0.5)
				end
				x.shake(0.5)
			end)
		end
		x.at(0.42, function()
			U.ground(x.ahead(35 * w), STILL.starcrack, ink.hue, 40 * w, 78 * w, 1.4, { still = true, res = 1024, bright = 2.4, hold = 0.5 })
			x.shake(1)
		end)
		-- and on the top of it, a star
		x.at(0.7, function()
			local top = x.ahead(68 * w, 88 * w * 0.62)
			U.sprite(top, V.gleam, WHITE, 16 * w, 64 * w, 0.95, { bright = 2.8, z = 4, hold = 0.35 })
			U.sprite(top, V.gleam, ink.gold, 12 * w, 42 * w, 0.95, { bright = 2.6, z = 4.2, rot = 45, hold = 0.35 })
			U.sprite(top, V.glow, ink.core, 20 * w, 52 * w, 0.95, { bright = 2, alpha = 0.2, hold = 0.4, z = 3 })
			x.sound("sv_hang", 0.8, 0.7)
		end)
		x.at(0.85, function()
			local p = x.ahead(58 * w)
			S.blast(x, p, 24 * w, ink, 3)
			U.sphere(p + UP * 14, 10, 96 * w, 0.5, ink.core, { t0 = 0.5 })
			for i = 1, 3 do
				S.motes(x.ahead(i * 20 * w), 12 * w, 0.9, ink, { rate = 22, speed = 12 })
			end
			x.sound("sv_nova", 0.85, 0.9)
			K.Punch(10, 0.4)
			x.shake(1.8)
		end)
	end,
}

-- one entry for each form
local out = {}
for id, fn in pairs(T) do
	for i = 1, 5 do
		local function with(f)
			return function(x)
				x.w = WIDE[i]
				f(x)
			end
		end
		out[id .. i] = { charge = with(fn.charge), main = with(fn.main) }
	end
end
return out
