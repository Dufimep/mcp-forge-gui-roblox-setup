-- StarterPlayer.StarterPlayerScripts.Client.VarekhTech (ModuleScript)
-- The techniques of Varekh's five evolutions. Timed to the hits in Shared.Varekh; played by Tech like any other.
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local Impact = require(script.Parent.Impact)
local V, F, STILL, INK, WHITE, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.INK, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi, rad = math.pi, math.rad
local PALE, PINK, ROSE = rgb(150, 158, 204), rgb(255, 28, 150), rgb(255, 170, 226)
local EMBER, FLAME = rgb(255, 150, 40), rgb(255, 74, 14)
local RED, DEEP, BLUSH = rgb(255, 26, 34), rgb(150, 0, 20), rgb(255, 170, 160)
local GOLD, DAWN, DUSK = rgb(255, 184, 62), rgb(255, 232, 178), rgb(96, 70, 255)
local T = {}

local function flatRing(p, tex, color, from, to, life, dir, o)
	o = o or {}
	Fx.Flat(CFrame.lookAt(p, p + dir) * CFrame.Angles(pi / 2, 0, 0), tex, color, from, to, life, { still = true, res = 512, bright = o.bright or 2.2, hold = o.hold, travel = o.travel, alpha = o.alpha })
end
-- where the foes stand, or places where they might
local function heads(x, pos, r, n)
	local list = {}
	for _, m in ipairs(Impact.Near(pos, r, n)) do
		local root = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
		if root then
			table.insert(list, Vector3.new(root.Position.X, pos.Y, root.Position.Z))
		end
	end
	for i = #list + 1, math.min(3, n) do
		list[i] = polar(pos, i * 2.1 + 0.4, r * 0.4)
	end
	return list
end

-- 1 -----------------------------------------------------------------------------------------------------------------------
T.vk_step = {
	charge = function(x)
		K.smoke(x.hrp.Position, 3, 4, { speed = 16, spread = 90, life = 0.6 })
	end,
	main = function(x)
		local o = x.origin + UP * 3
		U.ghost(x.char, INK, 0.5, nil, { t0 = 0.05, mat = Enum.Material.SmoothPlastic })
		K.eyes(o + UP * 2.4, 4.4, WHITE, 0.62, { blink = 0.5 })
		K.smoke(o, 3.4, 5, { speed = 12, dir = x.dir, spread = 40 })
		for i = 0, 2 do
			x.at(0.06 + i * 0.12, function()
				local p = o + x.dir * (5 + i * 7.5)
				local cf = CFrame.lookAt(p, p + x.dir) * CFrame.Angles(0, 0, rad(({ 34, 146, 82 })[i + 1])) * CFrame.Angles(0.2, 0, 0)
				Fx.Flat(cf * CFrame.new(0, -0.3, 0.3), F.claw, K.BLACK, 15, 18, 0.5, { bright = 1, res = 512 })
				Fx.Flat(cf, F.claw, PALE, 13, 16, 0.36, { bright = 1.8, hot = 0.3, res = 512 })
				K.smoke(p, 2.4, 2, { speed = 10, life = 0.5 })
				U.line(p - x.dir * 5 + UP * rnd(-1, 1), p + x.dir * 5, 0.24, PALE, 0.2, { draw = 0.2 })
				x.shake(0.3)
			end)
		end
	end,
}

-- 2 -----------------------------------------------------------------------------------------------------------------------
T.vk_halo = {
	charge = function(x)
		K.wheel(9, ROSE, x.tech.charge + 0.08, function(t)
			return CFrame.lookAt(x.over(5 + t * 4), x.over(5 + t * 4) + x.dir)
		end, { turn = 14, appear = 0.2, gone = 0.05 })
		K.seal(x.origin, 7, PINK, x.tech.charge + 0.3, { spin = 200 })
	end,
	main = function(x)
		local o = x.origin + UP * 3.2
		local function where(t)
			local f = t < 0.5 and 40 * Fx.Out(span(t, 0, 0.42)) or t < 0.86 and 40 or 40 * (1 - smooth(span(t, 0.86, 1.18)))
			return o + x.dir * f + x.right * math.sin(span(t, 0, 1.18) * pi * 2) * 5
		end
		K.wheel(13, ROSE, 1.24, function(t)
			return CFrame.new(where(t)) * CFrame.Angles(pi / 2 + 0.12 * math.sin(t * 9), 0, 0)
		end, { turn = 26, appear = 0.05, gone = 0.08 })
		Fx.Sprite(function(a) return where(a * 1.24) end, V.glow, PINK, 20, 20, 1.24, { bright = 1.5, alpha = 0.45, hold = 0.9, z = -1 })
		local tail = U.trail(ROSE, PINK, 5, 0.34)
		Fx.Run(1.2, function(a)
			tail.move(where(a * 1.2))
		end, tail.kill)
		for i = 0, 8 do
			x.at(0.05 + i * 0.12, function()
				local p = where(0.05 + i * 0.12)
				U.ground(Vector3.new(p.X, x.origin.Y, p.Z), F.fissure, PINK, 7, 11, 0.7, { bright = 2 })
				K.splinters(p, 1, 3, 40, ROSE, PINK, { life = 0.28 })
			end)
		end
		x.at(0.6, function()
			local p = where(0.62)
			K.burst(p, 26, PINK, 0.5)
			K.talons(Vector3.new(p.X, x.origin.Y, p.Z), 17, PINK, 0.7)
			U.ground(Vector3.new(p.X, x.origin.Y, p.Z), STILL.shock, ROSE, 8, 34, 0.34, { still = true, res = 512, bright = 2.2 })
			x.shake(0.8)
		end)
		x.at(1.18, function()
			U.sprite(o, V.ring, ROSE, 4, 13, 0.24, { bright = 2 })
			K.glint(o + UP, 9, ROSE, 0.24)
		end)
	end,
}

T.vk_thorns = {
	charge = function(x)
		K.seal(x.center, 19, PINK, x.tech.charge + 1.2, { spin = 150, from = 0.2, hold = 0.85 })
		U.ground(x.center, V.glow, INK, 40, 46, x.tech.charge + 1.3, { hold = 0.8, bright = 1, alpha = 0.15, y = 0.24 })
	end,
	main = function(x)
		local c = x.center
		local n = x.low and 6 or 9
		for i = 1, n do
			local p = polar(c, i / n * pi * 2, 15.5)
			x.at(0.06 + (i % 5) * 0.07, function()
				-- it bends inwards, and at the end the whole ring closes
				K.thorn(p, rnd(17, 23), i % 3 == 0 and ROSE or PINK, 0.16, 1.32, { face = c, lean = function(t) return 0.1 + 0.62 * smooth(span(t, 0.62, 0.86)) end })
				U.ground(p, F.fissure, PINK, 6, 12, 1, { bright = 2 })
			end)
		end
		x.at(0.5, function()
			K.threads(c + UP * 14, c, 6, 14, 0.4, PINK, 0.5)
			U.gather(c + UP * 6, 16, 0.42, { c1 = ROSE, c2 = PINK, rate = 40 })
		end)
		x.at(0.98, function()
			K.ink(x, "ink", c + UP * 7, { r = 26 })
			K.pillar(c, 64, 17, PINK, 0.95)
			K.burst(c + UP * 8, 58, PINK, 0.6)
			K.splat(c, 25, PINK, 0.8)
			K.crack(c, 24, PINK, 1.5)
			for i = 1, 5 do
				K.talons(polar(c, i * 1.256 + 0.3, 11), rnd(15, 22), i % 2 == 0 and ROSE or PINK, 0.85, { z = i * 0.2 })
			end
			K.blast(x, c, 16, PINK, 2, { dust = rgb(60, 40, 60) })
			K.Punch(8, 0.4)
		end)
	end,
}

-- 3 -----------------------------------------------------------------------------------------------------------------------
T.vk_thread = {
	main = function(x)
		local hand = x.hand()
		for i = 0, 3 do
			x.at(0.06 + i * 0.1, function()
				for k = -1, 1 do
					local d = CFrame.Angles(0, rad(k * 19 + (i % 2 == 0 and 6 or -6)), 0) * x.dir
					local far = x.origin + d * rnd(30, 36) + UP * rnd(1, 7)
					U.line(hand, far, 0.32, k == 0 and EMBER or FLAME, 0.32, { draw = 0.25, hold = 0.5 })
					Fx.Burst(far, { tex = V.flame, c1 = EMBER, c2 = FLAME, size = 1.8, count = 3, speed = 12, life = 0.4 })
				end
				K.ribbon(x.ahead(17, 4), 32, i % 2 == 0 and FLAME or EMBER, i % 2 == 0 and 12 or 188, 0.42, { alpha = 0.08 })
				x.shake(0.2)
			end)
		end
		x.at(0.44, function()
			x.anim("command")
			U.gather(x.ahead(11, 4), 22, 0.18, { c1 = EMBER, c2 = FLAME, rate = 90 })
		end)
		x.at(0.62, function()
			local p = x.ahead(11)
			U.sprite(p + UP * 5, F.boom, FLAME, 30, 36, 0.6, { bright = 2.8, hot = 1 })
			K.burst(p + UP * 5, 40, FLAME, 0.5, { z = 3 })
			K.crack(p, 16, FLAME, 1.2)
			K.blast(x, p, 13, FLAME, 1)
		end)
	end,
}

T.vk_sun = {
	charge = function(x)
		local s = x.tech.charge
		local h = U.model("darksun", 7)
		h.tint(EMBER, 1)
		U.actor(h, s + 0.05, function(_, a)
			h.mid(CFrame.new(x.over(8 + a * 2)) * CFrame.Angles(a * 2, a * 3, 0), 0.1 + 0.9 * Fx.Out(a), 0)
		end)
		Fx.Sprite(function(a) return x.over(8 + a * 2) end, F.blackhole, EMBER, 3, 19, s + 0.05, { bright = 2.6, hold = 0.98, z = 2 })
		U.gather(x.over(9), 16, s * 0.9, { c1 = EMBER, c2 = FLAME, rate = 60 })
	end,
	main = function(x)
		local from, c = x.over(10), x.center + UP * 9
		local h = U.model("darksun", 13)
		h.tint(EMBER, 1)
		U.actor(h, 1.4, function(_, a)
			local t = a * 1.4
			local f = smooth(span(t, 0, 0.3))
			local p = from:Lerp(c, f) + UP * math.sin(f * pi) * 5
			h.mid(CFrame.new(p) * CFrame.Angles(t * 2.4, t * 3.1, 0), (0.5 + 0.5 * f) * (1 - 0.45 * smooth(span(t, 1.05, 1.38))) * (1 + 0.03 * math.sin(t * 50)), 0)
		end)
		x.at(0.3, function()
			Fx.Sprite(c, F.blackhole, EMBER, 20, 40, 1.1, { bright = 2.8, hold = 0.97, z = 3, fadeIn = 0.15 })
			U.ground(x.center, F.vortex, FLAME, 52, 34, 1.1, { spin = -360, bright = 1.8, hold = 0.85, res = 512 })
			U.ground(x.center, V.glow, INK, 54, 54, 1.2, { bright = 1, alpha = 0.1, hold = 0.9, y = 0.24 })
			U.gather(c, 26, 1, { c1 = EMBER, c2 = FLAME, rate = 60 })
			for i = 0, 4 do
				Fx.After(i * 0.18, function()
					K.ribbon(c, 40 - i * 3, i % 2 == 0 and FLAME or EMBER, i * 74, 0.42, { alpha = 0.12 })
				end)
			end
		end)
		x.at(1.4, function()
			K.ink(x, "burst", c, { r = 32 })
			U.sprite(c, F.boom, FLAME, 58, 70, 0.75, { bright = 3, hot = 1 })
			U.sprite(c, F.star, EMBER, 46, 70, 0.5, { bright = 2.8, hot = 1, z = 4 })
			K.burst(c, 84, FLAME, 0.6, { z = 2 })
			K.pillar(x.center, 80, 18, FLAME, 1, { core = rgb(255, 240, 206) })
			K.crack(x.center, 30, FLAME, 1.7)
			K.blast(x, x.center, 21, FLAME, 2)
			K.Punch(10, 0.5)
		end)
	end,
}

T.vk_wing = {
	charge = function(x)
		U.gather(x.over(4), 12, x.tech.charge * 0.8, { c1 = WHITE, c2 = FLAME, rate = 40 })
	end,
	main = function(x)
		local root = x.origin + UP * 6 - x.dir * 2 - x.right * 2
		-- the wing: strokes that open one after another from one shoulder
		for i = 1, 7 do
			x.at((i - 1) * 0.025, function()
				local up = -8 + i * 13
				local len = 15 + math.sin(i / 7 * pi) * 13
				local d = (-x.right * math.cos(rad(up)) + UP * math.sin(rad(up))).Unit
				local p = root + d * len * 0.55
				Fx.Sprite(p, F.ribbon, i % 3 == 0 and FLAME or rgb(255, 226, 206), len * 1.25, len * 1.35, 1.35, { bright = 2, hot = 0.4, rot = function() return U.lean(root, p) + 90 end, z = 1 + i * 0.12, play = 1 })
			end)
		end
		for i = 0, 9 do
			x.at(0.2 + i * 0.09, function()
				local side = i % 2 == 0 and 1 or -1
				local from = x.origin + UP * rnd(4, 10) - x.right * side * 3
				local d = CFrame.Angles(0, rad(side * rnd(0, 22)), 0) * x.dir
				Fx.Burst(from, { tex = V.petal, c1 = rgb(255, 246, 236), c2 = FLAME, size = 2.4, count = x.low and 5 or 9, speed = 120, life = 0.5, gravity = -12, drag = 1.4, dir = d - UP * 0.08, spread = 11, bright = 2 })
				Fx.Burst(from, { tex = V.streak, c1 = EMBER, c2 = FLAME, size = 4, count = 5, speed = 150, life = 0.34, gravity = 0, drag = 1.6, dir = d - UP * 0.06, spread = 9, bright = 2.4 })
				local far = x.origin + d * rnd(18, 46)
				Fx.After(0.14, function()
					U.ground(far, F.fissure, FLAME, 7, 13, 0.7, { bright = 2 })
					U.sprite(far + UP * 3, F.boom, EMBER, 11, 14, 0.42, { bright = 2.4, hot = 0.8 })
				end)
				x.shake(0.22)
			end)
		end
		x.at(1.12, function()
			x.anim("sweep")
			K.glint(root + UP * 6, 22, rgb(255, 220, 190), 0.2)
		end)
		x.at(1.28, function()
			local cf = CFrame.lookAt(x.origin + UP * 4, x.origin + UP * 4 + x.dir)
			K.ink(x, "burst", x.ahead(26, 5), { r = 40 })
			for i = -1, 1 do
				Fx.Flat(cf * CFrame.new(0, i * 2.2, -6) * CFrame.Angles(0.05, 0, rad(i * 9)), F.crescent, i == 0 and rgb(255, 230, 200) or FLAME, 34, 58, 0.5, { travel = 38, res = 1024, bright = 2.6, hot = 0.8 })
			end
			for i = 0, 3 do
				Fx.After(i * 0.05, function()
					local p = x.ahead(14 + i * 11)
					K.burst(p + UP * 5, 30 + i * 4, FLAME, 0.45)
					U.sprite(p + UP * 5, F.boom, FLAME, 24, 30, 0.55, { bright = 2.6, hot = 1 })
				end)
			end
			K.blast(x, x.ahead(28), 18, FLAME, 2)
			K.Punch(9, 0.4)
		end)
	end,
}

-- 4 -----------------------------------------------------------------------------------------------------------------------
T.vk_lance = {
	charge = function(x)
		K.glint(x.over(3) + x.dir * 2, 16, BLUSH, x.tech.charge, { spin = 80 })
		U.gather(x.over(1), 12, x.tech.charge * 0.8, { c1 = RED, c2 = DEEP, rate = 60 })
	end,
	main = function(x)
		local o = x.origin + UP * 3.4
		for i = 0, 7 do
			x.at(0.04 + i * 0.07, function()
				local side, high = rnd(-4.5, 4.5), rnd(-1.4, 4)
				local a = o + x.right * side + UP * high + x.dir * 4
				local b = a + x.dir * rnd(34, 42)
				U.line(a, b, 0.5, i % 3 == 0 and BLUSH or RED, 0.24, { draw = 0.2, hold = 0.35 })
				K.tear(CFrame.fromMatrix(a:Lerp(b, 0.5), x.dir, UP) * CFrame.Angles(rnd(-0.6, 1.8), 0, 0), 34, RED, 0.36)
				flatRing(b, STILL.shock, RED, 2, 9, 0.22, x.dir)
				x.shake(0.2)
			end)
		end
		x.at(0.62, function()
			x.anim("thrust")
			K.glint(o + x.dir * 5, 24, BLUSH, 0.18)
		end)
		x.at(0.7, function()
			-- the blade itself, as long as a street
			local h = U.model("vowsword", 30)
			h.tint(RED, 1)
			U.actor(h, 0.55, function(_, a)
				local t = a * 0.55
				local f = Fx.Out(span(t, 0, 0.14))
				h.put(CFrame.lookAt(o + x.dir * (-8 + 40 * f), o + x.dir * 100) * CFrame.Angles(-pi / 2, 0, 0), 1, span(t, 0.3, 0.55))
			end)
		end)
		x.at(0.78, function()
			local e = o + x.dir * 60
			K.ink(x, "cut", x.ahead(24, 5), { r = 40, turn = 0 })
			local side = CFrame.fromMatrix(o + x.dir * 30, x.dir, UP)
			K.tear(side, 70, RED, 0.7)
			K.tear(side * CFrame.Angles(pi / 2, 0, 0), 70, RED, 0.7)
			U.line(o, e, 2.2, RED, 0.45, { draw = 0.12, hold = 0.4 })
			for i = 1, 5 do
				flatRing(o + x.dir * (6 + i * 10), STILL.shock, i % 2 == 0 and K.BLACK or RED, 4, 14 + i * 3, 0.36 + i * 0.03, x.dir, { bright = i % 2 == 0 and 1 or 2.4 })
				K.talons(x.ahead(i * 11, 0) + x.right * (i % 2 == 0 and 5 or -5), 14 + i * 1.5, RED, 0.75)
			end
			K.burst(e, 40, RED, 0.5)
			U.ground(x.ahead(30), V.fissure, RED, 26, 40, 1.4, { hold = 0.5, res = 512, cool = DEEP })
			x.sound("ult_boom", 1.2, 0.5)
			x.shake(2)
			K.Punch(8, 0.35)
		end)
	end,
}

T.vk_siphon = {
	charge = function(x)
		K.seal(x.origin, 30, RED, x.tech.charge + 1.7, { spin = -200, from = 0.15, hold = 0.85 })
		K.Edge(RED, 0.3, 1.4)
	end,
	main = function(x)
		local o = x.origin
		local list = heads(x, o, 32, x.low and 4 or 7)
		for i, p in ipairs(list) do
			local a0 = math.atan2(p.Z - o.Z, p.X - o.X)
			local r = (p - o).Magnitude
			x.at(0.06 + (i % 4) * 0.06, function()
				-- out of the foe, round the caster, into the hand
				U.current(function(a)
					local k = smooth(a)
					return polar(o, a0 + k * 3.6, r * (1 - k) ^ 0.8, 3 + math.sin(a * pi) * 7 + k * 1.5)
				end, 1.25, { film = F.stream, size = 7.5, n = 6, lag = 0.045, c1 = BLUSH, c2 = RED, back = INK, bright = 2.4 })
				K.rend(p + UP * 5, 12, RED, 90, 0.5)
				K.smoke(p + UP * 3, 2.6, 2)
			end)
		end
		for i = 0, 6 do
			x.at(0.16 + i * 0.15, function()
				U.ground(o, V.ring, i % 2 == 0 and RED or DEEP, 62, 8, 0.4, { res = 512, bright = 2, linear = true })
				K.ribbon(o + UP * (4 + i % 3 * 2), 34 - i, i % 2 == 0 and RED or DEEP, i * 77, 0.45, { alpha = 0.1 })
			end)
		end
		-- it is his now: a red heart beats in his hand
		U.orb(function() return x.over(6) end, function(a)
			return 1 + 4.5 * a
		end, 1.42, BLUSH, RED, { core = K.BLACK })
		x.at(1.45, function()
			K.ink(x, "ink", o + UP * 5, { r = 34 })
			K.pillar(o, 60, 15, RED, 0.95)
			K.burst(o + UP * 6, 76, RED, 0.6)
			K.splat(o, 36, RED, 0.9)
			K.crack(o, 32, RED, 1.6)
			for i = 1, 8 do
				K.talons(polar(o, i / 8 * pi * 2, 19), rnd(15, 21), RED, 0.8, { z = 0.1 * i })
			end
			U.rising(o, 7, 0.9, { tex = V.gleam, c1 = WHITE, c2 = BLUSH, rate = 26, size = 1.5, speed = 9 })
			K.blast(x, o, 18, RED, 2)
			K.Punch(9, 0.4)
		end)
	end,
}

T.vk_mark = {
	charge = function(x)
		K.eyes(x.over(12), 17, RED, x.tech.charge + 0.9, { blink = 0.7 })
		U.ground(x.origin, V.glow, INK, 60, 92, x.tech.charge + 1.7, { bright = 1, alpha = 0.12, hold = 0.85, y = 0.24, res = 512 })
	end,
	main = function(x)
		local o = x.origin
		local list = heads(x, o, 44, x.low and 4 or 8)
		for i, p in ipairs(list) do
			x.at(0.08 + (i - 1) * 0.02, function()
				local sign = p + UP * 9
				Fx.Sprite(sign, STILL.thornring, RED, 15, 9, 1.2, { still = true, bright = 2.6, hold = 0.9, spin = 150, z = 1 })
				Fx.Sprite(sign, V.gleam, BLUSH, 5, 7, 1.2, { bright = 2.6, hold = 0.9, spin = -90, z = 2 })
				U.line(sign, p, 0.18, RED, 1, { draw = 0.2, hold = 0.8 })
				U.ground(p, STILL.crownseal, RED, 12, 9, 1.1, { still = true, spin = -120, bright = 2.4, hold = 0.85 })
			end)
		end
		x.at(0.8, function()
			x.anim("sweep")
			K.glint(x.over(6), 30, BLUSH, 0.18)
		end)
		local function judge(turn, power)
			local cam = workspace.CurrentCamera.CFrame
			K.rend(x.ahead(16, 9), 58, RED, turn, 0.6, { z = 2 })
			K.slit(x.ahead(16, 9), 70, RED, turn, 0.4)
			for _, p in ipairs(list) do
				local q = p + UP * 4
				local d = (cam.RightVector * math.cos(rad(-turn)) + cam.UpVector * math.sin(rad(-turn))) * 11
				U.line(q - d, q + d, 0.6 * power, RED, 0.3, { draw = 0.15, hold = 0.4 })
				K.burst(q, 14 * power, RED, 0.42)
				U.ground(p, F.fissure, RED, 11, 16 * power, 0.9, { bright = 2 })
			end
		end
		x.at(0.98, function()
			judge(-32, 1)
			x.shake(1)
		end)
		x.at(1.18, function()
			x.anim("slash3")
		end)
		x.at(1.3, function()
			judge(212, 1.35)
			K.ink(x, "x", x.ahead(16, 7), { r = 46, turn = 32 })
			for i, p in ipairs(list) do
				Fx.After(i * 0.02, function()
					K.pillar(p, 42, 8, RED, 0.8)
					K.talons(p, 19, RED, 0.8, { z = 0.8 })
				end)
			end
			K.crack(x.ahead(14), 40, RED, 1.6)
			K.blast(x, x.ahead(14), 20, RED, 2)
			K.Punch(11, 0.45)
		end)
	end,
}

-- 5 -----------------------------------------------------------------------------------------------------------------------
T.vk_dawn = {
	charge = function(x)
		K.glint(x.over(4), 34, DAWN, x.tech.charge, { spin = 60 })
		U.ground(x.origin, V.glow, INK, 70, 100, x.tech.charge + 0.9, { bright = 1, alpha = 0.12, hold = 0.8, y = 0.24, res = 512 })
		U.gather(x.over(3), 18, x.tech.charge * 0.8, { c1 = DAWN, c2 = GOLD, rate = 60 })
	end,
	main = function(x)
		local o = x.origin + UP * 4
		local cf = CFrame.lookAt(o, o + x.dir)
		-- one cut: thin as a hair, as wide as the world
		x.at(0.05, function()
			K.ink(x, "cut", x.ahead(26, 5), { r = 60, turn = 0 })
			Fx.Flat(cf * CFrame.new(0, 0, -6), F.crescent, DAWN, 70, 118, 0.6, { res = 1024, bright = 3, hot = 1, travel = 14 })
			Fx.Flat(cf * CFrame.new(0, -0.6, -4), F.crescent, RED, 74, 126, 0.7, { res = 1024, bright = 2.4, travel = 10, alpha = 0.1 })
			Fx.Flat(cf * CFrame.new(0, 0.8, -8), F.crescent, DUSK, 60, 108, 0.7, { res = 1024, bright = 2.2, travel = 18, alpha = 0.2 })
			for i = -1, 1, 2 do
				K.rend(x.ahead(30, 13) + x.right * i * 21, 52, i < 0 and GOLD or RED, 0, 0.7, { z = 2 })
			end
			K.slit(x.ahead(30, 13), 140, GOLD, 0, 0.5)
			K.Lines(DAWN, 0.4, 0.8)
			K.Punch(10, 0.4)
			x.shake(1.6)
		end)
		for i = -3, 3 do
			local d = CFrame.Angles(0, rad(i * 15), 0) * x.dir
			-- a breath later everything along the line goes up in light
			x.at(0.56 + math.abs(i) * 0.03, function()
				for k = 1, 2 do
					local p = x.origin + d * (18 + k * 17)
					K.pillar(p, 50 + k * 10, 9, (i + k) % 2 == 0 and GOLD or RED, 0.85)
					U.ground(p, F.fissure, GOLD, 14, 20, 1, { bright = 2.2 })
				end
			end)
		end
		x.at(0.6, function()
			K.burst(x.ahead(30, 7), 110, GOLD, 0.6)
			K.crack(x.ahead(30), 46, GOLD, 1.8, { cool = RED })
			U.sprite(x.ahead(30, 14), F.petals, GOLD, 60, 80, 1.2, { bright = 2 })
			K.blast(x, x.ahead(30), 24, GOLD, 3)
		end)
	end,
}

T.vk_six = {
	charge = function(x)
		K.seal(x.center, 27, GOLD, x.tech.charge + 1.9, { spin = 120, from = 0.2, hold = 0.88 })
		-- they appear in the sky first
		K.seal(CFrame.new(x.center + UP * 52) * CFrame.Angles(pi, 0, 0), 30, RED, x.tech.charge + 1.1, { spin = -140, from = 0.3, hold = 0.8 })
	end,
	main = function(x)
		local c = x.center
		for i = 0, 5 do
			local p = polar(c, i / 6 * pi * 2 + 0.5, 19)
			local hit = 0.14 + i * 0.12
			K.sword("dawnsword", p, 30, i % 2 == 0 and GOLD or DAWN, { wait = math.max(0, hit - 0.12), fall = 0.12, stay = 1.6 - hit, high = 56, appear = 0.08, sink = 0.2, land = function()
				K.burst(p + UP * 4, 22, i % 2 == 0 and RED or GOLD, 0.45)
				U.ground(p, STILL.shock, GOLD, 5, 26, 0.32, { still = true, res = 512, bright = 2.4 })
				U.ground(p, F.fissure, GOLD, 12, 18, 1.2, { bright = 2.2 })
				Fx.Burst(p + UP, { tex = V.smoke, c1 = rgb(90, 74, 70), c2 = INK, emit = 0, size = 5, grow = 1.6, count = 3, speed = 22, life = 0.9, alpha = 0.2, spread = 80 })
				x.shake(0.7)
				x.sound("blow_steel", 0.8 + i * 0.06, 0.4)
			end })
			-- and the light runs from one to the next
			x.at(0.86 + i * 0.05, function()
				local q = polar(c, (i + 2) / 6 * pi * 2 + 0.5, 19)
				U.line(p + UP * 1.4, q + UP * 1.4, 0.5, GOLD, 0.62, { draw = 0.3, hold = 0.8 })
			end)
		end
		x.at(1.1, function()
			U.gather(c + UP * 10, 26, 0.36, { c1 = DAWN, c2 = GOLD, rate = 90 })
		end)
		x.at(1.5, function()
			K.ink(x, "last", c + UP * 9, { r = 36 })
			K.pillar(c, 110, 26, GOLD, 1.15)
			U.sprite(c + UP * 12, F.star, GOLD, 56, 84, 0.6, { bright = 3, hot = 1, z = 4 })
			K.burst(c + UP * 10, 92, RED, 0.65, { z = 2 })
			K.crack(c, 36, GOLD, 1.9, { cool = RED })
			U.sprite(c + UP * 16, F.petals, GOLD, 60, 84, 1.3, { bright = 2 })
			K.blast(x, c, 25, GOLD, 3)
			K.Punch(12, 0.5)
		end)
	end,
}

T.vk_blacksun = {
	charge = function(x)
		local s = x.tech.charge
		local h = U.model("darksun", 5)
		h.tint(RED, 1)
		U.actor(h, s, function(_, a)
			h.mid(CFrame.new(x.over(9)) * CFrame.Angles(a * 3, a * 4, 0), 0.1 + 0.9 * Fx.Out(a), 0)
		end)
		Fx.Sprite(function() return x.over(9) end, F.blackhole, GOLD, 4, 22, s, { bright = 2.8, hold = 0.98, z = 2 })
		U.gather(x.over(9), 20, s * 0.9, { c1 = GOLD, c2 = RED, rate = 70 })
		U.ground(x.center, V.glow, INK, 60, 92, s + 2.6, { bright = 1, alpha = 0.08, hold = 0.9, y = 0.24, res = 512 })
	end,
	main = function(x)
		local g = x.center
		local c = g + UP * 17
		local from = x.over(9)
		local h = U.model("darksun", 24)
		h.tint(RED, 1)
		U.actor(h, 2.42, function(_, a)
			local t = a * 2.42
			local f = smooth(span(t, 0, 0.28))
			h.mid(CFrame.new(from:Lerp(c, f)) * CFrame.Angles(t * 0.9, t * 1.4, 0), (0.2 + 0.8 * f) * (1 - 0.7 * smooth(span(t, 2.08, 2.4))) * (1 + 0.02 * math.sin(t * 60)), 0)
		end)
		x.at(0.24, function()
			Fx.Sprite(c, F.blackhole, GOLD, 40, 76, 2.16, { bright = 3, hold = 0.97, z = 6, fadeIn = 0.1 })
			K.wheel(50, GOLD, 2.14, function(t)
				return CFrame.new(c) * CFrame.Angles(pi / 2 + 0.34, t * 0.6, 0.12)
			end, { turn = 5, appear = 0.4, gone = 0.2, size = function(t) return 1 - 0.7 * smooth(span(t, 1.85, 2.12)) end })
			U.ground(g, F.vortex, RED, 88, 60, 2.1, { spin = -700, bright = 1.8, hold = 0.9, res = 1024 })
			K.seal(g, 38, GOLD, 2.3, { spin = -260, from = 0.5, hold = 0.86 })
			U.gather(c, 40, 1.9, { c1 = GOLD, c2 = RED, rate = 70 })
			K.cubes(x.low and 5 or 11, 2.6, GOLD, 2.1, function(i, t)
				local k = smooth(t / 2.1)
				return CFrame.new(polar(g, i * 0.9 + t * (0.8 + k * 3), (34 - (i % 4) * 5) * (1 - k * 0.86), 1 + k * 16 + (i % 3) * 3))
			end)
		end)
		for i = 0, 8 do
			x.at(0.3 + i * 0.2, function()
				K.ribbon(c - UP * 4, 74 - i * 3, i % 2 == 0 and GOLD or RED, i * 71, 0.5, { alpha = 0.15, z = 4 })
				U.ground(g, V.ring, i % 2 == 0 and GOLD or RED, 78, 10, 0.42, { linear = true, res = 512, bright = 2 })
				x.shake(0.3 + i * 0.06)
			end)
		end
		x.at(2.1, function()
			if x.mine then
				require(script.Parent.Sound).Hush(0.3)
			end
			K.glint(c, 60, DAWN, 0.3, { z = 8 })
		end)
		x.at(2.42, function()
			K.ink(x, "last", c, { r = 46 })
			K.pillar(g, 150, 36, GOLD, 1.3)
			U.sprite(c, F.star, GOLD, 80, 120, 0.7, { bright = 3, hot = 1, z = 6 })
			K.burst(c, 130, RED, 0.7, { z = 3 })
			K.splat(g, 48, RED, 1)
			K.crack(g, 48, GOLD, 2, { cool = RED })
			for i = 1, 8 do
				K.talons(polar(g, i / 8 * pi * 2 + 0.2, 26), rnd(20, 30), i % 2 == 0 and GOLD or RED, 0.9)
			end
			U.sprite(c, F.petals, GOLD, 80, 110, 1.4, { bright = 2 })
			K.blast(x, g, 32, GOLD, 4)
			K.Punch(14, 0.6)
		end)
	end,
}
return T
