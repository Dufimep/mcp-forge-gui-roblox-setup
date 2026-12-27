-- ServerStorage.Tools.Figures (ModuleScript)
-- Edit-time: builds every guardian, manifestation stage, spirit beast, summon, enemy and boss with
-- Tools.Builder and files them under ReplicatedStorage.Assets. Run: require(...:Clone()).Build()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Builder = require(script.Parent:FindFirstChild("Builder") or game:GetService("ServerStorage").Tools.Builder)
local Config = require(ReplicatedStorage.Shared.Config)
local rgb, v3 = Color3.fromRGB, Vector3.new
local NEON, GLASS, METAL, WOOD, FABRIC = Enum.Material.Neon, Enum.Material.Glass, Enum.Material.Metal, Enum.Material.Wood, Enum.Material.Fabric
local INK, BONE, GOLD, STEEL, WHITE = rgb(32, 26, 52), rgb(244, 236, 216), rgb(255, 200, 74), rgb(196, 206, 222), rgb(255, 255, 255)

local F = {}
local function dark(c, k)
	return c:Lerp(INK, k or 0.45)
end
local function light(c, k)
	return c:Lerp(WHITE, k or 0.45)
end

-- Weapons: built around the right hand (joint Hand), pointing up; the client swings the arm --------------
local WEAPONS = {}
function WEAPONS.staff(b, h, c1, c2)
	b.add("Hand", "cyl", v3(0.34, 11, 0.34), h + v3(0, 1.4, 0), rgb(120, 82, 52), { mat = WOOD })
	b.add("Hand", "cyl", v3(0.62, 0.8, 0.62), h + v3(0, 6.6, 0), GOLD, { mat = METAL })
	b.add("Hand", "ball", v3(1.3, 1.3, 1.3), h + v3(0, 7.5, 0), c1, { mat = NEON })
	b.add("Hand", "cyl", v3(0.6, 0.6, 0.6), h + v3(0, -3.8, 0), GOLD, { mat = METAL })
end
function WEAPONS.spear(b, h, c1, c2)
	b.add("Hand", "cyl", v3(0.32, 11, 0.32), h + v3(0, 1.4, 0), dark(c2), { mat = WOOD })
	b.add("Hand", "ball", v3(1.1, 3.6, 0.4), h + v3(0, 8.2, 0), c1, { mat = NEON })
	b.pair("Hand", "Hand", "ball", v3(0.4, 1.6, 0.3), h + v3(0.55, 6.9, 0), GOLD, { rot = { 0, 0, -40 } })
end
function WEAPONS.trident(b, h, c1, c2)
	b.add("Hand", "cyl", v3(0.36, 10, 0.36), h + v3(0, 1, 0), dark(c2), { mat = METAL })
	b.add("Hand", "block", v3(2.8, 0.4, 0.4), h + v3(0, 6, 0), GOLD, { mat = METAL })
	for x = -1, 1 do
		b.add("Hand", "ball", v3(0.55, x == 0 and 3.6 or 2.6, 0.4), h + v3(x * 1.2, x == 0 and 7.8 or 7.3, 0), c1, { mat = NEON })
	end
end
local function blade(b, h, len, w, c1, c2, o)
	o = o or {}
	b.add("Hand", "cyl", v3(0.42, 2.4, 0.42), h + v3(0, -0.2, 0), INK, { mat = FABRIC })
	b.add("Hand", "cyl", v3(1.7, 0.3, 1.1), h + v3(0, 1.1, 0), GOLD, { mat = METAL })
	local n = 4
	for i = 1, n do
		local t = (i - 0.5) / n
		local bend = (o.curve or 0) * t * t
		b.add("Hand", "block", v3(w * 0.28, len / n + 0.1, w * (i == n and 0.75 or 1)), h + v3(0, 1.2 + len * t, bend), o.metal or STEEL, { mat = METAL, rot = { (o.curve or 0) * t * 16, 0, 0 } })
		b.add("Hand", "block", v3(w * 0.32, len / n + 0.1, w * 0.26), h + v3(0, 1.2 + len * t, bend - w * 0.5), c1, { mat = NEON, rot = { (o.curve or 0) * t * 16, 0, 0 } })
	end
	b.add("Hand", "wedge", v3(w * 0.28, w * 1.3, w * 0.75), h + v3(0, 1.2 + len + w * 0.6, (o.curve or 0) * 1.15), c1, { mat = NEON, rot = { 0, 180, 0 } })
end
function WEAPONS.odachi(b, h, c1, c2) blade(b, h, 9, 1, c1, c2, { curve = 1.2 }) end
function WEAPONS.katana(b, h, c1, c2) blade(b, h, 7, 0.8, c1, c2, { curve = 0.8, metal = rgb(220, 240, 255) }) end
function WEAPONS.sunblade(b, h, c1, c2)
	blade(b, h, 7.5, 1.4, c1, c2, { metal = c2 })
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		b.add("Hand", "ball", v3(0.4, 1.5, 0.4), CFrame.new(h + v3(0, 1.1, 0)) * CFrame.Angles(a, 0, 0) * CFrame.new(0, 1.4, 0), c1, { mat = NEON })
	end
end
function WEAPONS.greatblade(b, h, c1, c2) blade(b, h, 9.5, 2, c1, c2, { metal = light(c2, 0.6) }) end
function WEAPONS.bow(b, h, c1, c2)
	local pts = {}
	for i = 0, 8 do
		local t = (i / 8 - 0.5) * 2
		pts[#pts + 1] = h + v3(0, t * 5.2, -2 + 2 * t * t + (math.abs(t) > 0.8 and -0.5 or 0))
	end
	b.chain("Hand", pts, 0.62, 0.5, { dark(c2, 0.2), c2 }, {})
	b.add("Hand", "cyl", v3(0.1, 10.2, 0.1), h + v3(0, 0, 0.1), c1, { mat = NEON })
	b.add("Hand", "ball", v3(1, 1.2, 1), h + v3(0, 0, -2), GOLD, { mat = METAL })
end
function WEAPONS.club(b, h, c1, c2)
	b.add("Hand", "cyl", v3(0.6, 3, 0.6), h, INK, { mat = FABRIC })
	b.add("Hand", "cyl", v3(1.5, 3, 1.5), h + v3(0, 3, 0), dark(c2, 0.3), { mat = METAL })
	b.add("Hand", "cyl", v3(2.1, 3.4, 2.1), h + v3(0, 6, 0), dark(c2, 0.3), { mat = METAL })
	for i = 0, 9 do
		local a = i * 2.4
		b.add("Hand", "ball", v3(0.6, 0.6, 1), CFrame.new(h + v3(0, 3.2 + i * 0.44, 0)) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -1.05), c1, { mat = NEON })
	end
end
function WEAPONS.ringstaff(b, h, c1, c2)
	b.add("Hand", "cyl", v3(0.36, 10, 0.36), h + v3(0, 0.8, 0), INK, { mat = WOOD })
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		b.add("Hand", "ball", v3(0.5, 0.5, 0.5), h + v3(math.cos(a) * 1.4, 7.2 + math.sin(a) * 1.4, 0), i % 5 == 0 and c1 or GOLD, { mat = i % 5 == 0 and NEON or METAL })
	end
	b.add("Hand", "ball", v3(0.9, 0.9, 0.9), h + v3(0, 7.2, 0), c1, { mat = NEON })
end
function WEAPONS.hammer(b, h, c1, c2)
	b.add("Hand", "cyl", v3(0.6, 9, 0.6), h + v3(0, 0.6, 0), rgb(96, 66, 46), { mat = WOOD })
	b.add("Hand", "block", v3(2.6, 2.6, 4.6), h + v3(0, 5.8, 0), STEEL:Lerp(c2, 0.3), { mat = METAL })
	b.add("Hand", "block", v3(2.8, 2.8, 0.6), h + v3(0, 5.8, -2.3), c1, { mat = NEON })
	b.add("Hand", "block", v3(2.8, 2.8, 0.6), h + v3(0, 5.8, 2.3), c1, { mat = NEON })
end
function WEAPONS.naginata(b, h, c1, c2)
	b.add("Hand", "cyl", v3(0.32, 9, 0.32), h + v3(0, 0.6, 0), dark(c2), { mat = WOOD })
	b.add("Hand", "cyl", v3(0.9, 0.4, 0.9), h + v3(0, 5.2, 0), GOLD, { mat = METAL })
	b.chain("Hand", { h + v3(0, 5.4, 0), h + v3(0, 7, -0.2), h + v3(0, 8.6, -0.9), h + v3(0, 9.8, -2) }, 0.8, 0.35, { c1, light(c1) }, { mat = NEON })
end
function WEAPONS.glaive(b, h, c1, c2)
	b.add("Hand", "cyl", v3(0.4, 11, 0.4), h + v3(0, 1.2, 0), INK, { mat = METAL })
	for s = -1, 1, 2 do
		local y = 1.2 + s * 5.4
		b.chain("Hand", { h + v3(0, y, 0), h + v3(0, y + s * 1.6, -0.6 * s), h + v3(0, y + s * 3, -1.7 * s) }, 0.9, 0.35, c1, { mat = NEON })
	end
end
function WEAPONS.sixblades(b, h, c1, c2) blade(b, h, 5.6, 0.8, c1, c2, { curve = 0.7 }) end

-- Helms --------------------------------------------------------------------------------------------------
local HELMS = {}
function HELMS.monk(b, y, c1, c2)
	b.add("Head", "ball", v3(2.5, 2.7, 2.6), v3(0, y, 0), rgb(214, 190, 168))
	for i = 0, 9 do -- prayer beads round the neck
		local a = i / 10 * math.pi * 2
		b.add("Body", "ball", v3(0.7, 0.7, 0.7), v3(math.sin(a) * 1.9, y - 2 - math.cos(a) * 0.35, -math.cos(a) * 1.7), i % 2 == 0 and rgb(150, 70, 44) or GOLD)
	end
	b.add("Head", "ball", v3(0.4, 0.4, 0.3), v3(0, y + 0.75, -1.25), c1, { mat = NEON })
end
local function helmet(b, y, c, trim)
	b.add("Head", "ball", v3(2.4, 2.6, 2.5), v3(0, y, 0), dark(c, 0.7))
	b.add("Head", "ball", v3(3, 2.1, 3), v3(0, y + 0.75, 0.15), c, { mat = METAL })
	b.add("Head", "cyl", v3(3.5, 0.34, 3.5), v3(0, y + 0.5, 0.1), trim, { mat = METAL })
	b.pair("Head", "Head", "block", v3(0.3, 1.8, 1.8), v3(1.55, y - 0.3, 0.5), dark(c, 0.2), { rot = { 0, 0, 12 } })
end
function HELMS.crest(b, y, c1, c2)
	helmet(b, y, c2, GOLD)
	b.add("Head", "ball", v3(0.4, 1.9, 1.9), v3(0, y + 2, 0.1), c1, { mat = NEON })
	b.pair("Head", "Head", "ball", v3(0.35, 2.2, 0.7), v3(0.9, y + 1.9, -0.8), c1, { mat = NEON, rot = { 0, 0, -28 } })
end
function HELMS.fin(b, y, c1, c2)
	helmet(b, y, c2, GOLD)
	b.add("Head", "ball", v3(0.4, 2.8, 2.6), v3(0, y + 1.6, 0.5), c1, { mat = NEON, t = 0.1 })
	b.pair("Head", "Head", "ball", v3(0.35, 2, 1.8), v3(1.9, y + 0.4, 0.4), c1, { mat = NEON, t = 0.1, rot = { 0, 0, -36 } })
end
function HELMS.shogun(b, y, c1, c2)
	helmet(b, y, c2, GOLD)
	for s = -1, 1, 2 do
		b.chain("Head", { v3(s * 0.7, y + 1.5, -1.1), v3(s * 1.7, y + 2.4, -1.4), v3(s * 2.3, y + 3.7, -1.2) }, 0.7, 0.3, GOLD, { mat = METAL })
	end
	b.add("Head", "ball", v3(1, 1, 0.4), v3(0, y + 1.5, -1.35), c1, { mat = NEON })
	b.add("Head", "ball", v3(1.9, 0.9, 0.8), v3(0, y - 0.75, -1), dark(c2, 0.2), { mat = METAL })
end
function HELMS.straw(b, y, c1, c2)
	b.add("Head", "ball", v3(2.4, 2.6, 2.4), v3(0, y, 0), dark(c2, 0.75))
	b.add("Head", "cyl", v3(5.4, 0.3, 5.4), v3(0, y + 0.8, 0), rgb(196, 214, 230))
	b.add("Head", "cyl", v3(3.6, 0.5, 3.6), v3(0, y + 1.1, 0), rgb(214, 230, 242))
	b.add("Head", "ball", v3(2, 1.8, 2), v3(0, y + 1.5, 0), rgb(226, 240, 250))
	b.add("Body", "ball", v3(3, 1, 2.8), v3(0, y - 1.5, 0), c1)
end
function HELMS.priestess(b, y, c1, c2)
	b.add("Head", "ball", v3(2.4, 2.7, 2.4), v3(0, y, 0), rgb(255, 230, 220))
	b.add("Head", "ball", v3(2.8, 2.6, 2.7), v3(0, y + 0.4, 0.35), rgb(70, 36, 62))
	b.chain("Head", { v3(0, y + 0.4, 1.2), v3(0, y - 1.6, 1.8), v3(0, y - 3.6, 1.6), v3(0, y - 5.2, 1.9) }, 1.7, 0.8, rgb(70, 36, 62))
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		b.add("Head", "ball", v3(0.75, 0.75, 0.4), v3(1.25 + math.cos(a) * 0.55, y + 1.3 + math.sin(a) * 0.55, -0.7), c2)
	end
	b.add("Head", "ball", v3(0.5, 0.5, 0.5), v3(1.25, y + 1.3, -0.85), GOLD, { mat = NEON })
end
function HELMS.oni(b, y, c1, c2)
	b.add("Head", "ball", v3(2.8, 2.8, 2.7), v3(0, y, 0), c2)
	b.add("Head", "ball", v3(3.3, 2.3, 3), v3(0, y + 0.8, 0.6), rgb(246, 246, 255))
	for s = -1, 1, 2 do
		b.chain("Head", { v3(s * 0.8, y + 1.2, -0.7), v3(s * 1.15, y + 2.3, -1), v3(s * 1, y + 3.4, -1.1) }, 0.8, 0.3, c1, { mat = NEON })
		b.add("Head", "ball", v3(0.3, 0.8, 0.3), v3(s * 0.55, y - 0.65, -1.3), WHITE)
	end
	b.add("Head", "ball", v3(1.7, 0.4, 0.5), v3(0, y - 0.8, -1.15), INK)
end
function HELMS.tengu(b, y, c1, c2)
	b.add("Head", "ball", v3(2.5, 2.7, 2.5), v3(0, y, 0), dark(c2, 0.3))
	b.chain("Head", { v3(0, y - 0.1, -1.1), v3(0, y - 0.2, -2.2), v3(0, y - 0.5, -3.1) }, 0.9, 0.3, rgb(206, 60, 70))
	b.add("Head", "block", v3(1, 0.8, 1), v3(0, y + 1.6, -0.3), INK)
	for i = -2, 2 do
		b.add("Head", "ball", v3(0.7, 2.4, 0.5), v3(i * 0.7, y + 1.3, 0.9), i % 2 == 0 and dark(c2, 0.2) or c2, { rot = { 24, 0, -i * 16 } })
	end
end
function HELMS.colossus(b, y, c1, c2)
	b.add("Head", "block", v3(2.6, 2.6, 2.6), v3(0, y, 0), STEEL, { mat = METAL })
	b.add("Head", "block", v3(3, 0.7, 3), v3(0, y + 1.3, 0), c2, { mat = METAL })
	b.add("Head", "block", v3(1.8, 1, 0.5), v3(0, y - 0.7, -1.3), c2, { mat = METAL })
	b.add("Head", "cyl", v3(0.6, 1.6, 0.6), v3(0, y + 2.2, 0), GOLD, { mat = METAL })
end
function HELMS.sun(b, y, c1, c2)
	helmet(b, y, GOLD, c1)
	for i = 0, 10 do
		local a = i / 10 * math.pi
		b.add("Head", "ball", v3(0.5, i % 2 == 0 and 2 or 1.4, 0.3), CFrame.new(0, y + 0.8, 0.9) * CFrame.Angles(0, 0, a - math.pi / 2) * CFrame.new(0, 2.6, 0), c1, { mat = NEON })
	end
end
function HELMS.empress(b, y, c1, c2)
	b.add("Head", "ball", v3(2.4, 2.7, 2.4), v3(0, y, 0), rgb(246, 238, 255))
	b.add("Head", "ball", v3(2.9, 2.6, 2.8), v3(0, y + 0.45, 0.4), rgb(206, 206, 250))
	b.chain("Head", { v3(0, y + 0.4, 1.3), v3(0.4, y - 2, 2), v3(-0.3, y - 4.6, 2.2) }, 1.8, 0.8, rgb(206, 206, 250))
	b.chain("Head", { v3(-1.5, y + 2.1, -0.3), v3(-0.9, y + 1.6, -0.5), v3(0, y + 1.45, -0.6), v3(0.9, y + 1.6, -0.5), v3(1.5, y + 2.1, -0.3) }, 0.45, 0.45, c1, { mat = NEON })
	b.add("Head", "ball", v3(0.7, 0.7, 0.5), v3(0, y + 2.1, -0.5), GOLD, { mat = NEON })
end
function HELMS.dragon(b, y, c1, c2)
	helmet(b, y, light(c2, 0.35), GOLD)
	for s = -1, 1, 2 do
		b.chain("Head", { v3(s * 0.9, y + 1.4, 0), v3(s * 1.5, y + 2.5, 0.8), v3(s * 1.4, y + 3.6, 1.9), v3(s * 2, y + 4.2, 2.6) }, 0.7, 0.3, GOLD, { mat = METAL })
		b.chain("Head", { v3(s * 0.7, y - 0.7, -1.2), v3(s * 1.7, y - 1, -1.8), v3(s * 2.6, y - 0.5, -1.7) }, 0.25, 0.12, c1, { mat = NEON })
	end
	b.add("Head", "ball", v3(1.5, 1, 1.7), v3(0, y - 0.45, -1.2), light(c2, 0.5))
	b.add("Head", "ball", v3(0.8, 0.8, 0.5), v3(0, y + 1.3, -1.35), c2, { mat = NEON })
end
function HELMS.asura(b, y, c1, c2)
	for i = -1, 1 do -- three faces
		b.add("Head", "ball", v3(2, 2.5, 2.1), CFrame.Angles(0, -i * 0.9, 0) * CFrame.new(0, y, -0.45), i == 0 and c2 or dark(c2, 0.25))
	end
	b.add("Head", "ball", v3(2.7, 1.5, 2.4), v3(0, y + 1.1, 0.3), INK)
	b.chain("Head", { v3(0, y + 1.6, 0), v3(0, y + 2.6, 0.2), v3(0, y + 3.8, 0) }, 1.2, 0.5, { c2, c1 }, { mat = NEON })
end
function HELMS.kirin(b, y, c1, c2)
	helmet(b, y, c2, c1)
	b.chain("Head", { v3(0, y + 1.2, -1.2), v3(0, y + 2.4, -2.1), v3(0, y + 3.8, -2.6) }, 0.7, 0.22, c1, { mat = NEON })
	b.chain("Head", { v3(0, y + 1.8, 0.4), v3(0, y + 1.2, 1.7), v3(0, y - 0.4, 2.4), v3(0, y - 2.2, 2.7) }, 1.1, 0.6, c1, { mat = NEON, t = 0.1 })
end

-- Guardians: a floating warrior from the waist up, spirit energy below ---------------------------------------
local LOOK = { -- helm, armour colour, skin, shoulder style, extras
	monk = { helm = "monk", armour = rgb(196, 120, 60), skin = rgb(214, 190, 168), shoulder = "cloth" },
	jade = { helm = "crest", armour = rgb(56, 170, 110), skin = rgb(150, 214, 172), shoulder = "leaf" },
	tide = { helm = "fin", armour = rgb(36, 104, 186), skin = rgb(120, 196, 226), shoulder = "plate" },
	ember = { helm = "shogun", armour = rgb(204, 52, 36), skin = rgb(110, 40, 40), shoulder = "plate" },
	frost = { helm = "straw", armour = rgb(92, 138, 190), skin = rgb(190, 214, 236), shoulder = "cloth" },
	bloom = { helm = "priestess", armour = rgb(244, 240, 246), skin = rgb(255, 230, 220), shoulder = "petal" },
	storm = { helm = "oni", armour = rgb(70, 66, 150), skin = rgb(112, 104, 232), shoulder = "spike" },
	tengu = { helm = "tengu", armour = rgb(48, 34, 84), skin = rgb(96, 68, 150), shoulder = "feather" },
	colossus = { helm = "colossus", armour = rgb(178, 186, 200), skin = rgb(140, 148, 164), shoulder = "block" },
	solar = { helm = "sun", armour = rgb(255, 206, 96), skin = rgb(255, 226, 180), shoulder = "plate" },
	lunar = { helm = "empress", armour = rgb(122, 92, 210), skin = rgb(246, 238, 255), shoulder = "petal" },
	celestial = { helm = "dragon", armour = rgb(120, 206, 236), skin = rgb(226, 246, 255), shoulder = "scale" },
	asura = { helm = "asura", armour = rgb(150, 26, 44), skin = rgb(214, 72, 78), shoulder = "spike", arms = 6 },
	kirin = { helm = "kirin", armour = rgb(40, 36, 100), skin = rgb(70, 66, 150), shoulder = "scale" },
}
local SHOULDER = {
	cloth = function(b, j, s, c, trim) b.add(j, "ball", v3(2.3, 1.7, 2.3), v3(s * 2.7, 9.1, 0), c, { mat = FABRIC }) end,
	leaf = function(b, j, s, c, trim) for i = 0, 2 do b.add(j, "ball", v3(2.4, 0.6, 1.3), v3(s * (2.7 + i * 0.35), 9.7 - i * 0.55, 0), i % 2 == 0 and c or trim, { rot = { 0, 0, s * (-20 - i * 14) } }) end end,
	plate = function(b, j, s, c, trim) for i = 0, 2 do b.add(j, "block", v3(1.9, 0.75, 2.5 - i * 0.2), v3(s * (2.7 + i * 0.3), 9.7 - i * 0.7, 0), i == 1 and trim or c, { mat = METAL, rot = { 0, 0, s * (-16 - i * 8) } }) end end,
	petal = function(b, j, s, c, trim) for i = -1, 1 do b.add(j, "ball", v3(1.9, 0.6, 1.2), v3(s * 2.8, 9.5, i * 0.8), i == 0 and c or trim, { rot = { i * 26, 0, s * -26 } }) end end,
	spike = function(b, j, s, c, trim) b.add(j, "ball", v3(2.3, 2, 2.3), v3(s * 2.7, 9.2, 0), c, { mat = METAL }) for i = -1, 1 do b.add(j, "ball", v3(0.55, 1.9, 0.55), v3(s * 3.1, 10.2, i * 0.75), trim, { mat = NEON, rot = { i * 20, 0, s * -24 } }) end end,
	feather = function(b, j, s, c, trim) for i = 0, 4 do b.add(j, "ball", v3(0.8, 2.6, 0.5), v3(s * (2.4 + i * 0.32), 9.4 - i * 0.2, 0.5), i % 2 == 0 and c or trim, { rot = { 20, 0, s * (-100 - i * 14) } }) end end,
	block = function(b, j, s, c, trim) b.add(j, "block", v3(2.4, 2.2, 2.8), v3(s * 2.9, 9.3, 0), c, { mat = METAL }) b.add(j, "block", v3(2.6, 0.5, 3), v3(s * 2.9, 10.2, 0), trim, { mat = METAL }) end,
	scale = function(b, j, s, c, trim) for i = 0, 3 do b.add(j, "ball", v3(1.8, 0.9, 2.3 - i * 0.2), v3(s * (2.5 + i * 0.32), 9.9 - i * 0.55, 0), i % 2 == 0 and c or trim, { mat = METAL, rot = { 0, 0, s * (-14 - i * 10) } }) end end,
}

local function arm(b, side, id, y, z, look, trim, out)
	-- shoulder joint, elbow joint, hand joint; the arm is built hanging straight down
	local s = side
	local x = s * (2.8 + (out or 0))
	b.joint("Arm" .. id, v3(x, y, z), "Body")
	b.add("Arm" .. id, "ball", v3(1.3, 3, 1.3), v3(x, y - 1.3, z), look.skin)
	b.joint("Fore" .. id, v3(x, y - 2.6, z), "Arm" .. id)
	b.add("Fore" .. id, "ball", v3(1.5, 3, 1.5), v3(x, y - 3.9, z), look.armour)
	b.add("Fore" .. id, "cyl", v3(1.55, 0.4, 1.55), v3(x, y - 4.9, z), trim, { mat = METAL })
	b.add("Fore" .. id, "ball", v3(1.4, 1.4, 1.4), v3(x, y - 5.6, z), look.skin)
	return v3(x, y - 5.6, z)
end

function F.guardian(def, parent)
	local look = LOOK[def.id]
	local c1, c2 = def.c1, def.c2
	local b = Builder.new(def.id)
	b.joint("Body", v3(0, 6, 0))
	-- torso and armour
	b.add("Body", "ball", v3(4.6, 4.6, 3.2), v3(0, 7.9, 0), look.armour)
	b.add("Body", "ball", v3(3.5, 3, 2.7), v3(0, 5.6, 0), dark(look.armour, 0.3))
	b.pair("Body", "Body", "ball", v3(2.1, 1.9, 1), v3(0.95, 8.4, -1.2), light(look.armour, 0.15), { rot = { 8, 0, 6 } })
	b.add("Body", "cyl", v3(3.7, 0.7, 3), v3(0, 4.7, 0), GOLD, { mat = METAL })
	b.add("Body", "ball", v3(1.1, 1.1, 0.8), v3(0, 7.7, -1.65), c1, { mat = NEON })
	b.add("Body", "block", v3(0.9, 3.4, 0.24), v3(0, 3, -1.35), c2, { mat = FABRIC, rot = { -8, 0, 0 } })
	b.add("Body", "cyl", v3(1.5, 1, 1.5), v3(0, 10.2, 0), look.skin)
	-- spirit energy instead of legs
	b.joint("Tail", v3(0, 4.4, 0), "Body")
	b.chain("Tail", { v3(0, 4.6, 0), v3(0, 3.2, 0.2), v3(0.3, 1.9, 0.6), v3(-0.2, 0.7, 0.4), v3(0.2, -0.4, 0.9) }, 3.3, 0.7, { c2, c1 }, { mat = NEON, t = 0.35, name = "Spirit" })
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		b.chain("Tail", { v3(math.cos(a) * 1.5, 4.4, math.sin(a) * 1.2), v3(math.cos(a + 0.5) * 2, 2.6, math.sin(a + 0.5) * 1.7), v3(math.cos(a + 1) * 1.2, 0.8, math.sin(a + 1) * 1.1) }, 0.8, 0.3, i % 2 == 0 and c1 or c2, { mat = NEON, t = 0.45, name = "Spirit" })
	end
	-- energy streaming off the back
	for s = -1, 1, 2 do
		b.chain("Body", { v3(s * 1.4, 9, 1.4), v3(s * 2.5, 10.8, 2.5), v3(s * 2.8, 12.8, 2.9) }, 1.1, 0.3, s == 1 and c1 or c2, { mat = NEON, t = 0.45, name = "Spirit" })
	end
	-- head
	b.joint("Head", v3(0, 10.4, 0), "Body")
	HELMS[look.helm](b, 11.6, c1, c2)
	b.eyes("Head", v3(0.55, 11.7, look.helm == "colossus" and -1.36 or -1.22), 0.42, c1:Lerp(WHITE, 0.35), { tall = 0.8, rot = { 0, 0, 14 } })
	-- arms
	local hand = arm(b, 1, "R", 9.2, 0, look, GOLD)
	arm(b, -1, "L", 9.2, 0, look, GOLD)
	SHOULDER[look.shoulder](b, "Body", 1, look.armour, light(c2, 0.2))
	SHOULDER[look.shoulder](b, "Body", -1, look.armour, light(c2, 0.2))
	if look.arms == 6 then
		for i, y in ipairs({ 8.2, 7.2 }) do
			for s = -1, 1, 2 do
				local id = (s == 1 and "R" or "L") .. (i + 1)
				local h = arm(b, s, id, y, 0.9, look, GOLD, 0.2)
				b.joint("Hand" .. id, h, "Fore" .. id)
				b.add("Hand" .. id, "block", v3(0.25, 5, 0.7), h + v3(0, 2.6, 0), STEEL, { mat = METAL })
				b.add("Hand" .. id, "block", v3(0.3, 5, 0.2), h + v3(0, 2.6, -0.4), c1, { mat = NEON })
			end
		end
	end
	b.joint("Hand", hand, "ForeR")
	WEAPONS[def.weapon](b, hand, c1, c2)
	b.finish(parent, 14)
end

-- Manifestation stages 1 and 2, and the ascended wings: white, tinted in code ------------------------------------
function F.stages(parent)
	local E = { mat = NEON, t = 0.12 }
	local function ribs(b, n)
		for i = 0, n do
			b.add("Body", "ball", v3(0.9, 1.1, 0.9), v3(0, 4.4 + i * 1.05, 1.5), WHITE, E)
		end
		for i = 0, 4 do
			local y, r = 5.2 + i * 1.05, 2.5 + math.sin((i + 1) / 6 * math.pi) * 0.9
			for s = -1, 1, 2 do
				b.chain("Body", { v3(s * 0.3, y + 0.35, 1.5), v3(s * r, y + 0.2, 0.9), v3(s * r * 1.02, y - 0.3, -0.9), v3(s * 0.7, y - 0.75, -2) }, 0.62, 0.4, WHITE, E)
			end
		end
	end
	local function boneArm(b, s, id, y)
		local x = s * 3.5
		b.joint("Arm" .. id, v3(x, y, 0.6), "Body")
		b.add("Arm" .. id, "ball", v3(1.2, 1.2, 1.2), v3(x, y, 0.6), WHITE, E)
		b.add("Arm" .. id, "ball", v3(0.7, 3, 0.7), v3(x, y - 1.5, 0.6), WHITE, E)
		b.joint("Fore" .. id, v3(x, y - 3, 0.6), "Arm" .. id)
		b.add("Fore" .. id, "ball", v3(0.95, 0.95, 0.95), v3(x, y - 3, 0.6), WHITE, E)
		b.pair("Fore" .. id, "Fore" .. id, "ball", v3(0.4, 2.8, 0.4), v3(0.25, 0, 0), WHITE, E)
		b.joint("Hand" .. id, v3(x, y - 5.9, 0.6), "Fore" .. id)
		b.add("Fore" .. id, "ball", v3(0.45, 2.8, 0.45), v3(x + 0.25, y - 4.4, 0.6), WHITE, E)
		b.add("Fore" .. id, "ball", v3(0.45, 2.8, 0.45), v3(x - 0.25, y - 4.4, 0.6), WHITE, E)
		b.add("Fore" .. id, "ball", v3(1.3, 1, 0.8), v3(x, y - 6, 0.6), WHITE, E)
		for f = -1, 2 do
			b.chain("Fore" .. id, { v3(x + (f - 0.5) * 0.42, y - 6.3, 0.4), v3(x + (f - 0.5) * 0.6, y - 7.3, 0), v3(x + (f - 0.5) * 0.55, y - 8, -0.7) }, 0.38, 0.22, WHITE, E)
		end
	end
	local b = Builder.new("ribcage")
	b.joint("Body", v3(0, 6, 0))
	ribs(b, 5)
	boneArm(b, 1, "R", 9.6)
	b.finish(parent, 11)

	b = Builder.new("skeleton")
	b.joint("Body", v3(0, 6, 0))
	ribs(b, 6)
	boneArm(b, 1, "R", 10)
	boneArm(b, -1, "L", 10)
	b.pair("Body", "Body", "ball", v3(3.4, 0.6, 0.7), v3(1.9, 10.4, -0.5), WHITE, { mat = NEON, t = 0.12, rot = { 0, 10, 6 } })
	b.joint("Head", v3(0, 11, 0), "Body")
	b.add("Head", "ball", v3(2.7, 2.5, 2.9), v3(0, 12.6, -0.1), WHITE, E)
	b.add("Head", "block", v3(1.5, 0.9, 1.3), v3(0, 11.3, -0.9), WHITE, E)
	b.pair("Head", "Head", "ball", v3(0.75, 0.85, 0.5), v3(0.6, 12.5, -1.45), INK)
	b.pair("Head", "Head", "ball", v3(0.35, 0.35, 0.4), v3(0.6, 12.5, -1.6), WHITE, { mat = NEON, name = "Eye" })
	for s = -1, 1, 2 do
		b.chain("Head", { v3(s * 1, 13.4, -0.4), v3(s * 1.9, 14.4, -0.5), v3(s * 2.1, 15.6, -0.9) }, 0.6, 0.22, WHITE, E)
	end
	b.finish(parent, 15)

	b = Builder.new("wings")
	b.joint("Body", v3(0, 5, 0))
	for s = -1, 1, 2 do
		local id = s == 1 and "WingR" or "WingL"
		b.joint(id, v3(s * 0.6, 5, 0), "Body")
		b.chain(id, { v3(s * 0.6, 5, 0), v3(s * 3.4, 8, 0.6), v3(s * 7.4, 9.4, 0.8) }, 1, 0.5, WHITE, { mat = NEON, t = 0.1 })
		for i = 0, 7 do
			local k = i / 7
			local from = v3(s * (1.6 + k * 5.8), 6.4 + k * 2.9, 0.5)
			local len = 4.2 + math.sin(k * math.pi) * 2.6
			b.add(id, "ball", v3(1.25, len, 0.4), CFrame.new(from) * CFrame.Angles(0, 0, s * (0.35 + k * 0.75)) * CFrame.new(0, -len / 2, 0), WHITE, { mat = NEON, t = 0.22 + (i % 2) * 0.12 })
		end
	end
	b.finish(parent, 12)
end

-- Creatures on four legs: beasts, some summons and mobs ----------------------------------------------------------
-- o: body, belly, glow, eye, s{len,high,wide}, head size, snout, ears, tails, mane, horns, shell, wings, paw
local function legs(b, o, y, x, zf, zb, w)
	for _, l in ipairs({ { "LegFR", 1, zf }, { "LegFL", -1, zf }, { "LegBR", 1, zb }, { "LegBL", -1, zb } }) do
		b.joint(l[1], v3(l[2] * x, y, l[3]), "Body")
		b.add(l[1], "ball", v3(w * 1.5, y * 0.75, w * 1.7), v3(l[2] * x, y * 0.78, l[3]), o.body)
		b.add(l[1], "ball", v3(w, y * 0.8, w), v3(l[2] * x, y * 0.36, l[3] - 0.1), o.leg or o.body)
		b.add(l[1], "ball", v3(w * 1.4, w * 0.8, w * 1.8), v3(l[2] * x, w * 0.36, l[3] - w * 0.35), o.paw or o.glow, { mat = o.pawMat })
	end
end

local function quad(name, parent, o)
	local b = Builder.new(name)
	local L, H, W = o.len or 7, o.high or 4.4, o.wide or 3
	b.joint("Body", v3(0, H, 0))
	b.add("Body", "ball", v3(W, W, L), v3(0, H, 0.2), o.body, { mat = o.mat })
	b.add("Body", "ball", v3(W * 1.12, W * 1.15, L * 0.55), v3(0, H + 0.25, -L * 0.24), o.body, { mat = o.mat })
	b.add("Body", "ball", v3(W * 0.8, W * 0.55, L * 0.8), v3(0, H - W * 0.3, 0), o.belly or light(o.body))
	legs(b, o, H, W * 0.42, -L * 0.3, L * 0.34, W * 0.3)
	-- head on a neck
	local hy, hz, hs = H + (o.neck or 1.8), -L * 0.52 - (o.reach or 0.6), o.head or 2.6
	b.chain("Body", { v3(0, H + 0.4, -L * 0.3), v3(0, (H + hy) / 2 + 0.4, -L * 0.42), v3(0, hy, hz + 0.4) }, W * 0.75, hs * 0.75, o.body)
	b.joint("Head", v3(0, hy, hz + 0.5), "Body")
	b.add("Head", "ball", v3(hs, hs * 0.95, hs * 1.1), v3(0, hy + 0.2, hz), o.face or o.body, { mat = o.mat })
	local sn = o.snout or 1
	b.add("Head", "ball", v3(hs * 0.55, hs * 0.42, hs * 0.75 * sn), v3(0, hy - hs * 0.1, hz - hs * 0.6), o.muzzle or o.belly or light(o.body))
	b.add("Head", "ball", v3(hs * 0.2, hs * 0.14, hs * 0.16), v3(0, hy + hs * 0.02, hz - hs * (0.6 + 0.36 * sn)), INK)
	b.joint("Jaw", v3(0, hy - hs * 0.2, hz - hs * 0.2), "Head")
	b.add("Jaw", "ball", v3(hs * 0.46, hs * 0.2, hs * 0.66 * sn), v3(0, hy - hs * 0.32, hz - hs * 0.55), o.muzzle or o.belly or light(o.body))
	b.pair("Head", "Head", "ball", v3(0.16, 0.42, 0.16) * (hs / 2.6), v3(hs * 0.14, hy - hs * 0.24, hz - hs * (0.55 + 0.3 * sn)), WHITE)
	b.eyes("Head", v3(hs * 0.26, hy + hs * 0.22, hz - hs * 0.42), hs * 0.16, o.eye or o.glow, { tall = 0.75, rot = { 0, 0, 16 } })
	if o.ears then
		b.pair("Head", "Head", "ball", v3(hs * 0.3, hs * o.ears, hs * 0.18), v3(hs * 0.34, hy + hs * (0.36 + o.ears * 0.34), hz + 0.2), o.body, { rot = { -6, 0, -16 } })
		b.pair("Head", "Head", "ball", v3(hs * 0.16, hs * o.ears * 0.7, hs * 0.12), v3(hs * 0.34, hy + hs * (0.34 + o.ears * 0.34), hz + 0.08), o.glow, { rot = { -6, 0, -16 }, mat = NEON })
	end
	if o.horns then
		for s = -1, 1, 2 do
			local pts = {}
			for _, p in ipairs(o.horns) do
				pts[#pts + 1] = v3(s * p[1], hy + p[2], hz + p[3])
			end
			b.chain("Head", pts, o.hornW or 0.6, 0.22, o.hornC or o.glow, { mat = o.hornMat or NEON })
		end
	end
	if o.horn then
		b.chain("Head", { v3(0, hy + hs * 0.4, hz - hs * 0.2), v3(0, hy + hs * 0.9, hz - hs * 0.45), v3(0, hy + hs * 1.6, hz - hs * 0.5) }, 0.7, 0.2, o.glow, { mat = NEON })
	end
	if o.mane then
		for i = 0, o.mane do
			local t = i / o.mane
			local p = v3(0, hy + 0.7 - t * (hy - H - W * 0.45), hz + 0.7 + t * L * 0.62)
			for s = -1, 1 do
				b.add("Body", "ball", v3(0.75, 2.5 - t * 0.9, 0.9), CFrame.new(p + v3(s * W * 0.22, 0.3 - math.abs(s) * 0.4, 0)) * CFrame.Angles(0.75, 0, -s * 0.5), (i + s) % 2 == 0 and o.glow or o.glow2 or light(o.glow), { mat = NEON, t = 0.1, name = "Spirit" })
			end
		end
	end
	if o.stripes then
		for i = 0, 3 do
			b.pair("Body", "Body", "ball", v3(0.2, W * 0.62, 0.42), v3(W * 0.47, H + 0.4, -L * 0.2 + i * L * 0.17), o.glow, { mat = NEON, rot = { 14, 0, 14 } })
		end
	end
	if o.shell then
		b.add("Body", "ball", v3(W * 1.65, W * 1.25, L * 1.02), v3(0, H + W * 0.32, 0.35), o.shell, { mat = Enum.Material.Slate })
		b.add("Body", "cyl", v3(W * 1.7, 0.5, L * 1.04), v3(0, H + W * 0.12, 0.35), dark(o.shell, 0.3))
		for i = 0, 6 do
			local a = i / 6 * math.pi * 2
			local r = i == 6 and 0 or 1
			b.add("Body", "ball", v3(W * 0.42, W * 0.34, L * 0.24), v3(math.cos(a) * W * 0.46 * r, H + W * (r == 0 and 0.92 or 0.74), 0.35 + math.sin(a) * L * 0.27 * r), o.glow, { mat = NEON })
		end
	end
	for i = 1, o.tails or 1 do
		local k = (i - ((o.tails or 1) + 1) / 2)
		local id = "Tail" .. (i == 1 and "" or i)
		b.joint(id, v3(0, H + 0.3, L * 0.46), "Body")
		local w = o.tailW or 1.3
		b.chain(id, { v3(0, H + 0.3, L * 0.44), v3(k * 1.1, H + 1.4, L * 0.44 + 1.8), v3(k * 2.1, H + 3.2, L * 0.44 + 2.7), v3(k * 2.6, H + 5, L * 0.44 + 2.6) }, w, w * 1.15, { o.body, o.body, o.glow }, {})
		b.add(id, "ball", v3(w * 0.9, w * 1.7, w * 0.9), v3(k * 2.7, H + 5.7, L * 0.44 + 2.4), o.glow, { mat = NEON, t = 0.1, name = "Spirit" })
	end
	if o.wings then
		for s = -1, 1, 2 do
			local id = s == 1 and "WingR" or "WingL"
			b.joint(id, v3(s * W * 0.4, H + W * 0.35, -0.6), "Body")
			for i = 0, 5 do
				local len = (o.wings) * (1 - math.abs(i - 1.5) * 0.1)
				b.add(id, "ball", v3(1.15, len, 0.36), CFrame.new(s * W * 0.4, H + W * 0.4, -0.6) * CFrame.Angles(0.25, 0, -s * (0.45 + i * 0.24)) * CFrame.new(0, len / 2, i * 0.08), i % 2 == 0 and o.glow or o.body, { mat = NEON, t = 0.12 })
			end
		end
	end
	if o.trunk then
		b.chain("Head", { v3(0, hy - 0.2, hz - hs * 0.7), v3(0, hy - 1.4, hz - hs * 1.15), v3(0, hy - 2.4, hz - hs * 1.05), v3(0, hy - 2.7, hz - hs * 1.5) }, 0.95, 0.5, o.body)
	end
	if o.extra then
		o.extra(b, H, hy, hz, hs, L, W)
	end
	b.finish(parent, o.height)
	return b
end

-- Long bodies: dragon, serpents, centipede -----------------------------------------------------------------------
local function serpent(name, parent, o)
	local b = Builder.new(name)
	b.joint("Body", v3(0, 2, 0))
	local pts = o.path
	local n = #pts - 1
	for i = 1, n do
		local a, c = pts[i], pts[i + 1]
		local t = (i - 0.5) / n
		local w = (o.w0 or 1.2) + ((o.w1 or 2.6) - (o.w0 or 1.2)) * math.sin(math.min(1, t * 1.25) * math.pi / 2)
		b.add("Body", "ball", v3(w, w, (c - a).Magnitude + w * 0.7), CFrame.lookAt((a + c) / 2, c), i % 2 == 0 and o.body or dark(o.body, 0.12))
		b.add("Body", "ball", v3(w * 0.4, w * 0.75, w * 0.7), CFrame.lookAt((a + c) / 2, c) * CFrame.new(0, w * 0.55, 0), o.glow, { mat = NEON, name = "Spirit" })
		if o.legs then
			local cf = CFrame.lookAt((a + c) / 2, c)
			for s = -1, 1, 2 do
				b.add("Body", "ball", v3(w * 0.9, 0.4, 0.4), cf * CFrame.new(s * w * 0.75, -w * 0.3, 0) * CFrame.Angles(0, 0, -s * 0.6), o.glow, { mat = NEON })
			end
		end
	end
	local hp = pts[#pts]
	local hs = o.head or 3.2
	b.joint("Head", hp, "Body")
	b.add("Head", "ball", v3(hs, hs * 0.85, hs * 1.15), hp + v3(0, 0.2, -hs * 0.2), o.face or o.body)
	b.add("Head", "ball", v3(hs * 0.62, hs * 0.42, hs * 0.95), hp + v3(0, 0, -hs * 0.8), o.belly or light(o.body))
	b.pair("Head", "Head", "ball", v3(0.3, 0.3, 0.3), hp + v3(hs * 0.18, hs * 0.14, -hs * 1.18), INK)
	b.joint("Jaw", hp + v3(0, -hs * 0.2, -hs * 0.3), "Head")
	b.add("Jaw", "ball", v3(hs * 0.55, hs * 0.24, hs * 0.9), hp + v3(0, -hs * 0.3, -hs * 0.72), o.belly or light(o.body))
	b.pair("Head", "Head", "ball", v3(0.24, 0.8, 0.24) * (hs / 3), hp + v3(hs * 0.2, -hs * 0.24, -hs * 0.98), WHITE)
	b.eyes("Head", hp + v3(hs * 0.32, hs * 0.3, -hs * 0.52), hs * 0.17, o.eye or o.glow, { tall = 0.7, rot = { 0, 0, 20 } })
	if o.horns then
		for s = -1, 1, 2 do
			b.chain("Head", { hp + v3(s * hs * 0.3, hs * 0.4, 0), hp + v3(s * hs * 0.55, hs * 0.85, hs * 0.5), hp + v3(s * hs * 0.5, hs * 1.3, hs * 1.05) }, hs * 0.22, hs * 0.08, o.hornC or GOLD, { mat = METAL })
			b.chain("Head", { hp + v3(s * hs * 0.24, 0, -hs * 1.1), hp + v3(s * hs * 0.8, 0.3, -hs * 1.4), hp + v3(s * hs * 1.3, -0.3, -hs * 1.1) }, hs * 0.09, hs * 0.05, o.glow, { mat = NEON })
		end
	end
	if o.hood then
		b.pair("Head", "Head", "ball", v3(hs * 0.9, hs * 1.7, 0.5), hp + v3(hs * 0.6, -hs * 0.2, hs * 0.3), o.body, { rot = { 0, 0, 14 } })
		b.pair("Head", "Head", "ball", v3(hs * 0.3, hs * 0.7, 0.56), hp + v3(hs * 0.68, 0, hs * 0.26), o.glow, { mat = NEON, rot = { 0, 0, 14 } })
	end
	for i = 0, o.maneN or 5 do
		local a = i / (o.maneN or 5) * math.pi
		b.add("Head", "ball", v3(hs * 0.24, hs * 0.95, hs * 0.24), CFrame.new(hp + v3(0, 0.1, hs * 0.35)) * CFrame.Angles(0, 0, a - math.pi / 2) * CFrame.Angles(0.7, 0, 0) * CFrame.new(0, hs * 0.62, 0), i % 2 == 0 and o.glow or light(o.glow), { mat = NEON, t = 0.1, name = "Spirit" })
	end
	if o.extra then
		o.extra(b, hp, hs)
	end
	b.finish(parent, o.height)
end

local COIL = { v3(4.5, 0.8, 4.5), v3(-0.5, 0.9, 6), v3(-4.4, 1, 3.2), v3(-4.2, 1.1, -1.4), v3(-0.4, 1.3, -3), v3(3.2, 1.7, -1), v3(3.4, 2.9, 2.4), v3(0.4, 4.2, 3.6), v3(-1.8, 6.1, 2), v3(-1, 8, 0.2), v3(0, 9.6, -1) }

local function bird(name, parent, o)
	local b = Builder.new(name)
	local H = 4.6
	b.joint("Body", v3(0, H, 0))
	b.add("Body", "ball", v3(3, 3.4, 4.6), v3(0, H, 0), o.body, { })
	b.add("Body", "ball", v3(2.4, 2.8, 2.6), v3(0, H - 0.1, -1.3), o.belly or light(o.body))
	b.joint("Head", v3(0, H + 1.6, -1.6), "Body")
	b.chain("Body", { v3(0, H + 0.8, -1.2), v3(0, H + 1.9, -2), v3(0, H + 3, -2.2) }, 1.9, 1.4, o.body)
	b.add("Head", "ball", v3(2, 2, 2.2), v3(0, H + 3.2, -2.5), o.body)
	b.add("Head", "ball", v3(0.7, 0.7, 1.7), v3(0, H + 3, -3.8), o.beak or GOLD)
	b.joint("Jaw", v3(0, H + 2.8, -3.2), "Head")
	b.add("Jaw", "ball", v3(0.5, 0.35, 1.2), v3(0, H + 2.65, -3.7), dark(o.beak or GOLD, 0.2))
	b.eyes("Head", v3(0.75, H + 3.5, -3.1), 0.42, o.eye or o.glow, { tall = 0.9, pupil = o.pupil })
	for i = -1, 1 do
		b.add("Head", "ball", v3(0.4, 1.9, 0.5), v3(i * 0.45, H + 4.7, -2), i == 0 and o.glow or light(o.glow), { mat = NEON, rot = { 24, 0, -i * 18 } })
	end
	for s = -1, 1, 2 do
		local id = s == 1 and "WingR" or "WingL"
		b.joint(id, v3(s * 1.2, H + 0.9, -0.2), "Body")
		b.chain(id, { v3(s * 1.2, H + 0.9, -0.4), v3(s * 3.6, H + 2.6, -0.2), v3(s * 6.6, H + 3.4, 0.4) }, 1.2, 0.6, o.body)
		for i = 0, 6 do
			local k = i / 6
			local len = 3 + math.sin(k * math.pi * 0.8 + 0.4) * 2.2
			b.add(id, "ball", v3(1.1, len, 0.34), CFrame.new(s * (1.9 + k * 4.8), H + 1.5 + k * 1.8, 0.2) * CFrame.Angles(0, 0, s * (0.2 + k * 0.85)) * CFrame.new(0, -len / 2, 0.05 * i), i % 2 == 0 and o.wing or o.glow, { mat = o.wingMat, t = o.wingT })
		end
		b.joint(s == 1 and "LegBR" or "LegBL", v3(s * 0.8, H - 1.2, 0.3), "Body")
		b.add(s == 1 and "LegBR" or "LegBL", "ball", v3(0.6, 2.8, 0.6), v3(s * 0.8, H - 2.6, 0.3), o.beak or GOLD)
		b.add(s == 1 and "LegBR" or "LegBL", "ball", v3(1.1, 0.5, 1.6), v3(s * 0.8, 0.35, 0), o.beak or GOLD)
	end
	b.joint("Tail", v3(0, H, 2), "Body")
	for i = -2, 2 do
		b.chain("Tail", { v3(i * 0.3, H + 0.2, 1.9), v3(i * 0.9, H + 0.4, 4), v3(i * 1.7, H + 1.4 + math.abs(i) * -0.2, 6.2) }, 0.9, 0.7, { o.body, o.glow }, { mat = o.wingMat })
	end
	if o.extra then
		o.extra(b, H)
	end
	b.finish(parent, o.height)
end

-- Little ones: big head, small body, stub limbs ----------------------------------------------------------------
-- o: body, belly, glow, eye, ears, tail, wings, beak, hat, weapon, arms, extra
local function chibi(name, parent, o)
	local b = Builder.new(name)
	b.joint("Body", v3(0, 1.4, 0))
	local bw = o.bw or 2.2
	b.add("Body", "ball", v3(bw, 2.3, bw * 0.95), v3(0, 1.7, 0), o.body, { mat = o.mat })
	b.add("Body", "ball", v3(bw * 0.72, 1.7, bw * 0.5), v3(0, 1.6, -bw * 0.27), o.belly or light(o.body))
	if not o.float then
		for s = -1, 1, 2 do
			local id = s == 1 and "LegBR" or "LegBL"
			b.joint(id, v3(s * bw * 0.27, 0.8, 0), "Body")
			b.add(id, "ball", v3(0.8, 0.95, 1.1), v3(s * bw * 0.27, 0.42, -0.14), o.foot or dark(o.body, 0.25))
		end
	else
		b.chain("Body", { v3(0, 1.1, 0.1), v3(0.1, 0.3, 0.3), v3(-0.1, -0.4, 0.8) }, bw * 0.6, 0.3, o.glow, { mat = NEON, t = 0.25, name = "Spirit" })
	end
	if o.arms ~= false then
		for s = -1, 1, 2 do
			local id = s == 1 and "ArmR" or "ArmL"
			b.joint(id, v3(s * bw * 0.46, 2.2, -0.1), "Body")
			b.add(id, "ball", v3(0.62, 1.5, 0.62), v3(s * (bw * 0.46 + 0.16), 1.6, -0.2), o.arm or o.body)
			b.add(id, "ball", v3(0.6, 0.6, 0.6), v3(s * (bw * 0.46 + 0.2), 0.95, -0.28), o.hand or o.belly or light(o.body))
		end
	end
	local hs = o.head or 2.5
	local hy = 2.5 + hs * 0.42
	b.joint("Head", v3(0, 2.7, 0), "Body")
	b.add("Head", "ball", v3(hs, hs * 0.92, hs * 0.92), v3(0, hy, -0.1), o.face or o.body, { mat = o.mat })
	if o.muzzle then
		b.add("Head", "ball", v3(hs * 0.5, hs * 0.34, hs * 0.4), v3(0, hy - hs * 0.16, -hs * 0.45), o.muzzle)
		b.add("Head", "ball", v3(hs * 0.15, hs * 0.1, hs * 0.12), v3(0, hy - hs * 0.06, -hs * 0.65), INK)
	end
	if o.beak then
		b.add("Head", "ball", v3(hs * 0.3, hs * 0.22, hs * 0.5), v3(0, hy - hs * 0.08, -hs * 0.58), o.beak)
	end
	b.eyes("Head", v3(hs * 0.24, hy + hs * 0.05, -hs * 0.46), hs * (o.eyeSize or 0.2), o.eye or WHITE, { mat = o.eyeMat or Enum.Material.SmoothPlastic, pupil = o.pupil ~= false and (o.pupil or INK) or nil, tall = 1.2 })
	if o.ears then
		b.pair("Head", "Head", "ball", v3(hs * 0.28, hs * o.ears, hs * 0.2), v3(hs * (o.earX or 0.3), hy + hs * (0.34 + o.ears * 0.34), 0), o.ear or o.body, { rot = { 0, 0, o.earTilt or -14 } })
		b.pair("Head", "Head", "ball", v3(hs * 0.15, hs * o.ears * 0.7, hs * 0.14), v3(hs * (o.earX or 0.3), hy + hs * (0.34 + o.ears * 0.34), -hs * 0.07), o.glow, { rot = { 0, 0, o.earTilt or -14 } })
	end
	if o.tail then
		b.joint("Tail", v3(0, 1.4, bw * 0.4), "Body")
		b.chain("Tail", { v3(0, 1.4, bw * 0.4), v3(0, 1.8, bw * 0.4 + 1), v3(0, 2.9, bw * 0.4 + 1.5) }, o.tail * 0.7, o.tail, { o.body, o.glow })
	end
	if o.wings then
		for s = -1, 1, 2 do
			local id = s == 1 and "WingR" or "WingL"
			b.joint(id, v3(s * bw * 0.4, 2.2, 0.3), "Body")
			for i = 0, 3 do
				local len = o.wings * (1 - i * 0.14)
				b.add(id, "ball", v3(0.8, len, 0.24), CFrame.new(s * bw * 0.4, 2.2, 0.3) * CFrame.Angles(0, -s * 0.3, -s * (0.75 + i * 0.36)) * CFrame.new(0, len / 2, 0), i % 2 == 0 and (o.wing or o.body) or o.glow)
			end
		end
	end
	if o.extra then
		o.extra(b, hy, hs, bw)
	end
	b.finish(parent, o.height)
end

function F.beasts(parent)
	local function c(id) local d = Config.BeastById[id] return d.c1, d.c2, d.height end
	local c1, c2, h = c("fox")
	quad("fox", parent, { body = rgb(250, 240, 226), belly = WHITE, glow = c2, glow2 = c1, leg = rgb(120, 50, 40), ears = 0.95, snout = 1.2, tails = 3, tailW = 1.6, mane = 3, len = 6.4, wide = 2.6, head = 2.7, height = 10 })
	c1, c2 = c("wolf")
	quad("wolf", parent, { body = rgb(92, 108, 156), belly = rgb(206, 220, 246), glow = c1, glow2 = c2, ears = 0.75, snout = 1.3, mane = 5, tailW = 1.7, stripes = true, len = 7.2, wide = 3, head = 2.9, eye = rgb(255, 240, 130), height = 10 })
	c1, c2 = c("bear")
	quad("bear", parent, { body = rgb(226, 242, 252), belly = WHITE, glow = c2, ears = 0.4, snout = 0.8, len = 7.4, high = 4.8, wide = 4.6, head = 3.4, neck = 1.4, tailW = 1, mane = 2, height = 9.5, extra = function(b, H, hy, hz, hs, L, W)
		for i = 0, 6 do
			b.add("Body", "ball", v3(0.9, 3.4 - i * 0.2, 0.9), v3((i % 2 - 0.5) * 1.6, H + W * 0.62, -L * 0.3 + i * L * 0.11), c2, { mat = GLASS, t = 0.15, rot = { 20, 0, (i % 2 - 0.5) * -40 } })
		end
	end })
	c1, c2 = c("tortoise")
	quad("tortoise", parent, { body = rgb(40, 116, 126), belly = rgb(150, 220, 200), glow = c1, shell = rgb(24, 66, 92), snout = 0.9, len = 7.6, high = 3.4, wide = 4, head = 2.8, neck = 1.7, reach = 1.6, tailW = 0.9, height = 9 })
	c1, c2 = c("qilin")
	quad("qilin", parent, { body = rgb(116, 92, 214), belly = rgb(255, 238, 170), glow = c1, glow2 = c2, horns = { { 0.6, 0.9, 0.2 }, { 1.3, 2.2, 0.8 }, { 1, 3.6, 1.1 } }, ears = 0.5, snout = 1.3, mane = 6, stripes = true, len = 6.6, high = 5.2, wide = 2.6, head = 2.6, neck = 2.8, tailW = 1.3, height = 12 })
	c1, c2 = c("dragon")
	serpent("dragon", parent, { path = COIL, w0 = 1, w1 = 2.8, body = rgb(44, 158, 104), belly = rgb(226, 250, 200), glow = c1, horns = true, head = 3.4, maneN = 7, height = 13 })
	c1, c2 = c("phoenix")
	bird("phoenix", parent, { body = rgb(226, 52, 44), belly = rgb(255, 196, 80), glow = c1, wing = rgb(255, 120, 40), wingMat = NEON, wingT = 0.08, height = 11 })
	c1, c2 = c("serpent")
	serpent("serpent", parent, { path = COIL, w0 = 0.9, w1 = 2.7, body = rgb(52, 28, 96), belly = rgb(130, 84, 190), glow = c1, hood = true, head = 3.2, maneN = 1, eye = rgb(255, 110, 220), height = 12.5 })
	c1, c2 = c("baku")
	quad("baku", parent, { body = rgb(150, 92, 200), belly = rgb(255, 214, 236), glow = c1, ears = 0.6, trunk = true, stripes = true, mane = 3, len = 6.8, wide = 3.8, head = 3, tailW = 1.2, height = 10 })
end

function F.summons(parent)
	local function s(id, build, o)
		local d = Config.Summons[id]
		o.glow = o.glow or d.c2
		o.height = o.height or 5
		build(id, parent, o)
	end
	s("crane", bird, { body = WHITE, belly = rgb(255, 244, 240), glow = rgb(235, 80, 80), wing = rgb(250, 246, 240), beak = rgb(230, 90, 60), eye = WHITE, pupil = INK, height = 9.5 })
	s("koi", serpent, { path = { v3(0, 2.4, 4.6), v3(0.7, 2.5, 3), v3(0.2, 2.6, 1.2), v3(-0.3, 2.7, -0.4), v3(0, 2.8, -1.6) }, w0 = 0.8, w1 = 2.9, body = rgb(54, 66, 116), belly = rgb(240, 240, 250), glow = rgb(170, 214, 255), head = 2.8, maneN = 2, eye = rgb(255, 236, 140), height = 4.4, extra = function(b, hp, hs)
		b.pair("Body", "Body", "ball", v3(2.6, 0.3, 1.5), v3(2, 2.2, -0.2), rgb(170, 214, 255), { rot = { 0, -30, -20 }, t = 0.15, mat = NEON })
		b.pair("Body", "Body", "ball", v3(0.3, 2.4, 1.6), v3(0.3, 2.9, 5.2), rgb(170, 214, 255), { rot = { -50, 0, -24 }, t = 0.15, mat = NEON })
	end })
	s("panda", chibi, { body = rgb(250, 250, 246), arm = rgb(40, 38, 52), foot = rgb(40, 38, 52), ear = rgb(40, 38, 52), ears = 0.34, earX = 0.38, muzzle = WHITE, bw = 2.7, head = 2.8, eye = rgb(40, 38, 52), pupil = WHITE, glow = rgb(110, 200, 90), extra = function(b, hy)
		b.add("ArmR", "cyl", v3(0.3, 4, 0.3), v3(1.55, 1.8, -0.7), rgb(110, 190, 80))
		b.add("ArmR", "ball", v3(1, 0.4, 0.5), v3(1.9, 3.7, -0.7), rgb(80, 170, 70), { rot = { 0, 0, 20 } })
	end })
	s("moss", quad, { body = rgb(120, 170, 96), belly = rgb(230, 226, 170), glow = rgb(190, 240, 120), shell = rgb(94, 110, 74), len = 5.4, high = 2.4, wide = 3, head = 2.4, neck = 1.2, reach = 1, snout = 0.7, tailW = 0.6, height = 6.4 })
	s("salamander", quad, { body = rgb(246, 110, 50), belly = rgb(255, 226, 150), glow = rgb(255, 220, 90), len = 5.6, high = 1.9, wide = 2.3, head = 2.8, neck = 0.7, snout = 0.8, tailW = 1.1, mane = 3, height = 7.4 })
	s("bat", chibi, { body = rgb(82, 52, 134), glow = rgb(214, 160, 255), ears = 0.8, wings = 4, wing = rgb(60, 36, 104), float = true, arms = false, bw = 1.8, eye = rgb(255, 236, 130), muzzle = rgb(150, 110, 200) })
	s("monkey", chibi, { body = rgb(226, 170, 60), face = rgb(226, 170, 60), muzzle = rgb(255, 226, 180), ears = 0.36, earX = 0.5, earTilt = -60, tail = 0.6, glow = rgb(120, 190, 255), extra = function(b, hy, hs)
		b.add("ArmR", "cyl", v3(0.26, 5, 0.26), v3(1.35, 1.8, -0.6), rgb(210, 60, 60))
		b.pair("ArmR", "ArmR", "cyl", v3(0.36, 0.5, 0.36), v3(1.35, 4.2, -0.6), GOLD)
		b.add("Head", "cyl", v3(hs * 1.02, 0.24, hs * 0.98), v3(0, hy + 0.55, -0.1), GOLD, { mat = METAL })
	end })
	s("kit", chibi, { body = rgb(226, 244, 255), belly = WHITE, ears = 0.8, tail = 1.3, muzzle = WHITE, glow = rgb(130, 210, 255), eye = rgb(90, 180, 255) })
	s("komainu", quad, { body = rgb(170, 178, 184), belly = rgb(214, 220, 220), glow = rgb(120, 230, 200), mat = Enum.Material.Slate, len = 5, high = 3.2, wide = 3, head = 3.2, neck = 1.4, snout = 0.6, ears = 0.36, mane = 3, tailW = 1.3, height = 8.4 })
	s("hawk", bird, { body = rgb(66, 100, 180), belly = rgb(226, 238, 255), glow = rgb(255, 236, 120), wing = rgb(88, 134, 220), eye = rgb(255, 236, 120), pupil = INK, height = 9.5 })
	s("rabbit", chibi, { body = rgb(252, 248, 240), belly = WHITE, ears = 1.25, earTilt = -8, muzzle = WHITE, glow = rgb(206, 180, 255), tail = 0.7, eye = rgb(160, 110, 240), extra = function(b)
		b.add("ArmR", "cyl", v3(0.4, 3.4, 0.4), v3(1.35, 1.8, -0.7), rgb(140, 92, 60))
		b.add("ArmR", "cyl", v3(1.4, 1.5, 1.4), v3(1.35, 3.8, -0.7), rgb(226, 206, 170), { mat = WOOD })
	end })
	s("crow", bird, { body = rgb(40, 32, 62), belly = rgb(80, 60, 116), glow = rgb(190, 140, 255), wing = rgb(54, 42, 84), beak = rgb(240, 190, 80), eye = rgb(255, 90, 90), pupil = INK, height = 9.5, extra = function(b, H)
		b.add("Head", "block", v3(0.9, 0.7, 0.9), v3(0, H + 4.4, -2.8), rgb(210, 60, 60))
	end })
	s("stag", quad, { body = rgb(236, 176, 170), belly = WHITE, glow = rgb(255, 130, 180), len = 5, high = 4.2, wide = 2.2, head = 2.1, neck = 2.4, snout = 1.1, ears = 0.6, tailW = 0.7, horns = { { 0.4, 0.8, 0.2 }, { 1.2, 2, 0.4 }, { 1.1, 3.4, 0.2 }, { 2, 4.4, 0.2 } }, hornW = 0.5, height = 11, extra = function(b, H, hy, hz)
		for i = 0, 7 do
			b.add("Head", "ball", v3(0.9, 0.8, 0.9), v3((i % 2 == 0 and 1 or -1) * (1 + (i % 3) * 0.5), hy + 2 + (i % 4) * 0.8, hz + 0.3 + (i % 3 - 1) * 0.4), i % 3 == 0 and WHITE or rgb(255, 150, 194))
		end
	end })
	s("cub", quad, { body = rgb(80, 190, 146), belly = rgb(240, 255, 226), glow = rgb(255, 226, 120), len = 4.4, high = 2.7, wide = 2.4, head = 2.8, neck = 1.4, snout = 0.7, ears = 0.4, horn = true, mane = 3, stripes = true, tailW = 1, height = 8.6 })
	s("chick", chibi, { body = rgb(255, 186, 60), belly = rgb(255, 240, 170), beak = rgb(255, 120, 40), glow = rgb(255, 96, 40), wings = 2.6, wing = rgb(255, 150, 40), arms = false, tail = 0.8, bw = 2.5, extra = function(b, hy, hs)
		for i = -1, 1 do
			b.add("Head", "ball", v3(0.5, 1.6 - math.abs(i) * 0.4, 0.5), v3(i * 0.5, hy + hs * 0.6, 0), rgb(255, 90, 40), { mat = NEON, rot = { 0, 0, -i * 24 } })
		end
	end })
	s("daruma", chibi, { body = rgb(214, 40, 48), face = rgb(214, 40, 48), belly = GOLD, bw = 3.2, head = 3, arms = false, float = false, glow = GOLD, eyeSize = 0.26, foot = rgb(170, 26, 38), extra = function(b, hy, hs)
		b.add("Head", "ball", v3(hs * 0.76, hs * 0.66, 0.5), v3(0, hy, -hs * 0.36), rgb(255, 232, 206))
		b.pair("Head", "Head", "ball", v3(0.9, 0.3, 0.3), v3(0.62, hy + 0.75, -hs * 0.5), INK, { rot = { 0, 0, 16 } })
	end })
	s("kodama", chibi, { body = rgb(240, 255, 232), glow = rgb(120, 220, 140), float = true, eye = rgb(40, 60, 50), pupil = false, bw = 1.7, head = 3, extra = function(b, hy, hs)
		b.pair("Head", "Head", "ball", v3(0.5, 1.5, 0.3), v3(0.42, hy + hs * 0.62, 0), rgb(110, 210, 110), { rot = { 0, 0, -36 } })
	end })
end

function F.enemies(parent)
	local E = Config.Enemies
	local function wood(b, id, pos, len, color)
		b.add(id, "cyl", v3(0.3, len, 0.3), pos, color or rgb(140, 92, 60), { mat = WOOD })
	end
	chibi("kappa", parent, { body = rgb(90, 176, 100), belly = rgb(236, 226, 160), beak = rgb(246, 200, 70), glow = rgb(150, 230, 255), eye = WHITE, height = 5.2, extra = function(b, hy, hs, bw)
		b.add("Head", "cyl", v3(hs * 0.72, 0.3, hs * 0.72), v3(0, hy + hs * 0.42, -0.1), rgb(150, 230, 255), { mat = NEON })
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2
			b.add("Head", "ball", v3(0.6, 0.3, 0.9), CFrame.new(0, hy + hs * 0.36, -0.1) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -hs * 0.42), rgb(50, 110, 70))
		end
		b.add("Body", "ball", v3(bw * 1.05, 2.2, 1.1), v3(0, 1.8, bw * 0.36), rgb(110, 90, 50))
	end })
	chibi("tanuki", parent, { body = rgb(150, 110, 76), belly = rgb(240, 226, 196), face = rgb(150, 110, 76), muzzle = rgb(240, 226, 196), ears = 0.4, tail = 1.2, glow = rgb(70, 50, 44), bw = 2.8, height = 5.2, extra = function(b, hy, hs)
		b.add("Head", "cyl", v3(hs * 1.5, 0.24, hs * 1.5), v3(0, hy + hs * 0.38, 0), rgb(214, 186, 120))
		b.add("Head", "ball", v3(hs * 0.8, hs * 0.5, hs * 0.8), v3(0, hy + hs * 0.46, 0), rgb(200, 170, 104))
		wood(b, "ArmR", v3(1.6, 1.9, -0.5), 3.4)
		b.add("ArmR", "ball", v3(0.9, 1.3, 0.9), v3(1.6, 3.6, -0.5), rgb(120, 78, 50))
	end })
	chibi("lantern", parent, { body = rgb(236, 70, 44), belly = rgb(255, 206, 90), face = rgb(255, 226, 150), glow = rgb(255, 180, 60), eye = INK, pupil = WHITE, eyeSize = 0.24, float = true, arms = false, bw = 1.2, head = 3.2, height = 5.4, extra = function(b, hy, hs)
		for i = -2, 2 do
			b.add("Head", "cyl", v3(hs * (1.02 - math.abs(i) * 0.12), 0.16, hs * (0.98 - math.abs(i) * 0.12)), v3(0, hy + i * hs * 0.17, -0.1), rgb(196, 44, 34))
		end
		b.add("Head", "cyl", v3(1.4, 0.4, 1.4), v3(0, hy + hs * 0.48, -0.1), INK)
		b.add("Head", "ball", v3(1, 0.4, 1.4), v3(0, hy - hs * 0.28, -hs * 0.5), rgb(226, 60, 90))
	end })
	chibi("onigrunt", parent, { body = rgb(224, 74, 66), belly = rgb(250, 180, 60), glow = rgb(255, 226, 120), eye = rgb(255, 240, 160), bw = 2.8, height = 6.4, extra = function(b, hy, hs)
		b.pair("Head", "Head", "ball", v3(0.5, 1.4, 0.5), v3(0.6, hy + hs * 0.56, -0.4), rgb(255, 226, 150), { rot = { 0, 0, -12 } })
		b.add("Head", "ball", v3(hs * 1.02, hs * 0.5, hs * 0.9), v3(0, hy + hs * 0.3, 0.3), rgb(50, 36, 60))
		b.pair("Head", "Head", "ball", v3(0.2, 0.5, 0.2), v3(0.4, hy - hs * 0.22, -hs * 0.46), WHITE)
		b.add("ArmR", "cyl", v3(1, 3.2, 1), v3(1.75, 2.6, -0.6), rgb(80, 76, 100), { mat = METAL })
		for i = 0, 4 do b.add("ArmR", "ball", v3(0.4, 0.4, 0.4), v3(1.75 + math.cos(i * 2.2) * 0.5, 2 + i * 0.45, -0.6 + math.sin(i * 2.2) * 0.5), STEEL) end
	end })
	chibi("umbrella", parent, { body = rgb(120, 80, 170), belly = rgb(200, 170, 230), face = rgb(120, 80, 170), glow = rgb(255, 214, 120), arms = false, bw = 1.3, head = 2.2, eyeSize = 0.02, height = 6.6, extra = function(b, hy, hs)
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2
			b.add("Head", "ball", v3(1.5, 0.5, 2.9), CFrame.new(0, hy + 1, -0.1) * CFrame.Angles(0, a, 0) * CFrame.Angles(-0.55, 0, 0) * CFrame.new(0, 0, -1.4), i % 2 == 0 and rgb(140, 92, 196) or rgb(255, 214, 120))
		end
		b.add("Head", "cyl", v3(0.3, 1.2, 0.3), v3(0, hy + 1.8, -0.1), rgb(120, 78, 50))
		b.add("Head", "ball", v3(1.5, 1.5, 0.8), v3(0, hy + 0.05, -1), WHITE)
		b.add("Head", "ball", v3(0.7, 0.8, 0.4), v3(0, hy + 0.05, -1.35), INK)
		b.add("Head", "ball", v3(0.6, 1.3, 0.3), v3(0.1, hy - 1, -1.05), rgb(236, 90, 120))
	end })
	serpent("eel", parent, { path = { v3(0.4, 0.5, 2.6), v3(-0.8, 0.6, 1.4), v3(-0.2, 1, 0.2), v3(0.7, 2, 0), v3(0.2, 3.2, -0.3) }, w0 = 0.6, w1 = 1.5, body = rgb(50, 90, 170), belly = rgb(190, 226, 255), glow = rgb(255, 240, 110), head = 1.9, maneN = 3, eye = WHITE, height = 5 })
	chibi("wisp", parent, { body = rgb(170, 130, 255), belly = rgb(240, 230, 255), glow = rgb(140, 220, 255), ears = 0.8, mat = Enum.Material.Neon, float = true, arms = false, bw = 1.8, tail = 1, eye = INK, pupil = false, height = 5.4 })
	chibi("paperdoll", parent, { body = rgb(252, 250, 244), belly = rgb(236, 70, 80), glow = rgb(236, 70, 80), float = true, bw = 1.8, eye = INK, pupil = false, eyeSize = 0.13, height = 5.4, extra = function(b, hy, hs)
		b.pair("ArmR", "ArmL", "block", v3(1.7, 1.6, 0.16), v3(1.7, 1.8, -0.1), WHITE, { rot = { 0, 0, -18 } })
		b.add("Head", "block", v3(1, 1.8, 0.14), v3(0, hy + 0.4, -hs * 0.5), rgb(255, 240, 200), { rot = { -6, 0, 4 } })
		b.add("Head", "ball", v3(0.4, 0.9, 0.1), v3(0, hy + 0.5, -hs * 0.56), rgb(214, 50, 60))
	end })
	quad("statue", parent, { body = rgb(196, 190, 176), belly = rgb(226, 220, 204), glow = rgb(255, 206, 100), mat = Enum.Material.Marble, len = 4.6, high = 2.9, wide = 2.9, head = 3, neck = 1.3, snout = 0.6, ears = 0.34, mane = 3, tailW = 1.1, height = 7.4 })
	chibi("cloudmonk", parent, { body = rgb(255, 170, 70), belly = rgb(226, 90, 60), face = rgb(255, 224, 190), glow = WHITE, bw = 2.2, height = 5.4, float = true, extra = function(b, hy, hs)
		for i = 0, 4 do
			local a = i / 5 * math.pi * 2
			b.add("Body", "ball", v3(1.7, 1.1, 1.7), v3(math.cos(a) * 1.1, 0.4, math.sin(a) * 1.1), WHITE, { t = 0.1 })
		end
		wood(b, "ArmR", v3(1.35, 2.2, -0.5), 4.6, rgb(120, 70, 44))
		b.add("ArmR", "ball", v3(0.8, 0.8, 0.8), v3(1.35, 4.6, -0.5), GOLD, { mat = NEON })
	end })
	-- realm bosses
	chibi("onichief", parent, { body = rgb(66, 128, 206), belly = rgb(250, 190, 70), glow = rgb(255, 224, 120), eye = rgb(255, 236, 120), bw = 3.4, head = 2.5, height = 7.2, foot = rgb(46, 88, 150), extra = function(b, hy, hs, bw)
		b.pair("Head", "Head", "ball", v3(0.55, 1.9, 0.55), v3(0.7, hy + hs * 0.62, -0.3), rgb(255, 230, 160), { rot = { 0, 0, -20 } })
		b.add("Head", "ball", v3(hs * 1.1, hs * 0.6, hs), v3(0, hy + hs * 0.26, 0.35), rgb(236, 236, 246))
		b.pair("Head", "Head", "ball", v3(0.26, 0.8, 0.26), v3(0.45, hy - hs * 0.18, -hs * 0.48), WHITE)
		b.pair("Body", "Body", "ball", v3(1.7, 1.1, 1.7), v3(bw * 0.5, 2.7, 0), rgb(160, 50, 50))
		b.add("Body", "cyl", v3(bw * 1.02, 0.4, bw), v3(0, 1, 0), GOLD, { mat = METAL })
		b.add("ArmR", "cyl", v3(1.2, 4, 1.2), v3(2.1, 3, -0.7), rgb(80, 76, 100), { mat = METAL })
		for i = 0, 6 do b.add("ArmR", "ball", v3(0.5, 0.5, 0.5), v3(2.1 + math.cos(i * 2.2) * 0.6, 2 + i * 0.45, -0.7 + math.sin(i * 2.2) * 0.6), rgb(255, 224, 120), { mat = NEON }) end
	end })
	serpent("centipede", parent, { path = { v3(3.4, 0.7, 4.6), v3(0.4, 0.8, 5.2), v3(-2.6, 0.9, 3.8), v3(-3.2, 1, 1), v3(-1, 1.3, -0.8), v3(1.2, 2.3, -0.4), v3(1.2, 4.2, 0.6), v3(0.2, 6, 0.2), v3(0, 7.4, -0.8) }, w0 = 1, w1 = 1.9, body = rgb(120, 40, 44), belly = rgb(255, 170, 80), glow = rgb(255, 130, 40), legs = true, head = 2.5, maneN = 3, hornC = rgb(255, 170, 70), horns = true, eye = rgb(255, 240, 120), height = 10.5 })
	bird("stormtengu", parent, { body = rgb(58, 70, 140), belly = rgb(190, 206, 250), glow = rgb(255, 236, 110), wing = rgb(80, 100, 190), beak = rgb(222, 74, 74), eye = rgb(255, 240, 130), height = 10, extra = function(b, H)
		b.add("Head", "block", v3(1.1, 0.9, 1.1), v3(0, H + 4.4, -2.7), INK)
		b.add("Body", "cyl", v3(3.4, 0.7, 3.4), v3(0, H - 1, 0), rgb(222, 74, 74), { mat = FABRIC })
	end })
	quad("matriarch", parent, { body = rgb(236, 226, 255), belly = WHITE, glow = rgb(214, 130, 255), glow2 = rgb(150, 230, 255), leg = rgb(110, 70, 160), ears = 0.95, snout = 1.25, tails = 5, tailW = 1.4, mane = 4, stripes = true, len = 6.4, wide = 2.7, head = 2.8, height = 11 })
	do
		local def = { id = "solar", weapon = "spear", c1 = rgb(255, 244, 190), c2 = rgb(120, 210, 255) }
		local b = Builder.new("sentinel")
		b.joint("Body", v3(0, 6, 0))
		local stone, trim = rgb(214, 210, 200), GOLD
		b.add("Body", "block", v3(5, 4.4, 3), v3(0, 8, 0), stone, { mat = Enum.Material.Marble })
		b.add("Body", "block", v3(3.6, 1.6, 2.6), v3(0, 5.1, 0), trim, { mat = METAL })
		b.add("Body", "ball", v3(1.7, 1.7, 0.8), v3(0, 8.2, -1.5), def.c2, { mat = NEON })
		b.joint("Head", v3(0, 10.4, 0), "Body")
		b.add("Head", "block", v3(2.4, 2.6, 2.4), v3(0, 11.7, 0), stone, { mat = Enum.Material.Marble })
		b.add("Head", "block", v3(2.8, 0.6, 2.8), v3(0, 12.8, 0), trim, { mat = METAL })
		b.pair("Head", "Head", "ball", v3(0.4, 2.2, 1.1), v3(1.5, 12.6, 0.2), trim, { rot = { 0, 0, -20 } })
		b.eyes("Head", v3(0.55, 11.8, -1.22), 0.5, def.c2, { tall = 0.6 })
		for s = -1, 1, 2 do
			local id = s == 1 and "R" or "L"
			b.joint("Arm" .. id, v3(s * 3.2, 9.6, 0), "Body")
			b.add("Arm" .. id, "block", v3(1.9, 1.9, 2.2), v3(s * 3.4, 9.6, 0), trim, { mat = METAL })
			b.add("Arm" .. id, "block", v3(1.4, 4.4, 1.5), v3(s * 3.4, 6.6, 0), stone, { mat = Enum.Material.Marble })
			b.add("Arm" .. id, "ball", v3(1.7, 1.7, 1.7), v3(s * 3.4, 4.2, 0), stone, { mat = Enum.Material.Marble })
			local leg = s == 1 and "LegBR" or "LegBL"
			b.joint(leg, v3(s * 1.3, 4.6, 0), "Body")
			b.add(leg, "block", v3(1.7, 3.6, 1.9), v3(s * 1.3, 2.8, 0), stone, { mat = Enum.Material.Marble })
			b.add(leg, "block", v3(2, 1, 2.6), v3(s * 1.3, 0.5, -0.3), trim, { mat = METAL })
		end
		b.joint("Hand", v3(3.4, 4.2, 0), "ArmR")
		WEAPONS.spear(b, v3(3.4, 4.2, -0.9), def.c2, rgb(120, 110, 90))
		b.finish(parent, 14)
	end
	do -- straw training dummy
		local b = Builder.new("dummy")
		local straw, rope = rgb(226, 190, 110), rgb(180, 60, 50)
		b.joint("Body", v3(0, 1, 0))
		b.add("Root", "cyl", v3(2.6, 0.5, 2.6), v3(0, 0.25, 0), rgb(120, 82, 54), { mat = WOOD })
		b.add("Body", "cyl", v3(0.5, 5, 0.5), v3(0, 2.6, 0), rgb(120, 82, 54), { mat = WOOD })
		b.add("Body", "ball", v3(2.2, 3, 2), v3(0, 3, 0), straw)
		b.add("Body", "cyl", v3(2.1, 0.3, 2), v3(0, 3.8, 0), rope)
		b.add("Body", "cyl", v3(2, 0.3, 1.9), v3(0, 2.3, 0), rope)
		b.add("Body", "cyl", v3(1.5, 0.12, 1.5), v3(0, 3, -0.98), WHITE, { rot = { 90, 0, 0 } })
		b.add("Body", "cyl", v3(0.8, 0.16, 0.8), v3(0, 3, -1), rope, { rot = { 90, 0, 0 } })
		b.pair("Body", "Body", "ball", v3(1.9, 0.8, 0.8), v3(1.7, 3.9, 0), straw)
		b.joint("Head", v3(0, 4.4, 0), "Body")
		b.add("Head", "ball", v3(1.8, 1.8, 1.8), v3(0, 5.2, 0), straw)
		b.eyes("Head", v3(0.36, 5.3, -0.82), 0.26, INK, { mat = Enum.Material.SmoothPlastic })
		b.finish(parent, 6)
	end
	-- world bosses
	do
		local b = Builder.new("hydra")
		local body, belly, glow = rgb(52, 140, 110), rgb(214, 240, 190), rgb(170, 255, 150)
		b.joint("Body", v3(0, 3, 0))
		b.add("Body", "ball", v3(10, 6, 9), v3(0, 3, 2), body, { mat = Enum.Material.Slate })
		b.add("Body", "ball", v3(12, 3, 11), v3(0, 1.4, 2), dark(body, 0.3), { mat = Enum.Material.Slate })
		for i = 0, 7 do
			local k = (i - 3.5) / 3.5
			local base = v3(k * 3.6, 4.6, 0.6 + math.abs(k) * 1.6)
			local top = v3(k * 8.5, 12.4 - math.abs(k) * 3.6 + (i % 2) * 1.8, -3.4 + math.abs(k) * 2.6)
			local mid = v3(k * 7.4, 8.4 - math.abs(k) * 1.4, 1.4)
			b.chain("Body", { base, (base + mid) / 2 + v3(0, 0.6, 0.7), mid, (mid + top) / 2 + v3(0, 0.7, 0.4), top }, 2.3, 1.6, { body, dark(body, 0.12) })
			local id = i == 3 and "Head" or "Head" .. i
			b.joint(id, top, "Body")
			b.add(id, "ball", v3(2.1, 1.8, 2.8), top + v3(0, 0.2, -0.6), body)
			b.add(id, "ball", v3(1.3, 0.8, 1.9), top + v3(0, -0.1, -2), belly)
			b.add(id, "ball", v3(1.1, 0.4, 1.7), top + v3(0, -0.7, -1.7), belly, { rot = { -14, 0, 0 } })
			b.eyes(id, top + v3(0.62, 0.65, -1.5), 0.4, i % 2 == 0 and rgb(255, 210, 90) or rgb(255, 110, 110), { tall = 0.7, rot = { 0, 0, 18 } })
			b.pair(id, id, "ball", v3(0.4, 0.5, 1.7), top + v3(0.6, 1.1, 0.4), GOLD, { rot = { 34, 0, 0 } })
			b.add(id, "ball", v3(0.4, 1.3, 1.6), top + v3(0, 1.1, 0.4), glow, { mat = NEON })
		end
		b.finish(parent, 16)
	end
	chibi("mountain", parent, { body = rgb(116, 96, 92), belly = rgb(160, 130, 116), face = rgb(196, 70, 50), glow = rgb(255, 140, 50), mat = Enum.Material.Slate, eye = rgb(255, 226, 110), eyeMat = NEON, pupil = false, bw = 3.8, head = 2.7, height = 7.6, extra = function(b, hy, hs, bw)
		b.pair("Head", "Head", "ball", v3(0.6, 2.2, 0.6), v3(0.8, hy + hs * 0.66, -0.3), rgb(255, 210, 140), { rot = { 0, 0, -22 } })
		b.add("Head", "ball", v3(hs * 1.1, hs * 0.5, hs), v3(0, hy + hs * 0.32, 0.3), rgb(76, 110, 66), { mat = Enum.Material.Grass })
		b.pair("Head", "Head", "ball", v3(0.3, 0.9, 0.3), v3(0.5, hy - hs * 0.16, -hs * 0.48), WHITE)
		for i = 0, 5 do
			b.add("Body", "ball", v3(1.3, 1.7, 1.3), v3((i % 3 - 1) * 1.3, 2.5 + math.floor(i / 3) * 0.6, 1.1 + (i % 2) * 0.4), i % 2 == 0 and rgb(96, 80, 80) or rgb(76, 110, 66), { mat = Enum.Material.Slate })
		end
		for i = 0, 4 do b.add("Body", "ball", v3(0.24, 1.3, 0.24), v3((i - 2) * 0.6, 1.8, -bw * 0.44 + math.abs(i - 2) * 0.12), rgb(255, 130, 40), { mat = NEON, rot = { 0, 0, (i - 2) * 22 } }) end
		b.pair("ArmR", "ArmL", "ball", v3(1.5, 2.3, 1.5), v3(bw * 0.46 + 0.4, 1.5, -0.2), rgb(96, 80, 80), { mat = Enum.Material.Slate })
		b.pair("ArmR", "ArmL", "ball", v3(1.7, 1.5, 1.7), v3(bw * 0.46 + 0.5, 0.6, -0.4), rgb(196, 70, 50))
	end })
end

function F.Build()
	local A = ReplicatedStorage.Assets
	for _, def in ipairs(Config.Guardians) do
		F.guardian(def, A.Guardians)
	end
	F.stages(A.GuardianStages)
	F.beasts(A.Beasts)
	F.summons(A.Summons)
	F.enemies(A.Enemies)
	local n = 0
	for _, d in ipairs(A:GetDescendants()) do
		n += d:IsA("BasePart") and 1 or 0
	end
	return n
end

return F
