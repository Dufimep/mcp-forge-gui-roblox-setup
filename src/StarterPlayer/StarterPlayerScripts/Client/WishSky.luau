-- StarterPlayer.StarterPlayerScripts.Client.WishSky (ModuleScript)
-- The way to a prize: over the night sea into the whirlpool, through the throat of clouds behind a comet that takes the
-- colour of what is coming, and the still moment after it, when only a line of light counts the stars.
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local Epic = require(script.Parent.Epic)
local Sound = require(script.Parent.Sound)
local W = require(script.Parent.WishKit)
local new = K.new
local V, F, STILL, WHITE, UP, rnd, smooth, span = U.V, U.F, U.STILL, U.WHITE, U.UP, U.rnd, U.smooth, U.span
local rgb = Color3.fromRGB
local u2, MID = UDim2.new, Vector2.new(0.5, 0.5)
local panel, solid, sound, flash, shoot, wait, bezier, PIC = W.panel, W.solid, W.sound, W.flash, W.shoot, W.wait, W.bezier, W.PIC
local TONE, UPRIGHT = W.TONE, W.UPRIGHT

local Sky = {}
local SEA = W.HOME
local THROAT = W.HOME + Vector3.new(0, 1500, 0)

-- 1. The sea ------------------------------------------------------------------------------------------------------------
local function buildSea(s)
	local b = s.banner
	local tone, dark = b.c, b.c2
	local gold = b.sky == "sky_gold"
	for i = -1, 1 do
		-- the picture runs on from one wall to the next
		panel(s, CFrame.new(SEA) * CFrame.Angles(0, -i * math.pi / 3, 0) * CFrame.new(0, 300, -560) * UPRIGHT, 647, 1100, STILL[b.sky], WHITE, 0, 1.05)
	end
	-- the far shore, its feet in the water
	local wash = WHITE:Lerp(tone, gold and 0.35 or 0.12)
	panel(s, CFrame.new(SEA + Vector3.new(0, 214, -430)) * UPRIGHT, 1160, 580, PIC.isles, wash, 0, 1.5)
	panel(s, CFrame.new(SEA + Vector3.new(0, 24, -420)) * UPRIGHT, 1700, 190, V.glow, dark:Lerp(tone, 0.45), 0.35, 1.2)
	panel(s, CFrame.new(SEA + Vector3.new(0, 282, -426)) * UPRIGHT, 420, 420, V.glow, gold and rgb(255, 190, 120) or rgb(190, 210, 255), 0.55, 1.3)
	-- the water, and the foam that goes round on it
	local k, ky = 7, 4.6
	local deep = rgb(7, 15, 40):Lerp(dark, 0.12)
	local water, at = W.piece(s, "pool", k, ky, deep)
	-- and on to where the sky begins
	for i = 0, 3 do
		local side = CFrame.Angles(0, i * math.pi / 2, 0)
		solid(s, "block", Vector3.new(i % 2 == 0 and 2000 or 460, 4, 770), CFrame.new(SEA - UP * 2.6) * side * CFrame.new(0, 0, -615), deep)
	end
	-- swell and spray, wheel over wheel, each one deeper and faster: that is what makes it a whirlpool
	local sea = rgb(84, 128, 214):Lerp(tone, 0.22)
	for i, q in ipairs({ { PIC.ring_a, 700, 2.5, 0.75, 26 }, { PIC.ring_c, 440, 1.2, 1.05, 46 }, { PIC.ring_b, 330, -3, 1.2, 70 }, { PIC.ring_a, 236, -14, 1.35, 105 }, { PIC.ring_c, 170, -28, 1.5, 150 }, { PIC.tunnel, 170, -50, 1.6, 190 } }) do
		if not (s.low and (i == 2 or i == 4)) then
			local im = panel(s, CFrame.new(SEA + UP * q[3]), q[2], q[2], q[1], sea:Lerp(WHITE, i * 0.05), i == 1 and 0.25 or 0.05, q[4])
			table.insert(s.spins, { im, q[5] })
		end
	end
	-- the road of light the moon lays on the water
	panel(s, CFrame.new(SEA + Vector3.new(0, 3, -270)), 190, 330, V.glow, gold and rgb(255, 190, 120) or rgb(180, 206, 255), 0.35, 1.1)
	local f1, at1 = W.piece(s, "foam1", k, ky, rgb(120, 170, 235):Lerp(tone, 0.12), Enum.Material.Neon)
	local f2, at2 = W.piece(s, "foam2", k, ky, rgb(90, 140, 220):Lerp(tone, 0.12), Enum.Material.Neon)
	f1.Transparency, f2.Transparency = 0.5, 0.7
	local base = CFrame.new(SEA)
	local eye = panel(s, CFrame.new(SEA - UP * 60), 110, 110, V.glow, tone:Lerp(WHITE, 0.3), 0.1, 2)
	table.insert(s.spins, { eye, 200 })
	local t, turn = 0, 0
	s.step = function(dt)
		t += dt
		turn += dt * (0.55 + 1.5 * t)
		water.CFrame = base * CFrame.Angles(0, -turn * 0.5, 0) * at
		f1.CFrame = base * CFrame.Angles(0, -turn, 0) * at1
		f2.CFrame = base * CFrame.Angles(0, -turn * 0.66, 0) * at2
	end
	s.step(0)
end

-- water rushing past the eyes: curtains of it on the glass, from the upper right to the lower left
local function rush(s, color, seconds, n)
	local layer = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 30, Parent = s.layer })
	local list = {}
	for i = 1, s.low and math.ceil(n / 2) or n do
		local im = new("ImageLabel", { BackgroundTransparency = 1, Image = PIC.curtain, ImageColor3 = i % 2 == 0 and WHITE or color:Lerp(WHITE, 0.6), Size = UDim2.fromScale(rnd(0.7, 1.3), rnd(2, 3)), AnchorPoint = MID, Rotation = 38 + rnd(-6, 6), Parent = layer })
		list[i] = { im = im, x = (i - 0.5) / n * 1.3 - 0.15, v = rnd(2.6, 4), k = rnd(-1.9, -0.7) }
	end
	Fx.Run(seconds, function(a)
		for _, q in ipairs(list) do
			local y = q.k + q.v * a
			q.im.Position = UDim2.fromScale(q.x - (y - 0.5) * 0.45, y)
			q.im.ImageTransparency = 1 - math.sin(math.clamp(a, 0, 1) * math.pi) ^ 0.5
		end
	end, function()
		layer:Destroy()
	end)
end

function Sky.Sea(s)
	W.stage(s, "sea")
	buildSea(s)
	local T = 1.85
	sound("gate_rise", 1, 0.9)
	flash(s, rgb(4, 3, 12), 1, 0.5)
	-- low over the waves, over the rim, down into it
	local A, B, C, D = SEA + Vector3.new(-62, 34, 300), SEA + Vector3.new(-34, 13, 150), SEA + Vector3.new(10, 34, 52), SEA + Vector3.new(0, -84, 0)
	local function path(a)
		a = math.clamp(a, 0, 1.2)
		local x = a < 0.62 and a / 0.62 or 1
		local p = bezier(A, B, C, x ^ 1.25)
		if a > 0.62 then
			local q = (a - 0.62) / 0.38
			p = bezier(C, SEA + Vector3.new(12, 38, 18), D, q ^ 1.35)
		end
		return p
	end
	shoot(s, function(t)
		local a = math.min(1, t / T)
		local eye = path(a)
		local far, down = SEA + Vector3.new(0, 74 - 30 * a, -300), SEA + Vector3.new(0, -170, -6)
		local k = smooth(span(a, 0.42, 0.82))
		local cf = CFrame.lookAt(eye, far:Lerp(SEA + Vector3.new(0, -10, -20), smooth(span(a, 0.2, 0.55))):Lerp(down, k))
		return cf * CFrame.Angles(0, 0, -0.10 + 0.24 * smooth(a) + 1.5 * span(a, 0.66, 1) ^ 2), 62 + 10 * a + 34 * span(a, 0.6, 1) ^ 2
	end)
	-- whoever draws leaps ahead and dives first
	local one = W.double(s)
	if one then
		local tr = U.trail(WHITE, s.banner.c, 0.7, 0.16)
		Fx.Run(T, function(a)
			if not one.Parent then
				return
			end
			local b = math.min(1.1, a + 0.13 + 0.03 * a)
			local p, q = path(b), path(b + 0.02)
			local side = Vector3.new(5 - 9 * a, 1.5 + 3 * math.sin(a * 5), 0)
			local cf = CFrame.lookAt(p + side, q + side + Vector3.new(0, 0.01, 0))
			one:PivotTo(cf * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, a * 5, 0))
			tr.move(p + side)
		end, tr.kill)
	end
	Fx.After(T * 0.5, function()
		if s.stage == "sea" then
			sound("blow_wind", 0.8, 0.8)
			U.gather(SEA - UP * 20, 60, T * 0.5, { c1 = WHITE, c2 = s.banner.c, rate = s.low and 20 or 60 })
		end
	end)
	Fx.After(T * 0.74, function()
		if s.stage == "sea" then
			Epic.Lines(WHITE, 0.6, 0.9)
		end
	end)
	Fx.After(T * 0.86, function()
		if s.stage == "sea" and not s.skipped then
			rush(s, s.banner.c, 0.95, 12)
			sound("blow_water", 1, 1)
		end
	end)
	local on = wait(s, T * 0.93)
	if on then
		flash(s, rgb(226, 240, 255), 1, 0.6)
		Fx.Shake(2)
	end
	return on
end

-- 2. The throat of clouds ---------------------------------------------------------------------------------------------------
-- Rings of cloud, one behind the other; the eye flies through them and the last one passed becomes the furthest.
local NIGHT = rgb(116, 134, 206)
function Sky.Throat(s)
	if not W.stage(s, "throat") then
		return s.throat
	end
	local n = s.low and 6 or 9
	local gap = s.low and 46 or 32
	local deep = n * gap
	local th = { v = 60, z = 0, rings = {}, tone = NIGHT, tone2 = NIGHT, glow = 0.62, reach = 1e4, x = 0, y = 0, roll = 0, t = 0 }
	s.throat = th
	local kinds = { PIC.ring_a, PIC.ring_b, PIC.ring_c }
	-- the far end is always as far away
	th.back, th.backP, th.backG = panel(s, CFrame.new(THROAT), 430, 430, PIC.tunnel, NIGHT, 0, 0.6)
	th.heart, th.heartP, th.heartG = panel(s, CFrame.new(THROAT), 130, 130, V.glow, NIGHT, 0.6, 1.2)
	for i = 1, n do
		local im, p, g = panel(s, CFrame.new(THROAT), 236, 236, kinds[i % 3 + 1], NIGHT, 0, 0.7)
		im.Rotation = i * 77
		th.rings[i] = { im = im, p = p, g = g, z = -i * gap, spin = 9 + i * 5 % 13, k = i }
	end
	local walls = W.walls(s, CFrame.new(THROAT), Vector3.new(124, 124, deep / 2 + 40), rgb(5, 4, 14))
	-- colours the clouds near `at` studs before the eye first, then all of them
	function th.dye(tone, tone2, glow)
		th.was, th.was2, th.wasGlow = th.tone, th.tone2, th.glow
		th.tone, th.tone2, th.glow, th.reach = tone, tone2 or tone, glow, 0
	end
	s.step = function(dt)
		th.t += dt
		th.z -= th.v * dt
		th.reach += dt * 520
		local eye = THROAT + Vector3.new(0, 0, th.z)
		local function hue(d, even)
			local k = th.was and math.clamp((th.reach - math.abs(d - 46)) / 60, 0, 1) or 1
			local c = even and th.tone2 or th.tone
			if k < 1 then
				c = (even and th.was2 or th.was):Lerp(c, k)
			end
			return c, (th.wasGlow or th.glow) + (th.glow - (th.wasGlow or th.glow)) * k
		end
		for _, r in ipairs(th.rings) do
			local d = th.z - r.z -- how far before the eye
			if d < 3 then
				r.z -= deep
				r.k += 1
				r.im.Image = kinds[(r.k * 7 + r.spin) % 3 + 1]
				r.im.Rotation = rnd(0, 360)
				d += deep
			end
			r.im.Rotation += r.spin * dt * (1 + th.v / 90)
			local sway = d / deep
			local bend = Vector3.new(math.sin(th.t * 0.7) * 26 * sway * sway, math.cos(th.t * 0.55) * 18 * sway * sway, 0)
			r.p.CFrame = CFrame.new(THROAT + bend + Vector3.new(0, 0, r.z)) * UPRIGHT
			local c, glow = hue(d, r.k % 2 == 0)
			r.im.ImageColor3 = c
			-- the light sits at the far end: the nearest ones are dark against it
			r.g.Brightness = glow * (0.62 + 0.75 * sway)
			r.im.ImageTransparency = math.clamp(math.max(1 - (d - 3) / 24, (d - deep + 26) / 26), 0, 1)
		end
		local bend = Vector3.new(math.sin(th.t * 0.7) * 26, math.cos(th.t * 0.55) * 18, 0)
		local c, glow = hue(deep, false)
		walls(CFrame.new(eye + Vector3.new(0, 0, -deep / 2)))
		th.backP.CFrame = CFrame.new(eye + bend + Vector3.new(0, 0, -deep - 14)) * UPRIGHT
		th.back.ImageColor3, th.backG.Brightness = c, glow * 1.15
		th.back.Rotation += dt * (8 + th.v * 0.10)
		th.heartP.CFrame = CFrame.new(eye + bend + Vector3.new(0, 0, -deep - 12)) * UPRIGHT
		th.heart.ImageColor3 = c:Lerp(WHITE, 0.35)
		th.eye, th.bend = eye, bend
	end
	s.step(0)
	return th
end

-- a picture that flies along with the eye, d studs before it, growing from w0 to w1
local function along(s, th, d, image, color, w0, w1, life, o)
	o = o or {}
	local im, p, g = panel(s, CFrame.new(THROAT), w1, w1, image, color, o.alpha or 0, o.bright or 1.8)
	local at = o.at
	Fx.Run(life, function(a)
		local e = 1 - (1 - a) ^ 3
		local w = w0 + (w1 - w0) * e
		local off = at and at() or Vector3.new(0, 0, -d)
		p.CFrame = CFrame.new(th.eye + off + Vector3.new(0, 0, o.lift or 0)) * UPRIGHT
		im.Size = UDim2.fromScale(w / w1, w / w1)
		im.Rotation = (o.rot or 0) + (o.spin or 0) * a
		im.ImageTransparency = (o.alpha or 0) + (1 - (o.alpha or 0)) * math.clamp((a - (o.hold or 0.35)) / (1 - (o.hold or 0.35)), 0, 1)
		if o.film then
			local cell = math.min(15, math.floor(a * 16))
			im.ImageRectSize, im.ImageRectOffset = Vector2.new(256, 256), Vector2.new(cell % 4 * 256, math.floor(cell / 4) * 256)
		end
	end, function()
		p:Destroy()
	end)
end

function Sky.Comet(s, results, best)
	local th = Sky.Throat(s)
	local n = #results
	th.v = 230
	sound("wish_star", 1, 0.9)
	-- when the light turns, and into what
	local turns, T = { { 0.95, 1 } }, 2.0
	if best >= 2 then
		table.insert(turns, { 1.75, 2 })
		T = 2.8
	end
	if best >= 3 then
		table.insert(turns, { 2.6, 3 })
		T = 3.9
	end
	if best >= 4 then
		table.insert(turns, { 4.55, 4 })
		T = 6.3
	end
	local now, tone = 0, WHITE
	local t, over = 0, false
	-- where the comet is, seen from the eye: it swings in from below, circles, and at the end runs away into the light
	local function off(q)
		local a = q * 1.5
		local r = 15 * math.max(0.25, 1 - q / T * 0.8)
		local gone = span(q, T - 0.42, T) ^ 2
		local d = 50 + 10 * math.sin(q * 1.3) + 210 * gone
		local base = Vector3.new(-math.cos(a) * r * 1.35, -5 - math.sin(a + 0.4) * r * 0.6 + 6 * math.min(1, q), 0)
		return base:Lerp(th.bend * 0.85, gone) + Vector3.new(0, 0, -d)
	end
	local function head()
		return th.eye + off(t)
	end
	local core, threads
	local function wear(w)
		if core then
			core.kill()
			for _, x in ipairs(threads) do
				x.tr.kill()
			end
		end
		core = U.trail(WHITE, tone, 3.2 + now * 1.1, 0.42)
		threads = {}
		for i = 1, s.low and 3 or 5 do
			threads[i] = { tr = U.trail(WHITE, tone, 0.34 + now * 0.05, 0.62), k = i * 1.2566, r = 1.6 + i * 0.75, w = (i % 2 == 0 and -1 or 1) * (4 + i * 0.9) }
		end
	end
	wear()
	-- lights that go with it, one for every further draw
	local mates = {}
	for i = 1, math.min(n - 1, s.low and 5 or 9) do
		mates[i] = { tr = U.trail(WHITE, NIGHT, 0.55, 0.75), a = i * 2.4, r = 17 + i * 4 % 15, d = 58 + i * 13 % 46, w = 0.9 + i * 3 % 5 * 0.22, at = 0.15 + i * 0.07, k = W.rank(results[i]) }
	end
	local star, _, starG = nil, nil, nil
	do
		local im, p, g = panel(s, CFrame.new(THROAT), 1, 1, V.gleam, WHITE, 0, 2.6)
		star, starG = { im = im, p = p }, g
		g.CanvasSize = Vector2.new(256, 256)
	end
	local halo, haloP = panel(s, CFrame.new(THROAT), 1, 1, V.glow, WHITE, 0.15, 1.8)
	local base = s.step
	s.step = function(dt)
		base(dt)
		if over then
			return
		end
		t += dt
		local p = head()
		core.move(p)
		for _, x in ipairs(threads) do
			local a = x.k + t * x.w
			local r = x.r * (0.7 + 0.5 * math.sin(t * 3 + x.k)) * (1 + now * 0.12)
			x.tr.move(p + Vector3.new(math.cos(a) * r, math.sin(a) * r, 0.5))
		end
		for _, m in ipairs(mates) do
			if t > m.at then
				local a = m.a + t * m.w
				local gone = span(t, T - 0.4, T) ^ 2
				local q = Vector3.new(math.cos(a) * m.r * 1.3, math.sin(a) * m.r * 0.85, 0) * (1 - 0.85 * gone) + th.bend * 0.85 * gone
				m.tr.move(th.eye + q + Vector3.new(0, 0, -m.d - 24 * math.sin(t * 0.8 + m.a) - 200 * gone))
			end
		end
		local size = (9 + now * 3.2) * (1 + 0.16 * math.sin(t * 31))
		star.p.Size, haloP.Size = Vector3.new(size * 1.5, 0.05, size * 1.5), Vector3.new(size * 2.6, 0.05, size * 2.6)
		star.p.CFrame, haloP.CFrame = CFrame.new(p + Vector3.new(0, 0, 1)) * UPRIGHT, CFrame.new(p + Vector3.new(0, 0, 0.6)) * UPRIGHT
		star.im.Rotation = t * 70
		halo.ImageColor3 = tone:Lerp(WHITE, 0.2)
	end
	-- the eye leans into every turn
	local lean = 0
	shoot(s, function(x)
		local p = off(t)
		lean = 0.5 - 0.42 * smooth(x / 1.1) + 0.10 * math.sin(x * 1.1)
		local rush_ = span(t, T - 0.5, T)
		local at = Vector3.new(p.X * 0.42, p.Y * 0.36 + 2, -100)
		return CFrame.lookAt(th.eye, th.eye + at) * CFrame.Angles(0, 0, lean + th.roll), 70 + 20 * (1 - smooth(x / 0.9)) + 26 * rush_
	end)
	Fx.Run(0.9, function(a)
		th.v = 230 - 160 * a
	end)

	local function ignite(k)
		now = k
		tone = TONE[k]
		star.im.ImageColor3 = tone:Lerp(WHITE, 0.6)
		if k == 4 then
			th.dye(W.BLOOD, rgb(255, 176, 54), 1.55)
		else
			th.dye(tone:Lerp(WHITE, 0.08), tone:Lerp(W.DEEP[k], 0.18), 0.95 + k * 0.2)
		end
		wear()
		local at = function()
			return off(t)
		end
		along(s, th, 0, V.glow, tone, 30, 170, 0.6, { at = at, bright = 1.9, lift = 2, hold = 0.1 })
		along(s, th, 0, F.star.id, tone:Lerp(WHITE, 0.5), 50, 92 + k * 16, 0.45, { at = at, bright = 2.6, lift = 4, film = true, hold = 0.8 })
		along(s, th, 0, V.rays, tone:Lerp(WHITE, 0.2), 40, 150 + k * 12, 0.75, { at = at, bright = 1.9, spin = 60, lift = 2, hold = 0.2 })
		-- light broken into its colours, a ring that opens round the eye
		along(s, th, 0, PIC.prism, WHITE, 14, 120 + k * 26, 0.85, { at = at, bright = 1.3 + k * 0.12, lift = 3, alpha = 0.1, hold = 0.3 })
		flash(s, tone:Lerp(WHITE, 0.45), 0.25 + k * 0.12, 0.42)
		Epic.Punch(5 + k * 3, 0.55)
		Fx.Shake(0.6 + k * 0.7)
		sound(k == 4 and "wish_crown" or k == 3 and "wish_gold" or k == 2 and "wish_violet" or "burst_out", 1, 1)
		if k >= 3 then
			sound("ult_boom", k == 4 and 0.8 or 1, 0.8)
			Epic.Lines(tone:Lerp(WHITE, 0.4), 0.7, 0.8)
		end
		local roll0 = th.roll
		local by = (k % 2 == 0 and 1 or -1) * (0.16 + 0.09 * k)
		Fx.Run(0.9, function(a)
			th.roll = roll0 + by * (1 - (1 - a) ^ 3)
		end)
		local v0 = th.v
		Fx.Run(0.5, function(a)
			th.v = v0 + (70 + k * 22 - v0) * a + 120 * math.sin(a * math.pi)
		end)
		for i, m in ipairs(mates) do
			-- each of them shows what it carries, no more than the great one has shown
			if m.k <= k and m.k ~= m.shown and not (m.k == 4) then
				m.shown = m.k
				m.tr.kill()
				m.tr = U.trail(WHITE, TONE[m.k], 0.5 + m.k * 0.22, 0.8)
			end
		end
	end
	-- the poster's: gold goes out, everything stands still, two heartbeats, and the black sun rises
	local function hush()
		Sound.Duck(1.2)
		sound("wish_dark", 1, 1)
		th.dye(rgb(26, 22, 44), rgb(20, 14, 30), 0.35)
		tone = rgb(255, 90, 90)
		star.im.ImageColor3 = rgb(255, 150, 140)
		flash(s, Color3.new(0, 0, 0), 0.85, 0.7)
		W.bar(s, 0.11, 0.3)
		local v0 = th.v
		Fx.Run(0.3, function(a)
			th.v = v0 + (7 - v0) * a
		end)
		for i = 0, 1 do
			Fx.After(0.42 + i * 0.42, function()
				if s.stage == "throat" and not s.skipped then
					flash(s, W.BLOOD, 0.24, 0.3)
					Epic.Punch(-5, 0.35)
					Fx.Shake(1)
					sound("hit", 0.5, 1)
					along(s, th, 40, V.ring, W.BLOOD, 10, 190, 0.5, { bright = 1.6 })
				end
			end)
		end
	end
	local sun
	local function eclipse()
		W.bar(s, 0, 0.25)
		local im, p = panel(s, CFrame.new(THROAT), 128, 128, F.eclipse.id, rgb(255, 196, 90), 0, 2.6, true)
		sun = p
		Fx.Run(T - turns[4][1] + 0.3, function(a)
			local e = 1 - (1 - math.min(1, a * 3)) ^ 3
			p.CFrame = CFrame.new(th.eye + th.bend * 0.6 + Vector3.new(0, 0, -150 + 70 * a)) * UPRIGHT
			im.Size = UDim2.fromScale(0.3 + 0.7 * e, 0.3 + 0.7 * e)
		end)
		for i = 1, s.low and 4 or 8 do
			Fx.After(i * 0.13, function()
				if s.stage == "throat" then
					local a = rnd(0, 6.28)
					local d = Vector3.new(math.cos(a), math.sin(a), 0)
					local c = th.eye + th.bend * 0.5 + Vector3.new(0, 0, -120)
					Fx.Bolt(c + d * 16, c + d * 74 + Vector3.new(0, 0, 40), WHITE, W.BLOOD, 0.3, 2.4, 9)
				end
			end)
		end
	end
	local i = 1
	while t < T and not s.skipped do
		if i == 4 and t >= 3.35 and not s.hushed then
			s.hushed = true
			hush()
		end
		if turns[i] and t >= turns[i][1] then
			ignite(turns[i][2])
			if turns[i][2] == 4 then
				eclipse()
			end
			i += 1
		end
		if t > T - 0.5 then
			th.v = 90 + 500 * span(t, T - 0.5, T)
			if not s.fled then
				s.fled = true
				sound("gate_rise", 1.5, 0.7)
				Epic.Lines(WHITE, 0.6, 1)
			end
		end
		task.wait()
	end
	over = true
	core.kill()
	for _, x in ipairs(threads) do
		x.tr.kill()
	end
	for _, m in ipairs(mates) do
		m.tr.kill()
	end
	star.p:Destroy()
	haloP:Destroy()
	if sun then
		-- it goes with the white that ends this scene
		task.delay(s.skipped and 0 or 0.2, sun.Destroy, sun)
	end
	W.bar(s, 0, 0.1)
	if s.skipped then
		return false
	end
	-- a star of four points fills everything, then nothing but white
	along(s, th, 60, V.gleam, WHITE, 20, 420, 0.5, { bright = 3, hold = 0.7 })
	along(s, th, 62, V.beam, tone:Lerp(WHITE, 0.6), 40, 400, 0.5, { bright = 2, hold = 0.6, rot = 90 })
	sound("ult_boom", 1.1, 0.9)
	Fx.Shake(1 + best)
	K.tween(s.flash, 0.02, { BackgroundTransparency = 1 })
	s.flash.BackgroundColor3 = best == 4 and rgb(255, 236, 214) or tone:Lerp(WHITE, 0.78)
	task.wait(0.1)
	K.tween(s.flash, 0.16, { BackgroundTransparency = 0 })
	wait(s, 0.26)
	return not s.skipped
end

-- 3. The line -----------------------------------------------------------------------------------------------------------------
-- Black. A thread of light draws itself, sounds once like a string, and the stars stand on it one after the other.
function Sky.Line(s, k)
	local tone = k == 4 and rgb(255, 196, 84) or TONE[k]:Lerp(rgb(255, 236, 190), 0.35)
	local w = W.words(s)
	local page = new("Frame", { Name = "Line", BackgroundColor3 = rgb(3, 3, 7), Size = u2(1, 400, 1, 300), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = MID, Parent = w })
	s.flash.BackgroundTransparency = 1
	local function glow(x, y, alpha)
		local g = K.icon(page, V.glow, UDim2.fromOffset(1100, 900), UDim2.fromScale(x, y), MID)
		g.ImageColor3, g.ImageTransparency = tone:Lerp(rgb(120, 70, 20), 0.5), alpha
		return g
	end
	local g1, g2 = glow(0.18, 0.2, 1), glow(0.82, 0.86, 1)
	K.tween(g1, 0.8, { ImageTransparency = 0.72 })
	K.tween(g2, 1.2, { ImageTransparency = 0.8 })
	-- glass, slowly turning in the dark
	local bits = {}
	for i = 1, s.low and 3 or 6 do
		local im = W.shard(page, 60 + i * 26 % 90, UDim2.fromScale(0.36 + i * 0.17 % 0.36, 0.2 + i * 0.29 % 0.6), i * 3)
		im.ImageTransparency = 1
		bits[i] = { im = im, y = im.Position.Y.Scale, x = im.Position.X.Scale, px = im.Size.X.Offset, k = i }
	end
	local middle = UDim2.fromScale(0.5, 0.5)
	local dial = K.icon(page, PIC.dial, UDim2.fromOffset(60, 60), middle, MID)
	dial.ImageTransparency = 1
	local wave = new("ImageLabel", { BackgroundTransparency = 1, Image = PIC.wave, ImageColor3 = tone, Size = UDim2.fromOffset(860, 8), Position = middle, AnchorPoint = MID, ZIndex = 3, Parent = page })
	local show = new("UIGradient", { Parent = wave })
	local function reveal(a)
		local e = math.clamp(a, 0.02, 1) * 0.485
		show.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5 - e, 1), NumberSequenceKeypoint.new(0.5 - e * 0.8, 0), NumberSequenceKeypoint.new(0.5 + e * 0.8, 0), NumberSequenceKeypoint.new(0.5 + e, 1), NumberSequenceKeypoint.new(1, 1) })
	end
	reveal(0)
	local n = W.STARS[k]
	local stars = {}
	for i = 1, n do
		local at = u2(0.5, (i - (n + 1) / 2) * 124, 0.5, 0)
		local f = K.icon(page, V.gleam, UDim2.fromOffset(150, 150), at, MID)
		f.ImageColor3, f.ImageTransparency, f.ZIndex = tone:Lerp(WHITE, 0.4), 1, 4
		local c = K.icon(page, V.star, UDim2.fromOffset(46, 46), at, MID)
		c.ImageColor3, c.ImageTransparency, c.ZIndex = tone:Lerp(WHITE, 0.55), 1, 5
		stars[i] = { f = f, c = c }
	end
	local T = 1.55 + n * 0.09 + (k == 4 and 0.55 or 0)
	local t, struck, lit, burst = 0, false, 0, 0
	sound("wish_gather", 1.5, 0.6)
	Fx.Run(T, function(a)
		t = a * T
		if not page.Parent then
			return
		end
		reveal(t / 0.45)
		-- the line swells into its shape, trembles, and at the end falls flat again
		local open = U.back(span(t, 0.18, 0.62))
		local shut = span(t, T - 0.2, T)
		local beat = k == 4 and lit == n and math.sin((t - 1.4) * 16) * 0.22 or 0
		wave.Size = UDim2.fromOffset(860 + 1500 * shut ^ 2, math.max(2, 268 * open * (1 + 0.06 * math.sin(t * 44) + beat) * (1 - shut)))
		for _, b in ipairs(bits) do
			b.im.ImageTransparency = 1 - 0.75 * math.sin(math.clamp(t / T, 0, 1) * math.pi)
			b.im.Rotation = b.k * 50 + t * (14 + b.k * 5)
			b.im.Position = UDim2.fromScale(b.x, b.y + t * 0.035 * (1 + b.k % 3))
			b.im.Size = UDim2.fromOffset(b.px * (0.35 + 0.65 * math.abs(math.cos(t * 1.4 + b.k))), b.px)
		end
		if t > 0.66 and not struck then
			-- the string is struck
			struck = true
			sound(k >= 3 and "gate_legend" or "unlock", k == 4 and 0.9 or 1.05, 0.9)
			Fx.Shake(0.5)
			local star = K.icon(page, V.gleam, UDim2.fromOffset(120, 120), middle, MID)
			star.ZIndex = 6
			K.tween(star, 0.42, { Size = UDim2.fromOffset(620, 620), ImageTransparency = 1, Rotation = 24 })
			local core = K.icon(page, V.glow, UDim2.fromOffset(420, 420), middle, MID)
			core.ZIndex = 6
			K.tween(core, 0.4, { Size = UDim2.fromOffset(90, 90), ImageTransparency = 1 })
			local blade = new("ImageLabel", { BackgroundTransparency = 1, Image = V.glow, Size = UDim2.fromOffset(2600, 26), Position = middle, AnchorPoint = MID, ZIndex = 6, Parent = page })
			K.tween(blade, 0.5, { Size = UDim2.fromOffset(2600, 2), ImageTransparency = 1 })
			for i = 1, 2 do
				local ring = K.icon(page, i == 1 and PIC.prism or V.ring, UDim2.fromOffset(120, 120), middle, MID)
				ring.ImageColor3, ring.ImageTransparency = i == 1 and WHITE or tone:Lerp(WHITE, 0.5), i == 1 and 0.35 or 0
				K.tween(ring, i == 1 and 0.9 or 0.6, { Size = UDim2.fromOffset(1500, 1500), ImageTransparency = 1 })
			end
			dial.ImageColor3, dial.ImageTransparency = tone:Lerp(WHITE, 0.5), 0.1
			K.tween(dial, 0.7, { Size = UDim2.fromOffset(470, 470), Rotation = 60 })
			task.delay(0.35, function()
				if dial.Parent then
					K.tween(dial, 0.6, { ImageTransparency = 1, Rotation = 120 })
				end
			end)
		end
		while lit < n and t > 0.86 + lit * 0.09 do
			lit += 1
			local x = stars[lit]
			x.f.ImageTransparency, x.c.ImageTransparency = 0, 0
			x.f.Size, x.c.Size = UDim2.fromOffset(420, 420), UDim2.fromOffset(170, 170)
			K.tween(x.f, 0.5, { Size = UDim2.fromOffset(210, 210), ImageTransparency = 0.25 })
			K.tween(x.c, 0.3, { Size = UDim2.fromOffset(88, 88) }, Enum.EasingStyle.Back)
			sound("click", 0.95 + lit * 0.1, 0.8)
		end
		if k == 4 and lit == n and t > 1.62 and burst == 0 then
			burst = 1
			-- not gold after all
			sound("wish_dark", 1.2, 0.9)
			Fx.Shake(1.2)
			for _, x in ipairs(stars) do
				K.tween(x.c, 0.25, { ImageColor3 = rgb(255, 120, 110) })
				K.tween(x.f, 0.25, { ImageColor3 = W.BLOOD })
			end
			K.tween(wave, 0.25, { ImageColor3 = W.BLOOD:Lerp(WHITE, 0.15) })
			for _, g in ipairs({ g1, g2 }) do
				K.tween(g, 0.3, { ImageColor3 = W.BLOOD, ImageTransparency = 0.55 })
			end
		end
		if shut > 0 then
			for i, x in ipairs(stars) do
				x.c.Position = u2(0.5, (i - (n + 1) / 2) * 124 * (1 - shut), 0.5, 0)
				x.f.Position = x.c.Position
				x.c.ImageTransparency = shut ^ 3
			end
		end
	end)
	local on = wait(s, T)
	page:Destroy()
	return on
end

return Sky
