-- StarterPlayer.StarterPlayerScripts.Client.CaldrithRise (ModuleScript)
-- The evolution of Caldrith as a film: he kneels as he was, the black water climbs him and closes over his head, there
-- is nothing for a breath; then a sword comes up out of it, and he under it, as he is now. Played by Menus3 through
-- Ultimate.Scene, only for his bearer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Caldrith = require(ReplicatedStorage.Shared.Caldrith)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local C = require(script.Parent.CaldrithKit)
local Words = require(script.Parent.VarekhRise).Words
local Sound = require(script.Parent.Sound)
local V, F, STILL, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.UP, U.rnd, U.polar, U.span, U.smooth
local pi = math.pi
local cam, at, out = K.cam, K.at, Fx.Out

local Rise = {}
local SINK, RISE = 1.75, 2.35
local TALL = { 13, 15, 18, 22, 28 }
Rise.Time = { 0, 5.8, 6, 6.2, 7 }

-- What only this evolution brings with it --------------------------------------------------------------------------------
local OWN = {
	function() end,
	function(x, ink, foot, h, life) -- the arm wakes: what is in it crawls out over the floor
		for i = 1, x.low and 4 or 8 do
			x.at(RISE + 0.5 + i * 0.12, function()
				K.talons(polar(foot, i * 2.4, rnd(9, 17)), rnd(8, 13), ink.hue, 1)
			end)
		end
	end,
	function(x, ink, foot, h, life) -- the tide stands behind him, and stays there
		for i = 0, 4 do
			x.at(RISE + 0.25 + i * 0.62, function()
				for k = -2, 2 do
					C.jet(foot - x.dir * (13 - math.abs(k)) + x.right * k * 10 + UP * h * 0.45, h * rnd(1, 1.3), 1.1, ink, { z = -k * 0.2, wide = 1 })
				end
			end)
		end
	end,
	function(x, ink, foot, h, life) -- the moon that drowned with him
		local p = foot + UP * h * 1.02 - x.dir * 20
		C.moon(function(a) return p - UP * 40 * (1 - smooth(math.min(1, a * 2.2))) end, h * 1.15, life, ink, { appear = 0.1, body = true })
		for i = 1, x.low and 5 or 10 do
			C.sword(4, rnd(9, 14), life - 0.6, function(t)
				local q = polar(foot, i * 2.4, 13 + (i * 5) % 14) - x.dir * 5
				return CFrame.new(q + UP * (-13 + 24 * out(span(t, i * 0.05, 0.8 + i * 0.05)) + math.sin(t * 1.6 + i) * 0.5)) * CFrame.Angles(pi + 0.12, i, 0.1)
			end, ink, { appear = 0.3, tint = 0.3 })
		end
	end,
	function(x, ink, foot, h, life) -- the sea hangs over him upside down, and something in it looks where he looks
		local p = foot + UP * h * 1.75 - x.dir * 10
		for i, color in ipairs({ ink.hue, K.BLACK, ink.hue }) do
			local size = ({ 74, 130, 142 })[i]
			Fx.Flat(CFrame.new(p + UP * i) * CFrame.Angles(pi, i, 0), F.vortex, color, size * 0.3, size, life - 0.7, { spin = 200 + i * 50, res = 1024, bright = i == 2 and 1 or 2, hold = 0.9 })
		end
		x.at(RISE + 0.9, function()
			U.sprite(foot + UP * h * 1.18 - x.dir * 22, STILL.eyes, ink.core, 60, 66, life - 1.6, { still = true, bright = 2, hold = 0.9, z = -8, full = true })
			x.sound("roar_worm", 0.6, 0.5)
		end)
		for i = 1, 5 do
			C.sword(i, 17, life - 0.4, function(t)
				local a = (i - 3) * 0.42 + pi
				local q = foot - x.dir * 9 + x.right * math.sin(a) * -21 * 1 + UP * (3 + math.cos(a) * -6)
				return CFrame.new(q - UP * 16 * (1 - out(span(t, 0.1 + i * 0.07, 0.9 + i * 0.07)))) * CFrame.lookAt(Vector3.zero, x.dir).Rotation * CFrame.Angles(0, 0, (i - 3) * -0.16)
			end, ink, { appear = 0.3, tint = 0.2 })
		end
		for i = 0, 5 do
			x.at(RISE + 0.8 + i * 0.45, function()
				local q = polar(foot, i * 2.2, rnd(12, 24)) - x.dir * 4
				U.line(q, q + UP * h * 1.7, rnd(0.6, 1.4), ink.hue, 0.8, { draw = 0.4, hold = 0.5 })
			end)
		end
	end,
}

function Rise.Play(x)
	local stage, life = x.stage, x.time
	local was, ink = C.Ink[stage - 1], C.Ink[stage]
	local h0, h = TALL[stage - 1], TALL[stage]
	local o, dir = x.origin, x.dir
	local foot = o - dir * (5 + h * 0.25) -- right behind his bearer
	local face = CFrame.lookAt(Vector3.zero, dir)
	x.anim("command", 0.7)
	x.hide(0, RISE + 0.05) -- he is alone with it, until he has a bearer again
	x.sound("awakenRise", 0.8, 0.7)
	x.grade({ tint = Color3.new(1, 1, 1):Lerp(ink.core, 0.3), sat = -0.05, bright = -0.1, contrast = 0.24, dim = 0.28, clear = true })
	K.World(x, was.hue, 0, life - 0.1, { r = 92 + stage * 8, fadeOut = 0.4, at = o, shift = function(t)
		return was.hue:Lerp(K.BLACK, span(t, SINK - 0.2, SINK + 0.05)):Lerp(ink.hue, span(t, RISE, RISE + 0.15))
	end })
	if x.mine then
		C.hall(x, foot, life - 0.1, { { -12, -16, 18 }, { -16, 14, 22 }, { -26, -2, 26, "ruinarch", 0.1 }, { -30, 26, 24 }, { -28, -30, 26 }, { 2, -30, 17 }, { 4, 31, 15 }, { -6, 25, 19 } })
	end
	local function light(high, size, seconds)
		U.glow(foot + dir * high * 0.75 - x.right * high * 0.6 + UP * high * 0.55, ink.core, size, 2.2, seconds)
	end

	-- 1. As he was; and it climbs
	light(h0, h0 * 1.8, SINK)
	local old = U.giant(x, h0, SINK + 0.05, function(t)
		return CFrame.new(foot - UP * h0 * 0.62 * smooth(span(t, 0.85, SINK)) + x.right * math.sin(t * 60) * 0.12 * span(t, 0.7, 1.2)) * face
	end, { stage = stage - 1, appear = 0.02, solid = true })
	old.act("cd_slump", 1)
	x.at(0.45, function()
		old.act("cd_lift", 1.7)
	end)
	C.pool(foot, h0 * 1.7, SINK + 0.5, ink, { from = 0.1, spin = -420, hold = 0.95, y = 0.6 })
	for i = 0, 7 do
		x.at(0.55 + i * 0.15, function()
			for j = 1, x.low and 3 or 6 do
				local q = polar(foot, j / 6 * pi * 2 + i * 0.6, h0 * (0.62 - i * 0.05))
				C.jet(q + UP * h0 * (0.12 + i * 0.03), h0 * (0.36 + i * 0.09), 0.6, ink, { z = 0.4 + j * 0.05 })
			end
			x.sound("click", 0.5, 0.12)
			x.shake(0.2 + i * 0.07)
		end)
	end
	x.at(0.8, function()
		x.sound("riser", 1.4, 0.7)
		x.sound("ult_water", 0.7, 0.6)
	end)
	x.at(SINK - 0.05, function() -- over his head
		U.sprite(foot + UP * h0 * 0.4, F.splash, ink.hue, h0 * 2, h0 * 2.6, 0.6, { bright = 2.2, hot = 0.5, full = true })
		U.sprite(foot + UP * h0 * 0.4, F.splash, K.BLACK, h0 * 1.9, h0 * 2.4, 0.62, { bright = 1, z = 1, full = true })
		x.sound("blow_water", 0.7, 0.7)
	end)

	-- 2. Nothing. Rings on black water
	x.at(SINK + 0.1, function()
		if x.mine then
			Sound.Hush(0.42)
		end
		for i = 0, 2 do
			U.ground(foot, V.ripple, ink.hue, 3 + i * 5, 18 + i * 9, 0.6, { hold = 0.2, bright = 2, res = 512, y = 0.8 + i * 0.1 })
		end
		U.ground(foot, V.glow, ink.core, 2, 13, 0.5, { bright = 2, y = 1.2, res = 256 })
	end)

	-- 3. The sword first, and then he
	x.at(RISE, function()
		local rest = life - RISE
		x.anim("raiseSky", 0.5)
		light(h, h * 1.9, rest - 0.2)
		local g = U.giant(x, h, rest - 0.05, function(t)
			return CFrame.new(foot - UP * h * 0.95 * (1 - out(span(t, 0, 0.42)))) * face
		end, { appear = 0.02, solid = true })
		g.act("cd_aloft", 2.4) -- the blade is already up when it breaks the water
		x.at(RISE + 0.85, function()
			g.act("cd_salute", 1.5)
		end)
		x.at(RISE + 0.14, function()
			x.impact(0.13, stage >= 5 and "last" or stage == 4 and "shatter" or "ink", foot + UP * h * 0.5)
		end)
		C.slam(x, foot, 12 + stage * 3, ink, math.min(3, 1 + stage * 0.5), { flash = ink.core })
		K.burst(foot + UP * h * 0.55 - dir * 6, h * 4, ink.hue, 0.7, { z = -10 })
		K.pillar(foot - dir * 7, 70 + stage * 22, 12 + stage * 5, ink.hue, 1, { core = K.BLACK, z = -6 })
		K.crack(o, 14 + stage * 6, ink.hue, rest - 0.4)
		C.pool(foot, 24 + stage * 6, rest - 0.2, ink, { from = 0.4, spin = 160, hold = 0.95, y = 0.7 })
		for i = 1, x.low and 5 or 10 do
			C.jet(polar(foot, i / 10 * pi * 2, 9 + stage * 2) - dir * 3 + UP * h * 0.4, h * rnd(0.7, 1.1), 0.9, ink, { z = -1 + i * 0.05 })
		end
		OWN[stage](x, ink, foot, h, rest - 0.05)
		local count = 0
		Fx.Run(rest - 0.6, function(_, dt) -- and it runs off him for a long time
			count += dt * (x.low and 8 or 18)
			while count > 1 do
				count -= 1
				local j = g.hand(({ "Body", "Hand", "Head", "ArmL" })[math.random(1, 4)])
				if j then
					Fx.Burst(j.Position + UP * rnd(-1, 1), { tex = V.smoke, c1 = ink.smoke, c2 = K.BLACK, emit = 0, bright = 1, size = h * 0.1, grow = 1.6, endSize = h * 0.24, count = 1, speed = h * 0.12, life = 1.1, alpha = 0.12, dir = UP - dir * 0.4, spread = 40, drag = 1, gravity = 6, z = -h * 0.12 })
				end
			end
		end)
		x.sound("awakenUp", 0.8, 0.8)
		x.sound("blow_void", 0.8, 0.9)
		x.sound("st_colossus", 0.7, 0.7)
		x.shake(2 + stage * 0.4)
		K.Punch(12, 0.5)
		K.Lines(ink.hue, 0.5, 1)
		-- the look he has for you; and one cut, to show that he can
		x.at(RISE + 1.5, function()
			local f = g.hand("Head")
			K.glint((f and f.Position or foot + UP * h * 0.8) + dir * 1.5, h * 0.8, ink.core, 0.35, { z = 3 })
		end)
		x.at(RISE + 1.95, function()
			g.act("cd_cutR", 1)
		end)
		x.at(RISE + 2.25, function()
			C.arc(CFrame.fromMatrix(foot + UP * h * 0.42 + dir * h * 0.2, dir, UP) * CFrame.Angles(0, 0, 0.12), h * 1.9, 0.5, ink, { spin = -80, travel = 3 })
			x.sound("swing_3", 0.6, 0.8)
			x.shake(0.9)
		end)
	end)
	x.at(RISE + 0.9, function()
		Words(Caldrith, stage, { core = ink.core, hue = ink.hue }, life - RISE - 1.4)
	end)

	-- the figure on the right, his name on the left
	local function on(p, a, r, u)
		return p + dir * a + x.right * r + UP * u
	end
	K.Film(x, {
		{ 0, 0.75, function(a) return cam(on(foot, h0 * 1.55 - a * 2, -h0 * 0.35, h0 * 0.16), foot + UP * h0 * 0.36, 5 - 5 * a), 54 end, true },
		{ 0.75, SINK + 0.1, function(a) return cam(on(foot, h0 * 1.15 - a * 2, h0 * 0.4 - a * 3, h0 * (0.62 - 0.1 * a)), foot + UP * h0 * (0.44 - 0.3 * a), -6 + 5 * a), 54 - 6 * a end, true },
		{ SINK + 0.1, RISE + 0.05, function(a) return cam(on(foot, 13 + h * 0.5 - a * 2, 0, 6), foot + UP * (1 + a), 0), 52 end, true },
		{ RISE + 0.05, RISE + 0.85, function(a) return cam(on(foot, h * 1.3 + out(a) * h * 0.35, -h * 0.3 + a * 2, 2), foot + UP * h * (0.35 + 0.3 * smooth(a)), -8 + 6 * a), 74 end, true },
		{ RISE + 0.85, life, function(a) return cam(on(foot, h * (1.5 - a * 0.14), -h * (0.1 - a * 0.3), 2 + h * 0.1), foot + UP * h * 0.54 + x.right * h * 0.52, 1 - 2 * a), 66 end, true },
	})
end

return Rise
