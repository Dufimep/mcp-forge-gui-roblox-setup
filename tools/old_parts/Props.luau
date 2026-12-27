-- ServerStorage.Tools.Props (ModuleScript)
-- Edit-time builder for everything that is not a creature: ultimate and technique props
-- (Assets.Ult), Summoning Scrolls (Assets.Scrolls) and the map kit (ServerStorage.Kit).
-- An imported ForgeGUI model can replace any of these: same name, same folder.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Builder = require(script.Parent.Builder)

local P = {}
local rgb, v3 = Color3.fromRGB, Vector3.new
local pi, sin, cos = math.pi, math.sin, math.cos
local M = Enum.Material
local NEON, WOOD, SLATE, COBBLE, GRASS, METAL = M.Neon, M.Wood, M.Slate, M.Cobblestone, M.Grass, M.Metal
local WHITE = Color3.new(1, 1, 1)
local RED, DARKRED = rgb(214, 58, 46), rgb(150, 34, 34)
local TIMBER, DARK, IVORY, GOLD = rgb(126, 84, 56), rgb(52, 40, 62), rgb(244, 232, 210), rgb(255, 204, 84)
local STONE, STONE2 = rgb(168, 168, 182), rgb(122, 122, 142)
local ROOF, ROOF2 = rgb(58, 78, 132), rgb(38, 50, 96)
local rng = Random.new(5)
local function rnd(a, b)
	return rng:NextNumber(a, b)
end

local function start(name)
	local b = Builder.new(name)
	b.joint("Body", v3(0, 0, 0))
	function b.p(shape, size, at, color, o)
		return b.add("Body", shape, size, at, color, o)
	end
	return b
end

-- A swept shrine roof: two slopes, a ridge with gold ends and upturned corners. y = eave height.
local function roof(b, x, y, z, w, d, h, color, trim)
	color = color or ROOF
	for s = -1, 1, 2 do
		b.p("wedge", v3(w, h, d / 2), CFrame.new(x, y + h / 2, z + s * d / 4) * CFrame.Angles(0, s > 0 and pi or 0, 0), color)
		b.p("block", v3(w + 1, 0.7, 1.1), v3(x, y + 0.2, z + s * d / 2), trim or ROOF2)
		for k = -1, 1, 2 do
			b.p("wedge", v3(1.1, 1.8, 2.6), CFrame.new(x + k * (w / 2 + 0.1), y + 1, z + s * (d / 2 + 0.5)) * CFrame.Angles(0, s > 0 and 0 or pi, 0), trim or ROOF2)
		end
	end
	b.p("block", v3(w + 1.6, 1, 1.2), v3(x, y + h + 0.1, z), trim or ROOF2)
	for k = -1, 1, 2 do
		b.p("ball", v3(1.3, 1.9, 1.3), v3(x + k * (w / 2 + 0.9), y + h + 0.6, z), GOLD)
	end
end

-- A torii gate: two pillars, a swept double beam and a name plate.
local function torii(b, w, h, t, color, cap, o)
	o = o or {}
	for s = -1, 1, 2 do
		b.p("cyl", v3(t, h, t), v3(s * w / 2, h / 2, 0), color, { rot = { 0, 0, s * 2 } })
		b.p("cyl", v3(t * 1.5, t * 0.8, t * 1.5), v3(s * w / 2, t * 0.4, 0), cap)
	end
	b.p("block", v3(w + t * 0.4, t * 0.8, t * 0.7), v3(0, h * 0.78, 0), color)
	b.p("block", v3(w + t * 4.4, t * 0.9, t * 1.1), v3(0, h * 0.99, 0), color)
	b.p("block", v3(w + t * 5, t * 0.6, t * 1.5), v3(0, h * 0.99 + t * 0.72, 0), cap)
	for s = -1, 1, 2 do
		b.p("wedge", v3(t * 1.5, t * 0.9, t * 1.8), CFrame.new(s * (w / 2 + t * 3), h * 0.99 + t * 1.3, 0) * CFrame.Angles(0, s * -pi / 2, 0), cap)
	end
	b.p("block", v3(t * 1.7, h * 0.2, t * 0.9), v3(0, h * 0.885, 0), cap)
	b.p("block", v3(t * 1.2, h * 0.14, t), v3(0, h * 0.885, 0), o.plate or GOLD, { mat = o.glow and NEON or nil })
end

local function lanternOn(b, at, s, color)
	b.p("ball", v3(1.5 * s, 1.9 * s, 1.5 * s), at, color or rgb(255, 214, 130), { mat = NEON })
	for k = -1, 1, 2 do
		b.p("cyl", v3(0.9 * s, 0.35 * s, 0.9 * s), at + v3(0, k * 0.95 * s, 0), DARK)
	end
end

local function ring(b, n, r, y, size, color, o, z)
	for i = 1, n do
		local a = i / n * pi * 2
		b.p("block", size, CFrame.new(cos(a) * r, y + sin(a) * r, z or 0) * CFrame.Angles(0, 0, a), type(color) == "table" and color[i % #color + 1] or color, o)
	end
end
local function flat(b, n, r, y, size, color, o)
	for i = 1, n do
		local a = i / n * pi * 2
		b.p((o and o.shape) or "block", size, CFrame.new(cos(a) * r, y, sin(a) * r) * CFrame.Angles(0, -a, 0), type(color) == "table" and color[i % #color + 1] or color, o)
	end
end

local function rockPile(b, c1, c2, s)
	b.p("ball", v3(5, 3.6, 4.4) * s, v3(0, 1.2, 0) * s, c1, { mat = SLATE })
	b.p("ball", v3(3.4, 2.6, 3) * s, v3(2.4, 0.8, 1) * s, c2, { mat = SLATE })
	b.p("ball", v3(2.6, 2, 2.6) * s, v3(-2.2, 0.6, -1) * s, c2, { mat = SLATE })
	b.p("ball", v3(1.6, 1.2, 1.6) * s, v3(0.4, 0.4, -2.4) * s, c1, { mat = SLATE })
end

-- Assets.Ult ------------------------------------------------------------------------------------------------
function P.ult(parent)
	-- open hand: fingers up, palm towards -Z
	local b = start("palm")
	local skin = rgb(255, 236, 200)
	b.p("ball", v3(3.6, 3.8, 1.3), v3(0, 2, 0), skin)
	b.p("ball", v3(2.6, 2, 1.1), v3(0, 0.5, 0), skin)
	for i = 0, 3 do
		local x, l = -1.25 + i * 0.84, ({ 2.5, 3.1, 2.9, 2.2 })[i + 1]
		b.p("ball", v3(0.86, l, 0.86), v3(x, 3.5 + l * 0.36, 0), skin, { rot = { 0, 0, (1.5 - i) * -4 } })
	end
	b.p("ball", v3(0.95, 2.4, 0.95), v3(-2, 2, -0.2), skin, { rot = { 0, 0, 46 } })
	b.p("ball", v3(1.7, 1.7, 0.4), v3(0, 2, -0.6), GOLD, { mat = NEON })
	b.finish(parent)

	b = start("arrow")
	b.p("cyl", v3(0.4, 8, 0.4), v3(0, 4.4, 0), rgb(255, 238, 220), { mat = NEON })
	b.p("ball", v3(1.7, 3, 0.5), v3(0, 9.2, 0), rgb(255, 190, 214))
	b.p("ball", v3(0.6, 2.2, 0.9), v3(0, 9.4, 0), WHITE, { mat = NEON })
	for i = 0, 2 do
		b.p("ball", v3(0.2, 2.4, 1.6), CFrame.new(0, 1, 0) * CFrame.Angles(0, i * pi * 2 / 3, 0) * CFrame.new(0, 0, 0.8) * CFrame.Angles(0.35, 0, 0), rgb(255, 130, 176))
	end
	b.finish(parent)

	b = start("drum")
	b.p("cyl", v3(6.4, 3.6, 6.4), v3(0, 3.6, 0), RED, { rot = { 90, 0, 0 } })
	b.p("cyl", v3(5.8, 3.9, 5.8), v3(0, 3.6, 0), rgb(255, 244, 214), { rot = { 90, 0, 0 } })
	for s = -1, 1, 2 do
		ring(b, 12, 3.1, 3.6, v3(0.5, 0.5, 0.5), GOLD, nil, s * 1.75)
	end
	for i = 0, 2 do
		local a = i / 3 * pi * 2
		b.p("ball", v3(1.8, 1, 0.3), CFrame.new(cos(a) * 1, 3.6 + sin(a) * 1, -1.98) * CFrame.Angles(0, 0, a + 1), DARK)
	end
	b.finish(parent)

	b = start("icecluster")
	for i, d in ipairs({ { 0, 9, 2.4, 0, 0 }, { 1.8, 6, 1.8, 0, -22 }, { -1.7, 6.6, 1.8, 0.4, 20 }, { 0.4, 5, 1.6, 1.7, 0 }, { -0.4, 4.6, 1.6, -1.6, 0 } }) do
		local cf = CFrame.new(d[1], 0, d[4]) * CFrame.Angles(d[4] * 0.18, i, math.rad(d[5]))
		b.p("block", v3(d[3], d[2] * 0.7, d[3]), cf * CFrame.new(0, d[2] * 0.35, 0), i % 2 == 0 and rgb(150, 214, 255) or rgb(210, 244, 255), { mat = M.Ice, t = 0.1 })
		b.p("ball", v3(d[3] * 0.96, d[2] * 0.7, d[3] * 0.96), cf * CFrame.new(0, d[2] * 0.68, 0), rgb(236, 252, 255), { mat = NEON, t = 0.2 })
	end
	b.finish(parent)

	-- serpent dragon head, jaw animated
	b = Builder.new("dragonhead")
	b.joint("Body", v3(0, 3, 0))
	b.joint("Jaw", v3(0, 2.2, -0.4), "Body")
	local c, c2 = rgb(240, 244, 255), rgb(200, 220, 250)
	b.add("Body", "ball", v3(4.2, 3.8, 4.4), v3(0, 3.3, 0.4), c)
	b.add("Body", "ball", v3(3, 2.1, 4.4), v3(0, 2.9, -2.6), c)
	b.add("Body", "ball", v3(1.9, 1.2, 1.4), v3(0, 3.5, -4.2), c2)
	b.pair("Body", "Body", "ball", v3(0.5, 0.5, 0.5), v3(0.6, 3.8, -4.7), DARK)
	b.pair("Body", "Body", "ball", v3(1.6, 0.7, 1.7), v3(1.2, 4.6, -1.1), c2, { rot = { -14, 20, -14 } })
	b.eyes("Body", v3(1.35, 3.9, -1.7), 0.75, rgb(255, 240, 140), { pupil = DARK })
	b.pair("Body", "Body", "ball", v3(0.4, 1.4, 0.4), v3(0.95, 1.9, -4.1), WHITE)
	for s = -1, 1, 2 do
		b.chain("Body", { v3(s * 1.1, 4.8, 0.2), v3(s * 1.7, 6.2, 1.4), v3(s * 1.5, 7.4, 3), v3(s * 2.1, 8, 4.4) }, 0.9, 0.3, GOLD)
		b.chain("Body", { v3(s * 1.2, 2.7, -4.4), v3(s * 3, 2.6, -4), v3(s * 4.4, 3.6, -2), v3(s * 5, 3.2, 0.4) }, 0.36, 0.14, GOLD)
		b.add("Body", "ball", v3(0.6, 2.4, 1.6), v3(s * 2.1, 3.6, 1.2), c2, { rot = { -30, s * 30, 0 } })
	end
	for i = 0, 5 do
		b.add("Body", "ball", v3(1.3, 2.4, 2.6), v3((i % 2 - 0.5) * 1.6, 4.6 - i * 0.55, 2.2 + i * 0.35), i % 2 == 0 and c2 or c, { rot = { -52 - i * 6, 0, 0 } })
	end
	b.add("Jaw", "ball", v3(2.4, 1, 4), v3(0, 1.7, -2.2), c2)
	b.pair("Jaw", "Jaw", "ball", v3(0.32, 0.9, 0.32), v3(0.8, 2.2, -3.5), WHITE)
	b.add("Jaw", "ball", v3(1.1, 0.4, 2.8), v3(0, 2.1, -2.4), rgb(255, 110, 120))
	b.add("Jaw", "ball", v3(0.9, 1.8, 0.7), v3(0, 0.9, -3.4), c, { rot = { 20, 0, 0 } })
	b.finish(parent)

	b = start("moon")
	b.p("ball", v3(20, 20, 4), v3(0, 10, 0), rgb(246, 244, 230), { mat = NEON })
	b.p("ball", v3(19, 19, 4.4), v3(0, 10, -0.1), rgb(226, 222, 236))
	for _, k in ipairs({ { 3.4, 13.4, 5 }, { -4, 11.6, 3.6 }, { 1.4, 6.4, 4.2 }, { -3.4, 5.8, 2.6 }, { 6, 8.4, 2.4 }, { -0.6, 15.6, 2.2 } }) do
		b.p("ball", v3(k[3], k[3], 0.7), v3(k[1], k[2], -2.05 + math.abs(k[1]) * 0.05), rgb(196, 190, 216))
	end
	b.finish(parent)

	b = start("mountain")
	for _, k in ipairs({ { 0, 0, 22, 24 }, { 7, 2, 15, 15 }, { -7.5, -1, 14, 17 }, { 1.5, 7, 15, 13 }, { -1, -7, 15, 14 } }) do
		b.p("ball", v3(k[3], k[4] * 0.9, k[3]), v3(k[1], k[4] * 0.3, k[2]), rgb(116, 108, 122), { mat = SLATE })
		b.p("ball", v3(k[3] * 0.5, k[4] * 0.8, k[3] * 0.5), v3(k[1], k[4] * 0.66, k[2]), rgb(146, 138, 150), { mat = SLATE })
	end
	b.p("ball", v3(9, 9, 9), v3(0, 23, 0), rgb(246, 250, 255), { mat = M.Snow })
	b.p("ball", v3(24, 5, 24), v3(0, 1, 0), rgb(92, 128, 80), { mat = GRASS })
	for i = 1, 7 do
		local a = i / 7 * pi * 2
		b.p("ball", v3(2, 5, 2), v3(cos(a) * 10, 4.4, sin(a) * 10), rgb(60, 122, 74), { mat = GRASS })
	end
	b.finish(parent)

	b = start("spire")
	b.p("ball", v3(3.8, 7, 3.6), v3(0, 2.4, 0), rgb(146, 124, 100), { mat = SLATE })
	b.p("ball", v3(2.4, 8, 2.4), v3(0.2, 4.4, 0), rgb(170, 146, 116), { mat = SLATE, rot = { 0, 20, -4 } })
	b.p("ball", v3(1.8, 5, 1.8), v3(1.6, 2.4, 0.5), rgb(122, 100, 82), { mat = SLATE, rot = { 0, 0, -18 } })
	b.p("ball", v3(1.7, 4.2, 1.7), v3(-1.5, 2, -0.4), rgb(122, 100, 82), { mat = SLATE, rot = { 0, 0, 20 } })
	b.finish(parent)

	b = start("sun")
	b.p("ball", v3(13, 13, 5), v3(0, 10, 0), rgb(255, 214, 92), { mat = NEON })
	b.p("ball", v3(10.4, 10.4, 5.6), v3(0, 10, -0.2), rgb(255, 246, 200), { mat = NEON })
	for i = 1, 12 do
		local a = i / 12 * pi * 2
		local l = i % 2 == 0 and 5.4 or 3.4
		b.p("ball", v3(1.6, l, 1.2), CFrame.new(sin(a) * (6.4 + l * 0.4), 10 + cos(a) * (6.4 + l * 0.4), 0) * CFrame.Angles(0, 0, -a), i % 2 == 0 and rgb(255, 176, 46) or rgb(255, 226, 120), { mat = NEON })
	end
	b.p("cyl", v3(15.4, 0.8, 15.4), v3(0, 10, 0.9), rgb(255, 160, 40), { rot = { 90, 0, 0 } })
	b.finish(parent)

	b = start("blade")
	b.p("ball", v3(1.5, 14, 0.5), v3(0.1, 11, 0), rgb(236, 244, 255), { rot = { 0, 0, -1 } })
	b.p("ball", v3(0.5, 13, 0.6), v3(-0.5, 10.6, 0), WHITE, { mat = NEON })
	b.p("ball", v3(3.4, 0.6, 2), v3(0, 4.1, 0), GOLD)
	b.p("cyl", v3(0.7, 3.8, 0.7), v3(0, 2, 0), DARK)
	for i = 0, 3 do
		b.p("ball", v3(0.84, 0.4, 0.84), v3(0, 0.7 + i * 0.9, 0), RED)
	end
	b.p("ball", v3(0.9, 0.9, 0.9), v3(0, 0.1, 0), GOLD)
	b.finish(parent)

	b = start("boulder")
	b.p("ball", v3(10, 9.6, 10), v3(0, 5, 0), rgb(146, 128, 110), { mat = SLATE })
	for i = 1, 12 do
		local a, y = i * 2.4, 1 - (i - 0.5) / 6
		local r = math.sqrt(math.max(0, 1 - y * y))
		b.p("ball", v3(1, 0.8, 1) * rnd(2.6, 4.4), v3(cos(a) * r * 4.1, 5 + y * 4, sin(a) * r * 4.1), i % 2 == 0 and rgb(120, 102, 88) or rgb(166, 148, 126), { mat = SLATE })
	end
	b.finish(parent)

	b = start("wall")
	for i = -3, 3 do
		local h = 10.6 - math.abs(i) * 0.9 + (i % 2) * 0.8
		b.p("block", v3(5.2, h, 3), v3(i * 4.6, h / 2, math.abs(i) * 0.4), i % 2 == 0 and rgb(150, 132, 112) or rgb(128, 110, 94), { mat = SLATE, rot = { 0, i * -4, i * 1.2 } })
		b.p("wedge", v3(5, 1.6, 3), v3(i * 4.6, h + 0.6, math.abs(i) * 0.4), rgb(110, 150, 84), { mat = GRASS })
	end
	b.p("ball", v3(4.4, 4.4, 1), v3(0, 5.6, -1.5), rgb(255, 206, 110), { mat = NEON })
	b.p("ball", v3(3, 3, 1.2), v3(0, 5.6, -1.6), rgb(128, 110, 94), { mat = SLATE })
	b.finish(parent)

	b = start("log")
	b.p("cyl", v3(2, 4.6, 2), v3(0, 2.3, 0), rgb(132, 92, 60), { mat = WOOD })
	b.p("cyl", v3(1.6, 4.7, 1.6), v3(0, 2.3, 0), rgb(226, 188, 136))
	b.p("cyl", v3(0.9, 4.76, 0.9), v3(0, 2.3, 0), rgb(196, 150, 100))
	b.p("cyl", v3(0.6, 1.4, 0.6), v3(1.2, 3, 0), rgb(132, 92, 60), { rot = { 0, 0, -56 }, mat = WOOD })
	b.p("ball", v3(1.1, 0.4, 0.9), v3(1.9, 3.7, 0), rgb(120, 186, 90))
	b.p("block", v3(0.9, 1.7, 0.1), v3(0, 2.6, -1.02), IVORY)
	b.p("block", v3(0.5, 0.9, 0.12), v3(0, 2.6, -1.06), RED)
	b.finish(parent)
end

-- Assets.Scrolls ----------------------------------------------------------------------------------------------
function P.scrolls(parent)
	for id, s in pairs({
		bamboo = { paper = rgb(236, 226, 186), band = rgb(70, 160, 76), knob = rgb(150, 190, 90), glow = rgb(150, 255, 130) },
		storm = { paper = rgb(214, 228, 250), band = rgb(52, 92, 206), knob = rgb(200, 214, 236), glow = rgb(130, 200, 255) },
		celestial = { paper = rgb(255, 244, 220), band = rgb(200, 60, 80), knob = GOLD, glow = rgb(255, 224, 120) },
	}) do
		local b = start(id)
		local y = 3.4
		b.p("cyl", v3(3, 6, 3), v3(0, y, 0), s.paper, { rot = { 0, 0, 90 } })
		b.p("cyl", v3(1.1, 8.4, 1.1), v3(0, y, 0), TIMBER, { rot = { 0, 0, 90 } })
		for k = -1, 1, 2 do
			b.p("cyl", v3(3.3, 0.6, 3.3), v3(k * 2.9, y, 0), s.band, { rot = { 0, 0, 90 } })
			b.p("ball", v3(1.3, 1.7, 1.7), v3(k * 4.3, y, 0), s.knob)
		end
		b.p("cyl", v3(3.2, 1, 3.2), v3(0, y, 0), s.band, { rot = { 0, 0, 90 } })
		-- the loose end with a glowing seal
		b.p("block", v3(5.4, 3, 0.2), v3(0, y - 2.4, -1.4), s.paper, { rot = { 10, 0, 0 } })
		b.p("ball", v3(1.9, 1.9, 0.5), v3(0, y, -1.5), s.glow, { mat = NEON })
		b.p("ball", v3(1.2, 1.2, 0.6), v3(0, y, -1.6), s.band)
		for i = 0, 2 do
			b.p("block", v3(0.4, 1.5 - i * 0.3, 0.12), v3(-1.2 + i * 1.2, y - 2.3, -1.56), DARK, { rot = { 10, 0, 0 } })
		end
		b.p("ball", v3(0.7, 2.2, 0.5), v3(1.1, y - 1.9, -1.8), s.band, { rot = { 0, 0, 14 } })
		b.finish(parent)
	end
end

-- Map kit --------------------------------------------------------------------------------------------------------
local KIT = {}
function KIT.banner(b)
	b.p("cyl", v3(0.7, 14, 0.7), v3(0, 7, 0), TIMBER)
	b.p("cyl", v3(0.5, 5.4, 0.5), v3(0, 13, -0.3), TIMBER, { rot = { 0, 0, 90 } })
	b.p("block", v3(4.4, 8.4, 0.25), v3(0, 8.7, -0.5), RED)
	b.p("block", v3(4.4, 0.9, 0.3), v3(0, 5, -0.52), GOLD)
	b.p("ball", v3(2.8, 2.8, 0.3), v3(0, 9.8, -0.62), IVORY)
	b.p("ball", v3(1.5, 1.5, 0.4), v3(0, 9.8, -0.7), DARKRED)
	b.p("ball", v3(1.1, 1.4, 1.1), v3(0, 14.3, 0), GOLD)
end
-- the village guardian: a stone sage with a spirit ribcage behind and a ring of light
function KIT.monument(b)
	b.p("cyl", v3(20, 2, 20), v3(0, 1, 0), STONE, { mat = COBBLE })
	b.p("cyl", v3(16.4, 1.6, 16.4), v3(0, 2.6, 0), STONE2, { mat = COBBLE })
	flat(b, 12, 7.6, 3.6, v3(4.6, 2.2, 3.6), { rgb(255, 196, 214), rgb(255, 222, 232) }, { shape = "ball" })
	local s = rgb(206, 208, 224)
	b.p("ball", v3(11, 4.4, 9), v3(0, 5.2, 0), s) -- crossed legs
	b.pair("Body", "Body", "ball", v3(5, 3.4, 5), v3(4, 5, -1.6), s)
	b.p("ball", v3(7.4, 8.6, 5.6), v3(0, 10, 0.2), s)
	b.p("ball", v3(5, 5.6, 5), v3(0, 16.4, 0), s)
	b.p("ball", v3(4.6, 2, 4.6), v3(0, 18.4, 0.2), rgb(150, 154, 180))
	b.p("ball", v3(1.7, 2.2, 1.7), v3(0, 20, 0.2), rgb(150, 154, 180))
	b.pair("Body", "Body", "ball", v3(1.2, 0.34, 0.5), v3(1.1, 16.4, -2.4), DARK)
	b.p("ball", v3(0.9, 0.9, 0.5), v3(0, 17.7, -2.36), rgb(120, 230, 255), { mat = NEON })
	b.pair("Body", "Body", "ball", v3(2.4, 6.4, 2.6), v3(4.2, 10.4, -0.4), s, { rot = { 24, 0, 16 } })
	b.pair("Body", "Body", "ball", v3(1.8, 1.8, 4.6), v3(2.2, 7.8, -3), s, { rot = { 0, 36, 0 } })
	b.p("ball", v3(3, 3, 3), v3(0, 8.4, -4.6), rgb(140, 236, 255), { mat = NEON, t = 0.1 })
	b.p("ball", v3(4.2, 4.2, 4.2), v3(0, 8.4, -4.6), rgb(140, 236, 255), { mat = M.ForceField })
	-- spirit ribs curling round from behind
	for i = 0, 4 do
		for k = -1, 1, 2 do
			local y, w = 6.4 + i * 2.6, 7.6 - math.abs(i - 1.5) * 0.7
			b.chain("Body", { v3(k * 0.8, y + 1.4, 4.4), v3(k * w * 0.7, y + 1.6, 4), v3(k * w, y + 0.8, 1), v3(k * w * 0.9, y, -2.4) }, 0.95, 0.4, rgb(96, 200, 255), { mat = NEON, t = 0.25 })
		end
	end
	b.chain("Body", { v3(0, 4.6, 4.8), v3(0, 10, 5.2), v3(0, 16, 4.8), v3(0, 21, 4) }, 1.5, 1, rgb(96, 200, 255), { mat = NEON, t = 0.25 })
	ring(b, 22, 7.6, 18, v3(0.9, 2.3, 0.7), { GOLD, rgb(255, 236, 170) }, { mat = NEON }, 5.6)
end
function KIT.lamp(b)
	b.p("cyl", v3(2.6, 0.8, 2.6), v3(0, 0.4, 0), STONE2, { mat = SLATE })
	b.p("cyl", v3(1.1, 4.4, 1.1), v3(0, 2.8, 0), STONE, { mat = SLATE })
	b.p("block", v3(2.8, 0.5, 2.8), v3(0, 5.1, 0), STONE2, { mat = SLATE })
	b.p("block", v3(1.7, 1.7, 1.7), v3(0, 6.2, 0), rgb(255, 214, 130), { mat = NEON })
	for i = 0, 3 do
		b.p("block", v3(0.35, 1.8, 0.35), v3((i % 2 - 0.5) * 2, 6.2, (math.floor(i / 2) - 0.5) * 2), STONE2)
	end
	b.p("ball", v3(4, 1.5, 4), v3(0, 7.4, 0), STONE2, { mat = SLATE })
	b.p("ball", v3(0.9, 1.3, 0.9), v3(0, 8.3, 0), STONE)
end
function KIT.shrine(b)
	b.p("block", v3(40, 3, 24), v3(0, 1.5, 0), STONE, { mat = COBBLE })
	for i = 0, 2 do
		b.p("block", v3(14 - i * 0.6, 1, 2), v3(0, 0.5 + i, -13 - (2 - i) * 1.9), STONE2, { mat = COBBLE })
	end
	for i = 0, 5 do
		local x = -16 + i * 6.4
		b.p("cyl", v3(1.7, 12, 1.7), v3(x, 9, -8.4), RED)
		b.p("cyl", v3(1.7, 12, 1.7), v3(x, 9, 8.4), RED)
	end
	b.p("block", v3(31, 11, 14), v3(0, 8.5, 1), IVORY)
	for i = -2, 2 do
		b.p("block", v3(5, 8.6, 0.4), v3(i * 6, 7.4, -6.1), i == 0 and DARK or rgb(255, 236, 190), { mat = i ~= 0 and NEON or nil, t = i ~= 0 and 0.15 or 0 })
		b.p("block", v3(0.4, 8.6, 0.6), v3(i * 6, 7.4, -6.2), TIMBER)
		b.p("block", v3(5.4, 0.4, 0.6), v3(i * 6, 9, -6.2), TIMBER)
	end
	b.p("block", v3(36, 1, 19), v3(0, 14.6, 0), TIMBER)
	roof(b, 0, 15, 0, 42, 27, 7)
	b.p("block", v3(19, 5, 9), v3(0, 23, 0), IVORY)
	for i = -1, 1 do
		b.p("block", v3(3.6, 3, 0.3), v3(i * 5.4, 23.4, -4.6), rgb(255, 236, 190), { mat = NEON, t = 0.15 })
	end
	roof(b, 0, 25.6, 0, 26, 16, 6)
	b.p("ball", v3(7, 7, 1.2), v3(0, 17.6, -13), GOLD)
	b.p("ball", v3(4.4, 4.4, 1.6), v3(0, 17.6, -13.2), rgb(120, 220, 255), { mat = NEON })
	for k = -1, 1, 2 do
		lanternOn(b, v3(k * 9.6, 11.4, -10.6), 1.3)
		lanternOn(b, v3(k * 16.4, 11.4, -10.6), 1.3)
	end
end
function KIT.pedestal(b)
	b.p("cyl", v3(9.6, 1, 9.6), v3(0, 0.5, 0), STONE2, { mat = COBBLE })
	b.p("cyl", v3(7.8, 2.6, 7.8), v3(0, 2, 0), STONE, { mat = COBBLE })
	b.p("cyl", v3(9, 0.9, 9), v3(0, 3.7, 0), IVORY)
	b.p("cyl", v3(7.6, 0.5, 7.6), v3(0, 4.3, 0), GOLD)
	b.p("cyl", v3(7, 0.6, 7), v3(0, 4.35, 0), DARK)
end
-- the Awakening Bell: a bronze bell under a roof, ringed by spirit fire
function KIT.awakenUp(b)
	b.p("cyl", v3(26, 1.6, 26), v3(0, 0.8, 0), STONE, { mat = COBBLE })
	b.p("cyl", v3(20, 1.2, 20), v3(0, 2, 0), STONE2, { mat = COBBLE })
	for i = 0, 3 do
		b.p("cyl", v3(1.8, 15, 1.8), v3((i % 2 - 0.5) * 16, 10, (math.floor(i / 2) - 0.5) * 12), RED)
	end
	b.p("block", v3(18, 1.2, 1.4), v3(0, 16.2, -6), DARKRED)
	b.p("block", v3(18, 1.2, 1.4), v3(0, 16.2, 6), DARKRED)
	b.p("block", v3(1.4, 1.2, 14), v3(0, 16.6, 0), DARKRED)
	roof(b, 0, 17.4, 0, 24, 19, 6.4, rgb(196, 84, 44), rgb(120, 44, 34))
	local br = rgb(186, 132, 62)
	b.p("cyl", v3(7.4, 6.4, 7.4), v3(0, 9.4, 0), br, { mat = METAL })
	b.p("ball", v3(7.4, 5, 7.4), v3(0, 12.6, 0), br, { mat = METAL })
	b.p("cyl", v3(8.2, 1, 8.2), v3(0, 6.4, 0), rgb(150, 100, 46), { mat = METAL })
	b.p("cyl", v3(7.8, 0.6, 7.8), v3(0, 9.6, 0), GOLD)
	b.p("ball", v3(2.2, 2.2, 0.8), v3(0, 8.2, -3.8), rgb(255, 170, 70), { mat = NEON })
	b.p("ball", v3(1.4, 2, 1.4), v3(0, 15.6, 0), DARK)
	b.p("cyl", v3(1.4, 9, 1.4), v3(8.6, 8.6, 0), TIMBER, { rot = { 0, 0, 90 }, mat = WOOD })
	for i = 1, 8 do
		local a = i / 8 * pi * 2
		local p = v3(cos(a) * 11, 0, sin(a) * 11)
		b.p("cyl", v3(1.8, 1.4, 1.8), p + v3(0, 2.2, 0), DARK)
		b.p("ball", v3(1.3, 2.6, 1.3), p + v3(0, 3.9, 0), i % 2 == 0 and rgb(255, 150, 50) or rgb(255, 210, 90), { mat = NEON })
	end
end
function KIT.scrollstand(b)
	b.p("cyl", v3(9, 1, 9), v3(0, 0.5, 0), STONE2, { mat = COBBLE })
	b.p("block", v3(7.6, 0.7, 4), v3(0, 2.6, 0), TIMBER, { mat = WOOD })
	for k = -1, 1, 2 do
		b.p("block", v3(0.9, 2.6, 3.4), v3(k * 3, 1.6, 0), DARK)
		b.p("wedge", v3(0.9, 1.4, 1.6), v3(k * 3.6, 3.6, 1), RED)
		b.p("wedge", v3(0.9, 1.4, 1.6), CFrame.new(k * 3.6, 3.6, -1) * CFrame.Angles(0, pi, 0), RED)
	end
	b.p("block", v3(8, 0.3, 4.4), v3(0, 3, 0), RED)
end
-- the Summoning Gate behind the scrolls
function KIT.summongate(b)
	b.p("cyl", v3(30, 1.6, 30), v3(0, 0.8, 0), STONE, { mat = COBBLE })
	torii(b, 20, 24, 2.4, rgb(66, 84, 190), DARK, { plate = rgb(140, 220, 255), glow = true })
	-- a swirling door of light
	ring(b, 18, 7.4, 10.4, v3(1.1, 2.7, 0.6), { rgb(120, 220, 255), rgb(190, 150, 255) }, { mat = NEON })
	b.p("ball", v3(13.6, 13.6, 0.5), v3(0, 10.4, 0.1), rgb(70, 60, 170), { mat = NEON, t = 0.45 })
	b.p("ball", v3(8, 8, 0.7), v3(0, 10.4, 0), rgb(170, 220, 255), { mat = NEON, t = 0.4 })
	for k = -1, 1, 2 do
		-- fox statues
		local x = k * 13.4
		b.p("block", v3(4, 2.4, 4), v3(x, 2.6, -5), STONE2, { mat = COBBLE })
		b.p("ball", v3(2.6, 4, 3), v3(x, 5.6, -4.8), IVORY)
		b.p("ball", v3(2.3, 2.2, 2.4), v3(x, 8.2, -5.6), IVORY)
		b.p("ball", v3(0.9, 0.9, 1.6), v3(x, 7.9, -6.9), IVORY)
		b.p("ball", v3(0.7, 1.7, 0.5), v3(x - 0.7, 9.6, -5.4), RED)
		b.p("ball", v3(0.7, 1.7, 0.5), v3(x + 0.7, 9.6, -5.4), RED)
		b.chain("Body", { v3(x, 4.4, -3.4), v3(x, 5.6, -1.4), v3(x, 8, -1), v3(x, 9.6, -2) }, 1.2, 0.8, IVORY)
		b.p("ball", v3(1.9, 0.7, 1.9), v3(x, 6.9, -5), RED)
	end
end
function KIT.fuser(b)
	b.p("cyl", v3(22, 1.4, 22), v3(0, 0.7, 0), STONE, { mat = COBBLE })
	b.p("cyl", v3(10, 1.6, 10), v3(0, 2.2, 0), DARK)
	b.p("ball", v3(11.6, 8.6, 11.6), v3(0, 5.6, 0), rgb(70, 62, 96), { mat = METAL })
	b.p("cyl", v3(11.4, 1.2, 11.4), v3(0, 8.8, 0), GOLD)
	b.p("cyl", v3(9.6, 1.3, 9.6), v3(0, 8.85, 0), rgb(255, 214, 90), { mat = NEON })
	for i = 1, 3 do
		local a = i / 3 * pi * 2 + pi / 2
		b.p("cyl", v3(1.8, 6, 1.8), v3(cos(a) * 5, 3, sin(a) * 5), GOLD, { rot = { 0, 0, 0 } })
		b.p("ball", v3(3, 3, 3), v3(cos(a) * 8.6, 13, sin(a) * 8.6), rgb(255, 230, 140), { mat = NEON })
		b.chain("Body", { v3(cos(a) * 8.6, 11.4, sin(a) * 8.6), v3(cos(a + 0.4) * 6.4, 11, sin(a + 0.4) * 6.4), v3(cos(a + 0.7) * 3, 10, sin(a + 0.7) * 3) }, 0.8, 0.4, rgb(255, 200, 80), { mat = NEON, t = 0.2 })
	end
	b.pair("Body", "Body", "ball", v3(1.6, 3.4, 3.4), v3(6.2, 6, 0), GOLD)
end
function KIT.portal(b)
	b.p("cyl", v3(26, 1.6, 26), v3(0, 0.8, 0), STONE2, { mat = COBBLE })
	b.p("cyl", v3(20, 1, 20), v3(0, 2, 0), STONE, { mat = COBBLE })
	ring(b, 20, 11, 14, v3(2.8, 3.8, 3), { STONE, STONE2 }, { mat = SLATE })
	ring(b, 20, 9.2, 14, v3(0.8, 3.2, 1.6), { rgb(214, 130, 255), rgb(130, 210, 255) }, { mat = NEON })
	b.p("ball", v3(18.6, 18.6, 0.6), v3(0, 14, 0), rgb(120, 60, 210), { mat = NEON, t = 0.4 })
	b.p("ball", v3(11, 11, 0.9), v3(0, 14, 0), rgb(196, 150, 255), { mat = NEON, t = 0.4 })
	for k = -1, 1, 2 do
		b.p("block", v3(3.6, 8, 4), v3(k * 10.6, 5, 0), DARK)
		b.p("wedge", v3(3.6, 3, 4), v3(k * 10.6, 10.5, 0), GOLD)
		b.p("ball", v3(2, 2, 2), v3(k * 10.6, 6.6, -2.2), rgb(214, 130, 255), { mat = NEON })
	end
	b.p("ball", v3(3.6, 3.6, 3.6), v3(0, 26.4, 0), GOLD)
end
function KIT.relicshop(b)
	b.p("block", v3(24, 1.6, 18), v3(0, 0.8, 0), STONE, { mat = COBBLE })
	b.p("block", v3(20, 11, 10), v3(0, 7, 3), rgb(236, 220, 190))
	b.p("block", v3(20.4, 1, 10.4), v3(0, 12.6, 3), TIMBER)
	for k = -1, 1, 2 do
		b.p("cyl", v3(1.4, 12, 1.4), v3(k * 10.4, 7.4, -6.4), rgb(34, 140, 116))
		lanternOn(b, v3(k * 7, 10.4, -6.8), 1.1, rgb(140, 255, 210))
	end
	b.p("block", v3(18, 3.6, 3), v3(0, 3.4, -4.6), TIMBER, { mat = WOOD })
	b.p("block", v3(19, 0.6, 4), v3(0, 5.4, -4.6), rgb(34, 140, 116))
	roof(b, 0, 13.4, 0, 27, 20, 6.4, rgb(32, 132, 116), rgb(18, 80, 82))
	for i = -2, 2 do
		b.p("ball", v3(1.5, 2.2, 1.5), v3(i * 3.4, 6.8, -4.6), i % 2 == 0 and rgb(110, 255, 200) or rgb(255, 216, 100), { mat = NEON })
	end
	b.p("ball", v3(5, 5, 1.2), v3(0, 15.6, -10), rgb(110, 255, 200), { mat = NEON })
	b.p("ball", v3(3, 3.6, 1.6), v3(0, 15.6, -10.2), DARK)
end
function KIT.chest(b)
	b.p("cyl", v3(18, 1.2, 18), v3(0, 0.6, 0), STONE, { mat = COBBLE })
	b.p("block", v3(11, 5, 7), v3(0, 3.7, 0), RED)
	b.p("cyl", v3(7, 11, 7), v3(0, 6.2, 0), RED, { rot = { 0, 0, 90 } })
	for k = -1, 1 do
		b.p("block", v3(1.1, 5.2, 7.3), v3(k * 4.4, 3.7, 0), GOLD)
		b.p("cyl", v3(7.4, 1.1, 7.4), v3(k * 4.4, 6.2, 0), GOLD, { rot = { 0, 0, 90 } })
	end
	b.p("block", v3(11.3, 0.8, 7.4), v3(0, 6.1, 0), GOLD)
	b.p("ball", v3(2.4, 2.8, 1.2), v3(0, 5.6, -3.8), rgb(255, 240, 170), { mat = NEON })
	for i = 1, 7 do
		b.p("cyl", v3(1.7, 0.4, 1.7), v3(-5 + i * 1.5, 1.5, -5.6 + (i % 3) * 0.8), GOLD, { rot = { rnd(-30, 30), 0, rnd(-30, 30) } })
	end
end
function KIT.board(b)
	b.p("block", v3(14, 1.4, 4), v3(0, 0.7, 0), STONE, { mat = COBBLE })
	for k = -1, 1, 2 do
		b.p("cyl", v3(1.4, 18, 1.4), v3(k * 6.8, 9.4, 0), RED)
	end
	b.p("block", v3(13, 15, 1), v3(0, 10.2, -0.2), DARK)
	b.p("block", v3(13.6, 0.8, 1.4), v3(0, 2.6, -0.2), GOLD)
	roof(b, 0, 17.8, 0, 17, 6, 3)
end
-- the Technique Dojo
function KIT.dojo(b)
	b.p("block", v3(38, 2, 28), v3(0, 1, 0), STONE, { mat = COBBLE })
	b.p("block", v3(12, 1, 3), v3(0, 0.5, -15.4), STONE2, { mat = COBBLE })
	b.p("block", v3(34, 1, 24), v3(0, 2.4, 0), rgb(196, 146, 96), { mat = WOOD })
	b.p("block", v3(34, 11, 1), v3(0, 8, 11.4), IVORY)
	for k = -1, 1, 2 do
		b.p("block", v3(1, 11, 22), v3(k * 16.4, 8, 0.6), IVORY)
		b.p("cyl", v3(1.6, 13, 1.6), v3(k * 16.4, 8.6, -11), RED)
		b.p("cyl", v3(1.6, 13, 1.6), v3(k * 6.6, 8.6, -11), RED)
		b.p("block", v3(8.6, 8.6, 0.3), v3(k * 11.4, 7.6, -11), rgb(255, 238, 200), { mat = NEON, t = 0.25 })
		b.p("block", v3(0.4, 8.6, 0.6), v3(k * 11.4, 7.6, -11.1), TIMBER)
		b.p("block", v3(8.6, 0.4, 0.6), v3(k * 11.4, 8.6, -11.1), TIMBER)
		lanternOn(b, v3(k * 6.6, 12.4, -13.6), 1.3, rgb(255, 170, 110))
	end
	b.p("block", v3(37, 1.2, 26), v3(0, 14.4, 0), TIMBER)
	roof(b, 0, 15, 0, 42, 31, 8, rgb(150, 52, 78), rgb(92, 28, 52))
	b.p("block", v3(20, 4.4, 10), v3(0, 24, 0), IVORY)
	roof(b, 0, 26.2, 0, 26, 16, 5.6, rgb(150, 52, 78), rgb(92, 28, 52))
	-- five element seals inside and a hanging scroll
	for i, col in ipairs({ rgb(84, 230, 160), rgb(255, 110, 50), rgb(110, 180, 255), rgb(60, 150, 240), rgb(190, 130, 70) }) do
		local x = (i - 3) * 5.6
		b.p("ball", v3(3.6, 3.6, 0.6), v3(x, 9.6, 10.7), col, { mat = NEON })
		b.p("ball", v3(2, 2, 0.8), v3(x, 9.6, 10.6), IVORY)
	end
	b.p("ball", v3(7.4, 7.4, 1.2), v3(0, 18, -16), GOLD)
	b.p("ball", v3(5, 5, 1.6), v3(0, 18, -16.2), DARKRED)
	b.p("ball", v3(2.4, 2.4, 2), v3(0, 18, -16.4), IVORY, { mat = NEON })
	-- training posts at the front
	for k = -1, 1, 2 do
		b.p("cyl", v3(1.4, 7, 1.4), v3(k * 15, 3.5, -18), TIMBER, { mat = WOOD })
		for i = 0, 2 do
			b.p("cyl", v3(0.5, 3, 0.5), v3(k * 15, 3 + i * 1.5, -19), TIMBER, { rot = { 90, i * 50 - 50, 0 } })
		end
	end
end
-- the Eye Shrine: a great carved eye over a moonlit basin
function KIT.eyeshrine(b)
	b.p("cyl", v3(28, 1.6, 28), v3(0, 0.8, 0), rgb(96, 82, 128), { mat = COBBLE })
	b.p("cyl", v3(20, 1.2, 20), v3(0, 2.1, 0), rgb(66, 54, 98), { mat = COBBLE })
	b.p("cyl", v3(11, 1.6, 11), v3(0, 3.2, -1), rgb(120, 104, 156), { mat = SLATE })
	b.p("cyl", v3(9, 1.7, 9), v3(0, 3.25, -1), rgb(190, 130, 255), { mat = NEON, t = 0.15 })
	for k = -1, 1, 2 do
		b.p("block", v3(3.4, 17, 3.4), v3(k * 10.6, 10, 5), rgb(66, 54, 98), { mat = SLATE, rot = { 0, 0, k * -5 } })
		b.p("ball", v3(3, 4.4, 3), v3(k * 9.8, 20, 5), rgb(255, 120, 200), { mat = NEON })
		for i = 0, 2 do
			b.p("ball", v3(1.4, 1.4, 0.5), v3(k * (11 - i * 0.4), 6 + i * 4, 3.2), rgb(255, 190, 90), { mat = NEON })
		end
	end
	-- the eye
	b.p("ball", v3(19, 11, 3.4), v3(0, 15.6, 5), rgb(66, 54, 98), { mat = SLATE })
	b.p("ball", v3(15.6, 8.4, 3.8), v3(0, 15.6, 4.7), rgb(250, 240, 255))
	b.p("ball", v3(7.6, 7.6, 3.4), v3(0, 15.6, 4), rgb(196, 60, 220), { mat = NEON })
	ring(b, 6, 2.6, 15.6, v3(0.9, 1.6, 0.4), rgb(255, 214, 240), { mat = NEON }, 2.3)
	b.p("ball", v3(3, 3, 3.6), v3(0, 15.6, 3.6), rgb(16, 6, 28))
	for i = -3, 3 do
		b.p("ball", v3(0.8, 3.6 - math.abs(i) * 0.4, 0.8), v3(i * 2.4, 21.6 - math.abs(i) * 0.6, 5), rgb(255, 190, 90), { rot = { 0, 0, i * -13 } })
	end
end
function KIT.gate(b)
	torii(b, 20, 23, 2.2, RED, DARK)
	for k = -1, 1, 2 do
		lanternOn(b, v3(k * 7.4, 15.4, 0), 1.3)
	end
end

-- training props
KIT["train_dummy"] = function(b)
	local straw = rgb(230, 190, 110)
	for k = -1, 1 do
		local x, z = k * 6, math.abs(k) * 1.4
		b.p("cyl", v3(0.9, 9, 0.9), v3(x, 4.5, z), TIMBER, { mat = WOOD })
		b.p("ball", v3(3.4, 5, 3), v3(x, 5.6, z), straw)
		b.p("ball", v3(2.6, 2.6, 2.6), v3(x, 9.4, z), straw)
		b.p("cyl", v3(0.9, 6.6, 0.9), v3(x, 6.8, z), straw, { rot = { 0, 0, 90 } })
		b.p("cyl", v3(3.6, 0.6, 3.2), v3(x, 5, z), RED)
		b.p("ball", v3(1.9, 1.9, 0.4), v3(x, 6.6, z - 1.5), RED)
		b.p("ball", v3(1, 1, 0.5), v3(x, 6.6, z - 1.6), IVORY)
		b.p("ball", v3(3.6, 1, 3.6), v3(x, 10.4, z), rgb(200, 156, 84))
	end
end
KIT["train_bamboo"] = function(b)
	for i = 0, 8 do
		local h = 9 + (i * 5) % 7
		local x, z = (i % 5 - 2) * 3.2, (i % 2) * 3 - 1
		b.p("cyl", v3(1.4, h, 1.4), v3(x, h / 2, z), i % 2 == 0 and rgb(128, 190, 84) or rgb(158, 210, 104))
		for y = 2, h, 3 do
			b.p("cyl", v3(1.7, 0.3, 1.7), v3(x, y, z), rgb(90, 146, 60))
		end
	end
	b.p("cyl", v3(0.9, 17, 0.9), v3(0, 6, -2), rgb(214, 176, 110), { rot = { 0, 0, 90 } })
end
KIT["train_falls"] = function(b)
	for i = -2, 2 do
		b.p("ball", v3(7, 17 - math.abs(i) * 3, 7), v3(i * 4.4, 6 - math.abs(i), 3.4), i % 2 == 0 and STONE or STONE2, { mat = SLATE })
	end
	b.p("block", v3(6, 13, 0.8), v3(0, 7, -0.4), rgb(150, 230, 255), { mat = M.Glass, t = 0.2 })
	for i = -1, 1 do
		b.p("block", v3(0.8, 13, 1), v3(i * 2, 7, -0.6), WHITE, { mat = NEON, t = 0.25 })
	end
	b.p("ball", v3(11, 2, 7), v3(0, 0.6, -1.4), rgb(80, 190, 250), { mat = M.Glass, t = 0.1 })
	b.p("ball", v3(8, 2, 3), v3(0, 1, -1), WHITE, { mat = NEON, t = 0.35 })
	b.p("ball", v3(4, 2, 3.4), v3(0, 1.6, -3.4), STONE2, { mat = SLATE })
end
KIT["train_brazier"] = function(b)
	b.p("cyl", v3(4, 4, 4), v3(0, 2, 0), DARK)
	b.p("ball", v3(11, 5, 11), v3(0, 5.4, 0), rgb(80, 66, 84), { mat = METAL })
	b.p("cyl", v3(11.2, 1, 11.2), v3(0, 6.8, 0), GOLD)
	for i = 1, 7 do
		local a = i / 7 * pi * 2
		b.p("ball", v3(3, 6, 3), v3(cos(a) * 2.8, 9, sin(a) * 2.8), i % 2 == 0 and rgb(255, 120, 40) or rgb(255, 180, 60), { mat = NEON, t = 0.1 })
	end
	b.p("ball", v3(4, 10, 4), v3(0, 11, 0), rgb(255, 230, 140), { mat = NEON, t = 0.05 })
	flat(b, 4, 6.4, 3, v3(1.2, 6, 1.2), GOLD, { shape = "ball" })
end
KIT["train_geode"] = function(b)
	b.p("ball", v3(14, 6, 11), v3(0, 1.4, 1), STONE2, { mat = SLATE })
	for i, d in ipairs({ { 0, 14, 3.6, 0 }, { 4, 9, 2.8, -20 }, { -4, 10, 2.8, 18 }, { 6, 6, 2.2, -36 }, { -6.4, 6, 2.2, 34 }, { 1.6, 7, 2.4, -8, -3 }, { -2, 6, 2, 10, -3 } }) do
		local cf = CFrame.new(d[1], 1.4, d[5] or 0) * CFrame.Angles(d[5] and 0.3 or 0, i, math.rad(d[4]))
		b.p("block", v3(d[3], d[2] * 0.7, d[3]), cf * CFrame.new(0, d[2] * 0.35, 0), i % 2 == 0 and rgb(196, 110, 255) or rgb(232, 160, 255), { mat = NEON, t = 0.12 })
		b.p("ball", v3(d[3], d[2] * 0.5, d[3]), cf * CFrame.new(0, d[2] * 0.7, 0), rgb(250, 220, 255), { mat = NEON, t = 0.12 })
	end
end
KIT["train_drum"] = function(b)
	for k = -1, 1, 2 do
		b.p("block", v3(1.4, 9, 6), v3(k * 6.4, 4.5, 1), TIMBER, { mat = WOOD })
	end
	b.p("block", v3(14, 1.2, 6.6), v3(0, 1, 1), TIMBER, { mat = WOOD })
	b.p("cyl", v3(11, 6.4, 11), v3(0, 8, 1), rgb(66, 90, 206), { rot = { 90, 0, 0 } })
	b.p("cyl", v3(10, 6.8, 10), v3(0, 8, 1), rgb(250, 240, 220), { rot = { 90, 0, 0 } })
	ring(b, 16, 5.3, 8, v3(0.8, 0.8, 0.6), GOLD, nil, -2.2)
	for i = 0, 2 do
		local a = i / 3 * pi * 2
		b.p("ball", v3(3, 1.6, 0.3), CFrame.new(cos(a) * 1.7, 8 + sin(a) * 1.7, -2.5) * CFrame.Angles(0, 0, a + 1), rgb(66, 90, 206))
	end
	b.pair("Body", "Body", "ball", v3(1, 4.4, 1), v3(5, 15.4, 1), rgb(255, 236, 120), { mat = NEON, rot = { 0, 0, -20 } })
end
KIT["train_skull"] = function(b)
	local bone = rgb(240, 230, 210)
	b.p("ball", v3(11, 9, 9), v3(0, 6, 2), bone)
	b.p("ball", v3(8, 5, 9), v3(0, 4.6, -3), bone)
	b.pair("Body", "Body", "ball", v3(2.8, 2.6, 2), v3(2.6, 6.6, -2), DARK)
	b.pair("Body", "Body", "ball", v3(1.3, 1.3, 1.3), v3(2.6, 6.6, -2.7), rgb(255, 80, 60), { mat = NEON })
	b.pair("Body", "Body", "ball", v3(1, 1, 0.8), v3(1.1, 5.4, -7.2), DARK)
	for i = 0, 3 do
		b.pair("Body", "Body", "ball", v3(0.9, 2.4, 0.9), v3(1 + i * 0.85, 2.4, -6.6 + i * 1.5), WHITE)
	end
	for k = -1, 1, 2 do
		b.chain("Body", { v3(k * 4, 9, 3), v3(k * 7, 11.4, 4), v3(k * 8.4, 14.6, 3), v3(k * 7.4, 17, 0.6) }, 2.2, 0.7, rgb(150, 120, 110))
	end
end
KIT["train_torii"] = function(b)
	torii(b, 11, 14, 1.5, rgb(210, 240, 255), rgb(90, 130, 220), { plate = rgb(255, 240, 170), glow = true })
	b.p("ball", v3(8, 9, 0.6), v3(0, 5.6, 0), rgb(130, 220, 255), { mat = NEON, t = 0.45 })
	b.p("ball", v3(4.4, 5, 0.9), v3(0, 5.6, 0), WHITE, { mat = NEON, t = 0.35 })
	for i = 1, 6 do
		local a = i / 6 * pi * 2
		b.p("ball", v3(1.2, 1.2, 1.2), v3(cos(a) * 8, 6 + sin(a) * 6.4, 1), i % 2 == 0 and rgb(255, 240, 170) or rgb(170, 230, 255), { mat = NEON })
	end
end

-- trees, rocks and landmarks per realm
function KIT.tree_bamboo(b)
	for i = 0, 4 do
		local h = 13 + (i * 7) % 8
		local x, z = cos(i * 1.4) * 2.4, sin(i * 1.4) * 2.4
		b.p("cyl", v3(0.9, h, 0.9), v3(x, h / 2, z), i % 2 == 0 and rgb(120, 184, 82) or rgb(150, 206, 98), { rot = { i * 2 - 4, 0, 4 - i * 2 } })
		b.p("ball", v3(6, 2.4, 3.4), v3(x * 1.7, h * 0.94, z * 1.7), i % 2 == 0 and rgb(84, 178, 80) or rgb(120, 208, 96), { rot = { 14, i * 70, 12 } })
		b.p("ball", v3(4.6, 1.8, 2.8), v3(x * 0.6, h * 0.76, z * 0.6 + 1), rgb(104, 194, 88), { rot = { -12, i * 50 + 30, -14 } })
	end
end
function KIT.tree_sakura(b)
	b.p("cyl", v3(2.4, 9, 2.4), v3(0, 4.2, 0), rgb(112, 76, 66), { rot = { 0, 0, 5 } })
	b.p("cyl", v3(1.3, 6, 1.3), v3(2, 9, 0.4), rgb(112, 76, 66), { rot = { 0, 0, -40 } })
	for i, d in ipairs({ { 0, 13, 0, 10 }, { 4.6, 11.4, 1, 7.6 }, { -4.4, 11.6, -0.6, 7.6 }, { 0.6, 11.2, 4.2, 7 }, { -0.6, 11.4, -4.2, 7 }, { 1.4, 16, 0.6, 6.4 } }) do
		b.p("ball", v3(d[4], d[4] * 0.72, d[4]), v3(d[1], d[2], d[3]), i % 2 == 0 and rgb(255, 176, 206) or rgb(255, 206, 224))
	end
end
function KIT.tree_ember(b)
	b.chain("Body", { v3(0, 0, 0), v3(0.6, 5, 0), v3(-0.6, 9, 0.6), v3(1.4, 13, 0) }, 2.6, 1, rgb(64, 48, 54), { mat = SLATE })
	b.chain("Body", { v3(0, 6.4, 0), v3(3, 9, 0.6), v3(5, 12, -0.4) }, 1.4, 0.5, rgb(64, 48, 54), { mat = SLATE })
	b.chain("Body", { v3(-0.4, 8, 0.4), v3(-3.4, 10.4, 0), v3(-4.4, 13, 1) }, 1.3, 0.5, rgb(64, 48, 54), { mat = SLATE })
	for i, p in ipairs({ v3(1.6, 14, 0), v3(5.2, 13, -0.4), v3(-4.6, 14, 1) }) do
		b.p("ball", v3(4.4, 3, 4.4), p, i % 2 == 0 and rgb(255, 120, 50) or rgb(255, 160, 70))
		b.p("ball", v3(2.4, 1.8, 2.4), p + v3(0, 1.2, 0), rgb(255, 214, 110), { mat = NEON })
	end
end
function KIT.tree_storm(b)
	-- wind-bent pine
	b.chain("Body", { v3(0, 0, 0), v3(1.4, 4.6, 0), v3(0.2, 8.6, 0.4), v3(3, 12, 0) }, 2.2, 1, rgb(108, 82, 70), { mat = WOOD })
	for i, d in ipairs({ { 3.4, 13, 0, 8 }, { -2.4, 9.4, 1.4, 6.6 }, { 4.6, 8, -1.6, 6 }, { 0.8, 10.8, -2, 5.6 } }) do
		b.p("ball", v3(d[4], d[4] * 0.36, d[4] * 0.86), v3(d[1], d[2], d[3]), i % 2 == 0 and rgb(44, 118, 110) or rgb(62, 144, 122))
	end
end
function KIT.tree_moon(b)
	b.p("cyl", v3(2.2, 9, 2.2), v3(0, 4.2, 0), rgb(84, 70, 106), { rot = { 0, 0, -5 } })
	for i, d in ipairs({ { 0, 12, 0, 9.6 }, { 4.2, 10.4, 1.6, 6.8 }, { -4, 10.8, 0, 7 }, { 0.6, 10.4, -4, 6.4 } }) do
		b.p("ball", v3(d[4], d[4] * 0.7, d[4]), v3(d[1], d[2], d[3]), i % 2 == 0 and rgb(150, 110, 226) or rgb(186, 150, 246))
	end
	for i = 1, 5 do
		local a = i * 1.3
		b.p("ball", v3(0.9, 1.2, 0.9), v3(cos(a) * 4.4, 7.6 + (i % 2), sin(a) * 4.4), rgb(255, 236, 170), { mat = NEON })
	end
end
function KIT.tree_celestial(b)
	b.p("cyl", v3(1.9, 10, 1.9), v3(0, 5, 0), rgb(255, 246, 226))
	b.p("cyl", v3(2.4, 0.8, 2.4), v3(0, 3, 0), GOLD)
	for i, d in ipairs({ { 0, 13.4, 0, 9 }, { 3.8, 11.6, 0, 6.4 }, { -3.8, 11.6, 0.6, 6.4 }, { 0, 11.4, -3.6, 6 } }) do
		b.p("ball", v3(d[4], d[4] * 0.66, d[4]), v3(d[1], d[2], d[3]), i % 2 == 0 and rgb(255, 224, 140) or rgb(255, 240, 190))
	end
	b.p("ball", v3(1.6, 1.6, 1.6), v3(0, 17.4, 0), rgb(255, 250, 214), { mat = NEON })
end
function KIT.rocks(b)
	rockPile(b, STONE, STONE2, 1)
	b.p("ball", v3(3.4, 1, 3), v3(0, 2.8, 0), rgb(118, 176, 92), { mat = GRASS })
end
function KIT.flowers(b)
	for i = 1, 7 do
		local a, r = i * 2.4, 0.6 + i * 0.36
		local x, z = cos(a) * r, sin(a) * r
		b.p("cyl", v3(0.24, 1.8, 0.24), v3(x, 0.9, z), rgb(80, 160, 74))
		b.p("ball", v3(1.2, 0.7, 1.2), v3(x, 1.9, z), ({ rgb(255, 150, 190), rgb(255, 226, 120), WHITE })[i % 3 + 1])
	end
	b.p("ball", v3(4.4, 1, 4.4), v3(0, 0.1, 0), rgb(104, 186, 88), { mat = GRASS })
end
function KIT.land_bamboo(b)
	-- five-storey pagoda
	b.p("block", v3(20, 2, 20), v3(0, 1, 0), STONE, { mat = COBBLE })
	for i = 0, 3 do
		local w, y = 14 - i * 2.4, 2 + i * 8
		b.p("block", v3(w, 6, w), v3(0, y + 3, 0), IVORY)
		b.p("block", v3(w * 0.4, 4, w + 0.3), v3(0, y + 2.4, 0), DARKRED)
		roof(b, 0, y + 5.6, 0, w + 6, w + 6, 3, rgb(62, 140, 92), rgb(34, 90, 62))
	end
	b.p("cyl", v3(0.9, 8, 0.9), v3(0, 38, 0), GOLD)
	b.p("ball", v3(2, 2.6, 2), v3(0, 42, 0), GOLD)
end
function KIT.land_ember(b)
	for i, d in ipairs({ { 0, 28, 15 }, { 8, 18, 10 }, { -8.4, 20, 10 }, { 1, 14, 12, 8 } }) do
		b.p("ball", v3(d[3], d[2], d[3]), v3(d[1], d[2] * 0.36, d[4] or 0), i % 2 == 0 and rgb(78, 58, 62) or rgb(98, 72, 72), { mat = SLATE })
	end
	b.p("ball", v3(8, 6, 8), v3(0, 22.6, 0), rgb(255, 140, 50), { mat = NEON })
	b.chain("Body", { v3(0, 22, -3), v3(1.4, 16, -6), v3(-1, 9, -7.6), v3(0.6, 1, -9.4) }, 2.6, 3.4, rgb(255, 120, 40), { mat = NEON })
	b.chain("Body", { v3(2, 21, -2), v3(6, 13, -5), v3(8.6, 3, -7) }, 1.6, 2, rgb(255, 160, 60), { mat = NEON })
end
function KIT.land_storm(b)
	-- lighthouse shrine
	b.p("ball", v3(20, 8, 18), v3(0, 1, 0), STONE2, { mat = SLATE })
	b.p("cyl", v3(10, 22, 10), v3(0, 14, 0), IVORY)
	b.p("cyl", v3(10.4, 3, 10.4), v3(0, 10, 0), rgb(66, 110, 214))
	b.p("cyl", v3(10.4, 3, 10.4), v3(0, 18, 0), rgb(66, 110, 214))
	b.p("cyl", v3(13, 1, 13), v3(0, 25.4, 0), DARK)
	b.p("cyl", v3(7, 5, 7), v3(0, 28.4, 0), rgb(255, 240, 170), { mat = NEON })
	roof(b, 0, 31, 0, 15, 15, 5, rgb(52, 84, 176), rgb(30, 48, 116))
end
function KIT.land_moon(b)
	torii(b, 18, 24, 2.4, rgb(120, 90, 190), rgb(52, 38, 92), { plate = rgb(255, 240, 190), glow = true })
	b.p("ball", v3(15, 15, 2), v3(0, 32, 3), rgb(255, 250, 226), { mat = NEON })
	b.p("ball", v3(12, 12, 2.4), v3(3.4, 33.6, 2.6), rgb(150, 120, 214))
	b.p("cyl", v3(22, 1, 22), v3(0, 0.5, 0), rgb(120, 104, 156), { mat = COBBLE })
end
function KIT.land_celestial(b)
	b.p("cyl", v3(24, 2, 24), v3(0, 1, 0), rgb(255, 248, 230), { mat = M.Marble })
	for k = -1, 1, 2 do
		b.p("cyl", v3(4, 28, 4), v3(k * 9, 15, 0), rgb(255, 248, 230), { mat = M.Marble })
		b.p("cyl", v3(5.4, 1.4, 5.4), v3(k * 9, 28.4, 0), GOLD)
		b.p("cyl", v3(5.4, 1.4, 5.4), v3(k * 9, 3, 0), GOLD)
		b.chain("Body", { v3(k * 11.4, 5, -2), v3(k * 11.6, 11, 2.2), v3(k * 6.6, 17, -2.4), v3(k * 11.4, 23, 1.6), v3(k * 8, 29, -3) }, 1.7, 1.1, rgb(130, 226, 255), { mat = NEON })
	end
	roof(b, 0, 29.4, 0, 30, 12, 6, rgb(255, 206, 90), rgb(196, 132, 40))
	b.p("ball", v3(8, 8, 8), v3(0, 15, 0), rgb(255, 250, 214), { mat = NEON })
	b.p("ball", v3(12, 12, 12), v3(0, 15, 0), rgb(255, 226, 130), { mat = M.ForceField })
end

function P.kit(parent)
	for name, fn in pairs(KIT) do
		local b = start(name)
		fn(b)
		local m = b.finish(parent)
		-- map pieces never animate: anchor them and drop the welds
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				if d.Transparency >= 1 and d.Name ~= "Root" then
					d:Destroy()
				else
					d.Anchored = true
				end
			elseif d:IsA("JointInstance") then
				d:Destroy()
			end
		end
	end
end

function P.Build()
	local A = ReplicatedStorage.Assets
	for _, n in ipairs({ "Ult", "Scrolls" }) do
		if not A:FindFirstChild(n) then
			local f = Instance.new("Folder")
			f.Name = n
			f.Parent = A
		end
	end
	local kit = ServerStorage:FindFirstChild("Kit") or Instance.new("Folder")
	kit.Name = "Kit"
	kit.Parent = ServerStorage
	P.ult(A.Ult)
	P.scrolls(A.Scrolls)
	P.kit(kit)
	local out = {}
	for _, f in ipairs({ A.Ult, A.Scrolls, kit }) do
		local n = 0
		for _, d in ipairs(f:GetDescendants()) do
			n += d:IsA("BasePart") and 1 or 0
		end
		table.insert(out, f.Name .. " " .. #f:GetChildren() .. " models " .. n .. " parts")
	end
	return table.concat(out, ", ")
end

return P
