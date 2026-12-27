-- ReplicatedStorage.Shared.Techniques (ModuleScript)
-- Every technique, element and Spirit Eye. Read through Config (Config.Techniques, Config.Eyes...).
-- Timing: "charge" seconds of wind-up, then each hit at charge + t. Damage = Chi x factor x mastery,
-- split over the hits by "share". Hit shapes: r (circle, "front" studs ahead), line + w (strip), cone + range.
local rgb = Color3.fromRGB
local T = {}

T.Elements = {
	wind = { name = "Wind", c1 = rgb(214, 255, 226), c2 = rgb(84, 214, 150), icon = "vortex", order = 1 },
	fire = { name = "Fire", c1 = rgb(255, 214, 110), c2 = rgb(255, 92, 34), icon = "flame", order = 2 },
	lightning = { name = "Lightning", c1 = rgb(226, 244, 255), c2 = rgb(76, 150, 255), icon = "bolt", order = 3 },
	water = { name = "Water", c1 = rgb(190, 244, 255), c2 = rgb(34, 134, 230), icon = "ripple", order = 4 },
	earth = { name = "Earth", c1 = rgb(244, 208, 142), c2 = rgb(150, 96, 52), icon = "fissure", order = 5 },
	eye = { name = "Spirit Eye", c1 = rgb(255, 170, 214), c2 = rgb(150, 50, 210), icon = "disk", order = 6 },
	body = { name = "Body", c1 = rgb(255, 236, 190), c2 = rgb(236, 90, 90), icon = "palm", order = 7 },
}

local function flurry(from, step, n, share, extra)
	local list = {}
	for i = 0, n - 1 do
		local h = { t = from + step * i, share = share }
		for k, v in pairs(extra) do
			h[k] = v
		end
		list[#list + 1] = h
	end
	return list
end
local function join(...)
	local out = {}
	for _, l in ipairs({ ... }) do
		for _, h in ipairs(l) do
			out[#out + 1] = h
		end
	end
	return out
end

T.List = {
	-- Wind ------------------------------------------------------------------------------------------
	{ id = "gust_barrage", name = "Gust Barrage", desc = "Five blades of cutting wind fan out ahead", element = "wind", source = "dojo", step = 1, cost = 0, needBest = 0,
		cooldown = 5, charge = 0.22, factor = 3, seals = 1, time = 0.8,
		hits = flurry(0.05, 0.09, 5, 0.2, { cone = 70, range = 26, knock = 2 }) },
	{ id = "spiral_core", name = "Spiral Core", desc = "Dash in and grind a spinning wind sphere into your foe", element = "wind", source = "dojo", step = 2, cost = 400, needBest = 3,
		cooldown = 7, charge = 0.45, factor = 4.5, dash = 14, time = 0.9,
		hits = join(flurry(0.2, 0.1, 3, 0.1, { r = 7, front = 6 }), { { t = 0.55, share = 0.7, r = 9, front = 7, knock = 14, launch = 6 } }) },
	{ id = "grand_spiral", name = "Grand Spiral", desc = "Slam a giant sphere ringed by four smaller ones", element = "wind", source = "dojo", step = 3, cost = 2200, needBest = 8,
		cooldown = 11, charge = 0.7, factor = 6, seals = 1, time = 1.2,
		hits = { { t = 0.3, share = 0.75, r = 18, front = 14, knock = 10, launch = 12 }, { t = 0.6, share = 0.25, r = 20, front = 14, knock = 4 } } },
	{ id = "gale_star", name = "Gale Star", desc = "Throw a screaming wind star that bursts into a storm of cuts", element = "wind", source = "dojo", step = 4, cost = 36000, needBest = 15, big = true,
		cooldown = 18, charge = 0.75, factor = 8, seals = 1, time = 2.4,
		projectile = { speed = 70, range = 55, radius = 4 },
		burst = { r = 16, ticks = 8, every = 0.14, share = 0.07, pull = 2.5, final = { share = 0.44, knock = 12, launch = 10 } } },
	-- Fire ------------------------------------------------------------------------------------------
	{ id = "ember_volley", name = "Ember Volley", desc = "Breathe six curving fireballs", element = "fire", source = "dojo", step = 1, cost = 100, needBest = 1,
		cooldown = 5.5, charge = 0.3, factor = 3.1, seals = 2, time = 1,
		fan = { n = 6, spread = 56, range = 26, r = 5.5, t = 0.35, step = 0.06 } },
	{ id = "blaze_orb", name = "Blaze Orb", desc = "A fireball that swells as it flies, then erupts", element = "fire", source = "dojo", step = 2, cost = 600, needBest = 4,
		cooldown = 8, charge = 0.45, factor = 4.6, seals = 2, time = 1.3,
		projectile = { speed = 46, range = 34, radius = 5, grow = 9 }, burst = { r = 14, ticks = 0, every = 0, share = 0, final = { share = 1, knock = 10, launch = 8 } } },
	{ id = "flame_dragon", name = "Flame Dragon", desc = "A serpent of fire weaves through everything ahead", element = "fire", source = "dojo", step = 3, cost = 4000, needBest = 9,
		cooldown = 12, charge = 0.55, factor = 6.2, seals = 3, time = 1.5,
		hits = join(flurry(0.2, 0.14, 6, 0.09, { line = 40, w = 8 }), { { t = 1.05, share = 0.46, r = 12, front = 38, knock = 8, launch = 9 } }) },
	{ id = "inferno_tide", name = "Inferno Tide", desc = "A wall of flame rolls across the battlefield", element = "fire", source = "dojo", step = 4, cost = 80000, needBest = 18, big = true,
		cooldown = 18, charge = 0.7, factor = 8, seals = 3, time = 1.9,
		sweep = { length = 50, w = 14, time = 1, share = 0.75, knock = 6 }, dot = { every = 0.5, ticks = 5, share = 0.05 } },
	-- Lightning --------------------------------------------------------------------------------------
	{ id = "thunder_palm", name = "Thunder Palm", desc = "A chirping palm of lightning that pierces in one lunge", element = "lightning", source = "dojo", step = 1, cost = 250, needBest = 2,
		cooldown = 6, charge = 0.5, factor = 3.8, dash = 20, time = 0.7,
		hits = { { t = 0.16, share = 1, line = 20, w = 6, back = 14, stun = 0.4, knock = 8 } } },
	{ id = "arc_chain", name = "Arc Chain", desc = "Lightning leaps between up to five foes", element = "lightning", source = "dojo", step = 2, cost = 1000, needBest = 5,
		cooldown = 8, charge = 0.3, factor = 5, seals = 1, time = 0.9,
		chain = { jumps = 5, range = 18, first = 32, every = 0.09, share = 0.4, stun = 0.3 } },
	{ id = "storm_mantle", name = "Storm Mantle", desc = "8 s of lightning armour: faster steps and arcing strikes", element = "lightning", source = "dojo", step = 3, cost = 7000, needBest = 11,
		cooldown = 20, charge = 0.35, factor = 0.6, seals = 2, time = 0.8,
		buff = { attr = "BuffStorm", seconds = 8, speed = 6, arc = 0.6 } },
	{ id = "heaven_bolt", name = "Heaven's Bolt", desc = "Gather storm clouds and call a lightning beast onto your aim", element = "lightning", source = "dojo", step = 4, cost = 160000, needBest = 22, big = true,
		cooldown = 22, charge = 1, factor = 8.6, seals = 3, time = 1.6, aim = "point", maxRange = 55,
		hits = { { t = 0.1, share = 0.8, r = 20, stun = 0.8, launch = 10 }, { t = 0.5, share = 0.2, r = 24, knock = 6 } } },
	-- Water ------------------------------------------------------------------------------------------
	{ id = "bubble_prison", name = "Bubble Prison", desc = "Seal the nearest foe inside a sphere of water", element = "water", source = "dojo", step = 1, cost = 300, needBest = 2,
		cooldown = 9, charge = 0.3, factor = 3.8, seals = 2, time = 2.6,
		prison = { range = 34, stun = 2.5, ticks = 5, every = 0.45, share = 0.1, final = 0.5 } },
	{ id = "tidal_serpent", name = "Tidal Serpent", desc = "A water serpent spirals up and crashes down ahead", element = "water", source = "dojo", step = 2, cost = 1600, needBest = 6,
		cooldown = 11, charge = 0.5, factor = 5.8, seals = 3, time = 1.6,
		hits = join(flurry(0.35, 0.16, 4, 0.1, { line = 36, w = 7 }), { { t = 1.05, share = 0.6, r = 11, front = 34, launch = 12, knock = 6 } }) },
	{ id = "tsunami_wave", name = "Tsunami Wave", desc = "A towering wave sweeps everything away", element = "water", source = "dojo", step = 3, cost = 16000, needBest = 13, big = true,
		cooldown = 16, charge = 0.65, factor = 7.6, seals = 3, time = 1.8,
		sweep = { length = 50, w = 15, time = 0.95, share = 1, knock = 18 } },
	-- Earth ------------------------------------------------------------------------------------------
	{ id = "rising_spires", name = "Rising Spires", desc = "Stone spires erupt in a line and launch your foes", element = "earth", source = "dojo", step = 1, cost = 200, needBest = 2,
		cooldown = 6, charge = 0.35, factor = 3.6, seals = 1, time = 1.4,
		sweep = { length = 32, w = 6, time = 0.4, share = 1, launch = 14 } },
	{ id = "stone_bulwark", name = "Stone Bulwark", desc = "Raise a wall that cuts damage by 60% for 4 s", element = "earth", source = "dojo", step = 2, cost = 800, needBest = 4,
		cooldown = 14, charge = 0.25, factor = 1.5, seals = 1, time = 4.6,
		wall = { seconds = 4, dr = 0.6, width = 18 }, hits = { { t = 0.1, share = 1, r = 8, front = 7, knock = 12, launch = 5 } } },
	{ id = "boulder_crash", name = "Boulder Crash", desc = "A huge boulder thunders forward and shatters", element = "earth", source = "dojo", step = 3, cost = 4000, needBest = 9,
		cooldown = 12, charge = 0.6, factor = 6.4, seals = 2, time = 1.8,
		sweep = { length = 40, w = 7, time = 1, share = 0.45, knock = 8, final = { share = 0.55, r = 13, launch = 12, knock = 8 } } },
	-- Spirit Eyes --------------------------------------------------------------------------------------
	{ id = "eclipse_flame", name = "Eclipse Flame", desc = "Black fire ignites where you look and will not go out", element = "eye", source = "eye", eye = "dusk_lotus", big = true, c1 = rgb(168, 60, 214), c2 = rgb(22, 6, 30),
		cooldown = 14, charge = 0.4, factor = 7.4, time = 1.2, aim = "point", maxRange = 60,
		hits = { { t = 0.05, share = 0.28, r = 7 } }, dot = { every = 0.5, ticks = 12, share = 0.06, spread = 8 } },
	{ id = "moon_illusion", name = "Moon Illusion", desc = "Trap everyone before you under a crimson moon", element = "eye", source = "eye", eye = "crescent", big = true, c1 = rgb(255, 96, 110), c2 = rgb(120, 6, 34),
		cooldown = 16, charge = 0.4, factor = 7.6, time = 2.4,
		hits = { { t = 0.05, share = 0.1, cone = 60, range = 32, stun = 2.1 }, { t = 2, share = 0.9, cone = 66, range = 36, knock = 4 } } },
	{ id = "void_rift", name = "Void Rift", desc = "Tear open a spiral rift that drags and twists its prey", element = "eye", source = "eye", eye = "abyss", big = true, c1 = rgb(120, 214, 255), c2 = rgb(40, 24, 110),
		cooldown = 16, charge = 0.4, factor = 7.8, time = 2.2, aim = "point", maxRange = 45,
		hits = join(flurry(0.15, 0.17, 6, 0.07, { r = 15, pull = 4.5, stun = 0.3 }), { { t = 1.6, share = 0.58, r = 13, launch = 12, vanish = true } }) },
	{ id = "heaven_repulsion", name = "Heaven's Repulsion", desc = "One breath of silence, then everything is thrown back", element = "eye", source = "eye", eye = "halo", big = true, c1 = rgb(255, 250, 226), c2 = rgb(255, 206, 110),
		cooldown = 17, charge = 0.6, factor = 7.6, time = 1.4,
		hits = { { t = 0.05, share = 0.8, r = 28, knock = 26, launch = 9 }, { t = 0.35, share = 0.2, r = 32, knock = 6 } } },
	{ id = "gravity_star", name = "Gravity Star", desc = "A black core lifts earth and foes into the sky, then falls", element = "eye", source = "eye", eye = "starfall", big = true, c1 = rgb(196, 160, 255), c2 = rgb(36, 14, 74),
		cooldown = 25, charge = 0.6, factor = 9, time = 3, aim = "point", maxRange = 45,
		hits = { { t = 0.3, share = 0.12, r = 24, pull = 10, lift = 15, stun = 2.1 }, { t = 1, share = 0.12, r = 24, pull = 8 }, { t = 2.2, share = 0.76, r = 24, knock = 12, launch = 8 } } },
	{ id = "black_orbs", name = "Black Orbs", desc = "Six inky orbs circle you; each strike hurls one", element = "eye", source = "eye", eye = "eclipse", big = true, c1 = rgb(186, 110, 255), c2 = rgb(16, 8, 26),
		cooldown = 22, charge = 0.4, factor = 8, time = 1,
		buff = { attr = "BuffOrbs", seconds = 10, orbs = 6 } },
	-- Body arts -----------------------------------------------------------------------------------------
	{ id = "mirror_clones", name = "Mirror Clones", desc = "Three copies of you fight for 8 s", element = "body", source = "body", needRebirths = 1,
		cooldown = 18, charge = 0.3, factor = 6, seals = 1, time = 1,
		clones = { count = 3, seconds = 8, tick = 0.8, share = 1 / 30, range = 34 } },
	{ id = "hundred_palm", name = "Hundred Palm Rush", desc = "Sixteen palm strikes and one last push", element = "body", source = "body", needRebirths = 5,
		cooldown = 13, charge = 0.35, factor = 7, dash = 10, time = 1.7,
		hits = join(flurry(0.12, 0.065, 16, 0.03, { r = 9, front = 6, stun = 0.25 }), { { t = 1.3, share = 0.52, r = 11, front = 7, knock = 18, launch = 6 } }) },
	{ id = "crimson_overdrive", name = "Crimson Overdrive", desc = "10 s of +40% damage and speed, then brief exhaustion", element = "body", source = "body", needRebirths = 10, big = true, c1 = rgb(255, 120, 100), c2 = rgb(200, 20, 30),
		cooldown = 30, charge = 0.7, factor = 2, time = 1,
		buff = { attr = "BuffRage", seconds = 10, damage = 0.4, speed = 8, tired = 3 }, hits = { { t = 0.05, share = 1, r = 14, knock = 10, launch = 5 } } },
	{ id = "zen_mode", name = "Zen Mode", desc = "Stand still 2 s, then +30% damage and longer strikes for 15 s", element = "body", source = "body", needRebirths = 20, c1 = rgb(190, 255, 196), c2 = rgb(40, 170, 110),
		cooldown = 32, charge = 2, factor = 1, time = 1, still = true,
		buff = { attr = "BuffZen", seconds = 15, damage = 0.3, range = 0.2 } },
	{ id = "log_swap", name = "Log Swap", desc = "C: leave a log behind and slip 10 studs back", element = "body", source = "free", swap = true, c1 = rgb(244, 224, 190), c2 = rgb(150, 104, 60),
		cooldown = 6, charge = 0, factor = 0, time = 0.6, back = 10, safe = 0.5 },
}
T.ById = {}
for i, t in ipairs(T.List) do
	t.index = i
	local e = T.Elements[t.element]
	t.c1, t.c2 = t.c1 or e.c1, t.c2 or e.c2
	T.ById[t.id] = t
end

-- Paths at the Dojo, in teaching order.
T.Paths = {}
for _, el in ipairs({ "wind", "fire", "lightning", "water", "earth" }) do
	T.Paths[el] = {}
	for _, t in ipairs(T.List) do
		if t.source == "dojo" and t.element == el then
			T.Paths[el][t.step] = t.id
		end
	end
end

-- Spirit Eyes: rolled with Relics at the Eye Shrine. motif = effect sprite drawn over the iris.
T.Eyes = {
	{ id = "dusk_lotus", name = "Dusk Lotus Eye", rarity = "Rare", mult = 1.5, tech = "eclipse_flame", weight = 40, c1 = rgb(214, 110, 255), c2 = rgb(70, 16, 96), motif = "petal", n = 6 },
	{ id = "crescent", name = "Crescent Eye", rarity = "Epic", mult = 1.8, tech = "moon_illusion", weight = 25, c1 = rgb(255, 110, 120), c2 = rgb(110, 8, 36), motif = "crescent", n = 1 },
	{ id = "abyss", name = "Abyss Eye", rarity = "Epic", mult = 2.2, tech = "void_rift", weight = 18, c1 = rgb(120, 220, 255), c2 = rgb(26, 30, 110), motif = "vortex", n = 1 },
	{ id = "halo", name = "Halo Eye", rarity = "Legendary", mult = 3, tech = "heaven_repulsion", weight = 10, c1 = rgb(255, 244, 190), c2 = rgb(196, 132, 30), motif = "rays", n = 1 },
	{ id = "starfall", name = "Starfall Eye", rarity = "Mythical", mult = 4.2, tech = "gravity_star", weight = 5, c1 = rgb(206, 176, 255), c2 = rgb(50, 20, 120), motif = "star", n = 5 },
	{ id = "eclipse", name = "Eclipse Eye", rarity = "Divine", mult = 6, tech = "black_orbs", weight = 2, c1 = rgb(255, 190, 90), c2 = rgb(20, 8, 26), motif = "disk", n = 1 },
}
T.EyeById = {}
for i, e in ipairs(T.Eyes) do
	e.index = i
	T.EyeById[e.id] = e
end
T.EyeRoll = { cost = 120, refund = 45 }

-- Mastery: XP per use; each level +6% damage and -3% cooldown.
T.Mastery = { max = 10, damage = 0.06, cooldown = 0.03, base = 6, growth = 1.45 }
T.Slots = { "E", "Q", "T" }
T.SlotRebirth = { E = 0, Q = 0, T = 3 }

return T
