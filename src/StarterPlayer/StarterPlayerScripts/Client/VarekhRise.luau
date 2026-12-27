-- StarterPlayer.StarterPlayerScripts.Client.VarekhRise (ModuleScript)
-- The evolution of Varekh as a film: what it was cracks and breaks, there is nothing for a breath, then what it is now
-- stands up, strikes once, and shows what it has learned. Played by Menus3 through Ultimate.Scene, only for its bearer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Varekh = require(ReplicatedStorage.Shared.Varekh)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local K = require(script.Parent.VarekhKit)
local UI = require(script.Parent.UIKit)
local Sound = require(script.Parent.Sound)
local V, F, STILL, WHITE, UP, rnd, polar, span, smooth = U.V, U.F, U.STILL, U.WHITE, U.UP, U.rnd, U.polar, U.span, U.smooth
local rgb = Color3.fromRGB
local pi = math.pi
local cam, at, out, new = K.cam, K.at, Fx.Out, UI.new

local Rise = {}
local BREAK, RISE = 1.5, 2.05
-- what each evolution comes in: its colour, the light in it, the sky it stands under, how tall it is in the film
local LOOKS = {
	{ hue = rgb(150, 156, 196), core = rgb(206, 212, 236), sky = rgb(92, 98, 140), tall = 13 },
	{ hue = rgb(255, 28, 150), core = rgb(255, 170, 226), sky = rgb(160, 10, 90), tall = 16, act = "raise" },
	{ hue = rgb(255, 74, 14), core = rgb(255, 190, 84), sky = rgb(190, 50, 8), tall = 21, act = "raise" },
	{ hue = rgb(255, 26, 34), core = rgb(255, 170, 160), sky = rgb(180, 0, 16), tall = 28, act = "strike3" },
	{ hue = rgb(255, 184, 62), core = rgb(255, 232, 178), sky = rgb(200, 80, 20), tall = 38, act = "raise" },
}
Rise.Time = { 0, 5.4, 5.6, 5.8, 6.6 }
local COUNT = { "FIRST", "SECOND", "THIRD", "FOURTH", "LAST" }

local function facing(p, dir)
	return CFrame.lookAt(p, p + dir)
end

-- What it is called now and what it can do: on the left, the figure on the right -------------------------------------------
local screen -- the ScreenGui
function Rise.Words(who, stage, look, life) -- who: Shared.Varekh or Shared.Caldrith
	if screen then
		screen:Destroy()
	end
	local form = who.Forms[stage]
	local root, gui = UI.root("Rise", 21)
	screen = gui
	local box = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(560, 420), Position = UDim2.new(0, 46, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Parent = root })
	local late, all = 0, {}
	local function show(o, props, slide)
		late += 0.09
		local to = o.Position
		o.Position = to - UDim2.fromOffset(slide or 60, 0)
		o.Visible = false
		table.insert(all, o)
		Fx.After(late, function()
			if o.Parent then
				o.Visible = true
				UI.tween(o, 0.34, { Position = to }, Enum.EasingStyle.Quart)
			end
		end)
	end
	local left = Enum.TextXAlignment.Left
	show(UI.label(box, who.News and (stage == 1 and "YOU HAVE MET" or COUNT[stage] .. " AWAKENING") or COUNT[stage] .. " EVOLUTION", 22, UDim2.fromOffset(0, 0), UDim2.fromOffset(520, 28), look.core, left, 3))
	show(UI.text({ Parent = box, Text = form.title, Size = UDim2.fromOffset(540, 66), Position = UDim2.fromOffset(0, 28), TextXAlignment = left, MaxSize = 60 }, 4.5))
	local rule = new("Frame", { BackgroundColor3 = look.hue, BorderSizePixel = 0, Size = UDim2.fromOffset(420, 4), Position = UDim2.fromOffset(2, 100), Parent = box })
	new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = rule })
	show(rule, nil, 200)
	show(UI.label(box, form.gain, 21, UDim2.fromOffset(0, 110), UDim2.fromOffset(520, 28), WHITE, left, 3))
	local y = 152
	local function row(icon, c1, c2, kind, name)
		local r = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(520, 56), Position = UDim2.fromOffset(0, y), Parent = box })
		UI.emblem(r, icon, c1, c2, 50, UDim2.fromOffset(2, 3))
		UI.label(r, kind, 15, UDim2.fromOffset(66, 4), UDim2.fromOffset(440, 20), look.core, left, 2.5)
		UI.label(r, name, 25, UDim2.fromOffset(66, 22), UDim2.fromOffset(440, 32), WHITE, left, 3)
		show(r)
		y += 60
	end
	for _, n in ipairs(who.News and who.News[stage] or {}) do -- { kind, name, a picture }
		row(n[3], form.c1, form.c2, n[1], n[2])
	end
	for _, slot in ipairs(who.News and {} or { "E", "Q", "T" }) do
		local t = who.Skills[stage][slot]
		if t then
			row(UI.Icons.Tech[t.id], t.c1, t.c2, "NEW TECHNIQUE", t.name)
		end
	end
	if not who.News then
		row(UI.Icons.UltArt[form.look], form.c1, form.c2, "NEW ULTIMATE", who.Ults[stage].name)
	end
	Fx.After(life, function()
		for _, o in ipairs(all) do
			if o.Parent then
				UI.tween(o, 0.25, { Position = o.Position - UDim2.fromOffset(700, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
		end
		Fx.After(0.3, function()
			gui:Destroy()
			if screen == gui then
				screen = nil
			end
		end)
	end)
end

-- What only this evolution has around it -------------------------------------------------------------------------------
local OWN = {
	function() end,
	function(x, look, foot, life) -- the ring of thorns opens like a flower
		for i = 1, x.low and 5 or 9 do
			local p = polar(foot, i / 9 * pi * 2 + 0.2, 17)
			if (p - foot):Dot(x.dir) < 9 then
				K.thorn(p, rnd(11, 17), i % 2 == 0 and look.core or look.hue, 0.24, life, { face = foot, lean = function(t) return 0.3 - 0.75 * smooth(span(t, 0.1, 0.9)) end })
			end
		end
	end,
	function(x, look, foot, life) -- a small dying sun, and what falls round it
		local p = foot + UP * look.tall * 1.12 - x.dir * 9
		local h = U.model("darksun", 13)
		h.tint(look.hue, 1)
		U.actor(h, life, function(_, a)
			local t = a * life
			h.mid(CFrame.new(p) * CFrame.Angles(t * 0.5, t * 0.8, 0), math.max(0.03, out(span(t, 0.1, 0.6)) * (1 - span(t, life - 0.3, life))))
		end)
		U.sprite(p, F.blackhole, look.hue, 34, 38, life, { bright = 3, hold = 0.95, z = 2, full = true })
		for i = 0, 3 do
			x.at(RISE + 0.2 + i * 0.16, function()
				K.ribbon(p - UP * 6, 42 - i * 4, i % 2 == 0 and look.hue or look.core, i * 97, 0.55, { alpha = 0.1, z = -4 })
			end)
		end
	end,
	function(x, look, foot) -- the swords it swore on, all at once
		for i = 1, x.low and 7 or 15 do
			local p = polar(foot, i * 2.4, 12 + (i * 7) % 24)
			if (p - foot):Dot(x.dir) < 10 then
				K.sword("vowsword", p, rnd(15, 22), i % 4 == 0 and look.core or look.hue, { wait = 0.05 + i * 0.035, fall = 0.14, stay = 2.7, high = 60, sink = 0.2, quiet = i % 3 ~= 0, land = function()
					U.ground(p, F.fissure, look.hue, 7, 12, 1.2, { bright = 2 })
					x.shake(0.3)
				end })
			end
		end
	end,
	function(x, look, foot, life) -- the halo whole again, a sun behind it that gives no light, and day
		local p = foot + UP * 27 - x.dir * 24
		local h = U.model("darksun", 34)
		h.tint(look.hue, 1)
		U.actor(h, life, function(_, a)
			local t = a * life
			h.mid(CFrame.new(p) * CFrame.Angles(t * 0.2, t * 0.3, 0), math.max(0.03, out(span(t, 0, 0.7))), span(t, life - 0.3, life))
		end)
		U.sprite(p, V.glow, rgb(255, 60, 40), 96, 116, life, { bright = 2, alpha = 0.15, hold = 0.9, z = -14, full = true })
		K.wheel(76, look.hue, life, function()
			return facing(p + x.dir * 7, x.dir)
		end, { turn = 0.5, appear = 0.8 })
		K.cubes(x.low and 4 or 10, 2.6, look.hue, life, function(i, t)
			return CFrame.new(at(x, -4 - (i % 4) * 6, (i % 2 == 0 and 1 or -1) * (17 + (i * 5) % 14), t * (3 + i % 3 * 1.4) + (i % 4) * 4))
		end)
		U.rising(foot, 30, life - 0.6, { tex = V.petal, c1 = WHITE, c2 = look.hue, rate = 22, size = 1.6, speed = 7, life = 2, gravity = 3 })
	end,
}

function Rise.Play(x)
	local stage, life = x.stage, x.time
	local was, look = LOOKS[stage - 1], LOOKS[stage]
	local o, dir = x.origin, x.dir
	local foot = o - dir * (4 + look.tall * 0.22) -- where it stands: right behind him
	local function hush(s)
		if x.mine then
			Sound.Hush(s)
		end
	end
	x.anim("command", 0.7)
	x.sound("awakenRise", 1.1 - stage * 0.06, 0.8)
	x.grade({ tint = WHITE:Lerp(look.core, 0.3), sat = 0.05, bright = -0.08, contrast = 0.22, dim = 0.3, clear = true })
	K.World(x, was.sky, 0, life - 0.1, { r = 90 + stage * 10, fadeOut = 0.4, at = o, shift = function(t)
		return was.sky:Lerp(K.BLACK, span(t, BREAK - 0.1, BREAK + 0.1)):Lerp(look.sky, span(t, RISE, RISE + 0.12))
	end })

	-- 1. What it was. Light comes out of it, first one crack, then everywhere
	local high = was.tall
	local old = U.giant(x, high, BREAK + 0.06, function(t)
		local k = span(t, 0.3, BREAK)
		return facing(foot + UP * (0.6 + k * 1.6) + x.right * math.sin(t * 70) * 0.28 * k * k, dir)
	end, { stage = stage - 1, appear = 0.25 })
	x.at(0.3, function()
		old.act("ward", 0.6)
	end)
	U.ground(o, F.vortex, was.hue, 14, 34, BREAK, { spin = 500, bright = 1.8, res = 512 })
	U.gather(foot + UP * high * 0.55, 24, BREAK - 0.1, { c1 = look.core, c2 = look.hue, rate = x.low and 30 or 90 })
	local cracks = x.low and 5 or 11
	for i = 1, cracks do
		x.at(0.35 + (i / cracks) ^ 0.7 * (BREAK - 0.5), function()
			local p = foot + UP * high * rnd(0.25, 0.95) + x.right * rnd(-0.26, 0.26) * high + dir * 1.6
			local d = (UP * rnd(-1, 1) + x.right * rnd(-1, 1)).Unit
			local q = p + d * high * rnd(0.1, 0.2)
			U.line(p, q, 0.14, look.core, BREAK - x.t, { draw = 0.15, hold = 0.95 })
			U.line(q, q + (d + x.right * rnd(-1, 1)).Unit * high * 0.12, 0.1, look.hue, BREAK - x.t, { draw = 0.3, hold = 0.95 })
			K.glint(p, 5 + i * 0.5, look.core, 0.24, { z = 3 })
			x.shake(0.15 + i * 0.05)
			x.sound("click", 0.6 + i * 0.05, 0.35)
		end)
	end
	x.at(0.7, function()
		x.sound("riser", 1.5, 0.8)
	end)

	-- 2. It breaks
	x.at(BREAK, function()
		local p = foot + UP * high * 0.55
		x.impact(0.13, "shatter", p)
		K.burst(p, high * 3.4, look.hue, 0.5, { z = 3 })
		K.splinters(p, 2.4, x.low and 10 or 26, 90, look.core, look.hue, { spread = 180, life = 0.7 })
		K.smoke(p, 7, 8, { speed = 40, spread = 180 })
		x.sound("ult_boom", 1.1, 0.8)
		x.shake(2.4)
	end)
	x.at(BREAK + 0.1, function()
		hush(0.42)
		K.eyes(foot + UP * look.tall * 0.8, look.tall * 0.62, look.core, RISE - BREAK, { z = 4 })
	end)

	-- 3. What it is
	x.at(RISE, function()
		local rest = life - RISE
		x.anim("raiseSky", 0.5)
		local g = U.giant(x, look.tall, rest - 0.1, function(t)
			return facing(foot + UP * (0.6 - (1 - out(span(t, 0, 0.5))) * look.tall * 0.4 + math.sin(t * 1.7) * 0.4), dir)
		end, { appear = 0.1 })
		g.act(look.act, 0.7)
		x.at(RISE + 0.12, function()
			x.impact(0.15, stage >= 5 and "last" or stage == 4 and "ink" or "burst", foot + UP * look.tall * 0.5)
		end)
		K.pillar(foot - dir * 6, 60 + stage * 26, 14 + stage * 5, look.hue, 0.9, { core = look.core, z = -6 })
		K.burst(foot + UP * look.tall * 0.5, look.tall * 4.4, look.hue, 0.65, { z = -10 })
		K.splat(foot, 14 + stage * 5, look.hue, 0.9)
		K.crack(o, 14 + stage * 6, look.hue, rest - 0.4)
		K.seal(o, 12 + stage * 4, look.hue, rest, { spin = 90, from = 0.2, hold = 0.9 })
		for i = 0, 1 + math.floor(stage / 2) do
			Fx.After(i * 0.1, function()
				U.ground(o, STILL.shock, i % 2 == 0 and look.hue or look.core, 14, 60 + stage * 16, 0.6, { still = true, res = 1024, bright = 2.4, y = 0.6 + i * 0.2 })
			end)
		end
		U.rising(foot, 10 + stage * 2, rest - 0.5, { tex = V.gleam, c1 = look.core, c2 = look.hue, rate = 14 + stage * 4, size = 1.1, speed = 9, life = 1.2 })
		OWN[stage](x, look, foot, rest - 0.05)
		x.flash(look.core, 0.6, 0.2)
		x.shake(1.6 + stage * 0.4)
		x.sound("awakenUp", 1.15 - stage * 0.06, 0.9)
		x.sound("fin_" .. Varekh.Forms[stage].voice, 0.9, 0.8)
		if stage >= 4 then
			x.sound("burst_out", 0.8, 0.7)
		end
		K.Punch(12, 0.5)
		K.Lines(look.core, 0.5, 1)
		-- one blow, to show that it can
		x.at(RISE + 1.7, function()
			g.act(stage >= 4 and "smash" or "strike1", 0.9)
		end)
		x.at(RISE + 2.05, function()
			K.glint(foot + UP * look.tall * 0.9 + dir * 5, look.tall * 1.2, look.core, 0.4, { z = 4 })
			K.ribbon(foot + UP * look.tall * 0.5 + dir * 6, look.tall * 1.7, look.hue, -20, 0.55, { alpha = 0.05 })
			x.sound("swing_3", 0.7, 0.7)
			x.shake(0.8)
		end)
	end)
	x.at(RISE + 0.75, function()
		Rise.Words(Varekh, stage, look, life - RISE - 1.25)
	end)

	-- the figure on the right, its name on the left
	local d1, d2 = high, look.tall
	K.Film(x, {
		{ 0, 0.8, function(a) return cam(at(x, d1 * 0.95 - a * 1.5, 3 - a * 2, 1.6), foot + UP * d1 * (0.42 + 0.08 * a), 5 - 5 * a), 62 end, true },
		{ 0.8, BREAK + 0.12, function(a) return cam(at(x, d1 * 0.7 - a * 3, -4, d1 * 0.6), foot + UP * d1 * 0.62, -7 + 4 * a), 56 - 10 * a end, true },
		{ BREAK + 0.12, RISE, function(a) return cam(at(x, d2 * 1.1 - a * 2, 0, d2 * 0.5), foot + UP * d2 * 0.78), 58 - 6 * a end, true },
		{ RISE, RISE + 0.7, function(a) return cam(at(x, d2 * 1.25 + out(a) * d2 * 0.35, -d2 * 0.3 + a * 2, 2), foot + UP * d2 * (0.4 + 0.25 * smooth(a)), -8 + 6 * a), 74 end, true },
		{ RISE + 0.7, life, function(a) return cam(at(x, d2 * (1.22 - a * 0.14), -d2 * (0.1 - a * 0.3), 2 + d2 * 0.1), foot + UP * d2 * 0.55 + x.right * d2 * 0.46, 1 - 2 * a), 66 end, true },
	})
end

return Rise
