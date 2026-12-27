-- StarterPlayer.StarterPlayerScripts.Client.Epic (ModuleScript)
-- What makes a heavy blow feel heavy, on top of every technique, finisher, ultimate and boss move:
--   Blow    the landing: a white punch, tilted shock rings, a crown of the element, a scar that stays, stones that hang
--   Charge  the gathering before it: ground that lifts, light that is drawn in, the camera leaning closer
--   Slash   the cut a strike leaves on whoever it hits
--   Lines   speed lines round the screen, Edge a colour round it, Punch a jolt of the lens
-- Light on weak devices: they get the punch and one ring, and nothing is drawn far from the camera.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Fx = require(script.Parent.Fx)
local State = require(script.Parent.State)
local U = require(script.Parent.UltKit)
local Sound = require(script.Parent.Sound)

local F, STILL = U.F, U.STILL
local V, WHITE, UP, INK, rnd, polar, span = U.V, U.WHITE, U.UP, U.INK, U.rnd, U.polar, U.span
local rgb = Color3.fromRGB
local pi = math.pi
local me = Players.LocalPlayer
local Epic = {}

-- which element a guardian's or a technique's own style belongs to
local STYLE = {
	fire = "fire", sun = "light", star = "light", palm = "light", steel = "light", light = "light", sand = "earth", spire = "light", stone = "earth", earth = "earth",
	ice = "ice", snow = "ice", wave = "water", water = "water", glow = "water", bolt = "bolt", lightning = "bolt", leaf = "wind", wind = "wind",
	petal = "petal", eclipse = "eclipse", moon = "void", void = "void", eye = "void", blood = "blood", body = "body", flame = "fire",
	abyss = "abyss", time = "light", rock = "earth", steam = "fire", fox = "void", soul = "void", spore = "void", holy = "light", prism = "light",
}

-- Screen ---------------------------------------------------------------------------------------------------------
local ui
local function build()
	local g = Instance.new("ScreenGui")
	g.Name, g.ResetOnSpawn, g.IgnoreGuiInset, g.DisplayOrder = "Epic", false, true, 2
	ui = { gui = g, lines = {}, edges = {} }
	-- wedges of light from the rim towards the middle, never over the middle itself
	for i = 1, 22 do
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.AnchorPoint, f.Visible = 0, WHITE, Vector2.new(0.5, 0.5), false
		local gr = Instance.new("UIGradient")
		gr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.55, 0.55), NumberSequenceKeypoint.new(1, 0.1) })
		gr.Parent = f
		f.Parent = g
		ui.lines[i] = f
	end
	for i, e in ipairs({ { 0, 0, 1, 0.24, 90 }, { 0, 0.76, 1, 0.24, 270 }, { 0, 0, 0.16, 1, 0 }, { 0.84, 0, 0.16, 1, 180 } }) do
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.Position, f.Size, f.Visible = 0, UDim2.fromScale(e[1], e[2]), UDim2.fromScale(e[3], e[4]), false
		f.BackgroundTransparency = 1
		local gr = Instance.new("UIGradient")
		gr.Rotation = e[5]
		gr.Transparency = NumberSequence.new(0, 1)
		gr.Parent = f
		f.Parent = g
		ui.edges[i] = f
	end
	g.Parent = me:WaitForChild("PlayerGui")
end

-- Speed lines: strength 0..1. They jump to new places a few times a second, like drawn frames.
local linesUntil, linesColor, linesPower, nextJump = 0, WHITE, 0, 0
function Epic.Lines(color, seconds, strength)
	if Fx.Low() or not ui then
		return
	end
	linesUntil, linesColor, linesPower = os.clock() + seconds, color or WHITE, math.clamp(strength or 0.6, 0, 1)
end
local function drawLines(now)
	if now > linesUntil then
		if ui.shown then
			ui.shown = false
			for _, f in ipairs(ui.lines) do
				f.Visible = false
			end
		end
		return
	end
	if now < nextJump then
		return
	end
	nextJump, ui.shown = now + 0.045, true
	local size = workspace.CurrentCamera.ViewportSize
	local far = size.Magnitude / 2
	for i, f in ipairs(ui.lines) do
		local a = (i + rnd(-0.45, 0.45)) / #ui.lines * pi * 2
		local len = far * rnd(0.22, 0.42) * (0.7 + linesPower * 0.5)
		f.Visible = true
		f.Size = UDim2.fromOffset(len, rnd(1.5, 6) * (0.6 + linesPower))
		f.Position = UDim2.new(0.5, math.cos(a) * (far - len * 0.4), 0.5, math.sin(a) * (far - len * 0.4))
		f.Rotation = math.deg(a)
		f.BackgroundColor3 = i % 3 == 0 and linesColor or WHITE
		f.BackgroundTransparency = 1 - linesPower * rnd(0.45, 0.95)
	end
end

-- A colour round the rim of the screen that breathes out again.
local edgeId = 0
function Epic.Edge(color, alpha, seconds)
	if Fx.Low() or not ui then
		return
	end
	edgeId += 1
	local id = edgeId
	Fx.Run(seconds, function(a)
		if id == edgeId then
			for _, f in ipairs(ui.edges) do
				f.Visible = true
				f.BackgroundColor3 = color
				f.BackgroundTransparency = 1 - alpha * (a < 0.12 and a / 0.12 or (1 - a) / 0.88)
			end
		end
	end, function()
		if id == edgeId then
			for _, f in ipairs(ui.edges) do
				f.Visible = false
			end
		end
	end)
end

-- The lens: a push of the field of view that comes back by itself. Never while another camera has the scene.
local lens, lensAt, lensLen, added, shown = 0, 0, 0.4, 0, 0
function Epic.Punch(degrees, seconds)
	if not Fx.Low() and math.abs(degrees) >= math.abs(lens) * math.max(0, 1 - (os.clock() - lensAt) / lensLen) then
		lens, lensAt, lensLen = math.clamp(degrees, -14, 14), os.clock(), seconds or 0.4
	end
end
-- how far the lens is off now, in degrees; the ultimate's own camera adds it to its shot
function Epic.Lens()
	local t = (os.clock() - lensAt) / lensLen
	return t < 1 and lens * (t < 0.12 and t / 0.12 or ((1 - t) / 0.88) ^ 2) or 0
end
-- Puts the lens back and returns the true field of view, for whoever takes over the camera.
function Epic.Settle()
	local cam = workspace.CurrentCamera
	if added ~= 0 then
		-- only what is still there: someone may have set a lens of their own meanwhile
		if math.abs(cam.FieldOfView - shown) < 0.01 then
			cam.FieldOfView -= added
		end
		added = 0
	end
	return cam.FieldOfView
end
local function drawLens()
	Epic.Settle()
	local cam = workspace.CurrentCamera
	local off = cam.CameraType == Enum.CameraType.Custom and Epic.Lens() or 0
	if off ~= 0 then
		added = off
		cam.FieldOfView += off
		shown = cam.FieldOfView
	end
end

-- The elements ------------------------------------------------------------------------------------------------------------
-- crown(b): what shoots up round the blow. scar(b): what stays on the ground for a while.
-- b = { pos, r, p (power 1..3), c1, c2, hue, n (how many things, by quality) }
local E = {}

local function ring(b, count, share, fn)
	local turn = rnd(0, 6)
	for i = 1, count do
		Fx.After(0.02 + (i % 3) * 0.025, function()
			local a = turn + i / count * pi * 2 + rnd(-0.12, 0.12)
			fn(polar(b.pos, a, b.r * share * rnd(0.85, 1.12)), a, i)
		end)
	end
end

-- Things that lean outwards, thrust up out of the ground and sink back: rock, ice.
local function thorn(at, out, h, w, color, material, stay, trans)
	local p = Fx.Part("cone")
	p.Material, p.Color = material, color
	local lean = CFrame.lookAt(Vector3.zero, Vector3.new(out.X, 0, out.Z)) * CFrame.Angles(-rnd(0.35, 0.75), 0, rnd(-0.2, 0.2))
	Fx.Run(stay, function(a)
		local t = a * stay
		local up = t < 0.09 and t / 0.09 or t < 0.17 and 1.12 - (t - 0.09) / 0.08 * 0.12 or t > stay - 0.4 and math.max(0, (stay - t) / 0.4) or 1
		p.Size = Vector3.new(w, h, w)
		p.CFrame = CFrame.new(at) * lean * CFrame.new(0, h * (up - 0.55), 0)
		p.Transparency = trans + (1 - trans) * span(t, stay - 0.3, stay)
	end, function()
		p.Transparency = 1
		Fx.Free(p, "cone")
	end)
end

function E.fire(b)
	ring(b, b.n, 0.74, function(at, _, i)
		local h = b.r * rnd(0.9, 1.6)
		U.sprite(at + UP * h * 0.46, F.flame, i % 2 == 0 and b.hue or b.c1, h * 0.7, h * 1.1, rnd(0.6, 0.9), { wide = rnd(0.85, 1.15), bright = 2.6, hot = 0.8 })
	end)
	U.sprite(b.pos + UP * b.r * 0.95, F.flame, b.hue, b.r * 1.5, b.r * 2.3, 0.85, { bright = 2.6, hot = 1, z = -0.6 })
	Fx.Burst(b.pos + UP * b.r * 0.4, { tex = V.smoke, c1 = rgb(120, 84, 74), c2 = rgb(46, 38, 44), emit = 0, bright = 1, size = b.r * 0.7, grow = 1.4, endSize = b.r * 1.3, count = 3, speed = b.r * 1.2, life = 1.5, gravity = 9, drag = 2.4, z = -1.5, turn = 30 })
	-- the ground burns on
	U.ground(b.pos, V.fissure, b.hue, b.r * 1.4, b.r * 1.9, 2.6 + b.p * 0.4, { res = 512, y = 0.34, cool = rgb(70, 20, 16), bright = 2.6, hot = 0.9 })
	U.rising(b.pos, b.r, 2, { tex = V.glow, c1 = b.c1, c2 = b.hue, rate = 14, size = 0.55, speed = 9, life = 1.4, gravity = 12, spread = 50 })
end

function E.ice(b)
	-- a flower of ice stands up out of the blow, smaller ones round it, and splits
	U.sprite(b.pos + UP * b.r * 0.75, F.crystal, b.hue:Lerp(WHITE, 0.2), b.r * 1.6, b.r * 2.9, 1.25 + b.p * 0.15, { bright = 2.3, hot = 0.9, rot = rnd(-20, 20) })
	ring(b, b.n, 0.72, function(at, a, i)
		local h = b.r * rnd(0.45, 0.8)
		thorn(at, polar(Vector3.zero, a, 1), h, h * 0.3, i % 2 == 0 and b.c1:Lerp(WHITE, 0.3) or b.hue:Lerp(WHITE, 0.25), Enum.Material.Glass, 1.4 + b.p * 0.2, 0.12)
		if i % 2 == 0 then
			U.sprite(at + UP * h * 0.4, F.crystal, b.c1:Lerp(WHITE, 0.3), h, h * 1.9, rnd(0.9, 1.3), { bright = 2.2, hot = 0.8, rot = rnd(0, 360) })
		end
	end)
	U.ground(b.pos, F.crystal, b.c1:Lerp(WHITE, 0.4), b.r * 1.6, b.r * 2.6, 2.4, { res = 512, y = 0.32, alpha = 0.15, bright = 1.8 })
	U.ground(b.pos, V.snow, b.c1:Lerp(WHITE, 0.4), b.r * 1.1, b.r * 2, 2.8, { hold = 0.5, res = 512, y = 0.36, alpha = 0.2, spin = 8 })
	Fx.Burst(b.pos + UP * 1.5, { tex = V.smoke, c1 = rgb(240, 250, 255), c2 = b.hue:Lerp(WHITE, 0.5), emit = 0.1, bright = 1.3, size = b.r * 0.5, grow = 1.6, endSize = b.r, count = 4, speed = b.r * 2.4, life = 1.3, gravity = -2, drag = 3.4, z = -1, alpha = 0.25 })
	U.rising(b.pos, b.r, 1.8, { tex = V.snow, c1 = WHITE, c2 = b.c1, rate = 14, size = 0.8, speed = 4, life = 1.3, gravity = -2, spread = 90 })
end

function E.bolt(b)
	U.strike(b.pos, 40 + b.p * 12, b.hue, 0.36, { wide = 0.8 + b.p * 0.25 })
	U.sprite(b.pos + UP * b.r * 0.35, F.arcs, b.hue, b.r * 2, b.r * 3.2, 0.5, { bright = 2.8, hot = 0.9, z = 0.8 })
	U.ground(b.pos, F.arcs, b.c1:Lerp(WHITE, 0.3), b.r * 1.8, b.r * 3.2, 0.6, { res = 512, y = 0.6, bright = 2.6, hot = 0.8 })
	U.ground(b.pos, V.fissure, b.c1:Lerp(WHITE, 0.3), b.r * 1.3, b.r * 1.9, 1.9, { res = 512, y = 0.34, cool = b.hue:Lerp(INK, 0.7), bright = 2.6, hot = 1 })
	-- what is left of it runs over the ground
	for i = 1, b.n do
		Fx.After(0.12 + i * rnd(0.07, 0.13), function()
			local at = polar(b.pos, rnd(0, 6.28), b.r * rnd(0.3, 1.05), rnd(0.5, 2))
			U.sprite(at, F.arcs, i % 2 == 0 and b.c1 or b.hue, b.r * 0.5, b.r * rnd(0.7, 1.1), 0.26, { bright = 2.6, hot = 0.8, rot = rnd(0, 360) })
		end)
	end
end

function E.water(b)
	U.sprite(b.pos + UP * b.r * 1.02, F.splash, b.hue, b.r * 2, b.r * 2.7, 1, { bright = 2.2, hot = 0.7, z = 0.5, wide = 1.15 })
	U.sprite(b.pos + UP * b.r * 0.8, F.splash, b.c1:Lerp(WHITE, 0.5), b.r * 1.4, b.r * 2, 0.8, { bright = 2.4, z = 1.4, alpha = 0.1 })
	ring(b, b.n - 1, 0.85, function(at)
		local h = b.r * rnd(0.8, 1.3)
		U.sprite(at + UP * h * 0.4, F.splash, b.c1:Lerp(b.hue, rnd(0, 1)), h * 0.8, h * 1.1, rnd(0.6, 0.85), { bright = 2.2, hot = 0.6 })
	end)
	for i = 0, 2 do
		Fx.After(0.12 + i * 0.16, function()
			U.ground(b.pos, V.ripple, i == 1 and b.c1 or b.hue, b.r * 0.6, b.r * (2.2 + i * 0.4), 1.1, { res = 512, hold = 0.2, alpha = 0.15 + i * 0.12 })
		end)
	end
	Fx.Burst(b.pos + UP * 2, { tex = V.cloud, c1 = rgb(240, 252, 255), c2 = b.hue:Lerp(WHITE, 0.5), emit = 0.1, bright = 1.2, size = b.r * 0.45, grow = 1.5, endSize = b.r * 0.8, count = 3, speed = b.r * 1.8, life = 1.1, gravity = -6, drag = 3, z = -1, alpha = 0.35 })
	-- it comes down again as rain
	U.rising(b.pos + UP * b.r * 1.4, b.r * 1.1, 0.8, { tex = V.streak, c1 = WHITE, c2 = b.c1, rate = 30, size = 0.9, speed = 2, life = 0.7, gravity = -90, spread = 4 })
end

function E.earth(b)
	local stone = b.c2:Lerp(rgb(112, 98, 92), 0.7)
	ring(b, b.n + 3, 0.66, function(at, a, i)
		local h = b.r * rnd(0.4, 0.78)
		thorn(at, polar(Vector3.zero, a, 1), h, h * rnd(0.45, 0.62), i % 2 == 0 and stone or stone:Lerp(INK, 0.25), Enum.Material.Slate, 1.7 + b.p * 0.25, 0)
	end)
	U.ground(b.pos, F.dust, rgb(214, 194, 166):Lerp(b.hue, 0.15), b.r * 1.8, b.r * 3, 1.2, { res = 512, y = 0.8, bright = 1.6, alpha = 0.15 })
	U.sprite(b.pos + UP * b.r * 0.55, F.smoke, rgb(206, 186, 160), b.r * 1.6, b.r * 2.7, 1.3, { bright = 1.5, hot = 0.5 })
	U.ground(b.pos, V.crack, b.c1:Lerp(WHITE, 0.2), b.r * 1.5, b.r * 2.1, 3, { hold = 0.5, res = 512, y = 0.32, cool = rgb(60, 44, 36), bright = 1.8 })
	Fx.Debris(b.pos + UP * 2, stone, Enum.Material.Slate, 4 + b.p * 3, b.r * 0.09)
	Fx.Burst(b.pos + UP * 1.5, { tex = V.smoke, c1 = rgb(206, 186, 160), c2 = rgb(110, 92, 80), emit = 0, bright = 1, size = b.r * 0.5, grow = 1.6, endSize = b.r, count = 6, speed = b.r * 1.6, life = 1.7, alpha = 0.35, gravity = 5, drag = 3.5, z = -0.8, turn = 30 })
end

function E.wind(b)
	local h = b.r * 2.6
	U.sprite(b.pos + UP * h * 0.47, F.tornado, b.hue, h * 0.6, h, 1, { bright = 2.4, hot = 0.8, hold = 0.45, wide = 0.95 })
	U.sprite(b.pos + UP * h * 0.45, F.tornado, b.c1:Lerp(WHITE, 0.6), h * 0.4, h * 0.95, 0.8, { bright = 2.6, hold = 0.35, wide = 0.5, alpha = 0.25, z = 0.8 })
	for i = 0, 1 + b.p do
		Fx.After(i * 0.06, function()
			local tilt = CFrame.new(b.pos + UP * (2 + i * b.r * 0.16)) * CFrame.Angles(rnd(-0.35, 0.35), rnd(0, 6), rnd(-0.35, 0.35))
			Fx.Flat(tilt, i % 2 == 0 and V.crescent or V.slash, i % 2 == 0 and b.c1:Lerp(WHITE, 0.5) or b.hue, b.r * 1.3, b.r * (2.1 + i * 0.14), 0.44, { spin = 200, bright = 2.4, res = 512 })
		end)
	end
	U.ground(b.pos, V.vortex, b.hue, b.r * 0.8, b.r * 2.3, 1.5, { spin = -200, hold = 0.35, res = 512, alpha = 0.1, bright = 2 })
	ring(b, b.n, 0.7, function(at, a)
		local d = polar(Vector3.zero, a + 1.3, 1)
		Fx.Burst(at + UP * 1.5, { tex = V.leaf, c1 = b.c1, c2 = b.hue, emit = 0.25, size = 1.4, count = 3, speed = b.r * 2.4, life = 1.1, gravity = -3, drag = 2, dir = d + UP * 0.6, spread = 24 })
		Fx.Burst(at + UP * 1.5, { tex = V.streak, c1 = WHITE, c2 = b.hue, size = 2.8, count = 3, speed = b.r * 6, life = 0.3, gravity = 0, drag = 5, dir = d + UP * 0.2, spread = 10 })
	end)
end

function E.void(b)
	-- first it swallows, then it gives back
	local at = b.pos + UP * b.r * 0.5
	U.sprite(at, F.implode, b.hue, b.r * 3.1, b.r * 3.1, 0.75, { bright = 2.6, z = 0.8 })
	U.sprite(at, F.vortex, b.hue, 1, 1, 0.42, { size = function(a)
		return b.r * (3.4 - a * 2.6)
	end, spin = 160, hold = 0.6, bright = 2.2, alpha = 0.15, z = -0.4 })
	Fx.After(0.38, function()
		U.sprite(at, F.star, b.c1:Lerp(WHITE, 0.6), b.r * 2, b.r * 3.4, 0.3, { bright = 3, z = 1.6, rot = rnd(0, 40) })
		Fx.Burst(at, { tex = V.streak, c1 = b.c1, c2 = b.hue, size = 4, count = 14, speed = b.r * 9, life = 0.36, gravity = 0, drag = 7, z = 1 })
		U.ground(b.pos, STILL.shock, b.hue, b.r * 0.5, b.r * 3.2, 0.5, { res = 512, bright = 2.4 })
	end)
	U.ground(b.pos, V.glow, INK, b.r * 1.4, b.r * 2.4, 2.4, { hold = 0.6, y = 0.28, alpha = 0.05, bright = 1 })
	U.ground(b.pos, STILL.sigil, b.hue, b.r * 1.4, b.r * 2.2, 2.2, { hold = 0.5, res = 1024, y = 0.36, spin = 70, alpha = 0.1, bright = 2.4 })
	U.rising(b.pos, b.r, 1.7, { tex = V.star, c1 = b.c1, c2 = b.hue, rate = 12, size = 0.9, speed = 4, life = 1.2, gravity = 20, spread = 10 })
end

-- black water stands up, black fire with it, and only their edges have a colour
function E.abyss(b)
	local h = b.r * 1.5
	local function dark(at, film, size, life, wide)
		U.sprite(at, film, b.hue, size * 1.03, size * 1.46, life, { bright = 2.6, hot = 0.5, z = -0.5, wide = wide })
		U.sprite(at, film, INK, size * 0.93, size * 1.34, life * 1.06, { bright = 1, z = 0.8, wide = wide, ref = 1.1 })
	end
	dark(b.pos + UP * h * 0.62, F.splash, h, 0.85, 1.15)
	ring(b, b.n - 1, 0.8, function(at, _, i)
		local k = b.r * rnd(0.7, 1.15)
		dark(at + UP * k * (i % 2 == 0 and 0.4 or 0.46), i % 2 == 0 and F.flame or F.splash, k, rnd(0.6, 0.85))
	end)
	U.ground(b.pos, V.glow, INK, b.r * 1.6, b.r * 2.8, 2, { hold = 0.6, y = 0.28, bright = 1 })
	U.ground(b.pos, STILL.starcrack, b.hue, b.r * 1.5, b.r * 2.4, 1.7, { hold = 0.4, res = 1024, y = 0.36, still = true, bright = 2.2, cool = b.hue:Lerp(INK, 0.7) })
	Fx.Burst(b.pos + UP * 2, { tex = V.smoke, c1 = b.c2:Lerp(INK, 0.86), c2 = INK, emit = 0, bright = 1, size = b.r * 0.4, grow = 1.7, endSize = b.r * 0.95, count = 5 + b.p, speed = b.r * 1.6, life = 1.4, alpha = 0.08, drag = 3, spread = 80, dir = UP, gravity = 5 })
end

-- a black sun over the place, fire round it, and its sign underneath
function E.eclipse(b)
	local gold = Color3.fromRGB(255, 190, 74)
	local at = b.pos + UP * b.r * 1.1
	U.sprite(at, V.glow, Color3.fromRGB(255, 120, 36), b.r * 2.6, b.r * 3.6, 0.9, { bright = 1.8, alpha = 0.3, hold = 0.4, z = -1 })
	U.sprite(at, F.eclipse, gold, b.r * 1.4, b.r * 2.6, 0.95, { bright = 2.8, hot = 1, hold = 0.6, z = 0.8, spin = 40 })
	local h = b.r * 3.6
	U.sprite(b.pos + UP * h * 0.49, F.pillar, gold, h * 0.7, h, 0.7, { wide = 0.5, bright = 2.4, hot = 1, hold = 0.4, z = -0.8 })
	ring(b, b.n, 0.9, function(p, _, i)
		local k = b.r * rnd(0.8, 1.3)
		U.sprite(p + UP * k * 0.5, F.flame, i % 2 == 0 and b.c2 or gold, k * 0.7, k * 1.2, rnd(0.5, 0.75), { wide = 0.7, bright = 2.6, hot = 0.8 })
	end)
	U.ground(b.pos, STILL.crownseal, gold, b.r * 1.4, b.r * 2.5, 2.2, { hold = 0.5, res = 1024, y = 0.36, spin = -60, bright = 2.6 })
	U.rising(b.pos, b.r, 1.7, { tex = V.gleam, c1 = gold, c2 = b.c2, rate = 14, size = 1.2, speed = 5, life = 1.2, gravity = 16, spread = 12 })
end

function E.light(b)
	local h = b.r * 3.4
	U.sprite(b.pos + UP * h * 0.49, F.pillar, b.hue, h * 0.7, h, 0.8, { wide = 0.62, bright = 2.6, hot = 1, hold = 0.45 })
	ring(b, b.n - 1, 0.95, function(at, _, i)
		local k = b.r * rnd(1.4, 2.4)
		U.sprite(at + UP * k * 0.49, F.pillar, i % 2 == 0 and b.c1 or b.hue, k * 0.6, k, rnd(0.5, 0.75), { wide = 0.42, bright = 2.4, hot = 0.8, hold = 0.4 })
	end)
	U.sprite(b.pos + UP * b.r * 0.6, V.rays, b.hue, b.r * 1.8, b.r * 4.6, 0.6, { spin = 26, hold = 0.25, bright = 2.2, z = -1.4 })
	U.ground(b.pos, STILL.sigil, b.hue, b.r * 1.3, b.r * 2.3, 2.1, { hold = 0.45, res = 1024, y = 0.36, spin = -50, bright = 2.4 })
	U.rising(b.pos, b.r, 1.7, { tex = V.gleam, c1 = WHITE, c2 = b.hue, rate = 14, size = 1.2, speed = 5, life = 1.2, gravity = 14, spread = 12 })
end

function E.petal(b)
	U.sprite(b.pos + UP * b.r * 0.6, F.petals, b.hue, b.r * 2.2, b.r * 3.6, 1.1, { bright = 2, hot = 0.8, z = 0.6 })
	U.sprite(b.pos + UP * b.r * 0.9, F.petals, b.c1, b.r * 1.8, b.r * 3, 1.3, { bright = 1.9, z = -0.6, rot = 130 })
	U.ground(b.pos, F.petals, b.hue, b.r * 2, b.r * 3.2, 1.5, { spin = 60, res = 512, bright = 1.9 })
	U.beam(b.pos, b.r * 2.4, b.r * 0.8, 0.6, b.c1, { from = 0.2, alpha = 0.2 })
	U.rising(b.pos, b.r * 1.1, 2, { tex = V.petal, c1 = b.c1, c2 = b.hue, rate = 16, size = 1.2, speed = 3, life = 1.6, gravity = -2, spread = 90 })
end

function E.blood(b)
	local at = b.pos + UP * b.r * 0.55
	for i = -1, 1, 2 do
		Fx.After(i == 1 and 0.08 or 0, function()
			U.sprite(at, F.claw, i == 1 and b.c1 or b.hue, b.r * 2, b.r * 2.9, 0.5, { rot = i * 42, bright = 2.8, hot = 1, z = 1 })
			U.ground(b.pos, F.claw, b.hue, b.r * 2, b.r * 2.6, 1.6, { res = 512, y = 0.34, cool = rgb(60, 6, 16), bright = 2.4 })
		end)
	end
	U.sprite(at, F.boom, b.hue, b.r * 1.7, b.r * 2.4, 0.6, { bright = 2.2, hot = 0.8, z = b.r * 0.4 })
	ring(b, b.n, 0.5, function(p, a)
		Fx.Burst(p + UP * 2, { tex = V.shard, c1 = b.c1, c2 = b.hue, emit = 0.3, size = 1.4, count = 3, speed = b.r * 3, life = 0.8, gravity = -50, dir = polar(Vector3.zero, a, 1) + UP, spread = 30 })
	end)
	U.beam(b.pos, b.r * 2.4, b.r * 0.5, 0.55, b.hue, { from = 0.2 })
end

function E.body(b)
	-- nothing but pressure: rings of air one after another and the ground giving way
	for i = 0, 1 + b.p do
		Fx.After(i * 0.06, function()
			local face = CFrame.new(b.pos + UP * (b.r * 0.35)) * CFrame.Angles(rnd(-0.5, 0.5), rnd(0, 6), rnd(-0.5, 0.5))
			Fx.Flat(face, STILL.shock, i % 2 == 0 and WHITE or b.hue, b.r * 0.5, b.r * (2.5 + i * 0.35), 0.4, { hold = 0.15, res = 512, alpha = 0.1 })
		end)
	end
	U.ground(b.pos, F.dust, rgb(226, 214, 204):Lerp(b.hue, 0.15), b.r * 1.8, b.r * 3, 0.9, { res = 512, y = 0.8, bright = 1.6, alpha = 0.15 })
	U.ground(b.pos, V.crack, b.c1:Lerp(WHITE, 0.3), b.r * 1.3, b.r * 1.8, 2.4, { hold = 0.4, res = 512, y = 0.33, cool = rgb(52, 44, 44), bright = 1.8 })
	ring(b, b.n, 0.6, function(at)
		Fx.Burst(at + UP, { tex = V.smoke, c1 = rgb(226, 214, 204), c2 = rgb(130, 116, 112), emit = 0, bright = 1, size = b.r * 0.3, grow = 1.6, endSize = b.r * 0.6, count = 2, speed = b.r * 2.4, life = 1, alpha = 0.4, dir = (at - b.pos).Unit + UP * 0.4, spread = 18, drag = 4, gravity = 3, z = -0.5 })
	end)
end

-- Stones torn loose that hang in the air for a breath before they fall.
local function hang(b)
	for _ = 1, 3 + b.p * 2 do
		local p = Fx.Part("chip2")
		local at = polar(b.pos, rnd(0, 6.28), b.r * rnd(0.3, 1.1))
		local size, h, spin = b.r * rnd(0.05, 0.13), b.r * rnd(0.4, 1.1), rnd(-4, 4)
		p.Material, p.Color = Enum.Material.Slate, rgb(104, 96, 104):Lerp(b.c2, 0.2)
		p.Size = Vector3.new(size, size * 0.9, size)
		local life = rnd(1, 1.5)
		Fx.Run(life, function(a)
			local t = a * life
			local up = t < 0.25 and Fx.Out(t / 0.25) or t < life - 0.4 and 1 + (t - 0.25) * 0.06 or math.max(-0.2, 1 - ((t - life + 0.4) / 0.4) ^ 2 * 1.2)
			p.CFrame = CFrame.new(at + UP * h * up) * CFrame.Angles(spin * a, spin * a * 1.4, 0)
			p.Transparency = a > 0.92 and (a - 0.92) / 0.08 or 0
		end, function()
			p.Transparency = 1
			Fx.Free(p, "chip2")
		end)
	end
end

-- The landing of a heavy blow. o: style (a guardian's fx or an element), c1, c2, r (reach in studs), power 1..3,
-- mine (your own: it moves your camera), calm (an everyday blow: the camera stays), quiet (no sound), air (no ground)
local recent = {}
function Epic.Blow(pos, o)
	local cam = workspace.CurrentCamera
	local d = (cam.CFrame.Position - pos).Magnitude
	local r = math.clamp(o.r or 10, 5, 30)
	if o.mine then
		r *= 1 + math.clamp((d - 34) / 70, 0, 0.6) -- your own blow reads from afar too
	end
	if d > 150 + r then
		return false
	end
	-- the same place is never struck twice at once
	local now = os.clock()
	for i = #recent, 1, -1 do
		local x = recent[i]
		if now - x.t > 0.45 then
			table.remove(recent, i)
		elseif (x.pos - pos).Magnitude < math.max(x.r, r) and x.p >= (o.power or 1) then
			return false
		end
	end
	table.insert(recent, { pos = pos, r = r, t = now, p = o.power or 1 })
	local g = o.air and pos or Fx.Ground(pos + UP * 2)
	local p = math.clamp(math.floor((o.power or 1) + 0.5), 1, 3)
	local lite = Fx.Low()
	local style = STYLE[o.style] or "body"
	local b = { pos = g, r = r, p = p, c1 = o.c1, c2 = o.c2, hue = Fx.Vivid(o.c1, o.c2), n = lite and 2 or (State.lite or 0) >= 1 and 3 + p or 4 + p * 2 }
	local mid = g + UP * r * 0.35
	-- the punch: a cross of light, whiter and shorter than anything else on the screen
	local dark = style == "abyss" -- there the punch is a hole in the light
	U.sprite(mid, V.gleam, dark and b.c1 or WHITE, r * 1.4, r * (3 + p * 0.6), 0.13, { bright = dark and 2.2 or 3, hold = 0.3, z = 2, rot = rnd(-15, 15) })
	local turn = rnd(0, 90)
	U.sprite(mid, F.star, dark and b.hue or b.c1:Lerp(WHITE, 0.6), r * 2, r * (2.8 + p * 0.5), 0.28, { bright = 2.8, z = 1.6, rot = turn })
	if dark then
		U.sprite(mid, F.star, INK, r * 1.72, r * (2.44 + p * 0.44), 0.3, { bright = 1, z = 3, rot = turn })
	end
	U.sprite(mid, V.glow, b.hue, r * 2.4, r * 1.2, 0.22, { bright = 2, hold = 0.15, z = 1.4 })
	if lite then
		U.ground(g, V.ring, b.hue, r * 0.5, r * 2.4, 0.45, {})
		Fx.Shake((o.mine and 1 or 0.4) * p)
		return true
	end
	-- two rings that lean against each other: the shock has a body, not just a floor
	for i = -1, 1, 2 do
		Fx.After(0.02, function()
			Fx.Flat(CFrame.new(mid) * CFrame.Angles(i * rnd(0.3, 0.55), rnd(0, 6), i * rnd(0.2, 0.5)), STILL.shock, i == 1 and b.c1:Lerp(WHITE, 0.5) or b.hue, r * 0.4, r * (2.2 + p * 0.35), 0.34, { hold = 0.12, res = 512, bright = 1.8 })
		end)
	end
	Fx.After(0.05, function()
		U.ground(g, STILL.shock, b.c1:Lerp(WHITE, 0.6), r * 0.6, r * (3 + p * 0.5), 0.36, { res = 1024, bright = 2.4, hold = 0.15 })
		U.ground(g, V.ripple, b.hue, r * 0.5, r * (2.2 + p * 0.3), 0.8, { res = 512, hold = 0.2, alpha = 0.3 })
	end)
	Fx.After(0.03, function()
		local ok, err = pcall(E[style], b)
		if not ok then
			warn("[Epic] " .. style .. ":", err)
		end
	end)
	if p >= 2 and not o.air then
		hang(b)
	end
	U.glow(g + UP * r * 0.5, b.hue:Lerp(WHITE, 0.2), r * 2.4, 2 + p * 0.6, 0.55 + p * 0.1)
	if not o.quiet then
		Sound.Play("blow_" .. (dark and "void" or style), rnd(0.94, 1.05) - (p - 1) * 0.07, 0.3 + p * 0.12)
	end
	local near = math.clamp(1.25 - d / 130, 0, 1)
	Fx.Shake((o.mine and 1 or 0.45) * p * near)
	if o.mine and not o.calm then
		Epic.Punch(3 + p * 2.2, 0.28 + p * 0.08)
		if p >= 2 then
			Epic.Lines(b.c1:Lerp(WHITE, 0.4), 0.12 + p * 0.06, 0.35 + p * 0.15)
			Epic.Edge(b.hue, 0.16 + p * 0.08, 0.45)
		end
	end
	return true
end

-- What a technique does: every heavy hit of it lands, where and when the server deals it.
function Epic.Land(x)
	local tech = x.tech
	local function land(t, share, r, where)
		if share < 0.4 then
			return
		end
		x.at(t, function()
			Epic.Blow(where(), { style = tech.style or tech.element, c1 = x.c1, c2 = x.c2, r = math.clamp(r * 0.8, 8, 15), power = tech.big and 3 or share >= 0.65 and 2 or 1, mine = x.mine })
		end)
	end
	for _, h in ipairs(tech.hits or {}) do
		land(h.t, h.share, h.r or 11, function()
			if tech.aim then
				return x.center
			end
			local far = h.line and h.line * 0.3 or h.cone and h.range * 0.5 or h.front or 0
			return x.ahead(far + (tech.dash or 0))
		end)
	end
	local s = tech.sweep
	if s and s.final then
		land(s.time, s.final.share, s.final.r * 1.3, function()
			return x.ahead(s.length)
		end)
	end
end

-- The breath before it. The ground lets go of its dust and stones, light is drawn in and the lens leans closer.
function Epic.Charge(pos, seconds, o)
	local lite = Fx.Low()
	local hue = Fx.Vivid(o.c1, o.c2)
	local r = o.r or 9
	local g = Fx.Ground(pos)
	U.ground(g, V.ring, hue, r * 2.6, r * 0.5, seconds, { hold = 0.7, alpha = 0.25, linear = true, res = 512 })
	if lite then
		return
	end
	U.ground(g, V.crack, o.c1:Lerp(WHITE, 0.3), r * 0.4, r * 1.5, seconds + 0.5, { hold = 0.7, y = 0.32, alpha = 0.15, cool = hue })
	U.rising(g, r, seconds, { tex = V.streak, c1 = WHITE, c2 = hue, rate = 16 + 10 * (o.power or 1), size = 1.3, speed = 10, life = 0.5, gravity = 40, spread = 4 })
	for _ = 1, 4 + (o.power or 1) * 3 do
		local p = Fx.Part(rnd(0, 1) > 0.5 and "chip1" or "chip2")
		local shape = p
		local at = polar(g, rnd(0, 6.28), r * rnd(0.35, 1.1))
		local size, h, spin, wait = rnd(0.35, 0.95), rnd(2, 7), rnd(-3, 3), rnd(0, 0.4)
		shape.Material, shape.Color = Enum.Material.Slate, rgb(110, 102, 110):Lerp(o.c2, 0.25)
		shape.Size = Vector3.new(size, size, size)
		Fx.Run(seconds + 0.15, function(a)
			local t = span(a, wait, 1)
			shape.CFrame = CFrame.new(at + UP * (h * t - 0.6)) * CFrame.Angles(spin * a, spin * a * 1.6, 0)
			shape.Transparency = a > 0.88 and (a - 0.88) / 0.12 or 0
		end, function()
			shape.Transparency = 1
			Fx.Free(shape, "chip1")
		end)
	end
	if o.mine then
		Epic.Punch(-5 - 2 * (o.power or 1), seconds + 0.2)
	end
end

-- The cut a strike leaves on whoever it hits: a hair of light across the body, two for a critical one.
function Epic.Slash(pos, color, size, crit)
	if Fx.Low() then
		return
	end
	local cf = workspace.CurrentCamera.CFrame
	local roll = rnd(-0.75, 0.75) + (rnd(0, 1) > 0.5 and pi or 0)
	for i = 0, crit and 1 or 0 do
		Fx.After(i * 0.05, function()
			local a = roll + i * rnd(1.1, 1.7)
			local d = cf.RightVector * math.cos(a) + cf.UpVector * math.sin(a)
			local at = pos - cf.LookVector * 1.6
			local long = size * (crit and 3.4 or 2.6)
			U.sprite(at, F.cut, color, long * 0.8, long, 0.3, { rot = -math.deg(a), bright = 3, hot = 0.9, z = 1.4 })
			U.sprite(at, F.cut, WHITE, long * 0.6, long * 0.75, 0.16, { rot = -math.deg(a), bright = 3, z = 2, wide = 1.1 })
			Fx.Burst(at + d * size * 0.5, { tex = V.streak, c1 = WHITE, c2 = color, size = 2.2, count = crit and 7 or 4, speed = 90, life = 0.22, gravity = 0, drag = 6, dir = d, spread = 16 })
		end)
	end
end

function Epic.Start()
	build()
	U.Blow = Epic.Blow
	RunService:BindToRenderStep("GuardianLens", Enum.RenderPriority.Camera.Value + 3, function()
		local now = os.clock()
		drawLens()
		drawLines(now)
	end)
end

return Epic
