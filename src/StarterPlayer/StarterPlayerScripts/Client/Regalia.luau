-- StarterPlayer.StarterPlayerScripts.Client.Regalia (ModuleScript)
-- What each guardian wears as it evolves: motes and charms round it from the first form, a crown at the third, a mantle
-- on its back at the fourth, and the whole of it, grown, at the fifth. No two guardians share a piece.
-- Every set is a few "rotors": one anchored root with cheap parts welded to it, so moving a set costs one CFrame each.
local Shapes = require(script.Parent.Shapes)
local State = require(script.Parent.State)

local Regalia = {}
local folder = workspace:WaitForChild("ClientFx")
local NEON, GLASS, SMOOTH, METAL, SLATE = Enum.Material.Neon, Enum.Material.Glass, Enum.Material.SmoothPlastic, Enum.Material.Metal, Enum.Material.Slate
-- glass bends the picture behind it, which costs a phone a tenth of its time; there the same gems are plain and clear
local function glass()
	return (State.lite or 0) >= 1 and SMOOTH or GLASS
end
local WHITE = Color3.new(1, 1, 1)
local rgb = Color3.fromRGB
local rad, pi = math.rad, math.pi
local A = CFrame.Angles
local function P(x, y, z)
	return CFrame.new(x, y, z)
end

-- One rotor under construction. Sizes and places are shares of the guardian's height.
local Rotor = {}
Rotor.__index = Rotor
local function rotor(set, motion)
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency, root.Anchored = "Root", Vector3.new(0.2, 0.2, 0.2), 1, true
	root.CanCollide, root.CanQuery, root.CanTouch = false, false, false
	root.CFrame = CFrame.new(0, -4000, 0)
	root.Parent = set.model
	local r = setmetatable({ root = root, set = set, motion = motion }, Rotor)
	table.insert(set.rotors, r)
	return r
end

-- shape: block | ball | cyl (axis X) | cone (point up; flatten it for blades, leaves, flames and feathers)
local FORM = { block = "bar", ball = "bead", cyl = "coin", cone = "spike" }
function Rotor:add(shape, x, y, z, cf, color, mat, transparency)
	local h = self.set.height
	local p = Shapes.New(shape == "block" and mat == SLATE and (#self.set.parts % 2 == 0 and "chip1" or "chip2") or FORM[shape])
	p.Massless, p.Anchored = true, false
	p.Material, p.Color, p.Transparency = mat or NEON, color, transparency or 0
	p.Size = Vector3.new(math.max(0.05, x * h), math.max(0.05, y * h), math.max(0.05, z * h))
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = self.root, p
	w.C0 = CFrame.new(cf.Position * h) * cf.Rotation
	w.Parent = p
	p.CFrame = self.root.CFrame * w.C0
	p.Parent = self.set.model
	table.insert(self.set.parts, { p = p, t = p.Transparency })
	return p
end
-- a leaf, petal or gem: two cones base to base
function Rotor:gem(w, len, thick, cf, color, mat, transparency)
	self:add("cone", w, len * 0.62, thick, cf * P(0, len * 0.31, 0), color, mat, transparency)
	self:add("cone", w, len * 0.38, thick, cf * A(0, 0, pi) * P(0, len * 0.19, 0), color, mat, transparency)
end
-- places round a fan on the back plane: fn(cf pointing outward, i, share -1..1)
local function fan(n, spread, r, fn, tilt)
	for i = 1, n do
		local k = n == 1 and 0 or (i - 1) / (n - 1) * 2 - 1
		fn(A(tilt or 0, 0, -rad(spread) * k) * P(0, r, 0), i, k)
	end
end
local function wheel(n, r, fn, off)
	for i = 1, n do
		fn(A(0, 0, (i + (off or 0)) / n * pi * 2) * P(0, r, 0), i)
	end
end
local function ringXZ(n, r, fn, y)
	for i = 1, n do
		local a = i / n * pi * 2
		fn(A(0, a, 0) * P(0, y or 0, -r), i, a)
	end
end

-- Motions: (time) -> CFrame inside the guardian's frame, in shares of its height
local function orbit(y, speed, tilt)
	return function(t)
		return P(0, y + math.sin(t * 1.3) * 0.02, 0) * A(tilt or 0, 0, 0) * A(0, t * speed, 0)
	end
end
local function back(y, z, sway)
	return function(t)
		return P(0, y + math.sin(t * 1.5) * 0.008, z) * A(rad(-6), 0, rad((sway or 1.5) * math.sin(t * 1.1)))
	end
end
local function spin(y, z, speed)
	return function(t)
		return P(0, y, z) * A(rad(-4), 0, t * speed)
	end
end
local function crown(y, z)
	return function(t)
		return P(0, y + math.sin(t * 1.9) * 0.01, z or 0)
	end
end

local GOLD, DARK, BONE = rgb(255, 190, 70), rgb(26, 18, 44), rgb(240, 232, 214)

-- The wardrobes. s: set, n: form 1..5, a / b: the guardian's colours, v: its vivid one
local W = {}

function W.monk(s, n, a, b, v)
	-- prayer beads
	local beads = rotor(s, orbit(0.42, 0.5, 0.18))
	ringXZ(n == 1 and 5 or n == 2 and 9 or 14, 0.34 + n * 0.012, function(cf, i)
		beads:add("ball", i % 5 == 0 and 0.06 or 0.042, i % 5 == 0 and 0.06 or 0.042, i % 5 == 0 and 0.06 or 0.042, cf, i % 5 == 0 and GOLD or rgb(214, 96, 40), SMOOTH)
	end)
	if n >= 3 then
		-- a lotus behind the head
		local lotus = rotor(s, spin(0.86, 0.12, 0.35))
		wheel(8, 0.09, function(cf)
			lotus:gem(0.1, 0.17, 0.02, cf, GOLD, NEON, 0.1)
		end)
	end
	if n >= 4 then
		-- golden arms open like a fan
		local arms = rotor(s, back(0.62, 0.14, 2.4))
		fan(n == 5 and 14 or 6, n == 5 and 128 or 84, 0.12, function(cf, i)
			local long = i % 2 == 0 and 0.42 or 0.5
			long *= n == 5 and 1.15 or 0.9
			arms:add("ball", 0.055, long, 0.055, cf * P(0, long * 0.5, 0), GOLD, NEON, 0.15)
			arms:add("ball", 0.095, 0.14, 0.035, cf * P(0, long + 0.05, 0), rgb(255, 216, 130), NEON, 0.05)
		end, 0.1)
	end
	if n >= 5 then
		local wheelOut = rotor(s, spin(0.62, 0.2, -0.25))
		wheel(12, 0.72, function(cf, i)
			wheelOut:add("block", 0.05, 0.05, 0.02, cf * A(0, 0, pi / 4), i % 3 == 0 and v or GOLD)
		end)
	end
end

function W.jade(s, n, a, b, v)
	local leaves = rotor(s, orbit(0.5, 0.9, 0.3))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 9, 0.36, function(cf, i)
		leaves:gem(0.05, 0.12, 0.012, cf * P(0, (i % 3) * 0.06 - 0.06, 0) * A(0.6, 0, pi / 2.4), i % 2 == 0 and v or a)
	end)
	if n >= 3 then
		local laurel = rotor(s, crown(0.93, 0.02))
		fan(6, 105, 0.1, function(cf)
			laurel:gem(0.045, 0.11, 0.015, cf, a)
		end)
	end
	if n >= 4 then
		-- a mantle of bamboo leaves
		local mantle = rotor(s, back(0.6, 0.15, 3))
		fan(n == 5 and 11 or 7, n == 5 and 132 or 100, 0.08, function(cf, i, k)
			mantle:gem(0.13, (n == 5 and 0.78 or 0.56) * (1 - 0.3 * math.abs(k)), 0.02, cf, i % 2 == 0 and v or v:Lerp(rgb(20, 90, 60), 0.5), SMOOTH)
		end, 0.08)
	end
	if n >= 5 then
		local top = rotor(s, back(0.62, 0.2, -4))
		fan(8, 100, 0.2, function(cf, _, k)
			top:gem(0.06, 0.62 * (1 - 0.2 * math.abs(k)), 0.015, cf, a, NEON, 0.1)
		end, 0.12)
		local gale = rotor(s, orbit(0.12, -1.6))
		ringXZ(10, 0.55, function(cf, i)
			gale:add("block", 0.02, 0.012, 0.22, cf * P(0, (i % 2) * 0.05, 0) * A(0, pi / 2, 0), i % 2 == 0 and a or v)
		end)
	end
end

function W.tide(s, n, a, b, v)
	local drops = rotor(s, orbit(0.46, 0.7, 0.26))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 8, 0.37, function(cf, i)
		local d = i % 2 == 0 and 0.055 or 0.085
		drops:add("ball", d, d, d, cf * P(0, (i % 3) * 0.05 - 0.05, 0), i % 2 == 0 and a or v, glass(), 0.15)
	end)
	if n >= 3 then
		-- a coral crown
		local coral = rotor(s, crown(0.95))
		fan(5, 70, 0.04, function(cf, i)
			coral:add("cone", 0.03, i % 2 == 1 and 0.2 or 0.13, 0.03, cf * P(0, 0.08, 0), rgb(255, 128, 116))
		end)
	end
	if n >= 4 then
		-- tridents of the drowned
		local forks = rotor(s, back(0.55, 0.16, 1.2))
		fan(n == 5 and 7 or 4, n == 5 and 100 or 70, 0.1, function(cf, _, k)
			local len = (n == 5 and 0.74 or 0.52) * (1 - 0.22 * math.abs(k))
			forks:add("block", 0.018, len, 0.018, cf * P(0, len / 2, 0), rgb(70, 110, 190), METAL)
			forks:add("block", 0.12, 0.018, 0.018, cf * P(0, len, 0), v)
			for x = -1, 1 do
				forks:add("cone", 0.026, x == 0 and 0.17 or 0.12, 0.02, cf * P(x * 0.052, len + (x == 0 and 0.09 or 0.065), 0), a)
			end
		end, 0.06)
	end
	if n >= 5 then
		local ring = rotor(s, spin(0.55, 0.22, 0.4))
		wheel(18, 0.62, function(cf, i)
			ring:add("ball", 0.16, 0.05 + (i % 3) * 0.02, 0.04, cf, i % 2 == 0 and v or a, glass(), 0.2)
		end)
	end
end

function W.ember(s, n, a, b, v)
	local cinders = rotor(s, orbit(0.4, 1.1, 0.2))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 8, 0.36, function(cf, i)
		cinders:add("cone", 0.05, i % 2 == 0 and 0.1 or 0.15, 0.05, cf * P(0, (i % 3) * 0.06, 0), i % 2 == 0 and GOLD or v)
	end)
	if n >= 3 then
		-- a war crest of fire
		local crest = rotor(s, crown(0.95, -0.02))
		for x = -1, 1, 2 do
			crest:add("cone", 0.05, 0.26, 0.025, P(x * 0.09, 0.09, 0) * A(0, 0, -x * 0.65), GOLD)
			crest:add("cone", 0.04, 0.16, 0.02, P(x * 0.19, 0.17, 0) * A(0, 0, x * 0.1), v)
		end
	end
	if n >= 4 then
		-- the shogun's banners
		local flags = rotor(s, back(0.36, 0.17, 1.6))
		for i = 1, n == 5 and 4 or 2 do
			local x = (i % 2 == 0 and 1 or -1) * (i <= 2 and 0.2 or 0.42)
			local tall = i <= 2 and 1 or 0.86
			local cf = P(x, 0, 0) * A(0, 0, -x * 0.5)
			flags:add("block", 0.02, 0.86 * tall, 0.02, cf * P(0, 0.42 * tall, 0), DARK, METAL)
			flags:add("block", 0.17, 0.46 * tall, 0.012, cf * P(x > 0 and 0.09 or -0.09, 0.56 * tall, 0), rgb(176, 24, 22), SMOOTH)
			flags:add("ball", 0.1, 0.1, 0.02, cf * P(x > 0 and 0.09 or -0.09, 0.6 * tall, 0), GOLD)
			flags:add("cone", 0.12, 0.2, 0.03, cf * P(x > 0 and 0.06 or -0.06, 0.88 * tall, 0), v)
		end
	end
	if n >= 5 then
		local fire = rotor(s, spin(0.66, 0.23, 0.7))
		wheel(22, 0.4, function(cf, i)
			local len = i % 2 == 0 and 0.32 or 0.19
			fire:add("cone", 0.075, len, 0.03, cf * A(0, 0, -0.32) * P(0, len / 2, 0), i % 2 == 0 and v or GOLD)
		end)
	end
end

function W.frost(s, n, a, b, v)
	local shards = rotor(s, orbit(0.5, -0.45, 0.22))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 8, 0.38, function(cf, i)
		shards:gem(0.045, i % 2 == 0 and 0.13 or 0.2, 0.045, cf * P(0, (i % 3) * 0.07 - 0.1, 0), i % 2 == 0 and a or v, glass(), 0.1)
	end)
	if n >= 3 then
		local ice = rotor(s, crown(0.94))
		fan(7, 78, 0.05, function(cf, i)
			ice:add("cone", 0.035, i % 2 == 0 and 0.2 or 0.12, 0.03, cf * P(0, 0.08, 0), a, glass(), 0.05)
		end)
	end
	if n >= 4 then
		-- sheathless blades of ice, edge to edge
		local blades = rotor(s, back(0.52, 0.15, 0.8))
		fan(n == 5 and 11 or 6, n == 5 and 118 or 82, 0.13, function(cf, i, k)
			local len = (n == 5 and 0.78 or 0.54) * (1 - 0.25 * math.abs(k))
			blades:add("cone", 0.07, len, 0.018, cf * P(0, len / 2, 0), i % 2 == 0 and a or v, glass(), 0.08)
		end, 0.05)
	end
	if n >= 5 then
		-- one great snowflake turning behind it all
		local flake = rotor(s, spin(0.58, 0.24, 0.12))
		for i = 0, 2 do
			flake:add("block", 0.028, 1.34, 0.014, A(0, 0, i * pi / 3), v, NEON, 0.15)
		end
		wheel(6, 0.46, function(cf)
			for x = -1, 1, 2 do
				flake:add("block", 0.022, 0.2, 0.014, cf * A(0, 0, x * 0.9) * P(0, 0.09, 0), a, NEON, 0.1)
			end
		end)
	end
end

function W.bloom(s, n, a, b, v)
	local petals = rotor(s, orbit(0.45, 0.6, 0.35))
	ringXZ(n == 1 and 4 or n == 2 and 7 or 10, 0.36, function(cf, i)
		petals:gem(0.06, 0.09, 0.012, cf * P(0, (i % 4) * 0.06 - 0.08, 0) * A(i, i * 2, 0), i % 2 == 0 and v or v:Lerp(WHITE, 0.4))
	end)
	if n >= 3 then
		local bud = rotor(s, crown(0.92, 0.03))
		for _, x in ipairs({ -0.12, 0.12 }) do
			for i = 1, 5 do
				bud:gem(0.05, 0.075, 0.015, P(x, 0.02, 0) * A(0, 0, i / 5 * pi * 2), v)
			end
		end
	end
	if n >= 4 then
		-- a blossom as tall as she is
		local flower = rotor(s, spin(0.6, 0.16, 0.16))
		wheel(8, 0.05, function(cf, i)
			flower:gem(n == 5 and 0.26 or 0.18, n == 5 and 0.46 or 0.34, 0.02, cf, i % 2 == 0 and v or v:Lerp(WHITE, 0.4), NEON, 0.12)
		end)
		flower:add("ball", 0.14, 0.14, 0.05, P(0, 0, 0.01), GOLD)
	end
	if n >= 5 then
		local outer = rotor(s, spin(0.6, 0.21, -0.12))
		wheel(12, 0.3, function(cf, i)
			outer:gem(0.17, 0.44, 0.018, cf, i % 2 == 0 and v:Lerp(WHITE, 0.55) or v:Lerp(rgb(190, 40, 120), 0.5), NEON, 0.25)
		end)
		local rain = rotor(s, orbit(0.2, -0.9))
		ringXZ(9, 0.56, function(cf, i)
			rain:gem(0.05, 0.08, 0.012, cf * P(0, (i % 3) * 0.2, 0) * A(i, 0, i), v)
		end)
	end
end

function W.storm(s, n, a, b, v)
	local function bolt(r, cf, len, c)
		r:add("block", 0.028, len * 0.55, 0.02, cf * P(-0.012, len * 0.24, 0) * A(0, 0, -0.35), c)
		r:add("block", 0.028, len * 0.55, 0.02, cf * P(0.012, -len * 0.18, 0) * A(0, 0, -0.35), c)
	end
	local sparks = rotor(s, orbit(0.48, 1.7, 0.24))
	ringXZ(n == 1 and 3 or n == 2 and 5 or 7, 0.38, function(cf, i)
		bolt(sparks, cf * P(0, (i % 3) * 0.07 - 0.07, 0), 0.15, i % 2 == 0 and a or v)
	end)
	if n >= 3 then
		local horns = rotor(s, crown(0.92, -0.03))
		for x = -1, 1, 2 do
			horns:add("cone", 0.06, 0.28, 0.06, P(x * 0.11, 0.12, 0) * A(0, 0, -x * 0.35), GOLD)
		end
	end
	if n >= 4 then
		-- the thunder drums
		local drums = rotor(s, back(0.62, 0.19, 1))
		local count = n == 5 and 9 or 5
		fan(count, n == 5 and 146 or 96, n == 5 and 0.54 or 0.46, function(cf, i)
			local d = n == 5 and 0.2 or 0.18
			drums:add("cyl", 0.1, d, d, cf * A(0, pi / 2, 0), rgb(150, 34, 34), SMOOTH)
			drums:add("cyl", 0.115, d * 0.8, d * 0.8, cf * A(0, pi / 2, 0), i % 2 == 0 and a or GOLD)
			if i < count then
				drums:add("block", 0.02, 0.2, 0.02, cf * A(0, 0, -rad(n == 5 and 146 or 96) / (count - 1)) * A(0, 0, pi / 2), DARK, METAL)
			end
		end)
	end
	if n >= 5 then
		local arcs = rotor(s, spin(0.62, 0.24, 0.5))
		wheel(10, 0.76, function(cf, i)
			bolt(arcs, cf, i % 2 == 0 and 0.34 or 0.22, i % 2 == 0 and v or a)
		end)
	end
end

function W.tengu(s, n, a, b, v)
	local violet = rgb(150, 96, 236)
	local feathers = rotor(s, orbit(0.5, 0.55, 0.3))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 9, 0.38, function(cf, i)
		feathers:gem(0.045, 0.16, 0.012, cf * P(0, (i % 3) * 0.07 - 0.07, 0) * A(0.4, 0, pi / 2.6), i % 3 == 0 and violet or DARK, i % 3 == 0 and NEON or SMOOTH)
	end)
	if n >= 3 then
		local collar = rotor(s, crown(0.8, 0.1))
		fan(9, 120, 0.12, function(cf, i)
			collar:add("cone", 0.06, 0.17, 0.015, cf * P(0, 0.08, 0), i % 2 == 0 and DARK or rgb(66, 40, 116), SMOOTH)
		end)
	end
	if n >= 4 then
		-- wings of the night
		local wings = rotor(s, function(t)
			return P(0, 0.62, 0.13) * A(0, 0, 0) * A(rad(6 * math.sin(t * 2.2)), 0, 0)
		end)
		local count = n == 5 and 9 or 6
		for x = -1, 1, 2 do
			for i = 1, count do
				local k = (i - 1) / (count - 1)
				local len = (n == 5 and 0.92 or 0.62) * (1 - 0.45 * k)
				local cf = P(x * 0.06, 0.04 - k * 0.08, i * 0.003) * A(0, 0, -x * rad(38 + 92 * k))
				wings:add("cone", 0.12, len, 0.014, cf * P(0, len / 2, 0), i % 3 == 1 and rgb(72, 44, 130) or DARK, SMOOTH)
				if i % 2 == 1 then
					wings:add("cone", 0.03, len * 0.9, 0.02, cf * P(0, len / 2, -0.006), violet, NEON, 0.2)
				end
			end
		end
	end
	if n >= 5 then
		-- the sun it has eaten
		local moon = rotor(s, spin(0.78, 0.2, 0.3))
		moon:add("cyl", 0.02, 0.56, 0.56, A(0, pi / 2, 0), rgb(10, 6, 20), SMOOTH)
		wheel(20, 0.3, function(cf, i)
			moon:add("cone", 0.07, i % 2 == 0 and 0.12 or 0.06, 0.02, cf * P(0, 0.03, 0), violet)
		end)
	end
end

function W.colossus(s, n, a, b, v)
	local stone, dark = rgb(190, 176, 162), rgb(140, 126, 120)
	local pebbles = rotor(s, orbit(0.34, 0.3, 0.12))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 9, 0.42, function(cf, i)
		local d = 0.05 + (i % 3) * 0.025
		pebbles:add("block", d, d, d, cf * P(0, (i % 4) * 0.08, 0) * A(i, i * 2, i), i % 2 == 0 and stone or dark, SLATE)
	end)
	if n >= 3 then
		local brow = rotor(s, crown(0.92))
		fan(5, 80, 0.06, function(cf, i)
			brow:add("block", 0.07, i == 3 and 0.2 or 0.13, 0.07, cf * P(0, 0.04, 0), i % 2 == 0 and stone or dark, SLATE)
			brow:add("block", 0.075, 0.02, 0.075, cf * P(0, 0.05, 0), v)
		end)
	end
	if n >= 4 then
		-- the ground it stood up from
		local pillars = rotor(s, back(0.3, 0.2, 0.3))
		fan(n == 5 and 7 or 5, n == 5 and 80 or 62, 0.16, function(cf, i, k)
			local len = (n == 5 and 0.86 or 0.58) * (1 - 0.35 * math.abs(k))
			pillars:add("block", 0.1, len, 0.1, cf * P(0, len / 2, 0) * A(0, i * 0.6, 0), i % 2 == 0 and stone or dark, SLATE)
			pillars:add("block", 0.106, 0.03, 0.106, cf * P(0, len * 0.62, 0) * A(0, i * 0.6, 0), v)
			pillars:add("cone", 0.12, 0.12, 0.12, cf * P(0, len + 0.05, 0), stone, SLATE)
		end)
	end
	if n >= 5 then
		local isles = rotor(s, orbit(0.72, 0.22))
		ringXZ(6, 0.68, function(cf, i)
			local d = 0.13 + (i % 2) * 0.05
			isles:add("block", d * 1.3, d * 0.5, d * 1.2, cf * P(0, (i % 3) * 0.1, 0) * A(0, i, 0), rgb(110, 150, 84), Enum.Material.Grass)
			isles:add("cone", d * 1.2, d * 1.1, d * 1.1, cf * P(0, (i % 3) * 0.1 - d * 0.75, 0) * A(pi, i, 0), dark, SLATE)
		end)
	end
end

function W.solar(s, n, a, b, v)
	local motes = rotor(s, orbit(0.5, 0.8, 0.4))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 8, 0.37, function(cf, i)
		motes:gem(0.05, 0.1, 0.05, cf * P(0, (i % 2) * 0.08, 0), i % 2 == 0 and a or GOLD)
	end)
	if n >= 3 then
		local sun = rotor(s, spin(0.88, 0.12, 0.4))
		sun:add("cyl", 0.018, 0.24, 0.24, A(0, pi / 2, 0), GOLD)
		wheel(12, 0.13, function(cf, i)
			sun:add("cone", 0.05, i % 2 == 0 and 0.13 or 0.08, 0.015, cf * P(0, 0.05, 0), v)
		end)
	end
	if n >= 4 then
		local rays = rotor(s, spin(0.62, 0.16, n == 5 and 0.12 or 0.18))
		wheel(n == 5 and 24 or 14, 0.3, function(cf, i)
			local len = i % 2 == 0 and (n == 5 and 0.5 or 0.32) or 0.2
			rays:add("cone", 0.06, len, 0.016, cf * P(0, len / 2, 0), i % 2 == 0 and GOLD or v)
		end)
		wheel(18, 0.3, function(cf)
			rays:add("block", 0.11, 0.03, 0.025, cf, GOLD, METAL)
		end)
	end
	if n >= 5 then
		local outer = rotor(s, spin(0.62, 0.2, -0.1))
		wheel(24, 0.62, function(cf, i)
			outer:add("block", 0.165, 0.018, 0.016, cf, i % 4 == 0 and WHITE or GOLD)
			if i % 4 == 0 then
				outer:gem(0.07, 0.17, 0.03, cf, v)
			end
		end)
	end
end

function W.lunar(s, n, a, b, v)
	local silver = v:Lerp(rgb(236, 232, 255), 0.6)
	local moons = rotor(s, orbit(0.5, 0.4, 0.3))
	ringXZ(n == 1 and 3 or n == 2 and 5 or 7, 0.38, function(cf, i)
		local d = 0.05 + (i % 3) * 0.018
		moons:add("ball", d, d, d, cf, i % 2 == 0 and v or silver)
	end)
	-- a crescent from tapering pieces
	local function crescent(r, R, count, span2, c, thick)
		for i = 1, count do
			local k = (i - 1) / (count - 1) * 2 - 1
			local w = thick * math.cos(k * pi / 2 * 0.94)
			r:add("block", w, R * rad(span2) / count * 2.5, 0.03, A(0, 0, pi + rad(span2) * k) * P(0, R, 0) * A(0, 0, pi / 2), c)
		end
	end
	if n >= 3 then
		local tiara = rotor(s, crown(1, 0.04))
		crescent(tiara, 0.1, 9, 110, silver, 0.05)
	end
	if n >= 4 then
		local great = rotor(s, back(0.62, 0.17, 3))
		crescent(great, n == 5 and 0.56 or 0.42, n == 5 and 21 or 15, 124, n == 5 and silver:Lerp(v, 0.25) or silver:Lerp(v, 0.45), n == 5 and 0.2 or 0.13)
	end
	if n >= 5 then
		-- every face of the moon, over its shoulders
		local phases = rotor(s, back(0.62, 0.22, -2))
		fan(9, 118, 0.78, function(cf, i, k)
			local d = 0.15 - 0.05 * math.abs(k)
			phases:add("ball", d, d, 0.03, cf, silver)
			if i ~= 5 then
				phases:add("ball", d * 0.98, d * 0.98, 0.035, cf * P(d * k * 0.95, 0, 0), rgb(66, 44, 130), SMOOTH)
			end
		end)
	end
end

function W.celestial(s, n, a, b, v)
	local pearls = rotor(s, orbit(0.5, 0.8, 0.3))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 7, 0.38, function(cf, i)
		pearls:gem(0.06, 0.1, 0.03, cf * P(0, (i % 3) * 0.06 - 0.06, 0), i % 2 == 0 and a or v)
	end)
	if n >= 3 then
		-- dragon horns and whiskers
		local horns = rotor(s, crown(0.92, 0.02))
		for x = -1, 1, 2 do
			horns:add("cone", 0.05, 0.27, 0.05, P(x * 0.09, 0.12, 0.05) * A(0.5, 0, -x * 0.25), GOLD, METAL)
			horns:add("cone", 0.03, 0.12, 0.03, P(x * 0.14, 0.12, 0.03) * A(0.2, 0, -x * 1), GOLD, METAL)
			horns:add("cone", 0.018, 0.3, 0.018, P(x * 0.17, -0.1, -0.05) * A(0, 0, -x * 1.9), v)
		end
	end
	if n >= 4 then
		-- swords without hands
		local swords = rotor(s, back(0.6, 0.17, 1.4))
		fan(n == 5 and 9 or 5, n == 5 and 122 or 78, 0.2, function(cf, i, k)
			local len = (n == 5 and 0.64 or 0.46) * (1 - 0.2 * math.abs(k))
			swords:add("cone", 0.075, len, 0.02, cf * P(0, len / 2 + 0.03, 0), i % 2 == 0 and v or v:Lerp(a, 0.5))
			swords:add("block", 0.13, 0.022, 0.03, cf * P(0, 0.02, 0), GOLD, METAL)
			swords:add("block", 0.024, 0.12, 0.024, cf * P(0, -0.05, 0), DARK, SMOOTH)
		end, 0.05)
	end
	if n >= 5 then
		-- the dragon itself, coiled about its lord
		local dragon = rotor(s, orbit(0.5, 0.75))
		local count = 26
		for i = 1, count do
			local k = i / count
			local ang = k * pi * 3.1
			local r = 0.46 + 0.12 * math.sin(k * pi)
			local d = 0.045 + 0.075 * math.sin(math.min(1, k * 1.15) * pi * 0.6)
			local cf = A(0, ang, 0) * P(0, -0.42 + k * 0.95, -r)
			dragon:add("ball", d * 1.7, d, d, cf, i % 2 == 0 and v:Lerp(rgb(20, 110, 190), 0.35) or v:Lerp(rgb(10, 60, 150), 0.6), NEON, 0.1)
			if i % 2 == 0 then
				dragon:add("cone", d * 0.5, d * 0.9, d * 0.3, cf * P(0, d * 0.7, 0), GOLD)
			end
		end
		local head = A(0, pi * 3.2, 0) * P(0, 0.56, -0.47)
		dragon:add("ball", 0.19, 0.12, 0.12, head, v:Lerp(rgb(20, 110, 190), 0.35))
		dragon:add("ball", 0.13, 0.06, 0.08, head * P(-0.11, -0.02, 0), a, SMOOTH)
		for z = -1, 1, 2 do
			dragon:add("cone", 0.03, 0.17, 0.03, head * P(0.06, 0.09, z * 0.04) * A(0, 0, -0.8), GOLD, METAL)
			dragon:add("ball", 0.028, 0.028, 0.02, head * P(-0.06, 0.035, z * 0.055), WHITE)
		end
	end
end

function W.asura(s, n, a, b, v)
	local shards = rotor(s, orbit(0.48, 1.5, 0.2))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 8, 0.38, function(cf, i)
		shards:add("cone", 0.04, 0.15, 0.02, cf * P(0, (i % 3) * 0.06 - 0.06, 0) * A(0, 0, pi / 2.2), i % 2 == 0 and v or rgb(120, 10, 24))
	end)
	if n >= 3 then
		local rage = rotor(s, crown(0.95))
		fan(5, 60, 0.03, function(cf, i)
			rage:add("cone", 0.06, i % 2 == 1 and 0.24 or 0.15, 0.04, cf * P(0, 0.09, 0), i % 2 == 1 and v or rgb(255, 120, 60))
		end)
	end
	local function saw(r, count, R, len, c, c3)
		wheel(count, R, function(cf, i)
			local q = cf * A(0, 0, -0.95)
			r:add("cone", 0.11, len, 0.018, q * P(0, len / 2, 0), i % 2 == 0 and c or c3, METAL)
			r:add("cone", 0.03, len * 0.95, 0.024, q * P(0.012, len / 2, 0), v)
		end)
	end
	if n >= 4 then
		-- a wheel of blades; at the last form a second one turns against it
		saw(rotor(s, spin(0.62, 0.15, 1.2)), 6, n == 5 and 0.3 or 0.24, n == 5 and 0.5 or 0.38, rgb(214, 208, 214), rgb(110, 14, 28))
	end
	if n >= 5 then
		saw(rotor(s, spin(0.62, 0.2, -0.8)), 9, 0.5, 0.42, rgb(110, 14, 28), rgb(60, 8, 20))
	end
end

function W.kirin(s, n, a, b, v)
	local function star(r, cf, d, c)
		r:gem(d * 0.32, d, d * 0.12, cf * P(0, -d * 0.1, 0), c)
		r:add("block", d * 0.8, d * 0.14, d * 0.1, cf, c)
	end
	local stars = rotor(s, orbit(0.5, 0.65, 0.35))
	ringXZ(n == 1 and 3 or n == 2 and 5 or 7, 0.38, function(cf, i)
		star(stars, cf * P(0, (i % 3) * 0.07 - 0.07, 0), 0.09, i % 2 == 0 and a or v)
	end)
	if n >= 3 then
		-- antlers of starlight
		local antlers = rotor(s, crown(0.92, 0.02))
		local g = n == 5 and 1.7 or 1.1
		for x = -1, 1, 2 do
			antlers:add("cone", 0.04, 0.26 * g, 0.04, P(x * 0.1 * g, 0.12 * g, 0) * A(0, 0, -x * 0.5), v)
			antlers:add("cone", 0.03, 0.14 * g, 0.03, P(x * 0.2 * g, 0.17 * g, 0) * A(0, 0, -x * 1.1), a)
			antlers:add("cone", 0.03, 0.13 * g, 0.03, P(x * 0.12 * g, 0.23 * g, 0) * A(0, 0, x * 0.2), a)
		end
	end
	if n >= 4 then
		-- its own constellation
		local sky = rotor(s, back(0.62, 0.18, 2))
		local pts, count = {}, n == 5 and 11 or 7
		fan(count, n == 5 and 138 or 96, 0, function(cf, i)
			pts[i] = (cf * P(0, (i % 2 == 0 and 0.42 or 0.58) * (n == 5 and 1.18 or 0.85), 0)).Position
		end)
		for i, p in ipairs(pts) do
			star(sky, CFrame.new(p), i % 2 == 0 and 0.12 or 0.17, i % 2 == 0 and v or WHITE)
			local q = pts[i + 1]
			if q then
				local d = q - p
				sky:add("block", 0.012, d.Magnitude, 0.012, CFrame.new(p:Lerp(q, 0.5)) * A(0, 0, math.atan2(-d.X, d.Y)), a, NEON, 0.3)
			end
		end
	end
end

-- From the Spirit Gate --------------------------------------------------------------------------------------------
function W.reaper(s, n, a, b, v)
	-- small lights that follow, and never go out
	local wisps = rotor(s, orbit(0.42, -0.55, 0.22))
	ringXZ(n == 1 and 3 or n == 2 and 5 or 7, 0.38, function(cf, i)
		local at = cf * P(0, (i % 3) * 0.09 - 0.09, 0)
		wisps:add("ball", 0.055, 0.055, 0.055, at, a)
		wisps:add("cone", 0.05, 0.13, 0.05, at * P(0, 0.07, 0), v, NEON, 0.2)
	end)
	if n >= 3 then
		-- a broken halo
		local halo = rotor(s, spin(0.98, 0.05, -0.3))
		for i = 1, 9 do
			if i % 4 ~= 0 then
				local cf = A(0, 0, i / 9 * pi * 2) * P(0, 0.15, 0)
				halo:add("block", 0.075, 0.022, 0.02, cf, i % 2 == 0 and v or BONE)
			end
		end
	end
	if n >= 4 then
		-- wings that are only bones
		local wings = rotor(s, back(0.62, 0.16, 2.6))
		for x = -1, 1, 2 do
			local arm = P(x * 0.06, 0, 0) * A(0, 0, -x * 0.85)
			local long = n == 5 and 0.62 or 0.44
			wings:add("block", 0.035, long, 0.03, arm * P(0, long / 2, 0), BONE, SMOOTH)
			local tip = arm * P(0, long, 0)
			for k = 0, n == 5 and 4 or 3 do
				local len = long * (1.05 - k * 0.13)
				local q = tip * P(0, -k * long * 0.2, 0) * A(0, 0, -x * (1.35 + k * 0.17))
				wings:add("cone", 0.03, len, 0.02, q * P(0, len / 2, 0), BONE, SMOOTH)
				wings:add("cone", 0.075, len * 0.72, 0.008, q * P(x * 0.02, len * 0.4, 0.012), v, NEON, 0.45)
			end
		end
	end
	if n >= 5 then
		-- a ring of scythe blades
		local ring = rotor(s, spin(0.6, 0.24, 0.35))
		wheel(7, 0.62, function(cf, i)
			ring:add("cone", 0.1, 0.36, 0.016, cf * A(0, 0, -1.15) * P(0, 0.14, 0), i % 2 == 0 and v or rgb(200, 230, 226), METAL)
			ring:add("block", 0.03, 0.09, 0.03, cf * P(0, -0.04, 0), DARK, SMOOTH)
		end)
	end
end

function W.fan(s, n, a, b, v)
	local strips = rotor(s, orbit(0.46, 1.4, 0.3))
	ringXZ(n == 1 and 3 or n == 2 and 5 or 8, 0.38, function(cf, i)
		strips:add("cone", 0.05, 0.17, 0.008, cf * P(0, (i % 3) * 0.08 - 0.08, 0) * A(0.5, 0, pi / 2.2), i % 2 == 0 and a or v)
	end)
	local function leafFan(r, cf0, ribs, spread, len, w)
		fan(ribs, spread, 0.02, function(cf, i, k)
			local q = cf0 * cf
			local l = len * (1 - 0.08 * math.abs(k))
			r:add("cone", w, l, 0.012, q * A(0, 0, pi) * P(0, -l * 0.55, 0), i % 2 == 0 and v or WHITE, SMOOTH)
			r:add("block", 0.012, l, 0.02, q * P(0, l * 0.5, -0.012), GOLD, METAL)
		end)
	end
	if n >= 3 then
		-- two little fans in the hair
		local hair = rotor(s, crown(0.93, 0.03))
		for x = -1, 1, 2 do
			leafFan(hair, P(x * 0.12, 0.02, 0) * A(0, 0, -x * 0.7), 5, 44, 0.16, 0.05)
		end
	end
	if n >= 4 then
		local great = rotor(s, back(0.56, 0.17, 3.2))
		if n == 5 then
			leafFan(great, CFrame.new(), 13, 92, 0.86, 0.15)
		else
			for x = -1, 1, 2 do
				leafFan(great, P(x * 0.08, 0, 0) * A(0, 0, -x * 0.75), 6, 34, 0.56, 0.11)
			end
		end
	end
	if n >= 5 then
		-- a sash the wind will not put down
		local sash = rotor(s, orbit(0.5, -0.9, 0.16))
		for i = 1, 22 do
			local k = i / 22
			sash:add("block", 0.13, 0.05, 0.008, A(0, k * pi * 1.9, 0) * P(0, math.sin(k * pi * 5) * 0.06, -0.55) * A(0, 0, math.cos(k * pi * 5) * 0.4), i % 2 == 0 and a or v, SMOOTH, 0.1)
		end
	end
end

local SPECTRUM = { rgb(255, 92, 120), rgb(255, 170, 70), rgb(255, 236, 110), rgb(110, 255, 150), rgb(90, 220, 255), rgb(120, 130, 255), rgb(226, 110, 255) }
function W.prism(s, n, a, b, v)
	local shards = rotor(s, orbit(0.5, 0.6, 0.25))
	ringXZ(n == 1 and 3 or n == 2 and 5 or 7, 0.38, function(cf, i)
		shards:gem(0.055, 0.15, 0.045, cf * P(0, (i % 3) * 0.08 - 0.08, 0), n >= 3 and SPECTRUM[i] or i % 2 == 0 and a or v)
	end)
	if n >= 3 then
		-- a crown of clear crystal
		local top = rotor(s, crown(0.93))
		fan(7, 76, 0.05, function(cf, i)
			top:gem(0.045, i % 2 == 0 and 0.13 or 0.22, 0.03, cf, i % 2 == 0 and v or WHITE, glass(), 0.1)
		end)
	end
	if n >= 4 then
		-- seven panes of light, a colour each
		local panes = rotor(s, back(0.6, 0.17, 1.8))
		fan(7, n == 5 and 116 or 84, 0.16, function(cf, i, k)
			local len = (n == 5 and 0.74 or 0.5) * (1 - 0.24 * math.abs(k))
			panes:gem(0.11, len, 0.022, cf, SPECTRUM[i], NEON, 0.12)
			panes:gem(0.045, len * 0.8, 0.03, cf * P(0, len * 0.06, 0), WHITE, NEON, 0.1)
		end, 0.06)
	end
	if n >= 5 then
		local rose = rotor(s, spin(0.6, 0.25, 0.22))
		wheel(14, 0.66, function(cf, i)
			rose:gem(0.07, 0.2, 0.03, cf * P(0, -0.08, 0), SPECTRUM[(i - 1) % 7 + 1])
		end)
		wheel(7, 0.44, function(cf, i)
			rose:add("block", 0.38, 0.012, 0.012, cf, SPECTRUM[i], NEON, 0.25)
		end)
	end
end

function W.crimson(s, n, a, b, v)
	local ROSE, WINE = rgb(255, 50, 88), rgb(120, 8, 34)
	local petals = rotor(s, orbit(0.46, 0.85, 0.28))
	ringXZ(n == 1 and 4 or n == 2 and 7 or 10, 0.38, function(cf, i)
		petals:gem(0.06, 0.085, 0.012, cf * P(0, (i % 4) * 0.07 - 0.1, 0) * A(0.8, i, 0.6), i % 3 == 0 and a or ROSE, SMOOTH)
	end)
	local function bloom(r, cf0, size)
		for ring = 1, 3 do
			for i = 1, 5 do
				local cf = cf0 * A(0, 0, (i + ring * 0.5) / 5 * pi * 2) * P(0, size * ring * 0.16, -0.012 * (3 - ring)) * A(0.5 - ring * 0.12, 0, 0)
				r:add("ball", size * 0.34, size * 0.3, size * 0.08, cf, ring == 2 and WINE or ROSE, SMOOTH)
			end
		end
		r:add("ball", size * 0.2, size * 0.2, size * 0.14, cf0 * P(0, 0, -0.03), a)
	end
	if n >= 3 then
		-- a tiara, and one rose
		local tiara = rotor(s, crown(0.95))
		fan(7, 74, 0.05, function(cf, i)
			tiara:add("cone", 0.022, i == 4 and 0.2 or i % 2 == 0 and 0.13 or 0.08, 0.02, cf * P(0, 0.05, 0), GOLD, METAL)
			if i % 2 == 0 then
				tiara:gem(0.03, 0.04, 0.02, cf * P(0, 0.11, 0), ROSE)
			end
		end)
		bloom(tiara, P(0.14, 0.02, -0.05), 0.12)
	end
	if n >= 4 then
		-- thorned vines with roses at their ends
		local vines = rotor(s, back(0.56, 0.17, 2.2))
		for x = -1, 1, 2 do
			for k = 0, n == 5 and 2 or 1 do
				local cf = P(x * 0.05, 0.05 - k * 0.1, 0) * A(0, 0, -x * (0.5 + k * 0.55))
				local seg = n == 5 and 0.17 or 0.13
				for q = 1, 4 do
					vines:add("block", 0.026, seg, 0.026, cf * P(0, seg / 2, 0), rgb(60, 20, 36), SMOOTH)
					vines:add("cone", 0.022, 0.07, 0.02, cf * P(0.025, seg * 0.6, 0) * A(0, 0, -1), ROSE)
					cf = cf * P(0, seg, 0) * A(0, 0, x * (0.26 + k * 0.05))
				end
				bloom(vines, cf, n == 5 and 0.2 or 0.15)
			end
		end
	end
	if n >= 5 then
		-- the red moon
		local moon = rotor(s, back(0.66, 0.27, 0.6))
		moon:add("cyl", 0.02, 0.9, 0.9, P(0, 0.1, 0) * A(0, pi / 2, 0), ROSE, NEON, 0.62)
		wheel(20, 0.46, function(cf, i)
			moon:add("block", 0.15, 0.022, 0.024, P(0, 0.1, 0) * cf, i % 5 == 0 and a or ROSE, NEON, 0.1)
		end)
		local bats = rotor(s, orbit(0.72, 1.2, 0.35))
		ringXZ(6, 0.6, function(cf, i)
			local at = cf * P(0, (i % 3) * 0.1, 0)
			for x = -1, 1, 2 do
				bats:add("cone", 0.06, 0.13, 0.01, at * P(x * 0.055, 0.01, 0) * A(0, 0, -x * 1.35), DARK, SMOOTH)
			end
			bats:add("ball", 0.04, 0.05, 0.04, at, WINE, SMOOTH)
		end)
	end
end

function W.wyrm(s, n, a, b, v)
	local ice = rotor(s, orbit(0.44, 0.45, 0.2))
	ringXZ(n == 1 and 3 or n == 2 and 6 or 8, 0.4, function(cf, i)
		ice:gem(0.07, 0.17, 0.06, cf * P(0, (i % 3) * 0.08 - 0.08, 0), i % 2 == 0 and a or v, glass(), 0.05)
	end)
	if n >= 3 then
		-- a crown grown, not made
		local top = rotor(s, crown(0.94, 0.01))
		ringXZ(9, 0.1, function(cf, i)
			top:gem(0.05, i % 3 == 0 and 0.26 or 0.16, 0.05, cf * A(-0.22, 0, 0), i % 3 == 0 and WHITE or v, glass(), 0.05)
		end)
		for x = -1, 1, 2 do
			top:add("cone", 0.055, 0.32, 0.055, P(x * 0.13, 0.08, 0.05) * A(0.7, 0, -x * 0.7), rgb(196, 226, 255), SMOOTH)
		end
	end
	if n >= 4 then
		-- wings of ice
		local wings = rotor(s, back(0.62, 0.17, 2))
		for x = -1, 1, 2 do
			local count = n == 5 and 7 or 5
			for k = 0, count - 1 do
				local f = k / (count - 1)
				local len = (n == 5 and 0.86 or 0.58) * (1 - f * 0.45)
				local cf = P(x * (0.05 + f * 0.03), -f * 0.16, 0) * A(0.05, 0, -x * (0.62 + f * 1.25))
				wings:gem(0.1, len, 0.03, cf, k % 2 == 0 and v or a, glass(), 0.12)
				wings:add("cone", 0.022, len * 0.9, 0.035, cf * P(0, len * 0.45, 0), WHITE)
			end
		end
	end
	if n >= 5 then
		-- winter goes round it
		local snow = rotor(s, spin(0.6, 0.27, -0.18))
		wheel(6, 0.36, function(cf)
			snow:add("block", 0.028, 0.72, 0.02, cf, a, NEON, 0.15)
			for x = -1, 1, 2 do
				for k = 0, 2 do
					snow:add("block", 0.02, 0.17 - k * 0.03, 0.02, cf * P(x * 0.05, 0.02 + k * 0.13, 0) * A(0, 0, -x * 0.9), WHITE, NEON, 0.15)
				end
			end
		end)
	end
end

function W.chrono(s, n, a, b, v)
	local TEAL = rgb(70, 236, 224)
	local sand = rotor(s, orbit(0.46, 0.5236, 0.2)) -- one turn in twelve seconds
	ringXZ(n == 1 and 4 or n == 2 and 8 or 12, 0.39, function(cf, i)
		sand:add("block", i % 3 == 0 and 0.03 or 0.018, i % 3 == 0 and 0.12 or 0.07, 0.018, cf, i % 3 == 0 and TEAL or GOLD)
	end)
	local function dial(motion, r, marks, thick, c)
		local d = rotor(s, motion)
		wheel(marks, r, function(cf, i)
			d:add("block", r * 2 * math.tan(pi / marks) * 1.02, thick, 0.022, cf, c, METAL)
			d:add("block", i % 3 == 0 and 0.034 or 0.018, i % 3 == 0 and 0.12 or 0.07, 0.03, cf * P(0, -0.06, -0.006), i % 3 == 0 and TEAL or WHITE)
		end)
		return d
	end
	local function hand(y, z, speed, len, w, c)
		local h = rotor(s, spin(y, z, speed))
		h:gem(w, len, 0.018, P(0, 0.02, 0), c)
		h:add("ball", w * 1.3, w * 1.3, 0.03, CFrame.new(), GOLD, METAL)
	end
	if n >= 3 then
		-- a halo that is a gear
		local gear = rotor(s, spin(0.98, 0.06, 0.6))
		wheel(10, 0.13, function(cf)
			gear:add("block", 0.088, 0.03, 0.022, cf, GOLD, METAL)
			gear:add("block", 0.04, 0.045, 0.022, cf * P(0, 0.034, 0), GOLD, METAL)
		end)
	end
	if n >= 4 then
		local r = n == 5 and 0.6 or 0.42
		dial(back(0.6, 0.17, 0), r, 12, 0.045, rgb(255, 206, 96))
		hand(0.6, 0.15, -1.2566, r * 0.86, 0.05, TEAL)
		hand(0.6, 0.145, -0.1047, r * 0.56, 0.07, WHITE)
	end
	if n >= 5 then
		-- the works behind the face
		for i, c in ipairs({ { -0.42, 0.86, 0.17, 0.9 }, { 0.46, 0.34, 0.2, -0.75 }, { 0.4, 0.98, 0.12, -1.3 } }) do
			local gear = rotor(s, function(t)
				return P(c[1], c[2], 0.24) * A(rad(-4), 0, t * c[4])
			end)
			wheel(9, c[3], function(cf)
				gear:add("block", c[3] * 0.74, 0.035, 0.022, cf, i == 2 and TEAL or GOLD, METAL)
				gear:add("block", 0.045, 0.05, 0.022, cf * P(0, 0.038, 0), GOLD, METAL)
			end)
		end
		local outer = rotor(s, spin(0.6, 0.26, -0.12))
		wheel(24, 0.8, function(cf, i)
			outer:add("block", 0.02, i % 6 == 0 and 0.17 or 0.08, 0.016, cf, i % 6 == 0 and TEAL or GOLD)
		end)
	end
end

-- the broken day goes round it: shards, a crown of rays, wings of night, and at last the black sun itself
function W.eclipse(s, n, a, b, v)
	-- deep colours: Neon burns them brighter by itself, and a light gold would turn into plain yellow
	local FIRE, NIGHT, DUSK = rgb(255, 138, 36), rgb(20, 12, 36), rgb(104, 38, 230)
	local shards = rotor(s, orbit(0.44, 0.55, 0.2))
	ringXZ(n == 1 and 4 or n == 2 and 6 or 8, 0.4, function(cf, i)
		shards:gem(0.035, 0.15, 0.03, cf * A(0, 0, 0.25), i % 2 == 0 and DUSK or FIRE)
	end)
	if n >= 2 then
		local ring = rotor(s, orbit(0.2, -0.8, -0.12))
		ringXZ(18, 0.36, function(cf, i)
			ring:add("block", 0.13, 0.012, 0.012, cf, i % 3 == 0 and DUSK or FIRE)
		end)
	end
	if n >= 3 then
		-- rays over the crown
		local top = rotor(s, crown(0.95, 0.05))
		fan(7, 62, 0.13, function(cf, i)
			top:add("cone", 0.03, i % 2 == 0 and 0.16 or 0.25, 0.02, cf * P(0, 0.07, 0), FIRE)
		end)
	end
	if n >= 4 then
		-- wings: blades of night with a burning edge
		local wings = rotor(s, back(0.6, 0.2, 2))
		for x = -1, 1, 2 do
			local count = n == 5 and 7 or 5
			for k = 0, count - 1 do
				local f = k / (count - 1)
				local len = (n == 5 and 0.82 or 0.62) * (1 - f * 0.42)
				local cf = P(x * (0.06 + f * 0.03), -f * 0.18, 0) * A(0.06, 0, -x * (0.5 + f * 1.35))
				wings:add("cone", 0.1, len, 0.03, cf * P(0, len * 0.5, 0), NIGHT, SMOOTH)
				wings:add("cone", 0.03, len * 1.04, 0.036, cf * P(x * 0.035, len * 0.5, 0), k % 2 == 0 and FIRE or DUSK)
			end
		end
	end
	if n >= 5 then
		-- the black sun stands behind everything
		local rim = rotor(s, spin(0.72, 0.3, 0.12))
		wheel(28, 0.5, function(cf, i)
			rim:add("block", 0.117, 0.028, 0.022, cf, FIRE)
			if i % 2 == 0 then
				rim:add("cone", 0.06, i % 4 == 0 and 0.24 or 0.13, 0.02, cf * P(0, i % 4 == 0 and 0.13 or 0.08, 0), i % 4 == 0 and FIRE or DUSK)
			end
		end)
		local swords = rotor(s, spin(0.72, 0.36, -0.22))
		wheel(6, 0.76, function(cf)
			swords:gem(0.045, 0.28, 0.025, cf, FIRE)
			swords:add("block", 0.13, 0.016, 0.02, cf * P(0, -0.05, 0), NIGHT, SMOOTH)
		end)
	end
end

-- height: the guardian's; parent: where the parts go (a viewport's world for menus). lite: fewer sets for weak devices
function Regalia.New(def, stage, height, vivid, parent, lite)
	local model = Instance.new("Model")
	model.Name = "Regalia"
	local s = { model = model, height = height, rotors = {}, parts = {}, fade = 0 }
	local fn = W[def.id]
	if fn then
		fn(s, lite and math.min(stage, 4) or stage, def.c1, def.c2, vivid)
	end
	model.Parent = parent or folder
	function s.put(cf, now, k)
		k = k or 1
		for _, r in ipairs(s.rotors) do
			local m = r.motion(now)
			r.root.CFrame = cf * CFrame.new(m.Position * height) * m.Rotation
		end
	end
	function s.park()
		for _, r in ipairs(s.rotors) do
			r.root.CFrame = CFrame.new(0, -4000, 0)
		end
	end
	function s.alpha(t)
		t = t < 0.025 and 0 or t > 0.985 and 1 or t -- (Rig.Whole)
		if t == s.fade or math.abs(t - s.fade) < 0.02 and t > 0 and t < 1 then
			return
		end
		s.fade = t
		for _, it in ipairs(s.parts) do
			it.p.Transparency = it.t + (1 - it.t) * t
		end
	end
	function s.kill()
		model:Destroy()
	end
	return s
end

Regalia.Sets = W
return Regalia
