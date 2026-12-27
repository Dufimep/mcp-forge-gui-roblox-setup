-- StarterPlayer.StarterPlayerScripts.Client.BossFx (ModuleScript)
-- The theatre of a fight: ground that is about to go off and what bursts out of it, a boss's entrance, change of phase
-- and fall (camera, letterbox, name card), its aura, and the player's own great moments: perfect parry, flash step, Break.
-- Marks run on the real clock, like the server; everything that flies runs on the Fx clock.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Bosses = require(ReplicatedStorage.Shared.Bosses)
local Forge = require(ReplicatedStorage.Shared.Forge)
local State = require(script.Parent.State)
local Sound = require(script.Parent.Sound)
local K = require(script.Parent.UIKit)
local Fx = require(script.Parent.Fx)
local U = require(script.Parent.UltKit)
local Epic = require(script.Parent.Epic)
local Night = require(script.Parent.Night)
local BossAnim = require(script.Parent.BossAnim)
local Cosmetics = require(script.Parent.Cosmetics)
local C, new = K.C, K.new
local V = U.V

local BossFx = {}
local me = Players.LocalPlayer
local folder = workspace:WaitForChild("ClientFx")
local rgb = Color3.fromRGB
local WHITE, UP, INK = Color3.new(1, 1, 1), Vector3.yAxis, U.INK
local rnd = U.rnd
local SHOW = Bosses.Show

local THEME = {
	rock = { c1 = rgb(255, 220, 160), c2 = rgb(220, 110, 60), sound = 0.8 },
	fire = { c1 = rgb(255, 214, 110), c2 = rgb(255, 84, 26), sound = 1 },
	bolt = { c1 = rgb(222, 240, 255), c2 = rgb(76, 132, 255), sound = 1.3 },
	fox = { c1 = rgb(244, 206, 255), c2 = rgb(160, 70, 240), sound = 1.15 },
	holy = { c1 = rgb(255, 250, 220), c2 = rgb(255, 190, 70), sound = 1.05 },
	wind = { c1 = rgb(210, 255, 226), c2 = rgb(70, 200, 150), sound = 1.2 },
	leaf = { c1 = rgb(214, 255, 170), c2 = rgb(80, 190, 90), sound = 1.3 },
	ice = { c1 = rgb(232, 250, 255), c2 = rgb(90, 176, 255), sound = 1.4 },
	wave = { c1 = rgb(190, 255, 246), c2 = rgb(30, 150, 214), sound = 0.95 },
	sand = { c1 = rgb(255, 236, 170), c2 = rgb(226, 146, 40), sound = 0.85 },
	spore = { c1 = rgb(190, 255, 220), c2 = rgb(160, 80, 230), sound = 1.2 },
	steam = { c1 = rgb(255, 232, 180), c2 = rgb(255, 124, 44), sound = 0.9 },
	blood = { c1 = rgb(255, 170, 180), c2 = rgb(220, 20, 62), sound = 0.95 },
	prism = { c1 = rgb(150, 244, 255), c2 = rgb(226, 100, 255), sound = 1.5 },
	soul = { c1 = rgb(214, 255, 236), c2 = rgb(50, 226, 150), sound = 1.1 },
	star = { c1 = rgb(255, 246, 200), c2 = rgb(110, 134, 255), sound = 1.35 },
	void = { c1 = rgb(240, 200, 255), c2 = rgb(150, 40, 236), sound = 0.75 },
}
local DANGER = rgb(255, 46, 42)

local function feet()
	local char = me.Character
	return char and char:GetPivot().Position
end
local function lite()
	return (State.lite or 0) >= 1
end

-- Marked ground ------------------------------------------------------------------------------------------------
-- Plain flat blocks and discs from a pool, moved by one loop. No SurfaceGuis: a hail of twenty marks must not cost frames.
local pool = { box = {}, disc = {} }
local function take(kind)
	local p = table.remove(pool[kind])
	if not p then
		p = Instance.new("Part")
		p.Shape = kind == "disc" and Enum.PartType.Cylinder or Enum.PartType.Block
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material = Enum.Material.Neon
		p.Parent = folder
	end
	return p
end
local function give(kind, p)
	p.CFrame, p.Transparency = CFrame.new(0, -5000, 0), 1
	if #pool[kind] < 70 then
		table.insert(pool[kind], p)
	else
		p:Destroy()
	end
end
local FLAT = CFrame.Angles(0, 0, math.pi / 2)
local function disc(m, color, alpha, r, y)
	local p = take("disc")
	p.Color, p.Transparency = color, alpha
	p.Size = Vector3.new(0.1, r * 2, r * 2)
	p.CFrame = CFrame.new(m.p + UP * (m.y + y)) * FLAT
	table.insert(m.parts, { "disc", p })
	return p
end
local function box(m, color, alpha, w, l, cf)
	local p = take("box")
	p.Color, p.Transparency = color, alpha
	p.Size = Vector3.new(w, 0.1, l)
	p.CFrame = cf
	table.insert(m.parts, { "box", p })
	return p
end

local marks = {}
BossFx.Marks = marks
local count = 0

local function clear(m)
	for _, x in ipairs(m.parts) do
		give(x[1], x[2])
	end
	m.parts = {}
	if m.fall then
		Fx.Free(m.fall[1], m.fall[2])
		Fx.Free(m.fall[3], "bar")
		m.fall = nil
	end
end

-- What comes out of the sky onto a mark, and how long it is in sight.
local DROP = {
	rock = { "chip1", 0.95, Enum.Material.Slate, 9 }, fire = { "bead", 0.8, Enum.Material.Neon, 6 }, fox = { "bead", 0.7, Enum.Material.Neon, 5 },
	holy = { "spike", 0.42, Enum.Material.Neon, 0, 3.6 }, wind = { "spike", 0.32, Enum.Material.Neon, 0, 3 }, leaf = { "spike", 0.32, Enum.Material.Neon, 0, 3 },
	ice = { "spike", 0.6, Enum.Material.Neon, 0, 3 }, wave = { "bead", 0.8, Enum.Material.Neon, 4 }, sand = { "chip2", 0.9, Enum.Material.Slate, 8 }, spore = { "bead", 0.8, Enum.Material.Neon, 3 },
	steam = { "chip1", 0.8, Enum.Material.Neon, 9 }, blood = { "spike", 0.36, Enum.Material.Neon, 0, 3.4 }, prism = { "spike", 0.55, Enum.Material.Neon, 0, 2.8 }, soul = { "bead", 0.7, Enum.Material.Neon, 5 },
	star = { "chip2", 0.8, Enum.Material.Neon, 10 }, void = { "chip1", 0.9, Enum.Material.Neon, 7 },
}
local function falling(m, now)
	local big = m.look == "meteor"
	local d = DROP[m.fx]
	local len = big and 1.4 or 0.55
	local left = m.at - now
	if not d or left > len or left > m.t then
		return
	end
	if not m.fall then
		local t = THEME[m.fx]
		local p, tail = Fx.Part(d[1]), Fx.Part("bar")
		p.Material, tail.Material = d[3], Enum.Material.Neon
		p.Color = d[1] == "chip1" and rgb(120, 100, 96) or t.c1
		tail.Color = t.c2
		p.Transparency, tail.Transparency = 0, 0.35
		-- out of the part of the sky the player is looking at
		local ahead = workspace.CurrentCamera.CFrame.LookVector
		ahead = Vector3.new(ahead.X, 0, ahead.Z)
		ahead = ahead.Magnitude > 0.05 and ahead.Unit * (big and 62 or 24) or Vector3.zero
		m.fall = { p, d[1], tail, ahead.X + rnd(-12, 12), ahead.Z + rnd(-12, 12), rnd(2, 5) }
		if big then
			Sound.Play("gather", 0.7, 0.8)
		end
	end
	local f = m.fall
	local a = 1 - left / len
	local high = (big and 130 or 48) * (1 - a ^ 1.35)
	local size = m.r * d[2] * (big and 1.15 or 1.25)
	local from = Vector3.new(f[4], big and 90 or 48, f[5])
	local at = m.p + UP * (size * 0.3) + from * (high / from.Y)
	local way = from.Unit
	local upright = CFrame.lookAt(at, at + way) * CFrame.Angles(-math.pi / 2, 0, 0)
	if d[5] then -- a blade or a feather, point down
		f[1].Size = Vector3.new(size * 0.5, size * d[5], size * 0.5)
		f[1].CFrame = upright * CFrame.new(0, size * d[5] * 0.5, 0) * CFrame.Angles(math.pi, 0, 0)
	else
		f[1].Size = Vector3.one * size
		f[1].CFrame = CFrame.new(at) * CFrame.Angles(a * f[6], a * d[4], a * 3)
	end
	local long = math.min(high * 0.8 + 1, big and 60 or 26)
	f[3].Size = Vector3.new(size * 0.42, long, size * 0.42)
	f[3].CFrame = upright * CFrame.new(0, long / 2 + size * 0.2, 0)
end

-- What comes out of the ground. heavy: the full picture; otherwise only its bones, for the tenth blast of a volley.
local ERUPT = {}
function ERUPT.rock(p, r, t, heavy)
	local n = heavy and 5 or 2
	for i = 1, n do
		local a = i / n * math.pi * 2 + rnd(-0.3, 0.3)
		Fx.Element.spike(U.polar(p, a, r * rnd(0.25, 0.72)), r * rnd(0.55, 0.85), rgb(150, 132, 126), rgb(92, 78, 82), Enum.Material.Slate)
	end
	Fx.Debris(p, rgb(140, 122, 114), Enum.Material.Slate, heavy and 6 or 3, r * 0.13)
	Fx.Burst(p + UP, { tex = V.smoke, c1 = rgb(214, 196, 176), c2 = rgb(110, 92, 84), emit = 0, bright = 1, size = r * 0.36, grow = 1.6, endSize = r * 0.6, count = heavy and 7 or 4, speed = r * 4, life = 0.8, alpha = 0.3, gravity = 2, drag = 4 })
end
function ERUPT.fire(p, r, t, heavy)
	Fx.Element.pillar(p, r * (heavy and 0.95 or 0.7), t.c1, t.c2)
	if heavy then
		for i = 1, 3 do
			local at = U.polar(p, i * 2.1 + rnd(0, 1), r * 0.6)
			Fx.Shaft(at, r * 1.6, r * 0.5, 0.45, t.c2, { from = 0.25, alpha = 0.15 })
		end
		Fx.Burst(p + UP, { tex = V.flame, c1 = t.c1, c2 = t.c2, size = r * 0.28, count = 9, speed = r * 4.4, life = 0.7, gravity = 16 })
	end
end
function ERUPT.bolt(p, r, t, heavy)
	if heavy then
		U.strike(p, 46, t.c2, 0.3, { wide = math.clamp(r / 8, 0.8, 1.7) })
	else
		Fx.Bolt(p + Vector3.new(rnd(-5, 5), 34, rnd(-5, 5)), p, t.c1, t.c2, 0.24, 1, 2.6)
		Fx.Burst(p + UP, { tex = V.bolt, c1 = WHITE, c2 = t.c2, size = 1.7, count = 6, speed = 34, life = 0.35 })
	end
end
function ERUPT.fox(p, r, t, heavy)
	Fx.Element.pillar(p, r * (heavy and 0.9 or 0.65), t.c1, t.c2)
	Fx.Sprite(p + UP * r * 0.6, V.crescent, t.c1, r * 0.8, r * 2, 0.36, { spin = 160, rot = rnd(0, 360), bright = 1.8 })
	Fx.Burst(p + UP, { tex = V.petal or V.star, c1 = t.c1, c2 = t.c2, size = 1.2, count = heavy and 8 or 4, speed = 26, life = 0.8, gravity = 4 })
end
function ERUPT.holy(p, r, t, heavy)
	Fx.Element.beam(p, r * (heavy and 0.8 or 0.5), t.c1, t.c2)
	if heavy then
		Fx.Burst(p + UP, { tex = V.star, c1 = WHITE, c2 = t.c2, size = 1.5, count = 9, speed = 34, life = 0.6, gravity = 10 })
	end
end
function ERUPT.wind(p, r, t, heavy)
	U.ground(p, V.crescent, t.c1, r * 0.8, r * 2.2, 0.32, { spin = 220, y = 1 })
	if heavy then
		U.ground(p, V.crescent, t.c2, r * 0.7, r * 2, 0.4, { spin = -200, y = 2.4 })
		Fx.Shaft(p, r * 2, r * 0.9, 0.4, t.c2, { from = 0.3, alpha = 0.3 })
	end
	Fx.Burst(p + UP, { tex = V.leaf, c1 = t.c1, c2 = t.c2, emit = 0.2, size = 1.2, count = heavy and 9 or 5, speed = 30, life = 0.6 })
end
ERUPT.leaf = ERUPT.wind
-- a crown of splinters: ice, crystal, void glass
local function splinters(mat, tex, tone)
	return function(p, r, t, heavy)
		for i = 1, heavy and 5 or 2 do
			local a = i * 1.257 + rnd(-0.3, 0.3)
			Fx.Element.spike(U.polar(p, a, r * rnd(0.2, 0.7)), r * rnd(0.55, 0.95), i % 2 == 0 and t.c1 or t.c2:Lerp(WHITE, tone), t.c2, mat)
		end
		Fx.Burst(p + UP, { tex = V[tex] or V.shard, c1 = WHITE, c2 = t.c2, size = math.min(2.4, r * 0.24), count = heavy and 9 or 4, speed = r * 4.6, life = 0.6, gravity = -26 })
	end
end
ERUPT.ice = splinters(Enum.Material.Neon, "shard", 0.6)
ERUPT.prism = splinters(Enum.Material.Neon, "gleam", 0.3)
ERUPT.void = function(p, r, t, heavy)
	Fx.Element.orb(p + UP * r * 0.35, r * (heavy and 0.9 or 0.6), t.c2:Lerp(INK, 0.4), t.c2, V.shard, true)
	U.ground(p, V.vortex, t.c2, r * 2, r * 0.9, 0.4, { spin = 260, y = 1 })
end
function ERUPT.wave(p, r, t, heavy)
	Fx.Shaft(p, r * (heavy and 2.6 or 1.7), r * 0.9, 0.45, t.c2, { from = 0.2, alpha = 0.15 })
	U.ground(p, V.ripple, t.c1, r * 0.8, r * 2.4, 0.5, { y = 1 })
	Fx.Burst(p + UP, { tex = V.glow, c1 = WHITE, c2 = t.c2, size = r * 0.24, count = heavy and 10 or 5, speed = r * 5, life = 0.7, gravity = -46, dir = UP, spread = 50 })
end
function ERUPT.sand(p, r, t, heavy)
	ERUPT.rock(p, r, t, heavy)
	Fx.Burst(p + UP, { tex = V.smoke, c1 = t.c1, c2 = t.c2, emit = 0.1, bright = 1, size = r * 0.4, grow = 1.5, endSize = r * 0.66, count = heavy and 6 or 3, speed = r * 3.6, life = 0.9, alpha = 0.35, gravity = 3, drag = 4 })
end
function ERUPT.spore(p, r, t, heavy)
	Fx.Burst(p + UP, { tex = V.smoke, c1 = t.c1, c2 = t.c2, emit = 0.7, bright = 1.4, size = r * 0.34, grow = 1.6, endSize = r * 0.6, count = heavy and 8 or 4, speed = r * 2.8, life = 1, alpha = 0.4, gravity = 5, drag = 4 })
	Fx.Burst(p + UP, { tex = V.glow, c1 = WHITE, c2 = t.c1, size = 0.9, count = heavy and 9 or 4, speed = r * 3, life = 1.1, gravity = 6 })
end
function ERUPT.steam(p, r, t, heavy)
	Fx.Element.pillar(p, r * (heavy and 0.8 or 0.55), t.c1, t.c2)
	Fx.Burst(p + UP, { tex = V.smoke, c1 = rgb(255, 250, 240), c2 = rgb(190, 180, 176), emit = 0.3, bright = 1, size = r * 0.4, grow = 1.6, endSize = r * 0.7, count = heavy and 6 or 3, speed = r * 5, life = 0.8, alpha = 0.35, dir = UP, spread = 36, drag = 3 })
end
function ERUPT.blood(p, r, t, heavy)
	for i = 0, heavy and 2 or 1 do
		Fx.Flat(CFrame.new(p + UP * (2 + i * 2)) * CFrame.Angles(rnd(-0.7, 0.7), rnd(0, 6), rnd(-0.7, 0.7)), V.slash, i == 0 and t.c1 or t.c2, r * 1.2, r * 2.2, 0.26, { spin = 160 })
	end
	Fx.Burst(p + UP, { tex = V.shard, c1 = t.c1, c2 = t.c2, size = 1.6, count = heavy and 9 or 5, speed = 40, life = 0.5, gravity = -30 })
end
function ERUPT.soul(p, r, t, heavy)
	Fx.Element.pillar(p, r * (heavy and 0.8 or 0.55), t.c1, t.c2)
	Fx.Sprite(p + UP * r * 0.7, V.vortex, t.c1, r * 0.8, r * 2, 0.4, { spin = -200, bright = 1.7 })
end
function ERUPT.star(p, r, t, heavy)
	Fx.Element.star(p, r * (heavy and 0.8 or 0.5), t.c1, t.c2)
end

local recent, lastSound, load = {}, 0, 0
local function weight()
	-- how many blasts went off in the last fifth of a second
	local now = os.clock()
	for i = #recent, 1, -1 do
		if now - recent[i] > 0.22 then
			table.remove(recent, i)
		end
	end
	table.insert(recent, now)
	return #recent
end
local function boom(theme, pitch, volume, at)
	local now = os.clock()
	if now - lastSound < 0.07 then
		return
	end
	lastSound = now
	local f = feet()
	local d = f and (f - at).Magnitude or 60
	Sound.Play("slam", pitch * THEME[theme].sound, volume * math.clamp(1.15 - d / 120, 0.2, 1))
end

function BossFx.Erupt(theme, p, r, big)
	theme = ERUPT[theme] and theme or "rock"
	local t = THEME[theme]
	local n = weight()
	local heavy = n <= (lite() and 2 or 3)
	if n > 8 then
		-- a carpet of blasts: a flash each is enough
		Fx.Burst(p + UP, { tex = V.streak, c1 = t.c1, c2 = t.c2, size = 2.4, count = 5, speed = 50, life = 0.3, gravity = 0, drag = 6 })
		return
	end
	U.ground(p, V.ring, t.c2, r, r * 2.7, 0.36, { y = 0.7 })
	if heavy then
		U.ground(p, V.fissure, t.c1, r * 1.3, r * 1.9, 1.1, { hold = 0.4, y = 0.5, cool = t.c2:Lerp(INK, 0.75) })
		Fx.Burst(p + UP * 1.5, { tex = V.streak, c1 = WHITE, c2 = t.c1, size = math.min(4.5, r * 0.34), count = 9, speed = math.min(130, r * 10), life = 0.3, gravity = 0, drag = 8, z = 1, ink = true })
	end
	ERUPT[theme](p, r, t, heavy)
	local f = feet()
	if f and heavy then
		local d = (f - p).Magnitude
		if d < r * 3.2 then
			Fx.Shake((big and 1.9 or 0.8) * math.clamp(1.4 - d / (r * 3.2), 0.3, 1))
		end
	end
	boom(theme, big and 0.8 or 1.1, big and 0.6 or 0.32, p)
	if big and heavy then
		Epic.Blow(p, { style = theme, c1 = t.c1, c2 = t.c2, r = math.clamp(r * 0.6, 7, 14), power = r >= 18 and 2 or 1 })
	end
end

-- A strip goes off from one end to the other.
local function sweep(m)
	local t = THEME[m.fx]
	local n = weight()
	local heavy = n <= (lite() and 2 or 3)
	local from, to = m.p + UP * 1.6, m.p + m.d * m.l + UP * 1.6
	if m.fx == "bolt" then
		Fx.Bolt(from + UP * 2, to + UP * 2, t.c1, t.c2, 0.26, heavy and 1.7 or 1, 2.4)
	else
		Fx.Ray(from, to, m.w * 3.4, t.c2, 0.34, { draw = 0.3, hold = 0.35, bright = 1.8 })
		Fx.Ray(from, to, m.w * 1.2, WHITE, 0.26, { draw = 0.3, hold = 0.3, bright = 2.4 })
	end
	if heavy and not Fx.Low() then
		-- what comes out of its mouth or along its blade is a torrent, not a stripe
		local fire = m.fx == "fire"
		if m.fx ~= "bolt" then
			U.current(function(a)
				return from:Lerp(to, a)
			end, 0.42, { film = fire and U.F.aura or U.F.stream, size = m.w * 4.4, n = 5, lag = 0.09, c1 = t.c1, c2 = t.c2, flip = fire, bright = 2.2 })
		end
		U.sprite(from, U.F.vortex, t.c1, m.w * 2.4, m.w * 5, 0.4, { bright = 2.2, spin = 200 })
	end
	local step = heavy and 13 or 26
	local count2 = math.min(heavy and 5 or 2, math.floor(m.l / step))
	for i = 1, count2 do
		Fx.After(i * 0.028, function()
			local p = m.p + m.d * (m.l * (i - 0.35) / count2)
			if heavy and i % 2 == 1 then
				ERUPT[m.fx](p, m.w * 1.15, t, false)
			else
				Fx.Burst(p + UP, { tex = m.fx == "fire" and V.flame or V.streak, c1 = t.c1, c2 = t.c2, size = m.w * 0.5, count = 5, speed = 34, life = 0.35, gravity = 8 })
			end
		end)
	end
	boom(m.fx, 1.25, 0.28, m.p + m.d * m.l * 0.5)
	local f = feet()
	if f and heavy then
		local off = Vector3.new(f.X - m.p.X, 0, f.Z - m.p.Z)
		if (off - m.d * math.clamp(off:Dot(m.d), 0, m.l)).Magnitude < m.w * 3 then
			Fx.Shake(0.9)
		end
	end
end

-- A shockwave rolling outwards: a crest of light and stones to jump over.
local function roll(m)
	local t = THEME[m.fx]
	local life = m.r / m.s
	local at = m.p
	U.ground(at, V.ring, t.c2, 4, m.r * 2.32, life, { linear = true, hold = 0.82, y = 0.7, res = lite() and 256 or 512, bright = 1.9 })
	if not lite() then
		U.ground(at, V.ring, WHITE, 2, m.r * 2.26, life, { linear = true, hold = 0.7, y = 2.2, alpha = 0.35 })
	end
	local n = lite() and 12 or 22
	local kinds, parts = { "spike", "chip1" }, {}
	for i = 1, n do
		local kind = kinds[i % 2 + 1]
		local p = Fx.Part(kind)
		p.Material = m.fx == "rock" and Enum.Material.Slate or Enum.Material.Neon
		p.Color = m.fx == "rock" and rgb(150, 128, 118) or t.c1:Lerp(t.c2, rnd(0.3, 0.9))
		p.Transparency = 0.05
		parts[i] = { p, kind, i / n * math.pi * 2, rnd(0.75, 1.25), rnd(0, 6) }
	end
	Fx.Run(life, function(a)
		local r = m.r * a
		local fade = math.max(0, (a - 0.86) / 0.14)
		local wide = math.clamp(r * 0.24, 1.6, 5.5)
		for i, x in ipairs(parts) do
			local p = x[1]
			local h = 3.6 * x[4] * (1 - fade) * (0.8 + 0.2 * math.sin(a * 60 + x[5]))
			p.Size = Vector3.new(wide, math.max(0.1, h), 1.7)
			p.CFrame = CFrame.new(at + Vector3.new(math.cos(x[3]) * r, h * 0.42 + 0.3, math.sin(x[3]) * r)) * CFrame.Angles(0, -x[3] + math.pi / 2, 0) * CFrame.Angles(-0.35, 0, 0)
			p.Transparency = 0.05 + 0.95 * fade
		end
	end, function()
		for _, x in ipairs(parts) do
			Fx.Free(x[1], x[2])
		end
	end)
	Fx.Shake(0.7)
	boom(m.fx, 0.7, 0.4, at)
end

local function land(m)
	if m.k == "line" then
		sweep(m)
	elseif m.k == "wave" then
		roll(m)
	elseif m.k == "ring" then
		local t = THEME[m.fx]
		U.ground(m.p, V.ring, t.c1, m.n * 2.1, m.r * 2.5, 0.5, { res = 512, y = 0.8, bright = 1.9 })
		for i = 1, lite() and 5 or 9 do
			ERUPT[m.fx](U.polar(m.p, i * 0.7, (m.n + m.r) / 2 + rnd(-6, 6)), 7, t, i <= 2)
		end
		Fx.Shake(1.4)
		boom(m.fx, 0.75, 0.6, m.p)
	elseif m.k == "safe" then
		local t = THEME[m.fx]
		BossFx.Screen(t.c1, 0.55, 0.5)
		U.ground(m.p, V.burst, t.c2, 20, m.r * 2.6, 0.7, { res = 512, spin = 20, y = 0.8 })
		for i = 1, lite() and 6 or 12 do
			local at = U.polar(m.p, i * 2.4, m.r * math.sqrt(i / 12) * 0.95)
			local ok = true
			for _, s in ipairs(m.spots) do
				ok = ok and (at - s.p).Magnitude > s.r + 4
			end
			if ok then
				ERUPT[m.fx](at, 9, t, i <= 3)
			end
		end
		Fx.Shake(2)
		boom(m.fx, 0.6, 0.8, m.p)
	else
		BossFx.Erupt(m.fx, m.p, m.r, m.r >= 12)
	end
end

local function mark(z)
	count += 1
	z.fx = THEME[z.fx] and z.fx or "rock"
	local t = THEME[z.fx]
	local m = { k = z.k, p = z.p, r = z.r, n = z.n, d = z.d, l = z.l, w = z.w, s = z.s, spots = z.spots, fx = z.fx, look = z.look, t = math.max(0.05, z.t), at = os.clock() + z.t, y = 0.56 + count % 9 * 0.014, parts = {} }
	local hue = DANGER:Lerp(t.c2, 0.28)
	local hot = DANGER:Lerp(rgb(255, 170, 70), 0.55)
	if z.k == "line" then
		local cf = CFrame.lookAt(z.p, z.p + z.d)
		m.cf = cf
		m.outer = box(m, hue, 0.74, z.w * 2, z.l, cf * CFrame.new(0, m.y, -z.l / 2))
		m.inner = box(m, hot, 0.5, z.w * 2, 0.1, cf * CFrame.new(0, m.y + 0.05, 0))
		if #marks < 9 then
			for side = -1, 1, 2 do
				box(m, rgb(255, 214, 190), 0.25, 0.35, z.l, cf * CFrame.new(side * z.w, m.y + 0.08, -z.l / 2))
			end
		end
	elseif z.k == "ring" then
		m.outer = disc(m, hue, 0.72, z.r, 0)
		m.inner = disc(m, hot, 0.55, z.n, 0.05)
		disc(m, rgb(70, 255, 190), 0.45, z.n, 0.12)
		disc(m, rgb(24, 92, 84), 0.35, z.n - 0.9, 0.17)
	elseif z.k == "wave" then
		m.outer = disc(m, hue, 0.7, 7, 0)
		m.inner = disc(m, hot, 0.4, 1, 0.05)
	elseif z.k == "safe" then
		m.outer = disc(m, hue, 0.8, z.r, 0)
		m.inner = disc(m, hot, 0.62, 1, 0.05)
		for _, s in ipairs(z.spots) do
			local at = { p = s.p, y = m.y, parts = m.parts }
			disc(at, rgb(255, 250, 214), 0.15, s.r, 0.14)
			disc(at, rgb(80, 235, 255), 0.25, s.r - 0.8, 0.2)
			Fx.Shaft(s.p, 54, s.r * 2.1, z.t, rgb(150, 240, 255), { from = 0.9, hold = 0.9, alpha = 0.35 })
		end
		State.Emit("Hint", "STAND IN THE LIGHT", rgb(130, 240, 255), z.t)
	else
		m.outer = disc(m, hue, 0.72, z.r, 0)
		m.inner = disc(m, hot, 0.48, 0.1, 0.05)
		if #marks < 9 then
			-- a bright rim: a pale disc with the marked one on top
			local rim = disc(m, rgb(255, 210, 186), 0.5, z.r + 0.4, -0.05)
			m.rim = rim
		end
	end
	table.insert(marks, m)
end

function BossFx.Zones(list)
	for _, z in ipairs(list) do
		mark(z)
	end
end
function BossFx.Off()
	for i = #marks, 1, -1 do
		clear(marks[i])
		marks[i] = nil
	end
end
function BossFx.Hold(seconds)
	for _, m in ipairs(marks) do
		m.at += seconds
	end
end

local function stepMarks(now)
	for i = #marks, 1, -1 do
		local m = marks[i]
		local a = 1 - (m.at - now) / m.t
		if a >= 1 then
			table.remove(marks, i)
			clear(m)
			local ok, err = pcall(land, m)
			if not ok then
				warn("[BossFx]", err)
			end
		else
			a = math.max(0, a)
			-- fills up, and blinks white in the last moment: now is the time to parry or jump
			local last = m.at - now < 0.16
			local pulse = 0.09 * math.sin(now * (10 + 16 * a))
			m.outer.Transparency = (m.k == "safe" and 0.78 or 0.72) - 0.16 * a - pulse
			local inner = m.inner
			if m.look then
				falling(m, now)
			end
			if last ~= m.last then
				m.last = last
				inner.Color = last and ((m.r or 0) > 10 and rgb(255, 170, 90) or rgb(255, 232, 196)) or inner.Color
			end
			if m.k == "line" then
				inner.Size = Vector3.new(m.w * 2, 0.1, math.max(0.1, m.l * a))
				inner.CFrame = m.cf * CFrame.new(0, m.y + 0.05, -m.l * a / 2)
			else
				local r = m.k == "ring" and m.n + (m.r - m.n) * a or (m.k == "wave" and 7 or m.r) * a
				inner.Size = Vector3.new(0.1, r * 2, r * 2)
			end
		end
	end
end

-- Screen: letterbox, name card, flash ----------------------------------------------------------------------------------
local ui = {}
local function u2(a, b, c, d)
	return UDim2.new(a, b, c, d)
end
local function build()
	local root = K.root("BossShow", 19)
	ui.root = root
	ui.flash = new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 1, Size = u2(1, 4, 1, 4), Position = UDim2.fromOffset(-2, -2), ZIndex = 1, Parent = root })
	ui.top = new("Frame", { BackgroundColor3 = rgb(10, 6, 24), Size = u2(1, 4, 0, 84), Position = u2(0, -2, 0, -90), ZIndex = 4, Parent = root })
	ui.bottom = new("Frame", { BackgroundColor3 = rgb(10, 6, 24), Size = u2(1, 4, 0, 84), Position = u2(0, -2, 1, 6), ZIndex = 4, Parent = root })
	local card = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(980, 230), Position = u2(0.5, 0, 0.66, 0), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, Parent = root })
	ui.card = card
	ui.scale = new("UIScale", { Parent = card })
	ui.brush = new("ImageLabel", { BackgroundTransparency = 1, Image = V.brush, ImageColor3 = rgb(24, 10, 34), ImageTransparency = 0.1, Size = u2(0.86, 0, 0.72, 0), Position = u2(0.5, 0, 0.4, 0), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6, Parent = card })
	ui.sub = K.label(card, "", 24, u2(0, 0, 0, 14), u2(1, 0, 0, 30), C.gold, nil, 3)
	ui.sub.ZIndex = 9
	ui.name = K.text({ Parent = card, Text = "", Size = u2(0.94, 0, 0, 84), Position = u2(0.03, 0, 0, 44), MaxSize = 74, ZIndex = 9 }, 5)
	ui.line = K.label(card, "", 26, u2(0, 0, 0, 142), u2(1, 0, 0, 36), WHITE, nil, 3, Enum.Font.GothamBold)
	ui.line.ZIndex = 9
	-- one light for every phase
	ui.pips = {}
	local row = new("Frame", { BackgroundTransparency = 1, Size = u2(1, 0, 0, 16), Position = u2(0, 0, 0, 190), ZIndex = 9, Parent = card })
	K.list(row, Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	for i = 1, 4 do
		local p = new("Frame", { BackgroundColor3 = C.gold, Size = UDim2.fromOffset(42, 9), LayoutOrder = i, ZIndex = 9, Parent = row })
		K.corner(p, 5)
		K.stroke(p, C.ink, 2)
		ui.pips[i] = p
	end
	-- one big word in the middle of the fight: PERFECT, BREAK
	ui.word = K.text({ Parent = root, Text = "", Size = UDim2.fromOffset(700, 86), Position = u2(0.5, 0, 0.3, 0), AnchorPoint = Vector2.new(0.5, 0.5), MaxSize = 72, ZIndex = 8, Visible = false }, 5)
	ui.wordScale = new("UIScale", { Parent = ui.word })
	ui.wordStroke = ui.word:FindFirstChildOfClass("UIStroke")
end

function BossFx.Screen(color, alpha, life)
	ui.flash.BackgroundColor3 = color
	Fx.Run(life, function(a)
		ui.flash.BackgroundTransparency = 1 - alpha * (1 - a)
	end, function()
		ui.flash.BackgroundTransparency = 1
	end)
end

local wordN = 0
function BossFx.Word(text, color, seconds, size)
	wordN += 1
	local n = wordN
	ui.word.Text, ui.word.TextColor3, ui.word.Visible = text, color, true
	size = size or 1
	seconds = seconds or 0.8
	local t0 = os.clock()
	task.spawn(function()
		while n == wordN do
			local a = (os.clock() - t0) / seconds
			if a >= 1 then
				ui.word.Visible = false
				return
			end
			local pop = a < 0.12 and 2.1 - 1.1 * a / 0.12 or 1 + 0.08 * a
			ui.wordScale.Scale = pop * size
			local fade = math.max(0, (a - 0.65) / 0.35)
			ui.word.TextTransparency, ui.wordStroke.Transparency = fade, fade
			ui.word.Rotation = -4 * (1 - math.min(1, a / 0.12))
			RunService.RenderStepped:Wait()
		end
	end)
end

local cardN = 0
local function card(sub, name, line, color, seconds, phase, of, delay)
	cardN += 1
	local n = cardN
	task.delay(delay or 0, function()
		if n ~= cardN then
			return
		end
		ui.sub.Text, ui.name.Text, ui.line.Text = sub or "", name, line and ("\"" .. line .. "\"") or ""
		ui.name.TextColor3 = color
		for i, p in ipairs(ui.pips) do
			p.Visible = of ~= nil and i <= of
			p.BackgroundColor3 = i < (phase or 1) and rgb(70, 60, 92) or i == phase and color or rgb(214, 208, 232)
		end
		ui.card.Visible = true
		ui.scale.Scale = 1.7
		K.tween(ui.scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(seconds, function()
			if n == cardN then
				K.tween(ui.scale, 0.16, { Scale = 0 })
				task.wait(0.18)
				if n == cardN then
					ui.card.Visible = false
				end
			end
		end)
	end)
end

-- Camera ------------------------------------------------------------------------------------------------------------------
local shot -- { t0, len, path, fov, back }
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local function open(look, pos)
	params.FilterDescendantsInstances = { me.Character, folder, workspace:FindFirstChild("Live") }
	local hit = workspace:Raycast(look, pos - look, params)
	return hit and hit.Instance.Transparency < 0.9 and look + (hit.Position - look) * 0.92 or pos
end
local function letterbox(on)
	State.Emit("UltCutin", on)
	K.tween(ui.top, 0.24, { Position = u2(0, -2, 0, on and -4 or -90) }, on and Enum.EasingStyle.Back or Enum.EasingStyle.Quad)
	K.tween(ui.bottom, 0.24, { Position = u2(0, -2, 1, on and -80 or 6) }, on and Enum.EasingStyle.Back or Enum.EasingStyle.Quad)
end
local function endShot()
	if not shot then
		return
	end
	local s = shot
	shot = nil
	State.showing = false
	RunService:UnbindFromRenderStep("GuardianShow")
	s.lamp:Destroy()
	for p in pairs(s.ghosted) do
		p.LocalTransparencyModifier = 0
	end
	local cam = workspace.CurrentCamera
	if s.camera and cam.CameraType == Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Custom
		cam.FieldOfView = s.fov
	end
	if not State.casting then
		letterbox(false)
	end
end
BossFx.EndShot = endShot

-- path(a, t) -> camera position, what it looks at, field of view. The last 0.4 seconds glide back behind the player.
-- One key light follows the camera so the star of the scene is never a black shape against a dark sky.
local function shoot(len, path, glow, range)
	if State.casting or State.data and State.data.settings.ultCam == false or shot then
		return false
	end
	local char = me.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false
	end
	local cam = workspace.CurrentCamera
	local s = { t0 = os.clock(), len = len, camera = true, fov = Epic.Settle(), off = hrp.CFrame.Position - cam.CFrame.Position, rot = cam.CFrame.Rotation }
	shot = s
	State.showing = true
	Cosmetics.Hide(me, len - 0.35)
	local lamp = Instance.new("Part")
	lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.Transparency = true, false, false, false, 1
	lamp.Size = Vector3.one * 0.2
	lamp.CFrame = CFrame.new(0, -4000, 0)
	s.lamp = lamp
	new("PointLight", { Color = glow:Lerp(WHITE, 0.55), Range = range, Brightness = 3.4, Shadows = false, Parent = lamp })
	lamp.Parent = folder
	s.ghosted = {}
	cam.CameraType = Enum.CameraType.Scriptable
	letterbox(true)
	RunService:BindToRenderStep("GuardianShow", Enum.RenderPriority.Camera.Value + 1, function()
		local t = os.clock() - s.t0
		if t >= len or State.casting or not hrp.Parent then
			endShot()
			return
		end
		local pos, look, fov = path(t / len, t)
		if not pos then
			endShot()
			return
		end
		local cf = CFrame.lookAt(open(look, pos), look)
		local home = CFrame.new(hrp.Position - s.off) * s.rot
		local back = U.smooth(U.span(t, len - 0.42, len))
		local come = Fx.Out(U.span(t, 0, 0.22))
		local at = home:Lerp(cf, come * (1 - back))
		cam.CFrame = at
		lamp.CFrame = CFrame.new(look:Lerp(at.Position, 0.62) + at.UpVector * range * 0.16 + at.RightVector * range * 0.12)
		-- the player must not stand in the picture
		local close = (at.Position - hrp.Position).Magnitude < 11 and back < 0.6
		if close ~= s.close then
			s.close = close
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = close and 1 or 0
					s.ghosted[p] = true
				end
			end
		end
		cam.FieldOfView = s.fov + ((fov or 60) - s.fov) * come * (1 - back)
	end)
	return true
end

local function frontOf(e)
	return CFrame.new(e.pos) * CFrame.Angles(0, e.targetYaw or e.yaw, 0)
end
local function tall(e)
	return e.def.height * (e.big or 1)
end

-- What it roars with: every build has a howl of its own.
-- the pitch each of them speaks at
local VOICE = { mammoth = 0.72, leviathan = 0.8, pharaoh = 1.12, matron = 1.2, furnace = 0.7, count = 1.25, drake = 0.95, boneking = 0.86, roc = 0.9, voidking = 0.62, sentinel = 1.05 }
local ROAR = { biped = "howl", wing = "call", fox = "howl", worm = "howl", hydra = "call" }
function BossFx.Roar(e, seconds)
	Sound.Play("roar_" .. (BossAnim.Kind[e.kind] or "biped"), VOICE[e.kind] or 1, 0.9)
	BossFx.Act(e, ROAR[BossAnim.Kind[e.kind]] or "howl", seconds)
end
function BossFx.Act() end -- Enemies puts the real one here

local function shockOf(e, k)
	local b = Bosses.List[e.kind]
	local h = tall(e)
	local p = e.pos
	U.ground(p, V.ring, b.c2, h * 0.5, h * 5 * k, 0.6, { res = 512, y = 0.8, bright = 1.9 })
	U.ground(p, V.ripple, b.c1, h * 0.4, h * 4 * k, 0.8, { y = 1, alpha = 0.2 })
	Fx.Sprite(p + UP * h * 0.6, V.rays, b.c2, h, h * 3.4 * k, 0.5, { spin = 26, bright = 1.8, z = -2 })
	Fx.Burst(p + UP * 2, { tex = V.smoke, c1 = rgb(206, 192, 190):Lerp(b.c2, 0.3), c2 = rgb(84, 72, 84), emit = 0, bright = 1, size = h * 0.24, grow = 1.6, endSize = h * 0.4, count = 10, speed = h * 4, life = 0.9, alpha = 0.3, gravity = 1, drag = 4 })
	Fx.Shake(2.2 * k)
end

-- Entrance ---------------------------------------------------------------------------------------------------------------------
function BossFx.Intro(e, kind, long, hold)
	local b, def = Bosses.List[kind], Config.Enemies[kind]
	e.showUntil = os.clock() + hold
	local first = b.phases[1]
	local h = tall(e)
	if not long then
		card(b.title, def.name:upper(), nil, b.c1, 1.2, 1, #b.phases)
		BossFx.Roar(e, 1.1)
		shockOf(e, 0.7)
		return
	end
	Night.Fall("boss", { dim = 0.6, tint = b.c1:Lerp(WHITE, 0.6), sky = b.c2, contrast = 0.12 }, hold)
	U.gather(e.pos + UP * h * 0.5, h * 1.6, 1, { c1 = b.c1, c2 = b.c2, rate = 26 })
	task.delay(1.15, function()
		BossFx.Roar(e, 1.2)
	end)
	task.delay(1.75, function()
		shockOf(e, 1)
		BossFx.Screen(b.c1, 0.35, 0.4)
		Sound.Play("boss", 0.75, 0.55)
	end)
	card(b.title, def.name:upper(), first.line, b.c1, 1.55, 1, #b.phases, 1.75)
	shoot(hold, function(a, t)
		local f = frontOf(e)
		if t < 1.1 then
			-- up along the body, from the feet
			local k = U.smooth(t / 1.1)
			local ang = math.rad(-62 + 30 * k)
			local at = f * CFrame.Angles(0, ang, 0) * CFrame.new(0, h * (0.1 + 0.55 * k), -h * (1.5 - 0.25 * k))
			return at.Position, (f * CFrame.new(0, h * (0.2 + 0.55 * k), 0)).Position, 46
		end
		-- the roar: right in its face, then thrown back by it
		local k = Fx.Out(U.span(t, 1.55, 2.3))
		local d = h * (1.08 + 0.2 * k + 0.1 * (t - 1.1))
		local at = f * CFrame.Angles(0, math.rad(20 - 10 * k), 0) * CFrame.new(0, h * (0.2 + 0.02 * k), -d)
		return at.Position, (f * CFrame.new(0, h * (0.56 - 0.02 * k), 0)).Position, 48 + 10 * k
	end, b.c1, h * 3.4)
end

-- What each move stirs up while it winds up and as it lands. The poses are BossAnim's, the marked ground is the server's.
local STIR = {}
local function dust(e, k, n)
	local h = tall(e)
	Fx.Burst(e.pos + UP * 1.2, { tex = V.smoke, c1 = rgb(214, 198, 182), c2 = rgb(104, 92, 90), emit = 0, bright = 1, size = h * 0.16 * k, grow = 1.6, endSize = h * 0.28 * k, count = n or 6, speed = h * 2.2 * k, life = 0.7, alpha = 0.35, gravity = 1, drag = 4 })
end
local function throat(e)
	local cf = e.rig:at("Head")
	return cf.Position + CFrame.Angles(0, e.yaw, 0).LookVector * tall(e) * 0.12
end
function STIR.leap(e, b, len)
	Sound.Play("heave", 0.9, 0.5)
	Fx.After(len * 0.62, function()
		dust(e, 1.1)
		U.ground(e.pos, V.ring, b.c2, 3, tall(e) * 1.7, 0.35, { y = 0.7 })
		Sound.Play("soar", 0.7, 0.5)
	end)
end
function STIR.charge(e, b, len)
	U.gather(e.pos + UP * tall(e) * 0.45, tall(e) * 0.9, len, { c1 = b.c1, c2 = b.c2, rate = 20 })
	Sound.Play("heave", 0.8, 0.6)
	Fx.After(len, function()
		local from = e.pos + UP * tall(e) * 0.35
		Sound.Play("whirl", 0.6, 0.7)
		for i = 0, 5 do
			Fx.After(i * 0.07, function()
				dust(e, 0.8, 4)
			end)
		end
		Fx.After(0.36, function()
			local to = e.pos + UP * tall(e) * 0.35
			Fx.Ray(from, to, tall(e) * 0.7, b.c2, 0.4, { draw = 0.1, hold = 0.2, bright = 1.4 })
			Fx.Shake(1)
		end)
	end)
end
function STIR.stomp(e, b, len)
	Sound.Play("heave", 1.1, 0.4)
	Fx.After(len, function()
		dust(e, 1.2)
	end)
end
function STIR.spin(e, b, len)
	Sound.Play("gather", 1.2, 0.5)
	Fx.After(math.max(0, len - 0.12), function()
		local h = tall(e)
		Sound.Play("whirl", 0.8, 0.8)
		for i = 0, lite() and 1 or 2 do
			Fx.Flat(CFrame.new(e.pos + UP * h * (0.25 + i * 0.22)) * CFrame.Angles(rnd(-0.2, 0.2), i * 2.1, rnd(-0.2, 0.2)), V.slash, i == 1 and WHITE or b.c2, h * 0.9, h * (2.3 + i * 0.3), 0.36, { spin = 420, bright = 2 })
		end
	end)
end
function STIR.throw(e, b, len)
	Fx.After(len, function()
		local p = e.rig:at(e.mirror and "ForeL" or "ForeR").Position
		Fx.Burst(p, { tex = V.streak, c1 = b.c1, c2 = b.c2, size = tall(e) * 0.12, count = 6, speed = 50, life = 0.25, gravity = 0, drag = 6 })
		Sound.Play("swing", 0.6, 0.6)
	end)
end
function STIR.howl(e, b, len)
	Sound.Play("roar_" .. (BossAnim.Kind[e.kind] or "biped"), 1.1, 0.8)
	shockOf(e, 0.7)
end
function STIR.pray(e, b, len)
	local h = tall(e)
	Sound.Play("gather", 0.7, 0.9)
	U.gather(e.pos + UP * h * 1.15, h * 1.3, len, { c1 = WHITE, c2 = b.c2, rate = 30 })
	Fx.Element.orb(e.pos + UP * h * 1.2, h * 0.36, b.c1, b.c2, V.glow, true)
	U.ground(e.pos, V.seal, b.c1, h * 1.2, h * 1.7, len, { spin = 40, hold = 0.85, y = 0.8 })
	Night.Fall("move", { dim = 0.32, tint = b.c1:Lerp(WHITE, 0.55), sky = b.c2 }, len)
end
function STIR.beam(e, b, len)
	local h = tall(e)
	U.ground(e.pos, V.seal, b.c1, h * 1.1, h * 1.5, len, { spin = 90, hold = 0.85, y = 0.8 })
	U.gather(e.pos + UP * h * 0.8, h, 1, { c1 = WHITE, c2 = b.c2, rate = 26 })
	Sound.Play("gather", 0.9, 0.8)
end
function STIR.call(e, b, len)
	local h = tall(e)
	Sound.Play("gather", 1, 0.6)
	U.gather(e.pos + UP * h * 1.2, h, math.min(1.2, len), { c1 = b.c1, c2 = b.c2, rate = 24 })
	if b.fx == "bolt" then
		Fx.After(len * 0.4, function()
			Fx.Bolt(e.pos + UP * (h * 1.2 + 46), e.pos + UP * h * 1.1, WHITE, b.c2, 0.3, 1.8, 3)
			Fx.Sprite(e.pos + UP * h * 1.1, V.gleam, WHITE, 4, h * 1.6, 0.25, { bright = 2.4 })
			Sound.Play("zap", 0.9, 0.7)
		end)
	end
end
function STIR.point(e, b, len)
	Sound.Play("ult_ready", 1.2, 0.5)
	Fx.Sprite(function()
		return e.rig:at("ForeR").Position + UP * tall(e) * 0.16
	end, V.gleam, b.c1, 2, tall(e) * 0.9, 0.5, { bright = 2.2 })
end
function STIR.breath(e, b, len)
	local h = tall(e)
	Sound.Play("gather", 1.1, 0.7)
	U.gather(throat(e), h * 0.55, 0.9, { c1 = b.c1, c2 = b.c2, rate = 26 })
	Fx.Sprite(function()
		return throat(e)
	end, V.glow, b.c1, h * 0.12, h * 0.42, 1, { bright = 1.8 })
	Fx.After(0.95, function()
		Sound.Play("inferno_tide", 0.9, 0.6)
	end)
end
function STIR.cast(e, b, len)
	Sound.Play("gather", 1.25, 0.5)
	U.ground(e.pos, V.seal, b.c2, tall(e) * 0.7, tall(e) * 1.1, len, { spin = 120, hold = 0.8, y = 0.8 })
end
function STIR.coil(e, b, len)
	Sound.Play("gather", 0.8, 0.7)
	U.gather(e.pos + UP * 3, tall(e) * 1.2, len, { c1 = b.c1, c2 = b.c2, rate = 26 })
end
function STIR.flap(e, b, len)
	Sound.Play("soar", 1, 0.8)
	Fx.After(math.max(0, len - 0.1), function()
		Sound.Play("whirl", 1.1, 0.7)
		dust(e, 1)
	end)
end
function STIR.slash(e, b, len)
	Fx.Sprite(function()
		return e.rig:at("ForeR").Position
	end, V.gleam, WHITE, 1, tall(e) * 0.8, 0.35, { bright = 2.4, rot = 30 })
	Sound.Play("unsheathe", 1.1, 0.7)
	Fx.After(math.max(0, len - 0.02), function()
		local from = e.pos + UP * tall(e) * 0.4
		Fx.After(0.15, function()
			Fx.Ray(from, e.pos + UP * tall(e) * 0.4, tall(e) * 0.42, b.c2, 0.4, { draw = 0.15, hold = 0.2, bright = 1.8 })
			Fx.Ray(from, e.pos + UP * tall(e) * 0.4, tall(e) * 0.1, WHITE, 0.3, { draw = 0.15, hold = 0.2, bright = 2.4 })
		end)
		Sound.Play("crit", 1.2, 0.6)
	end)
end
function STIR.tails(e, b, len)
	Sound.Play("gather", 1.1, 0.7)
	for i = 1, 5, lite() and 2 or 1 do
		local name = i == 1 and "Tail" or "Tail" .. i
		if e.rig.joints[name] then
			Fx.Sprite(function()
				return (e.rig:at(name) * CFrame.new(0, tall(e) * 0.12, tall(e) * 0.42)).Position
			end, V.glow, b.c1, 1, tall(e) * 0.3, len, { bright = 1.7 })
		end
	end
end
function STIR.burrow(e, b, len)
	Sound.Play("dig", 1, 0.9)
	Fx.After(len * 0.7, function()
		dust(e, 1.4, 9)
		Fx.Debris(e.pos, rgb(120, 96, 84), Enum.Material.Slate, 7, tall(e) * 0.07)
		U.ground(e.pos, V.fissure, b.c1, tall(e) * 0.8, tall(e) * 1.3, 1.6, { hold = 0.5, y = 0.6 })
	end)
end
function STIR.erupt(e, b, len)
	dust(e, 1.6, 9)
	Fx.Debris(e.pos, rgb(120, 96, 84), Enum.Material.Slate, lite() and 5 or 10, tall(e) * 0.08)
	Fx.Shaft(e.pos, tall(e) * 2.2, tall(e) * 0.8, 0.6, b.c2, { from = 0.3, alpha = 0.2 })
	Sound.Play("burst_out", 1.2, 0.8)
	Fx.Shake(1.8)
end
function BossFx.Stir(e, act, len)
	local b = Bosses.List[e.kind]
	if b and STIR[act] and not e.gone then
		local ok, err = pcall(STIR[act], e, b, len)
		if not ok then
			warn("[BossFx]", act, err)
		end
	end
end

-- Aura: from the second phase on it burns with its own colours. One emitter, and the light of its hide.
local AURA = { rock = "smoke", fire = "flame", bolt = "bolt", fox = "flame", holy = "star", wind = "leaf", ice = "shard", wave = "glow", sand = "smoke", spore = "glow", steam = "smoke", blood = "flame", prism = "gleam", soul = "flame", star = "star", void = "flame" }
function BossFx.Aura(e, phase)
	local b = Bosses.List[e.kind]
	if e.auraE then
		e.auraE:Destroy()
		e.auraE = nil
	end
	if phase < 2 or not b then
		return
	end
	local n = phase - 1
	e.big = 1 + 0.07 * n
	e.rig:tint(b.c2, math.min(0.34, 0.13 * n))
	local h = tall(e)
	local a = Instance.new("Attachment")
	a.Position = Vector3.new(0, h * 0.42, 0)
	a.Parent = e.rig.root
	local p = Instance.new("ParticleEmitter")
	p.Texture = V[AURA[b.fx]] or V.flame
	p.Color = ColorSequence.new(b.c1, b.c2)
	p.LightEmission, p.LightInfluence, p.Brightness = 0.7, 0, 1.6
	p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, h * 0.05), NumberSequenceKeypoint.new(0.3, h * 0.11), NumberSequenceKeypoint.new(1, 0) })
	p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(1, 1) })
	p.Lifetime = NumberRange.new(0.6, 1.1)
	p.Rate = (lite() and 9 or 18) * n
	p.Speed = NumberRange.new(h * 0.3, h * 0.6)
	p.SpreadAngle = Vector2.new(26, 26)
	p.Rotation, p.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-120, 120)
	p.Shape, p.ShapeStyle = Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShapeStyle.Volume
	p.Parent = a
	e.auraE = a
end

-- A new phase -------------------------------------------------------------------------------------------------------------------
function BossFx.Phase(e, kind, phase, name, line)
	local b = Bosses.List[kind]
	local h = tall(e)
	BossFx.Off()
	e.brokenUntil = nil
	e.phaseN = phase
	e.showUntil = os.clock() + SHOW.phase
	e.dazeAt, e.dazeUntil = os.clock(), os.clock() + 0.85
	Fx.HitStop(0.12)
	BossFx.Screen(WHITE, 0.5, 0.3)
	Sound.Play("shatter", 0.9, 0.8)
	Night.Fall("boss", { dim = 0.55, tint = b.c1:Lerp(WHITE, 0.5), sky = b.c2, contrast = 0.16 }, SHOW.phase)
	U.gather(e.pos + UP * h * 0.45, h * 1.5, 1.05, { c1 = b.c1, c2 = b.c2, rate = 34 })
	local last = phase == #b.phases
	task.delay(0.85, function()
		if e.gone then
			return
		end
		e.dazeUntil = nil
		BossFx.Roar(e, 1.1)
	end)
	task.delay(1.4, function()
		if e.gone then
			return
		end
		BossFx.Aura(e, phase)
		shockOf(e, last and 1.35 or 1)
		BossFx.Screen(b.c2, 0.45, 0.45)
		Sound.Play("burst_out", last and 0.8 or 1.1, 0.8)
		if last and not lite() then
			for i = 1, 6 do
				BossFx.Erupt(b.fx, U.polar(e.pos, i * 1.05, h * 0.9), 7)
			end
		end
	end)
	card("PHASE " .. phase, name:upper(), line, last and rgb(255, 92, 80) or b.c1, 1.15, phase, #b.phases, 1.4)
	shoot(SHOW.phase - 0.2, function(a, t)
		if e.gone then
			return nil
		end
		local f = frontOf(e)
		if t < 0.9 then
			-- low and close: it is down on its knees
			local k = U.smooth(t / 0.9)
			local at = f * CFrame.Angles(0, math.rad(38 - 26 * k), 0) * CFrame.new(0, h * 0.24, -h * (1.35 - 0.3 * k))
			return at.Position, (f * CFrame.new(0, h * 0.46, 0)).Position, 44
		end
		local k = Fx.Out(U.span(t, 1.36, 1.95))
		local at = f * CFrame.Angles(0, math.rad(12 - 28 * k), 0) * CFrame.new(0, h * (0.2 + 0.04 * k), -h * (1.05 + 0.2 * k + 0.08 * t))
		return at.Position, (f * CFrame.new(0, h * (0.55 - 0.01 * k), 0)).Position, 48 + 11 * k
	end, b.c1, h * 3.4)
end

-- Its fall: the world slows down, light breaks out of it, and then there is nothing left -------------------------------------------
function BossFx.Fall(e)
	local b = Bosses.List[e.kind] or Bosses.List.onichief
	local h = tall(e)
	local rig = e.rig
	local base = rig.root.CFrame
	local len = SHOW.finish
	e.gone = true
	BossFx.Off()
	if e.auraE then
		e.auraE:Destroy()
	end
	BossFx.Screen(WHITE, 0.8, 0.5)
	Sound.Play("shatter", 0.75, 1)
	Fx.Shake(2.4)
	Night.Fall("boss", { dim = 0.5, tint = b.c1:Lerp(WHITE, 0.55), sky = b.c2, contrast = 0.18 }, len * 0.75)
	card("VICTORY", (e.def.name .. " falls"):upper(), nil, C.gold, 1.1, nil, nil, 1.35)
	local mid = e.pos + UP * h * 0.5
	-- the fight holds its breath
	Fx.Speed = 0.4
	task.delay(0.8, function()
		Fx.Speed = 1
	end)
	shoot(len, function(a, t)
		local f = CFrame.new(e.pos) * CFrame.Angles(0, e.yaw, 0)
		local k = U.smooth(t / len)
		local at = f * CFrame.Angles(0, math.rad(-46 + 70 * k), 0) * CFrame.new(0, h * (0.16 + 0.26 * k), -h * (1.3 + 0.55 * k))
		return at.Position, (f * CFrame.new(0, h * (0.5 - 0.1 * k), 0)).Position, 52 + 8 * k
	end, b.c1, h * 3.4)
	local t0 = os.clock()
	local nextRay, burst = 0, false
	local way = math.random(0, 1) * 2 - 1
	e.hl.Enabled, e.hl.OutlineTransparency = true, 1
	e.hl.FillColor = b.c1:Lerp(WHITE, 0.4)
	local link
	link = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - t0
		if t >= 1.62 or not rig.root.Parent then
			link:Disconnect()
			rig:kill()
			e.part:Destroy()
			return
		end
		-- staggers, reaches for the sky, falls to its knees, and lights up from within
		local k = math.clamp(t / 1.35, 0, 1)
		local pose = BossAnim.Dazed(rig, e.kind, t, 9, os.clock(), dt)
		rig:ease("Head", 34 * k, 14 * way * k, 0, 0.2, dt, 0.6)
		rig:ease("Jaw", -46, 0, 0, 0.3, dt, 0.6)
		local tremble = k * 0.02 * h
		rig:put(base * CFrame.new(rnd(-1, 1) * tremble, pose.up * h, rnd(-1, 1) * tremble) * CFrame.Angles(pose.pitch + 0.12 * k, 0, pose.roll))
		e.hl.FillTransparency = 0.85 - 0.75 * k ^ 2
		if t > nextRay and t < 1.35 then
			nextRay = t + (lite() and 0.2 or 0.11) * (1.3 - 0.7 * k)
			local d = Vector3.new(rnd(-1, 1), rnd(-0.2, 1), rnd(-1, 1)).Unit
			Fx.Ray(mid, mid + d * h * rnd(1.4, 2.6), h * 0.16, k > 0.5 and WHITE or b.c1, 0.5, { draw = 0.3, hold = 0.5, bright = 2.2 })
			Fx.Burst(mid + d * h * 0.3, { tex = V.star, c1 = WHITE, c2 = b.c1, size = 1.4, count = 3, speed = 24, life = 0.5 })
			Sound.Play("hit", 1.5 + k * 0.6, 0.25)
		end
		if t >= 1.35 and not burst then
			burst = true
			if e.gui then
				e.gui:Destroy()
			end
			rig:alpha(1)
			e.hl.Enabled = false
			BossFx.Screen(b.c1:Lerp(WHITE, 0.6), 0.85, 0.7)
			shockOf(e, 1.5)
			Fx.Impact(mid, h * 0.9, WHITE, b.c2, { tex = V.star })
			Fx.Shaft(e.pos, h * 6, h * 1.5, 1.1, b.c2, { from = 0.4, hold = 0.3, alpha = 0.1 })
			Fx.Shaft(e.pos, h * 5, h * 0.6, 0.9, WHITE, { from = 0.4, hold = 0.3, bright = 2.4, z = 1 })
			Fx.Debris(mid, b.c2, Enum.Material.Neon, 12, h * 0.09)
			U.rising(e.pos, h * 1.4, 1.4, { tex = V.star, c1 = b.c1, c2 = b.c2, rate = 22, size = 1.2 })
			Epic.Blow(e.pos, { style = b.fx or "light", c1 = b.c1, c2 = b.c2, r = math.clamp(h * 0.9, 9, 20), power = 3 })
			Fx.HitStop(0.1)
			Fx.Shake(3.2)
			Sound.Hush(0.4)
			Sound.Play("burst_out", 1, 1)
			Sound.Play("boss_fall", 1, 0.9)
		end
	end)
end

-- Break --------------------------------------------------------------------------------------------------------------------------
function BossFx.Break(e, seconds)
	local now = os.clock()
	BossFx.Off()
	e.brokenUntil = now + seconds
	e.dazeAt, e.dazeUntil = now, now + seconds
	e.act = nil
	local h = tall(e)
	local mid = e.pos + UP * h * 0.5
	local gold = rgb(255, 214, 90)
	Fx.HitStop(0.14)
	BossFx.Word("BREAK!", gold, 1.1, 1.25)
	BossFx.Screen(gold, 0.35, 0.3)
	Fx.Impact(mid, math.min(16, h * 0.7), WHITE, gold, { tex = V.shard, smoke = false })
	Fx.Sprite(mid, V.crack, WHITE, h * 0.6, h * 1.5, 0.4, { bright = 2, z = h * 0.4 })
	Fx.Debris(mid, gold, Enum.Material.Neon, 9, h * 0.07)
	U.ground(e.pos, V.ring, gold, h * 0.5, h * 3, 0.5, { y = 0.8 })
	Fx.Shake(1.8)
	Sound.Play("shatter", 1.1, 0.9)
	-- stars go round its head for as long as it lasts
	local n = lite() and 2 or 4
	for i = 1, n do
		Fx.Sprite(function(a)
			local w = a * seconds * 4 + i / n * math.pi * 2
			return e.rig:at("Head").Position + Vector3.new(math.cos(w) * h * 0.22, h * 0.16, math.sin(w) * h * 0.22)
		end, V.star, gold, h * 0.2, h * 0.2, seconds, { hold = 0.92, spin = 400, bright = 1.6 })
	end
end

-- The player's own moments ------------------------------------------------------------------------------------------------------------
local function self()
	local char = me.Character
	return char, char and char:FindFirstChild("HumanoidRootPart")
end

function BossFx.Parry(from)
	local char, hrp = self()
	if not hrp then
		return
	end
	local to = from and Vector3.new(from.X - hrp.Position.X, 0, from.Z - hrp.Position.Z) or hrp.CFrame.LookVector
	to = to.Magnitude > 0.5 and to.Unit or hrp.CFrame.LookVector
	local at = hrp.Position + to * 3.2 + UP * 0.6
	local c1, c2 = rgb(255, 250, 214), rgb(110, 220, 255)
	Fx.HitStop(0.13)
	BossFx.Screen(c2, 0.3, 0.22)
	BossFx.Word("PERFECT", rgb(150, 240, 255), 0.75, 0.85)
	Fx.Sprite(at, V.gleam, WHITE, 6, 26, 0.2, { bright = 2.6, z = 2, rot = 20 })
	Fx.Sprite(at, V.ring, c2, 3, 15, 0.3, { bright = 2, z = 1 })
	Fx.Sprite(at, V.seal, c2, 9, 11, 0.45, { bright = 1.7, spin = 60, hold = 0.4 })
	Fx.Burst(at, { tex = V.streak, c1 = WHITE, c2 = c2, size = 3.4, count = 16, speed = 90, life = 0.3, gravity = 0, drag = 7, ink = true })
	Fx.Burst(at, { tex = V.shard, c1 = c1, c2 = c2, size = 1.3, count = 8, speed = 40, life = 0.5, gravity = -20 })
	U.ground(hrp.Position - UP * 3, V.ripple, c2, 5, 26, 0.45, {})
	Fx.Shake(0.9)
	Sound.Play("parry", 1, 0.9)
	State.Emit("Parried")
end

function BossFx.Flash(from)
	local char, hrp = self()
	if not hrp then
		return
	end
	local c1, c2 = rgb(236, 226, 255), rgb(140, 96, 255)
	Night.Fall("flash", { dim = 0.4, tint = rgb(196, 190, 255), sky = c2, sat = -0.45, contrast = 0.1 }, Config.Flash.slow)
	BossFx.Word("FLASH STEP", rgb(206, 178, 255), 0.8, 0.8)
	BossFx.Screen(c2, 0.28, 0.25)
	local to = hrp.Position
	local steps = lite() and 2 or 4
	for i = 1, steps do
		Fx.After(i * 0.035, function()
			U.ghost(char, c1:Lerp(c2, i / steps), 0.6, hrp.CFrame.Rotation + from:Lerp(to, i / (steps + 1)), { t0 = 0.45 })
		end)
	end
	Fx.Ray(from, to, 3.6, c2, 0.45, { draw = 0.3, hold = 0.3, bright = 1.8 })
	Fx.Ray(from, to, 1, WHITE, 0.35, { draw = 0.3, hold = 0.3, bright = 2.6 })
	Fx.Burst(to, { tex = V.streak, c1 = WHITE, c2 = c2, size = 2.8, count = 12, speed = 60, life = 0.35, gravity = 0, drag = 6 })
	Sound.Play("flash_step", 1, 0.9)
end

function BossFx.Saved(name)
	local _, hrp = self()
	if hrp then
		local c1, c2 = rgb(255, 236, 170), rgb(255, 130, 50)
		Fx.Column(hrp, c1, c2, true)
		BossFx.Screen(c1, 0.5, 0.5)
		BossFx.Word(name:upper(), c1, 1.3, 0.8)
		Sound.Play("rebirth", 1.2, 0.8)
	end
end

function BossFx.Soul(kind, pos, r)
	if kind == "bolt" then
		U.strike(pos, 40, rgb(120, 170, 255), 0.26)
		Sound.Play("zap", 1.2, 0.5)
	elseif kind == "sun" then
		U.ground(pos, V.burst, rgb(255, 220, 120), 8, (r or 17) * 2.4, 0.5, { y = 0.8, spin = 40 })
		Fx.Element.beam(pos, 9, rgb(255, 248, 206), rgb(255, 170, 40))
		Fx.Shake(1)
	elseif kind == "moon" then
		Fx.Element.orb(pos + UP * 2, 9, rgb(244, 230, 255), rgb(150, 100, 255), V.star, true)
		U.ground(pos, V.ring, rgb(190, 150, 255), 6, (r or 14) * 2.4, 0.45, { y = 0.8 })
	elseif kind == "duo" then
		-- two blades cross on the foe: yours and your guardian's
		local d = State.data
		local form = Config.Form(Players.LocalPlayer:GetAttribute("Guardian") or "monk", Players.LocalPlayer:GetAttribute("GuardianStage"))
		local arm = d and Forge.Def(d, d.gear.weapon)
		Epic.Slash(pos + UP * 2, arm and arm.c or rgb(255, 226, 150), 11, true)
		task.delay(0.07, function()
			Epic.Slash(pos + UP * 2, form.c1, 14, true)
			Fx.Shake(0.6)
		end)
		Fx.Number(pos + UP * 7, "Together!", form.c1:Lerp(Color3.new(1, 1, 1), 0.4), 1)
		Sound.Play("crit", 0.9, 0.5)
	elseif kind == "seal" then
		Fx.Sprite(pos + UP * 2, V.seal, rgb(150, 230, 255), 5, 9, 0.5, { spin = 120, bright = 1.8 })
	end
end

-- Foes arrive: a tear in the air, in the colour of what is coming.
function BossFx.Rift(pos, elite, lucky)
	local a = elite and Config.Affixes[elite]
	local zone = Config.Zones[1]
	if State.stage then
		zone = Config.Zones[Config.Stages[State.stage.stage].zone]
	end
	local c = lucky and Config.Lucky.c or a and a.c or zone.c
	local s = a and 1.7 or lucky and 1.3 or 1
	local life = a and 1.05 or 0.7
	U.ground(pos, V.vortex, c, 2, 11 * s, life, { spin = 260, y = 0.8, hold = 0.75, bright = 1.7 })
	Fx.Shaft(pos, 15 * s, 5.5 * s, life, c, { from = 0.2, hold = 0.7, alpha = 0.2 })
	if a or lucky then
		U.gather(pos + UP * 3, 11, life, { c1 = c, rate = 18 })
		Sound.Play(a and "gather" or "rift", a and 1.1 or 1.6, 0.45)
	end
end

function BossFx.Start()
	build()
	RunService.RenderStepped:Connect(function()
		if #marks > 0 then
			stepMarks(os.clock())
		end
	end)
	State.On("Fx:Zones", BossFx.Zones)
	State.On("Fx:ZonesOff", BossFx.Off)
	State.On("Fx:ZonesHold", BossFx.Hold)
	State.On("Fx:EnemyClear", BossFx.Off)
	State.On("Fx:TitanGone", BossFx.Off)
	State.On("Fx:Parry", BossFx.Parry)
	State.On("Fx:FlashStep", BossFx.Flash)
	State.On("Fx:Saved", BossFx.Saved)
	State.On("Fx:SoulFx", BossFx.Soul)
	State.On("Fx:Rift", BossFx.Rift)
end

return BossFx
